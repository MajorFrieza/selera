import 'dart:async';

/// Shares one subscription to a source stream between any number of
/// listeners and gives each new listener the latest value straight away.
///
/// Use this when several widgets (e.g. multiple StreamBuilders) listen to the
/// same Firebase data. A plain broadcast stream only delivers events to
/// listeners that are already subscribed, so a widget that subscribes a moment
/// later (for example one built during layout) would wait forever for data
/// that has already arrived, which shows up as an endless loading spinner.
///
/// [createSource] is called whenever a listener arrives and no source
/// subscription is active: on first use, after every listener has left, or
/// after the source ended (e.g. a permission error after signing out).
Stream<T> shareLatest<T>(Stream<T> Function() createSource) {
  final listeners = <MultiStreamController<T>>{};
  StreamSubscription<T>? subscription;
  late T latest;
  var hasLatest = false;

  void forEachListener(void Function(MultiStreamController<T>) action) {
    for (final listener in [...listeners]) {
      action(listener);
    }
  }

  return Stream<T>.multi((controller) {
    if (hasLatest) controller.add(latest);
    listeners.add(controller);

    subscription ??= createSource().listen(
      (value) {
        latest = value;
        hasLatest = true;
        forEachListener((listener) => listener.add(value));
      },
      onError: (Object error, StackTrace stackTrace) {
        forEachListener((listener) => listener.addError(error, stackTrace));
      },
      onDone: () {
        // Let the next listener open a fresh source.
        subscription = null;
        forEachListener((listener) => listener.close());
        listeners.clear();
      },
    );

    controller.onCancel = () {
      listeners.remove(controller);
      if (listeners.isEmpty) {
        subscription?.cancel();
        subscription = null;
      }
    };
  }, isBroadcast: true);
}

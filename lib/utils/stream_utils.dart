import 'dart:async';

/// Shares one subscription to [source] between any number of listeners and
/// gives each new listener the latest value straight away.
///
/// Use this when several widgets (e.g. multiple StreamBuilders) listen to the
/// same Firebase stream. A plain broadcast stream only delivers events to
/// listeners that are already subscribed, so a widget that subscribes a moment
/// later (for example one built during layout) would wait forever for data
/// that has already arrived, which shows up as an endless loading spinner.
Stream<T> shareLatest<T>(Stream<T> source) {
  final listeners = <MultiStreamController<T>>{};
  StreamSubscription<T>? subscription;
  late T latest;
  var hasLatest = false;

  return Stream<T>.multi((controller) {
    if (hasLatest) controller.add(latest);
    listeners.add(controller);

    subscription ??= source.listen(
      (value) {
        latest = value;
        hasLatest = true;
        for (final listener in [...listeners]) {
          listener.add(value);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        for (final listener in [...listeners]) {
          listener.addError(error, stackTrace);
        }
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

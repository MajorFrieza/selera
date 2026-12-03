import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:unimas_foodhub/utils/stream_utils.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('shareLatest', () {
    test('gives a late listener the value it missed', () async {
      final source = StreamController<int>.broadcast();
      final shared = shareLatest(() => source.stream);

      final early = <int>[];
      final earlySub = shared.listen(early.add);
      source.add(1);
      await _settle();

      // Subscribes after the value was sent (like a widget built later).
      final lateValues = <int>[];
      final lateSub = shared.listen(lateValues.add);
      await _settle();
      expect(lateValues, [1]);

      source.add(2);
      await _settle();
      expect(early, [1, 2]);
      expect(lateValues, [1, 2]);

      await earlySub.cancel();
      await lateSub.cancel();
      await source.close();
    });

    test('listens to the source only once and stops when everyone leaves',
        () async {
      var listens = 0;
      var cancels = 0;
      final source = StreamController<int>.broadcast(
        onListen: () => listens++,
        onCancel: () => cancels++,
      );
      final shared = shareLatest(() => source.stream);

      final a = shared.listen((_) {});
      final b = shared.listen((_) {});
      expect(listens, 1);

      await a.cancel();
      expect(cancels, 0);
      await b.cancel();
      expect(cancels, 1);
      await source.close();
    });

    test('reopens a fresh source after the old one ends', () async {
      var created = 0;
      late StreamController<int> current;
      final shared = shareLatest(() {
        created++;
        current = StreamController<int>();
        return current.stream;
      });

      final first = <int>[];
      var firstDone = false;
      shared.listen(first.add, onDone: () => firstDone = true);
      current.add(1);
      await current.close(); // e.g. permission error after sign-out
      await _settle();
      expect(first, [1]);
      expect(firstDone, isTrue);

      // A new listener gets the last value at once, then fresh data.
      final second = <int>[];
      final sub = shared.listen(second.add);
      expect(created, 2);
      current.add(2);
      await _settle();
      expect(second, [1, 2]);

      await sub.cancel();
    });
  });
}

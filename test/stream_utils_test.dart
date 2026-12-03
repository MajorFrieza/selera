import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:unimas_foodhub/utils/stream_utils.dart';

void main() {
  group('shareLatest', () {
    test('gives a late listener the value it missed', () async {
      final source = StreamController<int>.broadcast();
      final shared = shareLatest(source.stream);

      final early = <int>[];
      final earlySub = shared.listen(early.add);
      source.add(1);
      await Future<void>.delayed(Duration.zero);

      // Subscribes after the value was sent (like a widget built later).
      final late = <int>[];
      final lateSub = shared.listen(late.add);
      await Future<void>.delayed(Duration.zero);
      expect(late, [1]);

      source.add(2);
      await Future<void>.delayed(Duration.zero);
      expect(early, [1, 2]);
      expect(late, [1, 2]);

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
      final shared = shareLatest(source.stream);

      final a = shared.listen((_) {});
      final b = shared.listen((_) {});
      expect(listens, 1);

      await a.cancel();
      expect(cancels, 0);
      await b.cancel();
      expect(cancels, 1);
      await source.close();
    });
  });
}

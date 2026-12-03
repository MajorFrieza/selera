import 'package:flutter_test/flutter_test.dart';
import 'package:unimas_foodhub/models/order_model.dart';
import 'package:unimas_foodhub/models/seller_model.dart';

void main() {
  group('OrderModel', () {
    test('survives a round trip through the database map', () {
      final order = OrderModel(
        id: 'order-1',
        customerId: 'customer-a',
        customerName: 'Ali',
        sellerId: 'seller-a',
        stallName: 'Stall A',
        status: 'pending',
        totalAmount: 19.5,
        createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        pickupCode: 'FH1A2B',
        items: [
          OrderItemSnapshot(
            itemId: 'item-a',
            name: 'Nasi Lemak',
            price: 8.5,
            quantity: 2,
            subtotal: 17,
          ),
        ],
        note: 'No sambal',
        estimatedMinutes: 10,
      );

      final copy = OrderModel.fromMap('order-1', order.toMap());

      expect(copy.customerId, order.customerId);
      expect(copy.totalAmount, order.totalAmount);
      expect(copy.createdAt, order.createdAt);
      expect(copy.pickupCode, order.pickupCode);
      expect(copy.note, 'No sambal');
      expect(copy.estimatedMinutes, 10);
      expect(copy.rating, isNull);
      expect(copy.items.single.itemId, 'item-a');
      expect(copy.items.single.subtotal, 17);
    });

    test('only writes rating and comment once they exist', () {
      final map = OrderModel.fromMap('o', {
        'status': 'completed',
        'rating': 4,
        'items': <String, dynamic>{},
      }).toMap();
      expect(map['rating'], 4);
      expect(map.containsKey('comment'), isFalse);
      expect(map.containsKey('estimatedMinutes'), isFalse);
    });

    test('copyWith changes only the status', () {
      final order = OrderModel.fromMap('o', {
        'status': 'pending',
        'pickupCode': 'FH0000',
        'items': <String, dynamic>{},
      });
      final ready = order.copyWith(status: 'ready');
      expect(ready.status, 'ready');
      expect(ready.pickupCode, 'FH0000');
    });
  });

  group('SellerModel', () {
    SellerModel seller({
      required bool isOpen,
      Map<String, Map<String, dynamic>>? hours,
    }) {
      return SellerModel(
        uid: 's',
        stallName: 'Stall',
        ownerName: 'Owner',
        email: 's@example.com',
        phone: '0',
        description: '',
        isOpen: isOpen,
        operatingHours: hours,
        createdAt: DateTime(2026),
      );
    }

    test('without a schedule, follows the open switch', () {
      expect(seller(isOpen: true).isEffectivelyOpen, isTrue);
      expect(seller(isOpen: false).isEffectivelyOpen, isFalse);
      expect(seller(isOpen: false).openStatusText, 'Closed');
    });

    test('is closed on a day the schedule marks closed', () {
      final allClosed = {
        for (final d in SellerModel.dayKeys)
          d: <String, dynamic>{
            'isOpen': false,
            'openFrom': '00:00',
            'openUntil': '23:59',
          },
      };
      expect(seller(isOpen: true, hours: allClosed).isEffectivelyOpen, isFalse);
    });

    test('converts old single time range into a weekly schedule', () {
      final s = SellerModel.fromMap('s', {
        'stallName': 'Old Stall',
        'openFrom': '09:00',
        'openUntil': '18:00',
      });
      expect(s.operatingHours!.length, 7);
      expect(s.operatingHours!['monday']!['openFrom'], '09:00');
    });

    test('formats 24h times for display', () {
      expect(SellerModel.formatDisplayTime('00:05'), '12:05 AM');
      expect(SellerModel.formatDisplayTime('13:30'), '1:30 PM');
      expect(SellerModel.formatDisplayTime('12:00'), '12:00 PM');
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:unimas_foodhub/models/menu_item_model.dart';
import 'package:unimas_foodhub/providers/cart_provider.dart';

MenuItemModel _item(String id, double price,
    {String sellerId = 'seller-a', int prepTime = 15}) {
  return MenuItemModel(
    id: id,
    sellerId: sellerId,
    name: 'Item $id',
    description: '',
    price: price,
    category: 'Rice',
    isAvailable: true,
    prepTime: prepTime,
    createdAt: DateTime(2026),
  );
}

void main() {
  group('CartProvider', () {
    late CartProvider cart;

    setUp(() => cart = CartProvider());

    test('starts empty', () {
      expect(cart.isEmpty, isTrue);
      expect(cart.itemCount, 0);
      expect(cart.totalAmount, 0);
      expect(cart.currentSellerId, isNull);
    });

    test('adds items and increases quantity for repeats', () {
      cart.addItem(_item('a', 8.5), 'seller-a', 'Stall A');
      cart.addItem(_item('a', 8.5), 'seller-a', 'Stall A');
      cart.addItem(_item('b', 2.5), 'seller-a', 'Stall A');

      expect(cart.items.length, 2);
      expect(cart.itemCount, 3);
      expect(cart.totalAmount, closeTo(19.5, 0.001));
      expect(cart.currentStallName, 'Stall A');
    });

    test('rejects items from a different stall', () {
      expect(cart.addItem(_item('a', 5), 'seller-a', 'Stall A'), isTrue);
      expect(cart.addItem(_item('x', 5), 'seller-b', 'Stall B'), isFalse);
      expect(cart.items.length, 1);
      expect(cart.currentSellerId, 'seller-a');
    });

    test('decrementing the last unit removes the item and frees the stall', () {
      cart.addItem(_item('a', 5), 'seller-a', 'Stall A');
      cart.addItem(_item('a', 5), 'seller-a', 'Stall A');

      cart.decrementItem('a');
      expect(cart.itemCount, 1);

      cart.decrementItem('a');
      expect(cart.isEmpty, isTrue);
      expect(cart.currentSellerId, isNull);
      expect(cart.addItem(_item('x', 5), 'seller-b', 'Stall B'), isTrue);
    });

    test('removeItem and clearCart empty the cart', () {
      cart.addItem(_item('a', 5), 'seller-a', 'Stall A');
      cart.addItem(_item('b', 5), 'seller-a', 'Stall A');

      cart.removeItem('a');
      expect(cart.items.single.menuItem.id, 'b');

      cart.clearCart();
      expect(cart.isEmpty, isTrue);
      expect(cart.currentStallName, isNull);
    });

    test('estimates preparation time from the slowest item', () {
      expect(cart.estimatedPrepMinutes, 0);
      cart.addItem(_item('tea', 2.5, prepTime: 3), 'seller-a', 'Stall A');
      expect(cart.estimatedPrepMinutes, 3);
      cart.addItem(_item('laksa', 9, prepTime: 15), 'seller-a', 'Stall A');
      cart.addItem(_item('laksa', 9, prepTime: 15), 'seller-a', 'Stall A');
      expect(cart.estimatedPrepMinutes, 15);
    });

    test('notifies listeners on change', () {
      var notified = 0;
      cart.addListener(() => notified++);
      cart.addItem(_item('a', 5), 'seller-a', 'Stall A');
      cart.clearCart();
      expect(notified, 2);
    });
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartState {
  final List<CartItem> items;
  final double totalPrice;

  CartState({required this.items, required this.totalPrice});
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState(items: [], totalPrice: 0.0));

  void addProduct(ProductModel product) {
    final updatedItems = List<CartItem>.from(state.items);
    final existingItemIndex =
        updatedItems.indexWhere((item) => item.product.id == product.id);

    if (existingItemIndex != -1) {
      // Product already in cart, increase quantity
      updatedItems[existingItemIndex].quantity++;
    } else {
      // Add new product to cart
      updatedItems.add(CartItem(product: product));
    }
    state = CartState(items: updatedItems, totalPrice: _calculateTotal(updatedItems));
  }

  void decreaseProduct(ProductModel product) {
    final updatedItems = List<CartItem>.from(state.items);
    final existingItemIndex =
        updatedItems.indexWhere((item) => item.product.id == product.id);

    if (existingItemIndex != -1) {
      if (updatedItems[existingItemIndex].quantity > 1) {
        updatedItems[existingItemIndex].quantity--;
      } else {
        updatedItems.removeAt(existingItemIndex);
      }
      state = CartState(items: updatedItems, totalPrice: _calculateTotal(updatedItems));
    }
  }

  void removeProduct(ProductModel product) {
     final updatedItems = state.items.where((item) => item.product.id != product.id).toList();
     state = CartState(items: updatedItems, totalPrice: _calculateTotal(updatedItems));
  }
  
  void clearCart() {
    state = CartState(items: [], totalPrice: 0.0);
  }

  double _calculateTotal(List<CartItem> items) {
    return items.fold(0.0, (total, item) => total + (item.product.price * item.quantity));
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

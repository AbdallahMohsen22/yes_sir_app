import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:yes_sir/models/one_service_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, ServiceModel> _cartItems = {};

  Map<String, ServiceModel> get getCartItems {
    return _cartItems;
  }

  // Add a service to the cart
  void addServiceToCart({required ServiceModel service}) {
    final serviceId = service.data?.id.toString() ?? const Uuid().v4();
    _cartItems.putIfAbsent(
      serviceId,
          () => ServiceModel(
        status: true,
        data: service.data!..quantity = 1, // Default quantity is 1
      ),
    );
    notifyListeners();
  }

  // Update the quantity of a service in the cart
  void updateQuantity({required String serviceId, required int quantity}) {
    if (_cartItems.containsKey(serviceId)) {
      _cartItems.update(
        serviceId,
            (service) => ServiceModel(
          status: true,
          data: service.data!..quantity = quantity,
        ),
      );
      notifyListeners();
    }
  }

  // Check if a service is already in the cart
  bool isServiceInCart({required String serviceId}) {
    return _cartItems.containsKey(serviceId);
  }

  // Calculate the total price of all services in the cart
  double getTotal() {
    double total = 0.0;

    _cartItems.forEach((key, service) {
      final price = service.data?.cities?.isNotEmpty == true
          ? (service.data!.cities![0].pivot?.price?.toDouble() ?? 0)
          : 0;
      final quantity = service.data?.quantity ?? 1;
      total += price * quantity;
    });
    return total;
  }

  // Get the total number of items in the cart
  int getTotalQuantity() {
    int total = 0;
    _cartItems.forEach((key, service) {
      total += service.data?.quantity ?? 1;
    });
    return total;
  }

  // Clear the cart
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Remove a service from the cart
  void removeService({required String serviceId}) {
    _cartItems.remove(serviceId);
    notifyListeners();
  }
}
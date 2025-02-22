import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:yes_sir/models/one_service_model.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  // Add a service to the cart
  void addService(ServiceModel service) {
    if (state is CartSuccess) {
      final currentServices = (state as CartSuccess).services;
      final existingServiceIndex =
      currentServices.indexWhere((s) => s.data?.id == service.data?.id);

      if (existingServiceIndex != -1) {
        // Service exists, update quantity
        final updatedServices = List<ServiceModel>.from(currentServices);
        updatedServices[existingServiceIndex].data?.quantity =
            (updatedServices[existingServiceIndex].data?.quantity ?? 1) +
                (service.data?.quantity ?? 1);
        emit(CartSuccess(updatedServices));
      } else {
        // New service
        final updatedServices = List<ServiceModel>.from(currentServices)
          ..add(service);
        emit(CartSuccess(updatedServices));
      }
    } else {
      // First service in cart
      emit(CartSuccess([service]));
    }
  }

  // Update the quantity of a service in the cart
  void updateQuantity(ServiceModel service, int change) {
    if (state is CartSuccess) {
      final currentServices =
      List<ServiceModel>.from((state as CartSuccess).services);
      final index =
      currentServices.indexWhere((s) => s.data?.id == service.data?.id);

      if (index != -1) {
        final newQuantity =
            (currentServices[index].data?.quantity ?? 1) + change;
        if (newQuantity > 0) {
          currentServices[index].data?.quantity = newQuantity;
          emit(CartSuccess(currentServices));
        }
      }
    }
  }

  // Remove a service from the cart
  void removeService(ServiceModel service) {
    if (state is CartSuccess) {
      final updatedServices =
      List<ServiceModel>.from((state as CartSuccess).services)
        ..removeWhere((s) => s.data?.id == service.data?.id);
      emit(CartSuccess(updatedServices));
    }
  }

  // Calculate the total price of all services in the cart
  String get totalPrice {
    if (state is CartSuccess) {
      double total = 0;
      for (var service in (state as CartSuccess).services) {
        // Assuming the price is stored in the first city's pivot
        double price = service.data?.cities?.isNotEmpty == true
            ? (service.data!.cities![0].pivot?.price?.toDouble() ?? 0)
            : 0;
        int quantity = service.data?.quantity ?? 1;
        total += price * quantity;
      }
      return total.toStringAsFixed(2);
    }
    return '0.00';
  }

  // Clear the cart
  void clearCart() async {
    final box = await Hive.openBox('cartBox');
    box.clear();
    emit(const CartSuccess([]));
  }

  // Load the cart from Hive storage
  Future<void> loadCartFromStorage() async {
    final box = await Hive.openBox('cartBox');
    final cartItems = box.get('cartItems') as List<ServiceModel>? ?? [];
    emit(CartSuccess(cartItems));
  }

  // Save the cart to Hive storage
  Future<void> saveCartToStorage() async {
    if (state is CartSuccess) {
      final box = await Hive.openBox('cartBox');
      await box.put('cartItems', (state as CartSuccess).services);
    }
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yes_sir/cubits/cart_cubit/cart_cubit.dart';
import 'package:yes_sir/models/one_service_model.dart';

Widget buildAddToCartButton(BuildContext context, ServiceModel product) {
  return IconButton(
    icon: const Icon(Icons.add_shopping_cart),
    onPressed: () {
      context.read<CartCubit>().addService(product);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added to cart'),
          duration: Duration(seconds: 1),
        ),
      );
    },
  );
}

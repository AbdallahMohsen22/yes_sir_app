import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yes_sir/cubits/make_order/make_order_cuibt.dart';

import '../../cubits/make_order/make_order_state.dart';

class ReservationDetails extends StatelessWidget {
  const ReservationDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Make Order')),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is OrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Order Created Successfully!')),
            );
          } else if (state is OrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.error}')),
            );
          }
        },
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: ElevatedButton(
              onPressed: () {
                context.read<OrderCubit>().makeOrder(
                  tradeId: 1,
                  clientId: 2,
                  note: "fkdjfsd sjfks",
                  services: [
                    {"service_id": 1, "price": 204, "quantity": 1},
                    {"service_id": 2, "price": 111, "quantity": 1},
                  ],
                );
              },
              child: const Text('Place Order'),
            ),
          );
        },
      ),
    );
  }
}

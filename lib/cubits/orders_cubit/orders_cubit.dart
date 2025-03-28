import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/one_available_order.dart';
import '../../models/all_orders_model.dart';
import '../../models/one_order_model.dart';
import '../../services/orders_services.dart';
import '../../shared/shared/Network/end_points.dart';


part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial());

  Future<void> getAllOrderes() async {
    try {
      emit(GetOrdersLoading());
      final allOrders = await fetchAllOrders();
      emit(GetOrdersSuccess(allOrders));
    } catch (e) {
      emit(GetOrdersFaluire(e.toString()));
    }
  }


  ////////////////////////////////////////////////////////////
  ///client
  Future<void> getOneOrdere(int orderID) async {
    try {
      emit(GetOneOrderLoading());
      final order = await fetchOrder(orderID);
      emit(GetOneOrderSuccess(order));
    } catch (e,stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(GetOneOrderFaluire(e.toString()));
    }
  }
  ////////////////////////////////////////////////////////////
///worker
  Future<void> getOneAvailableOrder(int orderID) async {
    try {
      emit(GetOneAvailableOrderLoading());
      final order = await fetchAvailableOrder(orderID);
      emit(GetOneAvailableOrderSuccess(order));
    } catch (e,stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(GetOneAvailableOrderFaluire(e.toString()));
    }
  }
  ////////////////////////////////////////////////////////////
  Future<void> getAcceptedOrdersWorker() async {
    try {
      emit(GetOrdersLoading());
      final allOrders = await fetchAllOrders();
      emit(GetOrdersSuccess(allOrders));
    } catch (e) {
      emit(GetOrdersFaluire(e.toString()));
    }
  }
  ////////////////////////////////////////////////////////////
  Future<void> getOneAcceptedOrder(int orderID) async {
    try {
      emit(GetOneOrderLoading());
      final order = await fetchAcceptedOrder(orderID);
      emit(GetOneOrderSuccess(order));
    } catch (e,stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(GetOneOrderFaluire(e.toString()));
    }
  }
  ////////////////////////////////////////////////////////////

  Future<void> deleteOrder(int orderID) async {
    try {
      String? token;
      await SharedPreferences.getInstance().then((value) {
        token = value.getString("token");
      });
      final url = Uri.parse("$BASE_URL/close-order/$orderID");
      final response = await http.post(url, headers: {
        "Accept": "application/json",
        'Authorization': 'Bearer $token'
      });
      final responseBody = jsonDecode(response.body);
      if (responseBody['code'] == 403) {
        emit(DeleteOrderFaluire(responseBody['msg']));
      }
      if (response.statusCode != 200) {
        throw Exception("Failed to delete order");
      }
      if (responseBody['code'] == 201) {
        emit(DeleteOrderSuccess("Order Deleted Succefully"));
      }
    } catch (e) {
      emit(DeleteOrderFaluire(e.toString()));
    }
  }
}

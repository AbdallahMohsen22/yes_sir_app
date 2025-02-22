import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/one_service_model.dart';
import '../../services/get_one_product_service.dart';


part 'get_one_product_state.dart';

class GetOneProductCubit extends Cubit<GetOneProductState> {
  GetOneProductCubit() : super(GetOneProductInitial());

  Future<void> getOneProduct(String productID,String cityID) async {
    try {
      emit(GetOneProductLoading());

      final product = await fetchOneProduct(productID,cityID);
      emit(GetOneProductSuccess(product: product));
    } catch (error) {
      emit(GetOneProductFaluire(errMessage: error.toString()));
    }
  }
}

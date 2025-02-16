import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';


import '../../models/sub_categories.dart';
import '../../models/sub_products_model.dart';
import '../../services/get_sub_categories_service.dart';

part 'get_sub_categories_state.dart';

class GetSubCategoriesCubit extends Cubit<GetSubCategoriesState> {
  GetSubCategoriesCubit() : super(GetSubCategoriesInitial());
  Future<void> getSubCategoreis(int subNumber, int? cityID) async {
    try {
      emit(GetSubCategoriesLoading());
      final subCategories = await fecthSubCategories(subNumber,cityID);
      emit(GetSubCategoriesSuccess(subCategories: subCategories));
    } catch (error) {
      emit(GetSubCategoriesFaluire(error.toString()));
    }
  }
}

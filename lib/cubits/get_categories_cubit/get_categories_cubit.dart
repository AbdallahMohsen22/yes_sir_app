import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/all_categories_model.dart';
import '../../services/get_all_categories_sevice.dart';


part 'get_categories_state.dart';

class GetCategoriesCubit extends Cubit<GetCategoriesState> {
  GetCategoriesCubit() : super(GetCategoriesInitial());

  Future<void> getCategories() async {
    try {
      emit(GetCategoriesLoaging());

      final categories = await fetchCategories();
      emit(GetCategoriesSuccess(categories));
    } catch (error) {
      emit(GetCategoriesFaluire(error.toString()));
    }
  }
}

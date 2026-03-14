import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/fallback_store.dart';
import '../../../shared/models/category_bundle.dart';
import '../../../shared/models/category_group_model.dart';
import '../../../shared/models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<CategoryBundle> getCategoryBundle() async {
    try {
      final responses = await Future.wait([
        _apiClient.get('/category-groups'),
        _apiClient.get('/categories'),
      ]);
      final groups = (responses[0] as List<dynamic>)
          .map(
            (item) => CategoryGroupModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
      final categories = (responses[1] as List<dynamic>)
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return CategoryBundle(groups: groups, categories: categories);
    } on ApiException catch (error) {
      if (AppConfig.enableOfflineFallback && error.isNetworkError) {
        return FallbackStore.instance.categoryBundle();
      }
      rethrow;
    }
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(apiClientProvider)),
);

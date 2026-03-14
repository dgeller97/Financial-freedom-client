import 'category_group_model.dart';
import 'category_model.dart';

class CategoryBundle {
  const CategoryBundle({required this.groups, required this.categories});

  final List<CategoryGroupModel> groups;
  final List<CategoryModel> categories;
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.categoryGroupId,
    required this.name,
    required this.kind,
  });

  final String id;
  final String categoryGroupId;
  final String name;
  final String kind;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'].toString(),
      categoryGroupId: (json['categoryGroupId'] ?? json['category_group_id'])
          .toString(),
      name: json['name'].toString(),
      kind: (json['kind'] ?? 'expense').toString(),
    );
  }
}

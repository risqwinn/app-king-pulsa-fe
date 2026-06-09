class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String? icon;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    required this.isActive,
  });

  // URL icon dari Laravel storage
  String? get iconUrl =>
      icon != null ? 'http://127.0.0.1:8000/storage/$icon' : null;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'],
    name: json['name'],
    slug: json['slug'],
    icon: json['icon'],
    isActive: json['is_active'] == true || json['is_active'] == 1,
  );
}

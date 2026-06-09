class OperatorModel {
  final int id;
  final String name;
  final String code;
  final String logo;
  final bool isActive;

  OperatorModel({
    required this.id,
    required this.name,
    required this.code,
    required this.logo,
    required this.isActive,
  });

  factory OperatorModel.fromJson(Map<String, dynamic> json) => OperatorModel(
    id: json['id'],
    name: json['name'],
    code: json['code'],
    logo: json['logo'] ?? '',
    isActive: json['is_active'] == true || json['is_active'] == 1,
  );
}

class QuickLinkModel {
  final String id;
  final String title;
  final String? titleAr;
  final String description;
  final String? descriptionAr;
  final String url;
  final String icon;
  final DateTime createdAt;

  QuickLinkModel({
    required this.id,
    required this.title,
    this.titleAr,
    required this.description,
    this.descriptionAr,
    required this.url,
    required this.icon,
    required this.createdAt,
  });

  factory QuickLinkModel.fromJson(Map<String, dynamic> json) {
    return QuickLinkModel(
      id: json['id'],
      title: json['title'],
      titleAr: json['title_Ar'],
      description: json['description'],
      descriptionAr: json['description_Ar'],
      url: json['url'],
      icon: json['icon'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'title_Ar': titleAr,
      'description': description,
      'description_Ar': descriptionAr,
      'url': url,
      'icon': icon,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

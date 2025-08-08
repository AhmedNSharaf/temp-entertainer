class SlideBarModel {
  final int id;
  final String title;
  final String? titleAr;
  final String description;
  final String? descriptionAr;
  final String url;
  final String icon;
  final DateTime createdAt;

  SlideBarModel({
    required this.id,
    required this.title,
    this.titleAr,
    required this.description,
    this.descriptionAr,
    required this.url,
    required this.icon,
    required this.createdAt,
  });

  factory SlideBarModel.fromJson(Map<String, dynamic> json) {
    return SlideBarModel(
      id: json['id'] as int,
      title: json['title'] as String,
      titleAr: json['title_Ar'] as String?,
      description: json['description'] as String,
      descriptionAr: json['description_Ar'] as String?,
      url: json['url'] as String,
      icon: json['icon'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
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

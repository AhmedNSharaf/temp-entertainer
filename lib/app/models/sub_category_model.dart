class SubCategoryModel {
  final int id;
  final String name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final String? phone;
  final String? email;
  final String? website;
  final String? longDescription;
  final bool featured;
  final bool newArrival;
  final String? saveUpTo;
  final String? image;
  final String? location;
  final double latitude;
  final double longitude;
  final int categoryId;

  SubCategoryModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.description,
    this.descriptionAr,
    this.phone,
    this.email,
    this.website,
    this.longDescription,
    required this.featured,
    required this.newArrival,
    this.saveUpTo,
    this.image,
    this.location,
    required this.latitude,
    required this.longitude,
    required this.categoryId,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: json['id'],
      name: json['name'],
      nameAr: json['name_Ar'],
      description: json['description'],
      descriptionAr: json['description_Ar'],
      phone: json['phone'],
      email: json['email'],
      website: json['website'],
      longDescription: json['longDescription'],
      featured: json['featured'] ?? false,
      newArrival: json['newArrival'] ?? false,
      saveUpTo: json['saveupto'],
      image: json['image'],
      location: json['location'],
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      categoryId: json['categoryId'],
    );
  }
}

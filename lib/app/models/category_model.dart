import 'sub_category_model.dart';

class CategoryModel {
  final int id;
  final String name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final String? image;
  final List<SubCategoryModel> subCategories;

  CategoryModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.description,
    this.descriptionAr,
    this.image,
    required this.subCategories,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'],
      nameAr: json['name_Ar'],
      description: json['description'],
      descriptionAr: json['description_Ar'],
      image: json['image'],
      subCategories: (json['subCategories'] != null)
          ? (json['subCategories'] as List)
              .map((e) => SubCategoryModel.fromJson(e))
              .toList()
          : [],
    );
  }
}

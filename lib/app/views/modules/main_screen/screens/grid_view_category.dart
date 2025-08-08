import 'package:enter_tainer/app/controllers/category_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'details_grid_view.dart';

class MainGridViewCategory extends StatelessWidget {
  final CategoryController controller = Get.put(CategoryController());

  MainGridViewCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildShimmerLoading();
      }

      if (controller.error.isNotEmpty) {
        return Center(child: Text('حدث خطأ: ${controller.error}'));
      }

      if (controller.categories.isEmpty) {
        return const Center(child: Text('لا توجد فئات متاحة حالياً'));
      }

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        // padding: const EdgeInsets.all(2),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 1,
          crossAxisSpacing: 1,
          childAspectRatio: 0.9,
        ),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final category = controller.categories[index];

          return Card(
            elevation: 1.5,
            color: Colors.white,
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            child: InkWell(
              onTap: () {
                // تجهيز بيانات الساب كاتيجوري لتمريرها للصفحة التالية
                final subCategoriesData =
                    category.subCategories.map((subCat) {
                      return {
                        "id": subCat.id,
                        "name": subCat.name,
                        "description": subCat.description ?? "",
                        "image":
                            "http://194.164.201.35:5000${subCat.image ?? ""}",
                        "categoryId": subCat.categoryId,
                        "location": subCat.location ?? "غير محدد",
                        "cuisine": "متنوع",
                        "rating": 4.0,
                        "isFeatured": subCat.featured,
                        "monthlyOffer": false,
                        "delivery": true,
                        "deliveryOnly": false,
                        "distance": 5.0,
                      };
                    }).toList();

                Get.to(
                  () => DetailsGridView(
                    label: category.name,
                    subCategories: subCategoriesData,
                    categoryId: category.id,
                  ),
                );
              },
              // borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: NetworkImage(
                      category.image ??
                          "https://img.icons8.com/color/48/food.png",
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        category.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildShimmerLoading() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.65,
      ),
      itemCount: 8, // عرض 8 عناصر شيمر كمثال
      itemBuilder: (context, index) {
        return Card(
          elevation: 3,
          color: Colors.white,
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              children: [
                const SizedBox(height: 8),
                CircleAvatar(radius: 20, backgroundColor: Colors.grey[300]),
                const SizedBox(height: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Container(
                          height: 12,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 12,
                          width: double.infinity * 0.7,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';

import '../../../controllers/category_controller.dart';

class ImageSlider extends StatefulWidget {
  const ImageSlider({super.key});

  @override
  State<ImageSlider> createState() => _ImageSliderState();
}

class _ImageSliderState extends State<ImageSlider> {
  final CategoryController controller = Get.put(CategoryController());

  int _current = 0;
  final CarouselSliderController _controller = CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Show loading indicator
      if (controller.isLoadingBar.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // Check if slidebarItems is empty (not quickLinkItems!)
      if (controller.slidebarItems.isEmpty) {
        debugPrint('❌ slidebarItems is empty');
        debugPrint('Sidebar Items: ${controller.slidebarItems}');
        return const Center(
          child: Text(
            'لا توجد بيانات لعرضها',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        );
      }

      return Column(
        children: [
          CarouselSlider.builder(
            // Use slidebarItems (not quickLinkItems!)
            itemCount: controller.slidebarItems.length,
            itemBuilder: (context, index, realIndex) {
              final imgUrl = controller.slidebarItems[index].icon;
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'http://194.164.201.35:5000${imgUrl ?? ''}', // Fixed URL
                  fit: BoxFit.cover,
                  width: double.infinity,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              );
            },
            carouselController: _controller,
            options: CarouselOptions(
              height: Get.height * 0.3,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: .9,
              onPageChanged: (index, reason) {
                setState(() {
                  _current = index;
                });
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: controller.slidebarItems.asMap().entries.map((entry) {
              bool isActive = _current == entry.key;
              return GestureDetector(
                onTap: () => _controller.animateToPage(
                  entry.key,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.ease,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isActive ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: isActive ? Colors.amber : Colors.grey[400],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    });
  }
}
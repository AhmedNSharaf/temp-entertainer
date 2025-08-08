import 'package:enter_tainer/app/views/modules/main_screen/screens/grid_view_category.dart';
import 'package:enter_tainer/app/views/modules/main_screen/widgets/tab_category.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neuss_utils/utils/constants.dart';
import '../../../controllers/app_controller.dart';
import '../../widgets/Home/img_slider.dart';
import '../../widgets/Home/more_3rood.dart';
import '../../widgets/Home/story_viewer.dart';
import '../others/base_main_screen.dart';

class MainScreen extends GetView<AppController> {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseMainScreen(
      title: "home".tr, // ← استخدم الترجمة هنا
      preferredAppBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
      ),
      // drawer: const MyDrawer(),
      child: SingleChildScrollView(
        child: Column(
          children: [
            TopCategoryList(),
            vSpace8,
            ImageSlider(),
            vSpace8,
            MainGridViewCategory(),
            vSpace8,

            VideoSlider(),

            OffersSection(
              sectionTitle: 'latest_offers'.tr, // ← استخدم الترجمة
            ),

            OffersSection(
              sectionTitle: 'monthly_offers'.tr, // ← استخدم الترجمة
              offers: monthlyOffers,
              onIconTap: () {
                // Get.to(...);
              },
            ),
          ],
        ),
      ),
    );
  }
}

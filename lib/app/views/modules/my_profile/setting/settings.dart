import 'package:enter_tainer/app/controllers/auth_controller.dart';
import 'package:enter_tainer/app/views/modules/my_profile/setting/logout_utils.dart';
import 'package:enter_tainer/app/views/modules/my_profile/setting/products.dart';
import 'package:enter_tainer/app/views/modules/my_profile/setting/widgets/countries_bottom_sheet.dart';
import 'package:enter_tainer/app/views/modules/my_profile/setting/widgets/setting_item.dart';
import 'package:enter_tainer/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../controllers/notification_controller.dart';
import 'about_us_info_screen.dart';
import 'add_new_card_screen.dart';
import 'discount_history.dart';
import 'email_preferences.dart';
import 'help_and_support_screen.dart';
import 'my_family.dart';
import 'my_friends.dart';
import 'orders.dart';

class Settings extends StatelessWidget {
  Settings({super.key});

  final NotificationController controller = Get.put(
    NotificationController(),
    permanent: true,
  );

  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 244, 244, 244),
      appBar: AppBar(
        title: Text(
          'settings'.tr,
          style: TextStyle(
            color: Colors.white,
            fontFamily: GoogleFonts.cairo().fontFamily,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.appMainColor,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
            onPressed: () => Get.back(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),

            SettingItem(
              title: 'language'.tr,
              subtitle: Get.locale?.languageCode == 'ar' ? 'عربي' : 'English',
              hasSwitch: false,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => const CountriesBottomSheet(),
                );
              },
            ),
            SettingItem(
              title: 'location'.tr,
              subtitle: 'uae_location'.tr,
              hasSwitch: false,
              onTap: () {},
            ),
            SettingItem(title: 'my_account'.tr, hasSwitch: false, onTap: () {}),
            SettingItem(
              title: 'wallet'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => AddNewCardScreen()),
            ),
            const SizedBox(height: 40),

            SettingItem(
              title: 'my_family'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => MyFamily()),
            ),
            SettingItem(
              title: 'my_friends'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => MyFriends()),
            ),
            const SizedBox(height: 40),

            SettingItem(
              title: 'products'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => Products()),
            ),
            SettingItem(title: 'analytics'.tr, hasSwitch: false, onTap: () {}),
            SettingItem(title: 'import_ops'.tr, hasSwitch: false, onTap: () {}),
            SettingItem(
              title: 'discount_history'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => DiscountHistory()),
            ),
            SettingItem(
              title: 'orders'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => Orders()),
            ),
            SettingItem(title: 'bookings'.tr, hasSwitch: false, onTap: () {}),
            const SizedBox(height: 40),

            GetBuilder<NotificationController>(
              builder:
                  (_) => SettingItem(
                    title: 'notifications'.tr,
                    hasSwitch: true,
                    value: controller.notificationsEnabled,
                    onSwitchChanged: (value) {
                      controller.toggleNotifications();
                    },
                  ),
            ),
            SettingItem(
              title: 'email_preferences'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => EmailPreferencesScreen()),
            ),
            const SizedBox(height: 40),

            SettingItem(
              title: 'how_it_works'.tr,
              hasSwitch: false,
              onTap: () {},
            ),
            SettingItem(
              title: 'help_support'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => HelpAndSupportScreen()),
            ),
            SettingItem(
              title: 'about_us'.tr,
              hasSwitch: false,
              onTap: () => Get.to(() => AboutUsInfoScreen()),
            ),
            const SizedBox(height: 40),

            SettingItem(
              title: 'logout'.tr,
              hasSwitch: false,
              textColor: Colors.red,
              onTap: () => showLogoutDialog(context),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CountriesBottomSheet extends StatefulWidget {
  const CountriesBottomSheet({super.key});

  @override
  State<CountriesBottomSheet> createState() => _CountriesBottomSheetState();
}

class _CountriesBottomSheetState extends State<CountriesBottomSheet> {
  String selectedLanguage =
      Get.locale?.languageCode == 'en' ? 'English' : 'العربية';

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'search_by_location'.tr,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: GoogleFonts.cairo().fontFamily,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black87),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),

          // English Option
          ListTile(
            onTap: () {
              setState(() {
                selectedLanguage = 'English';
              });
              Get.updateLocale(const Locale('en', 'US'));
            },
            title: Row(
              mainAxisAlignment:
                  isArabic ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/Flag_of_Jordan.png',
                  width: 32,
                  height: 32,
                ),
                const SizedBox(width: 10),
                Text(
                  'language_english'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: GoogleFonts.cairo().fontFamily,
                  ),
                ),
                const Spacer(),
                if (selectedLanguage == 'English')
                  const Icon(
                    Icons.check_circle,
                    color: Color.fromARGB(255, 45, 0, 221),
                  ),
              ],
            ),
          ),

          const Divider(),

          // Arabic Option
          ListTile(
            onTap: () {
              setState(() {
                selectedLanguage = 'العربية';
              });
              Get.updateLocale(const Locale('ar', 'EG'));
            },
            title: Row(
              mainAxisAlignment:
                  isArabic ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/Flag_of_Jordan.png',
                  width: 32,
                  height: 32,
                ),
                const SizedBox(width: 10),
                Text(
                  'language_arabic'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: GoogleFonts.cairo().fontFamily,
                  ),
                ),
                const Spacer(),
                if (selectedLanguage == 'العربية')
                  const Icon(
                    Icons.check_circle,
                    color: Color.fromARGB(255, 45, 0, 221),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

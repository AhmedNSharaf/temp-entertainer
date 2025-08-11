import 'package:enter_tainer/app/controllers/auth_controller.dart';
import 'package:enter_tainer/app/models/quick_link_model.dart';
import 'package:enter_tainer/core/services/category_service.dart';
import 'package:get/get.dart';
import 'package:neuss_utils/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/repositories/api_service.dart';
import '../models/category_model.dart';
import '../models/slide_bar_model.dart';

class CategoryController extends GetxController {
  var categories = <CategoryModel>[].obs;
  var isLoading = false.obs;
  var error = ''.obs;
  var slidebarItems = <SlideBarModel>[].obs;
  var quickLinkItems = <QuickLinkModel>[].obs;
  var isLoadingBar = true.obs;
  var isLoadingQuickLik = true.obs;

  @override
  void onInit() {
    super.onInit();
    debugPrefs();
    loadCategories();
    fetchSidebarItems();
    fetchQuickLinkItems();
  }

  Future<void> fetchSidebarItems() async {
    // ✅ Check if already loaded
    if (slidebarItems.isNotEmpty) {
      mPrint('✅ Sidebar items already loaded in memory');
      isLoadingBar.value = false;
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        mPrint('❌ No token found');
        isLoadingBar.value = false;
        return;
      }

      final result = await ApiService.getSideBarLink(token);
      slidebarItems.assignAll(result);
      mPrint('📥 Sidebar items fetched: ${slidebarItems.length}');
    } catch (e) {
      mPrint('❌ Failed to fetch sidebar items: $e');
    } finally {
      isLoadingBar.value = false;
    }
  }

  Future<void> fetchQuickLinkItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        mPrint('❌ No token found');
        isLoadingQuickLik.value = false;
        return;
      }

      final result = await ApiService.getQuickLink(token);
      quickLinkItems.assignAll(result);
    } catch (e) {
      mPrint('❌ Failed to fetch sidebar items: $e');
    } finally {
      isLoadingQuickLik.value = false;
    }
  }

  Future<void> loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    // AuthController authController = Get.find<AuthController>();
    // await authController.refreshToken();
    final token = prefs.getString('token'); // ✅ بدل 'token' بـ 'access_token'

    if (token == null) {
      mPrint('❌ No token found in SharedPreferences');
      return;
    }

    fetchCategories();
  }

  void debugPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    mPrint('📦 SharedPreferences keys: $keys');
    mPrint('🔑 token: ${prefs.getString('token')}');
  }

  void fetchCategories() async {
    try {
      isLoading.value = true;
      error.value = '';

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      mPrint('📤 Token used: $token');

      if (token == null || token.isEmpty) {
        final msg = '❌ No token found in SharedPreferences';
        mPrint(msg);
        throw Exception(msg);
      }
      mPrint('📤 Tokenس used: $token');

      final result = await CategoryService.fetchCategories(token);
      categories.value = result;
    } catch (e, stack) {
      error.value = e.toString();
      mPrint('❌ Error fetching categories: $e');
      mPrint('🧱 Stacktrace: $stack');
    } finally {
      isLoading.value = false;
    }
  }
}

import 'dart:convert';

import 'package:enter_tainer/app/views/modules/auth/verify_forget_pass_otp.dart';
import 'package:enter_tainer/app/views/modules/provider_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neuss_utils/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enter_tainer/core/routes/app_pages.dart';
import 'package:enter_tainer/core/services/auth_service.dart';
import 'package:enter_tainer/app/views/modules/auth/otp_verify_screen.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;
  final Rxn<Map<String, dynamic>> currentUser = Rxn<Map<String, dynamic>>();
  final RxBool isResending = false.obs;

  final RxString userEmail = ''.obs;
  final RxString userName = ''.obs;
  // لتخزين نوع المستخدم
  final RxString userRole = ''.obs;

  void _showLoadingDialog() {
    if (!Get.isDialogOpen!) {
      Get.dialog(
        AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('يرجى الانتظار...', style: TextStyle(fontSize: 16)),
            ],
          ),
        ),
        barrierDismissible: false,
      );
    }
  }

  void _hideLoadingDialog() {
    try {
      if (Get.isDialogOpen!) {
        Get.back();
      }
    } catch (e) {
      print('Error hiding loading dialog: $e');
    }
  }

  Future<void> registerUser({
    required String username,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      isLoading.value = true;
      _showLoadingDialog();

      final response = await _authService.registerUser(
        username: username,
        email: email,
        password: password,
        role: role,
      );

      // طباعة الاستجابة بالكامل
      mPrint("🔁 Full Response from registerUser: $response");

      if (response is bool && response == true) {
        userEmail.value = email;
        userName.value = username;
        userRole.value = role;

        // طباعة القيم بعد الحفظ
        mPrint("✅ User Registered Successfully:");
        mPrint("📧 Email: $email");
        mPrint("👤 Username: $username");
        mPrint("🎭 Role: $role");

        await _saveUserData(email, username, userRole.value);

        Get.snackbar(
          'تم التسجيل',
          'تم التسجيل بنجاح. قم بتأكيد OTP.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.to(() => OTPVerifyPage(email: email, username: username));
      } else if (response is Map && response['error'] == 'conflict_error') {
        _hideLoadingDialog();
        Get.snackbar(
          'البريد مستخدم',
          response['message'] ?? 'هذا البريد الإلكتروني مستخدم بالفعل',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );

        mPrint("⚠️ Conflict Error: ${response['message']}");
      } else {
        Get.snackbar(
          'فشل التسجيل',
          'تحقق من البيانات أو حاول لاحقاً.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        mPrint("❌ Registration failed. Response: $response");
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ غير متوقع',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      mPrint('🚨 Exception during registration: $e');
    } finally {
      isLoading.value = false;
      _hideLoadingDialog();
    }
  }

  Future<void> verifyOtp(String email, String username, String otp) async {
    try {
      isLoading.value = true;
      _showLoadingDialog();

      final verified = await _authService.verifyOtp(email: email, otp: otp);

      if (verified) {
        Get.snackbar(
          'تم التفعيل',
          'تم تفعيل الحساب بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        // ✅ حفظ البريد الإلكتروني واليوزر نيم المدخل
        userEmail.value = email;
        userName.value = username; // استخدام اليوزر نيم المدخل

        await _saveUserData(
          email,
          username,
          userRole.value,
        ); // ✅ تمرير اليوزر نيم

        // في حالة نوع مستخدم غير معروف، انتقل للصفحة الافتراضية
        Get.offAllNamed(Routes.LOGIN);
      } else {
        Get.snackbar(
          'فشل التفعيل',
          'OTP غير صحيح أو منتهي',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ غير متوقع',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('OTP verify error: $e');
    } finally {
      isLoading.value = false;
      _hideLoadingDialog();
    }
  }

  Future<void> resendOtp(String email) async {
    try {
      isResending.value = true;

      final success = await _authService.resendOtp(email: email);

      if (success) {
        Get.snackbar(
          'تم الإرسال',
          'تم إعادة إرسال رمز OTP بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'فشل الإرسال',
          'فشل في إعادة إرسال رمز OTP، حاول مرة أخرى',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'خطأ في الاتصال',
        'تحقق من اتصال الإنترنت وحاول مرة أخرى',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('Resend OTP error: $e');
    } finally {
      isResending.value = false;
    }
  }

  String _extractUsernameFromEmail(String email) {
    return email.split('@').first;
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;

      final response = await _authService.loginUser(
        email: email,
        password: password,
      );
      mPrint("Response from loginUser: $response");

      if (response != null) {
        mPrint("✅ Raw Response Body: ${jsonEncode(response)}");
        print("✅ Raw Response Body: $response");
        print("✅ Token: ${response['token']}");
        print("✅ User: ${response['user']}");

        final user = response['user'];
        final token = response['token'];
        final refreshToken = response['refreshToken'];

        currentUser.value = user;
        isLoggedIn.value = true;
        userEmail.value = email;

        // ✅ الحصول على نوع المستخدم من الـ response
        String userType = '';
        if (user != null &&
            user['group'] != null &&
            user['group']['name'] != null) {
          userType = user['group']['name'];
        }

        // ✅ محاولة الحصول على اليوزر نيم من رد السيرفر أولاً
        String usernameFromResponse = '';
        if (user != null && user['username'] != null) {
          usernameFromResponse = user['username'];
        }
        mPrint("Token12 : $token");

        // إذا لم نحصل على اليوزر نيم من السيرفر، نستخدم المحفوظ مسبقاً
        if (usernameFromResponse.isNotEmpty) {
          userName.value = usernameFromResponse;
          await _saveUserData(email, usernameFromResponse, userType);
          mPrint("Token11 : $token");
        } else {
          // إذا لم نجد اليوزر نيم، نحاول الحصول عليه من المحفوظ مسبقاً
          String? savedUsername = await getSavedUserName();
          if (savedUsername != null && savedUsername.isNotEmpty) {
            userName.value = savedUsername;
          } else {
            // كحل أخير، نقوم باستخراجه من الإيميل
            userName.value = _extractUsernameFromEmail(email);
            await _saveUserData(email, userName.value, userType);
          }
        }

        await _saveTokens(token, refreshToken);
        mPrint('✅ Tokens saved: $token');

        // ✅ حفظ نوع المستخدم
        // await _saveUserType(userType);
        Get.snackbar(
          'تم تسجيل الدخول',
          'مرحباً ${userName.value}',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        if (userType.toLowerCase() == 'customer') {
          Get.offAllNamed(Routes.HOME);
        } else if (userType.toLowerCase() == 'provider') {
          Get.offAll(ProviderScreen());
        } else {
          Get.offAllNamed(Routes.HOME);
        }

        return true;
      } else {
        Get.snackbar(
          'فشل تسجيل الدخول',
          'تحقق من البريد الإلكتروني أو كلمة المرور',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'خطأ في الاتصال',
        'تحقق من اتصال الإنترنت وحاول مرة أخرى',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('Login error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout([String? email]) async {
    try {
      isLoading.value = true;
      _showLoadingDialog();

      String emailToUse = email ?? userEmail.value;

      if (emailToUse.isEmpty && currentUser.value != null) {
        emailToUse = currentUser.value!['email'] ?? '';
      }

      if (emailToUse.isEmpty) {
        emailToUse = await getSavedUserEmail() ?? '';
      }

      Map<String, dynamic>? logoutResponse;
      bool logoutSuccess = false;

      if (emailToUse.isNotEmpty) {
        try {
          logoutResponse = await _authService.logoutUser(emailToUse);
          logoutSuccess =
              logoutResponse != null && logoutResponse['message'] != null;
        } catch (e) {
          logoutSuccess = false;
        }
      } else {
        print('No email found, performing local logout only');
        logoutSuccess = true;
      }

      await _clearUserData();

      if (logoutSuccess) {
        String message = 'تم تسجيل الخروج بنجاح';

        if (logoutResponse != null && logoutResponse['message'] != null) {
          message = logoutResponse['message'];
        }

        Get.snackbar(
          'تم تسجيل الخروج',
          message,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'تم تسجيل الخروج',
          'تم تسجيل الخروج محلياً (فشل الاتصال بالخادم)',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }

      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      print('Logout error: $e');

      await _clearUserData();

      Get.snackbar(
        'تم تسجيل الخروج',
        'تم تسجيل الخروج محلياً (حدث خطأ في الاتصال)',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      Get.offAllNamed(Routes.LOGIN);
    } finally {
      isLoading.value = false;
      _hideLoadingDialog();
      _ensureDialogsClosed();
    }
  }

  Future<void> _clearUserData() async {
    currentUser.value = null;
    isLoggedIn.value = false;
    userEmail.value = '';
    userName.value = ''; // ✅ مسح اليوزر نيم أيضاً
    await _clearTokens();
    await _clearUserEmail();
    await _clearUserName(); // ✅ مسح اليوزر نيم من التخزين
  }

  void _ensureDialogsClosed() {
    try {
      while (Get.isDialogOpen!) {
        Get.back();
      }
    } catch (e) {
      print('Error closing dialogs: $e');
    }
  }

  Future<void> forceLogout() async {
    try {
      isLoading.value = false;
      _hideLoadingDialog();
      _ensureDialogsClosed();

      await _clearUserData();
      Get.snackbar(
        'تم تسجيل الخروج',
        'تم تسجيل الخروج بنجاح',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      print('Force logout error: $e');
    }
  }

  Future<void> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      _showLoadingDialog();
      await Future.delayed(const Duration(seconds: 1));
      Get.snackbar(
        'غير متوفر حالياً',
        'تسجيل الدخول بالهاتف غير متوفر في الوقت الحالي\nيرجى استخدام البريد الإلكتروني',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ غير متوقع',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('Login with phone error: $e');
    } finally {
      isLoading.value = false;
      _hideLoadingDialog();
    }
  }

  bool get isUserLoggedIn => isLoggedIn.value;
  Map<String, dynamic>? get getUserData => currentUser.value;
  String get getCurrentUserEmail => userEmail.value;
  String get getCurrentUserName => userName.value; // ✅ إضافة getter لليوزر نيم

  Future<void> _saveTokens(String token, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('refreshToken', refreshToken);
  }

  Future<void> _clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('refreshToken');
  }

  Future<String?> getSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    mPrint('📦 token: ${prefs.getString('token')}');
    mPrint('📦 refreshToken: ${prefs.getString('refreshToken')}');
    return prefs.getString('token'); // بدل refreshToken
  }

  // ✅ تحديث دالة حفظ البريد والاسم
  Future<void> _saveUserData(
    String email,
    String username,
    String userType,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_name', username);
    await prefs.setString('user_type', userType);
  }

  Future<String?> getSavedUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  // ✅ دالة جديدة للحصول على اليوزر نيم المحفوظ
  Future<String?> getSavedUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  Future<String?> getSavedUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_type');
  }

  Future<void> _clearUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
  }

  // ✅ دالة جديدة لمسح اليوزر نيم
  Future<void> _clearUserName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
  }

  // ✅ تحديث دالة التحقق من حالة الدخول
  Future<bool> checkLoginStatus() async {
    final token = await getSavedToken();
    final email = await getSavedUserEmail();
    final username =
        await getSavedUserName(); // ✅ الحصول على اليوزر نيم المحفوظ

    if (token != null && email != null) {
      userEmail.value = email;
      // ✅ إذا وجد اليوزر نيم محفوظ، استخدمه، وإلا استخرجه من الإيميل
      if (username != null && username.isNotEmpty) {
        userName.value = username;
      } else {
        userName.value = _extractUsernameFromEmail(email);
        // حفظ اليوزر نيم المستخرج للمرة القادمة
        await _saveUserData(email, userName.value, userRole.value);
      }
      isLoggedIn.value = true;
      return true;
    }
    return false;
  }

  Future<bool> sendForgetPasswordOTP({required String email}) async {
    try {
      isLoading.value = true;
      _showLoadingDialog();

      // التحقق من صحة البريد الإلكتروني
      if (!GetUtils.isEmail(email)) {
        _hideLoadingDialog(); // ✅ إخفاء الـ dialog قبل عرض الرسالة
        Get.snackbar(
          'بريد إلكتروني غير صحيح',
          'يرجى إدخال بريد إلكتروني صحيح',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return false;
      }

      final response = await _authService.forgetPassword(email: email);

      mPrint("🔁 Forget Password Response: $response");

      if (response != null && response['message'] != null) {
        userEmail.value = email;

        // ✅ إخفاء الـ dialog قبل عرض الرسالة والانتقال
        _hideLoadingDialog();

        Get.snackbar(
          'تم الإرسال',
          response['message'] ?? 'تم إرسال رمز التحقق إلى بريدك الإلكتروني',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // ✅ الانتقال بعد إخفاء الـ dialog
        Get.to(() => ResetPasswordPage(email: email));

        mPrint("✅ OTP sent successfully to: $email");
        return true;
      } else if (response != null && response['error'] != null) {
        // التعامل مع أخطاء محددة من السيرفر
        String errorMessage = 'حدث خطأ أثناء إرسال رمز التحقق';

        if (response['error'] == 'user_not_found') {
          errorMessage = 'البريد الإلكتروني غير مسجل في النظام';
        } else if (response['message'] != null) {
          errorMessage = response['message'];
        }

        _hideLoadingDialog(); // ✅ إخفاء الـ dialog قبل عرض الرسالة

        Get.snackbar(
          'فشل الإرسال',
          errorMessage,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        mPrint("❌ Error sending OTP: ${response['error']}");
        return false;
      } else {
        _hideLoadingDialog(); // ✅ إخفاء الـ dialog قبل عرض الرسالة

        Get.snackbar(
          'فشل الإرسال',
          'فشل في إرسال رمز التحقق، حاول مرة أخرى',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        mPrint("❌ Failed to send OTP. Response: $response");
        return false;
      }
    } catch (e) {
      _hideLoadingDialog(); // ✅ إخفاء الـ dialog قبل عرض الرسالة

      Get.snackbar(
        'خطأ في الاتصال',
        'تحقق من اتصال الإنترنت وحاول مرة أخرى',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      mPrint('🚨 Exception during forget password: $e');
      return false;
    } finally {
      // ✅ التأكد من إيقاف التحميل وإخفاء الـ dialog
      isLoading.value = false;
      _hideLoadingDialog();
    }
  }

  /// ✅ إعادة تعيين كلمة المرور باستخدام OTP
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;
      _showLoadingDialog();

      // التحقق من صحة البيانات المدخلة
      if (!GetUtils.isEmail(email)) {
        _hideLoadingDialog();
        Get.snackbar(
          'بريد إلكتروني غير صحيح',
          'يرجى إدخال بريد إلكتروني صحيح',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return false;
      }

      if (otp.isEmpty || otp.length < 4) {
        _hideLoadingDialog();
        Get.snackbar(
          'رمز تحقق غير صحيح',
          'يرجى إدخال رمز التحقق الصحيح',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return false;
      }

      if (newPassword.isEmpty || newPassword.length < 6) {
        _hideLoadingDialog();
        Get.snackbar(
          'كلمة مرور ضعيفة',
          'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return false;
      }

      final response = await _authService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );

      mPrint("🔁 Reset Password Response: $response");

      if (response != null &&
          response['message'] == 'Password has been reset successfully.') {
        // ✅ إخفاء الـ dialog قبل عرض الرسالة والانتقال
        _hideLoadingDialog();

        Get.snackbar(
          'تم تغيير كلمة المرور',
          response['message'] ?? 'تم تغيير كلمة المرور بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // ✅ الانتقال إلى صفحة تسجيل الدخول
        Get.offAllNamed(Routes.LOGIN);

        mPrint("✅ Password reset successfully for: $email");
        return true;
      } else if (response != null &&
          response['message'] == 'Invalid or expired OTP') {
        // ✅ إخفاء الـ dialog قبل عرض الرسالة والانتقال
        _hideLoadingDialog();

        Get.snackbar(
          'خطأ',
          response['message'] ?? 'OTP غير صالح أو منتهي الصلاحية',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        return false;
      } else if (response != null && response['error'] != null) {
        // التعامل مع أخطاء محددة من السيرفر
        String errorMessage = 'حدث خطأ أثناء تغيير كلمة المرور';

        if (response['error'] == 'invalid_otp') {
          errorMessage = 'رمز التحقق غير صحيح أو منتهي الصلاحية';
        } else if (response['error'] == 'user_not_found') {
          errorMessage = 'البريد الإلكتروني غير مسجل في النظام';
        } else if (response['message'] != null) {
          errorMessage = response['message'];
        }

        _hideLoadingDialog();

        Get.snackbar(
          'فشل تغيير كلمة المرور',
          errorMessage,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        mPrint("❌ Error resetting password: ${response['error']}");
        return false;
      } else {
        _hideLoadingDialog();

        Get.snackbar(
          'فشل تغيير كلمة المرور',
          'فشل في تغيير كلمة المرور، حاول مرة أخرى',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        mPrint("❌ Failed to reset password. Response: $response");
        return false;
      }
    } catch (e) {
      _hideLoadingDialog();

      Get.snackbar(
        'خطأ في الاتصال',
        'تحقق من اتصال الإنترنت وحاول مرة أخرى',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      mPrint('🚨 Exception during password reset: $e');
      return false;
    } finally {
      // ✅ التأكد من إيقاف التحميل وإخفاء الـ dialog
      isLoading.value = false;
      _hideLoadingDialog();
    }
  }

  /// ✅ إعادة إرسال OTP لإعادة تعيين كلمة المرور
  Future<bool> resendForgetPasswordOTP({required String email}) async {
    try {
      isResending.value = true;

      final response = await _authService.forgetPassword(email: email);

      if (response != null && response['message'] != null) {
        Get.snackbar(
          'تم الإرسال',
          response['message'] ?? 'تم إعادة إرسال رمز التحقق بنجاح',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        mPrint("✅ Forget password OTP resent successfully to: $email");
        return true;
      } else {
        Get.snackbar(
          'فشل الإرسال',
          'فشل في إعادة إرسال رمز التحقق، حاول مرة أخرى',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        mPrint("❌ Failed to resend forget password OTP");
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'خطأ في الاتصال',
        'تحقق من اتصال الإنترنت وحاول مرة أخرى',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      mPrint('🚨 Exception during resend forget password OTP: $e');
      return false;
    } finally {
      isResending.value = false;
    }
  }

  Future<bool> refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refreshToken');
      final savedToken = prefs.getString('token');
      final response = await _authService.refreshToken(
        refreshToken: refreshToken!,
      );
      final token = response!['token'];
      mPrint('🔁 Response from refreshToken: $response');
      if (token != null) {
        // mPrint('✅ Token refreshed successfully: ${token['token']}');
        await _saveTokens(token, refreshToken);
        final savedTokenAfterRefresh = prefs.getString('token');
        mPrint('🔁 Saved Token: $savedToken');
        mPrint('🔁 Token: $token');
        mPrint('✅ Saved token after refresh: $savedTokenAfterRefresh');
        // mPrint( '✅ Tokens saved: ${token['token']}');
        mPrint('✅ Refresh token: $token');
        return true;
      } else {
        mPrint('❌ Failed to refresh token');
        return false;
      }
    } catch (e) {
      mPrint('🚨 Error refreshing token: $e');
      return false;
    }
  }
}

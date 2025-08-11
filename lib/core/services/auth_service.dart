import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:neuss_utils/utils/helpers.dart';

class AuthService {
  static const String baseUrl = 'http://194.164.201.35:5000/api';

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Register a new user
  Future<dynamic> registerUser({
    required String username,
    required String email,
    required String password,
    required String role, // ← إضافة النوع كـ parameter
  }) async {
    final url = Uri.parse('$baseUrl/users/register');

    final body = jsonEncode({
      "username": username,
      "email": email,
      "password": password,
      "group": role, // ← استخدام النوع الديناميكي هنا
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final responseData = jsonDecode(response.body);
        return responseData;
      }
    } catch (e) {
      print('Register error: $e');
      return {
        'error': 'exception',
        'message': 'حدث خطأ أثناء الاتصال بالسيرفر',
      };
    }
  }

  Future<Map<String, dynamic>?> refreshToken({required String refreshToken}) async {
    final url = Uri.parse('$baseUrl/users/refreshtoken');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization':
              'Bearer $refreshToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        mPrint('Token refreshed successfully: ${responseData['token']}');
        mPrint('status code: ${response.statusCode}');
        return responseData;
      } else {
        mPrint(
          'Failed to refresh     pppppppppppppppppppppppp  token: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      mPrint('Error refreshing token: $e');
      return null;
    }
  }

  /// Verify OTP
  Future<bool> verifyOtp({required String email, required String otp}) async {
    final url = Uri.parse('$baseUrl/users/auth/verify-otp');

    final body = jsonEncode({'email': email, 'otp': otp});

    try {
      final response = await http.post(url, headers: headers, body: body);
      return response.statusCode == 200;
    } catch (e) {
      print('OTP verify error: $e');
      return false;
    }
  }

  /// إعادة إرسال OTP
  Future<bool> resendOtp({required String email}) async {
    final url = Uri.parse('$baseUrl/users/auth/send-otp');

    final body = jsonEncode({'email': email});

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        print('OTP resent successfully');
        return true;
      } else {
        print('Resend OTP failed: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Resend OTP error: $e');
      return false;
    }
  }

  /// Login with email & password
  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/users/auth/login');

    final body = jsonEncode({'email': email, 'password': password});

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        print('Login successful: ${response.body}');
        return jsonDecode(response.body);
      } else {
        print('Login failed: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  /// ✅ Logout user - تحديث للتعامل مع رد السيرفر الصحيح
  Future<Map<String, dynamic>?> logoutUser(String email) async {
    final url = Uri.parse('$baseUrl/users/auth/logout');

    final body = jsonEncode({'email': email});

    try {
      final response = await http.post(url, headers: headers, body: body);

      print('Logout response status: ${response.statusCode}');
      print('Logout response body: ${response.body}');

      if (response.statusCode == 200) {
        // ✅ إرجاع البيانات المستلمة من السيرفر
        final responseData = jsonDecode(response.body);
        return responseData;
      } else {
        mPrint('Logout failed with status: ${response.statusCode}');
        mPrint('Logout error response: ${response.body}');
        return null;
      }
    } catch (e) {
      mPrint('Logout error: $e');
      return null;
    }
  }

  /// Forget Password - إرسال OTP لإعادة تعيين كلمة المرور
  Future<Map<String, dynamic>?> forgetPassword({required String email}) async {
    final url = Uri.parse('$baseUrl/users/forgot-password');

    final body = jsonEncode({'email': email});

    try {
      final response = await http.post(url, headers: headers, body: body);

      mPrint('Forget password response status: ${response.statusCode}');
      mPrint('Forget password response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        mPrint('OTP sent successfully: ${responseData['message']}');
        return responseData;
      } else {
        mPrint('Forget password failed: ${response.body}');
        final errorData = jsonDecode(response.body);
        return errorData;
      }
    } catch (e) {
      mPrint('Forget password error: $e');
      return {
        'error': 'exception',
        'message': 'حدث خطأ أثناء الاتصال بالسيرفر',
      };
    }
  }

  /// ✅ Reset Password - إعادة تعيين كلمة المرور باستخدام OTP
  Future<Map<String, dynamic>?> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final url = Uri.parse('$baseUrl/users/reset-password');

    final body = jsonEncode({
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      mPrint('Reset password response status: ${response.statusCode}');
      mPrint('Reset password response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        mPrint('Password reset successfully: ${responseData['message']}');
        return responseData;
      } else {
        mPrint('Reset password failed: ${response.body}');
        final errorData = jsonDecode(response.body);
        return errorData;
      }
    } catch (e) {
      mPrint('Reset password error: $e');
      return {
        'error': 'exception',
        'message': 'حدث خطأ أثناء الاتصال بالسيرفر',
      };
    }
  }
}

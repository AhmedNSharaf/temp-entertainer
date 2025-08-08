import 'dart:async';
import 'dart:convert';
import 'package:enter_tainer/app/views/modules/main_screen/main_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:neuss_utils/utils/helpers.dart';
import 'package:ready_extensions/ready_extensions.dart';
import 'package:http/http.dart' as http;

import '../../app/controllers/app_controller.dart';
import '../../app/models/api_response.dart';
import '../../app/models/auth_tokens_model.dart';
import '../../app/models/user_model.dart';
import '../services/offline_storage.dart';
import '../utils/app_constants.dart';
import '_base_api_service.dart';
import 'package:http/http.dart' as http;

class AuthApiService extends BaseApiService implements GetxService {
  static AuthApiService get to => Get.find();

  ///region Authentication
  ///************************************************************************************************

  Future<AuthTokensModel?> refreshToken() async {
    // if (AppController.to.authTokensModel?.refreshToken == null) return null;
    if (OfflineStorage.getAuthToken()?.refreshToken == null) return null;
    ApiResponse apiResponse = await postData(
      'auth/refresh',
      jsonEncode({
        "refresh_token": OfflineStorage.getAuthToken()!.refreshToken,
      }),
    );
    if (apiResponse.success) {
      AuthTokensModel authTokensModel = AuthTokensModel.fromMap(
        apiResponse.data,
      );
      mPrint('authTokensModel: $authTokensModel');
      return authTokensModel;
    }
    return null;
  }

  Future<bool> deleteMyUser() async {
    if (!AppController.to.successfullyLoggedIn) {
      mPrintError('Not logged in');
      mShowToast('Not logged in');
      return false;
    }
    ApiResponse apiResponse = await getData(
      "files?filter[uploaded_by][_eq]=${AppController.to.mUser!.id}",
    );
    if (apiResponse.success) {
      for (var file in (apiResponse.data as List)) {
        apiResponse = await deleteData("files/${file['id']}");
        if (apiResponse.failed) {
          return false;
        }
      }
      apiResponse = await deleteData("users/${AppController.to.mUser!.id}");
      return apiResponse.success;
    }
    return false;
  }

  Future<void> signUpUserFull(String email, String password) async {
    UserModel? userModel = await signUpUser(email, password);
    if (userModel != null) {
      OfflineStorage.saveUser(userModel);
    }
  }

  Future<UserModel?> signUpUser(String email, String password) async {
    ApiResponse apiResponse = await postData(
      'api/users/register',
      jsonEncode({
        'email': email,
        'password': password,
        'confirmPassword': password,
      }),
    );
    if (!apiResponse.success || apiResponse.data['user'] != null) {
      UserModel userModel = UserModel.fromMap(apiResponse.data['user']);
      Get.offAll(() => const MainScreen());

      return userModel;
    }
    return null;
  }

  Future<Map<String, dynamic>?> loginUser({
    required String identifier,
    required String password,
  }) async {
    ApiResponse apiResponse = await postData(
      '/auth/users/auth/login',
      jsonEncode({'identifier': identifier, 'password': password}),
    );

    if (apiResponse.success) {
      final data = apiResponse.data;
      final token = data?['token'] as String?;
      final userMap = data?['user'] as Map<String, dynamic>?;

      if (token != null && userMap != null) {
        final userModel = UserModel.fromMap(userMap);
        userModel.id = userMap['account'];
        userModel.token = token;
        userModel.status = userMap['status'];
        return {'user': userModel, 'token': token};
      }
    }

    return null;
  }

  Future<String> testConnectionUrl(String urlInput) async {
    // تأكد إن المستخدم كتب http أو https
    if (!urlInput.startsWith('http://') && !urlInput.startsWith('https://')) {
      urlInput =
          'http://$urlInput'; // تقدر تغيرها لـ https:// لو عايز الإفتراضي https
    }

    final fullUrl = '$urlInput/api/stationMode/1';

    try {
      final uri = Uri.parse(fullUrl);
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return 'Success';
      } else {
        return 'Failed: Server responded with status ${response.statusCode}';
      }
    } catch (e) {
      return 'Failed: ${e.toString()}';
    }
  }

  Future<String> TestConnectionDb(String ip, String port) async {
    final url = Uri.parse('http://$ip:$port/api/stationMode/1');
    try {
      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return 'Success';
      } else {
        return 'Failed';
      }
    } catch (e) {
      return 'Failed';
    }
  }

  Future<UserModel?> updateMyUser(Map<String, dynamic> map) async {
    if (!AppController.to.successfullyLoggedIn ||
        AppController.to.mUser!.id == null) {
      mPrintError('Not logged in');
      mShowToast('Not logged in');
      return null;
    }
    map.remove('id');
    if (map[UserModelFields.password] != null &&
        map[UserModelFields.password].toString().contains('*****')) {
      map.remove(UserModelFields.password);
    }
    ApiResponse apiResponse = await patchData(
      "users/${AppController.to.mUser!.id}",
      jsonEncode(map),
    );
    if (apiResponse.success) {
      UserModel user = UserModel.fromMap(apiResponse.data);
      return user;
    }
    return null;
  }

  Future<UserModel?> updateUser(String id, Map<String, dynamic> map) async {
    if (map[UserModelFields.password] != null &&
        map[UserModelFields.password].toString().contains('*****')) {
      map.remove(UserModelFields.password);
    }
    ApiResponse apiResponse = await patchData("users/$id", jsonEncode(map));
    if (apiResponse.success) {
      UserModel user = UserModel.fromMap(apiResponse.data);
      return user;
    }
    return null;
  }

  Future<String?> updateMyPassword(
    String newPass,
    String oldPass,
    String token,
  ) async {
    if (newPass.isNullOrEmptyOrWhiteSpace) {
      mPrintError('Password empty');
      mShowToast('Password empty', alignment: Alignment.bottomCenter);
      return null;
    }
    // if (!AppController.to.successfullyLoggedIn ||
    //     AppController.to.mUser?.id == null) {
    //   mPrintError('Not logged in');
    //   mShowToast('Not logged in');
    //   return null;
    // }

    ApiResponse apiResponse = await postData(
      "/auth/change-password",
      jsonEncode({"oldPassword": oldPass, "newPassword": newPass}),
    );

    // final apiResponse = await http.post(
    //   Uri.parse('${GetMainServiceUrl()}/auth/change-password'),
    //   headers: {
    //     'Content-Type': 'application/json',
    //     'Accept': 'application/json',
    //     'Authorization': 'Bearer $token',
    //   },
    //   body: jsonEncode(vehicle.toJson()),
    // );

    if (apiResponse.success) {
      final data = apiResponse.data;
      final message = data?['message'] as String?;

      return message;
    }
    return "Something went wrong, Please try again !";
  }

  Future<UserModel?> getUserByPhone(String phone) async {
    var resp = await AuthApiService.to.queryUserByPhone(phone);
    return resp.$2;
  }

  Future<(ApiResponse?, UserModel?)> queryUserByPhone(String phone) async {
    phone = phone.replaceAll('+', '');
    ApiResponse apiResponse = await getData("users?filter[phone][_eq]=$phone");

    if (apiResponse.success) {
      try {
        List dataList = (apiResponse.data as List);
        if (dataList.length == 1) {
          return (apiResponse, UserModel.fromMap(dataList.first));
        } else {
          mPrint('returned list.length = ${dataList.length}');
          return (apiResponse, null);
        }
      } catch (e) {
        mPrintError("Exception: $e");
      }
    }

    return (apiResponse, null);
  }

  String GetMainServiceUrl() {
    final box = GetStorage();
    String url = 'http://${box.read('server')}:${box.read('server_port')}/api';
    return url;
  }

  Future<(ApiResponse?, UserModel?)> queryUserByEmail(String email) async {
    ApiResponse apiResponse = await getData(
      GetMainServiceUrl() + "/auth/register",
    );
    if (apiResponse.success) {
      try {
        List dataList = (apiResponse.data as List);
        if (dataList.length == 1) {
          return (apiResponse, UserModel.fromMap(dataList.first));
        } else {
          mPrint('returned list.length = ${dataList.length}');
          return (apiResponse, null);
        }
      } catch (e) {
        mPrintError("Exception: $e");
      }
    }

    return (apiResponse, null);
  }

  Future<(ApiResponse?, UserModel?)> queryUserByEmail2(String email) async {
    ApiResponse apiResponse = await getData(
      GetMainServiceUrl() + "/auth/register",
    );
    if (apiResponse.success) {
      try {
        List dataList = (apiResponse.data as List);
        if (dataList.length == 1) {
          return (apiResponse, UserModel.fromMap(dataList.first));
        } else {
          mPrint('returned list.length = ${dataList.length}');
          return (apiResponse, null);
        }
      } catch (e) {
        mPrintError("Exception: $e");
      }
    }

    return (apiResponse, null);
  }

  // static Future<String?> loginUser(LoginData data) async {
  //   var url = Uri.parse('https://ultimate.abuzeit.com/auth/login');
  //   try {
  //     var response = await http.post(
  //       url,
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({"email": data.name, "password": data.password}),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       var serverJson = jsonDecode(response.body);
  //       var token = serverJson['data']['access_token'];
  //       var refreshToken = serverJson['data']['refresh_token'];
  //
  //       SharedPreferences prefs = await SharedPreferences.getInstance();
  //       prefs.setString('token', token);
  //       prefs.setString('refresh_token', refreshToken);
  //
  //       String user = await getUser(); // تأكد إنك معرّف getUser
  //       prefs.setString('userID', user);
  //
  //       return null;
  //     } else {
  //       return "Incorrect e-mail or password";
  //     }
  //   } catch (error) {
  //     return "Login error: ${error.toString()}";
  //   }
  // }

  static Future<String> getUser() async {
    String? token = OfflineStorage.getAuthToken()?.accessToken;

    try {
      var url = Uri.parse('https://ultimate.abuzeit.com/users/me');
      var response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        var serverJson = jsonDecode(response.body);
        String user = serverJson['data']['id'] as String;

        // بقية الاستخراجات حسب ما تحب...
        return user;
      } else {
        return "Failed to fetch user data: ${response.statusCode} ${response.reasonPhrase}";
      }
    } catch (error, stackTrace) {
      return "Exception occurred: $error\nstackTrace: $stackTrace";
    }
  }

  ///************************************************************************************************
  ///endregion Authentication
}

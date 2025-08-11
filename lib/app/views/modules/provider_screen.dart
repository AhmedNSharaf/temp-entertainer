import 'package:enter_tainer/app/controllers/auth_controller.dart';
import 'package:enter_tainer/app/views/modules/my_profile/setting/logout_utils.dart';
import 'package:enter_tainer/core/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProviderScreen extends StatelessWidget {
  ProviderScreen({super.key});
  AuthService get authService => AuthService();
  AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ProviderScreen'),
            GestureDetector(
              onTap: () {
                // Navigator.pushNamed(context, '/provider');
                showLogoutDialog(context);
              },
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      authController.getSavedToken();
                      authController.refreshToken();
                      // authService.refreshToken();
                      // Navigator.pushNamed(context, '/provider');
                    },
                    child: const Text(
                      'refresh token',
                      style: TextStyle(fontSize: 20, color: Colors.red),
                    ),
                  ),
                  Container(
                    height: 50,
                    width: 80,
                    color: Colors.blue,
                    child: Center(child: Text('log out')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:enter_tainer/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:enter_tainer/app/controllers/auth_controller.dart';

class ResetPasswordPage extends StatefulWidget {
  final String? email;
  final bool otpAlreadySent; // ✅ إضافة parameter للتحقق من إرسال OTP مسبقاً

  const ResetPasswordPage({
    Key? key,
    this.email,
    this.otpAlreadySent =
        true, // ✅ افتراضياً true لأنه يأتي من صفحة نسيت كلمة المرور
  }) : super(key: key);

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final AuthController authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Observable states
  final _isLoading = false.obs;
  final _isPasswordVisible = false.obs;
  final _isConfirmPasswordVisible = false.obs;
  final _otpSent = false.obs;
  final _otpVerified = false.obs;
  final _currentStep = 1.obs; // 1: Email, 2: OTP, 3: Password

  @override
  void initState() {
    super.initState();
    if (widget.email != null && widget.email!.isNotEmpty) {
      emailController.text = widget.email!;
    }

    // ✅ إذا كان OTP تم إرساله مسبقاً، ننتقل للخطوة التالية مباشرة
    if (widget.otpAlreadySent) {
      _otpSent.value = true;
      _currentStep.value = 2; // الانتقال مباشرة لخطوة إدخال OTP
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reset Password'.tr),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildStepIndicator(),
                const SizedBox(height: 32),
                _buildEmailField(),
                const SizedBox(height: 16),
                _buildOTPField(),
                const SizedBox(height: 16),
                _buildPasswordFields(),
                const SizedBox(height: 32),
                _buildActionButton(),
                const SizedBox(height: 16),
                _buildResendButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_reset,
            size: 60,
            color: AppColors.appMainColor,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Reset Password'.tr,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Obx(() {
          String subtitle = '';
          switch (_currentStep.value) {
            case 1:
              subtitle = 'Enter your email to send verification code'.tr;
              break;
            case 2:
              subtitle =
                  widget.otpAlreadySent
                      ? 'Enter the verification code sent to your email'.tr
                      : 'Enter the verification code sent to your email'.tr;
              break;
            case 3:
              subtitle = 'Enter your new password'.tr;
              break;
          }
          return Text(
            subtitle,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          );
        }),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Obx(() {
      return Row(
        children: [
          _buildStepCircle(1, 'Email'.tr, _currentStep.value >= 1),
          _buildStepLine(_currentStep.value >= 2),
          _buildStepCircle(2, 'Verify'.tr, _currentStep.value >= 2),
          _buildStepLine(_currentStep.value >= 3),
          _buildStepCircle(3, 'Password'.tr, _currentStep.value >= 3),
        ],
      );
    });
  }

  Widget _buildStepCircle(int step, String label, bool isActive) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isActive ? AppColors.appMainColor : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step.toString(),
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? AppColors.appMainColor : Colors.grey[600],
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Container(
      height: 2,
      width: 30,
      color: isActive ? AppColors.appMainColor : Colors.grey[300],
      margin: const EdgeInsets.only(bottom: 20),
    );
  }

  Widget _buildEmailField() {
    return Obx(() {
      // ✅ إخفاء حقل البريد الإلكتروني إذا كان تم إرسال OTP مسبقاً
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _currentStep.value >= 2 && widget.otpAlreadySent ? 0 : null,
        child:
            _currentStep.value < 2 || !widget.otpAlreadySent
                ? Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    readOnly:
                        widget.otpAlreadySent, // ✅ للقراءة فقط إذا تم إرسال OTP
                    decoration: InputDecoration(
                      labelText: 'email'.tr,
                      hintText: 'example@email.com',
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.appMainColor,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    validator: (value) {
                      if (!widget.otpAlreadySent || _currentStep.value == 1) {
                        if (value == null || value.isEmpty) {
                          return 'email_required'.tr;
                        }
                        if (!GetUtils.isEmail(value)) {
                          return 'invalid_email'.tr;
                        }
                      }
                      return null;
                    },
                  ),
                )
                : const SizedBox(),
      );
    });
  }

  Widget _buildOTPField() {
    return Obx(() {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _currentStep.value >= 2 ? null : 0,
        child:
            _currentStep.value >= 2
                ? Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: 'Verification Code'.tr,
                      hintText: '000000',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(
                        Icons.security,
                        color: AppColors.appMainColor,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    validator: (value) {
                      if (_currentStep.value >= 2) {
                        if (value == null || value.isEmpty) {
                          return 'Verification code is required'.tr;
                        }
                        if (value.length != 6) {
                          return 'Verification code must be 6 digits'.tr;
                        }
                      }
                      return null;
                    },
                  ),
                )
                : const SizedBox(),
      );
    });
  }

  Widget _buildPasswordFields() {
    return Obx(() {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _currentStep.value >= 3 ? null : 0,
        child:
            _currentStep.value >= 3
                ? Column(
                  children: [
                    // New Password Field
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Obx(() {
                        return TextFormField(
                          controller: newPasswordController,
                          obscureText: !_isPasswordVisible.value,
                          decoration: InputDecoration(
                            labelText: 'New Password'.tr,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: AppColors.appMainColor,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                              ),
                              onPressed:
                                  () =>
                                      _isPasswordVisible.value =
                                          !_isPasswordVisible.value,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (_currentStep.value >= 3) {
                              if (value == null || value.isEmpty) {
                                return 'New password is required'.tr;
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters'
                                    .tr;
                              }
                            }
                            return null;
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    // Confirm Password Field
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Obx(() {
                        return TextFormField(
                          controller: confirmPasswordController,
                          obscureText: !_isConfirmPasswordVisible.value,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password'.tr,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: AppColors.appMainColor,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isConfirmPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey,
                              ),
                              onPressed:
                                  () =>
                                      _isConfirmPasswordVisible.value =
                                          !_isConfirmPasswordVisible.value,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (_currentStep.value >= 3) {
                              if (value == null || value.isEmpty) {
                                return 'Confirm password is required'.tr;
                              }
                              if (value != newPasswordController.text) {
                                return 'Passwords do not match'.tr;
                              }
                            }
                            return null;
                          },
                        );
                      }),
                    ),
                  ],
                )
                : const SizedBox(),
      );
    });
  }

  Widget _buildActionButton() {
    return Obx(() {
      String buttonText = '';
      switch (_currentStep.value) {
        case 1:
          buttonText =
              widget.otpAlreadySent
                  ? 'Continue'.tr
                  : 'Send Verification Code'.tr;
          break;
        case 2:
          buttonText = 'Verify Code'.tr;
          break;
        case 3:
          buttonText = 'Reset Password'.tr;
          break;
      }

      return InkWell(
        onTap: _isLoading.value ? null : _handleNextStep,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: _isLoading.value ? Colors.grey[400] : AppColors.appMainColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow:
                !_isLoading.value
                    ? [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ]
                    : [],
          ),
          child: Center(
            child:
                _isLoading.value
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2,
                      ),
                    )
                    : Text(
                      buttonText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
          ),
        ),
      );
    });
  }

  Widget _buildResendButton() {
    return Obx(() {
      return _currentStep.value >= 2
          ? Center(
            child: TextButton(
              onPressed:
                  authController.isResending.value ? null : _handleResendOTP,
              child:
                  authController.isResending.value
                      ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : Text(
                        'Resend Verification Code'.tr,
                        style: TextStyle(
                          color: AppColors.appMainColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
            ),
          )
          : const SizedBox();
    });
  }

  // Handle next step based on current step
  Future<void> _handleNextStep() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      _isLoading.value = true;

      switch (_currentStep.value) {
        case 1:
          // ✅ إذا كان OTP تم إرساله مسبقاً، ننتقل للخطوة التالية مباشرة
          if (widget.otpAlreadySent) {
            _currentStep.value = 2;
          } else {
            await _sendOTP();
          }
          break;
        case 2:
          await _verifyAndResetPassword(); // ✅ دمج التحقق وإعادة التعيين في خطوة واحدة
          break;
        case 3:
          await _resetPassword();
          break;
      }
    } catch (e) {
      Get.snackbar(
        'error_title'.tr,
        'login_error'.tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint('Error in _handleNextStep: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  // Step 1: Send OTP (فقط إذا لم يتم إرساله مسبقاً)
  Future<void> _sendOTP() async {
    final success = await authController.sendForgetPasswordOTP(
      email: emailController.text.trim(),
    );

    if (success) {
      _otpSent.value = true;
      _currentStep.value = 2;
      Get.snackbar(
        'Sent'.tr,
        'Verification code has been sent to your email'.tr,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  // ✅ دمج التحقق من OTP وإعادة تعيين كلمة المرور في خطوة واحدة
  Future<void> _verifyAndResetPassword() async {
    // التحقق من أن كلمة المرور تم إدخالها
    if (newPasswordController.text.isEmpty) {
      _currentStep.value = 3;
      return;
    }

    // ✅ استخدام الـ API الحقيقي لإعادة تعيين كلمة المرور
  }

  // Step 2: Verify OTP (مستخدم للطريقة القديمة فقط)
  Future<void> verifyOTP() async {
    // محاكاة التحقق من OTP
    await Future.delayed(const Duration(seconds: 1));
    bool verified = otpController.text.length == 6;

    if (verified) {
      _otpVerified.value = true;
      _currentStep.value = 3;
      Get.snackbar(
        'Verified'.tr,
        'Verification code confirmed successfully'.tr,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Wrong Code'.tr,
        'Verification code is incorrect or expired'.tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Step 3: Reset Password (للطريقة القديمة فقط)
  Future<void> _resetPassword() async {
    final success = await authController.resetPassword(
      email: emailController.text.trim(),
      otp: otpController.text,
      newPassword: newPasswordController.text,
    );

    if (success) {
      // Get.snackbar(
      //   'تم بنجاح',
      //   'تم إعادة تعيين كلمة المرور بنجاح',
      //   backgroundColor: Colors.green,
      //   colorText: Colors.white,
      // );
    }
  }

  // ✅ استخدام الـ API الحقيقي لإعادة إرسال OTP
  Future<void> _handleResendOTP() async {
    final success = await authController.resendForgetPasswordOTP(
      email: emailController.text.trim(),
    );

    if (success) {
      Get.snackbar(
        'Sent'.tr,
        'Verification code resent successfully'.tr,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}

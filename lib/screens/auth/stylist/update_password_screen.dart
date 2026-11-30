import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/auth_controller.dart';
import '../../../utils/colors.dart';
import '../../../utils/dimensions.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/snackbars.dart';

/// Second half of the forgot-password flow: enter the emailed code and choose
/// a new password. Reached from [ForgotPasswordScreen], which puts the address
/// on `AuthController.pendingResetEmail`.
class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  // Must match MIN_PASSWORD_LENGTH on the API, which rejects anything shorter.
  static const int _minPasswordLength = 8;

  bool _passwordVisible = false;

  @override
  void dispose() {
    codeController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = codeController.text.trim();
    final password = passwordController.text;
    final confirm = confirmController.text;

    if (code.length != 6) {
      CustomSnackBar.failure(message: 'Enter the 6-digit code from your email');
      return;
    }
    if (password.length < _minPasswordLength) {
      CustomSnackBar.failure(
        message: 'Password must be at least $_minPasswordLength characters',
      );
      return;
    }
    // Checked here as well as on the server so a typo costs an attempt-free
    // correction rather than one of the five tries the code allows.
    if (password != confirm) {
      CustomSnackBar.failure(message: 'Passwords do not match');
      return;
    }

    await authController.submitPasswordReset(code: code, newPassword: password);
  }

  Future<void> _resend() async {
    final email = authController.pendingResetEmail.value;
    if (email == null || email.isEmpty) {
      CustomSnackBar.failure(message: 'Start again from the forgot password screen');
      return;
    }
    await authController.requestPasswordReset(email);
  }

  @override
  Widget build(BuildContext context) {
    final email = authController.pendingResetEmail.value ?? 'your email';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: Dimensions.width50,
        leading: Container(
          margin: EdgeInsets.only(left: Dimensions.width20),
          alignment: Alignment.center,
          height: Dimensions.height10,
          width: Dimensions.width10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.grey2,
          ),
          child: const BackButton(),
        ),
      ),
      body: SafeArea(
        child: Container(
          width: Dimensions.screenWidth,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.grey2)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.width20,
              vertical: Dimensions.height20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set a new password',
                  style: TextStyle(
                    fontSize: Dimensions.font20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: Dimensions.height5),
                Text(
                  'We sent a 6-digit code to $email. It expires in 15 minutes.',
                  style: TextStyle(
                    fontSize: Dimensions.font14,
                    fontWeight: FontWeight.w300,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(height: Dimensions.height40),
                CustomTextField(
                  controller: codeController,
                  hintText: '6-digit code',
                  labelText: 'Reset code',
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: Dimensions.height20),
                CustomTextField(
                  controller: passwordController,
                  hintText: 'New password',
                  labelText: 'New password',
                  obscureText: !_passwordVisible,
                  autofillHints: const [AutofillHints.newPassword],
                  suffixIcon: IconButton(
                    icon: Icon(
                      _passwordVisible ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _passwordVisible = !_passwordVisible),
                  ),
                ),
                SizedBox(height: Dimensions.height20),
                CustomTextField(
                  controller: confirmController,
                  hintText: 'Confirm new password',
                  labelText: 'Confirm new password',
                  obscureText: !_passwordVisible,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                SizedBox(height: Dimensions.height10),
                Text(
                  'At least $_minPasswordLength characters.',
                  style: TextStyle(
                    fontSize: Dimensions.font12,
                    fontWeight: FontWeight.w300,
                    fontFamily: 'Poppins',
                    color: AppColors.grey4,
                  ),
                ),
                SizedBox(height: Dimensions.height40),
                CustomButton(
                  text: 'Update password',
                  onPressed: _submit,
                  backgroundColor: AppColors.primary5,
                ),
                SizedBox(height: Dimensions.height20),
                Center(
                  child: InkWell(
                    onTap: _resend,
                    child: Text(
                      "Didn't get a code? Send another",
                      style: TextStyle(
                        fontSize: Dimensions.font14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Dimensions.height20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

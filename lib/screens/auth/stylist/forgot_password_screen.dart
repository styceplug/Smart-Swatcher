import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/auth_controller.dart';
import '../../../routes/routes.dart';
import '../../../utils/colors.dart';
import '../../../utils/dimensions.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/snackbars.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  final AuthController authController = Get.find<AuthController>();

  Future<void> _submit() async {
    final email = emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      CustomSnackBar.failure(message: 'Enter a valid email address');
      return;
    }

    // The API answers the same way whether or not the address is registered,
    // so moving on to the code screen reveals nothing either way.
    final requested = await authController.requestPasswordReset(email);
    if (requested) {
      Get.toNamed(AppRoutes.updatePasswordScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: BackButton(),
        ),
      ),
      body: SafeArea(
        child: Container(
          width: Dimensions.screenWidth,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.grey2)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.width20,
              vertical: Dimensions.height20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Forgot Password',
                  style: TextStyle(
                    fontSize: Dimensions.font20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Enter the email address associated with your account and we’ll email you a 6-digit code.',
                  style: TextStyle(
                    fontSize: Dimensions.font14,
                    fontWeight: FontWeight.w300,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(height: Dimensions.height50),
                CustomTextField(
                  controller: emailController,
                  hintText: 'Email Address',
                  labelText: 'Email Address',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),

                SizedBox(height: Dimensions.height20),
                CustomButton(
                  text: 'Continue',
                  onPressed: _submit,
                  backgroundColor: AppColors.primary5,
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

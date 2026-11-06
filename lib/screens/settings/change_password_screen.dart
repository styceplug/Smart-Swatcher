import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/colors.dart';
import '../../utils/dimensions.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/snackbars.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController currentController = TextEditingController();
  final TextEditingController newController = TextEditingController();

  bool showCurrent = false;
  bool showNew = false;
  bool isSubmitting = false;

  bool get canSubmit =>
      currentController.text.isNotEmpty &&
      newController.text.isNotEmpty &&
      !isSubmitting;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final current = currentController.text;
    final next = newController.text;

    if (current == next) {
      CustomSnackBar.failure(
        message: 'New password must be different from your old one',
      );
      return;
    }

    setState(() => isSubmitting = true);
    final changed = await authController.changePassword(
      currentPassword: current,
      newPassword: next,
    );
    if (!mounted) return;
    setState(() => isSubmitting = false);
    if (changed) Get.back();
  }

  Widget _visibilityToggle(bool visible, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Icon(visible ? Icons.visibility : Icons.visibility_off),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        leadingIcon: BackButton(onPressed: Get.back),
        title: 'Change password',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.width20,
            vertical: Dimensions.height20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: currentController,
                labelText: 'Old Password',
                hintText: 'Old Password',
                obscureText: !showCurrent,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() {}),
                suffixIcon: _visibilityToggle(
                  showCurrent,
                  () => setState(() => showCurrent = !showCurrent),
                ),
              ),
              SizedBox(height: Dimensions.height20),
              CustomTextField(
                controller: newController,
                labelText: 'New Password',
                hintText: 'New Password',
                obscureText: !showNew,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => setState(() {}),
                suffixIcon: _visibilityToggle(
                  showNew,
                  () => setState(() => showNew = !showNew),
                ),
              ),
              SizedBox(height: Dimensions.height50),
              CustomButton(
                text: 'Change password',
                onPressed: _submit,
                isLoading: isSubmitting,
                isDisabled: !canSubmit,
                backgroundColor: AppColors.primary5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

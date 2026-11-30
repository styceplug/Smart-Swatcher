import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../services/social_auth_service.dart';
import '../utils/app_constants.dart';
import '../utils/colors.dart';
import '../utils/dimensions.dart';
import 'custom_button.dart';

/// The Apple and Google buttons, shared by the login and onboarding screens so
/// all four entry points behave identically.
///
/// Apple is always shown on iOS: App Store Review Guideline 4.8 requires an
/// equivalent login option wherever a third-party sign-in like Google is
/// offered. On Android it appears only once the Services ID web flow is
/// configured, since without it the button would open a dead end.
class SocialSignInButtons extends StatefulWidget {
  const SocialSignInButtons({super.key, required this.accountType});

  final AccountType accountType;

  @override
  State<SocialSignInButtons> createState() => _SocialSignInButtonsState();
}

class _SocialSignInButtonsState extends State<SocialSignInButtons> {
  final AuthController _authController = Get.find<AuthController>();
  bool _appleAvailable = false;

  @override
  void initState() {
    super.initState();
    _resolveAppleAvailability();
  }

  Future<void> _resolveAppleAvailability() async {
    final available = await SocialAuthService.instance.isAppleAvailable();
    if (mounted) setState(() => _appleAvailable = available);
  }

  void _signIn(String provider) {
    _authController.signInWithProvider(
      provider: provider,
      accountType: widget.accountType,
    );
  }

  Widget _providerButton({
    required String provider,
    required String asset,
    required String? inFlight,
  }) {
    final isThisOne = inFlight == provider;
    return CustomButton(
      text: '',
      // A second tap while a sheet is open would race the first.
      onPressed: inFlight == null ? () => _signIn(provider) : () {},
      isLoading: isThisOne,
      isDisabled: inFlight != null && !isThisOne,
      icon: isThisOne
          ? null
          : Image.asset(AppConstants.getPngAsset(asset), scale: 2),
      backgroundColor: AppColors.primary1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final inFlight = _authController.socialSignInInProgress.value;

      final buttons = <Widget>[
        if (_appleAvailable)
          Expanded(
            child: _providerButton(
              provider: 'apple',
              asset: 'apple-icon',
              inFlight: inFlight,
            ),
          ),
        if (_appleAvailable) SizedBox(width: Dimensions.width20),
        Expanded(
          child: _providerButton(
            provider: 'google',
            asset: 'google-icon',
            inFlight: inFlight,
          ),
        ),
      ];

      return Row(children: buttons);
    });
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_swatcher/helpers/global_loader_controller.dart';
import 'package:smart_swatcher/models/company_model.dart';
import 'package:smart_swatcher/widgets/snackbars.dart';

import '../data/repo/auth_repo.dart';
import '../models/stylist_model.dart';
import '../routes/routes.dart';
import '../services/social_auth_service.dart';

enum AccountType { stylist, company }

class PendingOtpFlow {
  final AccountType accountType;
  final String? destination;
  final String? message;
  final String postVerifyRoute;

  const PendingOtpFlow({
    required this.accountType,
    required this.postVerifyRoute,
    this.destination,
    this.message,
  });

  PendingOtpFlow copyWith({
    AccountType? accountType,
    String? destination,
    String? message,
    String? postVerifyRoute,
  }) {
    return PendingOtpFlow(
      accountType: accountType ?? this.accountType,
      destination: destination ?? this.destination,
      message: message ?? this.message,
      postVerifyRoute: postVerifyRoute ?? this.postVerifyRoute,
    );
  }
}

class AuthController extends GetxController {
  final AuthRepo authRepo;
  AuthController({required this.authRepo});

  final GlobalLoaderController _loader = Get.find<GlobalLoaderController>();
  final Rxn<AccountType> currentAccountType = Rxn<AccountType>();
  final Rxn<File> selectedBackgroundImage = Rxn<File>();
  final Rx<StylistModel?> stylistProfile = Rx<StylistModel?>(null);
  final Rx<CompanyModel?> companyProfile = Rx<CompanyModel?>(null);
  final Rxn<File> selectedImage = Rxn<File>();
  final Rxn<PendingOtpFlow> pendingOtpFlow = Rxn<PendingOtpFlow>();

  /// 0 = idle, 1 = checking, 2 = available, 3 = taken/error
  final RxInt usernameCheckStatus = 0.obs;
  final RxString usernameCheckMessage = ''.obs;

  final RxMap<String, dynamic> companyRegistrationData =
      <String, dynamic>{}.obs;

  late TextEditingController roleController;
  late TextEditingController missionController;
  late TextEditingController aboutController;
  late TextEditingController companyNameController;
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController usernameController;
  late TextEditingController phoneController;
  late TextEditingController countryController;
  late TextEditingController stateController;
  late TextEditingController licenseController;
  late TextEditingController salonController;
  late TextEditingController certTypeController;
  late TextEditingController yearsController;
  late TextEditingController licenseCountryController;

  StylistModel _tempUserData = StylistModel();

  @override
  void onInit() {
    super.onInit();
    _initTextControllers();
  }

  Future<void> pickBackgroundImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source);
    if (picked != null) {
      selectedBackgroundImage.value = File(picked.path);
      Get.back();
    }
  }

  void removeBackgroundImage() {
    selectedBackgroundImage.value = null;
    Get.back();
  }

  void _initTextControllers() {
    nameController = TextEditingController();
    emailController = TextEditingController();
    usernameController = TextEditingController();
    phoneController = TextEditingController();
    countryController = TextEditingController();
    stateController = TextEditingController();
    licenseController = TextEditingController();
    salonController = TextEditingController();
    certTypeController = TextEditingController();
    yearsController = TextEditingController();
    licenseCountryController = TextEditingController();

    roleController = TextEditingController();
    missionController = TextEditingController();
    aboutController = TextEditingController();
    companyNameController = TextEditingController();
  }

  void _fillFormFromProfile() {
    final user = stylistProfile.value;

    nameController.text = user?.fullName ?? '';
    emailController.text = user?.email ?? '';
    usernameController.text = user?.username ?? '';
    phoneController.text = user?.phoneNumber ?? '';
    countryController.text = user?.country ?? '';
    stateController.text = user?.state ?? '';
    licenseController.text = user?.licenseNumber ?? '';
    salonController.text = user?.saloonName ?? '';
    certTypeController.text = user?.certificationType ?? '';
    yearsController.text = user?.yearsOfExperience?.toString() ?? '';
    licenseCountryController.text = user?.licenseCountry ?? '';
  }

  void _fillStylistForm() {
    final user = stylistProfile.value;

    nameController.text = user?.fullName ?? '';
    emailController.text = user?.email ?? '';
    usernameController.text = user?.username ?? '';
    phoneController.text = user?.phoneNumber ?? '';
    countryController.text = user?.country ?? '';
    stateController.text = user?.state ?? '';
    licenseController.text = user?.licenseNumber ?? '';
    salonController.text = user?.saloonName ?? '';
    certTypeController.text = user?.certificationType ?? '';
    yearsController.text = user?.yearsOfExperience?.toString() ?? '';
    licenseCountryController.text = user?.licenseCountry ?? '';
  }

  void _fillCompanyForm() {
    final company = companyProfile.value;

    companyNameController.text = company?.companyName ?? '';
    emailController.text = company?.email ?? '';
    usernameController.text = company?.username ?? '';
    phoneController.text = company?.phoneNumber ?? '';
    countryController.text = company?.country ?? '';
    stateController.text = company?.state ?? '';
    roleController.text = company?.role ?? '';
    missionController.text = company?.missionStatement ?? '';
    aboutController.text = company?.about ?? '';
    salonController.text = company?.saloonName ?? '';
    licenseController.text = company?.licenseNumber ?? '';
    certTypeController.text = company?.certificationType ?? '';
    yearsController.text = company?.yearsOfExperience?.toString() ?? '';
    licenseCountryController.text = company?.licenseCountry ?? '';
  }

  Future<void> loadStylistProfile() async {
    final cached = await authRepo.loadStylistProfile();
    if (cached != null) stylistProfile.value = cached;
    await getProfile();
  }

  Future<void> loadCompanyProfile() async {
    final cached = await authRepo.loadCompanyProfile();
    if (cached != null) companyProfile.value = cached;
    await getCompanyProfile();
  }

  Future<void> saveStylistProfile(StylistModel model) async {
    await authRepo.saveStylistProfile(model);
    stylistProfile.value = model;
    _fillFormFromProfile();
    update();
  }

  Future<void> saveCompanyProfile(CompanyModel model) async {
    await authRepo.saveCompanyProfile(model);
    companyProfile.value = model;
    update();
  }

  // ─── Auth — Registration ──────────────────────────────────────────────────────

  /// Register a new stylist account.
  Future<void> registerStylist(StylistModel initialData) async {
    _loader.showLoader();
    update();

    _tempUserData = initialData;

    try {
      final response = await authRepo.signUp(_tempUserData.toJson());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = response.body?['token']?.toString();
        if (token == null || token.isEmpty) {
          CustomSnackBar.failure(
            message:
                'Signup succeeded but no verification session was returned',
          );
          return;
        }

        await authRepo.saveUserToken(token);
        currentAccountType.value = AccountType.stylist;

        final stylistJson = response.body?['stylist'];
        if (stylistJson is Map<String, dynamic>) {
          final model = StylistModel.fromJson(stylistJson);
          await saveStylistProfile(model);
          _fillStylistForm();
        }

        pendingOtpFlow.value = PendingOtpFlow(
          accountType: AccountType.stylist,
          destination: _extractOtpDestination(response.body),
          message:
              _extractSuccessMessage(response) ??
              'Verification code sent to email',
          postVerifyRoute: AppRoutes.setStylistUsernameScreen,
        );

        CustomSnackBar.success(
          message:
              pendingOtpFlow.value?.message ??
              'Verification code sent to email',
        );
        Get.toNamed(AppRoutes.otpVerificationScreen);
      } else {
        CustomSnackBar.failure(message: _extractErrorMessage(response));
      }
    } catch (e) {
      CustomSnackBar.failure(message: 'Registration failed: $e');
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  /// Register a new company account.
  Future<void> registerCompany() async {
    _loader.showLoader();

    try {
      final data =
          Map<String, dynamic>.from(companyRegistrationData)
            ..['authProvider'] ??= 'local'
            ..remove('profileImageFile'); // never send the raw File object

      final response = await authRepo.registerCompany(data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = response.body?['token']?.toString();
        if (token == null || token.isEmpty) {
          CustomSnackBar.failure(
            message:
                'Signup succeeded but no verification session was returned',
          );
          return;
        }

        await authRepo.saveUserToken(token);
        currentAccountType.value = AccountType.company;

        final companyJson = response.body?['company'];
        if (companyJson is Map<String, dynamic>) {
          final model = CompanyModel.fromJson(companyJson);
          await saveCompanyProfile(model);
          _fillCompanyForm();
        }

        pendingOtpFlow.value = PendingOtpFlow(
          accountType: AccountType.company,
          destination: _extractOtpDestination(response.body),
          message:
              _extractSuccessMessage(response) ??
              'Verification code sent to email',
          // Figma verifies the email right after the first form, then asks
          // for username, role and logo. Those are saved after OTP through
          // completeCompanyOnboarding().
          postVerifyRoute: AppRoutes.companyUsernameScreen,
        );

        CustomSnackBar.success(
          message:
              pendingOtpFlow.value?.message ??
              'Verification code sent to email',
        );
        Get.toNamed(AppRoutes.otpVerificationScreen);
      } else {
        CustomSnackBar.failure(message: _extractErrorMessage(response));
      }
    } catch (e) {
      CustomSnackBar.failure(message: 'Registration failed: $e');
    } finally {
      _loader.hideLoader();
    }
  }

  // ─── Auth — Login ─────────────────────────────────────────────────────────────

  /// Log in as a stylist and navigate to the stylist home screen.
  Future<void> loginStylist(String email, String password) async {
    _loader.showLoader();
    update();

    try {
      final response = await authRepo.loginStylist({
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        await authRepo.saveUserToken(response.body['token'] as String);
        await getProfile();
        if (stylistProfile.value?.isEmailVerified == true) {
          Get.offAllNamed(AppRoutes.homeScreen);
        } else {
          pendingOtpFlow.value = PendingOtpFlow(
            accountType: AccountType.stylist,
            destination: stylistProfile.value?.email,
            message: 'Verification code sent to email',
            postVerifyRoute: AppRoutes.setStylistUsernameScreen,
          );
          Get.offAllNamed(AppRoutes.otpVerificationScreen);
        }
      } else {
        CustomSnackBar.failure(message: _extractErrorMessage(response));
      }
    } catch (e) {
      CustomSnackBar.failure(message: 'An unexpected error occurred');
      debugPrint('loginStylist error: $e');
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  /// Log in as a company and navigate to the company home screen.
  Future<void> loginCompany(String email, String password) async {
    _loader.showLoader();
    update();

    try {
      final response = await authRepo.loginCompany({
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        await authRepo.saveUserToken(response.body['token'] as String);
        await getCompanyProfile();
        if (companyProfile.value?.isEmailVerified == true) {
          Get.offAllNamed(AppRoutes.companyHomePage);
        } else {
          pendingOtpFlow.value = PendingOtpFlow(
            accountType: AccountType.company,
            destination: companyProfile.value?.email,
            message: 'Verification code sent to email',
            postVerifyRoute: AppRoutes.companyHomePage,
          );
          Get.offAllNamed(AppRoutes.otpVerificationScreen);
        }
      } else {
        CustomSnackBar.failure(message: _extractErrorMessage(response));
      }
    } catch (e) {
      CustomSnackBar.failure(message: 'An unexpected error occurred');
      debugPrint('loginCompany error: $e');
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  // ─── Auth — OTP ───────────────────────────────────────────────────────────────

  Future<bool> verifyOtp(String otp) async {
    _loader.showLoader();
    update();

    try {
      final flow = pendingOtpFlow.value;
      if (flow == null) {
        CustomSnackBar.failure(
          message: 'Verification session expired. Please sign up again.',
        );
        return false;
      }

      final response = await authRepo.verifyOtp({'otp': otp});

      if (response.statusCode == 200) {
        if (flow.accountType == AccountType.company) {
          await getCompanyProfile();
        } else {
          await getProfile();
        }

        pendingOtpFlow.value = null;
        CustomSnackBar.success(
          message: _extractSuccessMessage(response) ?? 'Account verified',
        );
        Get.offAllNamed(flow.postVerifyRoute);
        return true;
      }
      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('verifyOtp error: $e');
      CustomSnackBar.failure(message: 'Failed to verify code');
      return false;
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  Future<bool> resendOtp() async {
    _loader.showLoader();

    try {
      final response = await authRepo.resendOtp({});
      if (response.statusCode == 200) {
        final destination = _extractOtpDestination(response.body);
        if (destination != null && pendingOtpFlow.value != null) {
          pendingOtpFlow.value = pendingOtpFlow.value!.copyWith(
            destination: destination,
          );
        }

        final message =
            _extractSuccessMessage(response) ?? 'Verification code sent';
        final decoratedMessage =
            destination != null ? '$message to $destination' : message;
        CustomSnackBar.success(message: decoratedMessage);
        return true;
      }
      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('resendOtp error: $e');
      CustomSnackBar.failure(message: 'Failed to resend verification code');
      return false;
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  // ─── Auth — Google / Apple ──────────────────────────────────────────────────

  /// True while a provider sheet or the follow-up request is in flight, so the
  /// buttons can disable themselves without blocking the whole screen.
  final RxnString socialSignInInProgress = RxnString();

  /// Signs in with Google or Apple, creating the account on a first sign-in.
  ///
  /// There is deliberately no OTP step here: the provider already verified the
  /// email, so the API marks the account verified and the app goes straight to
  /// onboarding or home.
  Future<void> signInWithProvider({
    required String provider,
    required AccountType accountType,
  }) async {
    if (socialSignInInProgress.value != null) return;
    socialSignInInProgress.value = provider;
    update();

    try {
      final credential = provider == 'apple'
          ? await SocialAuthService.instance.signInWithApple()
          : await SocialAuthService.instance.signInWithGoogle();

      _loader.showLoader();
      final response = await authRepo.socialAuth(
        credential.toRequestBody(
          accountType: accountType == AccountType.company ? 'company' : 'stylist',
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        CustomSnackBar.failure(message: _extractErrorMessage(response));
        return;
      }

      final token = response.body?['token']?.toString();
      if (token == null || token.isEmpty) {
        CustomSnackBar.failure(message: 'Sign in succeeded but no session was returned');
        return;
      }
      await authRepo.saveUserToken(token);

      // A social account never has a pending OTP; clear any stale one so the
      // splash screen cannot bounce the user back into verification.
      pendingOtpFlow.value = null;

      final isCompany = accountType == AccountType.company;
      currentAccountType.value = isCompany ? AccountType.company : AccountType.stylist;

      if (isCompany) {
        await getCompanyProfile();
      } else {
        await getProfile();
      }

      final needsOnboarding = response.body?['requiresProfileCompletion'] == true;
      if (needsOnboarding) {
        Get.offAllNamed(
          isCompany ? AppRoutes.companyUsernameScreen : AppRoutes.setStylistUsernameScreen,
        );
      } else {
        Get.offAllNamed(isCompany ? AppRoutes.companyHomePage : AppRoutes.homeScreen);
      }
    } on SocialAuthCancelled {
      // The user backed out of the provider sheet. Nothing to say.
    } on SocialAuthFailure catch (error) {
      CustomSnackBar.failure(message: error.message);
    } catch (e) {
      debugPrint('signInWithProvider error: $e');
      CustomSnackBar.failure(message: 'An unexpected error occurred');
    } finally {
      socialSignInInProgress.value = null;
      _loader.hideLoader();
      update();
    }
  }

  // ─── Auth — forgot password ─────────────────────────────────────────────────

  /// Email whose reset is in progress, carried from the request screen to the
  /// code screen so the user does not have to type it twice.
  final RxnString pendingResetEmail = RxnString();

  /// Requests a reset code.
  ///
  /// A success here does **not** mean the email is registered — the API answers
  /// identically either way so that nobody can use this to discover accounts.
  /// The wording shown to the user reflects that.
  Future<bool> requestPasswordReset(String email) async {
    _loader.showLoader();
    update();
    try {
      final response = await authRepo.forgotPassword(email.trim());
      if (response.statusCode == 200) {
        pendingResetEmail.value = email.trim();
        CustomSnackBar.success(
          message: _extractSuccessMessage(response) ??
              'If that email has an account, a reset code is on its way.',
        );
        return true;
      }
      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('requestPasswordReset error: $e');
      CustomSnackBar.failure(message: 'An unexpected error occurred');
      return false;
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  /// Sets the new password. On success every session is invalidated, so the
  /// local one is cleared and the user is sent back to sign in.
  Future<bool> submitPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    final email = pendingResetEmail.value;
    if (email == null || email.isEmpty) {
      CustomSnackBar.failure(message: 'Start again from the forgot password screen');
      return false;
    }

    _loader.showLoader();
    update();
    try {
      final response = await authRepo.resetPassword(
        email: email,
        code: code.trim(),
        newPassword: newPassword,
      );

      if (response.statusCode == 200) {
        final isCompany = response.body?['accountType'] == 'company';
        pendingResetEmail.value = null;
        // The reset rotated the account token server-side, so anything cached
        // here is already dead.
        await authRepo.clearSharedData();
        stylistProfile.value = null;
        companyProfile.value = null;
        currentAccountType.value = null;
        pendingOtpFlow.value = null;

        CustomSnackBar.success(
          message: _extractSuccessMessage(response) ??
              'Password updated. Sign in with your new password.',
        );
        Get.offAllNamed(
          isCompany ? AppRoutes.companyLoginScreen : AppRoutes.stylistLoginScreen,
        );
        return true;
      }

      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('submitPasswordReset error: $e');
      CustomSnackBar.failure(message: 'An unexpected error occurred');
      return false;
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  // ─── Blocked accounts ───────────────────────────────────────────────────────

  final RxList<Map<String, dynamic>> blockedAccounts = <Map<String, dynamic>>[].obs;
  final RxBool blockedAccountsLoading = false.obs;

  Future<void> loadBlockedAccounts() async {
    blockedAccountsLoading.value = true;
    update();
    try {
      final response = await authRepo.getBlockedAccounts();
      if (response.statusCode == 200) {
        final list = response.body?['blocked'];
        blockedAccounts.value = list is List
            ? list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
            : <Map<String, dynamic>>[];
      } else {
        CustomSnackBar.failure(message: _extractErrorMessage(response));
      }
    } catch (e) {
      debugPrint('loadBlockedAccounts error: $e');
      CustomSnackBar.failure(message: 'Unable to load blocked accounts');
    } finally {
      blockedAccountsLoading.value = false;
      update();
    }
  }

  Future<bool> unblockAccount(String targetId) async {
    try {
      final response = await authRepo.unblockAccount(targetId);
      // The API answers 204 with no body on success.
      if (response.statusCode == 204 || response.statusCode == 200) {
        blockedAccounts.removeWhere((entry) => entry['account']?['id'] == targetId);
        CustomSnackBar.success(message: 'Account unblocked');
        return true;
      }
      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('unblockAccount error: $e');
      CustomSnackBar.failure(message: 'Unable to unblock account');
      return false;
    }
  }

  Future<bool> blockAccount(String targetId) async {
    try {
      final response = await authRepo.blockAccount(targetId);
      if (response.statusCode == 201 || response.statusCode == 200) {
        CustomSnackBar.success(message: 'Account blocked');
        return true;
      }
      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('blockAccount error: $e');
      CustomSnackBar.failure(message: 'Unable to block account');
      return false;
    }
  }

  /// Permanently deletes the signed-in account, then clears local state.
  /// Required by App Store Review Guideline 5.1.1(v) for Sign in with Apple.
  Future<bool> deleteAccount() async {
    _loader.showLoader();
    update();
    try {
      final isCompany = currentAccountType.value == AccountType.company;
      final response = await authRepo.deleteAccount(isCompany: isCompany);

      if (response.statusCode == 200) {
        await authRepo.clearSharedData();
        stylistProfile.value = null;
        companyProfile.value = null;
        currentAccountType.value = null;
        pendingOtpFlow.value = null;
        Get.offAllNamed(AppRoutes.getStarted);
        return true;
      }

      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      debugPrint('deleteAccount error: $e');
      CustomSnackBar.failure(message: 'Unable to delete account');
      return false;
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  Future<void> getProfile() async {
    update();
    try {
      final response = await authRepo.getStylistProfile();
      if (response.statusCode == 200) {
        final model = StylistModel.fromJson(response.body['stylist']);
        currentAccountType.value = AccountType.stylist;
        await saveStylistProfile(model);
        _fillStylistForm();
      } else if (_isSessionRejection(response)) {
        stylistProfile.value = null;
      }
      // Network / server errors keep the cached profile so an offline launch
      // doesn't log the user out.
    } catch (e) {
      debugPrint('getProfile error: $e');
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  Future<void> getCompanyProfile() async {
    update();
    try {
      final response = await authRepo.getCompanyProfile();
      if (response.statusCode == 200) {
        final model = CompanyModel.fromJson(response.body['company']);
        currentAccountType.value = AccountType.company;
        await saveCompanyProfile(model);
        _fillCompanyForm();
      } else if (_isSessionRejection(response)) {
        companyProfile.value = null;
      }
      // Network / server errors keep the cached profile so an offline launch
      // doesn't log the user out.
    } catch (e) {
      debugPrint('getCompanyProfile error: $e');
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  Future<void> saveChanges() async {
    _loader.showLoader();

    try {
      // 1. Upload new profile picture if one was selected.
      if (selectedImage.value != null) {
        final imgResponse = await authRepo.updateProfilePicture(
          selectedImage.value!,
        );

        if (imgResponse.statusCode != 200 && imgResponse.statusCode != 201) {
          CustomSnackBar.failure(message: 'Failed to upload image');
          return;
        }
      }

      // 2. Build the update payload from form fields.
      // Keys match PATCH /api/stylists/me ('phone', 'salonName' and
      // 'licensingCountry' were silently ignored, so those edits never saved).
      final body = <String, dynamic>{
        'fullName': nameController.text.trim(),
        'username': usernameController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'country': countryController.text.trim(),
        'state': stateController.text.trim(),
        'licenseNumber': licenseController.text.trim(),
        'saloonName': salonController.text.trim(),
        'certificationType': certTypeController.text.trim(),
        'licenseCountry': licenseCountryController.text.trim(),
      };

      final years = int.tryParse(yearsController.text);
      if (years != null) body['yearsOfExperience'] = years;

      // 3. Submit text data.
      final response = await authRepo.updateProfile(body);

      if (response.statusCode == 200) {
        await getProfile();
        Get.back();
        CustomSnackBar.success(message: 'Profile updated successfully');
      } else {
        CustomSnackBar.failure(
          message: response.body['message'] ?? 'Update failed',
        );
      }
    } catch (e) {
      debugPrint('saveChanges error: $e');
      CustomSnackBar.failure(message: 'An error occurred');
    } finally {
      _loader.hideLoader();
    }
  }

  Future<void> saveStylistChanges() async {
    _loader.showLoader();

    try {
      if (selectedImage.value != null) {
        final imgResponse = await authRepo.updateProfilePicture(
          selectedImage.value!,
        );

        if (imgResponse.statusCode != 200 && imgResponse.statusCode != 201) {
          CustomSnackBar.failure(message: 'Failed to upload image');
          return;
        }
      }

      // Keys match PATCH /api/stylists/me ('phone', 'salonName' and
      // 'licensingCountry' were silently ignored, so those edits never saved).
      final body = <String, dynamic>{
        'fullName': nameController.text.trim(),
        'username': usernameController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'country': countryController.text.trim(),
        'state': stateController.text.trim(),
        'licenseNumber': licenseController.text.trim(),
        'saloonName': salonController.text.trim(),
        'certificationType': certTypeController.text.trim(),
        'licenseCountry': licenseCountryController.text.trim(),
      };

      final years = int.tryParse(yearsController.text);
      if (years != null) body['yearsOfExperience'] = years;

      final response = await authRepo.updateProfile(body);

      if (response.statusCode == 200) {
        await getProfile();
        Get.back();
        CustomSnackBar.success(message: 'Profile updated successfully');
      } else {
        CustomSnackBar.failure(
          message: response.body['message'] ?? 'Update failed',
        );
      }
    } catch (e) {
      debugPrint('saveStylistChanges error: $e');
      CustomSnackBar.failure(message: 'An error occurred');
    } finally {
      _loader.hideLoader();
    }
  }

  Future<void> saveCompanyChanges() async {
    _loader.showLoader();

    try {
      String? profileImageUrl = companyProfile.value?.profileImageUrl;
      String? backgroundImageUrl = companyProfile.value?.backgroundImageUrl;

      if (selectedImage.value != null) {
        profileImageUrl = await uploadCompanyLogoAndGetUrl(
          selectedImage.value!,
        );
        if (profileImageUrl == null) return;
      }

      if (selectedBackgroundImage.value != null) {
        backgroundImageUrl = await uploadCompanyLogoAndGetUrl(
          selectedBackgroundImage.value!,
        );
        if (backgroundImageUrl == null) return;
      }

      final body = <String, dynamic>{
        'companyName': companyNameController.text.trim(),
        'username': usernameController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'country': countryController.text.trim(),
        'state': stateController.text.trim(),
        'role': roleController.text.trim(),
        'missionStatement': missionController.text.trim(),
        'about': aboutController.text.trim(),
        'saloonName': salonController.text.trim(),
        'licenseNumber': licenseController.text.trim(),
        'certificationType': certTypeController.text.trim(),
        'licenseCountry': licenseCountryController.text.trim(),
        'profileImageUrl': profileImageUrl,
        'backgroundImageUrl': backgroundImageUrl,
      };

      final years = int.tryParse(yearsController.text.trim());
      if (years != null) {
        body['yearsOfExperience'] = years;
      }

      final response = await authRepo.updateCompanyProfile(body);

      if (response.statusCode == 200) {
        await getCompanyProfile();
        Get.back();
        CustomSnackBar.success(message: 'Company profile updated successfully');
      } else {
        CustomSnackBar.failure(
          message: response.body['message'] ?? 'Update failed',
        );
      }
    } catch (e) {
      debugPrint('saveCompanyChanges error: $e');
      CustomSnackBar.failure(message: 'An error occurred');
    } finally {
      _loader.hideLoader();
    }
  }

  Future<void> saveCurrentProfileChanges() async {
    if (currentAccountType.value == AccountType.company) {
      await saveCompanyChanges();
    } else {
      await saveStylistChanges();
    }
  }

  /// Returns true when the stylist profile was updated.
  Future<bool> patchStylistData(
    Map<String, dynamic> data, {
    String? nextRoute,
  }) async {
    _loader.showLoader();
    update();

    try {
      final response = await authRepo.updateProfile(data);

      if (response.statusCode == 200) {
        if (nextRoute != null) {
          Get.toNamed(nextRoute);
        } else {
          CustomSnackBar.success(message: 'Successfully Updated');
        }
        return true;
      }
      CustomSnackBar.failure(message: _extractErrorMessage(response));
      return false;
    } catch (e) {
      CustomSnackBar.failure(message: 'Update failed');
      return false;
    } finally {
      _loader.hideLoader();
      update();
    }
  }

  // ─── Media ───────────────────────────────────────────────────────────────────

  Future<void> pickImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source);
    if (picked != null) {
      selectedImage.value = File(picked.path);
      Get.back();
    }
  }

  void removeImage() {
    selectedImage.value = null;
    Get.back();
  }

  /// Upload a media file and return its URL, or null on failure.
  Future<String?> uploadCompanyLogoAndGetUrl(File file) async {
    _loader.showLoader();

    try {
      final response = await authRepo.uploadMedia(file);

      if (response.statusCode == 200 || response.statusCode == 201) {
        dynamic body = response.body;

        // Decode if the body came back as a raw string.
        if (body is String) {
          try {
            body = jsonDecode(body);
          } catch (_) {}
        }

        final url =
            body['url'] ?? body['location'] ?? body['path'] ?? body['data'];

        if (url == null) {
          CustomSnackBar.failure(
            message: 'Upload succeeded but no URL returned',
          );
          return null;
        }

        return url.toString();
      }

      CustomSnackBar.failure(
        message:
            response.body is Map
                ? (response.body['message'] ?? 'Upload failed')
                : 'Upload failed',
      );
      return null;
    } catch (e) {
      CustomSnackBar.failure(message: 'Logo upload error: $e');
      return null;
    } finally {
      _loader.hideLoader();
    }
  }

  // ─── Username Availability ────────────────────────────────────────────────────

  Future<void> checkUsernameAvailability(String username) async {
    if (username.isEmpty) {
      usernameCheckStatus.value = 0;
      usernameCheckMessage.value = '';
      return;
    }

    usernameCheckStatus.value = 1; // checking…

    try {
      final response = await authRepo.checkUsernameAvailability(username);

      if (response.statusCode == 200) {
        final isAvailable = response.body['available'] as bool? ?? false;
        usernameCheckStatus.value = isAvailable ? 2 : 3;
        usernameCheckMessage.value =
            isAvailable ? 'Username is available' : 'Username is already taken';
      } else {
        usernameCheckStatus.value = 3;
        usernameCheckMessage.value = 'Unable to validate username';
      }
    } catch (e) {
      usernameCheckStatus.value = 3;
      usernameCheckMessage.value = 'Connection error';
      debugPrint('checkUsernameAvailability error: $e');
    }
  }

  // ─── Company onboarding (after OTP) ─────────────────────────────────────────

  /// Saves the username, role, mission statement and logo collected after the
  /// email was verified, then opens the company home. Pass [skipProfile] for
  /// "Skip, I'll do it later": username and role are still saved.
  Future<void> completeCompanyOnboarding({
    String? missionStatement,
    bool skipProfile = false,
  }) async {
    _loader.showLoader();
    try {
      String? logoUrl;
      if (!skipProfile && selectedImage.value != null) {
        // Previously the logo picked here was never uploaded at all.
        logoUrl = await uploadCompanyLogoAndGetUrl(selectedImage.value!);
        if (logoUrl == null) return;
      }

      final body = <String, dynamic>{
        'username': companyRegistrationData['username'],
        'role': companyRegistrationData['role'],
        if (!skipProfile && (missionStatement?.trim().isNotEmpty ?? false))
          'missionStatement': missionStatement!.trim(),
        if (logoUrl != null) 'profileImageUrl': logoUrl,
      }..removeWhere((_, value) => value == null || value.toString().isEmpty);

      if (body.isNotEmpty) {
        final response = await authRepo.updateCompanyProfile(body);
        if (response.statusCode != 200) {
          CustomSnackBar.failure(message: _extractErrorMessage(response));
          return;
        }
      }

      await getCompanyProfile();
      selectedImage.value = null;
      companyRegistrationData.clear();
      Get.offAllNamed(AppRoutes.companyHomePage);
    } catch (e) {
      debugPrint('completeCompanyOnboarding error: $e');
      CustomSnackBar.failure(message: 'Could not save your profile');
    } finally {
      _loader.hideLoader();
    }
  }

  // ─── Password ────────────────────────────────────────────────────────────────

  bool get isCompanySession =>
      currentAccountType.value == AccountType.company ||
      (currentAccountType.value == null && companyProfile.value != null);

  /// Returns true when the password was changed.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _loader.showLoader();
    try {
      final response = await authRepo.changePassword(
        isCompany: isCompanySession,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        CustomSnackBar.success(
          message: _extractSuccessMessage(response) ?? 'Password updated',
        );
        return true;
      }
      CustomSnackBar.failure(
        message:
            response.statusCode == 401
                ? 'Your current password is incorrect'
                : _extractErrorMessage(response),
      );
      return false;
    } catch (e) {
      CustomSnackBar.failure(message: 'Could not change password');
      return false;
    } finally {
      _loader.hideLoader();
    }
  }

  // ─── Session ─────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await authRepo.clearSharedData();
    pendingOtpFlow.value = null;
    stylistProfile.value = null;
    companyProfile.value = null;
    Get.offAllNamed(AppRoutes.getStarted);
    update();
  }

  Future<void> exitOtpFlowToLogin() async {
    final flowAccountType =
        pendingOtpFlow.value?.accountType ??
        currentAccountType.value ??
        (companyProfile.value != null
            ? AccountType.company
            : AccountType.stylist);

    await authRepo.clearSharedData();
    pendingOtpFlow.value = null;
    stylistProfile.value = null;
    companyProfile.value = null;

    final route =
        flowAccountType == AccountType.company
            ? AppRoutes.companyLoginScreen
            : AppRoutes.stylistLoginScreen;

    Get.offAllNamed(route);
    update();
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  bool _isSessionRejection(Response response) {
    final code = response.statusCode;
    return code == 401 || code == 403 || code == 404;
  }

  /// Whether a bearer token is available to authenticate profile requests.
  bool get hasSessionToken => authRepo.hasSessionToken;

  /// Account type implied by the cached profile from the last session.
  Future<AccountType?> cachedAccountType() async {
    if (await authRepo.loadCompanyProfile() != null) return AccountType.company;
    if (await authRepo.loadStylistProfile() != null) return AccountType.stylist;
    return null;
  }

  /// Wipe a session the server no longer accepts, without navigating.
  Future<void> clearRejectedSession() async {
    await authRepo.clearSharedData();
    pendingOtpFlow.value = null;
    stylistProfile.value = null;
    companyProfile.value = null;
  }

  /// Extract a human-readable error message from a [Response].
  String _extractErrorMessage(Response response) {
    if (response.body is Map) {
      return (response.body['error'] ?? response.body['message'])?.toString() ??
          response.statusText ??
          'An unknown error occurred';
    }
    return response.statusText ?? 'An unknown error occurred';
  }

  String? _extractSuccessMessage(Response response) {
    if (response.body is Map) {
      return response.body['message']?.toString();
    }
    return response.statusText;
  }

  String? _extractOtpDestination(dynamic body) {
    if (body is! Map) return null;
    final delivery = body['otpDelivery'];
    if (delivery is Map) {
      final destination = delivery['destination']?.toString().trim();
      if (destination != null && destination.isNotEmpty) {
        return destination;
      }
    }
    return null;
  }
}

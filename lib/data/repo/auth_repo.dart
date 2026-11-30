import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_swatcher/data/api/api_client.dart';
import 'package:smart_swatcher/models/company_model.dart';
import 'package:smart_swatcher/utils/app_constants.dart';

import '../../models/stylist_model.dart';
import '../../helpers/multipart_file_helper.dart';

class AuthRepo extends GetxService {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  AuthRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> uploadMedia(File file) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${apiClient.baseUrl}/api/media/upload'),
    );

    request.files.add(await multipartFileFromPath('file', file.path));

    return await apiClient.postMultipartData('/api/media/upload', request);
  }

  Future<Response> registerCompanyMultipart(Map<String, dynamic> body) async {
    final File? imageFile = body['profileImageFile'];

    final uri = Uri.parse('${apiClient.baseUrl}/api/companies/signup');
    final request = http.MultipartRequest('POST', uri);

    // ✅ Accept json back
    request.headers['Accept'] = 'application/json';

    // ✅ Add auth header if you have it (usually empty for signup but safe)
    final headers = Map<String, String>.from(apiClient.mainHeadersForMultipart);
    request.headers.addAll(headers);

    // ✅ Clean up bad characters (your state had a trailing apostrophe)
    String clean(dynamic v) => v.toString().trim().replaceAll("'", "");

    // ---- REQUIRED (make sure backend sees them) ----
    final email = clean(body['email'] ?? '');
    final password = clean(body['password'] ?? '');
    final phoneNumber = clean(body['phoneNumber'] ?? body['phone'] ?? '');

    // Force what the error message calls it: "local sign up"
    // Some backends treat "email" as provider but actually expect "local"
    request.fields['authProvider'] = 'local';

    // Add these in multiple forms so backend can pick what it expects
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['phoneNumber'] = phoneNumber; // swagger style
    request.fields['phone'] = phoneNumber; // common backend style

    // ---- Add rest of fields (strings) ----
    void addField(String key, dynamic value) {
      if (value == null) return;
      final val = clean(value);
      if (val.isEmpty) return;
      request.fields[key] = val;
    }

    addField('companyName', body['companyName']);
    addField('username', body['username']);
    addField('country', body['country']);
    addField('state', body['state']);
    addField('role', body['role']);
    addField('missionStatement', body['missionStatement']);

    // ---- Attach file ----
    if (imageFile != null) {
      request.files.add(
        await multipartFileFromPath(
          'profileImage', // ✅ if backend expects another key, change it here
          imageFile.path,
          filename: p.basename(imageFile.path),
        ),
      );
    }

    // Send with your existing helper
    final res = await apiClient.postMultipartData(
      '/api/companies/signup',
      request,
    );

    // If your helper returns body as string, decode it
    if (res.body is String) {
      try {
        return Response(
          statusCode: res.statusCode,
          body: jsonDecode(res.body),
          statusText: res.statusText,
        );
      } catch (_) {}
    }

    return res;
  }

  Future<Response> registerCompany(Map<String, dynamic> body) async {
    return await apiClient.postData('/api/companies/signup', body);
  }

  Future<void> clearSharedData() async {
    apiClient.clearHeader();
    await sharedPreferences.remove(AppConstants.authToken);
    await sharedPreferences.clear();
  }

  Future<Response> updateProfilePicture(File file) async {
    final uri = Uri.parse(
      '${AppConstants.UPLOAD_BASE_URL}/api/media/profile-picture',
    );
    var request = http.MultipartRequest('POST', uri);

    var multipartFile = await multipartFileFromPath('file', file.path);
    request.files.add(multipartFile);

    return await apiClient.postMultipartData(
      '/api/media/profile-picture',
      request,
    );
  }

  Future<void> saveStylistProfile(StylistModel stylistProfile) async {
    Map<String, dynamic> stylistJson = stylistProfile.toJson();
    await sharedPreferences.setString(
      AppConstants.STYLIST_KEY,
      jsonEncode(stylistJson),
    );
  }

  Future<StylistModel?> loadStylistProfile() async {
    String? stylistJson = sharedPreferences.getString(AppConstants.STYLIST_KEY);
    if (stylistJson == null) return null;
    return StylistModel.fromJson(jsonDecode(stylistJson));
  }

  Future<void> saveCompanyProfile(CompanyModel companyProfile) async {
    Map<String, dynamic> companyJson = companyProfile.toJson();
    await sharedPreferences.setString(
      AppConstants.COMPANY_KEY,
      jsonEncode(companyJson),
    );
  }

  Future<CompanyModel?> loadCompanyProfile() async {
    String? companyJson = sharedPreferences.getString(AppConstants.COMPANY_KEY);
    if (companyJson == null) return null;
    return CompanyModel.fromJson(jsonDecode(companyJson));
  }

  // Profile lookups never auto-redirect on 401. The splash screen probes these
  // during startup, and a global redirect from each one raced the splash
  // routing (and could bounce a valid company off a stylist-only endpoint).
  Future<Response> getStylistProfile() async {
    return await apiClient.getData(
      AppConstants.STYLIST_PROFILE_URI,
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> getCompanyProfile() async {
    return await apiClient.getData(
      AppConstants.COMPANY_PROFILE_URI,
      redirectOnUnauthorized: false,
    );
  }

  bool get hasSessionToken => apiClient.hasToken;

  /// A wrong current password comes back as 401, which must stay on the
  /// screen as an error instead of logging the user out.
  Future<Response> changePassword({
    required bool isCompany,
    required String currentPassword,
    required String newPassword,
  }) async {
    return await apiClient.postData(
      isCompany
          ? '/api/companies/change-password'
          : '/api/stylists/change-password',
      {'currentPassword': currentPassword, 'newPassword': newPassword},
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> signUp(Map<String, dynamic> body) async {
    return await apiClient.postData(AppConstants.STYLIST_SIGN_UP, body);
  }

  /// Signs in with Google or Apple, creating the account if this is the first
  /// time. One endpoint covers both cases, so the app never has to guess which
  /// to call. A 401 here means the provider token was rejected, not that the
  /// session expired, so it must not trigger the global logout redirect.
  Future<Response> socialAuth(Map<String, dynamic> body) async {
    return await apiClient.postData(
      '/api/auth/social',
      body,
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> updateProfile(Map<String, dynamic> body) async {
    return await apiClient.patchData(AppConstants.PATCH_STYLIST_PROFILE, body);
  }

  Future<Response> updateCompanyProfile(Map<String, dynamic> body) async {
    return await apiClient.patchData('/api/companies/me', body);
  }

  Future<Response> loginStylist(Map<String, dynamic> body) async {
    return await apiClient.postData(
      AppConstants.LOGIN_STYLIST,
      body,
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> loginCompany(Map<String, dynamic> body) async {
    return await apiClient.postData(
      AppConstants.LOGIN_COMPANY,
      body,
      redirectOnUnauthorized: false,
    );
  }

  /// Asks the API to email a reset code. The response is deliberately the same
  /// whether or not the address has an account, so the UI must not treat a
  /// success as proof that the email is registered.
  Future<Response> forgotPassword(String email) async {
    return await apiClient.postData(
      '/api/auth/password/forgot',
      {'email': email},
      redirectOnUnauthorized: false,
    );
  }

  /// Completes a reset with the emailed code. Succeeding invalidates every
  /// existing session on that account, including this device's.
  Future<Response> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    return await apiClient.postData(
      '/api/auth/password/reset',
      {'email': email, 'code': code, 'newPassword': newPassword},
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> getBlockedAccounts() async {
    return await apiClient.getData('/api/blocks');
  }

  Future<Response> unblockAccount(String targetId) async {
    return await apiClient.deleteData('/api/blocks/$targetId');
  }

  Future<Response> blockAccount(String targetId) async {
    return await apiClient.postData('/api/blocks', {'targetId': targetId});
  }

  /// Permanently deletes the signed-in account. The API clears every personal
  /// field, detaches linked Google/Apple identities and invalidates the session,
  /// so there is nothing to undo afterwards.
  Future<Response> deleteAccount({required bool isCompany}) async {
    return await apiClient.deleteData(
      isCompany ? '/api/companies/me' : '/api/stylists/me',
      redirectOnUnauthorized: false,
    );
  }

  Future<bool> saveUserToken(String token) async {
    apiClient.updateHeader(token);
    return await sharedPreferences.setString(AppConstants.authToken, token);
  }

  Future<Response> verifyOtp(Map<String, dynamic> body) async {
    return await apiClient.postData(
      AppConstants.VERIFY_OTP,
      body,
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> resendOtp(Map<String, dynamic> body) async {
    return await apiClient.postData(
      AppConstants.RESEND_OTP,
      body,
      redirectOnUnauthorized: false,
    );
  }

  Future<Response> checkUsernameAvailability(String username) async {
    return await apiClient.getData(
      '${AppConstants.CHECK_USERNAME}?username=$username',
    );
  }
}

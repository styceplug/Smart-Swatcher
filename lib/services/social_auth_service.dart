import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../config/app_environment.dart';

/// What the backend needs to identify the user, regardless of which sheet they
/// came from. This is the only file in the app that knows either provider SDK.
class SocialCredential {
  const SocialCredential({
    required this.provider,
    required this.idToken,
    this.rawNonce,
    this.fullName,
  });

  /// 'google' or 'apple', matching the API's `provider` field.
  final String provider;
  final String idToken;
  final String? rawNonce;

  /// Apple returns the name to the client on the very first authorization only,
  /// and never puts it in the token. If it is not forwarded now, it is lost.
  final String? fullName;

  Map<String, dynamic> toRequestBody({required String accountType}) {
    return <String, dynamic>{
      'accountType': accountType,
      'provider': provider,
      'idToken': idToken,
      if (rawNonce != null) 'nonce': rawNonce,
      if (fullName != null && fullName!.isNotEmpty) 'fullName': fullName,
    };
  }
}

/// The user dismissed the provider sheet. Not an error: callers stay put and
/// show nothing.
class SocialAuthCancelled implements Exception {
  const SocialAuthCancelled();
}

/// Something went wrong that the user should be told about.
class SocialAuthFailure implements Exception {
  const SocialAuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class SocialAuthService {
  SocialAuthService._();

  static final SocialAuthService instance = SocialAuthService._();

  bool _googleInitialized = false;

  /// `initialize` subscribes to the plugin's auth event stream, so calling it
  /// more than once would stack duplicate listeners. It is therefore done once
  /// and without a nonce -- google_sign_in 7.x only accepts a nonce here, not
  /// per `authenticate()` call, so a per-request nonce is not available for
  /// Google. Apple below does get one.
  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    if (!AppEnvironment.isGoogleSignInConfigured) {
      throw const SocialAuthFailure('Google sign-in is not configured for this build.');
    }
    await GoogleSignIn.instance.initialize(
      clientId: AppEnvironment.googleIosClientId.trim().isEmpty
          ? null
          : AppEnvironment.googleIosClientId.trim(),
      serverClientId: AppEnvironment.googleServerClientId.trim().isEmpty
          ? null
          : AppEnvironment.googleServerClientId.trim(),
    );
    _googleInitialized = true;
  }

  Future<SocialCredential> signInWithGoogle() async {
    await _ensureGoogleInitialized();

    try {
      final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
      final String? idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        // Almost always a configuration problem: without a serverClientId the
        // platform may hand back an account but no ID token to verify.
        throw const SocialAuthFailure(
          'Google did not return a sign-in token. Check the app configuration.',
        );
      }

      return SocialCredential(
        provider: 'google',
        idToken: idToken,
        fullName: account.displayName,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        throw const SocialAuthCancelled();
      }
      debugPrint('Google sign-in failed: ${error.code} ${error.description}');
      throw const SocialAuthFailure('Could not sign in with Google. Please try again.');
    }
  }

  /// Apple is offered on iOS always, and on Android only once the Services ID
  /// web flow is configured.
  Future<bool> isAppleAvailable() async {
    if (Platform.isAndroid && !AppEnvironment.isAppleAndroidConfigured) return false;
    try {
      return await SignInWithApple.isAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<SocialCredential> signInWithApple() async {
    final String rawNonce = _generateNonce();

    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        // Apple embeds this value in the token as given. The platform
        // convention is to hand it the SHA-256 and keep the raw value on the
        // device; the API accepts either form and checks it against rawNonce.
        nonce: _sha256Hex(rawNonce),
        webAuthenticationOptions: AppEnvironment.isAppleAndroidConfigured
            ? WebAuthenticationOptions(
                clientId: AppEnvironment.appleServicesId.trim(),
                redirectUri: Uri.parse(AppEnvironment.appleRedirectUri.trim()),
              )
            : null,
      );

      final String? idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthFailure(
          'Apple did not return a sign-in token. Please try again.',
        );
      }

      return SocialCredential(
        provider: 'apple',
        idToken: idToken,
        rawNonce: rawNonce,
        fullName: _joinAppleName(credential.givenName, credential.familyName),
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw const SocialAuthCancelled();
      }
      debugPrint('Apple sign-in failed: ${error.code} ${error.message}');
      throw const SocialAuthFailure('Could not sign in with Apple. Please try again.');
    } on SignInWithAppleNotSupportedException {
      throw const SocialAuthFailure('Sign in with Apple is not available on this device.');
    } on SignInWithAppleException catch (error) {
      debugPrint('Apple sign-in failed: $error');
      throw const SocialAuthFailure('Could not sign in with Apple. Please try again.');
    }
  }

  static String? _joinAppleName(String? givenName, String? familyName) {
    final parts = [givenName, familyName]
        .where((part) => part != null && part.trim().isNotEmpty)
        .map((part) => part!.trim());
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }

  static String _generateNonce([int length = 32]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  static String _sha256Hex(String value) =>
      sha256.convert(utf8.encode(value)).toString();
}

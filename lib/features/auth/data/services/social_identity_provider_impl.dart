import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/config/env.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/features/auth/domain/services/social_identity_provider.dart';

@LazySingleton(as: SocialIdentityProvider)
class SocialIdentityProviderImpl implements SocialIdentityProvider {
  static const MethodChannel _googleChannel = MethodChannel(
    'smart_translator/social_auth',
  );

  @override
  Future<String?> acquireIdToken({
    required String provider,
    required String nonce,
  }) async {
    try {
      return switch (provider.toLowerCase()) {
        'google' => await _googleIdToken(nonce),
        _ => throw const AppException(
          'This sign-in provider is not supported.',
        ),
      };
    } on PlatformException catch (error) {
      if (error.code.toLowerCase().contains('cancel')) return null;
      throw const AppException('Social sign-in could not be completed.');
    }
  }

  Future<String?> _googleIdToken(String nonce) async {
    if (Env.googleWebClientId.isEmpty) {
      throw const AppException(
        'Google sign-in is not configured for this build.',
      );
    }

    final arguments = <String, String>{
      'nonce': nonce,
      'serverClientId': Env.googleWebClientId,
    };
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      if (Env.googleIosClientId.isEmpty) {
        throw const AppException(
          'Google sign-in is not configured for this build.',
        );
      }
      arguments['clientId'] = Env.googleIosClientId;
    } else if (defaultTargetPlatform != TargetPlatform.android) {
      throw const AppException(
        'Google sign-in is not available on this device.',
      );
    }

    final idToken = await _googleChannel.invokeMethod<String>(
      'googleSignIn',
      arguments,
    );
    if (idToken == null || idToken.isEmpty) {
      throw const AppException('Google did not return an identity token.');
    }
    return idToken;
  }
}

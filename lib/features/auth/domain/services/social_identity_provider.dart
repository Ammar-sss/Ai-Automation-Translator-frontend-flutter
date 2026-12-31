abstract interface class SocialIdentityProvider {
  Future<String?> acquireIdToken({
    required String provider,
    required String nonce,
  });
}

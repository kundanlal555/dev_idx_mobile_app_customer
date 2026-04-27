import '../AppUtils/shared_preferences.dart';

class TokenRepository {
  Future<String?> getAccessToken() async {
    return PrefUtils().getToken();
  }

  Future<void> persistAccessToken(String accessToken) async {
    await PrefUtils().saveToken(accessToken);
  }

  Future<Duration> getAccessTokenRemainingTime() async {
    final expiry = await PrefUtils().getSessionExpiry();

    if (expiry == null) {
      return Duration.zero; // expired or not set
    }

    final remaining = expiry.difference(DateTime.now());

    return remaining.isNegative ? Duration.zero : remaining;
  }

  Future<bool> isTokenExpired() async {
    return PrefUtils().isTokenExpiredSync();
  }
}
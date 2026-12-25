import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveAccessToken(String token);
  Future<void> saveRefreshToken(String refreshToken);

  Future<void> saveEmail(String email);
  Future<String?> getEmail();

  /// The signed-in account's own email (not the remembered login field
  /// above, which can be a phone number or blank): used to resume the
  /// Forgot password flow without asking for it again.
  Future<void> saveAccountEmail(String email);
  Future<String?> getAccountEmail();
  /// Drops the password that older versions of the app kept.
  Future<void> deleteLegacyPassword();
  Future<void> saveRememberPassword(bool rememberPassword);
  Future<bool?> getRememberPassword();
  Future<void> saveDarkMode(bool isDarkMode);
  Future<bool?> getDarkMode();
  Future<void> saveLanguage(String language);
  Future<String?> getLanguage();
  Future<void> saveBiometricsEnabled(bool isBiometricsEnabled);
  Future<bool?> getBiometricsEnabled();
  Future<void> saveChatWithAIEnabled(bool isChatWithAIEnabled);
  Future<bool?> getChatWithAIEnabled();

  Future<void> saveDeviceId(String deviceId);
  Future<String?> getDeviceId();

  Future<void> saveUserId(String userId);
  Future<String?> getUserId();
  Future<void> saveAccountTier(String tier);
  Future<String?> getAccountTier();
  Future<void> saveTrialEndsAt(DateTime? endsAt);
  Future<DateTime?> getTrialEndsAt();
  Future<void> saveSetupDone(bool done);
  Future<bool?> getSetupDone();
  Future<void> saveSignedInAt(DateTime time);
  Future<DateTime?> getSignedInAt();

  /// Ends the stored session: the tokens and what was known about the account.
  /// The device id, the remembered identifier and the settings stay.
  Future<void> clearTokens();
}

class SecureTokenStorage implements TokenStorage {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _emailKey = 'email';
  static const _accountEmailKey = 'account_email';
  static const _passwordKey = 'password';
  static const _rememberPasswordKey = 'remember_password';
  static const _darkModeKey = 'dark_mode';
  static const _languageKey = 'language';
  static const _biometricsEnabledKey = 'biometrics_enabled';
  static const _chatWithAIEnabledKey = 'chat_with_ai_enabled';
  static const _deviceIdKey = 'device_id';
  static const _userIdKey = 'user_id';
  static const _accountTierKey = 'account_tier';
  static const _trialEndsAtKey = 'trial_ends_at';
  static const _setupDoneKey = 'setup_done';
  static const _signedInAtKey = 'signed_in_at';
  final FlutterSecureStorage _storage;

  static final SecureTokenStorage instance = SecureTokenStorage._internal();

  SecureTokenStorage._internal()
    : _storage = const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      );
  factory SecureTokenStorage() => instance;

  @override
  Future<void> clearTokens() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _accountTierKey);
    await _storage.delete(key: _trialEndsAtKey);
    await _storage.delete(key: _setupDoneKey);
    await _storage.delete(key: _signedInAtKey);
    await _storage.delete(key: _accountEmailKey);
  }

  @override
  Future<String?> getAccessToken() => _storage.read(key: _accessKey);

  @override
  Future<String?> getRefreshToken() => _storage.read(key: _refreshKey);

  @override
  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessKey, value: token);

  @override
  Future<void> saveRefreshToken(String refreshToken) =>
      _storage.write(key: _refreshKey, value: refreshToken);

  @override
  Future<void> saveEmail(String email) =>
      _storage.write(key: _emailKey, value: email);

  @override
  Future<String?> getEmail() => _storage.read(key: _emailKey);

  @override
  Future<void> saveAccountEmail(String email) =>
      _storage.write(key: _accountEmailKey, value: email);

  @override
  Future<String?> getAccountEmail() => _storage.read(key: _accountEmailKey);

  @override
  Future<void> deleteLegacyPassword() => _storage.delete(key: _passwordKey);

  @override
  Future<void> saveRememberPassword(bool rememberPassword) => _storage.write(
    key: _rememberPasswordKey,
    value: rememberPassword.toString(),
  );

  @override
  Future<bool?> getRememberPassword() =>
      _storage.read(key: _rememberPasswordKey).then((value) => value == "true");

  @override
  Future<void> saveDarkMode(bool isDarkMode) =>
      _storage.write(key: _darkModeKey, value: isDarkMode.toString());

  @override
  Future<bool?> getDarkMode() => _storage
      .read(key: _darkModeKey)
      .then((value) => value == null ? null : value == "true");

  @override
  Future<void> saveLanguage(String language) =>
      _storage.write(key: _languageKey, value: language);

  @override
  Future<String?> getLanguage() => _storage.read(key: _languageKey);

  @override
  Future<void> saveBiometricsEnabled(bool isBiometricsEnabled) => _storage
      .write(key: _biometricsEnabledKey, value: isBiometricsEnabled.toString());

  @override
  Future<bool?> getBiometricsEnabled() => _storage
      .read(key: _biometricsEnabledKey)
      .then((value) => value == null ? null : value == "true");

  @override
  Future<void> saveChatWithAIEnabled(bool isChatWithAIEnabled) => _storage
      .write(key: _chatWithAIEnabledKey, value: isChatWithAIEnabled.toString());

  @override
  Future<bool?> getChatWithAIEnabled() => _storage
      .read(key: _chatWithAIEnabledKey)
      .then((value) => value == null ? null : value == "true");

  @override
  Future<void> saveDeviceId(String deviceId) =>
      _storage.write(key: _deviceIdKey, value: deviceId);

  @override
  Future<String?> getDeviceId() => _storage.read(key: _deviceIdKey);

  @override
  Future<void> saveUserId(String userId) =>
      _storage.write(key: _userIdKey, value: userId);

  @override
  Future<String?> getUserId() => _storage.read(key: _userIdKey);

  @override
  Future<void> saveAccountTier(String tier) =>
      _storage.write(key: _accountTierKey, value: tier);

  @override
  Future<String?> getAccountTier() => _storage.read(key: _accountTierKey);

  @override
  Future<void> saveTrialEndsAt(DateTime? endsAt) => _storage.write(
    key: _trialEndsAtKey,
    value: endsAt?.toUtc().toIso8601String(),
  );

  @override
  Future<DateTime?> getTrialEndsAt() => _readTime(_trialEndsAtKey);

  @override
  Future<void> saveSetupDone(bool done) =>
      _storage.write(key: _setupDoneKey, value: done.toString());

  @override
  Future<bool?> getSetupDone() => _storage
      .read(key: _setupDoneKey)
      .then((value) => value == null ? null : value == 'true');

  @override
  Future<void> saveSignedInAt(DateTime time) => _storage.write(
    key: _signedInAtKey,
    value: time.toUtc().toIso8601String(),
  );

  @override
  Future<DateTime?> getSignedInAt() => _readTime(_signedInAtKey);

  Future<DateTime?> _readTime(String key) async =>
      DateTime.tryParse(await _storage.read(key: key) ?? '');
}

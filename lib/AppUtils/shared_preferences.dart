import 'dart:convert';
import 'dart:ffi';

import '../SocketService/socket_service.dart';

import '../AppUtils/app_export_file.dart';
import '../Model/ChatModel/chat_member_list_model.dart';

class PrefUtils {
  static late SharedPreferences _prefsInstance;
  static final PrefUtils _singleton = PrefUtils._internal();

  static const JsonDecoder _decoder = JsonDecoder();
  static const JsonEncoder _encoder = JsonEncoder.withIndent('  ');
  var _prefs;

  PrefUtils._internal() {
    _prefs ??= SharedPreferences.getInstance();
  }

  static Future<SharedPreferences> init() async {
    _prefsInstance = await SharedPreferences.getInstance();

    return _prefsInstance;
  }

  factory PrefUtils() {
    return _singleton;
  }

  Future<bool> _savePref(String key, Object? value) async {
    var prefs = _prefsInstance;
    if (prefs.containsKey(key)) {
      prefs.remove(key);
    }
    if (value is bool) {
      return prefs.setBool(key, value);
    } else if (value is int) {
      return prefs.setInt(key, value);
    } else if (value is String) {
      return prefs.setString(key, value);
    } else if (value is Double || value is Float) {
      return prefs.setDouble(key, value as double);
    }
    return false;
  }

  void clear() {
    var rememberMe = _getPref(_rememberMe);
    _prefsInstance.remove(_sessionExpiry);
    _prefsInstance.remove(_userLogin);
    _prefsInstance.remove(_setLocation);
    _prefsInstance.remove(_companyId);
    _prefsInstance.remove(_agentId);
    _prefsInstance.remove(_agentId);
    _prefsInstance.remove(_rememberMe);
    _prefsInstance.remove(_homeDetail);
    _prefsInstance.remove(_homeDetail);
    _prefsInstance.remove(_useDeviceSetting);
    _prefsInstance.remove(_favouriteChat);
    _prefsInstance.remove(_password);
    _prefsInstance.remove(_email);
    _prefsInstance.remove(_keyRefreshToken);
    _prefsInstance.remove(_keyAccessToken);
    _prefsInstance.remove(_keyTokenExpiry);
    _prefsInstance.remove(_deepLinkUrl);
    _prefsInstance.remove(_chatList);
    _prefsInstance.remove(_favouriteChat);
    SocketService.instance.disconnect();
  }

  void clearChat(int type) {
    if (type == 1) {
      _prefsInstance.remove(_chatList);
    } else {
      _prefsInstance.remove(_favouriteChat);
    }
  }

  void clearAllSharedPrefer() {
    _prefsInstance.remove(_companyDetail);
    _prefsInstance.remove(_agentId);
    _prefsInstance.clear(); // ALL keys gone

    SocketService.instance.disconnect();
  }

  void clearDeepLinkUrlSharedPrefer() {
    _prefsInstance.remove(_companyDetail);
    _prefsInstance.remove(_agentId);

    _prefsInstance.remove(_deepLinkUrl);
  }

  void clearDeepLinkUrl() {


    _prefsInstance.remove(_deepLinkUrl);
  }

  void homeDetailClear() {
    _prefsInstance.remove(_homeDetail);
  }

  void saveUserModel(LoginData userLogin) {
    String value = _encoder.convert(userLogin.toJson());
    _savePref(_userLogin, value);
  }

  // Apple credential cache — keyed by Apple userIdentifier (stable UID)
  void saveAppleCredentials({
    required String uid,
    required String email,
    required String givenName,
    required String familyName,
  }) {
    _savePref('apple_email_$uid', email);
    _savePref('apple_given_$uid', givenName);
    _savePref('apple_family_$uid', familyName);
  }

  String? getAppleCachedEmail(String uid) =>
      _prefsInstance.getString('apple_email_$uid');

  String? getAppleCachedGivenName(String uid) =>
      _prefsInstance.getString('apple_given_$uid');

  String? getAppleCachedFamilyName(String uid) =>
      _prefsInstance.getString('apple_family_$uid');

  /// ✅ FIXED: Proper session expiry saving
  Future<void> saveSessionExpiry(Duration sessionDuration) async {
    try {
      final expiryDate = DateTime.now().add(sessionDuration);

      // ✅ Save expiry date as ISO string
      _savePref(_sessionExpiry, expiryDate.toIso8601String());
    } catch (e) {}
  }

  /// ✅ FIXED: Session expiry GET method with proper parameter
  /// ✅ FIXED: Session expiry GET with proper SharedPreferences
  Future<DateTime?> getSessionExpiry() async {
    try {
      // ✅ STEP 1: Get STORED STRING VALUE (not key!)
      final expiryStr = _getPref(_sessionExpiry); // Use your actual key

      if (expiryStr == null || expiryStr.isEmpty) {
        return null;
      }

      // ✅ STEP 2: Parse with TRY-CATCH for safety
      final expiryDate = DateTime.tryParse(expiryStr);
      if (expiryDate == null) {
        _prefsInstance.remove(_sessionExpiry); // Clear invalid data
        return null;
      }

      return expiryDate;
    } catch (e) {
      _prefsInstance.remove(_sessionExpiry);
      return null;
    }
  }

  Future<void> saveFavourite(ApiResponse<ChatMemberListModel?> response) async {
    // 2. Fresh API call

    try {
      String value = jsonEncode(response.data!.toJson()); // ✅ Use jsonEncode
      printLog("Saving JSON length:", "${value.length}");

      _savePref(_favouriteChat, value); // ✅ AWAIT async save
    } catch (e) {
      printLog("Errorsave", e.toString());
    }
  }

  Future<void> clearChatList() async {
    if (_prefsInstance.containsKey(_favouriteChat)) {
      await _prefsInstance.remove(_favouriteChat);

      printLog("Removed key:", " $_favouriteChat");
    } else if (_prefsInstance.containsKey(_chatList)) {
      {
        await _prefsInstance.remove(_chatList);
      }
    }
  }

  // Main chat list cache
  Future<void> saveChatListCache(
    ApiResponse<ChatMemberListModel?> response,
  ) async {
    try {
      String value = jsonEncode(response.data!.toJson()); // ✅ Use jsonEncode
      printLog("Saving JSON length:", "${value.length}");

      _savePref(_chatList, value); // ✅ AWAIT async save
      _savePref(_chatList, value);
    } catch (e) {
      printLog("saveChatListCache error", e.toString());
    }
  }

  // Get from local SharedPreferences
  Future<ChatMemberListModel?> getChatListCache() async {
    final user = _getPref(_chatList);
    printLog("getChatListCache", user.toString());
    if (user != null) {
      Map<String, dynamic> jsonMap = jsonDecode(user);
      return ChatMemberListModel.fromJson(jsonMap);
    } else {
      return null;
    }
  }

  // Get from local SharedPreferences
  Future<ChatMemberListModel?> getFavourite() async {
    final user = _getPref(_favouriteChat);
    printLog("user", user.toString());
    if (user != null) {
      Map<String, dynamic> jsonMap = jsonDecode(user);
      return ChatMemberListModel.fromJson(jsonMap);
    } else {
      return null;
    }
  }

  void saveMemberList(ApiResponse<ChatResponseModel?> response) {
    if (response.data != null && response.data!.data.isNotEmpty) {
      String value = _encoder.convert(response.data!.toJson());
      _savePref(_memberList, value);
    } else {
      _savePref(_memberList, null);
    }
  }

  Future<ChatResponseModel?> getMemberList() async {
    String? jsonString = await _getPref(
      _memberList,
    ); // Retrieve saved JSON string from preferences

    if (jsonString != null) {
      Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      return ChatResponseModel.fromJson(jsonMap); // Deserialize to your model
    }
    return null; // No data saved
  }

  void saveHomeModel(List<PropertyModel> propertyModel) {
    final value =
        propertyModel.isNotEmpty
            ? _encoder.convert(propertyModel.map((e) => e.toJson()).toList())
            : null;

    _savePref(_homeDetail, value);
  }

  // void saveClusterModel(List<ClusterModel> clusterModel) {
  //   final value =
  //       clusterModel.isNotEmpty
  //           ? _encoder.convert(clusterModel.map((e) => e.toJson()).toList())
  //           : null;
  //
  //   _savePref(_clusterModel, value);
  // }
  //
  // List<ClusterModel>? getClusterModel() {
  //   final user = _getPref(_clusterModel);
  //   if (user != null) {
  //     final List<dynamic> decodedList = _decoder.convert(user);
  //     return decodedList.map((e) => ClusterModel.fromJson(e)).toList();
  //   }
  //   return null;
  // }

  Future<void> saveSelectedPlace(SelectedPlace place) async {
    _savePref(_setLocation, place.toJson());
  }

  Future<void> saveCompanyId(String companyId) async {
    _savePref(_companyId, companyId);
  }

  Future<void> saveDeepLink(String url) async {
    _savePref(_deepLinkUrl, url);
  }

  String? getDeepUrl() {
    return _getPref(_deepLinkUrl) ?? '';
  }

  Future<void> saveToken(String accessToken) async {
    _savePref(_keyAccessToken, accessToken);
  }

  String? getToken() {
    return _getPref(_keyAccessToken);
  }

  Future<void> saveTokenExpiry(Duration tokenExpiry) async {
    final expiry = DateTime.now().add(tokenExpiry).toIso8601String();
    _savePref(_keyTokenExpiry, expiry);
  }

  String? getRefreshToken() {
    return _getPref(_keyRefreshToken);
  }

  Future<void> saveRefreshToken(String refreshToken) async {
    _savePref(_keyRefreshToken, refreshToken);
  }

  bool isTokenExpiredSync() {
    final expiryStr = _prefs.getString(_keyTokenExpiry);
    if (expiryStr == null) return true;
    return DateTime.now().isAfter(DateTime.parse(expiryStr));
  }

  Future<void> saveAgentId(String agentId) async {
    _savePref(_agentId, agentId);
  }

  String? getCompanyId() {
    return _getPref(_companyId);
  }

  String? getAgentId() {
    return _getPref(_agentId);
  }

  void saveThemeSystemMode(int? theme) {
    _savePref(_themeMode, theme);
  }

  int? getThemeSystemMode() {
    return _getPref(_themeMode);
  }

  void saveThemeDeviceSetting(bool theme) {
    _savePref(_useDeviceSetting, theme);
  }

  bool? getThemeDeviceSetting() {
    return _getPref(_useDeviceSetting);
  }

  LoginData? getUserModel() {
    var user = _getPref(_userLogin);
    if (user != null) {
      Map<String, dynamic> userMap = _decoder.convert(user);
      return LoginData.fromJson(userMap);
    } else {
      return null;
    }
  }

  List<Authpref>? loadAuthModel() {
    String? jsonString = _getPref(_socialDetail);
    if (jsonString == null) return [];
    List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Authpref.fromJson(json)).toList();
  }

  void saveAuthModel(List<Authpref>? authprefs) {
    String value = _encoder.convert(authprefs);
    _savePref(_socialDetail, value);
  }

  Future<void> saveCompanyDetail(CompanySetting? companySetting) async {
    if (companySetting == null) {
      await _savePref(_companyDetail, ''); // Or handle null differently
      return;
    }
    try {
      String value = jsonEncode(
        companySetting.toJson(),
      ); // Assume toJson() helper
      await _savePref(_companyDetail, value);
    } catch (e) {
      // Handle error (e.g., show snackbar)
    }
  }

  CompanySetting? loadCompanyDetail() {
    // Make async
    String? jsonString = _getPref(_companyDetail);
    if (jsonString == null || jsonString.isEmpty) return null;

    try {
      Map<String, dynamic> jsonMap = jsonDecode(jsonString); // Single object
      return CompanySetting.fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  List<PropertyModel>? getHomeModel() {
    final user = _getPref(_homeDetail);
    if (user != null) {
      final List<dynamic> decodedList = _decoder.convert(user);
      return decodedList.map((e) => PropertyModel.fromJson(e)).toList();
    }
    return null;
  }

  SelectedPlace? getLocationPerson() {
    var user = _getPref(_setLocation);
    if (user == null) return null;
    return SelectedPlace.fromJson(user);
  }

  void setEmailValue(String email) {
    _savePref(_email, email);
  }

  void setPasswordValue(String password) {
    _savePref(_password, password);
  }

  String? getEmailValue() {
    return _getPref(_email);
  }

  String? getPasswordValue() {
    return _getPref(_password);
  }

  void setRememberMe(bool rememberMe) {
    _savePref(_rememberMe, rememberMe);
  }

  bool? getRememberMe() {
    return _getPref(_rememberMe);
  }

  Future<void> clearSelectedPlace() async {
    await _prefs.remove(_setLocation);
  }

  T? _getPref<T>(String key) {
    // Cast as nullable — `SharedPreferences.get` returns null when the
    // key doesn't exist. The previous `as T` form crashed with
    // "type 'Null' is not a subtype of type 'String'" on first read.
    return _prefsInstance.get(key) as T?;
  }

  /// Contacts sync cache methods
  Future<void> saveContactsCache({
    required List<Map<String, dynamic>> contacts,
    required String hash,
    required int total,
    required int synced,
  }) async {
    final cacheData = {
      'contacts': contacts,
      'hash': hash,
      'lastSync': DateTime.now().toIso8601String(),
      'total': total,
      'synced': synced,
    };
    await _savePref(_contactsCacheKey, jsonEncode(cacheData));
  }

  Map<String, dynamic>? getContactsCache() {
    try {
      final raw = _prefsInstance.get(_contactsCacheKey);
      if (raw == null) return null;
      if (raw is String) {
        return jsonDecode(raw) as Map<String, dynamic>;
      }
      // Old format (Map) — clear it
      _prefsInstance.remove(_contactsCacheKey);
      return null;
    } catch (_) {
      return null;
    }
  }

  int getContactsSynced() => _getPref<int>(_syncedKey) ?? 0;

  List<Map<String, dynamic>>? getCachedContacts() {
    final cache = getContactsCache();
    if (cache == null || cache['contacts'] == null) return null;
    return (cache['contacts'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveContactsHash(String hash) async {
    await _savePref(_contactsHashKey, hash);
  }

  String? getContactsHash() => _getPref<String>(_contactsHashKey);

  Future<void> saveLastSync(DateTime lastSync) async {
    await _savePref(_lastSyncKey, lastSync.toIso8601String());
  }

  DateTime? getLastSync() {
    final syncStr = _getPref<String>(_lastSyncKey);
    return syncStr != null ? DateTime.tryParse(syncStr) : null;
  }

  Future<void> saveContactsTotal(int total) async {
    await _savePref(_totalKey, total);
  }

  int getContactsTotal() => _getPref<int>(_totalKey) ?? 0;

  Future<void> saveContactsSynced(int synced) async {
    await _savePref(_syncedKey, synced);
  }

  /// Clear all contacts cache
  Future<void> clearContactsCache() async {
    await Future.wait([
      _prefsInstance.remove(_contactsCacheKey),
      _prefsInstance.remove(_contactsHashKey),
      _prefsInstance.remove(_lastSyncKey),
      _prefsInstance.remove(_totalKey),
      _prefsInstance.remove(_syncedKey),
    ]);
  }

  static const String _userLogin = 'userLogin';
  static const String _sessionExpiry = 'session_expiry';
  static const String _setLocation = 'setLocation';
  static const String _themeMode = 'themeMode';
  static const String _rememberMe = '_rememberMe';
  static const String _email = '_email';
  static const String _companyId = 'companyId';
  static const String _agentId = 'agentId';
  static const String _memberList = 'MemberList';
  static const String _homeDetail = '_homeDetail';
  static const String _socialDetail = '_socialDetail';
  static const String _password = '_password';
  static const String _useDeviceSetting = 'useDeviceSetting';
  static const String _favouriteChat = '_favouriteChat';
  static const String _companyDetail = '_companyDetail';
  static const _keyAccessToken = 'token_access';
  static const _keyRefreshToken = 'token_refresh';
  static const _keyTokenExpiry = 'token_expiry';
  static const _deepLinkUrl = 'deep_link';
  static const _chatList = '_chatList';
  static const String _contactsCacheKey = "invite_contacts_cache";
  static const String _contactsHashKey = "invite_contacts_hash";
  static const String _lastSyncKey = "invite_contacts_last_sync";
  static const String _totalKey = "invite_contacts_total";
  static const String _syncedKey = "invite_contacts_synced";

  Future<void> clearSignup() async {
    await _prefs.remove(_companyId);
    await _prefs.remove(_agentId);
  }
}

/// Digits-only synthetic "phone" value for CallKit when [IOSParams.handleType]
/// is `number`. iOS validates [CXHandle.phoneNumber] and greys out Phone
/// Recents if the body is not numeric. We encode `userId` as `883` + 12 digits.
///
/// Use on iOS only; on Android use `'caller_<id>@idx.call'` where needed.
String iosCallKitSyntheticHandleForUserId(int userId) {
  const prefix = '883';
  final safe = userId <= 0 ? 0 : userId;
  var tail = safe.toRadixString(10);
  if (tail.length > 12) {
    tail = tail.substring(tail.length - 12);
  } else {
    tail = tail.padLeft(12, '0');
  }
  return '$prefix$tail';
}

/// Parses [iosCallKitSyntheticHandleForUserId] (or strips non-digits from
/// formatted strings). Returns null for legacy `caller_<id>@idx.call`.
int? iosCallerIdFromCallKitSyntheticHandle(String? rawHandle) {
  if (rawHandle == null || rawHandle.isEmpty) return null;
  final digitsOnly = rawHandle.replaceAll(RegExp(r'\D'), '');
  if (!digitsOnly.startsWith('883') || digitsOnly.length < 4) return null;
  final rest = digitsOnly.substring(3);
  return int.tryParse(rest);
}

/// Parses legacy email-shaped CallKit handles.
int? iosCallerIdFromLegacyIdxCallHandle(String? rawHandle) {
  if (rawHandle == null || rawHandle.isEmpty) return null;
  if (!rawHandle.startsWith('caller_') || !rawHandle.endsWith('@idx.call')) {
    return null;
  }
  final idStr = rawHandle
      .replaceFirst('caller_', '')
      .replaceFirst('@idx.call', '');
  return int.tryParse(idStr);
}

/// Resolves peer user id from whatever iOS stored in Phone Recents.
int? iosCallerIdFromAnyCallKitHandle(String? rawHandle) {
  final syn = iosCallerIdFromCallKitSyntheticHandle(rawHandle);
  if (syn != null && syn > 0) return syn;
  return iosCallerIdFromLegacyIdxCallHandle(rawHandle);
}

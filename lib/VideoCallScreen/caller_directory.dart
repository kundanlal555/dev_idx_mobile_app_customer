import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Preloads caller identity into the iOS native UserDefaults store so that
/// Phone Recents entries created by CallKit (incoming ring and outgoing
/// tap-back) can display the caller's human-readable name instead of the
/// raw `caller_<id>@idx.call` handle.
///
/// Architecture:
///   * VoIP push handler in AppDelegate already writes `last_call_info_<id>`
///     to UserDefaults for every received call. That covers everyone who has
///     called the current user.
///   * This service covers the REMAINING case: first-ever tap-back on a user
///     we have chat-app knowledge of but who hasn't called us yet. Call
///     [registerUser] / [registerUsers] whenever Flutter loads identity for
///     someone (chat list, chat detail header, contact profile, etc.).
///
/// Call from:
///   - Chat list provider `onLoaded` → `CallerDirectory.registerUsers(list)`
///   - Chat detail screen `initState` → `CallerDirectory.registerUser(...)`
///   - Any other place you resolve `{userId, name}` pairs.
///
/// No-op on non-iOS platforms.
class CallerDirectory {
  CallerDirectory._();

  static const _channel = MethodChannel('com.idxClient/audio');

  /// Registers one user's identity for CallKit Recents display.
  /// Safe to call repeatedly with the same data — last write wins.
  static Future<bool> registerUser({
    required int userId,
    required String name,
    int? chatId,
  }) async {
    if (!Platform.isIOS) return false;
    if (userId <= 0 || name.isEmpty) return false;
    try {
      final ok = await _channel.invokeMethod<bool>(
        'registerCaller',
        {
          'caller_id': '$userId',
          'caller_name': name,
          'chat_id': chatId?.toString() ?? '',
        },
      );
      return ok ?? false;
    } catch (e) {
      debugPrint('📞 CallerDirectory.registerUser error: $e');
      return false;
    }
  }

  /// Flags the device as logged-in or logged-out in native UserDefaults.
  /// The iOS VoIP push handler reads this to drop incoming call pushes
  /// after the user logs out — without it, the backend keeps the device's
  /// VoIP token and pushes continue arriving until server-side cleanup.
  ///
  /// Call `setLoggedIn(true)` after a successful login, `false` before
  /// clearing prefs in the logout flow.
  static Future<void> setLoggedIn(bool loggedIn) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<bool>(
        'setLoggedIn',
        {'logged_in': loggedIn},
      );
    } catch (e) {
      debugPrint('📞 CallerDirectory.setLoggedIn error: $e');
    }
  }

  /// Batch-registers many users at once. Preferred for chat-list loads —
  /// much cheaper than N method channel round-trips.
  ///
  /// Each entry should be `{id: int, name: String, chatId: int?}`.
  /// Returns the number of entries successfully written.
  static Future<int> registerUsers(List<CallerIdentity> users) async {
    if (!Platform.isIOS) return 0;
    if (users.isEmpty) return 0;
    try {
      final count = await _channel.invokeMethod<int>(
        'registerCallers',
        {
          'callers': users
              .where((u) => u.userId > 0 && u.name.isNotEmpty)
              .map((u) => {
                    'caller_id': '${u.userId}',
                    'caller_name': u.name,
                    'chat_id': u.chatId?.toString() ?? '',
                  })
              .toList(growable: false),
        },
      );
      return count ?? 0;
    } catch (e) {
      debugPrint('📞 CallerDirectory.registerUsers error: $e');
      return 0;
    }
  }
}

class CallerIdentity {
  const CallerIdentity({
    required this.userId,
    required this.name,
    this.chatId,
  });

  final int userId;
  final String name;
  final int? chatId;
}

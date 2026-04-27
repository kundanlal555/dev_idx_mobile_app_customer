// Unit tests for Phone Recents tap-back argument parsing logic.
//
// Flow: iOS user taps Recents → AppDelegate.continueUserActivity resolves
// caller info (three-tier: numeric handle → displayName lookup → most-recent
// fallback) → sends `onCallBack` MethodChannel → _onCallBackFromRecents parses.
//
// These tests cover the Dart-side parsing of the payload. Native-side
// resolution (UserDefaults lookup, INPerson.displayName handling) would need
// XCTest/SwiftTesting — not covered here.

import 'package:flutter_test/flutter_test.dart';

/// Mirrors the parsing logic in `_onCallBackFromRecents`.
/// Returns null if the args are invalid (caller_id missing / 0 / non-numeric).
({int callerId, String callerName, int chatId, bool audioOnly})? parseCallbackArgs(
  Map<String, dynamic> args,
) {
  final callerId = int.tryParse(args['caller_id']?.toString() ?? '0') ?? 0;
  final callerName = args['caller_name']?.toString() ?? '';
  final chatId = int.tryParse(args['chat_id']?.toString() ?? '0') ?? 0;
  final audioOnly = args['call_type'] != 'video';

  if (callerId <= 0) return null;
  return (
    callerId: callerId,
    callerName: callerName,
    chatId: chatId,
    audioOnly: audioOnly,
  );
}

void main() {
  group('Phone Recents tap-back — happy path', () {
    test('numeric handle resolution (tier 1: iOS preserves our caller_id)', () {
      // AppDelegate used callerId directly: Int(handleValue) != nil
      final args = <String, dynamic>{
        'caller_id': '1',
        'call_type': 'audio',
        'chat_id': '86',
        'caller_name': 'Systemss Admin',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 1);
      expect(result.chatId, 86);
      expect(result.callerName, 'Systemss Admin');
      expect(result.audioOnly, true);
    });

    test('displayName resolution (tier 2: iOS anonymized handle, lookup by name)', () {
      // AppDelegate got opaque handle "NGQwNjZ..." but resolved caller_id from
      // last_caller_by_name_Systemss Admin → {caller_id: "1", chat_id: "86"}
      final args = <String, dynamic>{
        'caller_id': '1',
        'call_type': 'audio',
        'chat_id': '86',
        'caller_name': 'Systemss Admin',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 1);
      expect(result.callerName, 'Systemss Admin');
    });

    test('most-recent fallback (tier 3: no name match, use most_recent_caller)', () {
      // AppDelegate used `most_recent_caller` UserDefaults entry
      final args = <String, dynamic>{
        'caller_id': '42',
        'call_type': 'audio',
        'chat_id': '100',
        'caller_name': 'Some Caller',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 42);
      expect(result.chatId, 100);
    });

    test('video call from Recents tap', () {
      final args = <String, dynamic>{
        'caller_id': '5',
        'call_type': 'video',
        'chat_id': '20',
        'caller_name': 'Video Caller',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.audioOnly, false);
    });
  });

  group('Phone Recents tap-back — rejection paths', () {
    test('returns null when native resolution failed (caller_id empty)', () {
      // AppDelegate logs: "could not resolve caller_id from displayName=..."
      // and skips sending — but test what happens if it's sent anyway
      final args = <String, dynamic>{
        'caller_id': '',
        'call_type': 'audio',
      };
      expect(parseCallbackArgs(args), isNull);
    });

    test('returns null when caller_id is 0', () {
      final args = <String, dynamic>{'caller_id': '0'};
      expect(parseCallbackArgs(args), isNull);
    });

    test('returns null when caller_id is missing', () {
      final args = <String, dynamic>{'call_type': 'audio'};
      expect(parseCallbackArgs(args), isNull);
    });

    test('returns null when caller_id is opaque hash (native failed to resolve)', () {
      // AppDelegate should have filtered this out, but defensive check
      final args = <String, dynamic>{
        'caller_id': 'NGQwNjZjMzEzYzk2ZGMzYzRjNjE4NjFmMjFjODliMDZmNjlkOTlkMjg1MWI',
      };
      expect(parseCallbackArgs(args), isNull);
    });

    test('returns null when caller_id is non-numeric name', () {
      final args = <String, dynamic>{'caller_id': 'Systemss Admin'};
      expect(parseCallbackArgs(args), isNull);
    });
  });

  group('Phone Recents tap-back — type coercion', () {
    test('handles int caller_id (when native sends as number)', () {
      final args = <String, dynamic>{'caller_id': 42, 'call_type': 'audio'};
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 42);
    });

    test('handles int chat_id', () {
      final args = <String, dynamic>{'caller_id': '1', 'chat_id': 86};
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.chatId, 86);
    });

    test('defaults chat_id to 0 when empty string (no stored info)', () {
      final args = <String, dynamic>{'caller_id': '1', 'chat_id': ''};
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.chatId, 0);
    });

    test('defaults to audio when call_type missing', () {
      final args = <String, dynamic>{'caller_id': '5'};
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.audioOnly, true);
    });

    test('defaults caller_name to empty when missing', () {
      final args = <String, dynamic>{'caller_id': '1'};
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerName, '');
    });
  });

  group('Phone Recents tap-back — real-world scenarios', () {
    test('resolved payload after tier 1 (numeric handle)', () {
      // Everything populated from last_call_info_1
      final args = <String, dynamic>{
        'caller_id': '1',
        'call_type': 'audio',
        'chat_id': '86',
        'caller_name': 'Systemss Admin',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 1);
      expect(result.chatId, 86);
      expect(result.callerName, 'Systemss Admin');
      expect(result.audioOnly, true);
    });

    test('resolved payload after tier 2 (displayName lookup)', () {
      // Same shape as tier 1 — native resolved the opaque handle
      final args = <String, dynamic>{
        'caller_id': '1',
        'call_type': 'audio',
        'chat_id': '86',
        'caller_name': 'Systemss Admin',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 1);
    });

    test('resolved payload after tier 3 (most_recent_caller fallback)', () {
      // Happens when iOS has NEVER preserved display name for this user
      // (rare but possible on fresh install)
      final args = <String, dynamic>{
        'caller_id': '1',
        'call_type': 'audio',
        'chat_id': '',
        'caller_name': '',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 1);
      expect(result.chatId, 0);
      expect(result.callerName, '');
    });

    test('minimal payload (no chat_id — backend must resolve)', () {
      // If last_call_info_<id> has no chat_id stored
      final args = <String, dynamic>{
        'caller_id': '1',
        'call_type': 'audio',
        'chat_id': '',
        'caller_name': 'Systemss Admin',
      };
      final result = parseCallbackArgs(args);
      expect(result, isNotNull);
      expect(result!.callerId, 1);
      expect(result.chatId, 0);
      expect(result.callerName, 'Systemss Admin');
    });
  });
}

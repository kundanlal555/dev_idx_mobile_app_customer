import 'package:flutter_test/flutter_test.dart';
import 'package:idx_client_app/VideoCallScreen/call_kit_handle.dart';

void main() {
  test('synthetic round-trip', () {
    expect(iosCallKitSyntheticHandleForUserId(304), '883000000000304');
    expect(iosCallerIdFromCallKitSyntheticHandle('883000000000304'), 304);
    expect(iosCallerIdFromCallKitSyntheticHandle('+883 000-000-000304'), 304);
  });

  test('legacy idx.call handle', () {
    expect(
      iosCallerIdFromLegacyIdxCallHandle('caller_99@idx.call'),
      99,
    );
    expect(iosCallerIdFromAnyCallKitHandle('caller_7@idx.call'), 7);
  });

  test('dispatcher prefers synthetic then legacy', () {
    expect(iosCallerIdFromAnyCallKitHandle('883000000000001'), 1);
    expect(iosCallerIdFromAnyCallKitHandle('caller_2@idx.call'), 2);
  });
}

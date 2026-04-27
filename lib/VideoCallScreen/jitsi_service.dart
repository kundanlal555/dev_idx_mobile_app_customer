import 'dart:io';

import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

import '../AppUtils/app_export_file.dart';

typedef CallEventCallback = void Function(String roomName);
typedef RemoteParticipantCallback = void Function(String participantId);

class JitsiService {
  static final JitsiService _instance = JitsiService._();

  JitsiService._();

  factory JitsiService() => _instance;

  final _jitsiMeet = JitsiMeet();
  bool _isInCall = false;
  DateTime? _lastEndSignalAt;

  bool get isInCall => _isInCall;

  /// Remote participant IDs currently in the conference. Used to distinguish
  /// "local joined empty room" from "remote is actually in the room".
  final Set<String> _remoteParticipants = <String>{};

  bool get hasRemoteParticipant => _remoteParticipants.isNotEmpty;

  CallEventCallback? onCallJoined;
  CallEventCallback? onCallEnded;

  /// Fires when the FIRST remote participant joins the conference.
  /// This is the true "call is connected end-to-end" signal for 1:1 calls —
  /// distinct from `onCallJoined` (which fires when WE join, potentially
  /// into an empty room).
  RemoteParticipantCallback? onRemoteJoined;

  /// Fires when the LAST remote participant leaves the conference.
  /// For 1:1 calls this means "the other side hung up".
  RemoteParticipantCallback? onRemoteLeft;

  /// Join a Jitsi meeting room using server-provided details.
  Future<void> joinMeeting({
    required String roomName,
    required String displayName,
    String? email,
    String? avatarUrl,
    String? jwt,
    String? meetingUrl,
    bool audioOnly = false,
  }) async {
    if (_isInCall) return;

    final user = PrefUtils().getUserModel();

    // Extract base server URL from meetingUrl
    String serverUrl = "https://meet.asteron.tech";
    if (meetingUrl != null && meetingUrl.isNotEmpty) {
      final uri = Uri.tryParse(meetingUrl);
      if (uri != null && uri.host.isNotEmpty && uri.scheme.startsWith("http")) {
        serverUrl =
            "${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}";
      }
    }
    // Remove trailing slash — Jitsi SDK appends its own
    if (serverUrl.endsWith('/')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 1);
    }

    // Validate JWT — must start with "ey" (Base64 JSON header)
    final validJwt = (jwt != null && jwt.startsWith("ey")) ? jwt : null;

    final jwtPreview = validJwt != null ? '${validJwt}...' : 'null';
    printLog("Jitsi", "serverURL=$serverUrl, room=$roomName, jwt=$jwtPreview");

    final options = JitsiMeetConferenceOptions(
      serverURL: serverUrl,

      room: roomName,
      token: validJwt,
      configOverrides: {
        "startWithAudioMuted": false,
        "startWithVideoMuted": true,
        "startAudioOnly": audioOnly,
        "disableInviteFunctions": audioOnly ? true : false,
        "disableAddParticipantDialog": audioOnly,
        "subject": " ",
        "hideConferenceSubject": true,
        "disableDeepLinking": true,
        "readOnlyName": true,

        // --- Connection stability (prevents 8-11s drop) ---
        "enableIceRestart": true,
        "enableLayerSuspension": true,
        "p2p.iceTransportPolicy": "all",
        "disableThirdPartyRequests": true,
        "enableNoisyMicDetection": false,
        "enableTalkWhileMuted": false,

        // --- Fast-join optimizations ---
        // Skip pre-join features that delay conferenceJoined event
        "prejoinPageEnabled": false,
        "prejoinConfig.enabled": false,
        "disableInitialGUM": false,
        // Connect before user input (don't wait for "Join" button)
        "startSilent": false,
        // Reduce ICE gathering time — use first working candidate
        "p2p.preferH264": true,
        "useNewBandwidthAllocationStrategy": true,

        // --- P2P (1-to-1 fast path) ---

        // Delay before switching back to P2P from JVB (seconds).
        // Default 5 — too aggressive on shaky networks.
        "p2p.backToP2PDelay": 10,

        "constraints.video.height.ideal": audioOnly ? 180 : 360,
        "constraints.video.height.max": 720,

        // --- Join-time optimizations ---
        // Enable P2P for 1-to-1 (both audio AND video) so direct peer
        // connection bypasses the Videobridge and ICE negotiates faster.

        // Explicit STUN override — don't rely on whatever the server pushes,
        // which may be misconfigured or unreachable.
        "p2p.stunServers": [
          {"urls": "stun:stun.l.google.com:19302"},
          {"urls": "stun:stun1.l.google.com:19302"},
        ],

        "useStunTurn": true,
        // Start with a lower bitrate ceiling so the first few seconds don't
        // stall on high-bitrate negotiation.
        "videoQuality.maxBitratesVideo": {
          "low": 200000,
          "standard": 500000,
          "high": 800000,
        },

        // Core mode settings
        "p2p.enabled": audioOnly,
        "channelLastN": audioOnly ? 1 : 6,

        // Optional quality tuning
        "resolution": audioOnly ? 180 : 360,

        // Basic toolbar
        "toolbarButtons":
            audioOnly
                ? ["microphone", "camera", "end_call_for_all", "overflowmenu"]
                : [
                  "microphone",
                  "camera",
                  "hangup",
                  "tileview",
                  "overflowmenu",
                ],

        "customToolbarButtons": [
          audioOnly
              ? {
                "id": "end_call_for_all",
                "text": "End Call",
                "icon":
                    "data:image/svg+xml;base64,Cjxzdmcgd2lkdGg9IjI0IiBoZWlnaHQ9IjI0IiB2aWV3Qm94PSIwIDAgMjQgMjQiIGZpbGw9Im5vbmUiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyI+CiAgPGRlZnM+CiAgICA8bGluZWFyR3JhZGllbnQgaWQ9ImIiIHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiPgogICAgICA8c3RvcCBvZmZzZXQ9IjAlIiBzdG9wLWNvbG9yPSIjRjJGMkYyIi8+CiAgICAgIDxzdG9wIG9mZnNldD0iMTAwJSIgc3RvcC1jb2xvcj0iI0U0RTRFNCIvPgogICAgPC9saW5lYXJHcmFkaWVudD4KICA8L2RlZnM+CiAgPHBhdGggZmlsbD0idXJsKCNiKSIgZD0iTTIzLjU5IDEyLjA0OEMyMC40OTUgOC43OTMgMTYuMzc5IDcgMTIgNyA3LjYyIDcgMy41MDMgOC43OTMuNDEgMTIuMDQ4Yy0uMjcyLjI4Ni0uNDEuNjYxLS40MSAxLjAzNyAwIC4zNzcuMTM3Ljc1NC40MSAxLjA0MWwyLjMwNSAyLjQyNWMuNTQyLjU3IDEuNTA0LjU3IDIuMDQ2IDAgLjc3LS44MSAxLjUwNi0xLjQ4IDIuNDYtMS45ODQuNDc3LS4yNDYuNzg1LS43NjQuNzgtMS4yNTRMOCAxMC42ODVjMi41MTItLjgwMyA1LjUxMi0uODA0IDggMGwuMDA1IDIuNTYyYzAgLjU1NC4yOTQgMS4wNi43NzUgMS4zMjQuOTU4LjUwOCAxLjY4MSAxLjE3NiAyLjQ1MyAxLjk4Ny4yNy4yODUuNjM0LjQ0MiAxLjAyMy40NDJhMS40IDEuNCAwIDAgMCAxLjAyMi0uNDQybDIuMzEyLTIuNDMyYy4yOTMtLjMwOC40MTQtLjYyNi40MS0xLjEyNmExLjQyIDEuNDIgMCAwIDAtLjQxLS45NTJ6Ij48L3BhdGg+Cjwvc3ZnPgo=",
              }
              : {},
        ],
      },
      featureFlags: {
        FeatureFlags.iosScreenSharingEnabled: true,

        FeatureFlags.androidScreenSharingEnabled: true,
        FeatureFlags.welcomePageEnabled: false,
        FeatureFlags.preJoinPageEnabled: false,
        // false → Jitsi SDK does NOT create its own CallKit / ConnectionService
        // session. Without this, every outgoing Jitsi join logs a Phone Recents
        // entry whose label is the full meeting URL ("https://meet.asteron...").
        // We keep CallKit control in our plugin (caller_<id>@idx.call handle)
        // and manage the audio session ourselves via com.idxClient/audio.
        FeatureFlags.callIntegrationEnabled: false,
        FeatureFlags.pipEnabled: true,
        FeatureFlags.audioMuteButtonEnabled: true,
        FeatureFlags.addPeopleEnabled: audioOnly ? false : true,
        FeatureFlags.chatEnabled: false,
        FeatureFlags.audioFocusDisabled: audioOnly ? true : false,
        FeatureFlags.unsafeRoomWarningEnabled: false,
        FeatureFlags.videoMuteEnabled: true,
        FeatureFlags.speakerStatsEnabled: true,
        // Hide participants pane/list
        "participants-pane.enabled": !audioOnly,
        "participants-pane": !audioOnly,
      },

      userInfo: JitsiMeetUserInfo(
        displayName:
            displayName.isNotEmpty
                ? displayName
                : "${user?.profile?.firstName ?? ''} ${user?.profile?.lastName ?? ''}"
                    .trim(),
        email: email ?? user?.profile?.email,
        avatar:
            (avatarUrl != null && avatarUrl.isNotEmpty)
                ? avatarUrl
                : (user?.profile?.imageFile?.fileUrl != null &&
                    user!.profile!.imageFile!.fileUrl.isNotEmpty)
                ? user.profile!.imageFile!.fileUrl
                : null,
      ),
    );
    final listener = JitsiMeetEventListener(
      conferenceJoined: (url) {
        _isInCall = true;
        printLog("Jitsi", "Joined: $url");
        // ARCHITECTURE: single-writer, no observer.
        // Schedule ONE final earpiece override 500ms after Jitsi's audio
        // settles. No continuous monitor — that caused a feedback loop with
        // Jitsi's own AudioMode route-change observer.
        if (audioOnly && Platform.isIOS) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_isInCall) {
              const MethodChannel('com.idxClient/audio')
                  .invokeMethod('applyEarpieceFinal');
            }
          });
        }
        onCallJoined?.call(roomName);
      },
      conferenceTerminated: (url, error) async {
        final now = DateTime.now();
        final last = _lastEndSignalAt;
        if (last != null && now.difference(last) < const Duration(seconds: 2)) {
          printLog("Jitsi", "conferenceTerminated debounced");
          return;
        }
        _lastEndSignalAt = now;

        _isInCall = false;
        _remoteParticipants.clear();
        printLog("Jitsi", "Terminated: $url, error: $error");
        onCallEnded?.call(roomName);
        // Teardown: VideoCallController / CallNotificationService only.
      },
      readyToClose: () async {
        final now = DateTime.now();
        final last = _lastEndSignalAt;
        if (last != null && now.difference(last) < const Duration(seconds: 2)) {
          printLog("Jitsi", "readyToClose debounced");
          return;
        }
        _lastEndSignalAt = now;
        _isInCall = false;
        _remoteParticipants.clear();
        printLog("Jitsi", "readyToClose");
        onCallEnded?.call(roomName);
      },
      participantJoined: (email, name, role, participantId) {
        printLog("Jitsi", "Participant joined: $participantId (email=$email, name=$name)");
        final pid = participantId ?? '';
        if (pid.isEmpty) return;
        final wasEmpty = _remoteParticipants.isEmpty;
        _remoteParticipants.add(pid);
        // Fire onRemoteJoined only on the FIRST remote participant —
        // this is the "call is truly connected" signal for 1:1.
        if (wasEmpty) {
          printLog("Jitsi", "First remote joined → onRemoteJoined");
          onRemoteJoined?.call(pid);
        }
      },
      participantLeft: (participantId) {
        printLog("Jitsi", "Participant left: $participantId");
        final pid = participantId ?? '';
        _remoteParticipants.remove(pid);

        // Fire onRemoteLeft when the LAST remote participant leaves.
        // For 1:1 this means "the other side hung up".
        if (_remoteParticipants.isEmpty && _isInCall) {
          printLog("Jitsi", "Last remote left → onRemoteLeft");
          onRemoteLeft?.call(pid);
        }

        // Defensive end-call trigger for 1-to-1 audio calls: if the socket
        // `call:ended` event is delayed/lost, this still tears down cleanly.
        if (audioOnly && _isInCall && _remoteParticipants.isEmpty) {
          printLog("Jitsi", "1-to-1 audio call: other participant left → hangUp");
          _jitsiMeet.hangUp();
        }
      },
      audioMutedChanged: (muted) async {
        debugPrint("Audio muted: $muted");
      },
      videoMutedChanged: (muted) {
        debugPrint("Video muted: $muted");
      },

      customButtonPressed: (buttonId) async {
        if (buttonId == "end_call_for_all") {
          debugPrint('📞 Custom end button pressed');
          _lastEndSignalAt = DateTime.now();
          onCallEnded?.call(roomName);
          await _jitsiMeet.hangUp();
          reset();
        }
      },
    );
    // iOS: pre-activate AVAudioSession with PlayAndRecord + VoiceChat
    // BEFORE Jitsi joins. With callIntegrationEnabled:false, Jitsi's
    // native SDK doesn't go through CXProvider, so iOS may not keep
    // the audio route alive. Activating it here prevents the ~8-11s
    // audio session timeout that drops media while the UI stays active.

    if (Platform.isIOS) {
      try {
        const channel = MethodChannel('com.idxClient/audio');

        // Pre-join: set WebRTC config to earpiece-biased (no .defaultToSpeaker)
        // and activate AVAudioSession. Jitsi will inherit this config.
        await channel.invokeMethod('setEarpieceMode');
        await channel.invokeMethod('activateAudioSession');
        // NOTE: no more startEarpieceMonitor here. The post-join one-shot
        // (applyEarpieceFinal at conferenceJoined + 500ms) handles any
        // residual Jitsi override without creating a feedback loop.
      } catch (e) {
        debugPrint('📞 Audio session pre-activate error: $e');
      }
    }

    printLog("Jitsi", "Calling _jitsiMeet.join() now...");
    try {
      await _jitsiMeet.join(options, listener);
      printLog("Jitsi", "join() returned successfully");
    } catch (e, stack) {
      printLog("Jitsi", "join() crashed: $e\n$stack");
      _isInCall = false;
      onCallEnded?.call(roomName);
    }
  }

  Future<void> _handleToolbarClick(dynamic button) async {
    final Map<String, dynamic> event = Map<String, dynamic>.from(button);
    final String key = (event["key"] ?? "").toString();

    debugPrint("toolbarButtonClicked => $event");

    if (key == "hangup") {
      debugPrint("User tapped hangup button");
    } else if (key == "hangup-menu") {
      debugPrint("Hangup dialog opened");
    } else if (key == "end-meeting") {
      debugPrint("Moderator selected End meeting for all");
    }
  }

  Future<void> hangUp() async {
    await _jitsiMeet.hangUp();
    reset();
  }

  /// Reset all state — call between calls to prevent stale flags.
  ///
  /// Also fires a native `_jitsiMeet.hangUp()` to force the SDK to tear down
  /// any lingering internal conference state. Without this, if call #1's
  /// `conferenceTerminated` event never fired (SDK drop, network flap, app
  /// backgrounded mid-terminate), the native SDK keeps its own conference
  /// state — and `_jitsiMeet.join()` on call #2 throws because the SDK
  /// thinks it's already in a conference.
  ///
  /// Fire-and-forget: the SDK no-ops `hangUp()` when no conference is
  /// active, so this is safe to call unconditionally. Errors are ignored.
  /// By the time a subsequent `joinMeeting()` runs (after the socket
  /// round-trip for `call:initiate` / `call:accept`, ~100–500 ms later),
  /// the native teardown has completed.
  void reset() {
    // Fire-and-forget native hangUp to flush SDK conference state.
    // ignore: unawaited_futures
    _hangUpQuietly();

    _isInCall = false;
    _remoteParticipants.clear();

    onCallJoined = null;
    onCallEnded = null;
    onRemoteJoined = null;
    onRemoteLeft = null;
  }

  /// Best-effort native teardown. Swallows all errors — the SDK throws when
  /// there's no active conference, which is expected here.
  Future<void> _hangUpQuietly() async {
    try {
      await _jitsiMeet.hangUp();
    } catch (_) {}
  }
}

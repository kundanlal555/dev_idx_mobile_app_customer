import UIKit
import UserNotifications
import Firebase
import GoogleMaps
import PushKit
import CallKit
import AVFAudio
import app_links
import alarm
import flutter_callkit_incoming
import Intents
import WebRTC

@main
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate, CallkitIncomingAppDelegate, CXProviderDelegate {
    // Tracks the last time we saw a VoIP push for a given CallKit UUID.
    // Used to distinguish APNs retry duplicates (arrive within ~0–2s) from
    // genuine "stop ringing / answered elsewhere" pushes that reuse the same
    // call_id/UUID but arrive later.
    static var lastVoipPushAtByUUID: [String: TimeInterval] = [:]

    /// `false` on cold start until Dart invokes `setFlutterCallKitReady(true)` on
    /// the audio method channel. While `false`, VoIP must use our fallback
    /// `CXProvider` so CallKit can appear before the Flutter engine is up.
    /// After `true`, the plugin path is used for stable foreground; combined with
    /// `appState` + launch age to avoid two CallKit UIs and broken killed wake.
    private static var isFlutterCallKitReady: Bool = false

    private static let kVoipNativeRingingCallId = "com.idxClient.voip_native_ringing_call_id"
    private static let kVoipNativeRingingTime = "com.idxClient.voip_native_ringing_time"
    /// Keys = `call_id` string, values = ended timestamp. When socket/Flutter ends
    /// a call before APNs VoIP arrives, we must not show a *second* ring from a
    /// late incoming push, and cancel pushes should use a dummy path only.
    private static let kVoipRecentlyEndedCallIds = "com.idxClient.voip_recently_ended_call_ids"
    private static let kVoipRecentlyEndedTtlSeconds: TimeInterval = 300

    /// Set in `didFinishLaunching`. Used with VoIP to prefer native CallKit
    /// briefly after process start (killed / wake) when plugin PushKit is unreliable.
    private static var appLaunchedAt = Date()

    private static func clearVoipNativeRingingMarker() {
        UserDefaults.standard.removeObject(forKey: kVoipNativeRingingCallId)
        UserDefaults.standard.removeObject(forKey: kVoipNativeRingingTime)
    }

    /// Called from Flutter when a call has already been torn down (decline,
    /// server `call:ended`, etc.) so a *late* VoIP incoming/cancel does not
    /// conflict with live CallKit state.
    private static func markCallIdRecentlyEndedForVoip(_ rawId: String) {
        guard !rawId.isEmpty else { return }
        var map = (UserDefaults.standard.dictionary(forKey: kVoipRecentlyEndedCallIds) as? [String: TimeInterval]) ?? [:]
        let now = Date().timeIntervalSince1970
        map[rawId] = now
        map = map.filter { now - $0.value < kVoipRecentlyEndedTtlSeconds * 2 }
        UserDefaults.standard.set(map, forKey: kVoipRecentlyEndedCallIds)
    }

    private static func isCallIdRecentlyEndedForVoip(_ rawId: String) -> Bool {
        guard !rawId.isEmpty else { return false }
        let map = (UserDefaults.standard.dictionary(forKey: kVoipRecentlyEndedCallIds) as? [String: TimeInterval]) ?? [:]
        guard let t = map[rawId] else { return false }
        return Date().timeIntervalSince1970 - t < kVoipRecentlyEndedTtlSeconds
    }

    /// True if CallKit has a session that has not yet connected (ringing: incoming
    /// or outgoing). [didDeactivateAudioSession] must not call
    /// `endAllCalls` in that case — iOS deactivates audio during normal
    /// incoming/ringing; doing so was ending the call and surfacing
    /// decline/timeout to the app (and often the server) while the user never
    /// tapped anything. Plugin-only incoming (socket) has no `pendingCallExtra`.
    private static func hasAnyUnconnectedCallKitSession() -> Bool {
        for call in CXCallController().callObserver.calls where !call.hasEnded {
            if !call.hasConnected { return true }
        }
        return false
    }

    /// iOS requires `reportNewIncomingCall` + completion for every VoIP push.
    private static func reportDummyVoipPushThenComplete(_ completion: @escaping () -> Void) {
        let dummyConfig = CXProviderConfiguration()
        dummyConfig.maximumCallGroups = 1
        dummyConfig.maximumCallsPerCallGroup = 1
        // Specify supported handle types so the app gets user activity callback when a call is made from call history
        dummyConfig.supportedHandleTypes = [.generic, .phoneNumber]

        let dummyProvider = CXProvider(configuration: dummyConfig)
        let dummyUUID = UUID()
        dummyProvider.reportNewIncomingCall(with: dummyUUID, update: CXCallUpdate()) { _ in
            dummyProvider.reportCall(with: dummyUUID, endedAt: Date(), reason: .failed)
            completion()
        }
    }

    /// `Data` created in native (VoIP / Recents tap-back) uses the plugin
    /// convenience init, which defaults `appName` to **"Callkit"**. That value
    /// becomes `CXProviderConfiguration.localizedName` — what iOS shows for
    /// the third-party line in Phone → Recents and CallKit. Dart paths set
    /// `appName` from `CallKitParams`; native paths must assign this too.
    private static var callKitProviderDisplayName: String {
        let b = Bundle.main
        if let s = b.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String,
           !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return s
        }
        if let s = b.object(forInfoDictionaryKey: "CFBundleName") as? String,
           !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return s
        }
        return "Idx Client"
    }

    // MARK: - CallkitIncomingAppDelegate
      func onAccept(_ call: Call, _ action: CXAnswerCallAction) {

//         print("LOG: onAccept — saving call data for Flutter pickup")
//
//         let extra = call.data.extra as? [String: Any] ?? [:]
//         let callData: [String: Any] = [
//           "call_id": extra["call_id"] ?? "",
//           "caller_id": extra["caller_id"] ?? "",
//           "caller_name": extra["caller_name"] ?? call.data.nameCaller,
//           "room_name": extra["room_name"] ?? "",
//           "call_type": extra["call_type"] ?? "video",
//           "chat_id": extra["chat_id"] ?? "",
//         ]
//         UserDefaults.standard.set(callData, forKey: "pending_accepted_call")
//         UserDefaults.standard.synchronize()
//         if let controller = self.window?.rootViewController as? FlutterViewController {
//             let channel = FlutterMethodChannel(
//                    name: "com.idxClient/callkit",
//                    binaryMessenger: controller.binaryMessenger
//                )
//                channel.invokeMethod("onCallKitAccept", arguments: callData)
//            }

           action.fulfill()
           AppDelegate.clearVoipNativeRingingMarker()
      }

      func onDecline(_ call: Call, _ action: CXEndCallAction) {
        print("LOG: onDecline — notifying Flutter to send call:decline")
        UserDefaults.standard.removeObject(forKey: "pending_accepted_call")
        // Send call_id to Flutter so it can emit call:decline to the server
        let extra = call.data.extra as? [String: Any] ?? [:]
        let callId = extra["call_id"] ?? ""
        if let controller = self.window?.rootViewController as? FlutterViewController {
            let channel = FlutterMethodChannel(
                name: "com.idxClient/callkit",
                binaryMessenger: controller.binaryMessenger
            )
            channel.invokeMethod("onCallKitDecline", arguments: ["call_id": callId])
        }

        action.fulfill()
        AppDelegate.clearVoipNativeRingingMarker()
      }
      func onEnd(_ call: Call, _ action: CXEndCallAction) {
        print("LOG: onEnd — notifying Flutter to end call")
        UserDefaults.standard.removeObject(forKey: "pending_accepted_call")
        let extra = call.data.extra as? [String: Any] ?? [:]
        let callId = extra["call_id"] ?? ""

        if let controller = self.window?.rootViewController as? FlutterViewController {
            let channel = FlutterMethodChannel(
                name: "com.idxClient/callkit",
                binaryMessenger: controller.binaryMessenger
            )
            channel.invokeMethod("onCallKitEnd", arguments: ["call_id": callId])
        }

        action.fulfill()
        AppDelegate.clearVoipNativeRingingMarker()
      }
      func onTimeOut(_ call: Call) {
        print("LOG: onTimeOut")
        UserDefaults.standard.removeObject(forKey: "pending_accepted_call")
        AppDelegate.clearVoipNativeRingingMarker()
      }

      func didActivateAudioSession(_ audioSession: AVAudioSession) {
        print("LOG: didActivateAudioSession")

        // If an outgoing ringback is queued, (re-)start it now that iOS
        // has formally activated the session. Our initial play() in the
        // `playRingback` method-channel case can race with CallKit's own
        // activation — CallKit claims the audio route when CXStartCallAction
        // fulfills, which silences audio started milliseconds earlier.
        // Re-kicking the player inside didActivate guarantees we play INTO
        // the newly-activated session, and .playback here overrides the
        // silent switch because the session is already active (category
        // changes on active VoIP sessions stick for playback purposes).
        if let player = self.ringbackPlayer {
            do {
                try audioSession.setCategory(.playback, options: [])
            } catch {
                print("📞 didActivate: ringback setCategory error: \(error)")
            }
            if !player.isPlaying {
                player.play()
                print("📞 didActivate: (re)started ringback")
            }
        }

        if let callData = UserDefaults.standard.dictionary(forKey: "pending_accepted_call") {
          let controller = self.window?.rootViewController as? FlutterViewController
          if let binaryMessenger = controller?.binaryMessenger {
            let channel = FlutterMethodChannel(name: "com.idxClient/callkit", binaryMessenger: binaryMessenger)
            channel.invokeMethod("onAudioSessionActivated", arguments: callData)
            print("LOG: didActivateAudioSession — sent onAudioSessionActivated to Flutter")
          }
        }
      }


      func didDeactivateAudioSession(_ audioSession: AVAudioSession) {
        print("LOG: didDeactivateAudioSession")
        if UserDefaults.standard.dictionary(forKey: "pending_accepted_call") != nil {
          print("LOG: didDeactivateAudioSession — skipping endAllCalls (pending call)")
          return
        }
        if AppDelegate.pendingCallExtra != nil {
          print("LOG: didDeactivateAudioSession — skipping endAllCalls (pendingCallExtra)")
          return
        }
        // Plugin incoming from Flutter (socket) has nil pending* — a transient
        // audio route change must NOT nuke the ringing session.
        if AppDelegate.hasAnyUnconnectedCallKitSession() {
          print("LOG: didDeactivateAudioSession — skip endAllCalls (CallKit not connected = ringing)")
          return
        }
        SwiftFlutterCallkitIncomingPlugin.sharedInstance?.endAllCalls()
      }


    static var pendingCallExtra: [String: Any]?

    // Tracks a call whose Accept was handled by THIS fallback CXProvider
    // (killed-state / lock-screen path). When the user later taps End on
    // the native CallKit UI, iOS routes CXEndCallAction back to this same
    // provider — and without this record the handler cannot distinguish
    // an end-of-active-call from a decline-before-accept, because
    // `pendingCallExtra` is already torn down by the accept/handoff path.
    //
    // Set in `provider(_:perform: CXAnswerCallAction)` immediately after
    // Flutter is notified. Cleared in `provider(_:perform: CXEndCallAction)`
    // or when `getPendingEnd` is consumed from Flutter.
    //
    // Shape: ["call_id": String, "uuid": String, "ts": TimeInterval]
    static var activeFallbackCall: [String: Any]?

    private var fallbackProvider: CXProvider?
    private var voipRegistry: PKPushRegistry?

    // Outgoing ringback player. Owned here (not by the Flutter-side
    // audioplayers plugin) so we control the AVAudioSession category
    // directly — avoids races with CallKit activating the session
    // during CXStartCallAction. Used by the `playRingback` /
    // `stopRingback` method-channel cases.
    private var ringbackPlayer: AVAudioPlayer?

    func providerDidReset(_ provider: CXProvider) {}

    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        print("🔥 CXProvider: Answer action triggered")

        // Activate audio session BEFORE fulfill — same as onAccept() for plugin path.
        // iOS tears down the audio route if we don't claim it here.
        do {
            let session = AVAudioSession.sharedInstance()
            // Do NOT force speaker. Let iOS pick the default route (receiver),
            // and allow user to toggle Speaker from the system UI.
            // IMPORTANT: do NOT use .mixWithOthers — it causes iOS to skip the
            // receiver and fall back to the speaker. Use .allowBluetooth only.
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetooth])
            try session.setActive(true)
            try session.overrideOutputAudioPort(.none)
            print("🔥 Fallback CXProvider — audio session activated")
        } catch {
            print("🔥 Fallback CXProvider — audio session error: \(error)")
        }

        if let extra = AppDelegate.pendingCallExtra {
            print("🔥 Fallback provider: background/inactive/terminated accept")
            UserDefaults.standard.set(extra, forKey: "pending_accepted_call")
            UserDefaults.standard.synchronize()
            notifyFlutterAccept(callData: extra)

            // Remember this accept so a later CXEndCallAction on the same
            // fallback provider can be classified as an end (not a decline).
            let rawCallId = extra["call_id"]
            let callIdString: String = {
                if let s = rawCallId as? String { return s }
                if let n = rawCallId as? NSNumber { return n.stringValue }
                return ""
            }()
            if !callIdString.isEmpty {
                AppDelegate.activeFallbackCall = [
                    "call_id": callIdString,
                    "uuid": action.callUUID.uuidString,
                    "ts": Date().timeIntervalSince1970,
                ]
                print("LOG: CXProvider fallback accept — tracking activeFallbackCall callId=\(callIdString)")
            }
        }

        action.fulfill()
        AppDelegate.clearVoipNativeRingingMarker()
        print("✅ CXAnswerCallAction fulfilled")
    }

    private func notifyFlutterAccept(callData: [String: Any], attempt: Int = 0) {
        guard let controller = window?.rootViewController as? FlutterViewController else {
            print("⚠️ Flutter controller not ready (attempt \(attempt))")
            // Retry up to 5 times (0.5s apart) — gives Flutter engine time to wake from background
            if attempt < 5 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.notifyFlutterAccept(callData: callData, attempt: attempt + 1)
                }
            }
            return
        }

        let channel = FlutterMethodChannel(
            name: "com.idxClient/callkit",
            binaryMessenger: controller.binaryMessenger
        )

        let structuredData: [String: Any] = [
            "event": "lockScreenAccept",
            "call_id": callData["call_id"] as? String ?? "",
            "room_name": callData["room_name"] as? String ?? "",
            "caller_id": callData["caller_id"] as? String ?? "",
            "caller_name": callData["caller_name"] as? String ?? "",
            "call_type": callData["call_type"] as? String ?? "video",
            "chat_id": callData["chat_id"] as? String ?? "",
            "timestamp": Date().timeIntervalSince1970
        ]

        channel.invokeMethod("onLockScreenAccept", arguments: structuredData)
        print("✅ Sent lockScreenAccept to Flutter (attempt \(attempt))")

        // If Flutter engine was suspended, the first send may be dropped.
        // Retry once more after 1s — if Flutter already handled it,
        // _lastAcceptedCallId dedup on Dart side prevents double processing.
        if attempt == 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                // Only retry if UserDefaults still has pending data (Flutter hasn't consumed it)
                if UserDefaults.standard.dictionary(forKey: "pending_accepted_call") != nil {
                    print("🔄 Retrying lockScreenAccept — pending call still in UserDefaults")
                    self?.notifyFlutterAccept(callData: callData, attempt: 1)
                }
            }
        }
    }

    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        // Two possible semantics for CXEndCallAction on this fallback
        // provider:
        //   (a) END: the call was previously accepted via THIS fallback
        //       provider's CXAnswerCallAction → `activeFallbackCall` is
        //       set. Route to `onCallKitEnd` so the server receives
        //       call:end with call duration.
        //   (b) DECLINE: no accept was seen; the user dismissed the
        //       ringing UI. Route to `onCallKitDecline`.
        //
        // Without this branch, the end of an accepted-via-fallback call
        // is silently swallowed (pendingCallExtra is already nil by the
        // time Flutter consumed it), leaving the caller's phone ringing
        // and the call record marked incorrectly.
        let active = AppDelegate.activeFallbackCall
        if let active = active,
           let callIdString = active["call_id"] as? String,
           !callIdString.isEmpty {
            print("LOG: CXProvider fallback — END of active call (callId=\(callIdString))")
            AppDelegate.activeFallbackCall = nil

            if let controller = self.window?.rootViewController as? FlutterViewController {
                let channel = FlutterMethodChannel(
                    name: "com.idxClient/callkit",
                    binaryMessenger: controller.binaryMessenger
                )
                channel.invokeMethod(
                    "onCallKitEnd",
                    arguments: ["call_id": callIdString]
                )
                print("LOG: CXProvider fallback end — notified Flutter directly")
            } else {
                let pending: [String: Any] = [
                    "call_id": callIdString,
                    "ts": Date().timeIntervalSince1970,
                ]
                UserDefaults.standard.set(pending, forKey: "pending_end_call")
                UserDefaults.standard.synchronize()
                print("LOG: CXProvider fallback end — persisted pending_end_call")
            }

            AppDelegate.pendingCallExtra = nil
            action.fulfill()
            AppDelegate.clearVoipNativeRingingMarker()
            return
        }

        print("LOG: CXProvider fallback — call declined from lock screen")

        // Lock-screen decline on killed app path. Extract call_id from the
        // last incoming VoIP push payload. If the FlutterViewController is
        // already alive, notify it directly; otherwise persist the decline
        // intent to UserDefaults so Flutter can consume it on launch via
        // `getPendingDecline` (mirroring the `pending_accepted_call` flow).
        let extra = AppDelegate.pendingCallExtra ?? [:]
        let rawCallId = extra["call_id"]
        let callIdString: String = {
            if let s = rawCallId as? String { return s }
            if let n = rawCallId as? NSNumber { return n.stringValue }
            return ""
        }()

        if !callIdString.isEmpty {
            if let controller = self.window?.rootViewController as? FlutterViewController {
                let channel = FlutterMethodChannel(
                    name: "com.idxClient/callkit",
                    binaryMessenger: controller.binaryMessenger
                )
                channel.invokeMethod(
                    "onCallKitDecline",
                    arguments: ["call_id": callIdString]
                )
                print("LOG: CXProvider fallback decline — notified Flutter directly")
            } else {
                let pending: [String: Any] = [
                    "call_id": callIdString,
                    "ts": Date().timeIntervalSince1970,
                ]
                UserDefaults.standard.set(pending, forKey: "pending_decline_call")
                UserDefaults.standard.synchronize()
                print("LOG: CXProvider fallback decline — persisted pending_decline_call")
            }
        } else {
            print("LOG: CXProvider fallback decline — no call_id in pendingCallExtra")
        }

        AppDelegate.pendingCallExtra = nil
        action.fulfill()
        AppDelegate.clearVoipNativeRingingMarker()
    }
     private func trySendCallToFlutter(callData: [String: Any]) {

         guard let controller = window?.rootViewController as? FlutterViewController else {
             print("⚠️ Flutter controller not ready")
             return
         }

         let channel = FlutterMethodChannel(
             name: "com.idxClient/callkit",
             binaryMessenger: controller.binaryMessenger
         )

            // Don't clear `pending_accepted_call` here.
            // If Flutter is still waking up, the first method-channel delivery can be dropped.
            // Flutter explicitly consumes/clears this value via `com.idxClient/audio.getPendingCallExtra`.
            channel.invokeMethod("onCallAccepted", arguments: callData)
            AppDelegate.pendingCallExtra = nil
        }
  // MARK: - App lifecycle

    override func applicationDidBecomeActive(_ application: UIApplication) {
        super.applicationDidBecomeActive(application)

        // If app comes back from inactive / background,
        // replay any pending accepted call
        if let callData = UserDefaults.standard.dictionary(forKey: "pending_accepted_call") {
            // Use the same retrying path as lock-screen accept.
            // This handles the case where FlutterViewController is not yet ready.
            notifyFlutterAccept(callData: callData)
            print("✅ applicationDidBecomeActive: replayed pending accepted call (retrying)")
        }
    }

     // Call back from Recent history
         override func application(_ application: UIApplication,
                                   continue userActivity: NSUserActivity,
                                   restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {

             // Fall through to super for any non-CallKit activity so Flutter
             // plugins registered via FlutterAppLifeCycleDelegate (notably
             // `app_links` for Universal Links / NSUserActivityTypeBrowsingWeb)
             // receive the callback in foreground/background. Returning
             // `false` early here would short-circuit the whole plugin chain.
             let actType = userActivity.activityType
             let isRecentsCall =
                 actType == "INStartAudioCallIntent" || actType == "INStartVideoCallIntent"
                 || actType == "INStartCallIntent"
             guard isRecentsCall else {
                 return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
             }

             // `flutter_callkit_incoming`’s `NSUserActivity.handle` only resolves
             // `INStartAudio/VideoCallIntent`. Phone → Recents on iOS 14+ often
             // delivers `INStartCallIntent` — handle / isVideo are nil and the
             // app never got `startCall` (tap appears to do nothing).
             var nameCallerRaw: String = ""
             var handle: String = ""
             var isVideo: Bool = false

             if let hFromPlugin = userActivity.handle, let isV = userActivity.isVideo {
                 let objData = hFromPlugin.getDecryptHandle()
                 nameCallerRaw = objData["nameCaller"] as? String ?? ""
                 if let h = objData["handle"] as? String, !h.isEmpty {
                     handle = h
                 } else {
                     handle = hFromPlugin
                 }
                 isVideo = isV
             } else if let u = userActivity.interaction,
                       let i = u.intent as? INStartCallIntent,
                       let c = i.contacts?.first,
                       let h = c.personHandle?.value, !h.isEmpty {
                 handle = h
                 isVideo = (i.callCapability == .videoCall)
                 if !c.displayName.isEmpty { nameCallerRaw = c.displayName }
             } else {
                 print(
                    "📲 continueUserActivity: no handle (type=\(actType)) — not Audio/Video/INStartCallIntent?)"
                 );
                 return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
             }

             if handle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                 print("📲 continueUserActivity: resolved empty handle")
                 return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
             }

             // Resolve nameCaller with the same fallback order used by the
             // VoIP push handler, for consistency across incoming and
             // tap-back paths:
             //   1. nameCaller from the NSUserActivity payload (if iOS
             //      preserved it — usually empty, since iOS only carries
             //      CXHandle.value + isVideo across Phone Recents taps).
             //   2. caller_name from UserDefaults `last_call_info_<id>`
             //      populated by prior incoming pushes and the
             //      registerCaller/registerCallers method channel.
             //   3. "Unknown" as the ultimate fallback.
             //
             // data.nameCaller drives `callUpdate.localizedCallerName` in
             // the plugin, which iOS honours in Recents on iOS 14+.
             var nameCaller = nameCallerRaw
             if (nameCaller.isEmpty || nameCaller == "Unknown"),
                handle.hasPrefix("caller_"), handle.hasSuffix("@idx.call") {
                 let callerIdFromHandle = handle
                     .replacingOccurrences(of: "caller_", with: "")
                     .replacingOccurrences(of: "@idx.call", with: "")
                 if let stored = UserDefaults.standard.dictionary(forKey: "last_call_info_\(callerIdFromHandle)"),
                    let storedName = stored["caller_name"] as? String,
                    !storedName.isEmpty, storedName != "Unknown" {
                     nameCaller = storedName
                 }
             } else if (nameCaller.isEmpty || nameCaller == "Unknown"),
                       handle.range(of: "^[0-9]+$", options: .regularExpression) != nil,
                       !handle.isEmpty,
                       let stored = UserDefaults.standard.dictionary(forKey: "last_call_info_\(handle)"),
                       let storedName = stored["caller_name"] as? String,
                       !storedName.isEmpty, storedName != "Unknown" {
                 // New path: phoneNumber — Recents personHandle is the user id as digits.
                 nameCaller = storedName
             }
             if nameCaller.isEmpty { nameCaller = "Unknown" }
             print("📲 [CALLKIT_LAUNCH] native | Recents tap-back | SwiftFlutterCallkitIncomingPlugin.startCall | handle=\(handle) name=\(nameCaller)")

             let data = flutter_callkit_incoming.Data(id: UUID().uuidString, nameCaller: nameCaller, handle: handle, type: isVideo ? 1 : 0)

             data.normalHandle = 1
             // `number` = CXHandleType.phoneNumber so the Phone app enables
             // the call action on Recents (generic/URI was often disabled).
             data.handleType = "number"
             data.appName = AppDelegate.callKitProviderDisplayName

             // Flutter's ACTION_CALL_START body is `Data.toJSON()` — include
             // extra for tap-back and older OS quirks.
             var tapExtra: [String: Any] = [
                 "caller_name": nameCaller,
                 "call_type": isVideo ? "video" : "audio",
             ]
             if handle.range(of: "^[0-9]+$", options: .regularExpression) != nil, !handle.isEmpty {
                 tapExtra["caller_id"] = handle
                 if let stored = UserDefaults.standard.dictionary(forKey: "last_call_info_\(handle)") {
                     if let c = stored["chat_id"] as? String { tapExtra["chat_id"] = c }
                     else if let c = stored["chat_id"] as? Int { tapExtra["chat_id"] = "\(c)" }
                     else { tapExtra["chat_id"] = "" }
                     if let n = stored["caller_name"] as? String, !n.isEmpty { tapExtra["caller_name"] = n }
                 } else {
                     tapExtra["chat_id"] = ""
                 }
             } else if handle.hasPrefix("caller_"), handle.hasSuffix("@idx.call") {
                 let idPart = String(handle.dropFirst(7).dropLast(9))
                 tapExtra["caller_id"] = idPart
                 if let stored = UserDefaults.standard.dictionary(forKey: "last_call_info_\(idPart)") {
                     if let c = stored["chat_id"] as? String { tapExtra["chat_id"] = c }
                     else if let c = stored["chat_id"] as? Int { tapExtra["chat_id"] = "\(c)" }
                     else { tapExtra["chat_id"] = "" }
                     if let n = stored["caller_name"] as? String, !n.isEmpty { tapExtra["caller_name"] = n }
                 } else {
                     tapExtra["chat_id"] = ""
                 }
             } else {
                 if let last = UserDefaults.standard.dictionary(forKey: "most_recent_caller") {
                     let cidStr: String? = (last["caller_id"] as? String)
                         ?? (last["caller_id"] as? Int).map { String($0) }
                     if let cid = cidStr, !cid.isEmpty {
                         tapExtra["caller_id"] = cid
                     }
                     if let c = last["chat_id"] as? String { tapExtra["chat_id"] = c }
                     else if let c = last["chat_id"] as? Int { tapExtra["chat_id"] = "\(c)" }
                     if let n = last["caller_name"] as? String, !n.isEmpty { tapExtra["caller_name"] = n }
                 }
             }
             data.extra = tapExtra as NSDictionary

             // Cold-launch fallback: persist the tap-back payload so Flutter
             // can recover it once its EventChannel listener attaches. On
             // killed-state tap-back, plugin.startCall fires ACTION_CALL_START
             // ~immediately but the Flutter engine needs 300–1000 ms to boot
             // and subscribe — without this bridge, that event is dropped.
             //
             // Flutter's CallNotificationService.init() calls getPendingTapBack
             // on post-frame and, if a fresh (<60 s) record exists, synthesizes
             // the same CallEvent and dispatches it through _handleRecentsStartCall.
             var pending: [String: Any] = [
                 "handle": handle,
                 "nameCaller": nameCaller,
                 "type": isVideo ? 1 : 0,
                 "timestamp": Date().timeIntervalSince1970,
                 "extra": tapExtra,
             ]
             UserDefaults.standard.set(pending, forKey: "pending_tap_back")

             print("📲 [CALLKIT_LAUNCH] native | Recents | invoking plugin.startCall (ACTION_CALL_START will follow in Flutter)")
             SwiftFlutterCallkitIncomingPlugin.sharedInstance?.startCall(data, fromPushKit: true)

             // Tell the system we handled the start-call handoff so the app
             // stays the target; then let Flutter run any other delegates.
             _ = super.application(
                 application,
                 continue: userActivity,
                 restorationHandler: restorationHandler
             )
             return true
         }

  // MARK: - Missed call notification (show when foreground)

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    // Route chat / local-notifications directly so foreground banners play
    // sound. `flutter_local_notifications` uses numeric-string identifiers
    // (milliseconds since epoch); `flutter_callkit_incoming` uses UUIDs —
    // so an Int-parseable identifier reliably distinguishes them without
    // coupling to plugin internals.
    if Int(notification.request.identifier) != nil {
      completionHandler([.banner, .list, .sound, .badge])
      return
    }
    CallkitNotificationManager.shared.userNotificationCenter(
      center, willPresent: notification, withCompletionHandler: completionHandler
    )
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if response.actionIdentifier == CallkitNotificationManager.CALLBACK_ACTION {
      let data = response.notification.request.content.userInfo as? [String: Any]
      SwiftFlutterCallkitIncomingPlugin.sharedInstance?.sendCallbackEvent(data)
    }
    completionHandler()
  }

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        AppDelegate.appLaunchedAt = Date()
        print("📲 didFinishLaunchingWithOptions — launchOptions: \(String(describing: launchOptions))")

        let mapsKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_API_KEY") as? String ?? ""
        GMSServices.provideAPIKey(mapsKey)
        FirebaseApp.configure()

        GeneratedPluginRegistrant.register(with: self)

        UNUserNotificationCenter.current().delegate = self
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { _, _ in }
        application.registerForRemoteNotifications()

        // Required by the `alarm` package on iOS — registers the
        // BGAppRefreshTask handler used to re-arm the alarm while the app
        // is backgrounded. Must run before the BGTaskScheduler submits any
        // tasks, i.e. inside didFinishLaunchingWithOptions.
        SwiftAlarmPlugin.registerBackgroundTasks()

        let mainQueue = DispatchQueue.main
        self.voipRegistry = PKPushRegistry(queue: mainQueue)
        self.voipRegistry?.delegate = self
        self.voipRegistry?.desiredPushTypes = [.voIP]

        if let url = AppLinks.shared.getLink(launchOptions: launchOptions) {
            AppLinks.shared.handleLink(url: url)
        }

        guard let controller = window?.rootViewController as? FlutterViewController else {
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }

        let audioChannel = FlutterMethodChannel(
            name: "com.idxClient/audio",
            binaryMessenger: controller.binaryMessenger
        )

        audioChannel.setMethodCallHandler { [weak self] call, result in
            switch call.method {
            case "activateAudioSession":
                do {
                    let session = AVAudioSession.sharedInstance()
                    // Use .allowBluetooth, NOT .mixWithOthers.
                    // .mixWithOthers makes iOS skip the receiver and route to speaker.
                    try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetooth])
                    try session.setActive(true)
                    try session.overrideOutputAudioPort(.none)
                    result(true)
                } catch {
                    print("Audio session activate error: \(error)")
                    result(true)
                }

            case "deactivateAudioSession":
                do {
                    try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                    result(true)
                } catch {
                    print("Audio session deactivate error: \(error)")
                    result(true)
                }

            case "setEarpieceMode":
                // Override WebRTC's shared audio config so Jitsi's AudioMode
                // does NOT use .defaultToSpeaker. Must be called BEFORE Jitsi
                // joins. After this, the CallKit Speaker button works normally
                // — iOS toggles between earpiece (default) and speaker.
                let webRTCConfig = RTCAudioSessionConfiguration.webRTC()
                webRTCConfig.category = AVAudioSession.Category.playAndRecord.rawValue
                webRTCConfig.mode = AVAudioSession.Mode.voiceChat.rawValue
                // IMPORTANT: no .defaultToSpeaker here
                webRTCConfig.categoryOptions = [.allowBluetooth, .allowBluetoothA2DP]
                RTCAudioSessionConfiguration.setWebRTC(webRTCConfig)

                // Also push the change into the active RTCAudioSession immediately
                let rtcSession = RTCAudioSession.sharedInstance()
                rtcSession.lockForConfiguration()
                do {
                    try rtcSession.setConfiguration(webRTCConfig, active: rtcSession.isActive)
                    try rtcSession.overrideOutputAudioPort(.none)
                    print("📞 setEarpieceMode: WebRTC config set, routed to earpiece")
                    result(true)
                } catch {
                    print("📞 setEarpieceMode error: \(error)")
                    result(false)
                }
                rtcSession.unlockForConfiguration()

            case "setSpeakerMode":
                // For video calls — restore Jitsi's default speaker behavior
                let webRTCConfig = RTCAudioSessionConfiguration.webRTC()
                webRTCConfig.category = AVAudioSession.Category.playAndRecord.rawValue
                webRTCConfig.mode = AVAudioSession.Mode.videoChat.rawValue
                webRTCConfig.categoryOptions = [.allowBluetooth, .allowBluetoothA2DP,]
                RTCAudioSessionConfiguration.setWebRTC(webRTCConfig)
                print("📞 setSpeakerMode: WebRTC config set for video (speaker default)")
                result(true)

            case "applyEarpieceFinal":
                // ARCHITECTURE: single-writer, no-observer.
                // One-shot final override after Jitsi has settled (caller schedules
                // this ~500ms after conferenceJoined). We do NOT observe route
                // changes — that caused a feedback loop with Jitsi's AudioMode
                // (react-native-webrtc) which has its own routeChangeNotification
                // observer. Two reactive systems always create infinite loops.
                //
                // Principle: configure once, step back, let Jitsi own the reactive
                // path. User can toggle via Jitsi's UI or CallKit Speaker button.
                do {
                    let session = AVAudioSession.sharedInstance()
                    let hadDefaultToSpeaker = session.categoryOptions.contains(.defaultToSpeaker)
                    let isSpeaker = session.currentRoute.outputs.contains { $0.portType == .builtInSpeaker }
                    if isSpeaker || hadDefaultToSpeaker {
                        try session.setCategory(
                            .playAndRecord,
                            mode: .voiceChat,
                            options: [.allowBluetooth, .allowBluetoothA2DP]
                        )
                        try session.overrideOutputAudioPort(.none)
                        print("📞 applyEarpieceFinal: reset category + port (hadDefaultToSpeaker=\(hadDefaultToSpeaker))")
                    } else {
                        print("📞 applyEarpieceFinal: already earpiece, no action")
                    }
                    result(true)
                } catch {
                    print("📞 applyEarpieceFinal error: \(error)")
                    result(false)
                }

            // Deprecated — kept as no-op for backwards compat; Flutter side
            // no longer needs to manage monitor lifecycle.
            case "startEarpieceMonitor":
                print("📞 startEarpieceMonitor: no-op (architecture changed to single-writer)")
                result(true)
            case "stopEarpieceMonitor":
                print("📞 stopEarpieceMonitor: no-op")
                result(true)

            case "getPendingCallExtra":
                if let callData = UserDefaults.standard.dictionary(forKey: "pending_accepted_call") {
                    UserDefaults.standard.removeObject(forKey: "pending_accepted_call")
                    result(callData)
                } else {
                    result(nil)
                }

            case "clearPendingCallExtra":
                UserDefaults.standard.removeObject(forKey: "pending_accepted_call")
                result(true)

            case "getPendingDecline":
                // Cold-launch fallback for the killed-state lock-screen
                // decline: fallback CXProvider writes `pending_decline_call`
                // here when no FlutterViewController is alive to receive
                // `onCallKitDecline`. Dart's `_consumePendingDecline` reads
                // this on init and emits `call:decline` via SocketService.
                //
                // Atomic: clears the record before returning so retries don't
                // double-emit. Discards stale (>60s) records for the same
                // reason as `getPendingTapBack`.
                if let stored = UserDefaults.standard.dictionary(forKey: "pending_decline_call") {
                    UserDefaults.standard.removeObject(forKey: "pending_decline_call")
                    let ts = stored["ts"] as? TimeInterval ?? 0
                    let age = Date().timeIntervalSince1970 - ts
                    if age > 60 {
                        print("📞 getPendingDecline: stale (\(Int(age))s) — discarding")
                        result(nil)
                    } else {
                        result(stored)
                    }
                } else {
                    result(nil)
                }

            case "clearPendingDecline":
                UserDefaults.standard.removeObject(forKey: "pending_decline_call")
                result(true)

            case "getPendingEnd":
                // Cold-launch fallback for killed-state END of an active
                // call: fallback CXProvider writes `pending_end_call` when
                // no FlutterViewController is alive to receive
                // `onCallKitEnd`. Dart's `_consumePendingEnd` reads this on
                // init and emits `call:end` via REST-first + socket queue.
                //
                // Atomic: clears the record before returning so retries
                // don't double-emit. Discards stale (>60s) records.
                if let stored = UserDefaults.standard.dictionary(forKey: "pending_end_call") {
                    UserDefaults.standard.removeObject(forKey: "pending_end_call")
                    let ts = stored["ts"] as? TimeInterval ?? 0
                    let age = Date().timeIntervalSince1970 - ts
                    if age > 60 {
                        print("📞 getPendingEnd: stale (\(Int(age))s) — discarding")
                        result(nil)
                    } else {
                        result(stored)
                    }
                } else {
                    result(nil)
                }

            case "clearPendingEnd":
                UserDefaults.standard.removeObject(forKey: "pending_end_call")
                result(true)

            case "getLastCallInfoForCaller":
                // Look up chat_id + caller_name stored during the last call
                // from this caller. Used by Flutter tap-back flow to enrich
                // the outgoing call data.
                let args = call.arguments as? [String: Any]
                let callerId = args?["caller_id"] as? String ?? ""
                if let stored = UserDefaults.standard.dictionary(forKey: "last_call_info_\(callerId)") {
                    result(stored)
                } else {
                    result(nil)
                }

            case "endAllCallKitCalls":
                // End every live call via CXCallController (system routes to the
                // correct provider). Do NOT `reportCall` on `fallbackProvider`
                // for all UUIDs — that provider only owns the AppDelegate VoIP
                // fallback; plugin calls belong to the plugin’s CXProvider.
                let callController = CXCallController()
                let live = callController.callObserver.calls.filter { !$0.hasEnded }
                if live.isEmpty {
                    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.endAllCalls()
                    result(true)
                    return
                }
                var seen = Set<UUID>()
                for call in live {
                    if seen.contains(call.uuid) { continue }
                    seen.insert(call.uuid)
                    let endAction = CXEndCallAction(call: call.uuid)
                    let transaction = CXTransaction(action: endAction)
                    callController.request(transaction) { err in
                        guard let err = err else { return }
                        let n = err as NSError
                        if n.domain == "com.apple.CallKit.error.requesttransaction", n.code == 4 {
                            print("📞 endAllCallKitCalls: end \(call.uuid) ignored (code=4)")
                            return
                        }
                        print("📞 endAllCallKitCalls: end \(call.uuid) error: \(n.localizedDescription)")
                    }
                }
                SwiftFlutterCallkitIncomingPlugin.sharedInstance?.endAllCalls()
                result(true)

            case "getPendingTapBack":
                // Cold-launch fallback (Fix C): Flutter's `_consumePendingTapBack`
                // reads this on init to recover the tap-back that fired before
                // the EventChannel listener attached. Returns nil if stale
                // (>60 s) to avoid auto-starting a call the user no longer
                // expects.
                if let stored = UserDefaults.standard.dictionary(forKey: "pending_tap_back") {
                    let ts = stored["timestamp"] as? TimeInterval ?? 0
                    let age = Date().timeIntervalSince1970 - ts
                    if age > 60 {
                        print("📲 getPendingTapBack: stale (\(Int(age))s) — discarding")
                        UserDefaults.standard.removeObject(forKey: "pending_tap_back")
                        result(nil)
                    } else {
                        result(stored)
                    }
                } else {
                    result(nil)
                }

            case "clearPendingTapBack":
                UserDefaults.standard.removeObject(forKey: "pending_tap_back")
                result(true)

            case "registerCaller":
                // Preload path (Fix A+B): Flutter calls this when the chat
                // list or a contact profile loads, so the tap-back handler
                // can show the user's name for their FIRST-ever tap-back
                // (before they've ever called us).
                //
                // Writes the same UserDefaults key shape that the VoIP push
                // handler uses: "last_call_info_<caller_id>". The tap-back
                // enrichment in `continueUserActivity` reads this by ID, so
                // once a user has been registered here their name appears
                // in Phone Recents for any subsequent outgoing-tap-back.
                //
                // Expected args: {
                //   "caller_id": "42",
                //   "caller_name": "Ranjit Asteron",
                //   "chat_id": "15"            // optional, default 0
                // }
                let args = call.arguments as? [String: Any]
                let callerId = args?["caller_id"] as? String ?? ""
                let callerName = args?["caller_name"] as? String ?? ""
                let chatId = args?["chat_id"] as? String ?? ""
                if !callerId.isEmpty, !callerName.isEmpty {
                    let info: [String: Any] = [
                        "caller_id": callerId,
                        "caller_name": callerName,
                        "chat_id": chatId,
                        "timestamp": Date().timeIntervalSince1970,
                    ]
                    UserDefaults.standard.set(info, forKey: "last_call_info_\(callerId)")
                    result(true)
                } else {
                    result(false)
                }

            case "registerCallers":
                // Batch version — preferred for chat-list loads. Takes a list
                // of {caller_id, caller_name, chat_id} maps. Returns count
                // of successfully registered entries.
                let args = call.arguments as? [String: Any]
                let list = args?["callers"] as? [[String: Any]] ?? []
                var count = 0
                for entry in list {
                    let callerId = "\(entry["caller_id"] ?? "")"
                    let callerName = entry["caller_name"] as? String ?? ""
                    let chatId = "\(entry["chat_id"] ?? "")"
                    if !callerId.isEmpty, callerId != "null", !callerName.isEmpty {
                        let info: [String: Any] = [
                            "caller_id": callerId,
                            "caller_name": callerName,
                            "chat_id": chatId,
                            "timestamp": Date().timeIntervalSince1970,
                        ]
                        UserDefaults.standard.set(info, forKey: "last_call_info_\(callerId)")
                        count += 1
                    }
                }
                result(count)

            case "playRingback":
                // Native ringback that plays `phone_to_phone.caf` on
                // `.playback` category with infinite loop. Replaces the
                // Flutter-side audioplayers path, which had a race with
                // CallKit's CXStartCallAction — audioplayers' setCategory
                // on an already-active session silently fails, so the
                // ringback either didn't play or got muted by the silent
                // switch. Here we own the category and the loop directly.
                do {
                    let session = AVAudioSession.sharedInstance()
                    try session.setCategory(.playback, options: [])
                    try session.setActive(true)

                    guard let url = Bundle.main.url(forResource: "phone_to_phone", withExtension: "caf") else {
                        print("📞 playRingback: phone_to_phone.caf not found in bundle")
                        result(false)
                        return
                    }

                    // Stop any existing player first — handles rapid
                    // cancel-then-recall sequences cleanly.
                    self?.ringbackPlayer?.stop()
                    let player = try AVAudioPlayer(contentsOf: url)
                    player.numberOfLoops = -1   // infinite loop
                    player.volume = 1.0
                    player.prepareToPlay()
                    player.play()
                    self?.ringbackPlayer = player
                    print("📞 playRingback: started")
                    result(true)
                } catch {
                    print("📞 playRingback error: \(error)")
                    result(false)
                }

            case "stopRingback":
                self?.ringbackPlayer?.stop()
                self?.ringbackPlayer = nil
                print("📞 stopRingback: stopped")
                result(true)

            case "setRingbackCategory":
                // Pre-arm AVAudioSession to `.playback` so the outgoing
                // ringback audio (audioplayers) overrides the silent
                // switch. Called from `CallHelper.startCall` BEFORE
                // `plugin.startCall` fires the CXStartCallAction —
                // otherwise iOS activates the session at whatever
                // default category existed (.soloAmbient), and any
                // later `setCategory(.playback)` on an already-active
                // session can be rejected silently. CallKit replaces
                // the category with `.playAndRecord + voiceChat` when
                // Jitsi joins, so this is only in effect during ring.
                do {
                    try AVAudioSession.sharedInstance().setCategory(.playback, options: [])
                    result(true)
                } catch {
                    print("📞 setRingbackCategory error: \(error)")
                    result(false)
                }

            case "setLoggedIn":
                // Flutter flips this on login (true) and logout (false). The
                // VoIP push handler reads it to drop incoming calls after
                // logout — without this, the backend still thinks the device
                // belongs to the ex-user and keeps sending call pushes until
                // server-side token invalidation happens.
                let args = call.arguments as? [String: Any]
                let loggedIn = (args?["logged_in"] as? Bool) ?? false
                UserDefaults.standard.set(loggedIn, forKey: "user_logged_in")
                result(true)

            case "setFlutterCallKitReady":
                let ready = (call.arguments as? Bool) ?? true
                AppDelegate.isFlutterCallKitReady = ready
                print("📲 setFlutterCallKitReady: \(ready)")
                result(true)

            case "shouldSuppressDuplicateIncoming":
                // Native fallback already rang; socket will try plugin — block duplicate UI.
                let args = call.arguments as? [String: Any]
                let raw: String = {
                    if let s = args?["call_id"] as? String { return s }
                    if let i = args?["call_id"] as? Int { return String(i) }
                    if let n = args?["call_id"] as? NSNumber { return n.stringValue }
                    return ""
                }()
                let stored = UserDefaults.standard.string(forKey: AppDelegate.kVoipNativeRingingCallId) ?? ""
                let ts = UserDefaults.standard.double(forKey: AppDelegate.kVoipNativeRingingTime)
                let age = Date().timeIntervalSince1970 - ts
                let recent = age >= 0 && age < 120
                let suppress = !raw.isEmpty && raw == stored && recent
                if suppress {
                    print("📲 shouldSuppressDuplicateIncoming: yes (call_id=\(raw))")
                }
                result(suppress)

            case "clearVoipNativeRingingMarker":
                AppDelegate.clearVoipNativeRingingMarker()
                result(true)

            case "markCallEndedForVoip":
                // Flutter: socket/CallKit already ended this call; suppress late VoIP
                // incoming + no-op late cancel (avoids second ring + CallKit err 4).
                let args = call.arguments as? [String: Any]
                let raw: String = {
                    if let s = args?["call_id"] as? String, !s.isEmpty { return s }
                    if let i = args?["call_id"] as? Int { return String(i) }
                    if let n = args?["call_id"] as? NSNumber { return n.stringValue }
                    return ""
                }()
                if !raw.isEmpty {
                    AppDelegate.markCallIdRecentlyEndedForVoip(raw)
                    print("📲 markCallEndedForVoip: call_id=\(raw)")
                }
                result(true)

            default:
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }




    func pushRegistry(
        _ registry: PKPushRegistry,
        didUpdate credentials: PKPushCredentials,
        for type: PKPushType
    ) {
        let deviceToken = credentials.token.map { String(format: "%02x", $0) }.joined()
        print("VoIP token: \(deviceToken)")
        SwiftFlutterCallkitIncomingPlugin.sharedInstance?.setDevicePushTokenVoIP(deviceToken)
    }

    func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
        print("didInvalidatePushTokenFor")
        SwiftFlutterCallkitIncomingPlugin.sharedInstance?.setDevicePushTokenVoIP("")
    }

    func pushRegistry(
        _ registry: PKPushRegistry,
        didReceiveIncomingPushWith payload: PKPushPayload,
        for type: PKPushType,
        completion: @escaping () -> Void
    ) {
        print("📲 didReceiveIncomingPushWith: type=\(type.rawValue), payload=\(payload.dictionaryPayload)")
        print("📲 App state: \(UIApplication.shared.applicationState.rawValue) (0=active, 1=inactive, 2=background) flutterReady=\(AppDelegate.isFlutterCallKitReady)")
        guard type == .voIP else {
            print("📲 ERROR: Non-VoIP push received — reporting dummy call to prevent iOS kill")
            let dummyProvider = CXProvider(configuration: CXProviderConfiguration())
            let dummyUUID = UUID()
            dummyProvider.reportNewIncomingCall(with: dummyUUID, update: CXCallUpdate()) { _ in
                dummyProvider.reportCall(with: dummyUUID, endedAt: nil, reason: .failed)
                completion()
            }
            return
        }

        // Logged-out guard: the backend keeps the device's VoIP token until
        // it's invalidated server-side, so pushes continue arriving after a
        // local logout. Drop them here by reporting a dummy call that ends
        // immediately — iOS REQUIRES every VoIP push to call
        // `reportNewIncomingCall` before `completion()`, else the push
        // budget is revoked. Uses `object(forKey:)` so an unset flag
        // (legacy users upgrading into this build) falls through — only
        // block when `setLoggedIn(false)` has explicitly flipped it.
        if let flag = UserDefaults.standard.object(forKey: "user_logged_in") as? Bool, flag == false {
            print("📲 Logged-out device — dropping incoming VoIP push")
            let dummyConfig = CXProviderConfiguration()
            dummyConfig.maximumCallGroups = 1
            dummyConfig.maximumCallsPerCallGroup = 1
            dummyConfig.supportedHandleTypes = [.generic, .phoneNumber]
            let dummyProvider = CXProvider(configuration: dummyConfig)
            let dummyUUID = UUID()
            dummyProvider.reportNewIncomingCall(with: dummyUUID, update: CXCallUpdate()) { _ in
                dummyProvider.reportCall(with: dummyUUID, endedAt: Date(), reason: .failed)
                completion()
            }
            return
        }

        let p = payload.dictionaryPayload

        // call_id may come as String OR Int from the backend payload
        let rawId: String
        if let strId = p["id"] as? String {
            rawId = strId
        } else if let strCallId = p["call_id"] as? String {
            rawId = strCallId
        } else if let intId = p["id"] as? Int {
            rawId = String(intId)
        } else if let intCallId = p["call_id"] as? Int {
            rawId = String(intCallId)
        } else {
            rawId = ""
        }

        let uuid: String
        if UUID(uuidString: rawId) != nil {
            uuid = rawId
        } else if let callIdInt = Int(rawId) {
            let hex = String(callIdInt, radix: 16)
            let padded = String(repeating: "0", count: max(0, 12 - hex.count)) + hex
            uuid = "00000000-0000-4000-8000-\(padded)"
        } else {
            uuid = UUID().uuidString
        }

        let callUUID = UUID(uuidString: uuid) ?? UUID()

        // =============================================================
        //  CANCEL / ANSWERED-ELSEWHERE VoIP PUSH
        // -------------------------------------------------------------
        //  Detect a "cancel" push (same VoIP channel, different payload)
        //  sent by the backend when the call has been accepted on one
        //  of the user's other devices, declined elsewhere, or cancelled
        //  by the caller. Ends any ringing CallKit UI on this device.
        //
        //  Expected payload (backend contract):
        //    { "event": "cancel", "call_id": "<id>",
        //      "reason": "answered_elsewhere" | "ended" | "cancelled" }
        //
        //  Also accepts `action` / `type` discriminators for flexibility.
        //  When no discriminator is present, falls through to the normal
        //  incoming-call flow below, so existing pushes are unaffected.
        //
        //  iOS REQUIRES every VoIP push to call `reportNewIncomingCall`
        //  before the completion handler returns, or the app is punished
        //  (push budget reduced, eventually revoked). We satisfy this by
        //  reporting a dummy call that we immediately end in the same
        //  run-loop — the user never sees it.
        // =============================================================
        let rawEvent = (p["event"] as? String ?? "").lowercased()
        let rawAction = (p["action"] as? String ?? "").lowercased()
        let rawType = (p["type"] as? String ?? "").lowercased()
        // Backend may stamp cancel on `call_type` (e.g. call_cancel) instead of
        // event/action/type — those fields must be checked or cancel is missed.
        let rawCallType = (p["call_type"] as? String ?? "").lowercased()
        let isCancelPush: Bool = {
            // Widened to cover server variants: past-tense ("cancelled",
            // "declined"), US/UK spelling ("canceled"), and common "no
            // answer" / timeout shapes. Without these, a caller-hangs-up
            // push slips through to the normal-incoming path and the
            // callee sees a SECOND ring instead of the first being
            // silenced. Safe because regular incoming pushes never set
            // event/action/type to any of these values.
            // Do not include bare "answered" — some payloads use it in non-cancel
            // fields and would incorrectly end a ringing incoming.
            let cancelValues: Set<String> = [
                "cancel", "cancelled", "canceled",
                "end", "ended", "hangup",
                "decline", "declined", "declined_elsewhere",
                "answered_elsewhere",
                "missed", "no_answer", "timeout",
                "call_cancel"
            ]
            return cancelValues.contains(rawEvent)
                || cancelValues.contains(rawAction)
                || cancelValues.contains(rawType)
                || cancelValues.contains(rawCallType)
        }()

        if isCancelPush {
            if !rawId.isEmpty, AppDelegate.isCallIdRecentlyEndedForVoip(rawId) {
                print("📲 Cancel VoIP for call_id=\(rawId) — already ended on device; dummy only (skip end transactions)")
                AppDelegate.reportDummyVoipPushThenComplete(completion)
                return
            }
            let reason = p["reason"] as? String ?? rawEvent
            print("📲 Cancel VoIP push for call=\(callUUID) (reason=\(reason))")
            self.endCallAsAnsweredElsewhere(uuid: callUUID)
            completion()
            return
        }

        if !rawId.isEmpty, AppDelegate.isCallIdRecentlyEndedForVoip(rawId) {
            print("📲 VoIP *incoming* for call_id=\(rawId) but this call already ended (socket/CallKit) — no second ring, dummy only")
            AppDelegate.reportDummyVoipPushThenComplete(completion)
            return
        }

        // =============================================================
        //  DUPLICATE-UUID DETECTION (markerless cancel)
        // -------------------------------------------------------------
        //  VoIP pushes can be delivered more than once (APNs retry). Fast
        //  duplicates are ignored; later markerless duplicates can mean
        //  "stop ringing" / cancel.
        // =============================================================
        let observer = CXCallController().callObserver
        let alreadyTracked = observer.calls.contains { $0.uuid == callUUID }
        if alreadyTracked {
            let nowTs = Date().timeIntervalSince1970
            let key = callUUID.uuidString
            let lastTs = AppDelegate.lastVoipPushAtByUUID[key] ?? 0
            AppDelegate.lastVoipPushAtByUUID[key] = nowTs

            if isCancelPush {
                print("📲 Duplicate UUID \(callUUID) with cancel marker — ending CallKit")
                self.endCallAsAnsweredElsewhere(uuid: callUUID)
                completion()
                return
            }

            // Socket/Flutter called `showCallkitIncoming` first with the same
            // call_id → UUID. This VoIP is redundant; do not end the ringing UI.
            if let ext = observer.calls.first(where: { $0.uuid == callUUID }),
               !ext.hasEnded, !ext.hasConnected, lastTs == 0 {
                print("📲 UUID already ringing (socket/Flutter first) — VoIP redundant, completion only")
                completion()
                return
            }

            let age = nowTs - lastTs
            if lastTs > 0 && age < 2.0 {
                print("📲 Duplicate VoIP push for UUID \(callUUID) within \(String(format: "%.2f", age))s — ignoring (APNs retry)")
                let dummyConfig = CXProviderConfiguration()
                dummyConfig.maximumCallGroups = 1
                dummyConfig.maximumCallsPerCallGroup = 1
                dummyConfig.supportedHandleTypes = [.generic, .phoneNumber]
                let dummyProvider = CXProvider(configuration: dummyConfig)
                let dummyUUID = UUID()
                dummyProvider.reportNewIncomingCall(with: dummyUUID, update: CXCallUpdate()) { _ in
                    dummyProvider.reportCall(with: dummyUUID, endedAt: Date(), reason: .failed)
                }
                completion()
                return
            }

            // A second push for the same UUID is often an APNs *retry* of the
            // same *incoming* (can arrive many seconds later). It must NOT end
            // the ring — only an explicit cancel payload does (handled above).
            print("📲 Duplicate VoIP for UUID \(callUUID) after \(String(format: "%.2f", age))s — APNs retry, ignore (not cancel)")
            completion()
            return
        }

        let callTypeRaw = p["call_type"] ?? p["isVideo"]

        let isVideo: Bool
        if let b = callTypeRaw as? Bool {
            isVideo = b
        } else if let i = callTypeRaw as? Int {
            isVideo = i != 1
        } else if let s = callTypeRaw as? String {
            isVideo = s != "audio" && s != "1"
        } else {
            isVideo = true
        }

        // Resolve caller_id first — needed for both the handle and for the
        // `last_call_info_<caller_id>` name enrichment below.
        var callerIdStr: String
        if let cid = p["caller_id"] as? String, !cid.isEmpty {
            callerIdStr = cid
        } else if let cid = p["caller_id"] as? Int {
            callerIdStr = String(cid)
        } else {
            callerIdStr = ""
        }

        // Resolve caller name: payload first, UserDefaults fallback by
        // caller_id, then "Unknown". Mirrors the tap-back enrichment in
        // `continueUserActivity` — without this, a push that omits
        // caller_name (or sends empty) produces a Recents entry labelled
        // "Unknown" or the raw "caller_<id>@idx.call" handle, because
        // iOS honours CXCallUpdate.localizedCallerName (derived from
        // `data.nameCaller` by the plugin) at the moment the call is
        // reported and never retroactively updates Recents.
        //
        // `last_call_info_<caller_id>` is populated from prior incoming
        // pushes further down in this function and from
        // `com.idxClient/audio.registerCaller`/`registerCallers` (chat
        // list loads) — so by the time a subsequent push arrives without
        // a name, we usually have it cached locally.
        let nameFromPayload = (p["nameCaller"] as? String) ?? (p["caller_name"] as? String) ?? ""
        var nameCaller = nameFromPayload
        if (nameCaller.isEmpty || nameCaller == "Unknown") && !callerIdStr.isEmpty {
            if let stored = UserDefaults.standard.dictionary(forKey: "last_call_info_\(callerIdStr)"),
               let storedName = stored["caller_name"] as? String,
               !storedName.isEmpty, storedName != "Unknown" {
                nameCaller = storedName
                print("📲 VoIP push: nameCaller missing in payload, enriched from last_call_info_\(callerIdStr)='\(storedName)'")
            }
        }
        if nameCaller.isEmpty { nameCaller = "Unknown" }

        // PhoneNumber handles must be digit-only. Never use a display name
        // as the handle (breaks Recents + CXHandle).
        if callerIdStr.isEmpty {
            if nameCaller.range(of: "^[0-9]+$", options: .regularExpression) != nil {
                callerIdStr = nameCaller
            } else {
                print("📲 VoIP: missing caller_id in payload; cannot use phoneNumber handle")
                callerIdStr = "0"
            }
        }

        // Numeric handle + phoneNumber: enables Phone app Recents call action.
        let data = flutter_callkit_incoming.Data(
            id: uuid,
            nameCaller: nameCaller,
            handle: callerIdStr,
            type: isVideo ? 1 : 0
        )
        // `normalHandle = 1` keeps handle readable in Recents (no AES blob).
        data.normalHandle = 1
        data.handleType = "number"
        data.ringtonePath = "phone_to_phone.caf"
        data.appName = AppDelegate.callKitProviderDisplayName

        var extra: [String: Any] = p["extra"] as? [String: Any] ?? [:]
        if extra.isEmpty {
            // Values may arrive as String or Int from the backend — normalize to String
            extra["call_id"] = "\(p["call_id"] ?? rawId)"
            extra["room_name"] = "\(p["room_name"] ?? "")"
            extra["call_type"] = isVideo ? "video" : "audio"
            extra["chat_id"] = "\(p["chat_id"] ?? "")"
            extra["caller_id"] = callerIdStr
            extra["caller_name"] = nameCaller
        }
           data.extra = extra as NSDictionary

        // Remember this caller's info for Phone Recents tap-back.
        // iOS returns opaque handles when the user taps Recents, so we store
        // the info in multiple keys for different lookup strategies:
        //   - last_call_info_<caller_id>      — direct lookup by ID
        //   - last_caller_by_name_<name>      — tier 2 (if iOS preserves name)
        //   - most_recent_caller              — tier 3 fallback
        //   - recent_callers                  — list of last 10 callers
        let callInfo: [String: Any] = [
            "caller_id": callerIdStr,
            "chat_id": extra["chat_id"] ?? "",
            "caller_name": nameCaller,
            "timestamp": Date().timeIntervalSince1970,
        ]
        UserDefaults.standard.set(callInfo, forKey: "last_call_info_\(callerIdStr)")
        UserDefaults.standard.set(callInfo, forKey: "last_caller_by_name_\(nameCaller)")
        UserDefaults.standard.set(callInfo, forKey: "most_recent_caller")

        // Maintain a list of the last 10 unique callers (newest first)
        var recents = UserDefaults.standard.array(forKey: "recent_callers") as? [[String: Any]] ?? []
        recents.removeAll { ("\($0["caller_id"] ?? "")") == callerIdStr }
        recents.insert(callInfo, at: 0)
        if recents.count > 1000 { recents = Array(recents.prefix(1000)) }
        UserDefaults.standard.set(recents, forKey: "recent_callers")

        print("📲 Stored call info for tap-back: id=\(callerIdStr), name='\(nameCaller)', chat_id=\(extra["chat_id"] ?? ""), recents_count=\(recents.count)")

        let appState = UIApplication.shared.applicationState
        let secondsSinceLaunch = Date().timeIntervalSince(AppDelegate.appLaunchedAt)
        // Single-path + killed wake: use plugin only when foreground-stable;
        // otherwise native CXProvider (and stash call_id to suppress socket duplicate).
        let canUsePluginForVoipPush =
            AppDelegate.isFlutterCallKitReady
            && appState == .active
            && secondsSinceLaunch >= 1.5

        if canUsePluginForVoipPush, let plugin = SwiftFlutterCallkitIncomingPlugin.sharedInstance {
            // Same as fallback path: lets Dart `showIncomingCallNotification` skip
            // when the socket event races after this VoIP (single CallKit face).
            UserDefaults.standard.set(rawId, forKey: AppDelegate.kVoipNativeRingingCallId)
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: AppDelegate.kVoipNativeRingingTime)
            print("📲 [CALLKIT_LAUNCH] native | VoIP | plugin (flutter_callkit_incoming) | call_id=\(rawId) uuid=\(uuid) appState=\(appState.rawValue) launchAge=\(String(format: "%.2f", secondsSinceLaunch))s")
            plugin.showCallkitIncoming(data, fromPushKit: true) {
                print("📲 [CALLKIT_LAUNCH] native | VoIP | plugin | showCallkitIncoming completion for call_id=\(rawId)")
                completion()
            }
            return
        }

        print("📲 [CALLKIT_LAUNCH] native | VoIP | fallback AppDelegate CXProvider | call_id=\(rawId) uuid=\(uuid) appState=\(appState.rawValue) flutterReady=\(AppDelegate.isFlutterCallKitReady) launchAge=\(String(format: "%.2f", secondsSinceLaunch))s")

        UserDefaults.standard.set(rawId, forKey: AppDelegate.kVoipNativeRingingCallId)
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: AppDelegate.kVoipNativeRingingTime)

        AppDelegate.pendingCallExtra = extra


        let config = CXProviderConfiguration()
        config.supportsVideo = isVideo
        config.maximumCallGroups = 1
        config.maximumCallsPerCallGroup = 1
        config.supportedHandleTypes = [.generic, .phoneNumber]
        config.ringtoneSound = "phone_to_phone.caf"

        let provider = CXProvider(configuration: config)
        provider.setDelegate(self, queue: nil)
        self.fallbackProvider = provider

        let callUpdate = CXCallUpdate()
        // phoneNumber: required for the system to treat Recents entry as
        // callable. Value is the app user id (digits) — same as plugin path.
        callUpdate.remoteHandle = CXHandle(type: .phoneNumber, value: callerIdStr)
        callUpdate.localizedCallerName = nameCaller
        callUpdate.hasVideo = isVideo
        callUpdate.supportsGrouping = false
        callUpdate.supportsUngrouping = false

        provider.reportNewIncomingCall(with: callUUID, update: callUpdate) { error in
            if let error = error {
                print("📲 [CALLKIT_LAUNCH] native | fallback | reportNewIncomingCall ERROR call_id=\(rawId) \(error.localizedDescription)")
            } else {
                print("📲 [CALLKIT_LAUNCH] native | fallback | reportNewIncomingCall OK call_id=\(rawId) callUUID=\(callUUID)")
            }
            completion()
        }
    }

    // =================================================================
    //  endCallAsAnsweredElsewhere(uuid:)
    // -----------------------------------------------------------------
    //  Shared cancel-side teardown for two callers in the VoIP push
    //  handler:
    //    1. The marker-based isCancelPush branch (when backend stamps
    //       event/action/type with a cancel value).
    //    2. The duplicate-UUID branch (markerless cancel — when a push
    //       arrives for a call_id this device is already ringing for,
    //       it can only be a "stop ringing" instruction).
    //
    //  Steps mirror the original cancel branch verbatim — DO NOT trim:
    //    a. Dummy reportNewIncomingCall + immediate end so iOS doesn't
    //       penalise us (every VoIP push MUST call this).
    //    b. End the real call via fallback provider, CXCallController,
    //       plugin.endAllCalls, and a full live-calls sweep.
    // =================================================================
    private func endCallAsAnsweredElsewhere(uuid callUUID: UUID) {
        // (a) Dummy report+end to satisfy iOS's "every VoIP push must
        //     report a new incoming call" rule. Random UUID so it can't
        //     collide with a real call. The user never sees this.
        let dummyConfig = CXProviderConfiguration()
        dummyConfig.maximumCallGroups = 1
        dummyConfig.maximumCallsPerCallGroup = 1
        dummyConfig.supportedHandleTypes = [.generic, .phoneNumber]
        let dummyProvider = CXProvider(configuration: dummyConfig)
        let dummyUUID = UUID()
        dummyProvider.reportNewIncomingCall(with: dummyUUID, update: CXCallUpdate()) { _ in
            dummyProvider.reportCall(
                with: dummyUUID,
                endedAt: Date(),
                reason: .answeredElsewhere
            )
        }

        // (b1) Direct end via fallback provider if we created the call
        //      during this app session.
        self.fallbackProvider?.reportCall(
            with: callUUID,
            endedAt: Date(),
            reason: .answeredElsewhere
        )

        // (b2) CXCallController — by-UUID end for cross-provider coverage.
        let controller = CXCallController()
        let endAction = CXEndCallAction(call: callUUID)
        controller.request(CXTransaction(action: endAction)) { error in
            if let error = error {
                let n = error as NSError
                if n.domain == "com.apple.CallKit.error.requesttransaction", n.code == 4 {
                    print("📲 Cancel: CXCallController end (no live UUID — call already gone): \(callUUID)")
                } else {
                    print("📲 Cancel: CXCallController end error: \(error.localizedDescription)")
                }
            } else {
                print("📲 Cancel: CXCallController end OK for \(callUUID)")
            }
        }

        // (b3) Belt-and-suspenders: end all plugin-managed calls in case
        //      the UUID mapping has drifted (e.g. plugin generated its own).
        if let plugin = SwiftFlutterCallkitIncomingPlugin.sharedInstance {
            plugin.endAllCalls()
        }

        // (b4) UUID-independent sweep: iterate every live call the system
        //      knows about and end it. Covers UUID-derivation drift edge
        //      cases. Mirrors the `endAllCallKitCalls` Dart-side path.
        let sweepController = CXCallController()
        for call in sweepController.callObserver.calls where !call.hasEnded {
            let endAction = CXEndCallAction(call: call.uuid)
            sweepController.request(CXTransaction(action: endAction)) { error in
                if let error = error {
                    let n = error as NSError
                    if n.domain == "com.apple.CallKit.error.requesttransaction", n.code == 4 {
                        print("📲 Cancel sweep: \(call.uuid) already gone (code 4)")
                    } else {
                        print("📲 Cancel sweep: end \(call.uuid) error: \(error.localizedDescription)")
                    }
                } else {
                    print("📲 Cancel sweep: ended \(call.uuid)")
                }
            }
        }
    }
}

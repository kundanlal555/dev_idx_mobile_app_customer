import 'dart:async';

import 'package:idx_client_app/VideoCallScreen/call_helper.dart';

import '../AppUtils/app_export_file.dart';
import 'Controller/video_call_controller.dart';

class CallingOverlay {
  static OverlayEntry? _overlayEntry;
  String? otherUserAvatar;

  /// Bumped in [dismiss] so in-flight [show] retries (post-frame / delayed) do
  /// not insert the overlay after the call was cancelled or ended — that was
  /// causing the UI to "appear when tapping" on a later frame.
  static int _dismissGeneration = 0;

  /// [VideoCallController.addListener] must be removed on dismiss or the next
  /// [show] can fire on stale [CallStatus] and hide the new overlay immediately.
  static VideoCallController? _listenerController;
  static void Function()? _onControllerStatus;

  /// In-app full-screen layer for the active call. Does not use [context] for
  /// the overlay — the global [navigatorGlobalKey] must be mounted. Retries
  /// across frames (cold start / accept from CallKit often had null overlay).
  static void _removeControllerListener() {
    if (_listenerController != null && _onControllerStatus != null) {
      _listenerController!.removeListener(_onControllerStatus!);
    }
    _listenerController = null;
    _onControllerStatus = null;
  }

  static void show(
    String otherUserAvatar, {
    int attempt = 0,
    int? chainId,
  }) async {
    // Stable id for this show attempt: all scheduled retries must use the
    // same [chainId] or they abort when [dismiss] bumps [_dismissGeneration].

    final id = chainId ?? _dismissGeneration;

    if (id != _dismissGeneration) {
      return;
    }

    const maxAttempts = 50;
    final nav = navigatorGlobalKey.currentState;
    final overlay = nav?.overlay;

    if (nav == null || overlay == null) {
      if (attempt < maxAttempts) {
        debugPrint(
          '📞 CallingOverlay: navigator/overlay not ready, retry $attempt',
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (id != _dismissGeneration) return;

          show(otherUserAvatar, attempt: attempt + 1, chainId: id);
        });
      } else {
        debugPrint(
          '📞 CallingOverlay: time-based fallbacks (cold / CallKit open)',
        );
        for (final delayMs in [100, 200, 300, 400, 500]) {
          Future<void>.delayed(Duration(milliseconds: delayMs), () {
            if (id != _dismissGeneration) return;
            if (_overlayEntry != null) return;
            if (navigatorGlobalKey.currentState?.overlay == null) return;

            show(otherUserAvatar, attempt: 0, chainId: id);
          });
        }
      }
      return;
    }

    if (id != _dismissGeneration) {
      return;
    }

    _removeControllerListener();
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }

    final controller = Provider.of<VideoCallController>(
      nav.context,
      listen: false,
    );

    _overlayEntry = OverlayEntry(
      builder:
          (_) => _CallingOverlayWidget(
            controller: controller,
            otherUserAvatar: otherUserAvatar,
          ),
    );

    if (id != _dismissGeneration) {
      return;
    }

    overlay.insert(_overlayEntry!);
    // Dismiss when the call is truly joined, ends, is missed, or state resets.
    // Keep the overlay through [connecting] and [waitingForRemote] until [inCall].
    void listener() {
      final status = controller.status;
      if (status == CallStatus.inCall ||
          status == CallStatus.ended ||
          status == CallStatus.error ||
          status == CallStatus.idle) {
        debugPrint('📞 AR 13');
        dismiss();
      }
    }

    _listenerController = controller;
    _onControllerStatus = listener;
    controller.addListener(listener);
  }

  static void dismiss() {
    _dismissGeneration++;
    _removeControllerListener();
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _CallingOverlayWidget extends StatefulWidget {
  final VideoCallController controller;
  final String? otherUserAvatar;

  const _CallingOverlayWidget({required this.controller, this.otherUserAvatar});

  @override
  State<_CallingOverlayWidget> createState() => _CallingOverlayWidgetState();
}

class _CallingOverlayWidgetState extends State<_CallingOverlayWidget>
    with WidgetsBindingObserver {
  int _remainingSeconds = 40;
  Timer? _timer;
  bool _ringStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remainingSeconds--;
      });
      if (!_ringStarted &&
          widget.controller.isIncoming != true &&
          widget.controller.status == CallStatus.ringing) {
        _ringStarted = true;
        widget.controller.startRinging();
      }
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        widget.controller.resetRingtop();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print("App state: $state");

    if (state == AppLifecycleState.resumed) {
      // App came to foreground (e.g., after accepting CallKit)

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = navigatorGlobalKey.currentContext;
        if (ctx == null) return;
        try {
          if (CallHelper.isCallInProgress == false) {
            final c = Provider.of<VideoCallController>(ctx, listen: false);
            c.reset();
            c.clearStagedRingingIfNeeded;
            CallingOverlay.dismiss();
          }
        } catch (_) {}
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.onSecondaryFixed,
      child: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final name = widget.controller.otherUserName ?? 'Unknown';
            final isAudio = widget.controller.audioOnly ?? false;
            final status = widget.controller.status;

            return Column(
              children: [
                Spacer(flex: 2),
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey[700],
                  backgroundImage:
                      (widget.otherUserAvatar != null &&
                              widget.otherUserAvatar!.isNotEmpty)
                          ? NetworkImage(widget.otherUserAvatar!)
                          : null,
                  child:
                      (widget.otherUserAvatar == null ||
                              widget.otherUserAvatar!.isEmpty)
                          ? AppText(
                            text: name.isNotEmpty ? name[0].toUpperCase() : '?',

                            textSize: 32.0,

                            fontWeight: FontWeight.bold,
                          )
                          : null,
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppText(
                    text: name,
                    textSize: 26.0,

                    fontWeight: FontWeight.w600,

                    textAlign: TextAlign.center,
                    maxlines: 2,
                  ),
                ),
                const SizedBox(height: 8),
                AppText(
                  text: isAudio ? 'Audio call' : 'Video call',
                  textSize: 16.0,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                // Countdown timer
                _remainingSeconds == 0
                    ? SizedBox.shrink()
                    : AppText(
                      text: '0:${_remainingSeconds.toString().padLeft(2, '0')}',
                      textSize: 32.0,
                    ),
                const SizedBox(height: 12),
                if (status == CallStatus.ringing)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: Colors.green[400],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ringing...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.green[400],
                        ),
                      ),
                    ],
                  )
                else if (status == CallStatus.connecting)
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      AppText(text: 'Connecting...', textSize: 16.0),
                    ],
                  )
                else if (status == CallStatus.waitingForRemote)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppText(text: 'Waiting for $name…', textSize: 16.0),
                    ],
                  )
                else if (status == CallStatus.error)
                  AppText(
                    text: widget.controller.errorMessage ?? 'Call failed',
                    textSize: 16.0,
                    color: Colors.redAccent,
                  ),

                const Spacer(flex: 3),
                GestureDetector(
                  onTap: () {
                    if (status == CallStatus.ringing ||
                        status == CallStatus.idle ||
                        status == CallStatus.connecting) {
                      widget.controller.declineCall();
                    } else {
                      widget.controller.leaveCall();
                    }
                    CallingOverlay.dismiss();
                  },
                  child: const Column(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.red,
                        child: Icon(
                          Icons.call_end,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      SizedBox(height: 8),
                      AppText(text: 'Cancel', textSize: 16.0),
                    ],
                  ),
                ),
                const SizedBox(height: 60),
              ],
            );
          },
        ),
      ),
    );
  }
}

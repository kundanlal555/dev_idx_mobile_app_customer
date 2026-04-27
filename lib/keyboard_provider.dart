// import 'dart:async';
//
// import 'package:keyboard_detection/keyboard_detection.dart';
//
// import 'AppUtils/app_export_file.dart';
//
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:keyboard_detection/keyboard_detection.dart';
//
// class KeyboardProvider extends ChangeNotifier {
//   static final KeyboardProvider _instance = KeyboardProvider._internal();
//
//   factory KeyboardProvider() => _instance;
//
//   KeyboardProvider._internal();
//
//   KeyboardDetectionController? _controller;
//   bool _isVisible = false;
//   double? _keyboardHeight;
//
//   // Public getters
//   bool get isKeyboardVisible => _isVisible;
//
//   double? get keyboardHeight => _keyboardHeight;
//
//   KeyboardDetectionController get controller =>
//       _controller ?? _initController();
//
//   KeyboardDetectionController _initController() {
//     _controller = KeyboardDetectionController(
//       onChanged: (KeyboardState state) {
//         _handleStateChange(state);
//       },
//     );
//     return _controller!;
//   }
//
//   void initialize() {
//     if (_controller == null) {
//       _controller = controller;
//       _controller!.stream.listen((state) => _handleStateChange(state));
//     }
//   }
//
//   void _handleStateChange(KeyboardState state) {
//     _isVisible = state != KeyboardState.hidden;
//     _keyboardHeight = _controller?.size;
//     notifyListeners();
//   }
//
//   void hideKeyboard(BuildContext context) {
//     FocusScope.of(context).unfocus();
//   }
//
//   Future<bool> hideAndWait(BuildContext context) async {
//     if (_isVisible) {
//       hideKeyboard(context);
//       try {
//         await controller.stream
//             .firstWhere((s) => s == KeyboardState.hidden)
//             .timeout(Duration(milliseconds: 300));
//         return true;
//       } catch (_) {
//         return false;
//       }
//     }
//     return true;
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//   }
//
//   Future<void> safeChatNavigate(
//     BuildContext context,
//     VoidCallback onTap,
//   ) async {
//     if (_isVisible) {
//       await hideAndWait(context); // ✅ Waits for KeyboardState.hidden
//     } else {
//       onTap();
//     } // ✅ Execute navigation after keyboard fully closed
//   }
// }

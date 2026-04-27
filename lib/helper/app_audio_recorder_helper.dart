// import 'package:record/record.dart';
// import 'package:path_provider/path_provider.dart';
//
// class AppAudioRecorder {
//   AppAudioRecorder._();
//   static final AppAudioRecorder instance = AppAudioRecorder._();
//
//   final AudioRecorder _recorder = AudioRecorder();
//   bool _isRecording = false;
//
//   bool get isRecording => _isRecording;
//
//   Future<String?> start() async {
//     if (!await _recorder.hasPermission()) return null;
//
//     final dir = await getTemporaryDirectory();
//     final filePath = '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
//
//     try {
//       await _recorder.start(
//         const RecordConfig(encoder: AudioEncoder.aacLc),
//         path: filePath,
//       );
//       _isRecording = true;
//       return filePath;
//     } catch (e) {
//       print('Start recording failed: $e');
//       return null;
//     }
//   }
//
//   Future<String?> stop() async {
//     if (!_isRecording) return null;
//
//     try {
//       final path = await _recorder.stop();
//       _isRecording = false;
//       return path;
//     } catch (e) {
//       print('Stop recording failed: $e');
//       return null;
//     }
//   }
//
//   Future<void> pause() async {
//     if (!_isRecording) return;
//
//     try {
//       await _recorder.pause();
//       _isRecording = false; // Timer will handle visual state
//     } catch (e) {
//       print('Pause failed: $e');
//     }
//   }
//
//   Future<void> resume() async {
//     final isRec = await _recorder.isRecording();
//     if (isRec) return;
//
//     try {
//       await _recorder.resume();
//       _isRecording = true;
//     } catch (e) {
//       print('Resume failed: $e');
//     }
//   }
//
//
//   bool get isPaused => _recorder.isRecording == false && _recorder.stop() == false;
//
//   Future<void> dispose() async {
//     await _recorder.dispose();
//     _isRecording = false;
//   }
// }
// import 'package:idx_client/AppUtils/app_constant.dart';
// import 'package:record/record.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart' as p;
// class AppAudioRecorder {
//   AppAudioRecorder._();
//   static final AppAudioRecorder instance = AppAudioRecorder._();
//
//   final AudioRecorder _recorder = AudioRecorder();
//   bool _isRecording = false;
//   String? _currentPath; // ✅ store path
//
//   bool get isRecording => _isRecording;
//   String? get currentPath => _currentPath;
//
//   Future<String?> start() async {
//     if (!await _recorder.hasPermission()) return null;
//
//     final dir = await getTemporaryDirectory();
//     final String ext = p.extension(dir.path);
//     printLog("Lfile ", dir.path);
//     final filePath =
//         '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}${ext}';
//
//     try {
//       await _recorder.start(
//
//         const RecordConfig(encoder: AudioEncoder.aacLc,
//
//
//         ),
//         path: filePath,
//       );
//       _isRecording = true;
//       _currentPath = filePath; // ✅ keep it
//       return filePath;
//     } catch (e) {
//       print('Start recording failed: $e');
//       return null;
//     }
//   }
//
//   Future<String?> stop() async {
//     if (!_isRecording) return _currentPath; // file already there on disk
//
//     try {
//       await _recorder.stop();
//       _isRecording = false;
//       return _currentPath; // ✅ final path
//     } catch (e) {
//       print('Stop recording failed: $e');
//       return null;
//     }
//   }
//
//   Future<String?> pause() async {
//     if (!_isRecording) return _currentPath; // ✅ just return existing path
//
//     try {
//       await _recorder.pause();
//       _isRecording = false;
//       // File continues to grow; path is same as on start()
//       return _currentPath; // ✅ this is your "url"
//     } catch (e) {
//       print('Pause failed: $e');
//       return null;
//     }
//   }
//
//   Future<void> resume() async {
//     final isRec = await _recorder.isRecording();
//     if (isRec) return;
//
//     try {
//       await _recorder.resume();
//       _isRecording = true;
//     } catch (e) {
//       print('Resume failed: $e');
//     }
//   }
// }

import 'dart:async';
import 'dart:io';



import '../../AppUtils/app_constant.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;


class AppAudioRecorder {
  AppAudioRecorder._();

  static final AppAudioRecorder instance = AppAudioRecorder._();

  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  String? _currentPath; // Original recording (M4A/AAC)
  String? _mp3Path; // ✅ Converted MP3

  bool get isRecording => _isRecording;

  String? get currentPath => _mp3Path ?? _currentPath; // ✅ Always prefer MP3

  Future<String?> start() async {
    if (!await _recorder.hasPermission()) return null;

    final dir = await getTemporaryDirectory();
    final filePath =
        '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}';

    try {
      await _recorder.start(


         RecordConfig(encoder: AudioEncoder.aacLc),
        path: filePath,

      );
      _isRecording = true;
      _currentPath = filePath;
      _mp3Path = null; // Reset
      printLog("Recording started:", " $filePath");
      return filePath;
    } catch (e) {

      printLog('Start failed:',' $e');
      return null;
    }
  }

  Future<String?> stop() async {
    if (!_isRecording) return currentPath;

    try {
      final path = await _recorder.stop();
      _isRecording = false;
      _currentPath = path;

      // // ✅ Auto-convert to MP3 on iOS
      // if (path != null) {
      //   await convertMp4ToMp3(path);
      // }

      return currentPath; // ✅ Returns MP3 path
    } catch (e) {
      printLog('Stop failed: $e',"");
      return null;
    }
  }



  Future<String?> pause() async {
    if (!_isRecording) return currentPath;

    try {
      await _recorder.pause();
      _isRecording = false;
      return currentPath;
    } catch (e) {
      printLog('Pause failed: $e',"s");
      return null;
    }
  }

  Future<void> resume() async {
    final isRec = await _recorder.isRecording();
    if (isRec) return;

    try {
      await _recorder.resume();
      _isRecording = true;
    } catch (e) {
      printLog('Resume failed: $e',"s");

    }
  }

  Future<void> dispose() async {
    await _recorder.dispose();
    _isRecording = false;
  }

  Future<String?> convertMp4ToMp3(String mp4InputPath) async {
    try {
      final dir = await getTemporaryDirectory();
      final outputName =
          '${p.basenameWithoutExtension(mp4InputPath)}_audio.mp3';
      final outputPath = '${dir.path}/$outputName';

      // // Direct conversion without problematic callback
      // await NyxConverter.convertTo(
      //   mp4InputPath,
      //   outputName,
      //   container: NyxContainer.mp3,
      //   audioCodec: NyxAudioCodec.mp3,
      //   audioBitrate: 128,
      //   fileName: outputName,
      // );

      final file = File(outputPath);
      if (await file.exists()) {
        printLog("✅ MP4→MP3 created:", outputPath);
        return outputPath;
      }
      return null;
    } catch (e) {
      printLog("❌ MP4→MP3 failed:", e.toString());
      return null;
    }
  }
}

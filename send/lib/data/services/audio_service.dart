import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  final _recorder = AudioRecorder();

  /// Start recording and return the file path (where audio will be saved)
  Future<String?> startRecording() async {
    if (!await _recorder.hasPermission()) {
      throw Exception('Microphone permission not granted');
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );

    return path;
  }

  /// Stop recording and return the recorded file path
  Future<File?> stopRecording() async {
    final path = await _recorder.stop();
    if (path == null) return null;
    return File(path);
  }

  /// Check if still recording
  Future<bool> isRecording() async {
    return await _recorder.isRecording();
  }
  
  /// Clean up resources
  void dispose() {
    _recorder.dispose();
  }
}

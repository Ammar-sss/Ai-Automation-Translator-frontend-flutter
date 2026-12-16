import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';

class AudioPlayerService {
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  factory AudioPlayerService() => _instance;
  AudioPlayerService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> playBytes(Uint8List bytes) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(bytes));
    } catch (e, st) {
      AppLogger.error('AudioPlayerService.playBytes', e, st);
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
    } catch (e, st) {
      AppLogger.error('AudioPlayerService.stop', e, st);
    }
  }
}

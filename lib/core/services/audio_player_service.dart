import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';

class AudioPlayerService {
  new({AudioPlayer? audioPlayer}) : _audioPlayer = audioPlayer ?? AudioPlayer();

  final AudioPlayer _audioPlayer;

  Future<void> playBytes(Uint8List bytes) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(BytesSource(bytes));
    } on Object catch (e, st) {
      AppLogger.error('AudioPlayerService.playBytes', e, st);
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
    } on Object catch (e, st) {
      AppLogger.error('AudioPlayerService.stop', e, st);
    }
  }

  Future<void> dispose() async {
    try {
      await _audioPlayer.dispose();
    } on Object catch (e, st) {
      AppLogger.error('AudioPlayerService.dispose', e, st);
    }
  }
}

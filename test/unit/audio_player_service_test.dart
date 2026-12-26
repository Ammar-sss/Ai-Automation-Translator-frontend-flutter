import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';

class MockAudioPlayer extends Mock implements AudioPlayer;

void main() {
  test('dispose disposes the underlying audio player', () async {
    final audioPlayer = MockAudioPlayer();
    when(audioPlayer.dispose).thenAnswer((_) async {});
    final service = AudioPlayerService(audioPlayer: audioPlayer);

    await service.dispose();

    verify(audioPlayer.dispose).called(1);
  });
}

// Constructor syntax declaration.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';

@injectable
class PronunciationCubit extends Cubit<void> {
  PronunciationCubit({
    required this.elevenLabsService,
    required this.audioPlayerService,
  }) : super(null);

  final ElevenLabsService elevenLabsService;
  final AudioPlayerService audioPlayerService;

  Future<void> pronounce(
    String text, {
    String? languageCode,
    String? voiceId,
  }) async {
    try {
      final audioBytes = await elevenLabsService.textToSpeech(
        text,
        languageCode: languageCode,
        voiceId: voiceId,
      );
      if (audioBytes != null) {
        await audioPlayerService.playBytes(audioBytes);
      }
    } on Object catch (_) {}
  }
}

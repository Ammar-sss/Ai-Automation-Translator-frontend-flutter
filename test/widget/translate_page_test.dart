import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/features/translate/domain/entities/translation_entity.dart';
import 'package:smart_translator_test/features/translate/domain/repositories/translate_repository.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';
import 'package:smart_translator_test/features/translate/presentation/pages/translate_page.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class FakeTranslateRepository implements TranslateRepository {
  @override
  Future<Either<AppFailure, TranslationEntity>> translate({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    return right(
      TranslationEntity(
        termWord: termWord,
        termDefinitions: {'A translation meaning'},
        exampleSentence: 'Example sentence here.',
        exampleDefinition: 'Example definition translation.',
      ),
    );
  }
}

void main() {
  testWidgets('TranslatePage renders correctly', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final translateRepository = FakeTranslateRepository();
    final translateCubit = TranslateCubit(
      translateRepository: translateRepository,
    );

    addTearDown(translateCubit.close);

    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: BlocProvider<TranslateCubit>.value(
            value: translateCubit,
            child: const TranslatePage(),
          ),
        ),
      ),
    );

    // Verify initial state shows text field
    expect(find.byType(TextField), findsOneWidget);
  });
}

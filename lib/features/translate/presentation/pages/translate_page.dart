import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';
import 'package:smart_translator_test/features/translate/presentation/widgets/emptyhint.dart';
import 'package:smart_translator_test/features/translate/presentation/widgets/input_field.dart';
import 'package:smart_translator_test/features/translate/presentation/widgets/language_bar.dart';
import 'package:smart_translator_test/features/translate/presentation/widgets/result_card.dart';
import 'package:smart_translator_test/features/translate/presentation/widgets/translate_style.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_picker_sheet.dart';

class TranslatePage extends StatefulWidget {
  const new({super.key});

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final TextEditingController _termController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();

  TranslationLanguage sourceLang = TranslationLanguage.english;
  TranslationLanguage targetLang = TranslationLanguage.arabic;

  /// Debounce guard: prevents duplicate submits within 500ms.
  Timer? _debounceTimer;

  /// Only the save button listens to this, so saving never rebuilds the page.
  final ValueNotifier<bool> _isSaving = ValueNotifier(false);

  @override
  void dispose() {
    _termController.dispose();
    _inputFocusNode.dispose();
    _debounceTimer?.cancel();
    _isSaving.dispose();
    super.dispose();
  }

  void _swapLanguages() {
    setState(() {
      final temp = sourceLang;
      sourceLang = targetLang;
      targetLang = temp;
    });
  }

  void _submit() {
    final text = _termController.text.trim();
    if (text.isEmpty) return;

    if (_debounceTimer?.isActive ?? false) return;
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {});

    FocusScope.of(context).unfocus();
    _isSaving.value = false;

    unawaited(
      context.read<TranslateCubit>().translate(
        termWord: text,
        sourceLanguage: sourceLang.backendValue,
        targetLanguage: targetLang.backendValue,
      ),
    );
  }

  Future<void> _saveToVocabulary(TranslateLoaded state) async {
    if (_isSaving.value) return;

    // Ensure focus is completely dropped from the input field before opening sheet
    _inputFocusNode.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    final translation = state.translation;

    // 1. Ask user where to save the term (passing language pair to prevent false "already saved" checks)
    final selectedFolder = await FolderPickerSheet.show(
      context,
      termWord: translation.termWord,
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
    );

    // Keep focus cleared after bottom sheet closes
    _inputFocusNode.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    if (selectedFolder == null || !mounted) return;

    _isSaving.value = true;
    final folderTermsCubit = context.read<FolderTermsCubit>();

    try {
      // 2. Save strictly locally to SQLite (cloud sync is done manually via the sync badge)
      final localTerm = context.read<TranslateCubit>().toTermEntity(
        translation: translation,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: state.targetLanguage,
      );

      await folderTermsCubit.saveTermToFolder(
        term: localTerm,
        folderId: selectedFolder.id,
      );

      if (mounted) {
        _isSaving.value = false;
        showAppSnackBar(
          context,
          context.l10n.savedLocallyToFolder(selectedFolder.name),
        );
      }
    } on Object catch (e) {
      if (mounted) {
        _isSaving.value = false;
        showAppSnackBar(
          context,
          context.l10n.failedToSave(e.toString().replaceAll('Exception: ', '')),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocListener<TranslateCubit, TranslateState>(
        listener: (context, state) {
          if (state is TranslateFailure) {
            showAppSnackBar(
              context,
              context.localizeErrorMessage(state.message),
              isError: true,
            );
          }
        },
        child: Padding(
          padding: context.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LanguageBar(
                source: sourceLang,
                target: targetLang,
                onSourceChanged: (v) {
                  if (v != null) setState(() => sourceLang = v);
                },
                onTargetChanged: (v) {
                  if (v != null) setState(() => targetLang = v);
                },
                onSwap: _swapLanguages,
              ),
              SizedBox(height: context.hp(2)),
              InputField(
                controller: _termController,
                focusNode: _inputFocusNode,
                onSubmit: _submit,
              ),
              SizedBox(height: context.hp(1.5)),

              // Only the button + result area rebuild on state changes.
              Expanded(
                child: BlocBuilder<TranslateCubit, TranslateState>(
                  builder: (context, state) {
                    final isLoading = state is TranslateLoading;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: isLoading ? null : _submit,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                            backgroundColor: heroStart,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: heroStart.withValues(
                              alpha: 0.55,
                            ),
                            disabledForegroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(27),
                            ),
                          ),
                          icon: isLoading
                              ? SizedBox(
                                  height: context.sp(20),
                                  width: context.sp(20),
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome_rounded),
                          label: Text(
                            isLoading
                                ? context.l10n.translating
                                : context.l10n.translate,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: context.hp(2)),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: state is TranslateLoaded
                                ? ResultCard(
                                    key: ValueKey(state.translation.termWord),
                                    state: state,
                                    isSaving: _isSaving,
                                    onSave: () => _saveToVocabulary(state),
                                    targetLanguageCode:
                                        TranslationLanguage.tryParse(
                                          state.targetLanguage,
                                        )?.ttsCode ??
                                        targetLang.ttsCode,
                                  )
                                : EmptyHint(
                                    onSelectPrompt: (prompt) {
                                      _termController.text = prompt;
                                      _submit();
                                    },
                                  ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

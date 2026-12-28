import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_detail.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_tile.dart';

class FolderTermTile extends StatelessWidget {
  const new({
    super.key,
    required this.term,
    required this.folderId,
    this.isOriginalFormat = true,
  });

  final TermEntity term;
  final int folderId;
  final bool isOriginalFormat;

  @override
  Widget build(BuildContext context) {
    return TermTile(
      key: key,
      term: term,
      folderId: folderId,
      isOriginalFormat: isOriginalFormat,
      onTap: () => VocabularyDetail.show(context, term),
      onDelete: () async {
        await context.read<FolderTermsCubit>().removeTermFromFolder(
          termId: term.id,
          folderId: folderId,
          termWord: term.termWord,
          sourceLanguage: term.sourceLanguage,
          targetLanguage: term.targetLanguage,
        );
      },
    );
  }
}

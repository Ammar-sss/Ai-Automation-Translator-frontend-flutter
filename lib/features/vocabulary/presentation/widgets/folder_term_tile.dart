import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_detail.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_tile.dart';

class FolderTermTile extends StatelessWidget {
  const new({super.key, required this.term, required this.folderId});

  final Term term;
  final int folderId;

  @override
  Widget build(BuildContext context) {
    return TermTile(
      term: term,
      folderId: folderId,
      onTap: () => VocabularyDetail.show(context, term),
      onDelete: () async {
        context.read<VocabularyCubit>().deleteLocalTerm(term);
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

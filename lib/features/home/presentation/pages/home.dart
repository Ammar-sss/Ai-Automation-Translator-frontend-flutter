import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/home/presentation/controller/home_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_detail.dart';

part '../widgets/home_shared_widgets.dart';
part '../widgets/home_learning_cards.dart';
part '../widgets/home_dashboard_sections.dart';

class Home extends StatefulWidget {
  const new({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<HomeCubit>().loadDashboardData());
  }

  void _openFolder(FolderEntity folder) {
    unawaited(
      context.push(AppRoutes.folderTerms, extra: folder).then((_) async {
        if (mounted) {
          final folderCubit = context.read<FolderCubit>();
          final homeCubit = context.read<HomeCubit>();
          await folderCubit.loadFolders();
          await homeCubit.loadDashboardData();
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeDashboardState>(
      builder: (context, dashboardState) => RefreshIndicator(
        onRefresh: () async {
          final vocabularyCubit = context.read<VocabularyCubit>();
          final homeCubit = context.read<HomeCubit>();
          final folderCubit = context.read<FolderCubit>();
          await vocabularyCubit.getAllTerms(force: true);
          await Future.wait<void>([
            folderCubit.loadFolders(),
            homeCubit.loadDashboardData(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1),
            context.wp(4),
            context.hp(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _WeekStreakBanner(),
              SizedBox(height: context.hp(2.5)),
              _WordOfTheDayCard(
                term: dashboardState.wordOfTheDay,
                onTap: dashboardState.wordOfTheDay != null
                    ? () => VocabularyDetail.show(
                        context,
                        dashboardState.wordOfTheDay!,
                      )
                    : null,
              ),
              SizedBox(height: context.hp(2.5)),
              _QuickActionsSection(),
              SizedBox(height: context.hp(2.5)),
              _StatsOverview(
                recentTermsCount: dashboardState.recentTerms.length,
              ),
              SizedBox(height: context.hp(2.5)),
              _RecentFoldersSection(onFolderTap: _openFolder),
              SizedBox(height: context.hp(2.5)),
              _RecentWordsSection(
                isLoading: dashboardState.isLoadingRecent,
                terms: dashboardState.recentTerms,
                onTermTap: (term) => VocabularyDetail.show(context, term),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

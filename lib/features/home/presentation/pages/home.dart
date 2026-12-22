import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_detail.dart';

class Home extends StatefulWidget {
  const new({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Term> _recentTerms = [];
  Term? _wordOfTheDay;
  bool _isLoadingRecent = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      await PracticeStreakService.instance.getPracticedDates();
      if (!mounted) return;
      final vocabCubit = context.read<VocabularyCubit>();
      final recentTermsFuture = vocabCubit.getLocalRecentTerms();
      final wordOfDayFuture = vocabCubit.getLocalWordOfTheDay();

      final results = await Future.wait([recentTermsFuture, wordOfDayFuture]);
      if (!mounted) return;

      setState(() {
        _recentTerms = results[0]! as List<Term>;
        _wordOfTheDay = results[1] as Term?;
        _isLoadingRecent = false;
      });
    } catch (e, st) {
      AppLogger.error('Home._loadDashboardData', e, st);
      if (mounted) {
        setState(() => _isLoadingRecent = false);
      }
    }
  }

  void _openFolder(Folder folder) {
    context.read<FolderCubit>().loadTermsInFolder(folder.id);
    context.push(AppRoutes.folderTerms, extra: folder).then((_) {
      if (mounted) {
        context.read<FolderCubit>().loadFolders();
        _loadDashboardData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<FolderCubit>().loadFolders();
        context.read<VocabularyCubit>().getAllTerms(force: true);
        await _loadDashboardData();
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
            // 1. Week Streak Banner
            const _WeekStreakBanner(),
            SizedBox(height: context.hp(2.5)),

            // 2. Word of the Day (or AI Prompt banner)
            _WordOfTheDayCard(
              term: _wordOfTheDay,
              onTap: _wordOfTheDay != null
                  ? () => VocabularyDetail.show(context, _wordOfTheDay!)
                  : null,
            ),
            SizedBox(height: context.hp(2.5)),

            // 3. Quick Action Shortcuts
            _QuickActionsSection(),
            SizedBox(height: context.hp(2.5)),

            // 4. Learning Stats Overview
            _StatsOverview(recentTermsCount: _recentTerms.length),
            SizedBox(height: context.hp(2.5)),

            // 5. Recent Folders
            _RecentFoldersSection(onFolderTap: _openFolder),
            SizedBox(height: context.hp(2.5)),

            // 6. Recently Added Words
            _RecentWordsSection(
              isLoading: _isLoadingRecent,
              terms: _recentTerms,
              onTermTap: (term) => VocabularyDetail.show(context, term),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared design tokens
//
// One saturated violet block (the word of the day) is the loud element on the
// page. Everything else is a quiet, tinted surface that sits on the app's
// purple-black / white-lavender background in both themes.
// ---------------------------------------------------------------------------

/// Letter-spacing breaks Arabic letter joining, so only apply it elsewhere.
double _tracking(BuildContext context, double value) =>
    Localizations.localeOf(context).languageCode == 'ar' ? 0 : value;

class _Surface {
  factory of(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    if (isDark) {
      return _Surface._(
        fill: Colors.white.withValues(alpha: 0.05),
        border: Colors.white.withValues(alpha: 0.09),
        shadow: const <BoxShadow>[],
        tintAlpha: 0.10,
      );
    }
    return _Surface._(
      fill: Colors.white.withValues(alpha: 0.85),
      border: AppColors.homeBorderLight,
      shadow: [
        BoxShadow(
          color: AppColors.primaryPurple.withValues(alpha: 0.07),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      tintAlpha: 0.08,
    );
  }

  const new _({
    required this.fill,
    required this.border,
    required this.shadow,
    required this.tintAlpha,
  });

  final Color fill;
  final Color border;
  final List<BoxShadow> shadow;
  final double tintAlpha;
}

/// Translucent panel used by every non-hero card. [tint] adds a faint wash of
/// an accent colour so the three accents (violet, teal, amber) stay readable.
class _Panel extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final surface = _Surface.of(context);
    final accent = tint;
    final shape = BorderRadius.circular(radius);

    final fill = accent == null
        ? surface.fill
        : Color.alphaBlend(
            accent.withValues(alpha: surface.tintAlpha),
            surface.fill,
          );
    final border = accent == null
        ? surface.border
        : Color.alphaBlend(accent.withValues(alpha: 0.22), surface.border);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: shape,
        border: Border.all(color: border),
        boxShadow: surface.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: _tracking(context, -0.3),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: _Panel(
        radius: 20,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 26,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Week Streak Banner
// ---------------------------------------------------------------------------

class _WeekStreakBanner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final days = isArabic
        ? ['ن', 'ح', 'س', 'ج', 'خ', 'ر', 'ت']
        : ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final todayIndex = (DateTime.now().weekday - 1) % 7;

    return ListenableBuilder(
      listenable: PracticeStreakService.instance,
      builder: (context, _) {
        final practicedSet = PracticeStreakService.instance
            .getPracticedWeekdaysForCurrentWeekSync();
        final isPracticedToday = PracticeStreakService.instance
            .isPracticedTodaySync();
        final activeCount = practicedSet.length;

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final pillBg = isDark
            ? const Color(0xFF3B2A10)
            : const Color(0xFFFEF3D6);
        final pillTextColor = isDark
            ? const Color(0xFFFDE68A)
            : const Color(0xFFB45309);

        return _Panel(
          radius: 26,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 20,
                          color: Color(0xFFD97706),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.activeDaysCount(activeCount, 7),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: pillTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => context.push(AppRoutes.practice),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPracticedToday ? 'Practiced' : l10n.practice,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: pillTextColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (index) {
                  final isToday = index == todayIndex;
                  final isPracticed = practicedSet.contains(index);

                  if (isPracticed) {
                    return SizedBox(
                      width: 44,
                      height: 48,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Small fill just for the inner cutout hole of the flame
                          Positioned(
                            bottom: 10,
                            child: Container(
                              width: 16,
                              height: 18,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF4500),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          // Vibrant flame icon
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 46,
                            color: Color(0xFFFF4500),
                          ),
                          // Letter inside
                          Positioned(
                            bottom: 10,
                            child: Text(
                              days[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday
                          ? scheme.primary.withValues(alpha: 0.12)
                          : scheme.onSurface.withValues(alpha: 0.06),
                      border: isToday
                          ? Border.all(
                              color: scheme.primary.withValues(alpha: 0.4),
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        days[index],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isToday
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Word of the Day Card
// ---------------------------------------------------------------------------

class _WordOfTheDayCard extends StatelessWidget {
  const new({required this.term, required this.onTap});

  final Term? term;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    if (term == null) {
      return SizedBox(
        width: double.infinity,
        child: _Panel(
          radius: 26,
          tint: scheme.secondary,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: scheme.secondary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      color: scheme.secondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.wordOfTheDay,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.translateWithAi,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.translateWithAiSubtitle,
                style: TextStyle(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.translate),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(l10n.start),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.secondary,
                  foregroundColor: scheme.onSecondary,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final firstDefinition = term!.termDefinitions.isNotEmpty
        ? term!.termDefinitions.first.definition
        : '';
    final firstExample = term!.termExamples.isNotEmpty
        ? term!.termExamples.first.exampleSentence
        : '';

    // The one loud element on the page: a saturated violet block with the
    // word set large. Same colours in light and dark so it always reads as
    // the focal point.
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.homeHeroStart, AppColors.homeHeroEnd],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.homeHeroEnd.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.homeHeroForeground.withValues(alpha: 0.12),
          highlightColor: AppColors.homeHeroForeground.withValues(alpha: 0.06),
          child: Stack(
            children: [
              PositionedDirectional(
                end: -6,
                top: -14,
                child: Icon(
                  Icons.format_quote_rounded,
                  size: 132,
                  color: AppColors.homeHeroForeground.withValues(alpha: 0.09),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.homeHeroForeground.withValues(
                              alpha: 0.9,
                            ),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.wordOfTheDay,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.homeHeroForeground.withValues(
                                alpha: 0.88,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.homeHeroForeground.withValues(
                                alpha: 0.16,
                              ),
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.homeHeroForeground,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        term!.termWord,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppColors.homeHeroForeground,
                          height: 1.1,
                          letterSpacing: _tracking(context, -0.6),
                        ),
                      ),
                      if (firstDefinition.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          firstDefinition,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: AppColors.homeHeroForeground.withValues(
                              alpha: 0.88,
                            ),
                            height: 1.4,
                          ),
                        ),
                      ],
                      if (firstExample.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.overlayBlack.withValues(
                              alpha: 0.2,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.homeHeroForeground.withValues(
                                alpha: 0.14,
                              ),
                            ),
                          ),
                          child: Text(
                            '\u201C$firstExample\u201D',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 13,
                              color: AppColors.homeHeroForeground.withValues(
                                alpha: 0.92,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Quick Action Shortcuts
// ---------------------------------------------------------------------------

class _QuickActionsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.translate_rounded,
            title: l10n.translate,
            color: scheme.primary,
            onTap: () => context.go(AppRoutes.translate),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.folder_special_rounded,
            title: l10n.folders,
            color: scheme.secondary,
            onTap: () => context.go(AppRoutes.vocabulary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.cloud_done_rounded,
            title: l10n.synced,
            color: scheme.tertiary,
            onTap: () => context.push(AppRoutes.vocabularySynced),
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      radius: 22,
      tint: color,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Learning Stats Overview
// ---------------------------------------------------------------------------

class _StatsOverview extends StatelessWidget {
  const new({required this.recentTermsCount});

  final int recentTermsCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final divider = Container(
      width: 1,
      height: 38,
      color: scheme.outlineVariant.withValues(alpha: 0.5),
    );

    return BlocBuilder<FolderCubit, FolderState>(
      builder: (context, folderState) {
        final folderCount = folderState is FoldersLoaded
            ? folderState.folders.length
            : 0;

        return BlocBuilder<VocabularyCubit, VocabularyState>(
          builder: (context, vocabState) {
            final cubit = context.read<VocabularyCubit>();
            final syncedCount = vocabState is VocabularyLoaded
                ? vocabState.terms.length
                : cubit.cachedTerms.length;

            final isLoading =
                vocabState is VocabularyLoading ||
                vocabState is VocabularyInitial;

            return _Panel(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
              child: Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      label: l10n.folders,
                      value: '$folderCount',
                      icon: Icons.folder_rounded,
                      color: scheme.secondary,
                    ),
                  ),
                  divider,
                  Expanded(
                    child: _StatItem(
                      label: l10n.recentWords,
                      value: '$recentTermsCount',
                      icon: Icons.bookmark_rounded,
                      color: scheme.primary,
                    ),
                  ),
                  divider,
                  Expanded(
                    child: _StatItem(
                      label: l10n.cloudSynced,
                      value: (isLoading && syncedCount == 0)
                          ? '\u2026'
                          : '$syncedCount',
                      icon: Icons.cloud_done_rounded,
                      color: scheme.tertiary,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Recent Folders Section
// ---------------------------------------------------------------------------

class _RecentFoldersSection extends StatelessWidget {
  const new({required this.onFolderTap});

  final ValueChanged<Folder> onFolderTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final accents = [scheme.primary, scheme.secondary, scheme.tertiary];

    return BlocBuilder<FolderCubit, FolderState>(
      builder: (context, state) {
        final folders = state is FoldersLoaded ? state.folders : <FolderInfo>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _SectionTitle(l10n.folders),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go(AppRoutes.vocabulary),
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.primary,
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  child: Text(l10n.viewAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (folders.isEmpty)
              _EmptyNote(
                icon: Icons.folder_open_rounded,
                text: l10n.noFoldersYet,
              )
            else
              SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: folders.take(5).length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = folders[index];
                    return _FolderQuickCard(
                      info: item,
                      accent: accents[index % accents.length],
                      onTap: () => onFolderTap(item.folder),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FolderQuickCard extends StatelessWidget {
  const new({required this.info, required this.accent, required this.onTap});

  final FolderInfo info;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return SizedBox(
      width: 148,
      child: _Panel(
        radius: 20,
        tint: accent,
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.folder_rounded, color: accent, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.folder.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.termCount(info.termCount),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Recently Added Words Section
// ---------------------------------------------------------------------------

class _RecentWordsSection extends StatelessWidget {
  const new({
    required this.isLoading,
    required this.terms,
    required this.onTermTap,
  });

  final bool isLoading;
  final List<Term> terms;
  final ValueChanged<Term> onTermTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _SectionTitle(l10n.recentWords),
            const Spacer(),
            if (terms.isNotEmpty)
              Text(
                l10n.latestCount(terms.length),
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else if (terms.isEmpty)
          _EmptyNote(
            icon: Icons.bookmark_border_rounded,
            text: l10n.noSavedWordsYet,
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: terms.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final term = terms[index];
              final firstDefinition = term.termDefinitions.isNotEmpty
                  ? term.termDefinitions.first.definition
                  : '';

              return _Panel(
                radius: 16,
                onTap: () => onTermTap(term),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            term.termWord,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (firstDefinition.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              firstDefinition,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right_rounded, color: scheme.outline),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

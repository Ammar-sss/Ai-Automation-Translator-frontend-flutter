part of '../pages/home.dart';

// ---------------------------------------------------------------------------
// 1. Week Streak Banner
// ---------------------------------------------------------------------------

class _WeekStreakBanner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final today = DateTime.now();
    final monday = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    final days = List.generate(
      7,
      (index) => DateFormat.E(locale).format(monday.add(Duration(days: index))),
    );
    final todayIndex = today.weekday - 1;
    final streakService = context.read<PracticeStreakService>();

    return ListenableBuilder(
      listenable: streakService,
      builder: (context, _) {
        final practicedSet = streakService
            .getPracticedWeekdaysForCurrentWeekSync();
        final isPracticedToday = streakService.isPracticedTodaySync();
        final activeCount = practicedSet.length;

        final pillBg = scheme.tertiaryContainer;
        final pillTextColor = scheme.onTertiaryContainer;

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
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 20,
                          color: scheme.error,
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
                        isPracticedToday ? l10n.practiced : l10n.practice,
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

                  return Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday && !isPracticed
                          ? scheme.primary.withValues(alpha: 0.12)
                          : scheme.onSurface.withValues(alpha: 0.06),
                      border: isPracticed
                          ? Border.all(
                              color: const Color(0xFFFF5722),
                              width: 1.5,
                            )
                          : (isToday
                                ? Border.all(
                                    color: scheme.primary.withValues(
                                      alpha: 0.4,
                                    ),
                                    width: 1.5,
                                  )
                                : null),
                      boxShadow: isPracticed
                          ? [
                              BoxShadow(
                                color: const Color(0xFFFF5722)
                                    .withValues(alpha: 0.4),
                                blurRadius: 8,
                                spreadRadius: 0.5,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isPracticed
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 13,
                                    color: Color(0xFFFF5722),
                                  ),
                                  Text(
                                    days[index],
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Text(
                              days[index],
                              style: TextStyle(
                                fontSize: 13.5,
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

  final TermEntity? term;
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

    final firstDefinition = term!.definitions.isNotEmpty
        ? term!.definitions.first
        : '';
    final firstExample = term!.examples.isNotEmpty ? term!.examples.first : '';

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

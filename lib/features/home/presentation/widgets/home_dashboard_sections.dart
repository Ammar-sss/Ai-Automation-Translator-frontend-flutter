part of '../pages/home.dart';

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

  final ValueChanged<FolderEntity> onFolderTap;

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
  final List<TermEntity> terms;
  final ValueChanged<TermEntity> onTermTap;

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
              final firstDefinition = term.definitions.isNotEmpty
                  ? term.definitions.first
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

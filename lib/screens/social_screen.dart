import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/friend_profile.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/social_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';

/// Arkadaşlar ve haftalık liderlik tablosu — iki sekme: sıralama (varsayılan)
/// ve kendi arkadaşlık kodunu paylaşıp başkalarını kod ile ekleme.
class SocialScreen extends StatelessWidget {
  const SocialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final lang = ref.watch(languageProvider);
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: LtrAppBar(AppBar(
              title: Text(S.t(lang, 'friends')),
              bottom: TabBar(
                // AppBar'ın arka planı tema ne olursa olsun hep koyu lacivert
                // (bkz. AppBarTheme.backgroundColor: navy) olduğu için, sekme
                // renklerini de burada sabit tutuyoruz — aksi halde açık
                // temada varsayılan "onSurfaceVariant" rengi koyu çıkıyor ve
                // lacivert zeminde okunmuyor.
                labelColor: AppTheme.gold,
                unselectedLabelColor: Colors.white70,
                indicatorColor: AppTheme.gold,
                tabs: [
                  Tab(text: S.t(lang, 'leaderboardTab')),
                  Tab(text: S.t(lang, 'friendsTab')),
                ],
              ),
            )),
            body: const TabBarView(
              children: [_LeaderboardTab(), _FriendsTab()],
            ),
          ),
        );
      },
    );
  }
}

class _LeaderboardTab extends ConsumerStatefulWidget {
  const _LeaderboardTab();

  @override
  ConsumerState<_LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends ConsumerState<_LeaderboardTab> {
  @override
  void initState() {
    super.initState();
    // Push your own latest stats the moment this tab is opened, so your
    // own row reflects "right now" even if nothing else triggered a sync
    // recently.
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    await syncPublicProfileStats(ref);
    ref.read(leaderboardRefreshProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final myUid = ref.watch(currentUidProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: leaderboardAsync.when(
        data: (entries) {
          if (entries.length <= 1) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 60),
                Icon(Icons.groups_outlined, size: 56, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text(
                  S.t(lang, 'noFriendsYet'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: entries.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    S.t(lang, 'weeklyLeaderboardSubtitle'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                );
              }
              final entry = entries[i - 1];
              return _LeaderboardRow(
                rank: i,
                entry: entry,
                isYou: entry.uid == myUid,
                lang: lang,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => ListView(
          children: [
            const SizedBox(height: 80),
            Center(child: Text('$e', textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final int rank;
  final FriendProfile entry;
  final bool isYou;
  final AppLanguage lang;

  const _LeaderboardRow({
    required this.rank,
    required this.entry,
    required this.isYou,
    required this.lang,
  });

  Color? _medalColor() {
    switch (rank) {
      case 1:
        return AppTheme.gold;
      case 2:
        return const Color(0xFFBFC4CC);
      case 3:
        return const Color(0xFFCD8B5C);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final medal = _medalColor();
    final scheme = Theme.of(context).colorScheme;
    final name = (entry.displayName?.trim().isNotEmpty ?? false)
        ? entry.displayName!.trim()
        : S.t(lang, 'guest');

    return Container(
      decoration: BoxDecoration(
        color: isYou
            ? AppTheme.gold.withAlpha(28)
            : Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: isYou ? Border.all(color: AppTheme.gold, width: 1.2) : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: medal ?? Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 18,
            backgroundColor: isYou ? AppTheme.gold : AppTheme.navy,
            child: Text(
              name.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: isYou ? AppTheme.charcoalNavy : Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isYou ? S.t(lang, 'you') : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w600, color: scheme.onSurface),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.weekTotal}',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: scheme.onSurface),
              ),
              if (entry.currentStreak > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department, size: 12, color: Colors.deepOrange),
                    const SizedBox(width: 2),
                    Text(
                      '${entry.currentStreak}',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendsTab extends ConsumerStatefulWidget {
  const _FriendsTab();

  @override
  ConsumerState<_FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends ConsumerState<_FriendsTab> {
  final _codeCtrl = TextEditingController();
  FriendProfile? _preview;
  bool _searching = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(AppLanguage lang, String myUid) async {
    final code = _codeCtrl.text.trim();
    FocusScope.of(context).unfocus();
    if (code.isEmpty) return;
    if (code == myUid) {
      setState(() {
        _error = S.t(lang, 'invalidFriendCode');
        _preview = null;
      });
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
      _preview = null;
    });
    final profile = await ref.read(firestoreRepositoryProvider).findPublicProfile(code);
    if (!mounted) return;
    setState(() {
      _searching = false;
      if (profile == null) {
        _error = S.t(lang, 'friendNotFound');
      } else {
        _preview = profile;
      }
    });
  }

  Future<void> _confirmAdd(String myUid, AppLanguage lang) async {
    final friend = _preview;
    if (friend == null) return;
    await ref.read(firestoreRepositoryProvider).addFriend(myUid, friend.uid);
    ref.read(leaderboardRefreshProvider.notifier).state++;
    _codeCtrl.clear();
    if (!mounted) return;
    setState(() => _preview = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.t(lang, 'friendAdded'))),
    );
  }

  Future<void> _removeFriend(String myUid, FriendProfile friend, AppLanguage lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'removeFriend')),
        content: Text(S.t(lang, 'removeFriendConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.t(lang, 'removeFriend')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(firestoreRepositoryProvider).removeFriend(myUid, friend.uid);
      ref.read(leaderboardRefreshProvider.notifier).state++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final myUid = ref.watch(currentUidProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final scheme = Theme.of(context).colorScheme;

    if (myUid == null) return const SizedBox.shrink();

    final friends = (leaderboardAsync.asData?.value ?? const <FriendProfile>[])
        .where((p) => p.uid != myUid)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t(lang, 'yourFriendCode'),
                  style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface)),
              const SizedBox(height: 4),
              Text(
                S.t(lang, 'yourFriendCodeSubtitle'),
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        myUid,
                        style: TextStyle(
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      tooltip: S.t(lang, 'copyCode'),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: myUid));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(S.t(lang, 'codeCopied'))),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.ios_share, size: 20),
                      onPressed: () => Share.share(
                        S.t(lang, 'shareFriendCodeText', {'code': myUid}),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(S.t(lang, 'addFriendsTab'),
            style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _codeCtrl,
                decoration: InputDecoration(
                  hintText: S.t(lang, 'enterFriendCode'),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: (_) => _search(lang, myUid),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _searching ? null : () => _search(lang, myUid),
              child: _searching
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(S.t(lang, 'searchFriend')),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (_preview != null) ...[
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(
                (_preview!.displayName?.trim().isNotEmpty ?? false)
                    ? _preview!.displayName!.trim()
                    : S.t(lang, 'guest'),
                style: TextStyle(color: scheme.onSurface),
              ),
              trailing: FilledButton(
                onPressed: () => _confirmAdd(myUid, lang),
                child: Text(S.t(lang, 'addFriendAction')),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        if (friends.isNotEmpty) ...[
          Text(S.t(lang, 'friendsTab'),
              style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurface)),
          const SizedBox(height: 10),
          ...friends.map(
            (friend) => Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.navy,
                  child: Text(
                    ((friend.displayName?.trim().isNotEmpty ?? false)
                            ? friend.displayName!.trim()
                            : S.t(lang, 'guest'))
                        .substring(0, 1)
                        .toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  (friend.displayName?.trim().isNotEmpty ?? false)
                      ? friend.displayName!.trim()
                      : S.t(lang, 'guest'),
                  style: TextStyle(color: scheme.onSurface),
                ),
                subtitle: Text(
                  '${friend.weekTotal} • 🔥 ${friend.currentStreak}',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.person_remove_outlined, color: scheme.error),
                  onPressed: () => _removeFriend(myUid, friend, lang),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

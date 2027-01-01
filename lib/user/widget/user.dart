import 'package:dio/dio.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:e1547/traits/traits.dart';
import 'package:e1547/user/user.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('User');

class UserPage extends StatelessWidget {
  const UserPage({super.key, required this.user, this.summary});

  final User user;
  final UserSummary? summary;

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final UserStats? stats = user.stats;
    final PostParams uploads = PostParams(tags: 'user:${user.name}');
    final PostParams favorites = PostParams(tags: 'fav:${user.name}');
    void open(PostParams params) => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => PostsPage(params: params)));
    return UserHistoryConnector(
      user: user,
      child: FilterControllerProvider<PostFilter, Post>(
        create: (context) =>
            PostFilter(client, settings: context.read<Settings>()),
        keys: (_) => [client],
        child: Scaffold(
          drawer: const RouterDrawer(),
          body: LimitedWidthLayout(
            child: Builder(
              builder: (context) => CustomScrollView(
                controller: PrimaryScrollController.of(context),
                slivers: [
                  UserSliverAppBar(
                    user: user,
                    summary: summary,
                    scrollController: PrimaryScrollController.of(context),
                  ),
                  SliverPadding(
                    padding: defaultListPadding.add(
                      LimitedWidthLayout.of(context).padding,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SkeletonIgnore(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            UserInfo(user: user),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 8),
                                  UserPostRow(
                                    title: AppLocalizations.of(
                                      context,
                                    ).userUploads,
                                    count: stats?.postUploadCount,
                                    params: uploads,
                                    onAll: () => open(uploads),
                                  ),
                                  UserPostRow(
                                    title: AppLocalizations.of(
                                      context,
                                    ).userSectionFavorites,
                                    count: stats?.favoriteCount,
                                    params: favorites,
                                    onAll: () => open(favorites),
                                    hidden: AppLocalizations.of(
                                      context,
                                    ).userFavoritesPrivate(user.name),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UserPostRow extends StatelessWidget {
  const UserPostRow({
    super.key,
    required this.title,
    required this.count,
    required this.params,
    required this.onAll,
    this.hidden,
  });

  final String title;
  final int? count;
  final PostParams params;
  final VoidCallback onAll;
  final String? hidden;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    if (isSkeleton(context)) {
      return PostRowSection.loading(title: title, onAll: onAll);
    }
    final Client client = context.watch<Client>();
    return PagedQueryBuilder(
      query: client.posts.usePage(query: params.toQuery()),
      getItem: (id) => client.posts.useGet(id: id, vendored: true),
      builder: (context, state) => QueryFilter(
        state: state,
        builder: (context, state) {
          final List<Post>? posts = state.data?.pages.firstOrNull;
          if (posts == null) {
            if ((hidden, state.error) case (
              final String hidden,
              DioException(response: Response(statusCode: 403)),
            )) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RelationHeader(title: title),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        Icon(
                          Icons.lock,
                          size: 18,
                          color: dimTextColor(context),
                        ),
                        Expanded(
                          child: Text(
                            hidden,
                            style: TextStyle(color: dimTextColor(context)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                ],
              );
            }
            if (state.error != null) {
              // The section hides rather than shows its failure; the
              // query observer carries the error itself.
              _logger.debug('User section failed', {'section': title});
              return const SizedBox.shrink();
            }
            return PostRowSection.loading(title: title, onAll: onAll);
          }
          if (posts.isEmpty) return const SizedBox.shrink();
          return PostRowSection(
            title: title,
            count: count,
            onAll: onAll,
            children: [
              for (final Post post in posts)
                PostRowTile(
                  post: post,
                  onTap: () => pushPostGallery(
                    context,
                    params: params,
                    initialPostId: post.id,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class UserSliverAppBar extends StatelessWidget {
  const UserSliverAppBar({
    super.key,
    required this.user,
    this.summary,
    this.scrollController,
  });

  final User user;
  final UserSummary? summary;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final UserSummary header = summary ?? user;
    final bool known = header is! Ghost;
    return DefaultSliverAppBar(
      scrollController: scrollController,
      pinned: true,
      expandedHeight: 250,
      flexibleSpace: Builder(
        builder: (context) {
          FlexibleSpaceBarSettings settings = context
              .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
          double extension =
              (settings.currentExtent - settings.minExtent) /
              settings.maxExtent;
          double? leadingWidth = context
              .findAncestorWidgetOfExactType<SliverAppBar>()
              ?.leadingWidth;
          return FlexibleSpaceBar(
            titlePadding: leadingWidth != null
                ? EdgeInsets.only(left: leadingWidth + 8, bottom: 16)
                : null,
            collapseMode: CollapseMode.pin,
            title: Opacity(
              opacity: 1 - (extension * 6).clamp(0, 1),
              child: Skeleton.keep(keep: known, child: Text(header.name)),
            ),
            background: SafeArea(
              bottom: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 100,
                    width: 100,
                    child: Skeleton.keep(
                      keep: known,
                      child: UserAvatar(
                        id: header.avatarId,
                        userId: header.id,
                        hasCroppedAvatar: header.hasCroppedAvatar,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Skeleton.keep(
                      keep: known,
                      child: Text(
                        header.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [_UserProfileActions(user: user)],
    );
  }
}

class _UserProfileActions extends StatelessWidget {
  const _UserProfileActions({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    ValueNotifier<Traits> traits = context.watch<Client>().traits;
    String userTag = 'user:${user.id}';
    bool blocked = traits.value.denylist.contains(userTag);
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<VoidCallback>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) => value(),
      itemBuilder: (context) => [
        PopupMenuTile(
          title: l10n.menuBrowse,
          icon: Icons.open_in_browser,
          value: () async => launch(context.read<Client>().withHost(user.link)),
        ),
        PopupMenuTile(
          title: l10n.menuReport,
          icon: Icons.report,
          value: () => guardWithLogin(
            context: context,
            callback: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => UserReportScreen(user: user),
                ),
              );
            },
            error: l10n.loginRequiredReportUser,
          ),
        ),
        PopupMenuTile(
          title: blocked ? l10n.actionUnblock : l10n.actionBlock,
          icon: blocked ? Icons.check : Icons.block,
          value: () {
            if (blocked) {
              traits.value = traits.value.copyWith(
                denylist: traits.value.denylist.toList()..remove(userTag),
              );
            } else {
              traits.value = traits.value.copyWith(
                denylist: traits.value.denylist.toList()..add(userTag),
              );
            }
          },
        ),
      ],
    );
  }
}

class UserInfo extends StatelessWidget {
  const UserInfo({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget info(
      IconData icon,
      String title,
      Object? value, {
      VoidCallback? onLongPress,
    }) {
      if (value == null) return const SizedBox();
      return UserInfoTile(
        icon: icon,
        title: title,
        value: value.toString(),
        onLongPress: onLongPress,
      );
    }

    return Expandables(
      expanded: true,
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user.about?.bio case final bio? when bio.isNotEmpty)
              Card(
                child: ExpandablePanel(
                  controller: Expandables.of(context, 'about'),
                  header: Builder(
                    builder: (context) => ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(
                        AppLocalizations.of(context).userSectionAbout,
                      ),
                    ),
                  ),
                  collapsed: const SizedBox.shrink(),
                  expanded: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: DTextFold(text: bio),
                  ),
                ),
              ),
            if (user.about?.comission case final comission?
                when comission.isNotEmpty)
              Card(
                child: ExpandablePanel(
                  controller: Expandables.of(context, 'comission'),
                  header: Builder(
                    builder: (context) => ListTile(
                      leading: const Icon(Icons.attach_money),
                      title: Text(AppLocalizations.of(context).userComission),
                    ),
                  ),
                  collapsed: const SizedBox.shrink(),
                  expanded: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: DTextFold(text: comission),
                  ),
                ),
              ),
            Card(
              child: ExpandablePanel(
                controller: Expandables.of(context, 'info', expanded: false),
                header: Builder(
                  builder: (context) => ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(AppLocalizations.of(context).userSectionInfo),
                  ),
                ),
                collapsed: const SizedBox.shrink(),
                expanded: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      info(
                        Icons.tag,
                        l10n.userId,
                        user.id.toString(),
                        onLongPress: () {
                          Share.clipboard(
                            context,
                            user.id.toString(),
                            message: l10n.userCopiedId(user.id),
                          );
                        },
                      ),
                      if (user.stats case final stats?) ...[
                        info(
                          Icons.calendar_today,
                          l10n.userJoined,
                          stats.createdAt != null
                              ? DateFormatting.named(stats.createdAt!)
                              : null,
                        ),
                        info(
                          Icons.shield,
                          l10n.userRank,
                          stats.levelString?.toLowerCase(),
                        ),
                        info(
                          Icons.upload,
                          l10n.userPosts,
                          stats.postUploadCount,
                        ),
                        info(Icons.edit, l10n.userEdits, stats.postUpdateCount),
                        info(
                          Icons.favorite,
                          l10n.userFavorites,
                          stats.favoriteCount,
                        ),
                        info(
                          Icons.comment,
                          l10n.userComments,
                          stats.commentCount,
                        ),
                        info(Icons.forum, l10n.userForum, stats.forumPostCount),
                        if (stats.poolUpdateCount case final count?
                            when count != 0)
                          info(Icons.collections, l10n.userPoolEdits, count),
                        if (stats.artistUpdateCount case final count?
                            when count != 0)
                          info(Icons.brush, l10n.userArtistEdits, count),
                        if (stats.wikiUpdateCount case final count?
                            when count != 0)
                          info(Icons.menu_book, l10n.userWikiEdits, count),
                        if (stats.noteUpdateCount case final count?
                            when count != 0)
                          info(Icons.sticky_note_2, l10n.userNoteEdits, count),
                        info(
                          Icons.trending_up,
                          l10n.userUploadKarma,
                          stats.uploadKarma,
                        ),
                        info(
                          Icons.hourglass_empty,
                          l10n.userUploadSlots,
                          stats.canUploadFree ? null : stats.uploadSlots,
                        ),
                        if ((
                              stats.positiveFeedbackCount ?? 0,
                              stats.neutralFeedbackCount ?? 0,
                              stats.negativeFeedbackCount ?? 0,
                            )
                            case (final positive, final neutral, final negative)
                            when positive + neutral + negative > 0)
                          info(
                            Icons.thumbs_up_down,
                            l10n.userFeedback,
                            '$positive positive, $neutral neutral, '
                            '$negative negative',
                          ),
                        if ([
                              if (stats.canApprovePosts) 'approve posts',
                              if (stats.canUploadFree) 'unrestricted uploads',
                            ]
                            case final permissions when permissions.isNotEmpty)
                          info(
                            Icons.verified_user,
                            l10n.userPermissions,
                            permissions.join(', '),
                          ),
                        if ([
                              if (stats.isBanned) 'banned',
                              if (!stats.isVerified) 'unactivated',
                            ]
                            case final status when status.isNotEmpty)
                          info(Icons.gavel, l10n.userStatus, status.join(', ')),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UserInfoTile extends StatelessWidget {
  const UserInfoTile({
    super.key,
    required this.value,
    required this.title,
    required this.icon,
    this.onLongPress,
  });

  final String value;
  final String title;
  final IconData icon;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: Theme.of(context).textTheme.bodySmall!.color,
    );
    final valueStyle = Theme.of(context).textTheme.titleMedium;

    return InkWell(
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: titleStyle),
                  Text(value, style: valueStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

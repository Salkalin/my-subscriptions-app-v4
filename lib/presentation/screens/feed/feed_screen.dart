import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/app_widgets.dart';
import '../../providers/app_state_scope.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int _selectedCategoryIndex = 0;
  final Set<String> _likedPostIds = <String>{};
  final List<_FeedPost> _posts = _initialFeedPosts();
  final Map<String, TextEditingController> _commentControllers = {};
  String? _expandedCommentsPostId;

  static const List<String> _categories = [
    'Рекомендации',
    'Новости',
    'Обновления',
    'Советы',
  ];

  @override
  void dispose() {
    for (final controller in _commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final app = AppStateScope.of(context);
    final canPublish = app.tariffPlan == 'business';
    final visiblePosts = _filteredPosts;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          'Лента',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: canPublish ? _showCreatePostSheet : _showBusinessRequiredDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Новый пост'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _FeedRoleCard(
            plan: app.tariffPlan,
            canPublish: canPublish,
            onChangePlan: _showPlanSheet,
          ),
          const SizedBox(height: 14),
          _FeedCategoryTabs(
            categories: _categories,
            selectedIndex: _selectedCategoryIndex,
            onSelected: (index) {
              setState(() => _selectedCategoryIndex = index);
            },
          ),
          const SizedBox(height: 14),
          if (visiblePosts.isEmpty)
            const _EmptyFeedCard()
          else
            for (final post in visiblePosts) ...[
              _FeedPostCard(
                post: post,
                isLiked: _likedPostIds.contains(post.id),
                commentsExpanded: _expandedCommentsPostId == post.id,
                commentController: _commentControllerFor(post.id),
                onLike: () => _toggleLike(post),
                onComment: () => _toggleComments(post),
                onSendComment: () => _sendInlineComment(post),
                onShare: () => _sharePost(post),
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }

  List<_FeedPost> get _filteredPosts {
    final category = _categories[_selectedCategoryIndex];
    if (category == 'Рекомендации') return List<_FeedPost>.from(_posts);
    return _posts.where((post) => post.category == category).toList();
  }

  void _toggleLike(_FeedPost post) {
    setState(() {
      if (_likedPostIds.contains(post.id)) {
        _likedPostIds.remove(post.id);
        post.likes = post.likes > 0 ? post.likes - 1 : 0;
      } else {
        _likedPostIds.add(post.id);
        post.likes += 1;
      }
    });
  }

  Future<void> _sharePost(_FeedPost post) async {
    setState(() => post.reposts += 1);
    final text = '${post.title}\n\n${post.body}\n\nПоделиться из приложения “Мои подписки”.';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _showSnack('Пост скопирован для репоста');
  }


  TextEditingController _commentControllerFor(String postId) {
    return _commentControllers.putIfAbsent(
      postId,
      () => TextEditingController(),
    );
  }

  void _toggleComments(_FeedPost post) {
    setState(() {
      if (_expandedCommentsPostId == post.id) {
        _expandedCommentsPostId = null;
      } else {
        _expandedCommentsPostId = post.id;
        post.views += 1;
      }
    });
  }

  void _sendInlineComment(_FeedPost post) {
    final controller = _commentControllerFor(post.id);
    final normalized = controller.text.trim();
    if (normalized.isEmpty) return;

    setState(() {
      post.comments.insert(
        0,
        _FeedComment(
          author: 'Вы',
          text: normalized,
          createdAt: DateTime.now(),
        ),
      );
    });

    controller.clear();
  }

  Future<void> _showCommentSheet(_FeedPost post) async {
    setState(() => post.views += 1);

    final comment = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CommentSheet(post: post),
    );

    final normalized = comment?.trim();
    if (normalized == null || normalized.isEmpty) return;

    setState(() {
      post.comments.insert(
        0,
        _FeedComment(
          author: 'Вы',
          text: normalized,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> _showCreatePostSheet() async {
    final draft = await showModalBottomSheet<_CreatePostResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _CreatePostSheet(categories: _categories),
    );

    if (draft == null) return;

    setState(() {
      _posts.insert(
        0,
        _FeedPost(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          author: 'Вы',
          role: 'Бизнес',
          category: draft.category,
          title: draft.title,
          body: draft.body,
          createdAt: DateTime.now(),
          likes: 0,
          comments: [],
          reposts: 0,
          views: 1,
          accent: Theme.of(context).colorScheme.primary,
        ),
      );
      _selectedCategoryIndex = 0;
    });

    _showSnack('Пост опубликован');
  }

  void _showBusinessRequiredDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Публикация недоступна'),
          content: const Text(
            'Создавать посты в ленте могут команда проекта и пользователи тарифа Business. Читать, лайкать, комментировать и делать репосты могут все пользователи.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'OK',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showPlanSheet() async {
    final app = AppStateScope.of(context, listen: false);
    final selectedPlan = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PlanSheet(currentPlan: app.tariffPlan),
    );

    if (selectedPlan == null || selectedPlan == app.tariffPlan) return;
    await app.updateTariffPlan(selectedPlan);
    if (!mounted) return;
    _showSnack('Тариф изменён: ${_planTitle(selectedPlan)}');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
  }
}

class _FeedRoleCard extends StatelessWidget {
  const _FeedRoleCard({
    required this.plan,
    required this.canPublish,
    required this.onChangePlan,
  });

  final String plan;
  final bool canPublish;
  final VoidCallback onChangePlan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onChangePlan,
      behavior: HitTestBehavior.opaque,
      child: AppCard(
        borderRadius: 26,
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        showShadow: false,
        child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              canPublish ? Icons.workspace_premium_rounded : Icons.visibility_rounded,
              color: colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Роль: ${_planTitle(plan)}${canPublish ? ' — можно публиковать' : ' — чтение и реакции'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  canPublish
                      ? 'Можно создавать посты, читать, лайкать и комментировать.'
                      : 'Создание постов доступно на тарифе Business.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.56),
                    fontSize: 12.5,
                    height: 1.18,
                  ),
                ),
              ],
            ),
          ),
            TextButton(
              onPressed: onChangePlan,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Сменить'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedCategoryTabs extends StatelessWidget {
  const _FeedCategoryTabs({
    required this.categories,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < categories.length; index++) ...[
            _FeedChip(
              text: categories[index],
              selected: selectedIndex == index,
              onTap: () => onSelected(index),
            ),
            if (index != categories.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _FeedChip extends StatelessWidget {
  const _FeedChip({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colorScheme.onSurface : colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colorScheme.onSurface
                : colorScheme.onSurface.withValues(alpha: 0.10),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? theme.scaffoldBackgroundColor : colorScheme.onSurface,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
    );
  }
}

class _FeedPostCard extends StatelessWidget {
  const _FeedPostCard({
    required this.post,
    required this.isLiked,
    required this.commentsExpanded,
    required this.commentController,
    required this.onLike,
    required this.onComment,
    required this.onSendComment,
    required this.onShare,
  });

  final _FeedPost post;
  final bool isLiked;
  final bool commentsExpanded;
  final TextEditingController commentController;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onSendComment;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppCard(
      borderRadius: 28,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                _FeedAvatar(text: post.author, color: post.accent),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: post.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              post.role,
                              style: TextStyle(
                                color: post.accent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${post.category} • ${_relativeTime(post.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.48),
                          fontSize: 12.3,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 17,
                      color: colorScheme.onSurface.withValues(alpha: 0.42),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _compactNumber(post.views),
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.50),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Text(
              post.title,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 19,
                height: 1.08,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.32,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              post.body,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.68),
                fontSize: 14.3,
                height: 1.32,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (post.highlight != null) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _FeedHighlight(text: post.highlight!, color: post.accent),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: _FeedActionButton(
                    icon: isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    label: _compactNumber(post.likes),
                    selected: isLiked,
                    onTap: onLike,
                  ),
                ),
                Expanded(
                  child: _FeedActionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: _compactNumber(post.comments.length),
                    onTap: onComment,
                  ),
                ),
                Expanded(
                  child: _FeedActionButton(
                    icon: Icons.ios_share_rounded,
                    label: _compactNumber(post.reposts),
                    onTap: onShare,
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
            firstCurve: Curves.easeOutCubic,
            secondCurve: Curves.easeOutCubic,
            crossFadeState: commentsExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: _InlineCommentsSection(
              comments: post.comments,
              controller: commentController,
              onSend: onSendComment,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedAvatar extends StatelessWidget {
  const _FeedAvatar({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final letter = text.trim().isEmpty ? '?' : text.trim().characters.first.toUpperCase();

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _FeedHighlight extends StatelessWidget {
  const _FeedHighlight({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 13.5,
          height: 1.25,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FeedActionButton extends StatelessWidget {
  const _FeedActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final color = selected ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.58);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _InlineCommentsSection extends StatelessWidget {
  const _InlineCommentsSection({
    required this.comments,
    required this.controller,
    required this.onSend,
  });

  final List<_FeedComment> comments;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(
            height: 1,
            color: colorScheme.onSurface.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 14),
          if (comments.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Комментариев пока нет',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.48),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            ...comments.map(
              (comment) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        comment.author.trim().isEmpty
                            ? '?'
                            : comment.author.trim().characters.first.toUpperCase(),
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: colorScheme.onSurface.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              comment.author,
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              comment.text,
                              style: TextStyle(
                                color: colorScheme.onSurface.withValues(alpha: 0.70),
                                fontSize: 13.5,
                                height: 1.25,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: 'Написать комментарий...',
                    filled: true,
                    fillColor: colorScheme.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: colorScheme.onSurface.withValues(alpha: 0.10),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: colorScheme.onSurface.withValues(alpha: 0.10),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: colorScheme.primary.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onSend,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.post});

  final _FeedPost post;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Комментарии',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 22,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.32,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: widget.post.comments.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 34),
                          child: Text(
                            'Комментариев пока нет',
                            style: TextStyle(
                              color: colorScheme.onSurface.withValues(alpha: 0.48),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: widget.post.comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final comment = widget.post.comments[index];
                          return _CommentTile(comment: comment);
                        },
                      ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: 'Написать комментарий',
                        filled: true,
                        fillColor: colorScheme.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(_controller.text),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Icon(Icons.send_rounded, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final _FeedComment comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FeedAvatar(text: comment.author, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.author,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.70),
                    fontSize: 13.3,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _relativeTime(comment.createdAt),
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.42),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatePostSheet extends StatefulWidget {
  const _CreatePostSheet({required this.categories});

  final List<String> categories;

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late String _category;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _bodyController = TextEditingController();
    _category = widget.categories.firstWhere((item) => item != 'Рекомендации');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Новый пост',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 22,
                          height: 1.08,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.32,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Отмена',
                        style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.62)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in widget.categories.where((item) => item != 'Рекомендации'))
                      _FeedChip(
                        text: category,
                        selected: _category == category,
                        onTap: () => setState(() => _category = category),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _FeedTextField(
                  controller: _titleController,
                  hintText: 'Заголовок',
                  maxLines: 1,
                ),
                const SizedBox(height: 10),
                _FeedTextField(
                  controller: _bodyController,
                  hintText: 'Текст публикации',
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _publish,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text(
                      'Опубликовать',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _publish() {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.length < 3 || body.length < 8) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Заполните заголовок и текст поста'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      return;
    }

    Navigator.of(context).pop(
      _CreatePostResult(
        category: _category,
        title: title,
        body: body,
      ),
    );
  }
}

class _FeedTextField extends StatelessWidget {
  const _FeedTextField({
    required this.controller,
    required this.hintText,
    required this.maxLines,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _PlanSheet extends StatelessWidget {
  const _PlanSheet({required this.currentPlan});

  final String currentPlan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final plans = const [
      _PlanOption(id: 'basic', title: 'Базовый', subtitle: 'Можно читать, лайкать, комментировать и делать репосты'),
      _PlanOption(id: 'pro', title: 'PRO или Premium', subtitle: 'Все реакции доступны, публикация закрыта'),
      _PlanOption(id: 'business', title: 'Бизнес', subtitle: 'Можно публиковать посты в ленте'),
    ];

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Выберите роль',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.32,
              ),
            ),
            const SizedBox(height: 12),
            for (final plan in plans) ...[
              _PlanTile(
                option: plan,
                selected: _isPlanOptionSelected(currentPlan, plan.id),
                onTap: () => Navigator.of(context).pop(plan.id),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.option, required this.selected, required this.onTap});

  final _PlanOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.08),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.42),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    option.subtitle,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.52),
                      fontSize: 12.5,
                      height: 1.18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFeedCard extends StatelessWidget {
  const _EmptyFeedCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      borderRadius: 26,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      child: Column(
        children: [
          Icon(
            Icons.dynamic_feed_outlined,
            color: colorScheme.onSurface.withValues(alpha: 0.34),
            size: 34,
          ),
          const SizedBox(height: 12),
          Text(
            'Постов пока нет',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'В этой категории пока нет публикаций.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.52),
              fontSize: 13.5,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedPost {
  _FeedPost({
    required this.id,
    required this.author,
    required this.role,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.likes,
    required this.comments,
    required this.reposts,
    required this.views,
    required this.accent,
    this.highlight,
  });

  final String id;
  final String author;
  final String role;
  final String category;
  final String title;
  final String body;
  final DateTime createdAt;
  final Color accent;
  final String? highlight;
  int likes;
  int reposts;
  int views;
  final List<_FeedComment> comments;
}

class _FeedComment {
  const _FeedComment({
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String author;
  final String text;
  final DateTime createdAt;
}

class _CreatePostResult {
  const _CreatePostResult({
    required this.category,
    required this.title,
    required this.body,
  });

  final String category;
  final String title;
  final String body;
}

class _PlanOption {
  const _PlanOption({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String title;
  final String subtitle;
}

List<_FeedPost> _initialFeedPosts() {
  final now = DateTime.now();
  return [
    _FeedPost(
      id: 'project_update_1',
      author: 'Команда проекта',
      role: 'Admin',
      category: 'Обновления',
      title: 'Лента появилась в приложении',
      body: 'Теперь внутри приложения можно читать новости проекта, следить за обновлениями и обсуждать новые функции в комментариях.',
      highlight: 'На первом этапе публикации добавляет команда проекта. Пользователи могут ставить лайки, комментировать и делиться постами.',
      createdAt: now.subtract(const Duration(minutes: 24)),
      likes: 128,
      reposts: 14,
      views: 1820,
      accent: const Color(0xFF111111),
      comments: [
        _FeedComment(
          author: 'Алина',
          text: 'Очень ждали такой раздел 🙌',
          createdAt: now.subtract(const Duration(minutes: 9)),
        ),
      ],
    ),
    _FeedPost(
      id: 'news_rewards_1',
      author: 'Мои подписки',
      role: 'Project',
      category: 'Новости',
      title: 'Награды и баллы стали понятнее',
      body: 'После покупки награды код активации теперь показывается на экране и копируется в буфер обмена.',
      createdAt: now.subtract(const Duration(hours: 2)),
      likes: 86,
      reposts: 9,
      views: 960,
      accent: const Color(0xFF6D5DF6),
      comments: [
        _FeedComment(
          author: 'Илья',
          text: 'Теперь понятно, куда делся код после покупки.',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 18)),
        ),
        _FeedComment(
          author: 'Мария',
          text: 'Классно, что сделали историю баллов.',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 44)),
        ),
      ],
    ),
    _FeedPost(
      id: 'tips_subscriptions_1',
      author: 'Команда проекта',
      role: 'Admin',
      category: 'Советы',
      title: 'Проверьте архив подписок',
      body: 'Отменённые подписки помогают считать экономию и прогресс челленджа. Если архив пустой, челлендж начинается с 0 ₽.',
      createdAt: now.subtract(const Duration(hours: 6)),
      likes: 54,
      reposts: 4,
      views: 710,
      accent: const Color(0xFF00A86B),
      comments: [],
    ),
    _FeedPost(
      id: 'future_ads_1',
      author: 'Команда проекта',
      role: 'Admin',
      category: 'Новости',
      title: 'Лента станет площадкой для анонсов',
      body: 'В будущем здесь появятся рекламные и партнёрские публикации от сервисов. Публикация контента будет доступна по тарифу Business.',
      createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      likes: 41,
      reposts: 5,
      views: 640,
      accent: const Color(0xFFFF8A00),
      comments: [],
    ),
  ];
}

bool _isPlanOptionSelected(String currentPlan, String optionId) {
  if (optionId == 'pro') {
    return currentPlan == 'pro' || currentPlan == 'premium';
  }
  return currentPlan == optionId;
}

String _planTitle(String plan) {
  switch (plan) {
    case 'pro':
    case 'premium':
      return 'PRO или Premium';
    case 'business':
      return 'Бизнес';
    case 'basic':
    default:
      return 'Базовый';
  }
}

String _relativeTime(DateTime dateTime) {
  final difference = DateTime.now().difference(dateTime);
  if (difference.inMinutes < 1) return 'только что';
  if (difference.inMinutes < 60) return '${difference.inMinutes} мин назад';
  if (difference.inHours < 24) return '${difference.inHours} ч назад';
  if (difference.inDays == 1) return 'вчера';
  return '${difference.inDays} дн назад';
}

String _compactNumber(int value) {
  if (value >= 1000000) {
    final number = value / 1000000;
    return '${number.toStringAsFixed(number >= 10 ? 0 : 1)}M';
  }
  if (value >= 1000) {
    final number = value / 1000;
    return '${number.toStringAsFixed(number >= 10 ? 0 : 1)}K';
  }
  return value.toString();
}

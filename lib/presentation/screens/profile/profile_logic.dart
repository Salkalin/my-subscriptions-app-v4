part of 'profile_screen.dart';

class _ProfileStats {
  const _ProfileStats({
    required this.points,
    required this.xp,
    required this.level,
    required this.nextLevel,
    required this.xpToNextLevel,
    required this.levelProgress,
    required this.completedAchievements,
    required this.totalAchievements,
    required this.friendsCount,
    required this.followersCount,
    required this.profileCompletion,
  });

  final int points;
  final int xp;
  final int level;
  final int nextLevel;
  final int xpToNextLevel;
  final double levelProgress;
  final int completedAchievements;
  final int totalAchievements;
  final int friendsCount;
  final int followersCount;
  final int profileCompletion;

  String get levelTitle => '${_profileLevelName(level)} $level-го уровня';
  String get nextLevelTitle => _profileLevelName(nextLevel);
}


class _RewardShopItem {
  const _RewardShopItem({
    required this.id,
    required this.title,
    required this.pointsCost,
    required this.icon,
    required this.gradientColors,
  });

  final String id;
  final String title;
  final int pointsCost;
  final IconData icon;
  final List<Color> gradientColors;

  String get priceText => '${_formatProfileNumber(pointsCost)} баллов';

  String activationText(String userCode) {
    return [
      'Награда SubHub',
      'Награда: $title',
      'Стоимость: $priceText',
      'Код пользователя: $userCode',
    ].join('\n');
  }
}

List<_RewardShopItem> _buildRewardShopItems() {
  return const [
    _RewardShopItem(
      id: 'discount_10',
      title: 'Скидка 10% на любую подписку',
      pointsCost: 500,
      icon: Icons.percent_rounded,
      gradientColors: [
        Color(0xFFFF6339),
        Color(0xFFFF8A5C),
      ],
    ),
    _RewardShopItem(
      id: 'spotify_month',
      title: '1 месяц Spotify бесплатно',
      pointsCost: 1200,
      icon: Icons.music_note_rounded,
      gradientColors: [
        Color(0xFF11C99A),
        Color(0xFF01856D),
      ],
    ),
    _RewardShopItem(
      id: 'subhub_premium_month',
      title: 'Премиум SubHub на месяц',
      pointsCost: 2000,
      icon: Icons.workspace_premium_rounded,
      gradientColors: [
        Color(0xFF9157FF),
        Color(0xFF6D2FE8),
      ],
    ),
  ];
}

Future<void> _handleRewardPurchase(
  BuildContext context, {
  required _RewardShopItem reward,
  required _ProfileStats stats,
  required AppController app,
}) async {
  if (stats.points < reward.pointsCost) {
    final missing = reward.pointsCost - stats.points;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Недостаточно баллов. Нужно ещё ${_formatProfileNumber(missing)}.',
        ),
      ),
    );
    return;
  }

  final activationCode = _buildRewardActivationCode(
    app: app,
    reward: reward,
  );

  final result = await app.purchaseProfileReward(
    rewardId: reward.id,
    title: reward.title,
    pointsCost: reward.pointsCost,
    availablePoints: stats.points,
    activationCode: activationCode,
  );

  if (!context.mounted) return;

  if (!result.success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Недостаточно баллов. Нужно ещё ${_formatProfileNumber(result.missingPoints)}.',
        ),
      ),
    );
    return;
  }

  final purchasedReward = result.reward;
  if (purchasedReward == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Не удалось купить награду.')),
    );
    return;
  }

  final activationText = reward.activationText(purchasedReward.activationCode);
  await Clipboard.setData(ClipboardData(text: activationText));

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Награда куплена'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Награда: ${reward.title}'),
          const SizedBox(height: 10),
          const Text('Код активации:'),
          const SizedBox(height: 6),
          SelectableText(
            purchasedReward.activationCode,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          const Text('Код уже скопирован в буфер обмена. Его можно отправить или сохранить.'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Готово'),
        ),
      ],
    ),
  );
}

String _buildRewardActivationCode({
  required AppController app,
  required _RewardShopItem reward,
}) {
  final source = [
    _buildReferralCode(app),
    reward.id,
    app.purchasedRewardCount(reward.id).toString(),
    DateTime.now().microsecondsSinceEpoch.toString(),
  ].join('|');

  var hash = 0;
  for (final codeUnit in source.codeUnits) {
    hash = (hash * 33 + codeUnit) & 0x7fffffff;
  }

  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final buffer = StringBuffer('RWD-');
  var value = hash == 0 ? 9173 : hash;

  for (var i = 0; i < 8; i++) {
    if (i == 4) buffer.write('-');
    buffer.write(alphabet[value % alphabet.length]);
    value ~/= alphabet.length;
    if (value == 0) value = hash + i * 19 + 41;
  }

  return buffer.toString();
}

class _ReferralProgramStats {
  const _ReferralProgramStats({
    required this.code,
    required this.invitedCount,
    required this.paidCount,
    required this.bonusPoints,
    required this.inviteText,
  });

  final String code;
  final int invitedCount;
  final int paidCount;
  final int bonusPoints;
  final String inviteText;
}


class _GiftOrderDraft {
  const _GiftOrderDraft({
    required this.serviceTitle,
    required this.recipientTitle,
    required this.termTitle,
    required this.months,
    required this.baseTotal,
    required this.discountPercent,
    required this.total,
    required this.bonusPoints,
    required this.message,
  });

  final String serviceTitle;
  final String recipientTitle;
  final String termTitle;
  final int months;
  final int baseTotal;
  final int discountPercent;
  final int total;
  final int bonusPoints;
  final String message;

  String get totalText => '${_formatProfileNumber(total)} ₽';

  String get shareText {
    final buffer = StringBuffer()
      ..writeln('Подарочная подписка')
      ..writeln('Сервис: $serviceTitle')
      ..writeln('Получатель: $recipientTitle')
      ..writeln('Срок: $termTitle')
      ..writeln('Итого: $totalText');

    if (message.trim().isNotEmpty) {
      buffer.writeln('Сообщение: ${message.trim()}');
    }

    return buffer.toString().trim();
  }
}

_GiftOrderDraft _buildGiftOrderDraft({
  required _GiftServiceData? service,
  required _GiftTermData term,
  required String recipientTitle,
  required String message,
}) {
  if (service == null) {
    return _GiftOrderDraft(
      serviceTitle: '—',
      recipientTitle: recipientTitle,
      termTitle: term.title,
      months: 0,
      baseTotal: 0,
      discountPercent: 0,
      total: 0,
      bonusPoints: 0,
      message: message,
    );
  }

  final months = _giftTermMonths(term.title);
  final discount = _giftTermDiscountPercent(term.discount);
  final baseTotal = service.price * months;
  final total = (baseTotal * (100 - discount) / 100).round();

  return _GiftOrderDraft(
    serviceTitle: service.title,
    recipientTitle: recipientTitle,
    termTitle: term.title,
    months: months,
    baseTotal: baseTotal,
    discountPercent: discount,
    total: total,
    bonusPoints: 50,
    message: message,
  );
}

int _giftTermMonths(String title) {
  if (title.contains('год')) return 12;
  if (title.contains('3')) return 3;
  return 1;
}

int _giftTermDiscountPercent(String? discount) {
  if (discount == null) return 0;
  final digits = RegExp(r'\d+').firstMatch(discount)?.group(0);
  return int.tryParse(digits ?? '') ?? 0;
}

bool _isValidGiftEmail(String value) {
  final email = value.trim();
  if (email.isEmpty) return false;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
}

_ReferralProgramStats _buildReferralProgramStats(AppController app) {
  final code = _buildReferralCode(app);
  final paidCount = (app.activeSubscriptions.length ~/ 2).clamp(0, 99);
  final invitedCount = (paidCount + app.archivedSubscriptions.length + 2).clamp(paidCount, 99);
  final bonusPoints = paidCount * 100 + invitedCount * 50;

  return _ReferralProgramStats(
    code: code,
    invitedCount: invitedCount,
    paidCount: paidCount,
    bonusPoints: bonusPoints,
    inviteText: 'Присоединяйся к SubHub и следи за подписками. Мой код: $code',
  );
}

String _buildReferralCode(AppController app) {
  final source = [
    app.profileEmail,
    app.phone,
    app.displayName,
  ].whereType<String>().map((value) => value.trim()).firstWhere(
        (value) => value.isNotEmpty,
        orElse: () => '',
      );

  if (source.isEmpty) return 'SUBHUB-7QX3';

  var hash = 0;
  for (final codeUnit in source.codeUnits) {
    hash = (hash * 31 + codeUnit) & 0x7fffffff;
  }

  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final buffer = StringBuffer('SUBHUB-');
  var value = hash == 0 ? 7343 : hash;

  for (var i = 0; i < 4; i++) {
    buffer.write(alphabet[value % alphabet.length]);
    value ~/= alphabet.length;
    if (value == 0) value = hash + i + 17;
  }

  return buffer.toString();
}

_ProfileStats _buildProfileStats(AppController app) {
  final completion = _profileCompletionPercent(app);
  final achievementItems = _buildProfileAchievementGridItems(app);
  final completedAchievements = achievementItems
      .where((item) => item.isReceived)
      .length;

  final baseXp = 900 +
      app.activeSubscriptions.length * 180 +
      app.archivedSubscriptions.length * 120 +
      app.sortedTransactions.length * 35 +
      app.sortedAppNotifications.length * 10 +
      app.purchasedRewards.length * 80 +
      _profileFriendsCount(app) * 70 +
      completion * 4;

  final level = (baseXp ~/ 700) + 1;
  final currentLevelStart = (level - 1) * 700;
  final nextLevelStart = level * 700;
  final currentLevelXp = baseXp - currentLevelStart;
  final xpToNext = (nextLevelStart - baseXp).clamp(0, 700);
  final progress = (currentLevelXp / 700).clamp(0.0, 1.0);

  final earnedPoints = 400 +
      app.activeSubscriptions.length * 220 +
      app.archivedSubscriptions.length * 150 +
      app.purchasedRewards.length * 50 +
      completedAchievements * 250 +
      completion * 3;
  final points = (earnedPoints - app.profileRewardSpentPoints).clamp(0, 999999).toInt();

  return _ProfileStats(
    points: points,
    xp: baseXp,
    level: level,
    nextLevel: level + 1,
    xpToNextLevel: xpToNext,
    levelProgress: progress,
    completedAchievements: completedAchievements,
    totalAchievements: achievementItems.length,
    friendsCount: _profileFriendsCount(app),
    followersCount: _profileFollowersCount(app),
    profileCompletion: completion,
  );
}

int _profileCompletionPercent(AppController app) {
  var completed = 0;

  if (app.displayName?.trim().isNotEmpty == true) completed++;
  if (app.profileEmail?.trim().isNotEmpty == true) completed++;
  if (app.phone?.trim().isNotEmpty == true) completed++;
  if (app.profileBirthDateValue != null) completed++;

  return completed * 25;
}


int _profileFriendsCount(AppController app) =>
    _visibleProfileFriends(app)
        .where((item) => item.relation == _FriendRelation.friend)
        .length;

int _profileFollowersCount(AppController app) =>
    _visibleProfileFriends(app)
        .where((item) => item.relation == _FriendRelation.follower)
        .length;

int _profileFriendRequestsCount(AppController app) =>
    _visibleProfileFriends(app)
        .where((item) => item.relation == _FriendRelation.request)
        .length;

List<_FriendsTabData> _buildFriendsTabs(AppController app) {
  return [
    _FriendsTabData(label: 'Друзья', count: _profileFriendsCount(app).toString()),
    _FriendsTabData(label: 'Подписчики', count: _profileFollowersCount(app).toString()),
    _FriendsTabData(label: 'Заявки', count: _profileFriendRequestsCount(app).toString()),
  ];
}

List<_FriendsScreenFriend> _friendsForTab(AppController app, int tab) {
  final relation = switch (tab) {
    1 => _FriendRelation.follower,
    2 => _FriendRelation.request,
    _ => _FriendRelation.friend,
  };

  return _visibleProfileFriends(app)
      .where((friend) => friend.relation == relation)
      .toList(growable: false);
}

List<_FriendsScreenFriend> _visibleProfileFriends(AppController app) {
  return _friendsScreenItems
      .map((friend) => _resolveProfileFriend(app, friend))
      .where((friend) => friend != null)
      .cast<_FriendsScreenFriend>()
      .toList(growable: false);
}

_FriendsScreenFriend? _resolveProfileFriend(
  AppController app,
  _FriendsScreenFriend friend,
) {
  final state = app.profileFriendStateFor(friend.key);
  if (state == null) return friend;
  if (state.isHidden) return null;
  if (state.relation == 'removed' || state.relation == 'rejected') return null;

  final relation = switch (state.relation) {
    'friend' => _FriendRelation.friend,
    'follower' => _FriendRelation.follower,
    'request' => _FriendRelation.request,
    _ => friend.relation,
  };

  return friend.copyWith(relation: relation);
}

List<_FriendsScreenFriend> _filterFriends(
  List<_FriendsScreenFriend> friends,
  String query,
) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return friends;

  return friends.where((friend) {
    final text = [
      friend.name,
      friend.fullName,
      friend.initials,
      friend.subtitle,
    ].join(' ').toLowerCase();

    return text.contains(normalizedQuery);
  }).toList(growable: false);
}

Future<void> _acceptProfileFriendRequest(
  BuildContext context,
  _FriendsScreenFriend friend,
) async {
  final app = AppStateScope.of(context);

  await app.updateProfileFriendState(
    friendKey: friend.key,
    relation: 'friend',
    isHidden: false,
    notificationTitle: 'Новый друг',
    notificationBody: '${friend.fullName} теперь в друзьях',
  );

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${friend.name} добавлен(а) в друзья')),
  );
}

Future<void> _rejectProfileFriendRequest(
  BuildContext context,
  _FriendsScreenFriend friend,
) async {
  final app = AppStateScope.of(context);

  await app.updateProfileFriendState(
    friendKey: friend.key,
    relation: 'rejected',
    isHidden: false,
  );

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Заявка отклонена')),
  );
}

Future<void> _removeProfileFriend(
  BuildContext context,
  _Friend friend,
) async {
  final app = AppStateScope.of(context);

  await app.updateProfileFriendState(
    friendKey: friend.key,
    relation: 'follower',
    isHidden: false,
    notificationTitle: 'Список друзей обновлён',
    notificationBody: '${friend.fullName} перенесён в подписчики',
  );

  if (!context.mounted) return;
  Navigator.of(context).maybePop();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${friend.name} теперь в подписчиках')),
  );
}

Future<void> _hideProfileFriend(
  BuildContext context,
  _Friend friend,
) async {
  final app = AppStateScope.of(context);

  await app.updateProfileFriendState(
    friendKey: friend.key,
    relation: _profileFriendRelationKey(friend.relation),
    isHidden: true,
  );

  if (!context.mounted) return;
  Navigator.of(context).maybePop();
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Профиль скрыт из рекомендаций')),
  );
}

Future<void> _messageProfileFriend(
  BuildContext context,
  _Friend friend,
) async {
  final app = AppStateScope.of(context);

  await app.updateProfileFriendState(
    friendKey: friend.key,
    relation: _profileFriendRelationKey(friend.relation),
    isHidden: false,
    notificationTitle: 'Сообщение подготовлено',
    notificationBody: 'Диалог с ${friend.fullName}',
  );

  if (!context.mounted) return;
  await Clipboard.setData(
    ClipboardData(text: 'Привет, ${friend.name}!'),
  );
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Текст сообщения скопирован')),
  );
}

String _profileFriendRelationKey(_FriendRelation relation) {
  return switch (relation) {
    _FriendRelation.friend => 'friend',
    _FriendRelation.follower => 'follower',
    _FriendRelation.request => 'request',
  };
}

String _profileBirthdayLabel(AppController app) {
  final birthDate = app.profileBirthDateValue;
  final age = app.profileAge;

  if (birthDate == null || age == null) {
    return 'Добавить дату рождения · +10 баллов';
  }

  return '${formatDate(birthDate)} · $age ${_yearsWord(age)}';
}

String _yearsWord(int age) {
  final lastTwo = age % 100;
  final last = age % 10;

  if (lastTwo >= 11 && lastTwo <= 14) return 'лет';
  if (last == 1) return 'год';
  if (last >= 2 && last <= 4) return 'года';
  return 'лет';
}

String _profileLevelName(int level) {
  if (level >= 7) return 'Легенда подписок';
  if (level >= 5) return 'Стратег подписок';
  if (level >= 4) return 'Магистр подписок';
  if (level >= 2) return 'Экономист';
  return 'Новичок подписок';
}

String _formatProfileNumber(int value) {
  final text = value.toString();
  final buffer = StringBuffer();

  for (var i = 0; i < text.length; i++) {
    final fromEnd = text.length - i;
    buffer.write(text[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) {
      buffer.write(' ');
    }
  }

  return buffer.toString();
}

List<_Achievement> _buildProfilePreviewAchievements(AppController app) {
  return _buildProfileAchievementGridItems(app)
      .where((item) => item.isReceived)
      .take(5)
      .map(
        (item) => _Achievement(
          title: item.title,
          subtitle: item.rarity,
          icon: item.icon,
        ),
      )
      .toList(growable: false);
}

List<_AchievementGridItem> _buildProfileAchievementGridItems(AppController app) {
  final active = app.activeSubscriptions;
  final archived = app.archivedSubscriptions;
  final totalSubscriptions = active.length + archived.length;
  final challenge = _buildProfileChallengeState(app);
  final friendsCount = _profileFriendsCount(app);
  final followersCount = _profileFollowersCount(app);
  final completion = _profileCompletionPercent(app);
  final purchasedRewards = app.purchasedRewards.length;

  final hasMusic = _hasSubscriptionMatch(active, const [
    'music',
    'spotify',
    'музык',
    'музыка',
    'apple music',
    'яндекс музыка',
  ]);
  final hasVideo = _hasSubscriptionMatch(active, const [
    'video',
    'movie',
    'кино',
    'netflix',
    'youtube',
    'ivi',
    'okko',
    'кинопоиск',
  ]);
  final hasBooks = _hasSubscriptionMatch(active, const [
    'book',
    'книга',
    'книги',
    'bookmate',
    'литрес',
  ]);
  final hasGames = _hasSubscriptionMatch(active, const [
    'game',
    'игр',
    'playstation',
    'xbox',
    'steam',
  ]);

  final hasFirstSubscription = active.isNotEmpty;
  final hasCollection = totalSubscriptions >= 5;
  final hasSavedMoney = challenge.currentSavings > 0;
  final hasChallengeCompleted = challenge.isSavingsCompleted;
  final hasStrategy = active.length >= 3 || app.sortedTransactions.length >= 5;
  final hasSocial = friendsCount > 0;
  final isPopular = followersCount >= 3;
  final hasRewardPurchase = purchasedRewards > 0;
  final isMagnate = app.monthlyCost >= 3000 || active.length >= 8;
  final isLegend = active.length >= 10 && archived.length >= 5;
  final completeProfile = completion == 100;

  return [
    _profileAchievementItem(
      id: 'first_subscription',
      title: 'Первый шаг',
      rarity: 'Обычное',
      icon: Icons.add_task_rounded,
      color: const Color(0xFF2F6BDB),
      isReceived: hasFirstSubscription,
    ),
    _profileAchievementItem(
      id: 'saved_money',
      title: 'Экономный',
      rarity: 'Обычное',
      icon: Icons.savings_rounded,
      color: const Color(0xFFF59E0B),
      isReceived: hasSavedMoney,
    ),
    _profileAchievementItem(
      id: 'music_subscription',
      title: 'Меломан',
      rarity: 'Обычное',
      icon: Icons.headphones_rounded,
      color: const Color(0xFF8B5CF6),
      isReceived: hasMusic,
    ),
    _profileAchievementItem(
      id: 'video_subscription',
      title: 'Киноман',
      rarity: 'Обычное',
      icon: Icons.movie_creation_rounded,
      color: const Color(0xFFE14536),
      isReceived: hasVideo,
    ),
    _profileAchievementItem(
      id: 'social_friend',
      title: 'Социальный',
      rarity: 'Редкое',
      icon: Icons.groups_rounded,
      color: const Color(0xFF2F6BDB),
      isReceived: hasSocial,
    ),
    _profileAchievementItem(
      id: 'strategy',
      title: 'Стратег',
      rarity: 'Редкое',
      icon: Icons.auto_awesome_rounded,
      color: const Color(0xFF0EA5B8),
      isReceived: hasStrategy,
    ),
    _profileAchievementItem(
      id: 'books_subscription',
      title: 'Книголюб',
      rarity: 'Обычное',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFF10A36B),
      isReceived: hasBooks,
    ),
    _profileAchievementItem(
      id: 'games_subscription',
      title: 'Геймер',
      rarity: 'Редкое',
      icon: Icons.sports_esports_rounded,
      color: const Color(0xFFEBA0BF),
      isReceived: hasGames,
    ),
    _profileAchievementItem(
      id: 'collector',
      title: 'Коллекционер',
      rarity: 'Редкое',
      icon: Icons.collections_bookmark_rounded,
      color: const Color(0xFF6366F1),
      isReceived: hasCollection,
    ),
    _profileAchievementItem(
      id: 'reward_purchase',
      title: 'Охотник за наградами',
      rarity: 'Редкое',
      icon: Icons.card_giftcard_rounded,
      color: const Color(0xFFEC4899),
      isReceived: hasRewardPurchase,
    ),
    _profileAchievementItem(
      id: 'popular',
      title: 'Популярный',
      rarity: 'Эпичное',
      icon: Icons.diversity_3_rounded,
      color: const Color(0xFFFF6A3D),
      isReceived: isPopular,
    ),
    _profileAchievementItem(
      id: 'magnate',
      title: 'Магнат',
      rarity: 'Эпичное',
      icon: Icons.workspace_premium_rounded,
      color: const Color(0xFFF1C895),
      isReceived: isMagnate,
    ),
    _profileAchievementItem(
      id: 'legend',
      title: 'Легенда',
      rarity: 'Легендарное',
      icon: Icons.star_rounded,
      color: const Color(0xFFFFB8A4),
      isReceived: isLegend,
    ),
    _profileAchievementItem(
      id: 'challenge_5000',
      title: hasChallengeCompleted ? 'Цель месяца' : '?',
      rarity: 'Секретное',
      icon: hasChallengeCompleted ? Icons.flag_rounded : Icons.question_mark_rounded,
      color: const Color(0xFFA3A8AE),
      isReceived: hasChallengeCompleted,
      isSecret: !hasChallengeCompleted,
    ),
    _profileAchievementItem(
      id: 'complete_profile',
      title: completeProfile ? 'Профиль заполнен' : '?',
      rarity: 'Секретное',
      icon: completeProfile ? Icons.verified_rounded : Icons.question_mark_rounded,
      color: const Color(0xFFA3A8AE),
      isReceived: completeProfile,
      isSecret: !completeProfile,
    ),
  ];
}

Future<void> _syncProfileAchievementNotifications(AppController app) async {
  final achievements = _buildProfileAchievementGridItems(app)
      .where((item) => item.isReceived && item.id.trim().isNotEmpty);

  for (final achievement in achievements) {
    await app.addAppNotification(
      title: 'Достижение получено',
      body: achievement.title,
      type: 'achievement',
      sourceKey: 'achievement_${achievement.id}',
    );
  }
}

_AchievementGridItem _profileAchievementItem({
  required String id,
  required String title,
  required String rarity,
  required IconData icon,
  required Color color,
  required bool isReceived,
  bool isSecret = false,
}) {
  return _AchievementGridItem(
    id: id,
    title: title,
    rarity: rarity,
    icon: icon,
    color: color,
    isReceived: isReceived,
    isLocked: !isReceived && !isSecret,
    isSecret: isSecret,
  );
}

bool _hasSubscriptionMatch(List<Subscription> subscriptions, List<String> keywords) {
  for (final item in subscriptions) {
    final text = '${item.title} ${item.category} ${item.description}'.toLowerCase();
    for (final keyword in keywords) {
      if (text.contains(keyword.toLowerCase())) return true;
    }
  }

  return false;
}

class _ProfileChallengeState {
  const _ProfileChallengeState({
    required this.targetSavings,
    required this.currentSavings,
    required this.completedSubscriptionNames,
    required this.daysLeftInMonth,
    required this.monthName,
  });

  final double targetSavings;
  final double currentSavings;
  final List<String> completedSubscriptionNames;
  final int daysLeftInMonth;
  final String monthName;

  bool get hasCancelledSubscriptions => completedSubscriptionNames.isNotEmpty;
  bool get isSavingsCompleted => currentSavings >= targetSavings;

  double get progress {
    if (targetSavings <= 0) return 0;
    return (currentSavings / targetSavings).clamp(0.0, 1.0).toDouble();
  }

  int get progressPercent => (progress * 100).round();

  String get headerLabel => '$daysLeftInMonth ${_profileDaysWord(daysLeftInMonth)} до конца';

  String get title => 'Сэкономить ${_formatProfileMoney(targetSavings)} за $monthName';

  String get progressText => '${_formatProfileMoney(currentSavings)} из ${_formatProfileMoney(targetSavings)}';

  String get completedSubscriptionText {
    if (completedSubscriptionNames.isEmpty) return 'Пока нет отменённых подписок';
    if (completedSubscriptionNames.length == 1) {
      return 'Выполнено: ${completedSubscriptionNames.first}';
    }
    return 'Выполнено: ${completedSubscriptionNames.take(2).join(', ')}';
  }

  String get savingsSubtitle => 'Прогресс ${_formatProfileMoney(currentSavings)}';
}

_ProfileChallengeState _buildProfileChallengeState(AppController app) {
  const targetSavings = 5000.0;
  final archived = app.archivedSubscriptions;
  final currentSavings = archived.fold<double>(
    0,
    (sum, item) => sum + monthlyEquivalent(item.price, item.period),
  );

  final now = DateTime.now();
  final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
  final daysLeft = (lastDayOfMonth - now.day + 1).clamp(0, 31).toInt();

  return _ProfileChallengeState(
    targetSavings: targetSavings,
    currentSavings: currentSavings,
    completedSubscriptionNames: archived.map((item) => item.title).toList(growable: false),
    daysLeftInMonth: daysLeft,
    monthName: _profileMonthName(now.month),
  );
}

String _formatProfileMoney(num value) {
  return '${_formatProfileNumber(value.round())} ₽';
}

String _profileDaysWord(int value) {
  final mod10 = value % 10;
  final mod100 = value % 100;
  if (mod10 == 1 && mod100 != 11) return 'день';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'дня';
  }
  return 'дней';
}

String _profileMonthName(int month) {
  const months = [
    'январь',
    'февраль',
    'март',
    'апрель',
    'май',
    'июнь',
    'июль',
    'август',
    'сентябрь',
    'октябрь',
    'ноябрь',
    'декабрь',
  ];
  return months[(month - 1).clamp(0, 11).toInt()];
}

class _ProfileNotificationItem {
  const _ProfileNotificationItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
}

List<_ProfileNotificationItem> _buildProfileNotificationItems(
  List<AppNotification> notifications,
) {
  return notifications.take(20).map((notification) {
    final color = _profileNotificationColor(notification.type);
    return _ProfileNotificationItem(
      icon: _profileNotificationIcon(notification.type),
      color: color,
      title: notification.title.trim().isEmpty
          ? 'Уведомление'
          : notification.title.trim(),
      subtitle: _profileNotificationSubtitle(notification),
    );
  }).toList(growable: false);
}

IconData _profileNotificationIcon(String type) {
  return switch (type) {
    'subscription' => Icons.notifications_rounded,
    'test' => Icons.check_circle_rounded,
    'friend' => Icons.group_add_rounded,
    'achievement' => Icons.emoji_events_rounded,
    'gift' => Icons.card_giftcard_rounded,
    _ => Icons.notifications_rounded,
  };
}

Color _profileNotificationColor(String type) {
  return switch (type) {
    'subscription' => const Color(0xFFF29A08),
    'test' => const Color(0xFF10A36B),
    'friend' => const Color(0xFF2F67D8),
    'achievement' => const Color(0xFFFF7146),
    'gift' => const Color(0xFF8B5CF6),
    _ => const Color(0xFFF29A08),
  };
}

String _profileNotificationSubtitle(AppNotification notification) {
  final body = notification.body.trim();
  final time = _profileRelativeTime(notification.createdAt);
  if (body.isEmpty) return time;
  return '$body · $time';
}

String _profileRelativeTime(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inMinutes < 1) return 'только что';
  if (difference.inMinutes < 60) return '${difference.inMinutes} мин назад';
  if (difference.inHours < 24) return '${difference.inHours} ч назад';
  if (difference.inDays == 1) return 'вчера';
  if (difference.inDays < 7) return '${difference.inDays} дн назад';

  return formatDate(date);
}

List<_ProfilePointHistoryItem> _buildProfilePointHistory(AppController app) {
  final items = <_ProfilePointHistoryItem>[];

  for (final achievement in _buildProfileAchievementGridItems(app)) {
    if (!achievement.isReceived || achievement.isSecret) continue;
    items.add(
      _ProfilePointHistoryItem(
        title: 'Достижение: ${achievement.title}',
        subtitle: 'Начисление за достижение',
        points: 120,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
  }

  for (final reward in app.purchasedRewards) {
    items.add(
      _ProfilePointHistoryItem(
        title: 'Покупка: ${reward.title}',
        subtitle: 'Списание в магазине наград',
        points: -reward.pointsCost,
        date: reward.purchasedAt,
      ),
    );
  }

  items.sort((a, b) => b.date.compareTo(a.date));
  return items;
}

List<_GiftServiceData> _buildGiftServices(AppController app) {
  final active = app.activeSubscriptions;
  if (active.isEmpty) return const [];

  return active.take(8).map((subscription) {
    final color = Color(subscription.colorValue);
    final title = subscription.title.trim().isEmpty ? 'Подписка' : subscription.title.trim();
    return _GiftServiceData(
      title: title,
      subtitle: '${subscription.category} · ${subscription.period}',
      price: subscription.price.round(),
      logoText: title.characters.first.toUpperCase(),
      colors: [color, color.withValues(alpha: 0.78)],
    );
  }).toList(growable: false);
}

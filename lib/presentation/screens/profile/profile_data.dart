part of 'profile_screen.dart';

class _Achievement {
  const _Achievement({required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;
}

class _AchievementGridItem {
  const _AchievementGridItem({
    this.id = '',
    required this.title,
    required this.rarity,
    required this.icon,
    required this.color,
    this.isReceived = true,
    this.isLocked = false,
    this.isSecret = false,
  });

  final String id;
  final String title;
  final String rarity;
  final IconData icon;
  final Color color;
  final bool isReceived;
  final bool isLocked;
  final bool isSecret;
}

class _Friend {
  const _Friend({
    required this.name,
    required this.fullName,
    required this.initials,
    required this.commonSubscriptions,
    this.relation = _FriendRelation.friend,
  });

  final String name;
  final String fullName;
  final String initials;
  final int commonSubscriptions;
  final _FriendRelation relation;

  String get key => fullName;

  _FriendsScreenFriend toScreenFriend() {
    return _FriendsScreenFriend(
      name: name,
      fullName: fullName,
      initials: initials,
      subtitle: '',
      commonSubscriptions: commonSubscriptions,
      color: _friendProfileAvatarColor(initials),
      relation: relation,
    );
  }
}

class _FriendsTabData {
  const _FriendsTabData({required this.label, required this.count});

  final String label;
  final String count;
}

enum _FriendRelation { friend, follower, request }

class _FriendsScreenFriend {
  const _FriendsScreenFriend({
    required this.name,
    required this.fullName,
    required this.initials,
    required this.subtitle,
    required this.commonSubscriptions,
    required this.color,
    this.relation = _FriendRelation.friend,
  });

  final String name;
  final String fullName;
  final String initials;
  final String subtitle;
  final int commonSubscriptions;
  final Color color;
  final _FriendRelation relation;

  String get key => fullName;

  _FriendsScreenFriend copyWith({
    String? name,
    String? fullName,
    String? initials,
    String? subtitle,
    int? commonSubscriptions,
    Color? color,
    _FriendRelation? relation,
  }) {
    return _FriendsScreenFriend(
      name: name ?? this.name,
      fullName: fullName ?? this.fullName,
      initials: initials ?? this.initials,
      subtitle: subtitle ?? this.subtitle,
      commonSubscriptions: commonSubscriptions ?? this.commonSubscriptions,
      color: color ?? this.color,
      relation: relation ?? this.relation,
    );
  }

  _Friend toFriend() {
    return _Friend(
      name: name,
      fullName: fullName,
      initials: initials,
      commonSubscriptions: commonSubscriptions,
      relation: relation,
    );
  }
}

class _GiftServiceData {
  const _GiftServiceData({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.colors,
    this.icon,
    this.logoText,
  });

  final String title;
  final String subtitle;
  final int price;
  final List<Color> colors;
  final IconData? icon;
  final String? logoText;
}

class _GiftRecipientData {
  const _GiftRecipientData({required this.name, required this.initials, required this.color});

  final String name;
  final String initials;
  final Color color;
}

class _GiftTermData {
  const _GiftTermData({required this.title, this.discount});

  final String title;
  final String? discount;
}

const _achievementPreviewColors = [
  Color(0xFFF59E0B),
  Color(0xFF8B5CF6),
  Color(0xFFE14536),
  Color(0xFF2F6BDB),
  Color(0xFF0EA5B8),
];

const _achievementPreviewIcons = [
  Icons.savings_rounded,
  Icons.headphones_rounded,
  Icons.movie_creation_rounded,
  Icons.groups_rounded,
  Icons.auto_awesome_rounded,
];

const _friendPreviewColors = [
  Color(0xFFD72F83),
  Color(0xFF2F65D4),
  Color(0xFF7C3FE6),
  Color(0xFF07956F),
  Color(0xFFFF6A3D),
];

const _friendsScreenItems = [
  _FriendsScreenFriend(
    name: 'Мария',
    fullName: 'Мария Соколова',
    initials: 'МС',
    subtitle: 'Уровень 4 · 3 общие подписки',
    commonSubscriptions: 3,
    color: Color(0xFFD72F83),
  ),
  _FriendsScreenFriend(
    name: 'Иван',
    fullName: 'Иван Петров',
    initials: 'ИП',
    subtitle: 'Уровень 2 · 1 общая подписка',
    commonSubscriptions: 1,
    color: Color(0xFF2F65D4),
  ),
  _FriendsScreenFriend(
    name: 'Ольга',
    fullName: 'Ольга Васильева',
    initials: 'ОВ',
    subtitle: 'Уровень 5 · 2 общие подписки',
    commonSubscriptions: 2,
    color: Color(0xFF7C3FE6),
  ),
  _FriendsScreenFriend(
    name: 'Дмитрий',
    fullName: 'Дмитрий Козлов',
    initials: 'ДК',
    subtitle: 'Уровень 3 · 4 общие подписки',
    commonSubscriptions: 4,
    color: Color(0xFF07956F),
    relation: _FriendRelation.follower,
  ),
  _FriendsScreenFriend(
    name: 'Анна',
    fullName: 'Анна Новикова',
    initials: 'АН',
    subtitle: 'Уровень 4',
    commonSubscriptions: 0,
    color: Color(0xFFFF6A3D),
    relation: _FriendRelation.request,
  ),
];

const _giftServices = [
  _GiftServiceData(
    title: 'Spotify Premium',
    subtitle: 'от 299 ₽ / мес',
    price: 299,
    icon: Icons.music_note_rounded,
    colors: [Color(0xFF18C88A), Color(0xFF059669)],
  ),
  _GiftServiceData(
    title: 'Netflix',
    subtitle: 'от 799 ₽ / мес',
    price: 799,
    icon: Icons.movie_filter_rounded,
    colors: [Color(0xFFE84A3F), Color(0xFFD63C32)],
  ),
  _GiftServiceData(
    title: 'YouTube Premium',
    subtitle: 'от 449 ₽ / мес',
    price: 449,
    icon: Icons.play_arrow_rounded,
    colors: [Color(0xFFE84A3F), Color(0xFFD63C32)],
  ),
  _GiftServiceData(
    title: 'Apple Music',
    subtitle: 'от 199 ₽ / мес',
    price: 199,
    icon: Icons.apple,
    colors: [Color(0xFF273244), Color(0xFF111827)],
  ),
  _GiftServiceData(
    title: 'Bookmate',
    subtitle: 'от 299 ₽ / мес',
    price: 299,
    icon: Icons.menu_book_rounded,
    colors: [Color(0xFF9254F6), Color(0xFF6D32E6)],
  ),
  _GiftServiceData(
    title: 'Yandex Plus',
    subtitle: 'от 399 ₽ / мес',
    price: 399,
    logoText: 'Y',
    colors: [Color(0xFFFFA31A), Color(0xFFF08700)],
  ),
];

const _giftRecipients = [
  _GiftRecipientData(name: 'Мария Соколова', initials: 'МС', color: Color(0xFFD8327F)),
  _GiftRecipientData(name: 'Иван Петров', initials: 'ИП', color: Color(0xFF2F68E7)),
  _GiftRecipientData(name: 'Ольга Васильева', initials: 'ОВ', color: Color(0xFF7C3FEB)),
  _GiftRecipientData(name: 'Дмитрий Козлов', initials: 'ДК', color: Color(0xFF0EA979)),
  _GiftRecipientData(name: 'Анна Новикова', initials: 'АН', color: Color(0xFFFF6638)),
];

const _giftTerms = [
  _GiftTermData(title: '1 месяц'),
  _GiftTermData(title: '3 месяца', discount: '−5%'),
  _GiftTermData(title: '1 год', discount: '−15%'),
];

const _achievementGridItems = [
  _AchievementGridItem(
    title: 'Экономный',
    rarity: 'Обычное',
    icon: Icons.savings_rounded,
    color: Color(0xFFF59E0B),
  ),
  _AchievementGridItem(
    title: 'Меломан',
    rarity: 'Обычное',
    icon: Icons.headphones_rounded,
    color: Color(0xFF8B5CF6),
  ),
  _AchievementGridItem(
    title: 'Киноман',
    rarity: 'Обычное',
    icon: Icons.movie_creation_rounded,
    color: Color(0xFFE14536),
  ),
  _AchievementGridItem(
    title: 'Социальный',
    rarity: 'Редкое',
    icon: Icons.groups_rounded,
    color: Color(0xFF2F6BDB),
  ),
  _AchievementGridItem(
    title: 'Стратег',
    rarity: 'Редкое',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF0EA5B8),
  ),
  _AchievementGridItem(
    title: 'Книголюб',
    rarity: 'Обычное',
    icon: Icons.menu_book_rounded,
    color: Color(0xFF10A36B),
  ),
  _AchievementGridItem(
    title: 'Геймер',
    rarity: 'Редкое',
    icon: Icons.sports_esports_rounded,
    color: Color(0xFFEBA0BF),
    isReceived: false,
    isLocked: true,
  ),
  _AchievementGridItem(
    title: 'Магнат',
    rarity: 'Эпичное',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFFF1C895),
    isReceived: false,
    isLocked: true,
  ),
  _AchievementGridItem(
    title: 'Легенда',
    rarity: 'Легендарное',
    icon: Icons.star_rounded,
    color: Color(0xFFFFB8A4),
    isReceived: false,
    isLocked: true,
  ),
  _AchievementGridItem(
    title: '?',
    rarity: 'Секретное',
    icon: Icons.question_mark_rounded,
    color: Color(0xFFA3A8AE),
    isReceived: false,
    isSecret: true,
  ),
  _AchievementGridItem(
    title: '?',
    rarity: 'Секретное',
    icon: Icons.question_mark_rounded,
    color: Color(0xFFA3A8AE),
    isReceived: false,
    isSecret: true,
  ),
  _AchievementGridItem(
    title: '?',
    rarity: 'Секретное',
    icon: Icons.question_mark_rounded,
    color: Color(0xFFA3A8AE),
    isReceived: false,
    isSecret: true,
  ),
];

const _achievements = [
  _Achievement(
    title: 'Экономный',
    subtitle: 'Сэкономил на подписках',
    icon: Icons.savings_outlined,
  ),
  _Achievement(
    title: 'Меломан',
    subtitle: 'Активная музыкальная подписка',
    icon: Icons.music_note_rounded,
  ),
  _Achievement(
    title: 'Киноман',
    subtitle: 'Следит за видеосервисами',
    icon: Icons.movie_creation_outlined,
  ),
  _Achievement(
    title: 'Социальный',
    subtitle: 'Пригласил друзей',
    icon: Icons.groups_rounded,
  ),
  _Achievement(
    title: 'Стратег',
    subtitle: 'Выполнил челлендж',
    icon: Icons.auto_graph_rounded,
  ),
];

const _friends = [
  _Friend(name: 'Мария', fullName: 'Мария Смирнова', initials: 'МС', commonSubscriptions: 3),
  _Friend(name: 'Иван', fullName: 'Иван Петров', initials: 'ИП', commonSubscriptions: 2),
  _Friend(name: 'Ольга', fullName: 'Ольга Волкова', initials: 'ОВ', commonSubscriptions: 4),
  _Friend(name: 'Дмитрий', fullName: 'Дмитрий Козлов', initials: 'ДК', commonSubscriptions: 1),
  _Friend(name: 'Анна', fullName: 'Анна Новикова', initials: 'АН', commonSubscriptions: 2),
];

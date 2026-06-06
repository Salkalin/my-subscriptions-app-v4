import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/money.dart';
import '../../providers/app_state_scope.dart';
import 'author_profile_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

enum _MarketplaceFilter { popular, trial, categories, authors }

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _MarketplaceFilter _filter = _MarketplaceFilter.popular;
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_MarketplaceSubscription> get _filteredItems {
    final normalizedQuery = _query.trim().toLowerCase();

    var result = _marketplaceSubscriptions.where((item) {
      final matchesQuery = normalizedQuery.isEmpty ||
          item.title.toLowerCase().contains(normalizedQuery) ||
          item.category.toLowerCase().contains(normalizedQuery);

      if (!matchesQuery) return false;

      switch (_filter) {
        case _MarketplaceFilter.popular:
          return item.isPopular;
        case _MarketplaceFilter.trial:
          return item.trialDays != null;
        case _MarketplaceFilter.categories:
          return _selectedCategory == null || item.category == _selectedCategory;
        case _MarketplaceFilter.authors:
          return item.isAuthorSubscription;
      }
    }).toList();

    return result;
  }

  bool _trialUsed(BuildContext context, String id) {
    final app = AppStateScope.of(context);
    return app.appNotifications.any(
      (item) => item.sourceKey == 'marketplace_trial_$id',
    );
  }

  bool _alreadyAdded(BuildContext context, _MarketplaceSubscription item) {
    final app = AppStateScope.of(context);
    return app.subscriptions.any(
      (subscription) =>
          subscription.title.trim().toLowerCase() == item.title.toLowerCase() &&
          subscription.isActive,
    );
  }

  Future<void> _addSubscription(_MarketplaceSubscription item) async {
    final app = AppStateScope.of(context, listen: false);

    final alreadyAdded = app.subscriptions.any(
      (subscription) =>
          subscription.title.trim().toLowerCase() == item.title.toLowerCase() &&
          subscription.isActive,
    );

    if (alreadyAdded) {
      _showMessage('${item.title} уже есть в ваших подписках');
      return;
    }

    await app.addSubscription(
      title: item.title,
      description: item.description,
      category: item.category,
      price: item.price,
      period: item.period,
      nextPaymentDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (!mounted) return;
    _showMessage('${item.title} добавлена в подписки');
  }

  Future<void> _activateTrial(_MarketplaceSubscription item) async {
    if (item.trialDays == null) return;

    final app = AppStateScope.of(context, listen: false);
    final sourceKey = 'marketplace_trial_${item.id}';
    final used = app.appNotifications.any((event) => event.sourceKey == sourceKey);

    if (used) {
      _showMessage('Пробный период уже отмечен как использованный');
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: '${item.title}: ${item.trialSource}'),
    );

    await app.addAppNotification(
      title: 'Пробный период активирован',
      body: '${item.title}: тест ${item.trialDays} дней отмечен как использованный.',
      type: 'subscription',
      sourceKey: sourceKey,
    );

    if (!mounted) return;
    setState(() {});
    _showMessage('Условия пробного периода скопированы');
  }

  void _showDetails(_MarketplaceSubscription item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MarketplaceDetailsSheet(
        item: item,
        alreadyAdded: _alreadyAdded(context, item),
        trialUsed: _trialUsed(context, item.id),
        onAdd: () => _addSubscription(item),
        onActivateTrial: () => _activateTrial(item),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final items = _filteredItems;
    final categories = _marketplaceCategories;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
          children: [
            Text(
              'Маркетплейс',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Все подписки российского рынка',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.56),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            _MarketplaceSearchField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipButton(
                    label: 'Популярное',
                    icon: Icons.local_fire_department_rounded,
                    selected: _filter == _MarketplaceFilter.popular,
                    onTap: () => setState(() {
                      _filter = _MarketplaceFilter.popular;
                      _selectedCategory = null;
                    }),
                  ),
                  _FilterChipButton(
                    label: 'Промо',
                    icon: Icons.sell_rounded,
                    selected: _filter == _MarketplaceFilter.trial,
                    onTap: () => setState(() {
                      _filter = _MarketplaceFilter.trial;
                      _selectedCategory = null;
                    }),
                  ),
                  _FilterChipButton(
                    label: 'Авторские',
                    icon: Icons.person_add_alt_1_rounded,
                    selected: _filter == _MarketplaceFilter.authors,
                    onTap: () => setState(() {
                      _filter = _MarketplaceFilter.authors;
                      _selectedCategory = null;
                    }),
                  ),
                  _FilterChipButton(
                    label: 'Категории',
                    icon: Icons.movie_filter_rounded,
                    selected: _filter == _MarketplaceFilter.categories,
                    onTap: () => setState(() {
                      _filter = _MarketplaceFilter.categories;
                      _selectedCategory = null;
                    }),
                  ),
                ],
              ),
            ),
            if (_filter == _MarketplaceFilter.categories) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _CategoryChip(
                      label: 'Все',
                      selected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    for (final category in categories)
                      _CategoryChip(
                        label: category,
                        selected: _selectedCategory == category,
                        onTap: () => setState(() => _selectedCategory = category),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const _TrialBanner(),
            const SizedBox(height: 20),
            Text(
              _filter == _MarketplaceFilter.authors
                  ? 'АВТОРСКИЕ ПОДПИСКИ'
                  : 'ПОПУЛЯРНЫЕ ПОДПИСКИ',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.58),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.9,
              ),
            ),
            const SizedBox(height: 12),
            if (_filter == _MarketplaceFilter.authors)
              const _AuthorsSection()
            else if (items.isEmpty)
              _EmptyMarketplaceState(query: _query)
            else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _MarketplaceSubscriptionCard(
                    item: item,
                    alreadyAdded: _alreadyAdded(context, item),
                    trialUsed: _trialUsed(context, item.id),
                    onTap: () => _showDetails(item),
                    onAdd: () => _addSubscription(item),
                    onActivateTrial: () => _activateTrial(item),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MarketplaceSearchField extends StatelessWidget {
  const _MarketplaceSearchField({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.07)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Найти сервис...',
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.onSurface.withValues(alpha: 0.45),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFB8FF3C) : colorScheme.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? const Color(0xFFB8FF3C)
                  : colorScheme.onSurface.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.black : colorScheme.onSurface.withValues(alpha: 0.78),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? Colors.black : colorScheme.onSurface.withValues(alpha: 0.86),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primary.withValues(alpha: 0.12)
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? colorScheme.primary.withValues(alpha: 0.28)
                  : colorScheme.onSurface.withValues(alpha: 0.07),
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? colorScheme.primary : colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrialBanner extends StatelessWidget {
  const _TrialBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF5AC32),
            Color(0xFFF79A34),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.card_giftcard_rounded,
              color: Colors.black.withValues(alpha: 0.74),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '30 дней бесплатно',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.black.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Okko, VK Музыка, Wink, KION',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.black.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.black.withValues(alpha: 0.48),
          ),
        ],
      ),
    );
  }
}

class _MarketplaceSubscriptionCard extends StatelessWidget {
  const _MarketplaceSubscriptionCard({
    required this.item,
    required this.alreadyAdded,
    required this.trialUsed,
    required this.onTap,
    required this.onAdd,
    required this.onActivateTrial,
  });

  final _MarketplaceSubscription item;
  final bool alreadyAdded;
  final bool trialUsed;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onActivateTrial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final actionText = item.trialDays != null && !trialUsed
        ? 'Пробно'
        : alreadyAdded
            ? 'Готово'
            : item.priceButtonText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.14 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            _ServiceLogo(item: item),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      height: 1.06,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  _MarketplaceSubtitle(item: item),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _MarketplaceActionButton(
              label: actionText,
              disabled: alreadyAdded && (item.trialDays == null || trialUsed),
              onTap: item.trialDays != null && !trialUsed ? onActivateTrial : onAdd,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceLogo extends StatelessWidget {
  const _ServiceLogo({required this.item});

  final _MarketplaceSubscription item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: item.color,
        borderRadius: BorderRadius.circular(13),
      ),
      alignment: Alignment.center,
      child: Text(
        item.shortName,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 16,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}


class _MarketplaceSubtitle extends StatelessWidget {
  const _MarketplaceSubtitle({required this.item});

  final _MarketplaceSubscription item;

  String get _text {
    switch (item.id) {
      case 'yandex_plus':
        return '4.8 • Развлечения';
      case 'okko':
        return '4.7 • 30 дней free';
      case 'sberprime':
        return '4.6 • Универсальный';
      case 'vk_music':
        return '4.5 • Музыка';
      case 'litres':
        return '4.7 • Книги';
      default:
        return item.isAuthorSubscription
            ? '5 • подписчики'
            : '${item.priceText} • ${item.category}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          size: 13,
          color: Color(0xFFFFC15A),
        ),
        const SizedBox(width: 3),
        Expanded(
          child: Text(
            _text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12.5,
              height: 1.08,
              color: colorScheme.onSurface.withValues(alpha: 0.56),
              fontWeight: FontWeight.w700,
              letterSpacing: -0.05,
            ),
          ),
        ),
      ],
    );
  }
}

class _TrialBadge extends StatelessWidget {
  const _TrialBadge({required this.days, required this.used});

  final int days;
  final bool used;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: used
            ? colorScheme.onSurface.withValues(alpha: 0.08)
            : const Color(0xFFB8FF3C),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        used ? 'Тест использован' : 'Тест $days дней',
        style: theme.textTheme.labelMedium?.copyWith(
          color: used ? colorScheme.onSurface.withValues(alpha: 0.58) : Colors.black,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          height: 1,
          letterSpacing: -0.1,
        ),
      ),
    );
  }
}

class _MarketplaceActionButton extends StatelessWidget {
  const _MarketplaceActionButton({
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isTrialButton = label == 'Пробно';

    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: isTrialButton ? 80 : 74,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: disabled
              ? colorScheme.onSurface.withValues(alpha: 0.08)
              : const Color(0xFFB8FF3C),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.visible,
          style: theme.textTheme.labelLarge?.copyWith(
            color: disabled ? colorScheme.onSurface.withValues(alpha: 0.50) : Colors.black,
            fontSize: isTrialButton ? 12.5 : 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}

class _MarketplaceDetailsSheet extends StatelessWidget {
  const _MarketplaceDetailsSheet({
    required this.item,
    required this.alreadyAdded,
    required this.trialUsed,
    required this.onAdd,
    required this.onActivateTrial,
  });

  final _MarketplaceSubscription item;
  final bool alreadyAdded;
  final bool trialUsed;
  final VoidCallback onAdd;
  final VoidCallback onActivateTrial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _ServiceLogo(item: item),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Сервис',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.50),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _DetailInfoCard(
                title: 'Стоимость',
                value: item.priceText,
                icon: Icons.payments_rounded,
              ),
              const SizedBox(height: 10),
              _DetailInfoCard(
                title: 'Категория',
                value: item.category,
                icon: Icons.category_rounded,
              ),
              if (item.trialDays != null) ...[
                const SizedBox(height: 10),
                _DetailInfoCard(
                  title: 'Пробный период',
                  value: trialUsed
                      ? 'Уже использован'
                      : 'Тест ${item.trialDays} дней',
                  icon: Icons.workspace_premium_rounded,
                ),
              ],
              const SizedBox(height: 18),
              Text(
                'Где получить доступ',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final platform in item.platforms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PlatformRow(label: platform),
                ),
              if (item.trialDays != null) ...[
                const SizedBox(height: 10),
                Text(
                  item.trialSource ?? 'Пробный период доступен на официальной площадке сервиса.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.58),
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  if (item.trialDays != null && !trialUsed) ...[
                    Expanded(
                      child: _BottomSheetButton(
                        label: 'Активировать пробный период',
                        filled: false,
                        onTap: () {
                          Navigator.pop(context);
                          onActivateTrial();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _BottomSheetButton(
                      label: alreadyAdded ? 'Готово' : 'Оформить подписку',
                      filled: true,
                      onTap: () {
                        Navigator.pop(context);
                        if (!alreadyAdded) onAdd();
                      },
                    ),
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

class _DetailInfoCard extends StatelessWidget {
  const _DetailInfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.58),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformRow extends StatelessWidget {
  const _PlatformRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(
            Icons.open_in_new_rounded,
            size: 18,
            color: colorScheme.onSurface.withValues(alpha: 0.56),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetButton extends StatelessWidget {
  const _BottomSheetButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? colorScheme.onSurface : colorScheme.surface,
          borderRadius: BorderRadius.circular(17),
          border: filled
              ? null
              : Border.all(color: colorScheme.onSurface.withValues(alpha: 0.10)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: filled ? theme.scaffoldBackgroundColor : colorScheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _AuthorsSection extends StatelessWidget {
  const _AuthorsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _AuthorMarketplaceCard(
          initials: 'МД',
          name: 'Мария Дизайнова',
          handle: '@maria_designs',
          description: 'UI/UX дизайн, Figma, AI и digital-кейсы',
          rating: '4.9',
          subscribers: '12,4K',
          price: 'от 190 ₽/мес',
          color: Color(0xFFE8652A),
        ),
        SizedBox(height: 10),
        _AuthorMarketplaceCard(
          initials: 'АК',
          name: 'Алексей К.',
          handle: '@alex_product',
          description: 'Продуктовый подход, метрики и рост сервисов',
          rating: '4.8',
          subscribers: '8,1K',
          price: 'от 290 ₽/мес',
          color: Color(0xFF111111),
        ),
        SizedBox(height: 10),
        _AuthorMarketplaceCard(
          initials: 'ЕП',
          name: 'Елена П.',
          handle: '@elena_money',
          description: 'Финансы, привычки и личный бюджет',
          rating: '4.7',
          subscribers: '5,6K',
          price: 'от 390 ₽/мес',
          color: Color(0xFF7C3AED),
        ),
      ],
    );
  }
}

class _AuthorMarketplaceCard extends StatelessWidget {
  const _AuthorMarketplaceCard({
    required this.initials,
    required this.name,
    required this.handle,
    required this.description,
    required this.rating,
    required this.subscribers,
    required this.price,
    required this.color,
  });

  final String initials;
  final String name;
  final String handle;
  final String description;
  final String rating;
  final String subscribers;
  final String price;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AuthorProfileScreen(),
        ),
      ),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.07)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.14 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    handle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.46),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.58),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFB84D)),
                      const SizedBox(width: 3),
                      Text(
                        '$rating · $subscribers подписчиков',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFB8FF3C),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                price,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMarketplaceState extends StatelessWidget {
  const _EmptyMarketplaceState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        query.trim().isEmpty
            ? 'Подписок в этом разделе пока нет.'
            : 'По запросу “$query” ничего не найдено.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.58),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MarketplaceSubscription {
  const _MarketplaceSubscription({
    required this.id,
    required this.title,
    required this.shortName,
    required this.description,
    required this.category,
    required this.price,
    required this.period,
    required this.color,
    required this.platforms,
    required this.isPopular,
    this.trialDays,
    this.trialSource,
    this.isAuthorSubscription = false,
  });

  final String id;
  final String title;
  final String shortName;
  final String description;
  final String category;
  final double price;
  final String period;
  final Color color;
  final List<String> platforms;
  final bool isPopular;
  final int? trialDays;
  final String? trialSource;
  final bool isAuthorSubscription;

  String get priceText => price <= 0 ? 'Бесплатно' : '${rub(price)} / мес';

  String get priceButtonText => price <= 0 ? 'Бесплатно' : rub(price);
}

final _marketplaceCategories = List<String>.unmodifiable(
  _marketplaceSubscriptions
      .where((item) => !item.isAuthorSubscription)
      .map((item) => item.category)
      .toSet()
      .toList()
    ..sort(),
);

const _marketplaceSubscriptions = <_MarketplaceSubscription>[
  _MarketplaceSubscription(
    id: 'okko',
    title: 'Okko',
    shortName: 'Ok',
    description: 'Фильмы, сериалы и спортивные трансляции.',
    category: 'Кино',
    price: 199,
    period: 'месяц',
    color: Color(0xFFFF1744),
    platforms: ['Официальный сайт Okko', 'Приложение Okko'],
    isPopular: true,
    trialDays: 30,
    trialSource: 'Пробный период доступен в приложении или на сайте Okko.',
  ),
  _MarketplaceSubscription(
    id: 'vk_music',
    title: 'VK Музыка',
    shortName: 'VK',
    description: 'Музыка без рекламы и офлайн-доступ.',
    category: 'Музыка',
    price: 199,
    period: 'месяц',
    color: Color(0xFF2787F5),
    platforms: ['VK Музыка', 'Приложение VK'],
    isPopular: true,
    trialDays: 30,
    trialSource: 'Пробный период доступен в VK Музыке.',
  ),
  _MarketplaceSubscription(
    id: 'litres',
    title: 'ЛитРес',
    shortName: 'Л',
    description: 'Электронные и аудиокниги.',
    category: 'Книги',
    price: 349,
    period: 'месяц',
    color: Color(0xFFFF5A1F),
    platforms: ['Официальный сайт ЛитРес', 'Приложение ЛитРес'],
    isPopular: true,
  ),
  _MarketplaceSubscription(
    id: 'sberprime',
    title: 'СберПрайм',
    shortName: 'СП',
    description: 'Сервисы Сбера, музыка, доставка и бонусы.',
    category: 'Сервисы',
    price: 299,
    period: 'месяц',
    color: Color(0xFF21A038),
    platforms: ['Официальный сайт СберПрайм', 'Приложение СберБанк Онлайн'],
    isPopular: true,
    trialDays: 30,
    trialSource: 'Пробный период доступен через СберБанк Онлайн.',
  ),
  _MarketplaceSubscription(
    id: 'yandex_plus',
    title: 'Яндекс Плюс',
    shortName: 'Я+',
    description: 'Кино, музыка, кешбэк и сервисы Яндекса.',
    category: 'Развлечения',
    price: 399,
    period: 'месяц',
    color: Color(0xFFFFCC00),
    platforms: ['Официальный сайт Яндекс Плюс', 'Приложение Яндекс'],
    isPopular: true,
    trialDays: 30,
    trialSource: 'Пробный период доступен на официальном сайте Яндекс Плюс.',
  ),
  _MarketplaceSubscription(
    id: 'netflix',
    title: 'Netflix',
    shortName: 'N',
    description: 'Фильмы и сериалы.',
    category: 'Кино',
    price: 799,
    period: 'месяц',
    color: Color(0xFFE50914),
    platforms: ['Официальный сайт Netflix'],
    isPopular: false,
  ),
  _MarketplaceSubscription(
    id: 'spotify',
    title: 'Spotify',
    shortName: 'S',
    description: 'Музыка и подкасты.',
    category: 'Музыка',
    price: 299,
    period: 'месяц',
    color: Color(0xFF1DB954),
    platforms: ['Официальный сайт Spotify'],
    isPopular: false,
    trialDays: 30,
    trialSource: 'Пробный период доступен на официальном сайте Spotify.',
  ),
  _MarketplaceSubscription(
    id: 'chatgpt',
    title: 'ChatGPT Plus',
    shortName: 'AI',
    description: 'AI-помощник для работы и обучения.',
    category: 'Софт',
    price: 1990,
    period: 'месяц',
    color: Color(0xFF111827),
    platforms: ['Официальный сайт OpenAI'],
    isPopular: false,
  ),
];

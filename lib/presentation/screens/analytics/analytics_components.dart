part of 'analytics_screen.dart';

class _AnalyticsPeriodSwitch extends StatelessWidget {
  const _AnalyticsPeriodSwitch({
    required this.period,
    required this.onChanged,
  });

  final _AnalyticsPeriod period;
  final ValueChanged<_AnalyticsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.14 : 0.10,
    );
    final selectedColor = isDark ? Colors.white : const Color(0xFF10100D);
    final inactiveColor = theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.70 : 0.66,
    );

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: period == _AnalyticsPeriod.year
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selectedColor,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _AnalyticsPeriodButton(
                  label: 'Мес',
                  selected: period == _AnalyticsPeriod.month,
                  activeTextColor: isDark ? const Color(0xFF10100D) : Colors.white,
                  inactiveTextColor: inactiveColor,
                  onTap: () => onChanged(_AnalyticsPeriod.month),
                ),
              ),
              Expanded(
                child: _AnalyticsPeriodButton(
                  label: 'Год',
                  selected: period == _AnalyticsPeriod.year,
                  activeTextColor: isDark ? const Color(0xFF10100D) : Colors.white,
                  inactiveTextColor: inactiveColor,
                  onTap: () => onChanged(_AnalyticsPeriod.year),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnalyticsPeriodButton extends StatelessWidget {
  const _AnalyticsPeriodButton({
    required this.label,
    required this.selected,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        style: TextStyle(
          color: selected ? activeTextColor : inactiveTextColor,
          fontSize: 14.5,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
        child: Center(child: Text(label)),
      ),
    );
  }
}

class _AnalyticsHero extends StatelessWidget {
  const _AnalyticsHero({
    required this.amount,
    required this.label,
    required this.subtitle,
  });

  final double amount;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  rub(amount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 34,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.analytics_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({
    required this.totalCost,
    required this.averageCheck,
    required this.yearlyCost,
    required this.possibleSavings,
    required this.activeCount,
    required this.previousCost,
    required this.isYear,
  });

  final double totalCost;
  final double averageCheck;
  final double yearlyCost;
  final double possibleSavings;
  final int activeCount;
  final double previousCost;
  final bool isYear;

  @override
  Widget build(BuildContext context) {
    final previousAverage = activeCount == 0 ? 0.0 : previousCost / activeCount;
    final totalTitle = isYear ? 'Всего за год' : 'Всего за месяц';
    final forecastTitle = isYear ? 'Прогноз месяца' : 'Прогноз года';

    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.04,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _MetricCard(
          icon: Icons.payments_outlined,
          accent: Theme.of(context).colorScheme.primary,
          title: totalTitle,
          value: rub(totalCost),
          subtitle: _trendLabel(totalCost, previousCost),
          detailsTitle: totalTitle,
          detailsText:
              'Считаем сумму всех активных подписок за выбранный период. Переключатель «Мес / Год» меняет отображение без изменения самих подписок.',
        ),
        _MetricCard(
          icon: Icons.receipt_long_outlined,
          accent: AppColors.blue,
          title: 'Средний чек',
          value: rub(averageCheck),
          subtitle: activeCount == 0
              ? 'нет подписок'
              : _trendLabel(averageCheck, previousAverage),
          detailsTitle: 'Средний чек',
          detailsText:
              'Берём траты за выбранный период и делим их на количество активных подписок.',
        ),
        _MetricCard(
          icon: Icons.trending_up_rounded,
          accent: AppColors.purple,
          title: forecastTitle,
          value: rub(isYear ? totalCost / 12 : yearlyCost),
          subtitle: isYear ? 'год / 12' : 'текущий месяц × 12',
          detailsTitle: forecastTitle,
          detailsText: isYear
              ? 'Годовой прогноз делится на 12, чтобы быстро увидеть среднюю нагрузку на месяц.'
              : 'Текущие траты за месяц умножаются на 12. Это быстрый прогноз без учёта будущих изменений цен.',
        ),
        _MetricCard(
          icon: Icons.savings_outlined,
          accent: AppColors.green,
          title: 'Можно сэкономить',
          value: rub(possibleSavings),
          subtitle: 'рекомендаций пока нет',
          detailsTitle: 'Можно сэкономить',
          detailsText:
              'Здесь будет сумма трёх лучших рекомендаций по экономии. Пока база альтернатив не подключена, значение честно остаётся 0 ₽.',
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.detailsTitle,
    required this.detailsText,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final String subtitle;
  final String detailsTitle;
  final String detailsText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showAnalyticsDetails(
        context,
        title: detailsTitle,
        text: detailsText,
      ),
      borderRadius: BorderRadius.circular(24),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              top: -28,
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _muted(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    Text(
                      'Подробнее',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsSection extends StatelessWidget {
  const _AnalyticsSection({
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              if (action != null) action!,
            ],
          ),
        ),
        child,
        const SizedBox(height: 18),
      ],
    );
  }
}

class _CategoryFocusCard extends StatelessWidget {
  const _CategoryFocusCard({
    required this.categories,
    required this.activeSubscriptions,
    required this.total,
  });

  final List<_CategoryExpense> categories;
  final List<Subscription> activeSubscriptions;
  final double total;

  @override
  Widget build(BuildContext context) {
    final topCategories = categories.take(3).toList();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final chart = InkWell(
                onTap: () => _showAnalyticsDetails(
                  context,
                  title: 'Категории трат',
                  text:
                      'Круг показывает долю каждой категории в текущих ежемесячных расходах. Нажми на категорию ниже, чтобы увидеть подписки внутри неё.',
                ),
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  width: 154,
                  height: 154,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _CategoryDonutPainter(
                        categories: categories,
                        borderColor: _border(context),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Всего',
                              style: TextStyle(
                                color: _muted(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rub(total),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );

              final legend = Column(
                children: topCategories
                    .map(
                      (item) => _CategoryLegendRow(
                        category: item,
                        subscriptions: activeSubscriptions,
                      ),
                    )
                    .toList(),
              );

              if (constraints.maxWidth < 360) {
                return Column(
                  children: [
                    Center(child: chart),
                    const SizedBox(height: 16),
                    legend,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  chart,
                  const SizedBox(width: 18),
                  Expanded(child: legend),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: _border(context)),
          const SizedBox(height: 8),
          ...categories.map(
            (item) => _CategorySpendRow(
              category: item,
              subscriptions: activeSubscriptions,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryLegendRow extends StatelessWidget {
  const _CategoryLegendRow({
    required this.category,
    required this.subscriptions,
  });

  final _CategoryExpense category;
  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showCategoryDetails(
        context,
        category: category,
        subscriptions: subscriptions,
      ),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: category.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${category.percent.toStringAsFixed(0)}% расходов',
                    style: TextStyle(
                      color: _muted(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              rub(category.amount),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySpendRow extends StatelessWidget {
  const _CategorySpendRow({
    required this.category,
    required this.subscriptions,
  });

  final _CategoryExpense category;
  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    final trend = _categoryTrend(context, category);

    return InkWell(
      onTap: () => _showCategoryDetails(
        context,
        category: category,
        subscriptions: subscriptions,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: category.color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${category.percent.toStringAsFixed(0)}% от месяца',
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      rub(category.amount),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(trend.icon, size: 15, color: trend.color),
                        const SizedBox(width: 3),
                        Text(
                          trend.label,
                          style: TextStyle(
                            color: trend.color,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: _muted(context), size: 18),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (category.percent / 100).clamp(0.0, 1.0).toDouble(),
                minHeight: 7,
                backgroundColor: _border(context),
                valueColor: AlwaysStoppedAnimation<Color>(category.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryDonutPainter extends CustomPainter {
  const _CategoryDonutPainter({
    required this.categories,
    required this.borderColor,
  });

  final List<_CategoryExpense> categories;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (categories.isEmpty) return;

    var startAngle = -math.pi / 2;

    final segmentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    for (final category in categories) {
      final sweepAngle = math.max(0.03, (category.percent / 100) * math.pi * 2);
      segmentPaint.color = category.color;

      canvas.drawArc(rect, startAngle, sweepAngle, false, segmentPaint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryDonutPainter oldDelegate) {
    if (oldDelegate.borderColor != borderColor) return true;
    if (oldDelegate.categories.length != categories.length) return true;

    for (var index = 0; index < categories.length; index++) {
      final oldCategory = oldDelegate.categories[index];
      final category = categories[index];

      if (oldCategory.name != category.name ||
          oldCategory.amount != category.amount ||
          oldCategory.percent != category.percent ||
          oldCategory.previousAmount != category.previousAmount ||
          oldCategory.color != category.color) {
        return true;
      }
    }

    return false;
  }
}

class _InsightGrid extends StatelessWidget {
  const _InsightGrid({
    required this.activeSubscriptions,
    required this.categories,
    required this.upcoming,
    required this.mostExpensive,
  });

  final List<Subscription> activeSubscriptions;
  final List<_CategoryExpense> categories;
  final List<Subscription> upcoming;
  final Subscription? mostExpensive;

  @override
  Widget build(BuildContext context) {
    final topSubscription = mostExpensive;
    final topCategory = categories.isEmpty ? null : categories.first;
    final nextPayment = upcoming.isEmpty ? null : upcoming.first;

    return Column(
      children: [
        _InsightCard(
          icon: Icons.local_fire_department_outlined,
          accent: AppColors.danger,
          title: 'Самая дорогая подписка',
          value: topSubscription == null ? 'Нет данных' : topSubscription.title,
          subtitle: topSubscription == null
              ? 'Добавь подписки, чтобы увидеть главный расход'
              : '${rub(monthlyEquivalent(topSubscription.price, topSubscription.period))} в месяц',
          onTap: topSubscription == null
              ? null
              : () => openSubscriptionDetail(context, topSubscription),
        ),
        const SizedBox(height: 12),
        _InsightCard(
          icon: Icons.pie_chart_outline_rounded,
          accent: AppColors.orange,
          title: 'Главная категория',
          value: topCategory == null ? 'Нет данных' : topCategory.name,
          subtitle: topCategory == null
              ? 'Категорий пока нет'
              : '${topCategory.percent.toStringAsFixed(0)}% расходов • ${rub(topCategory.amount)}',
          onTap: topCategory == null
              ? null
              : () => _showCategoryDetails(
                    context,
                    category: topCategory,
                    subscriptions: activeSubscriptions,
                  ),
        ),
        const SizedBox(height: 12),
        _InsightCard(
          icon: Icons.event_available_outlined,
          accent: AppColors.blue,
          title: 'Ближайшее списание',
          value: nextPayment == null ? 'Нет списаний' : nextPayment.title,
          subtitle: nextPayment == null
              ? 'Платежей в календаре нет'
              : '${formatShortDate(nextPayment.nextPaymentDate)} • ${rub(nextPayment.price)}',
          onTap: nextPayment == null
              ? null
              : () => openSubscriptionDetail(context, nextPayment),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accent, size: 23),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _muted(context),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _muted(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: _muted(context), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpendingDynamicsCard extends StatelessWidget {
  const _SpendingDynamicsCard({
    required this.months,
    required this.activeSubscriptions,
  });

  final List<_MonthExpense> months;
  final List<Subscription> activeSubscriptions;

  @override
  Widget build(BuildContext context) {
    final maxValue = months.fold<double>(
      1,
      (max, item) => item.amount > max ? item.amount : max,
    );

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Последние 7 месяцев',
            style: TextStyle(
              color: _muted(context),
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 12),
          ...months.map((item) {
            final factor = (item.amount / maxValue).clamp(0.04, 1.0).toDouble();

            return InkWell(
              onTap: () => _showMonthDetails(
                context,
                month: item,
                subscriptions: activeSubscriptions,
              ),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 42,
                      child: Text(
                        item.label,
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: factor,
                          minHeight: 13,
                          backgroundColor: _accentTrackBackground(context),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 74,
                      child: Text(
                        rub(item.amount),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UpcomingAnalyticsCard extends StatelessWidget {
  const _UpcomingAnalyticsCard({required this.subscriptions});

  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: subscriptions.map((item) {
        final days = daysUntil(item.nextPaymentDate);
        final isSoon = days <= 3;
        final background = isSoon
            ? _accentCardBackground(context)
            : Theme.of(context).colorScheme.surface;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _border(context)),
          ),
          child: InkWell(
            onTap: () => openSubscriptionDetail(context, item),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SubscriptionAvatar(subscription: item, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          formatShortDate(item.nextPaymentDate),
                          style: TextStyle(
                            color: _muted(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        rub(item.price),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _daysLabel(days),
                        style: TextStyle(
                          color: isSoon ? _accentChipText(context) : _muted(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ExpensiveSubscriptionsCard extends StatelessWidget {
  const _ExpensiveSubscriptionsCard({required this.subscriptions});

  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: subscriptions.map((item) {
        final monthPrice = monthlyEquivalent(item.price, item.period);
        final yearPrice = monthPrice * 12;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _border(context)),
          ),
          child: InkWell(
            onTap: () => openSubscriptionDetail(context, item),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SubscriptionAvatar(subscription: item, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${item.category} • ${periodLabel(item.period)}',
                          style: TextStyle(
                            color: _muted(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        rub(monthPrice),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${rub(yearPrice)} в год',
                        style: TextStyle(
                          color: _muted(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}


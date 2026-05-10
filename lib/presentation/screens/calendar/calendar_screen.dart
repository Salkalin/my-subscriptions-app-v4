import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/app_models.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../providers/app_state_scope.dart';
import '../subscriptions/subscriptions_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final grouped = <String, List<Subscription>>{};

    for (final sub in app.activeSubscriptions) {
      final key = formatDate(sub.nextPaymentDate);
      grouped.putIfAbsent(key, () => []).add(sub);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Календарь', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (grouped.isEmpty)
            const EmptyState(title: 'Календарь пуст', subtitle: 'Добавь активные подписки')
          else
            ...grouped.entries.map((entry) {
              final firstDate = entry.value.first.nextPaymentDate;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: entry.key,
                    action: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _calendarChipBackground(context),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        relativeDateLabel(firstDate),
                        style: _calendarInter(
                          color: _calendarChipText(context),
                          fontSize: 12,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  ...entry.value.map(
                    (item) => AppCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SubscriptionAvatar(subscription: item),
                        title: Text(
                          item.title,
                          style: _calendarInter(
                            color: _calendarText(context),
                            fontSize: 15,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            item.category,
                            style: _calendarInter(
                              color: _calendarMuted(context),
                              fontSize: 13,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        trailing: Text(
                          rub(item.price),
                          style: _calendarSpace(
                            color: _calendarText(context),
                            fontSize: 15,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        onTap: () => openSubscriptionDetail(context, item),
                      ),
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}


Color _calendarChipBackground(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final primary = theme.colorScheme.primary;

  return Color.lerp(
    primary,
    theme.colorScheme.surface,
    isDark ? 0.76 : 0.84,
  )!;
}

Color _calendarChipText(BuildContext context) {
  final theme = Theme.of(context);
  final primary = theme.colorScheme.primary;
  final hsl = HSLColor.fromColor(primary);

  if (theme.brightness == Brightness.dark) {
    return hsl
        .withSaturation((hsl.saturation * 1.12).clamp(0.45, 1.0).toDouble())
        .withLightness((hsl.lightness + 0.18).clamp(0.62, 0.82).toDouble())
        .toColor();
  }

  return hsl
      .withSaturation((hsl.saturation * 1.08).clamp(0.45, 1.0).toDouble())
      .withLightness((hsl.lightness * 0.62).clamp(0.24, 0.42).toDouble())
      .toColor();
}

Color _calendarText(BuildContext context) {
  return Theme.of(context).colorScheme.onSurface;
}

Color _calendarMuted(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return theme.colorScheme.onSurface.withValues(
    alpha: isDark ? 0.78 : 0.72,
  );
}

TextStyle _calendarInter({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.inter(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

TextStyle _calendarSpace({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );
}

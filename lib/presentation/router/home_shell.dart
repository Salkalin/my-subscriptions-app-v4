import 'package:flutter/material.dart';

import '../screens/calendar/calendar_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/subscriptions/subscriptions_screen.dart';
import '../screens/wallet/wallet_screen.dart';


class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: index,
        children: [
          DashboardScreen(
            onOpenWallet: () => setState(() => index = 3),
          ),
          const SubscriptionsScreen(),
          const CalendarScreen(),
          const WalletScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (value) => setState(() => index = value),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.subscriptions_outlined), label: 'Подписки'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'Календарь'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Кошелёк'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профиль'),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/app_services.dart';
import 'data/notification_toggle.dart';
import 'screens/onboarding_screen.dart';
import 'screens/payment_history_screen.dart';
import 'screens/reminder_screen.dart';
import 'screens/vehicle_list_screen.dart';
import 'theme.dart';

class PajakApp extends StatelessWidget {
  const PajakApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pengingat Pajak',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('id', 'ID'),
    supportedLocales: const [Locale('id', 'ID')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: AppServices.instance.settings.onboardingDone ? const HomeShell() : const OnboardingScreen(),
  );
}

/// Tiga tab: Kendaraan, Pengingat, Riwayat.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;
  Timer? _midnight;

  void goTo(int tab) => setState(() => _tab = tab);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
    syncNotificationPermission();
  }

  /// Hitung ulang banner/status tepat setelah tengah malam bila app tetap terbuka.
  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    _midnight = Timer(next.difference(now), () {
      AppServices.instance.changes.value++;
      _scheduleMidnight();
    });
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Banner dan status dihitung ulang saat aplikasi kembali ke depan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleMidnight();
      AppServices.instance.changes.value++;
      syncNotificationPermission();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: [
        VehicleListScreen(onOpenReminders: () => goTo(1)),
        const ReminderScreen(),
        const PaymentHistoryScreen(),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: goTo,
      destinations: const [
        NavigationDestination(
          key: Key('tabKendaraan'),
          icon: Icon(Icons.directions_car_outlined),
          selectedIcon: Icon(Icons.directions_car, color: AppColors.act),
          label: 'Kendaraan',
        ),
        NavigationDestination(
          key: Key('tabPengingat'),
          icon: Icon(Icons.notifications_outlined),
          selectedIcon: Icon(Icons.notifications, color: AppColors.act),
          label: 'Pengingat',
        ),
        NavigationDestination(
          key: Key('tabRiwayat'),
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long, color: AppColors.act),
          label: 'Riwayat',
        ),
      ],
    ),
  );
}

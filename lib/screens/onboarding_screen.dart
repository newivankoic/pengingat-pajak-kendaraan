import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/app_services.dart';
import '../data/notification_toggle.dart';
import '../theme.dart';
import '../widgets/plate.dart';

/// Layar 08: buka pertama, menjelaskan jadwal pengingat. Hanya tampil sekali.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _busy = false; // cegah dobel tap selama dialog izin terbuka

  Future<void> _finish(BuildContext context, {required bool askPermission}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var denied = !askPermission;
    if (askPermission) {
      denied = await setNotifications(true) != ToggleResult.on;
    }
    await AppServices.instance.settings.setOnboardingDone();
    nav.pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    if (denied) messenger.showSnackBar(const SnackBar(content: Text(deniedMessage)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Plate('B 4721 KJT', size: PlateSize.large),
            const SizedBox(height: 28),
            const Text(
              'Biar nggak telat bayar pajak',
              style: TextStyle(fontFamily: kCondensed, fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Aplikasi akan mengirim notifikasi 30 hari, 7 hari, dan 1 hari sebelum jatuh tempo, juga di hari H, sekitar jam 08.00.',
              style: TextStyle(fontSize: 16, color: AppColors.ink2),
            ),
            const SizedBox(height: 20),
            _InfoBox(
              icon: Icons.notifications_active_outlined,
              bg: AppColors.surface,
              fg: AppColors.act,
              title: 'Setelah ini Android akan minta izin.',
              body: 'Pilih "Izinkan" supaya pengingat muncul walau aplikasi tertutup.',
            ),
            const SizedBox(height: 12),
            _InfoBox(
              icon: Icons.info_outline,
              bg: AppColors.dueBg,
              fg: AppColors.due,
              title: 'Kalau izin ditolak',
              body:
                  'Tidak apa-apa. Pengingat tetap muncul sebagai banner di daftar kendaraan setiap aplikasi dibuka. '
                  'Kamu bisa menyalakannya nanti di tab Pengingat.',
            ),
            const Spacer(),
            FilledButton(
              key: const Key('btnIzinkan'),
              onPressed: _busy ? null : () => _finish(context, askPermission: true),
              child: const Text('Lanjut dan izinkan notifikasi'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                key: const Key('btnNanti'),
                onPressed: _busy ? null : () => _finish(context, askPermission: false),
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: AppColors.ink),
                child: const Text('Nanti saja'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.bg, required this.fg, required this.title, required this.body});
  final IconData icon;
  final Color bg, fg;
  final String title, body;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: fg, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$title ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: body),
              ],
            ),
            style: const TextStyle(fontSize: 14, color: AppColors.ink),
          ),
        ),
      ],
    ),
  );
}

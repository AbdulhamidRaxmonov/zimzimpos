import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return ScaffoldPage(
      header: const PageHeader(title: Text('Sozlamalar')),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile
            _SectionTitle(title: 'Profil'),
            _SettingsCard(
              child: Row(children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      auth.user?.name.substring(0, 1).toUpperCase() ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(auth.user?.name ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(auth.user?.phone ?? '', style: const TextStyle(color: AppColors.textSecondary)),
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(auth.user?.roleLabel ?? '', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ]),
              ]),
            ),

            const SizedBox(height: 20),
            _SectionTitle(title: 'Restoran sozlamalari'),
            _SettingsCard(
              child: Column(children: [
                _SettingRow(icon: FluentIcons.info, label: 'Restoran nomi', value: auth.restaurant?.name ?? '-'),
                const Divider(size: 1),
                _SettingRow(icon: FluentIcons.phone, label: 'Telefon', value: auth.restaurant?.phone ?? '-'),
                const Divider(size: 1),
                _SettingRow(icon: FluentIcons.location, label: 'Manzil', value: auth.restaurant?.address ?? '-'),
                const Divider(size: 1),
                _SettingRow(icon: FluentIcons.delivery, label: 'Yetkazib berish', value: auth.restaurant?.isDeliveryAvailable == true ? 'Yoqilgan' : 'O\'chirilgan'),
              ]),
            ),

            const SizedBox(height: 20),
            _SectionTitle(title: 'Printer sozlamalari'),
            _SettingsCard(
              child: Column(children: [
                _SettingRow(icon: FluentIcons.print, label: 'Chek printeri', value: '80mm Thermal Printer'),
                const Divider(size: 1),
                _SettingRow(icon: FluentIcons.print_management, label: 'Oshxona printeri', value: 'Ulanmagan'),
              ]),
            ),

            const SizedBox(height: 20),
            _SectionTitle(title: 'Ilova'),
            _SettingsCard(
              child: Column(children: [
                _SettingRow(icon: FluentIcons.info, label: 'Versiya', value: '1.0.0'),
                const Divider(size: 1),
                _SettingRow(icon: FluentIcons.globe, label: 'API Server', value: 'localhost:8000'),
              ]),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              height: 44,
              child: Button(
                style: ButtonStyle(backgroundColor: WidgetStateProperty.all(const Color(0xFFFFEBEE))),
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FluentIcons.sign_out, color: AppColors.cancelled),
                    SizedBox(width: 8),
                    Text('Chiqish', style: TextStyle(color: AppColors.cancelled, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: child,
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _SettingRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        Text(value, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
      ]),
    );
  }
}

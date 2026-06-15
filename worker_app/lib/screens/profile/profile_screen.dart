import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<WorkerAuthProvider>();
    final orders = context.watch<WorkerOrderProvider>();
    final user   = auth.user;

    Color get roleColor {
      switch (user?.role) {
        case 'waiter': return AppColors.waiterColor;
        case 'chef':   return AppColors.chefColor;
        case 'courier':return AppColors.courierColor;
        default:       return AppColors.primary;
      }
    }

    final roleColor = user?.role == 'waiter' ? AppColors.waiterColor
        : user?.role == 'chef'   ? AppColors.chefColor
        : user?.role == 'courier'? AppColors.courierColor
        : AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SingleChildScrollView(
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF1E2128), Color(0xFF2C3E50)],
              ),
            ),
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: roleColor, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: roleColor.withOpacity(0.4), blurRadius: 20)]),
                child: Center(
                  child: Text(
                    user?.name.substring(0, 1).toUpperCase() ?? '?',
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(user?.name ?? '', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user?.phone ?? '', style: const TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: roleColor, borderRadius: BorderRadius.circular(20)),
                child: Text(user?.roleLabel ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ]),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              // Stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  _StatChip(label: 'Faol', value: '${orders.orders.length}', color: AppColors.primary),
                  const SizedBox(width: 12),
                  _StatChip(label: 'Bugun', value: '—', color: AppColors.accent),
                ]),
              ),
              const SizedBox(height: 12),

              // Settings
              _SettingsCard(items: [
                _SettingItem(icon: Icons.notifications_outlined, label: 'Bildirishnomalar', onTap: () {}),
                _SettingItem(icon: Icons.language_outlined, label: "Til: O'zbek", onTap: () {}),
                _SettingItem(icon: Icons.brightness_6_outlined, label: 'Mavzu', onTap: () {}),
                _SettingItem(icon: Icons.info_outline, label: 'Versiya: 1.0.0', onTap: () {}),
              ]),
              const SizedBox(height: 12),

              _SettingsCard(items: [
                _SettingItem(
                  icon: Icons.logout_rounded,
                  label: 'Chiqish',
                  color: AppColors.error,
                  onTap: () async {
                    await auth.logout();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    }
                  },
                ),
              ]),

              const SizedBox(height: 20),
              const Text('ZimZim Worker v1.0.0', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatChip({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ]),
    ),
  );
}

class _SettingsCard extends StatelessWidget {
  final List<_SettingItem> items;
  const _SettingsCard({required this.items});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(
      children: List.generate(items.length, (i) => Column(children: [
        items[i],
        if (i < items.length - 1) const Divider(height: 1, indent: 56),
      ])),
    ),
  );
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _SettingItem({required this.icon, required this.label, required this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: c),
      ),
      title: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color ?? AppColors.textPrimary)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
      onTap: onTap,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        backgroundColor: AppColors.bgLight,
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.person_outline, size: 80, color: AppColors.textHint),
          const SizedBox(height: 16),
          const Text('Kirish talab etiladi', style: AppText.h3),
          const SizedBox(height: 8),
          const Text('Profil ko\'rish uchun kiring', style: AppText.bodySecondary),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: const Text('Kirish'),
            ),
          ),
        ])),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 60, 16, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1E2128), Color(0xFF2C3E50)]),
              ),
              child: Row(children: [
                Container(
                  width: 64, height: 64,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Center(child: Text(
                    auth.user!.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  )),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(auth.user!.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(auth.user!.phone, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 16),

            // Menu items
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _ProfileCard(items: [
                    _ProfileItem(icon: Icons.person_outline, label: 'Profil ma\'lumotlari', onTap: () {}),
                    _ProfileItem(icon: Icons.location_on_outlined, label: 'Manzillarim', onTap: () {}),
                    _ProfileItem(icon: Icons.receipt_long_outlined, label: 'Zakaz tarixi', onTap: () {}),
                  ]),
                  const SizedBox(height: 12),
                  _ProfileCard(items: [
                    _ProfileItem(icon: Icons.notifications_outlined, label: 'Bildirishnomalar', onTap: () {}),
                    _ProfileItem(icon: Icons.language_outlined, label: 'Til: O\'zbek', onTap: () {}),
                    _ProfileItem(icon: Icons.help_outline, label: 'Yordam', onTap: () {}),
                  ]),
                  const SizedBox(height: 12),
                  _ProfileCard(items: [
                    _ProfileItem(
                      icon: Icons.logout_rounded,
                      label: 'Chiqish',
                      iconColor: AppColors.error,
                      onTap: () async {
                        await auth.logout();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                        }
                      },
                    ),
                  ]),
                  const SizedBox(height: 30),
                  const Text('ZimZim v1.0.0', style: AppText.small),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final List<_ProfileItem> items;
  const _ProfileCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: List.generate(items.length, (i) => Column(
          children: [
            items[i],
            if (i < items.length - 1) const Divider(height: 1, indent: 56),
          ],
        )),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  const _ProfileItem({required this.icon, required this.label, required this.onTap, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(color: (iconColor ?? AppColors.primary).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 20, color: iconColor ?? AppColors.primary),
      ),
      title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}

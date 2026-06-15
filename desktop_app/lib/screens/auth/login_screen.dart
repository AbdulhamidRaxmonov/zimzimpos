import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _phoneController.text.trim(),
      _passwordController.text,
    );
    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        FluentPageRoute(builder: (_) => const MainShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      content: Row(
        children: [
          // Left - Branding
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E2128), Color(0xFF2C3E50)],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(FluentIcons.restaurant_menu, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'ZimZim POS',
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Restoran boshqaruv tizimi',
                    style: TextStyle(fontSize: 18, color: Color(0xFFAAAAAA)),
                  ),
                  const SizedBox(height: 48),
                  const _FeatureItem(icon: FluentIcons.order_management, text: 'Real-vaqt zakaz kuzatuvi'),
                  const _FeatureItem(icon: FluentIcons.table_computed, text: 'Stol va joy boshqaruvi'),
                  const _FeatureItem(icon: FluentIcons.analytics, text: 'Hisobot va statistika'),
                  const _FeatureItem(icon: FluentIcons.people, text: 'Xodimlar boshqaruvi'),
                ],
              ),
            ),
          ),

          // Right - Login Form
          Expanded(
            flex: 2,
            child: Container(
              color: AppColors.bgLight,
              child: Center(
                child: Container(
                  width: 380,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Xush kelibsiz!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const SizedBox(height: 4),
                      const Text('Hisobingizga kiring', style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 32),

                      const Text('Telefon raqam', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 8),
                      TextBox(
                        controller: _phoneController,
                        placeholder: '+998 90 123 45 67',
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(FluentIcons.phone, size: 16, color: AppColors.textSecondary),
                        ),
                        onSubmitted: (_) => _login(),
                      ),
                      const SizedBox(height: 16),

                      const Text('Parol', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 8),
                      TextBox(
                        controller: _passwordController,
                        placeholder: '••••••••',
                        obscureText: _obscurePassword,
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(FluentIcons.lock, size: 16, color: AppColors.textSecondary),
                        ),
                        suffix: GestureDetector(
                          onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(
                              _obscurePassword ? FluentIcons.hide3 : FluentIcons.view,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        onSubmitted: (_) => _login(),
                      ),
                      const SizedBox(height: 24),

                      Consumer<AuthProvider>(
                        builder: (ctx, auth, _) {
                          if (auth.error != null) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEBEE),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(children: [
                                  const Icon(FluentIcons.error_badge, size: 16, color: AppColors.cancelled),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(auth.error!, style: const TextStyle(color: AppColors.cancelled, fontSize: 13))),
                                ]),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),

                      Consumer<AuthProvider>(
                        builder: (ctx, auth, _) => SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: FilledButton(
                            onPressed: auth.isLoading ? null : _login,
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(AppColors.primary),
                            ),
                            child: auth.isLoading
                                ? const SizedBox(width: 20, height: 20, child: ProgressRing(strokeWidth: 2))
                                : const Text('Kirish', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      const Center(
                        child: Text('Demo: +998901111111 / Admin123!', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 40),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 15)),
        ],
      ),
    );
  }
}

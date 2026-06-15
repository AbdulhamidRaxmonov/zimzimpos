import 'dart:async';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'orders/orders_screen.dart';
import 'menu/menu_screen.dart';
import 'tables/tables_screen.dart';
import 'staff/staff_screen.dart';
import 'reports/reports_screen.dart';
import 'settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // Har 15 soniyada live zakazlarni yangilash
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) context.read<OrderProvider>().loadLiveOrders();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _loadInitialData() {
    final orders = context.read<OrderProvider>();
    orders.loadLiveOrders();
    orders.loadDailyStats();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>();

    return NavigationView(
      appBar: NavigationAppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(FluentIcons.restaurant_menu, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('ZimZim POS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                if (auth.restaurant != null)
                  Text(auth.restaurant!.name, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        actions: Row(
          children: [
            // Live orders badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: orders.liveOrders.isEmpty ? AppColors.bgLight : AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: orders.liveOrders.isEmpty ? AppColors.textSecondary : AppColors.ready,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${orders.liveOrders.length} zakaz',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ]),
            ),
            const SizedBox(width: 16),
            // User info
            Row(children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    auth.user?.name.substring(0, 1).toUpperCase() ?? 'A',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(auth.user?.name ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(auth.user?.roleLabel ?? '', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(FluentIcons.sign_out, size: 16),
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                },
              ),
            ]),
            const SizedBox(width: 16),
          ],
        ),
      ),
      pane: NavigationPane(
        selected: _selectedIndex,
        onChanged: (i) => setState(() => _selectedIndex = i),
        displayMode: PaneDisplayMode.compact,
        size: const NavigationPaneSize(openWidth: 220, compactWidth: 56),
        items: [
          PaneItem(
            icon: const Icon(FluentIcons.view_dashboard),
            title: const Text('Dashboard'),
            body: const DashboardScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.order_management),
            title: const Text('Zakazlar'),
            body: const OrdersScreen(),
            infoBadge: orders.liveOrders.isNotEmpty
                ? InfoBadge(source: Text('${orders.pendingOrders.length}'))
                : null,
          ),
          PaneItem(
            icon: const Icon(FluentIcons.table_computed),
            title: const Text('Stollar'),
            body: const TablesScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.product_catalog),
            title: const Text('Menyu'),
            body: const MenuScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.people),
            title: const Text('Xodimlar'),
            body: const StaffScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.analytics),
            title: const Text('Hisobotlar'),
            body: const ReportsScreen(),
          ),
          PaneItemSeparator(),
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('Sozlamalar'),
            body: const SettingsScreen(),
          ),
        ],
      ),
    );
  }
}

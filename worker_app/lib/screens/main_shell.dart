import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/table_provider.dart';
import '../theme/app_theme.dart';
import 'waiter/waiter_home_screen.dart';
import 'kitchen/kitchen_screen.dart';
import 'courier/courier_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _refreshData(),
    );
  }

  @override
  void dispose() { _refreshTimer?.cancel(); super.dispose(); }

  void _loadInitialData() {
    final auth = context.read<WorkerAuthProvider>();
    final orderProvider = context.read<WorkerOrderProvider>();
    final tableProvider = context.read<WaiterTableProvider>();

    if (auth.user?.isWaiter == true || auth.user?.isCashier == true) {
      orderProvider.loadWaiterOrders();
      tableProvider.loadTables();
    } else if (auth.user?.isChef == true) {
      orderProvider.loadKitchenQueue();
    } else if (auth.user?.isCourier == true) {
      orderProvider.loadDeliveries();
    }
  }

  void _refreshData() {
    if (!mounted) return;
    final auth = context.read<WorkerAuthProvider>();
    final orderProvider = context.read<WorkerOrderProvider>();
    if (auth.user?.isWaiter == true || auth.user?.isCashier == true) {
      orderProvider.loadWaiterOrders();
    } else if (auth.user?.isChef == true) {
      orderProvider.loadKitchenQueue();
    } else if (auth.user?.isCourier == true) {
      orderProvider.loadDeliveries();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<WorkerAuthProvider>();
    final orders = context.watch<WorkerOrderProvider>();
    final user = auth.user;

    final pages = _buildPages(user?.role ?? '');

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _buildNavItems(user?.role ?? '', orders),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPages(String role) {
    if (role == 'waiter' || role == 'cashier') {
      return const [WaiterHomeScreen(), ProfileScreen()];
    } else if (role == 'chef') {
      return const [KitchenScreen(), ProfileScreen()];
    } else if (role == 'courier') {
      return const [CourierScreen(), ProfileScreen()];
    }
    return const [WaiterHomeScreen(), ProfileScreen()];
  }

  List<Widget> _buildNavItems(String role, WorkerOrderProvider orders) {
    final activeCount = orders.orders.length;

    if (role == 'waiter' || role == 'cashier') {
      return [
        _NavBtn(icon: Icons.table_restaurant_rounded, label: 'Stollar', index: 0, current: _currentIndex, badge: activeCount, onTap: (i) => setState(() => _currentIndex = i)),
        _NavBtn(icon: Icons.person_rounded, label: 'Profil', index: 1, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
      ];
    } else if (role == 'chef') {
      return [
        _NavBtn(icon: Icons.kitchen_rounded, label: 'Oshxona', index: 0, current: _currentIndex, badge: activeCount, onTap: (i) => setState(() => _currentIndex = i)),
        _NavBtn(icon: Icons.person_rounded, label: 'Profil', index: 1, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
      ];
    } else if (role == 'courier') {
      return [
        _NavBtn(icon: Icons.delivery_dining_rounded, label: 'Yetkazish', index: 0, current: _currentIndex, badge: activeCount, onTap: (i) => setState(() => _currentIndex = i)),
        _NavBtn(icon: Icons.person_rounded, label: 'Profil', index: 1, current: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
      ];
    }
    return [];
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index, current;
  final int badge;
  final void Function(int) onTap;

  const _NavBtn({required this.icon, required this.label, required this.index, required this.current, this.badge = 0, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 26, color: isSelected ? AppColors.primary : AppColors.textSecondary),
                if (badge > 0)
                  Positioned(
                    right: -8, top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                      child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: isSelected ? AppColors.primary : AppColors.textSecondary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

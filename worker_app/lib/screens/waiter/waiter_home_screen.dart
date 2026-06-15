import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/table_provider.dart';
import '../../theme/app_theme.dart';
import 'table_orders_screen.dart';
import 'create_order_screen.dart';

class WaiterHomeScreen extends StatefulWidget {
  const WaiterHomeScreen({super.key});
  @override
  State<WaiterHomeScreen> createState() => _WaiterHomeScreenState();
}

class _WaiterHomeScreenState extends State<WaiterHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<WorkerAuthProvider>();
    final orders = context.watch<WorkerOrderProvider>();
    final tables = context.watch<WaiterTableProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(auth.user?.name ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(auth.user?.roleLabel ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          // Refresh btn
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              orders.loadWaiterOrders();
              tables.loadTables();
            },
          ),
          // Faol zakazlar badge
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: orders.orders.isEmpty ? AppColors.bgLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(children: [
              Icon(Icons.receipt_rounded, size: 14, color: orders.orders.isEmpty ? AppColors.textSecondary : AppColors.primary),
              const SizedBox(width: 4),
              Text('${orders.orders.length}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: orders.orders.isEmpty ? AppColors.textSecondary : AppColors.primary)),
            ]),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.table_restaurant_rounded, size: 18),
                const SizedBox(width: 6),
                Text('Stollar (${tables.tables.length})'),
              ]),
            ),
            Tab(
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.receipt_long_rounded, size: 18),
                const SizedBox(width: 6),
                Text('Zakazlar (${orders.orders.length})'),
              ]),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _TablesTab(tables: tables),
          _OrdersTab(orders: orders),
        ],
      ),
    );
  }
}

// ─── Tables Tab ───────────────────────────
class _TablesTab extends StatelessWidget {
  final WaiterTableProvider tables;
  const _TablesTab({required this.tables});

  @override
  Widget build(BuildContext context) {
    if (tables.isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: tables.loadTables,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status summary
            Row(children: [
              _StatusChip(label: "Bo'sh", count: tables.statusCounts['available'] ?? 0, color: AppColors.accent),
              const SizedBox(width: 8),
              _StatusChip(label: 'Band', count: tables.statusCounts['occupied'] ?? 0, color: AppColors.error),
              const SizedBox(width: 8),
              _StatusChip(label: 'Bron', count: tables.statusCounts['reserved'] ?? 0, color: AppColors.warning),
            ]),
            const SizedBox(height: 14),

            // Tables grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.85,
              ),
              itemCount: tables.tables.length,
              itemBuilder: (ctx, i) => _TableCard(table: tables.tables[i]),
            ),
          ],
        ),
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  final WorkerTable table;
  const _TableCard({required this.table});

  Color get _color {
    switch (table.status) {
      case 'available': return AppColors.accent;
      case 'occupied':  return AppColors.error;
      case 'reserved':  return AppColors.warning;
      case 'cleaning':  return AppColors.info;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (table.isOccupied && table.activeOrder != null) {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => TableOrdersScreen(table: table),
          ));
        } else if (table.isAvailable) {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => CreateOrderScreen(table: table),
          ));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _color.withOpacity(0.3), width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: _color.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(Icons.table_restaurant_rounded, color: _color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(table.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text('${table.capacity} kishi', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Text(table.statusLabel, style: TextStyle(fontSize: 10, color: _color, fontWeight: FontWeight.bold)),
            ),
            if (table.activeOrder != null) ...[
              const SizedBox(height: 4),
              Text(
                '${(table.activeOrder!.total / 1000).toStringAsFixed(0)}K so\'m',
                style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
              Text(
                table.activeOrder!.waitTime.inMinutes < 60
                    ? '${table.activeOrder!.waitTime.inMinutes} daq'
                    : '${table.activeOrder!.waitTime.inHours}s',
                style: TextStyle(fontSize: 10, color: table.activeOrder!.waitTime.inMinutes > 30 ? AppColors.error : AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatusChip({required this.label, required this.count, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text('$label: $count', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

// ─── Orders Tab ───────────────────────────
class _OrdersTab extends StatelessWidget {
  final WorkerOrderProvider orders;
  const _OrdersTab({required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    if (orders.orders.isEmpty) {
      return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.check_circle_rounded, size: 72, color: AppColors.accent),
        SizedBox(height: 14),
        Text('Barcha zakazlar bajarildi!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Text("Yangi zakaz kutilmoqda...", style: TextStyle(color: AppColors.textSecondary)),
      ]));
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: orders.loadWaiterOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: orders.orders.length,
        itemBuilder: (ctx, i) => _WaiterOrderCard(order: orders.orders[i]),
      ),
    );
  }
}

class _WaiterOrderCard extends StatelessWidget {
  final WorkerOrder order;
  const _WaiterOrderCard({required this.order});

  Color get _statusColor {
    switch (order.status) {
      case 'pending':    return AppColors.pending;
      case 'confirmed':  return AppColors.confirmed;
      case 'cooking':    return AppColors.cooking;
      case 'ready':      return AppColors.ready;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReady = order.status == 'ready';
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TableOrdersScreen.fromOrder(order: order))),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isReady ? AppColors.ready.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isReady ? AppColors.ready.withOpacity(0.5) : Colors.transparent,
            width: isReady ? 1.5 : 0,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  if (isReady) const Icon(Icons.notifications_active_rounded, color: AppColors.ready, size: 16),
                  if (isReady) const SizedBox(width: 4),
                  Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: Text(order.statusLabel, style: TextStyle(color: _statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(children: [
              if (order.table != null) ...[
                Icon(Icons.table_restaurant_rounded, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(order.table!.label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(width: 12),
              ],
              Icon(Icons.people_rounded, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text('${order.personsCount} kishi', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(width: 12),
              Icon(Icons.access_time_rounded, size: 14, color: order.waitTime.inMinutes > 30 ? AppColors.error : AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(order.waitLabel, style: TextStyle(fontSize: 13, color: order.waitTime.inMinutes > 30 ? AppColors.error : AppColors.textSecondary)),
            ]),
            const SizedBox(height: 8),
            Text('${order.items.length} ta mahsulot', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${(order.total / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15)),
              if (isReady)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.ready, borderRadius: BorderRadius.circular(10)),
                  child: const Text('TAYYOR → Olib boring!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}

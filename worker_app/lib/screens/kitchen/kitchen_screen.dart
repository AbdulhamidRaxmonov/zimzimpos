import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<WorkerAuthProvider>();
    final orders = context.watch<WorkerOrderProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(auth.user?.name ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Text('Oshxona Displеyi', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
        actions: [
          // Stats
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: orders.orders.isEmpty ? AppColors.bgLight : AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: Row(children: [
              Icon(Icons.kitchen_rounded, size: 16, color: orders.orders.isEmpty ? AppColors.textSecondary : AppColors.error),
              const SizedBox(width: 4),
              Text('${orders.orders.length}', style: TextStyle(fontWeight: FontWeight.bold, color: orders.orders.isEmpty ? AppColors.textSecondary : AppColors.error)),
            ]),
          ),
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: orders.loadKitchenQueue),
        ],
      ),
      body: orders.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : orders.orders.isEmpty
              ? _EmptyKitchen()
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: orders.loadKitchenQueue,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: orders.orders.length,
                    itemBuilder: (ctx, i) => _KitchenOrderCard(order: orders.orders[i]),
                  ),
                ),
    );
  }
}

class _EmptyKitchen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle_rounded, size: 54, color: AppColors.accent),
        ),
        const SizedBox(height: 20),
        const Text('Oshxona bo\'sh!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Yangi zakaz kutilmoqda...', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
      ]),
    );
  }
}

class _KitchenOrderCard extends StatefulWidget {
  final WorkerOrder order;
  const _KitchenOrderCard({required this.order});
  @override
  State<_KitchenOrderCard> createState() => _KitchenOrderCardState();
}

class _KitchenOrderCardState extends State<_KitchenOrderCard> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.03).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Yangi zakaz uchun vibration
    if (widget.order.status == 'confirmed') {
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() { _pulseCtrl.dispose(); super.dispose(); }

  Color get _urgencyColor {
    final mins = widget.order.waitTime.inMinutes;
    if (mins > 20) return AppColors.error;
    if (mins > 10) return AppColors.warning;
    return AppColors.confirmed;
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<WorkerOrderProvider>();
    final order = widget.order;
    final isNew = order.status == 'confirmed';

    return ScaleTransition(
      scale: isNew ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _urgencyColor.withOpacity(0.4), width: 1.5),
          boxShadow: [BoxShadow(color: _urgencyColor.withOpacity(0.1), blurRadius: 12, spreadRadius: 1)],
        ),
        child: Column(children: [
          // Header
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _urgencyColor.withOpacity(0.06),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(children: [
                // Timer indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _urgencyColor, borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    const Icon(Icons.timer_rounded, size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(order.waitLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ]),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(order.table != null ? order.table!.label : order.typeLabel, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ])),
                // Progress
                Text('${order.readyCount}/${order.items.length}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: order.allItemsReady ? AppColors.accent : AppColors.textPrimary)),
                const SizedBox(width: 8),
                Icon(_isExpanded ? Icons.expand_less : Icons.expand_more, color: AppColors.textSecondary),
              ]),
            ),
          ),

          // Items (collapsible)
          if (_isExpanded) ...[
            const Divider(height: 1),
            ...order.items.map((item) => _KitchenItemRow(
              item: item,
              onReady: () => orderProvider.markItemReady(order.id, item.id),
            )),
          ],

          // Action buttons
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              if (order.status == 'confirmed')
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: orderProvider.isActionLoading ? null : () => orderProvider.startCooking(order.id),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('Boshlash'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.warning, side: const BorderSide(color: AppColors.warning)),
                  ),
                ),
              if (order.status == 'confirmed') const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: orderProvider.isActionLoading ? null : () async {
                    HapticFeedback.mediumImpact();
                    await orderProvider.markOrderReady(order.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('✅ Zakaz tayyor! Ofitsiant xabardor qilindi'),
                        backgroundColor: AppColors.accent,
                      ));
                    }
                  },
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: orderProvider.isActionLoading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Tayyor!'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _KitchenItemRow extends StatelessWidget {
  final WorkerOrderItem item;
  final VoidCallback onReady;
  const _KitchenItemRow({required this.item, required this.onReady});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.isReady ? null : onReady,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: item.isReady ? AppColors.accent.withOpacity(0.04) : Colors.transparent,
          border: Border(bottom: BorderSide(color: AppColors.divider.withOpacity(0.6))),
        ),
        child: Row(children: [
          // Qty bubble
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: item.isReady ? AppColors.accent : AppColors.error,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Text('${item.quantity}x', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.productName, style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600,
                decoration: item.isReady ? TextDecoration.lineThrough : null,
                color: item.isReady ? AppColors.textSecondary : AppColors.textPrimary,
              )),
              if (item.notes != null && item.notes!.isNotEmpty)
                Text('📝 ${item.notes}', style: const TextStyle(fontSize: 11, color: AppColors.warning)),
            ]),
          ),
          if (item.isReady)
            const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 24)
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.divider),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('✓ Tayyor', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ),
        ]),
      ),
    );
  }
}

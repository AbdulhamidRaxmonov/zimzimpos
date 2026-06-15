import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';

class TableOrdersScreen extends StatelessWidget {
  final WorkerTable? table;
  final WorkerOrder? order;

  const TableOrdersScreen({super.key, this.table, this.order});
  const TableOrdersScreen.fromOrder({super.key, required WorkerOrder order}) : table = null, order = order;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<WorkerOrderProvider>();

    // Stolga tegishli aktiv zakazni topish
    WorkerOrder? activeOrder = order;
    if (activeOrder == null && table?.activeOrder != null) {
      activeOrder = orders.orders.firstWhere(
        (o) => o.id == table!.activeOrder!.id,
        orElse: () => orders.orders.isEmpty ? WorkerOrder(
          id: 0, orderNumber: '', type: '', typeLabel: '', status: '', statusLabel: '',
          statusColor: '', subtotal: 0, total: 0, personsCount: 1, createdAt: DateTime.now(),
        ) : orders.orders.first,
      );
    }

    if (activeOrder == null || activeOrder.id == 0) {
      return Scaffold(
        appBar: AppBar(title: Text(table?.name ?? 'Stol')),
        body: const Center(child: Text('Aktiv zakaz topilmadi')),
      );
    }

    final o = activeOrder;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text(table != null ? table!.name : '#${o.orderNumber}'),
        actions: [
          if (o.status == 'ready')
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.ready, borderRadius: BorderRadius.circular(10)),
              child: const Text('TAYYOR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order info
            _InfoCard(order: o),
            const SizedBox(height: 12),

            // Items
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Text('Buyurtmalar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                  ...o.items.map((item) => _ItemRow(item: item)),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Jami', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${(o.total / 1000).toStringAsFixed(0)}K so\'m',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 16)),
                    ]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Checkout button (faqat ready holatida)
            if (o.status == 'ready')
              _CheckoutWidget(orderId: o.id),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final WorkerOrder order;
  const _InfoCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        _Row('Zakaz', '#${order.orderNumber}'),
        _Row('Holat', order.statusLabel),
        _Row('Tur', order.typeLabel),
        if (order.table != null) _Row('Stol', order.table!.label),
        _Row('Vaqt', order.waitLabel),
        if (order.notes != null && order.notes!.isNotEmpty) _Row('Izoh', order.notes!),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    ]),
  );
}

class _ItemRow extends StatelessWidget {
  final WorkerOrderItem item;
  const _ItemRow({required this.item});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
          child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.productName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          if (item.notes != null && item.notes!.isNotEmpty)
            Text(item.notes!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ])),
        if (item.isReady)
          const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 18)
        else
          Container(
            width: 18, height: 18,
            decoration: BoxDecoration(border: Border.all(color: AppColors.textHint), shape: BoxShape.circle),
          ),
        const SizedBox(width: 10),
        Text('${(item.totalPrice / 1000).toStringAsFixed(0)}K', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
    );
  }
}

class _CheckoutWidget extends StatefulWidget {
  final int orderId;
  const _CheckoutWidget({required this.orderId});
  @override
  State<_CheckoutWidget> createState() => _CheckoutWidgetState();
}

class _CheckoutWidgetState extends State<_CheckoutWidget> {
  String _paymentMethod = 'cash';
  final _methods = [
    {'value': 'cash',  'label': 'Naqd',   'icon': Icons.payments_rounded},
    {'value': 'payme', 'label': 'Payme',  'icon': Icons.account_balance_wallet_rounded},
    {'value': 'click', 'label': 'Click',  'icon': Icons.credit_card},
    {'value': 'card',  'label': 'Karta',  'icon': Icons.contactless_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<WorkerOrderProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("To'lov", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _methods.map((m) {
            final isSelected = _paymentMethod == m['value'];
            return GestureDetector(
              onTap: () => setState(() => _paymentMethod = m['value'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryLight : AppColors.bgLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.divider),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(m['icon'] as IconData, size: 16, color: isSelected ? AppColors.primary : AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(m['label'] as String, style: TextStyle(color: isSelected ? AppColors.primary : AppColors.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                ]),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: orderProvider.isActionLoading ? null : () async {
            final success = await orderProvider.checkout(widget.orderId, _paymentMethod);
            if (success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('✅ To\'lov qabul qilindi!'),
                backgroundColor: AppColors.accent,
              ));
              Navigator.pop(context);
            }
          },
          icon: const Icon(Icons.check_circle_rounded),
          label: orderProvider.isActionLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text("To'lovni qabul qilish"),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
        ),
      ]),
    );
  }
}

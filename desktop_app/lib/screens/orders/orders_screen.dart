import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _statuses = ['', 'pending', 'confirmed', 'cooking', 'ready', 'delivering', 'completed', 'cancelled'];
  final _statusLabels = ['Barchasi', 'Yangi', 'Tasdiqlangan', 'Tayyorlanmoqda', 'Tayyor', 'Yetkazilmoqda', 'Yakunlangan', 'Bekor'];
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  void _loadOrders() {
    context.read<OrderProvider>().loadOrders(status: _statuses[_tabIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    return Row(
      children: [
        // Left - Order List
        Expanded(
          flex: 3,
          child: ScaffoldPage(
            header: PageHeader(
              title: const Text('Zakazlar'),
              commandBar: CommandBar(
                mainAxisAlignment: MainAxisAlignment.end,
                primaryItems: [
                  CommandBarButton(
                    icon: const Icon(FluentIcons.refresh),
                    label: const Text('Yangilash'),
                    onPressed: _loadOrders,
                  ),
                ],
              ),
            ),
            content: Column(
              children: [
                // Tab bar - status filter
                Container(
                  height: 40,
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _statuses.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _StatusTab(
                        label: _statusLabels[i],
                        isSelected: _tabIndex == i,
                        onTap: () {
                          setState(() => _tabIndex = i);
                          _loadOrders();
                        },
                      ),
                    ),
                  ),
                ),

                // Kanban view for active, List for others
                Expanded(
                  child: _tabIndex == 0
                      ? _KanbanView(provider: orderProvider)
                      : _OrderListView(
                          orders: orderProvider.orders,
                          isLoading: orderProvider.isLoading,
                          onOrderTap: (o) {
                            orderProvider.loadOrderDetail(o.id);
                            orderProvider.selectOrder(o);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),

        // Right - Order Detail
        if (orderProvider.selectedOrder != null)
          Container(
            width: 360,
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: Color(0xFFE0E0E0))),
            ),
            child: _OrderDetailPanel(order: orderProvider.selectedOrder!),
          ),
      ],
    );
  }
}

class _StatusTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _StatusTab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE0E0E0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _KanbanView extends StatelessWidget {
  final OrderProvider provider;
  const _KanbanView({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _KanbanColumn(title: 'Yangi', color: AppColors.pending, orders: provider.pendingOrders),
          const SizedBox(width: 12),
          _KanbanColumn(title: 'Tasdiqlangan', color: AppColors.confirmed, orders: provider.confirmedOrders),
          const SizedBox(width: 12),
          _KanbanColumn(title: 'Tayyorlanmoqda', color: AppColors.cooking, orders: provider.cookingOrders),
          const SizedBox(width: 12),
          _KanbanColumn(title: 'Tayyor', color: AppColors.ready, orders: provider.readyOrders),
          const SizedBox(width: 12),
          _KanbanColumn(title: 'Yetkazilmoqda', color: AppColors.delivering, orders: provider.deliveringOrders),
        ],
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final Color color;
  final List<OrderModel> orders;
  const _KanbanColumn({required this.title, required this.color, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                    child: Text('${orders.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: orders.isEmpty
                  ? const Center(child: Text('Zakaz yo\'q', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: orders.length,
                      itemBuilder: (ctx, i) => _KanbanCard(order: orders[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KanbanCard extends StatelessWidget {
  final OrderModel order;
  const _KanbanCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.read<OrderProvider>();
    return GestureDetector(
      onTap: () {
        orderProvider.selectOrder(order);
        orderProvider.loadOrderDetail(order.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _typeColor(order.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(order.typeLabel, style: TextStyle(fontSize: 10, color: _typeColor(order.type), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (order.table != null)
              Row(children: [
                const Icon(FluentIcons.table_computed, size: 12, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('Stol ${order.table!.number}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]),
            if (order.customer != null)
              Row(children: [
                const Icon(FluentIcons.contact, size: 12, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(order.customer!.name, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(order.total / 1000).toStringAsFixed(0)}K so\'m',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                Text(
                  _timeAgo(order.createdAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'delivery': return AppColors.delivering;
      case 'takeaway': return AppColors.confirmed;
      default: return AppColors.primary;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Hozir';
    if (diff.inHours < 1) return '${diff.inMinutes} daq oldin';
    return '${diff.inHours} soat oldin';
  }
}

class _OrderListView extends StatelessWidget {
  final List<OrderModel> orders;
  final bool isLoading;
  final Function(OrderModel) onOrderTap;

  const _OrderListView({required this.orders, required this.isLoading, required this.onOrderTap});

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: ProgressRing());
    if (orders.isEmpty) return const Center(child: Text('Zakaz topilmadi'));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: orders.length,
      itemBuilder: (ctx, i) {
        final o = orders[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile.selectable(
            title: Text('#${o.orderNumber} — ${o.typeLabel}'),
            subtitle: Text('${o.customer?.name ?? 'Noma\'lum'} • ${_formatMoney(o.total)}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(o.statusLabel, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
            onPressed: () => onOrderTap(o),
          ),
        );
      },
    );
  }

  String _formatMoney(double v) => '${(v / 1000).toStringAsFixed(0)}K so\'m';
}

class _OrderDetailPanel extends StatelessWidget {
  final OrderModel order;
  const _OrderDetailPanel({required this.order});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<OrderProvider>();

    return ScaffoldPage(
      header: PageHeader(
        title: Text('#${order.orderNumber}'),
        commandBar: IconButton(
          icon: const Icon(FluentIcons.chrome_close, size: 12),
          onPressed: () => provider.selectOrder(null),
        ),
      ),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(int.parse('0xFF${order.statusColor.replaceAll('#', '')}')).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      order.statusLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(int.parse('0xFF${order.statusColor.replaceAll('#', '')}')),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Info
            _InfoRow(label: 'Tur', value: order.typeLabel),
            if (order.table != null) _InfoRow(label: 'Stol', value: '${order.table!.number}-stol'),
            if (order.customer != null) _InfoRow(label: 'Mijoz', value: order.customer!.name),
            if (order.waiter != null) _InfoRow(label: 'Ofitsiant', value: order.waiter!.name),
            if (order.deliveryAddress != null) _InfoRow(label: 'Manzil', value: order.deliveryAddress!),
            const Divider(),

            // Items
            const Text('Buyurtmalar', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...order.items.map((item) => _OrderItemRow(item: item)),
            const Divider(),

            // Total
            _TotalRow(label: 'Jami', value: order.subtotal),
            if (order.deliveryFee > 0) _TotalRow(label: 'Yetkazish', value: order.deliveryFee),
            if (order.taxAmount > 0) _TotalRow(label: 'Soliq', value: order.taxAmount),
            _TotalRow(label: 'TO\'LOV', value: order.total, isBold: true),
            const SizedBox(height: 16),

            // Action buttons
            if (order.isActive) ...[
              if (order.status == 'pending')
                _ActionBtn(
                  label: 'Tasdiqlash',
                  color: AppColors.confirmed,
                  icon: FluentIcons.accept,
                  onTap: () => provider.updateOrderStatus(order.id, 'confirmed'),
                ),
              if (order.canCancel) ...[
                const SizedBox(height: 8),
                _ActionBtn(
                  label: 'Bekor qilish',
                  color: AppColors.cancelled,
                  icon: FluentIcons.cancel,
                  onTap: () => provider.cancelOrder(order.id, reason: 'Admin tomonidan bekor qilingan'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final OrderItemModel item;
  const _OrderItemRow({required this.item});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
            child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary))),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(item.productName, style: const TextStyle(fontSize: 13))),
          Text('${(item.totalPrice / 1000).toStringAsFixed(0)}K', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;
  const _TotalRow({required this.label, required this.value, this.isBold = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isBold ? 15 : 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: isBold ? AppColors.textPrimary : AppColors.textSecondary)),
          Text('${(value / 1000).toStringAsFixed(0)}K so\'m', style: TextStyle(fontSize: isBold ? 15 : 13, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: isBold ? AppColors.primary : AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.color, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: Button(
        style: ButtonStyle(backgroundColor: WidgetStateProperty.all(color.withOpacity(0.1))),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

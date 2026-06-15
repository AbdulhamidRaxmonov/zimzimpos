import 'package:fl_chart/fl_chart.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadDailyStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final stats = orderProvider.dailyStats;
    final live = orderProvider.liveOrders;

    return ScaffoldPage(
      header: const PageHeader(title: Text('Dashboard')),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards Row
            Row(
              children: [
                _StatCard(
                  title: 'Bugungi zakazlar',
                  value: '${stats['total_orders'] ?? 0}',
                  icon: FluentIcons.order_management,
                  color: AppColors.primary,
                  subtitle: 'Jami',
                ),
                const SizedBox(width: 16),
                _StatCard(
                  title: 'Daromad',
                  value: _formatMoney(stats['total_revenue']),
                  icon: FluentIcons.money,
                  color: AppColors.accent,
                  subtitle: 'Bugun',
                ),
                const SizedBox(width: 16),
                _StatCard(
                  title: 'Faol zakazlar',
                  value: '${live.length}',
                  icon: FluentIcons.real_estate_24,
                  color: AppColors.pending,
                  subtitle: 'Hozir',
                ),
                const SizedBox(width: 16),
                _StatCard(
                  title: "O'rtacha chek",
                  value: _formatMoney(stats['average_check']),
                  icon: FluentIcons.receipt_check,
                  color: AppColors.confirmed,
                  subtitle: 'Bugun',
                ),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Live Orders Board
                Expanded(
                  flex: 2,
                  child: _LiveOrdersBoard(orders: live),
                ),
                const SizedBox(width: 20),

                // Charts
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      // Haftalik grafik
                      _WeeklyChart(weeklyData: stats['weekly_revenue'] ?? []),
                      const SizedBox(height: 16),
                      // Top mahsulotlar
                      _TopProductsCard(topProducts: stats['top_products'] ?? []),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatMoney(dynamic value) {
    if (value == null) return '0 so\'m';
    final num = double.tryParse(value.toString()) ?? 0;
    if (num >= 1000000) return '${(num / 1000000).toStringAsFixed(1)}M';
    if (num >= 1000) return '${(num / 1000).toStringAsFixed(0)}K';
    return '${num.toStringAsFixed(0)}';
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, size: 26, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveOrdersBoard extends StatelessWidget {
  final List orders;
  const _LiveOrdersBoard({required this.orders});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Faol Zakazlar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text('${orders.length} ta', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(children: [
                  Icon(FluentIcons.order_management, size: 48, color: AppColors.textSecondary),
                  SizedBox(height: 8),
                  Text("Hozir faol zakaz yo'q", style: TextStyle(color: AppColors.textSecondary)),
                ]),
              ),
            )
          else
            ...orders.take(8).map((order) => _LiveOrderItem(order: order)),
        ],
      ),
    );
  }
}

class _LiveOrderItem extends StatelessWidget {
  final dynamic order;
  const _LiveOrderItem({required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: statusColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(10),
        color: statusColor.withOpacity(0.05),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                  order.table != null ? 'Stol ${order.table.number}' : order.typeLabel,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(order.total / 1000).toStringAsFixed(0)}K so\'m',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(order.statusLabel, style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending': return AppColors.pending;
      case 'confirmed': return AppColors.confirmed;
      case 'cooking': return AppColors.cooking;
      case 'ready': return AppColors.ready;
      case 'delivering': return AppColors.delivering;
      default: return AppColors.textSecondary;
    }
  }
}

class _WeeklyChart extends StatelessWidget {
  final List weeklyData;
  const _WeeklyChart({required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Haftalik daromad', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: weeklyData.isEmpty
                ? const Center(child: ProgressRing())
                : BarChart(
                    BarChartData(
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() < weeklyData.length) {
                                return Text(weeklyData[value.toInt()]['day'] ?? '', style: const TextStyle(fontSize: 11));
                              }
                              return const Text('');
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      barGroups: List.generate(weeklyData.length, (i) {
                        final revenue = (weeklyData[i]['revenue'] ?? 0) / 1000;
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: revenue.toDouble(),
                              color: AppColors.primary,
                              width: 20,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TopProductsCard extends StatelessWidget {
  final List topProducts;
  const _TopProductsCard({required this.topProducts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Mahsulotlar (bu oy)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (topProducts.isEmpty)
            const Text('Ma\'lumot yo\'q', style: TextStyle(color: AppColors.textSecondary))
          else
            ...topProducts.take(5).map((p) => _TopProductItem(product: p)),
        ],
      ),
    );
  }
}

class _TopProductItem extends StatelessWidget {
  final dynamic product;
  const _TopProductItem({required this.product});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        const Icon(FluentIcons.product_catalog, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(product['product_name'] ?? '', style: const TextStyle(fontSize: 13))),
        Text('${product['total_qty'] ?? 0} ta', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
      ]),
    );
  }
}

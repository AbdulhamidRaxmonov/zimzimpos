import 'package:fl_chart/fl_chart.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Map<String, dynamic> _dailyReport = {};
  Map<String, dynamic> _monthlyReport = {};
  bool _isLoading = false;
  DateTime _selectedDate = DateTime.now();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final daily = await ApiService.instance.get('/admin/reports/daily', params: {'date': dateStr});
      final monthly = await ApiService.instance.get('/admin/reports/monthly', params: {
        'month': _selectedDate.month,
        'year': _selectedDate.year,
      });
      if (daily['success'] == true) setState(() => _dailyReport = daily['data']);
      if (monthly['success'] == true) setState(() => _monthlyReport = monthly['data']);
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Hisobotlar'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.calendar),
              label: Text(DateFormat('dd.MM.yyyy').format(_selectedDate)),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                  _loadReports();
                }
              },
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('Yangilash'),
              onPressed: _loadReports,
            ),
          ],
        ),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tab selection
                  Row(children: [
                    _TabBtn(label: 'Kunlik', isSelected: _tabIndex == 0, onTap: () => setState(() => _tabIndex = 0)),
                    const SizedBox(width: 8),
                    _TabBtn(label: 'Oylik', isSelected: _tabIndex == 1, onTap: () => setState(() => _tabIndex = 1)),
                  ]),
                  const SizedBox(height: 20),

                  if (_tabIndex == 0) _DailyReport(report: _dailyReport),
                  if (_tabIndex == 1) _MonthlyReport(report: _monthlyReport),
                ],
              ),
            ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _TabBtn({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE0E0E0)),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _DailyReport extends StatelessWidget {
  final Map<String, dynamic> report;
  const _DailyReport({required this.report});

  @override
  Widget build(BuildContext context) {
    if (report.isEmpty) return const Center(child: Text('Ma\'lumot yo\'q'));

    final byType = report['by_type'] as Map<String, dynamic>? ?? {};
    final byPayment = report['by_payment'] as Map<String, dynamic>? ?? {};
    final topItems = report['top_items'] as List? ?? [];
    final hourly = report['hourly_orders'] as List? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary cards
        Row(
          children: [
            _ReportCard(title: 'Jami zakazlar', value: '${report['total_orders'] ?? 0}', color: AppColors.confirmed),
            const SizedBox(width: 12),
            _ReportCard(title: 'Yakunlangan', value: '${report['completed_orders'] ?? 0}', color: AppColors.ready),
            const SizedBox(width: 12),
            _ReportCard(title: 'Bekor qilingan', value: '${report['cancelled_orders'] ?? 0}', color: AppColors.cancelled),
            const SizedBox(width: 12),
            _ReportCard(
              title: 'Daromad',
              value: _formatMoney(report['total_revenue']),
              color: AppColors.accent,
              isHighlight: true,
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hourly chart
            Expanded(
              flex: 2,
              child: Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Soatlik zakazlar', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: BarChart(BarChartData(
                        barGroups: List.generate(hourly.length, (i) => BarChartGroupData(
                          x: i,
                          barRods: [BarChartRodData(
                            toY: (hourly[i]['count'] ?? 0).toDouble(),
                            color: AppColors.primary,
                            width: 6,
                            borderRadius: BorderRadius.circular(3),
                          )],
                        )),
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(sideTitles: SideTitles(
                            showTitles: true,
                            interval: 6,
                            getTitlesWidget: (v, _) => Text('${v.toInt()}h', style: const TextStyle(fontSize: 9)),
                          )),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                      )),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Payment & Type breakdown
            Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Buyurtma turi', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _BreakdownRow(label: 'Restoran', value: byType['dine_in'] ?? 0, color: AppColors.primary),
                        _BreakdownRow(label: 'Olib ketish', value: byType['takeaway'] ?? 0, color: AppColors.confirmed),
                        _BreakdownRow(label: 'Yetkazish', value: byType['delivery'] ?? 0, color: AppColors.delivering),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("To'lov usuli", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _BreakdownRow(label: 'Naqd', value: byPayment['cash'] ?? 0, color: AppColors.accent, isMoney: true),
                        _BreakdownRow(label: 'Payme', value: byPayment['payme'] ?? 0, color: AppColors.confirmed, isMoney: true),
                        _BreakdownRow(label: 'Click', value: byPayment['click'] ?? 0, color: AppColors.delivering, isMoney: true),
                        _BreakdownRow(label: 'Karta', value: byPayment['card'] ?? 0, color: AppColors.primary, isMoney: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Top products
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Eng ko\'p sotilgan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 12),
              if (topItems.isEmpty)
                const Text('Ma\'lumot yo\'q', style: TextStyle(color: AppColors.textSecondary))
              else
                ...topItems.take(5).map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    const Icon(FluentIcons.product_catalog, size: 16, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(item['product_name'] ?? '', style: const TextStyle(fontSize: 13))),
                    Text('${item['qty'] ?? 0} ta', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                    const SizedBox(width: 12),
                    Text(_formatMoney(item['revenue']), style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.accent)),
                  ]),
                )),
            ],
          ),
        ),
      ],
    );
  }

  String _formatMoney(dynamic v) {
    final val = (v ?? 0).toDouble();
    if (val >= 1000000) return '${(val / 1000000).toStringAsFixed(1)}M so\'m';
    return '${(val / 1000).toStringAsFixed(0)}K so\'m';
  }
}

class _MonthlyReport extends StatelessWidget {
  final Map<String, dynamic> report;
  const _MonthlyReport({required this.report});

  @override
  Widget build(BuildContext context) {
    if (report.isEmpty) return const Center(child: Text('Ma\'lumot yo\'q'));
    final summary = report['summary'];
    final daily = report['daily'] as List? ?? [];

    return Column(
      children: [
        Row(children: [
          _ReportCard(title: 'Jami zakazlar', value: '${summary?['total_orders'] ?? 0}', color: AppColors.confirmed),
          const SizedBox(width: 12),
          _ReportCard(title: 'Yakunlangan', value: '${summary?['completed'] ?? 0}', color: AppColors.ready),
          const SizedBox(width: 12),
          _ReportCard(title: 'Daromad', value: _formatMoney(summary?['revenue']), color: AppColors.accent, isHighlight: true),
        ]),
        const SizedBox(height: 20),
        Container(
          height: 260,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kunlik daromad grafigi', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: daily.isEmpty
                    ? const Center(child: Text('Ma\'lumot yo\'q'))
                    : LineChart(LineChartData(
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(daily.length, (i) => FlSpot(i.toDouble(), (daily[i]['revenue'] ?? 0) / 1000)),
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(show: true, color: AppColors.primary.withOpacity(0.1)),
                          ),
                        ],
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: null),
                        titlesData: const FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                      )),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatMoney(dynamic v) {
    final val = (v ?? 0).toDouble();
    if (val >= 1000000) return '${(val / 1000000).toStringAsFixed(1)}M';
    return '${(val / 1000).toStringAsFixed(0)}K';
  }
}

class _ReportCard extends StatelessWidget {
  final String title, value;
  final Color color;
  final bool isHighlight;
  const _ReportCard({required this.title, required this.value, required this.color, this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isHighlight ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: isHighlight ? Border.all(color: color.withOpacity(0.3)) : null,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isHighlight ? color : AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final dynamic value;
  final Color color;
  final bool isMoney;
  const _BreakdownRow({required this.label, required this.value, required this.color, this.isMoney = false});

  @override
  Widget build(BuildContext context) {
    final displayValue = isMoney
        ? '${((value as num).toDouble() / 1000).toStringAsFixed(0)}K'
        : '$value ta';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        Text(displayValue, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
      ]),
    );
  }
}

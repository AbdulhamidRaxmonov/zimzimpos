import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;
  const OrderTrackingScreen({super.key, required this.orderId});
  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  OrderModel? _order;
  Timer? _refreshTimer;

  final _steps = [
    {'status': 'pending',    'label': 'Zakaz qabul qilindi',   'icon': Icons.check_circle_outline},
    {'status': 'confirmed',  'label': 'Tasdiqlangan',           'icon': Icons.thumb_up_outlined},
    {'status': 'cooking',    'label': 'Tayyorlanmoqda',         'icon': Icons.restaurant_outlined},
    {'status': 'ready',      'label': 'Tayyor',                 'icon': Icons.done_all_rounded},
    {'status': 'delivering', 'label': 'Yetkazilmoqda',          'icon': Icons.delivery_dining_rounded},
    {'status': 'delivered',  'label': 'Yetkazildi',             'icon': Icons.home_rounded},
    {'status': 'completed',  'label': 'Yakunlandi',             'icon': Icons.celebration_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _loadOrder();
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) => _loadOrder());
  }

  @override
  void dispose() { _refreshTimer?.cancel(); super.dispose(); }

  Future<void> _loadOrder() async {
    final order = await context.read<OrderProvider>().getOrderDetail(widget.orderId);
    if (mounted && order != null) setState(() => _order = order);
  }

  int get _currentStepIndex {
    final status = _order?.status ?? 'pending';
    return _steps.indexWhere((s) => s['status'] == status).clamp(0, _steps.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.bgLight,
        appBar: AppBar(
          title: Text(_order != null ? '#${_order!.orderNumber}' : 'Zakaz kuzatuvi'),
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.home_rounded),
            onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false),
          ),
        ),
        body: _order == null
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Status card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E2128), Color(0xFF2C3E50)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                        child: Icon(_steps[_currentStepIndex]['icon'] as IconData, color: AppColors.primary, size: 32),
                      ),
                      const SizedBox(height: 12),
                      Text(_steps[_currentStepIndex]['label'] as String,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('#${_order!.orderNumber}', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Progress steps
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Holat tarixi', style: AppText.h4),
                        const SizedBox(height: 16),
                        ..._buildSteps(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Order summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Zakaz tarkibi', style: AppText.h4),
                        const SizedBox(height: 12),
                        ..._order!.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            Container(
                              width: 28, height: 28,
                              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary))),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(item.productName, style: AppText.body)),
                            Text('${(item.totalPrice / 1000).toStringAsFixed(0)}K', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ]),
                        )),
                        const Divider(),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text("Jami", style: AppText.h4),
                          Text('${(_order!.total / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Courier info
                  if (_order!.courier != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        Container(
                          width: 48, height: 48,
                          decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                          child: const Icon(Icons.delivery_dining_rounded, color: AppColors.primary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Kuryer', style: AppText.small),
                            Text(_order!.courier!.name, style: AppText.h4),
                          ]),
                        ),
                        if (_order!.courier!.phone != null)
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.phone, size: 16),
                            label: const Text('Qo\'ng\'iroq'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              backgroundColor: AppColors.accent,
                            ),
                          ),
                      ]),
                    ),

                  const SizedBox(height: 20),

                  // Cancel button
                  if (_order!.canCancel)
                    OutlinedButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Bekor qilish'),
                            content: const Text('Zakazni bekor qilishni xohlaysizmi?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Yo'q")),
                              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), onPressed: () => Navigator.pop(context, true), child: const Text('Ha')),
                            ],
                          ),
                        );
                        if (confirm == true && mounted) {
                          await context.read<OrderProvider>().cancelOrder(_order!.id);
                          await _loadOrder();
                        }
                      },
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error), foregroundColor: AppColors.error),
                      child: const Text('Zakazni bekor qilish'),
                    ),
                ],
              ),
      ),
    );
  }

  List<Widget> _buildSteps() {
    return List.generate(_steps.length, (i) {
      final isDone = i <= _currentStepIndex;
      final isCurrent = i == _currentStepIndex;
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Column(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: isDone ? AppColors.primary : AppColors.bgLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: isDone ? AppColors.primary : AppColors.divider, width: 2),
                  ),
                  child: Icon(isDone ? Icons.check : Icons.circle, size: 14, color: isDone ? Colors.white : AppColors.textHint),
                ),
                if (i < _steps.length - 1)
                  Container(
                    width: 2, height: 28,
                    color: i < _currentStepIndex ? AppColors.primary : AppColors.divider,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Text(
                  _steps[i]['label'] as String,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isDone ? AppColors.textPrimary : AppColors.textHint,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

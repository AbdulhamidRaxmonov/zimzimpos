import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';

class CourierScreen extends StatelessWidget {
  const CourierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<WorkerAuthProvider>();
    final orders = context.watch<WorkerOrderProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(auth.user?.name ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Text('Kuryer', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: orders.loadDeliveries),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: orders.orders.isEmpty ? AppColors.bgLight : AppColors.courierColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.courierColor.withOpacity(0.3)),
            ),
            child: Text('${orders.orders.length} ta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: orders.orders.isEmpty ? AppColors.textSecondary : AppColors.courierColor)),
          ),
        ],
      ),
      body: orders.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : orders.orders.isEmpty
              ? _EmptyDelivery()
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: orders.loadDeliveries,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: orders.orders.length,
                    itemBuilder: (ctx, i) => _DeliveryCard(order: orders.orders[i]),
                  ),
                ),
    );
  }
}

class _EmptyDelivery extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.delivery_dining_rounded, size: 54, color: AppColors.accent),
        ),
        const SizedBox(height: 20),
        const Text('Yetkazish yo\'q', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Yangi zakaz kutilmoqda...', style: TextStyle(color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  final WorkerOrder order;
  const _DeliveryCard({required this.order});

  bool get _isPickedUp => order.status == 'delivering';

  @override
  Widget build(BuildContext context) {
    final provider = context.read<WorkerOrderProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _isPickedUp ? AppColors.courierColor.withOpacity(0.4) : AppColors.ready.withOpacity(0.4), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _isPickedUp ? AppColors.courierColor.withOpacity(0.06) : AppColors.ready.withOpacity(0.06),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _isPickedUp ? AppColors.courierColor.withOpacity(0.15) : AppColors.ready.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPickedUp ? Icons.directions_bike_rounded : Icons.shopping_bag_rounded,
                color: _isPickedUp ? AppColors.courierColor : AppColors.ready,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(_isPickedUp ? '🚴 Yetkazilmoqda' : '📦 Olib ketish kutilmoqda', style: TextStyle(fontSize: 12, color: _isPickedUp ? AppColors.courierColor : AppColors.ready, fontWeight: FontWeight.w600)),
            ])),
            Text('${(order.total / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15)),
          ]),
        ),

        // Delivery address
        if (order.deliveryAddress != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.location_on_rounded, color: AppColors.error, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Yetkazish manzili', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  Text(order.deliveryAddress!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ]),
              ),
              // Map button
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.info.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.map_rounded, color: AppColors.info, size: 18),
                ),
                onPressed: () async {
                  final url = Uri.parse('https://maps.google.com/?q=${Uri.encodeComponent(order.deliveryAddress!)}');
                  if (await canLaunchUrl(url)) launchUrl(url);
                },
              ),
            ]),
          ),

        // Customer info
        if (order.customer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Mijoz', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  Text(order.customer!.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ]),
              ),
              if (order.customer!.phone != null)
                GestureDetector(
                  onTap: () async {
                    final url = Uri.parse('tel:${order.customer!.phone}');
                    if (await canLaunchUrl(url)) launchUrl(url);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                    child: const Row(children: [
                      Icon(Icons.phone_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text("Qo'ng'iroq", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ]),
                  ),
                ),
            ]),
          ),

        // Items summary
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: order.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('• ${item.quantity}x ${item.productName}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            )).toList(),
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.all(14),
          child: _isPickedUp
              ? ElevatedButton.icon(
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    final success = await provider.markDelivered(order.id);
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('🎉 Zakaz yetkazildi!'),
                        backgroundColor: AppColors.accent,
                      ));
                    }
                  },
                  icon: const Icon(Icons.home_rounded, size: 20),
                  label: const Text("Yetkazildi ✓"),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                )
              : Row(children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        await provider.pickupOrder(order.id);
                      },
                      icon: const Icon(Icons.directions_bike_rounded, size: 18),
                      label: const Text('Olib ketdim'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.courierColor),
                    ),
                  ),
                ]),
        ),
      ]),
    );
  }
}

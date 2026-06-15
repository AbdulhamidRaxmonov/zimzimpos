import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';
import '../orders/order_tracking_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _orderType = 'dine_in';
  String _paymentMethod = 'cash';

  final _orderTypes = [
    {'value': 'dine_in',  'label': 'Restoranda eyish', 'icon': Icons.restaurant_rounded},
    {'value': 'takeaway', 'label': 'Olib ketish',       'icon': Icons.takeout_dining_rounded},
    {'value': 'delivery', 'label': 'Yetkazib berish',   'icon': Icons.delivery_dining_rounded},
  ];

  final _paymentMethods = [
    {'value': 'cash',  'label': 'Naqd pul',   'icon': Icons.payments_outlined},
    {'value': 'payme', 'label': 'Payme',       'icon': Icons.account_balance_wallet_outlined},
    {'value': 'click', 'label': 'Click',       'icon': Icons.credit_card},
    {'value': 'card',  'label': 'Karta',       'icon': Icons.contactless_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text('Savat (${cart.itemCount})', style: AppText.h3),
        backgroundColor: Colors.white,
        leading: const BackButton(),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () {
                showDialog(context: context, builder: (_) => AlertDialog(
                  title: const Text('Savatni tozalash'),
                  content: const Text("Barcha mahsulotlarni o'chirishni xohlaysizmi?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Yo\'q')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                      onPressed: () { cart.clear(); Navigator.pop(context); },
                      child: const Text("Ha, o'chirish"),
                    ),
                  ],
                ));
              },
              child: const Text("Tozalash", style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: cart.isEmpty
          ? Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.textHint),
                const SizedBox(height: 16),
                const Text('Savat bo\'sh', style: AppText.h3),
                const SizedBox(height: 8),
                const Text('Mahsulot qo\'shing', style: AppText.bodySecondary),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Menyu')),
              ]),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Restaurant info
                if (cart.restaurantName != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      const Icon(Icons.restaurant_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(cart.restaurantName!, style: AppText.h4),
                    ]),
                  ),

                // Cart items
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: List.generate(cart.items.length, (i) => _CartItemTile(
                      item: cart.items[i],
                      onIncrease: () => cart.updateQty(i, cart.items[i].quantity + 1),
                      onDecrease: () => cart.updateQty(i, cart.items[i].quantity - 1),
                      onRemove: () => cart.removeItem(i),
                      showDivider: i < cart.items.length - 1,
                    )),
                  ),
                ),
                const SizedBox(height: 16),

                // Order type
                _SectionCard(
                  title: 'Buyurtma turi',
                  child: Column(
                    children: _orderTypes.map((t) => RadioListTile<String>(
                      value: t['value'] as String,
                      groupValue: _orderType,
                      activeColor: AppColors.primary,
                      title: Row(children: [
                        Icon(t['icon'] as IconData, size: 20, color: AppColors.textSecondary),
                        const SizedBox(width: 10),
                        Text(t['label'] as String),
                      ]),
                      onChanged: (v) => setState(() => _orderType = v!),
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Payment method
                _SectionCard(
                  title: "To'lov usuli",
                  child: Wrap(
                    spacing: 8, runSpacing: 8,
                    children: _paymentMethods.map((m) {
                      final isSelected = _paymentMethod == m['value'];
                      return GestureDetector(
                        onTap: () => setState(() => _paymentMethod = m['value'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryLight : AppColors.bgLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? AppColors.primary : AppColors.divider),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(m['icon'] as IconData, size: 18, color: isSelected ? AppColors.primary : AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(m['label'] as String, style: TextStyle(color: isSelected ? AppColors.primary : AppColors.textPrimary, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                          ]),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Summary
                _SectionCard(
                  title: 'Jami',
                  child: Column(children: [
                    _SummaryRow('Mahsulotlar', cart.subtotal),
                    if (_orderType == 'delivery') _SummaryRow("Yetkazib berish", 15000),
                    const Divider(),
                    _SummaryRow('To\'lov', cart.subtotal + (_orderType == 'delivery' ? 15000 : 0), isBold: true),
                  ]),
                ),
                const SizedBox(height: 24),

                Consumer<OrderProvider>(
                  builder: (_, orderProvider, __) => ElevatedButton(
                    onPressed: orderProvider.isPlacing ? null : () async {
                      cart.setOrderType(_orderType);
                      cart.setPaymentMethod(_paymentMethod);
                      final order = await orderProvider.placeOrder(cart.toOrderData());
                      if (order != null && context.mounted) {
                        cart.clear();
                        Navigator.pushReplacement(context, MaterialPageRoute(
                          builder: (_) => OrderTrackingScreen(orderId: order.id),
                        ));
                      } else if (context.mounted && orderProvider.error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(orderProvider.error!),
                          backgroundColor: AppColors.error,
                        ));
                      }
                    },
                    child: orderProvider.isPlacing
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Zakaz berish"),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrease, onDecrease, onRemove;
  final bool showDivider;

  const _CartItemTile({required this.item, required this.onIncrease, required this.onDecrease, required this.onRemove, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.fastfood_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.product.nameUz, style: AppText.h4, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (item.selectedModifiers.isNotEmpty)
                      Text(item.selectedModifiers.map((m) => m.name).join(', '), style: AppText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${(item.total / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Row(children: [
                GestureDetector(
                  onTap: onDecrease,
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: AppColors.bgLight, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.remove, size: 16, color: AppColors.textPrimary),
                  ),
                ),
                SizedBox(width: 32, child: Center(child: Text('${item.quantity}', style: AppText.h4))),
                GestureDetector(
                  onTap: onIncrease,
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.add, size: 16, color: Colors.white),
                  ),
                ),
              ]),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, indent: 82),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.h4),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;
  const _SummaryRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isBold ? AppText.h4 : AppText.bodySecondary),
          Text('${(value / 1000).toStringAsFixed(0)}K so\'m',
              style: isBold ? const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary) : AppText.body),
        ],
      ),
    );
  }
}

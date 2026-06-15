import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/cart_provider.dart';
import '../../theme/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  final RestaurantModel restaurant;

  const ProductDetailScreen({super.key, required this.product, required this.restaurant});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;
  final Map<int, Set<int>> _selectedModifiers = {}; // groupId -> modifierIds
  String? _notes;

  List<ModifierModel> get selectedModifiersList {
    final list = <ModifierModel>[];
    for (final group in widget.product.modifierGroups) {
      final selected = _selectedModifiers[group.id] ?? {};
      list.addAll(group.modifiers.where((m) => selected.contains(m.id)));
    }
    return list;
  }

  double get totalModifiersPrice => selectedModifiersList.fold(0, (s, m) => s + m.price);
  double get totalPrice => (widget.product.price + totalModifiersPrice) * _qty;

  void _toggleModifier(ModifierGroupModel group, ModifierModel modifier) {
    setState(() {
      _selectedModifiers[group.id] ??= {};
      final selected = _selectedModifiers[group.id]!;
      if (selected.contains(modifier.id)) {
        selected.remove(modifier.id);
      } else {
        if (!group.isMultiple) selected.clear();
        selected.add(modifier.id);
      }
    });
  }

  void _addToCart() {
    final cart = context.read<CartProvider>();
    cart.setRestaurant(widget.restaurant.id, widget.restaurant.name);
    cart.addItem(widget.product, qty: _qty, modifiers: selectedModifiersList, notes: _notes);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${widget.product.nameUz} savatga qo\'shildi'),
      backgroundColor: AppColors.accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: CustomScrollView(
        slivers: [
          // Image header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.white,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const BackButton(color: AppColors.textPrimary),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryLight, AppColors.primary.withOpacity(0.1)],
                  ),
                ),
                child: const Center(child: Icon(Icons.fastfood_rounded, size: 120, color: AppColors.primary)),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(product.nameUz, style: AppText.h2)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${(product.price / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          if (product.hasDiscount)
                            Text('${(product.oldPrice! / 1000).toStringAsFixed(0)}K so\'m', style: AppText.priceOld),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Meta info
                  Row(children: [
                    _MetaChip(icon: Icons.access_time_rounded, label: '${product.cookingTimeMin} min'),
                    const SizedBox(width: 8),
                    if (product.weight != null) _MetaChip(icon: Icons.scale_rounded, label: product.formattedWeight),
                    const SizedBox(width: 8),
                    if (product.calories != null) _MetaChip(icon: Icons.local_fire_department_rounded, label: '${product.calories} kkal'),
                  ]),
                  const SizedBox(height: 14),

                  // Description
                  if (product.description.isNotEmpty) ...[
                    Text(product.description, style: AppText.bodySecondary),
                    const SizedBox(height: 20),
                  ],

                  // Modifier groups
                  ...product.modifierGroups.map((group) => _ModifierGroupWidget(
                    group: group,
                    selectedIds: _selectedModifiers[group.id] ?? {},
                    onToggle: (mod) => _toggleModifier(group, mod),
                  )),

                  const SizedBox(height: 16),

                  // Notes
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Izoh (ixtiyoriy)...',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                    maxLines: 2,
                    onChanged: (v) => _notes = v,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom bar
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: Row(
          children: [
            // Qty
            Container(
              decoration: BoxDecoration(border: Border.all(color: AppColors.divider), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                _QtyBtn(icon: Icons.remove, onTap: () { if (_qty > 1) setState(() => _qty--); }),
                SizedBox(width: 40, child: Center(child: Text('$_qty', style: AppText.h4))),
                _QtyBtn(icon: Icons.add, onTap: () => setState(() => _qty++)),
              ]),
            ),
            const SizedBox(width: 12),
            // Add to cart
            Expanded(
              child: ElevatedButton(
                onPressed: product.isAvailable ? _addToCart : null,
                child: Text('Savatga qo\'shish • ${(totalPrice / 1000).toStringAsFixed(0)}K so\'m'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 40, height: 44, child: Icon(icon, size: 20, color: AppColors.primary)),
  );
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: AppColors.bgLight, borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      Icon(icon, size: 14, color: AppColors.textSecondary),
      const SizedBox(width: 4),
      Text(label, style: AppText.small),
    ]),
  );
}

class _ModifierGroupWidget extends StatelessWidget {
  final ModifierGroupModel group;
  final Set<int> selectedIds;
  final Function(ModifierModel) onToggle;
  const _ModifierGroupWidget({required this.group, required this.selectedIds, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(group.name, style: AppText.h4),
          if (group.isRequired)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
              child: const Text('Majburiy', style: TextStyle(color: AppColors.error, fontSize: 11)),
            ),
        ]),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: group.modifiers.map((mod) {
            final isSelected = selectedIds.contains(mod.id);
            return GestureDetector(
              onTap: () => onToggle(mod),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.divider),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(mod.name, style: TextStyle(fontSize: 13, color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500)),
                  if (mod.price > 0) ...[
                    const SizedBox(width: 6),
                    Text('+${(mod.price / 1000).toStringAsFixed(0)}K', style: TextStyle(fontSize: 11, color: isSelected ? Colors.white70 : AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ]),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

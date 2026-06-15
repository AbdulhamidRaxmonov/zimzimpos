import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/order_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class CreateOrderScreen extends StatefulWidget {
  final WorkerTable table;
  const CreateOrderScreen({super.key, required this.table});
  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  List<dynamic> _categories = [];
  List<dynamic> _allProducts = [];
  List<_CartEntry> _cart = [];
  int _personsCount = 1;
  String? _notes;
  int _selectedCategoryIdx = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final res = await ApiService().get('/admin/categories');
      if (res['success'] == true) {
        setState(() => _categories = res['data'] as List);
      }
      final pRes = await ApiService().get('/admin/products', params: {'per_page': 100, 'is_active': 1});
      if (pRes['success'] == true) {
        setState(() => _allProducts = pRes['data'] as List);
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  List get _filteredProducts {
    if (_categories.isEmpty) return _allProducts;
    final cat = _categories[_selectedCategoryIdx];
    return _allProducts.where((p) => p['category']?['id'] == cat['id']).toList();
  }

  double get _total => _cart.fold(0, (s, e) => s + (e.price * e.qty));

  void _addToCart(dynamic product) {
    final idx = _cart.indexWhere((e) => e.productId == product['id']);
    setState(() {
      if (idx != -1) {
        _cart[idx] = _CartEntry(
          productId: _cart[idx].productId,
          name: _cart[idx].name,
          price: _cart[idx].price,
          qty: _cart[idx].qty + 1,
        );
      } else {
        _cart.add(_CartEntry(
          productId: product['id'],
          name: product['name_uz'] ?? product['name'] ?? '',
          price: (product['price'] ?? 0).toDouble(),
          qty: 1,
        ));
      }
    });
  }

  void _removeFromCart(int productId) {
    setState(() {
      final idx = _cart.indexWhere((e) => e.productId == productId);
      if (idx != -1) {
        if (_cart[idx].qty > 1) {
          _cart[idx] = _CartEntry(productId: _cart[idx].productId, name: _cart[idx].name, price: _cart[idx].price, qty: _cart[idx].qty - 1);
        } else {
          _cart.removeAt(idx);
        }
      }
    });
  }

  Future<void> _placeOrder() async {
    if (_cart.isEmpty) return;
    final provider = context.read<WorkerOrderProvider>();
    final order = await provider.createTableOrder(
      tableId: widget.table.id,
      personsCount: _personsCount,
      items: _cart.map((e) => {'product_id': e.productId, 'quantity': e.qty}).toList(),
      notes: _notes,
    );
    if (order != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✅ Zakaz yaratildi: #${order.orderNumber}'),
        backgroundColor: AppColors.accent,
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text('${widget.table.name} — Zakaz'),
        actions: [
          // Persons count
          Row(children: [
            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () { if (_personsCount > 1) setState(() => _personsCount--); }),
            Text('$_personsCount kishi', style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _personsCount++)),
          ]),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(children: [
              // Category tabs
              Container(
                color: Colors.white,
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final isSelected = i == _selectedCategoryIdx;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryIdx = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.bgLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(_categories[i]['name_uz'] ?? '', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.textSecondary)),
                      ),
                    );
                  },
                ),
              ),

              // Products grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.72,
                  ),
                  itemCount: _filteredProducts.length,
                  itemBuilder: (ctx, i) {
                    final p = _filteredProducts[i];
                    final cartEntry = _cart.firstWhere((e) => e.productId == p['id'], orElse: () => _CartEntry(productId: -1, name: '', price: 0, qty: 0));
                    return _ProductTile(product: p, qty: cartEntry.qty, onAdd: () => _addToCart(p), onRemove: () => _removeFromCart(p['id']));
                  },
                ),
              ),

              // Cart summary
              if (_cart.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))]),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${_cart.fold(0, (s, e) => s + e.qty)} ta mahsulot', style: const TextStyle(color: AppColors.textSecondary)),
                      Text('${(_total / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                    ]),
                    const SizedBox(height: 10),
                    Consumer<WorkerOrderProvider>(
                      builder: (_, prov, __) => ElevatedButton.icon(
                        onPressed: prov.isActionLoading ? null : _placeOrder,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: prov.isActionLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Zakazni yuborish'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      ),
                    ),
                  ]),
                ),
            ]),
    );
  }
}

class _CartEntry {
  final int productId, qty;
  final String name;
  final double price;
  const _CartEntry({required this.productId, required this.name, required this.price, required this.qty});
}

class _ProductTile extends StatelessWidget {
  final dynamic product;
  final int qty;
  final VoidCallback onAdd, onRemove;
  const _ProductTile({required this.product, required this.qty, required this.onAdd, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final hasQty = qty > 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hasQty ? AppColors.primary : Colors.transparent, width: 1.5),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.fastfood_rounded, color: AppColors.primary, size: 24),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(product['name_uz'] ?? '', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(height: 4),
        Text('${((product['price'] ?? 0) / 1000).toStringAsFixed(0)}K', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        if (hasQty)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            GestureDetector(onTap: onRemove, child: Container(width: 24, height: 24, decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.remove, size: 14, color: AppColors.error))),
            SizedBox(width: 24, child: Center(child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)))),
            GestureDetector(onTap: onAdd, child: Container(width: 24, height: 24, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Icon(Icons.add, size: 14, color: Colors.white))),
          ])
        else
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
              child: const Text('+ Qo\'shish', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
      ]),
    );
  }
}

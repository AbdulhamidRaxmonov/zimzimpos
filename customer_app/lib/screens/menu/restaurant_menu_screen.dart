import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';
import '../../theme/app_theme.dart';
import '../cart/cart_screen.dart';
import 'widgets/product_card.dart';
import 'product_detail_screen.dart';

class RestaurantMenuScreen extends StatelessWidget {
  final RestaurantModel restaurant;
  const RestaurantMenuScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: menu.isMenuLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : CustomScrollView(
              slivers: [
                // Restaurant Header
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  backgroundColor: Colors.white,
                  leading: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const BackButton(color: AppColors.textPrimary),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1E2128), Color(0xFF2C3E50)],
                            ),
                          ),
                          child: const Center(child: Icon(Icons.restaurant_rounded, size: 80, color: Colors.white24)),
                        ),
                        // Info overlay
                        Positioned(
                          bottom: 0, left: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black87, Colors.transparent]),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(restaurant.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Row(children: [
                                  const Icon(Icons.star_rounded, size: 14, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text('${restaurant.rating} (${restaurant.reviewsCount} izoh)',
                                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: restaurant.isOpenNow ? AppColors.accent : AppColors.error,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(restaurant.isOpenNow ? 'Ochiq' : 'Yopiq',
                                      style: TextStyle(color: restaurant.isOpenNow ? AppColors.accent : AppColors.error, fontSize: 12)),
                                ]),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Category tabs
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _CategoryTabDelegate(
                    categories: menu.categories,
                    selectedIndex: menu.selectedCategoryIndex,
                    onSelected: menu.selectCategory,
                  ),
                ),

                // Products
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: menu.categories.isEmpty
                      ? const SliverFillRemaining(child: Center(child: Text('Menyu bo\'sh')))
                      : SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final product = menu.currentProducts[i];
                              return ProductCard(
                                product: product,
                                onTap: () => Navigator.push(ctx, MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(product: product, restaurant: restaurant),
                                )),
                                onAdd: () {
                                  cart.setRestaurant(restaurant.id, restaurant.name);
                                  cart.addItem(product);
                                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                    content: Text('${product.nameUz} savatga qo\'shildi'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: AppColors.accent,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ));
                                },
                              );
                            },
                            childCount: menu.currentProducts.length,
                          ),
                        ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 90)),
              ],
            ),

      // Floating cart button
      floatingActionButton: cart.itemCount > 0
          ? GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(8)),
                      child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 10),
                    const Text('Savat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const Spacer(),
                    Text('${(cart.subtotal / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _CategoryTabDelegate extends SliverPersistentHeaderDelegate {
  final List<CategoryModel> categories;
  final int selectedIndex;
  final Function(int) onSelected;

  const _CategoryTabDelegate({required this.categories, required this.selectedIndex, required this.onSelected});

  @override
  double get minExtent => 56;
  @override
  double get maxExtent => 56;

  @override
  bool shouldRebuild(covariant _CategoryTabDelegate oldDelegate) =>
      selectedIndex != oldDelegate.selectedIndex || categories != oldDelegate.categories;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: categories.length,
        itemBuilder: (ctx, i) => GestureDetector(
          onTap: () => onSelected(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: i == selectedIndex ? AppColors.primary : AppColors.bgLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              categories[i].name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: i == selectedIndex ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

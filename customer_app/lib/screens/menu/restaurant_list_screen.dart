import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/menu_provider.dart';
import '../../theme/app_theme.dart';
import '../home/widgets/home_content.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});
  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(title: const Text('Restoranlar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Restoran qidirish...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => menu.loadRestaurants(search: v),
            ),
          ),
          Expanded(
            child: menu.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : menu.restaurants.isEmpty
                    ? const Center(child: Text('Restoran topilmadi'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: menu.restaurants.length,
                        itemBuilder: (ctx, i) => RestaurantCard(restaurant: menu.restaurants[i]),
                      ),
          ),
        ],
      ),
    );
  }
}

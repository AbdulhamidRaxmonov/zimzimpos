import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/menu_provider.dart';
import '../../theme/app_theme.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>()
        ..loadCategories()
        ..loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = context.watch<MenuProvider>();

    return Row(
      children: [
        // Left - Categories sidebar
        Container(
          width: 200,
          decoration: const BoxDecoration(
            border: Border(right: BorderSide(color: Color(0xFFE0E0E0))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Kategoriyalar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
              ListTile.selectable(
                title: const Text('Barchasi'),
                selected: menuProvider.selectedCategoryId == -1,
                onPressed: () => menuProvider.selectCategory(-1),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: menuProvider.categories.length,
                  itemBuilder: (ctx, i) {
                    final cat = menuProvider.categories[i];
                    return ListTile.selectable(
                      title: Text(cat.nameUz),
                      selected: menuProvider.selectedCategoryId == cat.id,
                      onPressed: () {
                        menuProvider.selectCategory(cat.id);
                        menuProvider.loadProducts(categoryId: cat.id);
                      },
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(width: double.infinity),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: ButtonStyle(backgroundColor: WidgetStateProperty.all(AppColors.primary)),
                    onPressed: () => _showCategoryDialog(context),
                    child: const Text('+ Kategoriya'),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Right - Products
        Expanded(
          child: ScaffoldPage(
            header: PageHeader(
              title: const Text('Menyu Boshqaruvi'),
              commandBar: CommandBar(
                mainAxisAlignment: MainAxisAlignment.end,
                primaryItems: [
                  CommandBarButton(
                    icon: const Icon(FluentIcons.add),
                    label: const Text('Mahsulot qo\'shish'),
                    onPressed: () => _showProductDialog(context),
                  ),
                ],
              ),
            ),
            content: Column(
              children: [
                // Search
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: TextBox(
                    controller: _searchCtrl,
                    placeholder: 'Mahsulot qidirish...',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(FluentIcons.search, size: 16),
                    ),
                    onChanged: (val) => menuProvider.loadProducts(search: val),
                  ),
                ),

                // Products grid
                Expanded(
                  child: menuProvider.isLoading
                      ? const Center(child: ProgressRing())
                      : menuProvider.filteredProducts.isEmpty
                          ? const Center(child: Text('Mahsulot topilmadi'))
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 220,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.75,
                              ),
                              itemCount: menuProvider.filteredProducts.length,
                              itemBuilder: (ctx, i) => _ProductCard(
                                product: menuProvider.filteredProducts[i],
                              ),
                            ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showProductDialog(BuildContext context, [ProductModel? product]) {
    final nameCtrl = TextEditingController(text: product?.nameUz);
    final nameRuCtrl = TextEditingController(text: product?.nameRu);
    final priceCtrl = TextEditingController(text: product?.price.toStringAsFixed(0));
    final descCtrl = TextEditingController(text: product?.description);

    showDialog(
      context: context,
      builder: (ctx) => ContentDialog(
        title: Text(product == null ? 'Yangi mahsulot' : 'Mahsulotni tahrirlash'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nomi (UZ)'),
              const SizedBox(height: 4),
              TextBox(controller: nameCtrl, placeholder: 'O\'zbek tilida nom'),
              const SizedBox(height: 8),
              const Text('Nomi (RU)'),
              const SizedBox(height: 4),
              TextBox(controller: nameRuCtrl, placeholder: 'Rus tilida nom'),
              const SizedBox(height: 8),
              const Text('Narxi (so\'m)'),
              const SizedBox(height: 4),
              TextBox(controller: priceCtrl, placeholder: '35000'),
              const SizedBox(height: 8),
              const Text('Tavsif'),
              const SizedBox(height: 4),
              TextBox(controller: descCtrl, placeholder: 'Qisqa tavsif...', maxLines: 3),
            ],
          ),
        ),
        actions: [
          Button(child: const Text('Bekor'), onPressed: () => Navigator.pop(ctx)),
          FilledButton(
            style: ButtonStyle(backgroundColor: WidgetStateProperty.all(AppColors.primary)),
            child: Text(product == null ? 'Qo\'shish' : 'Saqlash'),
            onPressed: () async {
              final menuProvider = context.read<MenuProvider>();
              final data = {
                'name_uz': nameCtrl.text,
                'name_ru': nameRuCtrl.text,
                'price': double.tryParse(priceCtrl.text) ?? 0,
                'description_uz': descCtrl.text,
                'category_id': menuProvider.selectedCategoryId == -1
                    ? menuProvider.categories.first.id
                    : menuProvider.selectedCategoryId,
              };

              bool success;
              if (product == null) {
                success = await menuProvider.createProduct(data);
              } else {
                success = await menuProvider.updateProduct(product.id, data);
              }

              if (ctx.mounted) Navigator.pop(ctx);
              if (success && context.mounted) {
                displayInfoBar(context, builder: (_, close) => InfoBar(
                  title: Text(product == null ? 'Mahsulot qo\'shildi' : 'Yangilandi'),
                  severity: InfoBarSeverity.success,
                  onClose: close,
                ));
              }
            },
          ),
        ],
      ),
    );
  }

  void _showCategoryDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => ContentDialog(
        title: const Text('Yangi kategoriya'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kategoriya nomi'),
            const SizedBox(height: 4),
            TextBox(controller: nameCtrl, placeholder: 'Masalan: Ichimliklar'),
          ],
        ),
        actions: [
          Button(child: const Text('Bekor'), onPressed: () => Navigator.pop(ctx)),
          FilledButton(
            style: ButtonStyle(backgroundColor: WidgetStateProperty.all(AppColors.primary)),
            child: const Text('Qo\'shish'),
            onPressed: () async {
              await context.read<MenuProvider>().createCategory({'name_uz': nameCtrl.text});
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MenuProvider>();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
        border: Border.all(
          color: product.isAvailable ? Colors.transparent : AppColors.cancelled.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image placeholder
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: product.isAvailable
                    ? AppColors.primary.withOpacity(0.08)
                    : AppColors.textSecondary.withOpacity(0.08),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      FluentIcons.product_catalog,
                      size: 48,
                      color: product.isAvailable ? AppColors.primary.withOpacity(0.4) : AppColors.textSecondary,
                    ),
                  ),
                  if (!product.isAvailable)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: const Center(
                        child: Text('Mavjud emas', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  if (product.isPopular)
                    Positioned(
                      top: 8, right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                        child: const Text('🔥 TOP', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Info
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.nameUz, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('${(product.price / 1000).toStringAsFixed(0)}K so\'m', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: _SmallBtn(
                      icon: FluentIcons.edit,
                      label: 'Tahrir',
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _SmallBtn(
                      icon: product.isAvailable ? FluentIcons.hide3 : FluentIcons.view,
                      label: product.isAvailable ? 'Yashir' : 'Ko\'rsat',
                      color: product.isAvailable ? AppColors.cancelled : AppColors.accent,
                      onTap: () => provider.toggleAvailability(product.id),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _SmallBtn({required this.icon, required this.label, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: c),
            const SizedBox(width: 3),
            Text(label, style: TextStyle(fontSize: 11, color: c)),
          ],
        ),
      ),
    );
  }
}

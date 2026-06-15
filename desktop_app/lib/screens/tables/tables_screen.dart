import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../../models/table_model.dart';
import '../../providers/table_provider.dart';
import '../../theme/app_theme.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});
  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TableProvider>().loadTables();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tableProvider = context.watch<TableProvider>();

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Stol Xaritasi'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('Stol qo\'shish'),
              onPressed: () => _showAddTableDialog(context),
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('Yangilash'),
              onPressed: () => tableProvider.loadTables(),
            ),
          ],
        ),
      ),
      content: tableProvider.isLoading
          ? const Center(child: ProgressRing())
          : Column(
              children: [
                // Stats bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      _StatusChip(label: "Bo'sh", count: tableProvider.statusCounts['available'] ?? 0, color: AppColors.tableAvailable),
                      const SizedBox(width: 12),
                      _StatusChip(label: 'Band', count: tableProvider.statusCounts['occupied'] ?? 0, color: AppColors.tableOccupied),
                      const SizedBox(width: 12),
                      _StatusChip(label: 'Bron', count: tableProvider.statusCounts['reserved'] ?? 0, color: AppColors.tableReserved),
                      const SizedBox(width: 12),
                      _StatusChip(label: 'Tozalanmoqda', count: tableProvider.statusCounts['cleaning'] ?? 0, color: AppColors.tableCleaning),
                      const Spacer(),
                      // Floor selector
                      if (tableProvider.floors.length > 1)
                        ...tableProvider.floors.map((f) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Button(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(
                                tableProvider.selectedFloor == f ? AppColors.primary : Colors.transparent,
                              ),
                            ),
                            onPressed: () => tableProvider.setFloor(f),
                            child: Text('${f}-qavat', style: TextStyle(
                              color: tableProvider.selectedFloor == f ? Colors.white : AppColors.textPrimary,
                            )),
                          ),
                        )),
                    ],
                  ),
                ),

                // Table Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _TableGrid(tables: tableProvider.tablesByFloor),
                  ),
                ),
              ],
            ),
    );
  }

  void _showAddTableDialog(BuildContext context) {
    final numberCtrl = TextEditingController();
    final capacityCtrl = TextEditingController(text: '4');

    showDialog(
      context: context,
      builder: (ctx) => ContentDialog(
        title: const Text('Yangi stol qo\'shish'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Stol raqami'),
            const SizedBox(height: 4),
            TextBox(controller: numberCtrl, placeholder: 'Masalan: 15'),
            const SizedBox(height: 12),
            const Text('Sig\'im (o\'rindiqlar soni)'),
            const SizedBox(height: 4),
            TextBox(controller: capacityCtrl, placeholder: '4'),
          ],
        ),
        actions: [
          Button(
            child: const Text('Bekor'),
            onPressed: () => Navigator.pop(ctx),
          ),
          FilledButton(
            style: ButtonStyle(backgroundColor: WidgetStateProperty.all(AppColors.primary)),
            child: const Text('Qo\'shish'),
            onPressed: () async {
              final success = await context.read<TableProvider>().addTable({
                'number': int.tryParse(numberCtrl.text) ?? 1,
                'capacity': int.tryParse(capacityCtrl.text) ?? 4,
              });
              if (ctx.mounted) Navigator.pop(ctx);
              if (success && context.mounted) {
                displayInfoBar(context, builder: (_, close) => InfoBar(
                  title: const Text('Stol qo\'shildi'),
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
}

class _StatusChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatusChip({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text('$label: $count', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _TableGrid extends StatelessWidget {
  final List<TableModel> tables;
  const _TableGrid({required this.tables});

  @override
  Widget build(BuildContext context) {
    if (tables.isEmpty) {
      return const Center(child: Text('Stollar topilmadi'));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: tables.length,
      itemBuilder: (ctx, i) => _TableCard(table: tables[i]),
    );
  }
}

class _TableCard extends StatelessWidget {
  final TableModel table;
  const _TableCard({required this.table});

  Color get _statusColor {
    switch (table.status) {
      case 'available': return AppColors.tableAvailable;
      case 'occupied': return AppColors.tableOccupied;
      case 'reserved': return AppColors.tableReserved;
      case 'cleaning': return AppColors.tableCleaning;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TableProvider>();
    return GestureDetector(
      onTap: () => provider.selectTable(table),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _statusColor.withOpacity(0.3), width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(FluentIcons.table_computed, size: 24, color: _statusColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    table.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(FluentIcons.people, size: 11, color: AppColors.textSecondary),
                      const SizedBox(width: 2),
                      Text('${table.capacity}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: _statusColor, borderRadius: BorderRadius.circular(8)),
                    child: Text(table.statusLabel, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  if (table.activeOrder != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${(table.activeOrder!.total / 1000).toStringAsFixed(0)}K so\'m',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ],
                ],
              ),
            ),
            // Context menu button
            Positioned(
              top: 4,
              right: 4,
              child: _TableContextMenu(table: table),
            ),
          ],
        ),
      ),
    );
  }
}

class _TableContextMenu extends StatelessWidget {
  final TableModel table;
  const _TableContextMenu({required this.table});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TableProvider>();
    return FlyoutTarget(
      controller: FlyoutController(),
      child: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(FluentIcons.more, size: 12),
          onPressed: () {
            // Status change options
            showDialog(
              context: context,
              builder: (_) => ContentDialog(
                title: Text(table.name),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile.selectable(
                      leading: const Icon(FluentIcons.check_mark, color: AppColors.tableAvailable),
                      title: const Text("Bo'sh qilish"),
                      onPressed: () {
                        provider.updateTableStatus(table.id, 'available');
                        Navigator.pop(context);
                      },
                    ),
                    ListTile.selectable(
                      leading: const Icon(FluentIcons.clean_up, color: AppColors.tableCleaning),
                      title: const Text('Tozalanmoqda'),
                      onPressed: () {
                        provider.updateTableStatus(table.id, 'cleaning');
                        Navigator.pop(context);
                      },
                    ),
                    ListTile.selectable(
                      leading: const Icon(FluentIcons.event_to_do_logo_32, color: AppColors.tableReserved),
                      title: const Text('Bron qilish'),
                      onPressed: () {
                        provider.updateTableStatus(table.id, 'reserved');
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                actions: [
                  Button(
                    child: const Text('Yopish'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

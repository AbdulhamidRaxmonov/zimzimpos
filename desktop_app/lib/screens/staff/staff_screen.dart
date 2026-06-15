import 'package:fluent_ui/fluent_ui.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});
  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  List<dynamic> _staff = [];
  bool _isLoading = true;
  String _filterRole = '';

  final _roles = ['', 'waiter', 'chef', 'courier', 'cashier'];
  final _roleLabels = ['Barchasi', 'Ofitsiant', 'Oshpaz', 'Kuryer', 'Kassir'];
  final _roleColors = [AppColors.textSecondary, AppColors.confirmed, AppColors.cooking, AppColors.delivering, AppColors.ready];

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    setState(() => _isLoading = true);
    try {
      final params = <String, dynamic>{};
      if (_filterRole.isNotEmpty) params['role'] = _filterRole;
      final res = await ApiService.instance.get('/admin/staff', params: params);
      if (res['success'] == true) {
        setState(() => _staff = res['data'] as List);
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Xodimlar Boshqaruvi'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add_friend),
              label: const Text('Xodim qo\'shish'),
              onPressed: () => _showAddStaffDialog(context),
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // Role filter
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: List.generate(_roles.length, (i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    setState(() => _filterRole = _roles[i]);
                    _loadStaff();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: _filterRole == _roles[i] ? _roleColors[i] : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _roleColors[i].withOpacity(0.5)),
                    ),
                    child: Text(
                      _roleLabels[i],
                      style: TextStyle(
                        color: _filterRole == _roles[i] ? Colors.white : _roleColors[i],
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              )),
            ),
          ),

          // Staff table
          Expanded(
            child: _isLoading
                ? const Center(child: ProgressRing())
                : _staff.isEmpty
                    ? const Center(child: Text('Xodimlar topilmadi'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _staff.length,
                        itemBuilder: (ctx, i) => _StaffCard(staff: _staff[i], onRefresh: _loadStaff),
                      ),
          ),
        ],
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String selectedRole = 'waiter';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => ContentDialog(
          title: const Text('Yangi xodim qo\'shish'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ism Familiya'),
                const SizedBox(height: 4),
                TextBox(controller: nameCtrl, placeholder: 'Masalan: Ahmadjon Toshmatov'),
                const SizedBox(height: 10),
                const Text('Telefon raqam'),
                const SizedBox(height: 4),
                TextBox(controller: phoneCtrl, placeholder: '+998901234567'),
                const SizedBox(height: 10),
                const Text('Parol'),
                const SizedBox(height: 4),
                TextBox(controller: passCtrl, placeholder: 'Minimal 6 ta belgi', obscureText: true),
                const SizedBox(height: 10),
                const Text('Lavozim'),
                const SizedBox(height: 4),
                ComboBox<String>(
                  value: selectedRole,
                  items: const [
                    ComboBoxItem(value: 'waiter', child: Text('Ofitsiant')),
                    ComboBoxItem(value: 'chef', child: Text('Oshpaz')),
                    ComboBoxItem(value: 'courier', child: Text('Kuryer')),
                    ComboBoxItem(value: 'cashier', child: Text('Kassir')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedRole = v!),
                ),
              ],
            ),
          ),
          actions: [
            Button(child: const Text('Bekor'), onPressed: () => Navigator.pop(ctx)),
            FilledButton(
              style: ButtonStyle(backgroundColor: WidgetStateProperty.all(AppColors.primary)),
              child: const Text('Qo\'shish'),
              onPressed: () async {
                await ApiService.instance.post('/admin/staff', data: {
                  'name': nameCtrl.text,
                  'phone': phoneCtrl.text,
                  'password': passCtrl.text,
                  'role': selectedRole,
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _loadStaff();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  final Map<String, dynamic> staff;
  final VoidCallback onRefresh;
  const _StaffCard({required this.staff, required this.onRefresh});

  Color get _roleColor {
    switch (staff['role']) {
      case 'waiter': return AppColors.confirmed;
      case 'chef': return AppColors.cooking;
      case 'courier': return AppColors.delivering;
      case 'cashier': return AppColors.ready;
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = staff['is_active'] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _roleColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                (staff['name'] as String).substring(0, 1).toUpperCase(),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _roleColor),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(staff['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 2),
                Text(staff['phone'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),

          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: _roleColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Text(
              staff['role_label'] ?? staff['role'] ?? '',
              style: TextStyle(color: _roleColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),

          // Active/Inactive
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (isActive ? AppColors.ready : AppColors.cancelled).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isActive ? 'Faol' : 'Bloklangan',
              style: TextStyle(color: isActive ? AppColors.ready : AppColors.cancelled, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),

          // Toggle active
          IconButton(
            icon: Icon(
              isActive ? FluentIcons.blocked2 : FluentIcons.accept,
              size: 16,
              color: isActive ? AppColors.cancelled : AppColors.ready,
            ),
            onPressed: () async {
              await ApiService.instance.patch('/admin/staff/${staff['id']}/toggle-active');
              onRefresh();
            },
          ),
        ],
      ),
    );
  }
}

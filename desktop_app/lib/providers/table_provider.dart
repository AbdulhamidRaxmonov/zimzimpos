import 'package:flutter/foundation.dart';
import '../models/table_model.dart';
import '../services/api_service.dart';

class TableProvider extends ChangeNotifier {
  List<TableModel> _tables = [];
  TableModel? _selectedTable;
  bool _isLoading = false;
  String? _error;
  int _selectedFloor = 1;

  List<TableModel> get tables => _tables;
  TableModel? get selectedTable => _selectedTable;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get selectedFloor => _selectedFloor;

  List<int> get floors =>
      _tables.map((t) => t.floor).toSet().toList()..sort();

  List<TableModel> get tablesByFloor =>
      _tables.where((t) => t.floor == _selectedFloor).toList();

  Map<String, int> get statusCounts => {
    'available': _tables.where((t) => t.status == 'available').length,
    'occupied': _tables.where((t) => t.status == 'occupied').length,
    'reserved': _tables.where((t) => t.status == 'reserved').length,
    'cleaning': _tables.where((t) => t.status == 'cleaning').length,
  };

  Future<void> loadTables() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService.instance.get('/admin/tables');
      if (res['success'] == true) {
        _tables = (res['data'] as List).map((e) => TableModel.fromJson(e)).toList();
      }
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTable(Map<String, dynamic> data) async {
    try {
      final res = await ApiService.instance.post('/admin/tables', data: data);
      if (res['success'] == true) {
        _tables.add(TableModel.fromJson(res['data']));
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> updateTableStatus(int id, String status) async {
    try {
      final res = await ApiService.instance.patch('/admin/tables/$id/status', data: {'status': status});
      if (res['success'] == true) {
        final index = _tables.indexWhere((t) => t.id == id);
        if (index != -1) {
          _tables[index] = TableModel.fromJson(res['data']);
          notifyListeners();
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> deleteTable(int id) async {
    try {
      final res = await ApiService.instance.delete('/admin/tables/$id');
      if (res['success'] == true) {
        _tables.removeWhere((t) => t.id == id);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<String?> regenerateQr(int id) async {
    try {
      final res = await ApiService.instance.post('/admin/tables/$id/qr');
      if (res['success'] == true) {
        return res['data']['qr_code'];
      }
    } catch (_) {}
    return null;
  }

  void selectTable(TableModel? table) {
    _selectedTable = table;
    notifyListeners();
  }

  void setFloor(int floor) {
    _selectedFloor = floor;
    notifyListeners();
  }
}

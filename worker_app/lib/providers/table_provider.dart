import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class WaiterTableProvider extends ChangeNotifier {
  List<WorkerTable> _tables = [];
  bool _isLoading = false;
  String? _error;

  List<WorkerTable> get tables => _tables;
  bool get isLoading => _isLoading;

  List<WorkerTable> get availableTables =>
      _tables.where((t) => t.isAvailable && t.isActive).toList();

  List<WorkerTable> get occupiedTables =>
      _tables.where((t) => t.isOccupied && t.isActive).toList();

  Map<String, int> get statusCounts => {
    'available': _tables.where((t) => t.status == 'available').length,
    'occupied':  _tables.where((t) => t.status == 'occupied').length,
    'reserved':  _tables.where((t) => t.status == 'reserved').length,
    'cleaning':  _tables.where((t) => t.status == 'cleaning').length,
  };

  Future<void> loadTables() async {
    _isLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/waiter/tables');
      if (res['success'] == true) {
        _tables = (res['data'] as List).map((e) => WorkerTable.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }
}

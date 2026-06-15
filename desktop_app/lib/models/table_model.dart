class TableModel {
  final int id;
  final int number;
  final String name;
  final int capacity;
  final String status;
  final String statusLabel;
  final String statusColor;
  final int floor;
  final String? section;
  final String qrCode;
  final double xPosition;
  final double yPosition;
  final String shape;
  final bool isActive;
  final ActiveOrderInfo? activeOrder;

  const TableModel({
    required this.id,
    required this.number,
    required this.name,
    required this.capacity,
    required this.status,
    required this.statusLabel,
    required this.statusColor,
    required this.floor,
    this.section,
    required this.qrCode,
    required this.xPosition,
    required this.yPosition,
    required this.shape,
    required this.isActive,
    this.activeOrder,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) => TableModel(
    id: json['id'],
    number: json['number'],
    name: json['name'] ?? 'Stol ${json['number']}',
    capacity: json['capacity'],
    status: json['status'],
    statusLabel: json['status_label'] ?? json['status'],
    statusColor: json['status_color'] ?? '#4CAF50',
    floor: json['floor'] ?? 1,
    section: json['section'],
    qrCode: json['qr_code'] ?? '',
    xPosition: (json['x_position'] ?? 0).toDouble(),
    yPosition: (json['y_position'] ?? 0).toDouble(),
    shape: json['shape'] ?? 'rectangle',
    isActive: json['is_active'] ?? true,
    activeOrder: json['active_order'] != null
        ? ActiveOrderInfo.fromJson(json['active_order'])
        : null,
  );

  bool get isAvailable => status == 'available';
  bool get isOccupied => status == 'occupied';
  bool get isReserved => status == 'reserved';
  bool get isCleaning => status == 'cleaning';
}

class ActiveOrderInfo {
  final int id;
  final String orderNumber;
  final String status;
  final double total;
  final int itemsCount;
  final DateTime createdAt;

  const ActiveOrderInfo({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.itemsCount,
    required this.createdAt,
  });

  factory ActiveOrderInfo.fromJson(Map<String, dynamic> json) => ActiveOrderInfo(
    id: json['id'],
    orderNumber: json['order_number'],
    status: json['status'],
    total: (json['total'] ?? 0).toDouble(),
    itemsCount: json['items_count'] ?? 0,
    createdAt: DateTime.parse(json['created_at']),
  );
}

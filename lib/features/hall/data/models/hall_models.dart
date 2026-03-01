// ─── Hall ─────────────────────────────────────────────────────────────────────

class Hall {
  final String id;
  final String businessId;
  final String name;
  final String? description;
  final int gridColumns;
  final int gridRows;
  final double canvasWidth;
  final double canvasHeight;
  final double gridSize;

  const Hall({
    required this.id,
    required this.businessId,
    required this.name,
    required this.gridColumns,
    required this.gridRows,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.gridSize,
    this.description,
  });

  factory Hall.fromJson(Map<String, dynamic> json) => Hall(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        name: json['name'] as String,
        description: json['description'] as String?,
        gridColumns: json['grid_columns'] as int? ?? 10,
        gridRows: json['grid_rows'] as int? ?? 8,
        canvasWidth: (json['canvas_width'] as num?)?.toDouble() ?? 800,
        canvasHeight: (json['canvas_height'] as num?)?.toDouble() ?? 600,
        gridSize: (json['grid_size'] as num?)?.toDouble() ?? 60,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'name': name,
        if (description != null) 'description': description,
        'grid_columns': gridColumns,
        'grid_rows': gridRows,
        'canvas_width': canvasWidth,
        'canvas_height': canvasHeight,
        'grid_size': gridSize,
      };
}

// ─── Table ────────────────────────────────────────────────────────────────────

class TableModel {
  final String id;
  final String hallId;
  final String businessId;
  final int number;
  final int seats;
  final int? minSeats;
  final String status; // 'available' | 'occupied' | 'reserved'
  final int row;
  final int col;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final String shape; // 'rect' | 'round-rect' | 'circle' | 'oval'
  final String? waiterId;

  const TableModel({
    required this.id,
    required this.hallId,
    required this.businessId,
    required this.number,
    required this.seats,
    required this.status,
    required this.row,
    required this.col,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.rotation,
    required this.shape,
    this.minSeats,
    this.waiterId,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) => TableModel(
        id: json['id'].toString(),
        hallId: json['hall_id'].toString(),
        businessId: json['business_id'].toString(),
        number: json['number'] as int,
        seats: json['seats'] as int? ?? 4,
        minSeats: json['min_seats'] as int?,
        status: json['status'] as String? ?? 'available',
        row: json['row'] as int? ?? 0,
        col: json['col'] as int? ?? 0,
        x: (json['x'] as num?)?.toDouble() ?? 0,
        y: (json['y'] as num?)?.toDouble() ?? 0,
        width: (json['width'] as num?)?.toDouble() ?? 60,
        height: (json['height'] as num?)?.toDouble() ?? 60,
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
        shape: json['shape'] as String? ?? 'rect',
        waiterId: json['waiter_id']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'hall_id': hallId,
        'business_id': businessId,
        'number': number,
        'seats': seats,
        'status': status,
        'row': row,
        'col': col,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'shape': shape,
        if (minSeats != null) 'min_seats': minSeats,
        if (waiterId != null) 'waiter_id': waiterId,
      };

  bool get isAvailable => status == 'available';
  bool get isOccupied => status == 'occupied';
  bool get isReserved => status == 'reserved';
}

// ─── HallObject ───────────────────────────────────────────────────────────────

class HallObject {
  final String id;
  final String hallId;
  final String businessId;
  final String type;
  final String? label;
  final String? doorTarget;
  final int? barSeats;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;

  const HallObject({
    required this.id,
    required this.hallId,
    required this.businessId,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.rotation,
    this.label,
    this.doorTarget,
    this.barSeats,
  });

  factory HallObject.fromJson(Map<String, dynamic> json) => HallObject(
        id: json['id'].toString(),
        hallId: json['hall_id'].toString(),
        businessId: json['business_id'].toString(),
        type: json['type'] as String,
        label: json['label'] as String?,
        doorTarget: json['door_target'] as String?,
        barSeats: json['bar_seats'] as int?,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'hall_id': hallId,
        'business_id': businessId,
        'type': type,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        if (label != null) 'label': label,
        if (doorTarget != null) 'door_target': doorTarget,
        if (barSeats != null) 'bar_seats': barSeats,
      };
}

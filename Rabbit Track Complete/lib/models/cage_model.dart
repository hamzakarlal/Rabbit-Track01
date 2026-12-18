import 'package:cloud_firestore/cloud_firestore.dart';

class CageModel {
  static int _readInt(dynamic value, {required int fallback}) {
    if (value is num && value.isFinite) return value.toInt();
    if (value is String) {
      final parsed = num.tryParse(value.trim());
      if (parsed != null && parsed.isFinite) return parsed.toInt();
    }
    return fallback;
  }

  static DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  final String id;
  final String farmId;
  final String name;
  final String cageNumber;
  final String type;
  final int stories;
  final String storyDescription;
  final String dimensions;
  final String section;
  final int capacity;
  final int occupied;
  final String status;
  final String imagePath;
  final List<String> assignedRabbits;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CageModel({
    required this.id,
    required this.farmId,
    required this.name,
    required this.cageNumber,
    required this.type,
    required this.stories,
    required this.storyDescription,
    required this.dimensions,
    required this.section,
    required this.capacity,
    required this.occupied,
    required this.status,
    required this.imagePath,
    required this.assignedRabbits,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get occupancyRatio =>
      capacity <= 0 ? 0.0 : (occupied / capacity).clamp(0.0, 1.0);

  factory CageModel.fromMap(Map<String, dynamic> map, String id) {
    final rawType = (map['type'] ?? 'Wooden Hutch').toString();
    final isCondo = rawType.toLowerCase().contains('condo');
    final rawName = (map['name'] ?? id).toString();
    final rawCageNum = (map['cageNumber'] ?? rawName).toString();
    final cap = _readInt(map['capacity'], fallback: 2).clamp(1, 1000);
    final used = _readInt(map['occupied'], fallback: 0).clamp(0, 1000);
    final rawAssigned = map['assignedRabbits'];
    final assigned = rawAssigned is List
        ? rawAssigned
              .whereType<String>()
              .where((s) => s.trim().isNotEmpty)
              .toList()
        : <String>[];
    final effectiveUsed = used > 0 ? used : assigned.length;
    final inferredStatus = effectiveUsed > 0 ? 'Occupied' : 'Available';

    return CageModel(
      id: id,
      farmId: (map['farmId'] ?? '').toString(),
      name: rawName,
      cageNumber: rawCageNum,
      type: rawType,
      stories: _readInt(
        map['stories'],
        fallback: isCondo ? 3 : 2,
      ).clamp(1, 1000),
      storyDescription:
          (map['storyDescription'] ??
                  (isCondo
                      ? 'Multi-tier indoor condo with soft bedding & ramps'
                      : '2-Story wooden hutch with upper nesting loft'))
              .toString(),
      dimensions: (map['dimensions'] ?? '140 x 65 x 100 cm').toString(),
      section: (map['section'] ?? 'A').toString(),
      capacity: cap,
      occupied: effectiveUsed,
      status: (map['status'] ?? inferredStatus).toString(),
      imagePath:
          (map['imagePath'] ??
                  (isCondo
                      ? 'assets/images/cage_condo.jpg'
                      : 'assets/images/cage_hutch.jpg'))
              .toString(),
      assignedRabbits: assigned,
      notes: map['notes']?.toString(),
      createdAt: _readDate(map['createdAt']),
      updatedAt: _readDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'farmId': farmId,
      'name': name,
      'cageNumber': cageNumber,
      'type': type,
      'stories': stories,
      'storyDescription': storyDescription,
      'dimensions': dimensions,
      'section': section,
      'capacity': capacity,
      'occupied': occupied,
      'status': status,
      'imagePath': imagePath,
      'assignedRabbits': assignedRabbits,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  CageModel copyWith({
    String? name,
    String? cageNumber,
    String? type,
    int? stories,
    String? storyDescription,
    String? dimensions,
    String? section,
    int? capacity,
    int? occupied,
    String? status,
    String? imagePath,
    List<String>? assignedRabbits,
    String? notes,
    DateTime? updatedAt,
  }) {
    return CageModel(
      id: id,
      farmId: farmId,
      name: name ?? this.name,
      cageNumber: cageNumber ?? this.cageNumber,
      type: type ?? this.type,
      stories: stories ?? this.stories,
      storyDescription: storyDescription ?? this.storyDescription,
      dimensions: dimensions ?? this.dimensions,
      section: section ?? this.section,
      capacity: capacity ?? this.capacity,
      occupied: occupied ?? this.occupied,
      status: status ?? this.status,
      imagePath: imagePath ?? this.imagePath,
      assignedRabbits: assignedRabbits ?? this.assignedRabbits,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

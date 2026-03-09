import 'package:equatable/equatable.dart';

class RoomModel extends Equatable {
  final String id;
  final String name;
  final String createdBy;
  final DateTime createdAt;
  final bool isActive;
  final int maxParticipants;
  final String? password;
  final String jitsiRoomName; // Уникальное имя для Jitsi

  const RoomModel({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.createdAt,
    this.isActive = true,
    this.maxParticipants = 10,
    this.password,
    required this.jitsiRoomName,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] as String,
      name: json['name'] as String,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      isActive: json['is_active'] as bool? ?? true,
      maxParticipants: json['max_participants'] as int? ?? 10,
      password: json['password'] as String?,
      jitsiRoomName: json['jitsi_room_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'is_active': isActive,
      'max_participants': maxParticipants,
      'password': password,
      'jitsi_room_name': jitsiRoomName,
    };
  }

  @override
  List<Object?> get props => [id, name, createdBy, createdAt, isActive, maxParticipants, password, jitsiRoomName];
}
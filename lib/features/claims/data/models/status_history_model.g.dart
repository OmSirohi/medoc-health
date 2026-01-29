// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'status_history_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StatusHistoryModelAdapter extends TypeAdapter<StatusHistoryModel> {
  @override
  final int typeId = 5;

  @override
  StatusHistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StatusHistoryModel(
      status: fields[0] as ClaimStatus,
      timestamp: fields[1] as DateTime,
      reason: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, StatusHistoryModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.status)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.reason);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusHistoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

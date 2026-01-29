// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advance_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AdvanceModelAdapter extends TypeAdapter<AdvanceModel> {
  @override
  final int typeId = 2;

  @override
  AdvanceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AdvanceModel(
      advanceId: fields[0] as String,
      date: fields[1] as DateTime,
      amount: fields[2] as double,
    );
  }

  @override
  void write(BinaryWriter writer, AdvanceModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.advanceId)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.amount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdvanceModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

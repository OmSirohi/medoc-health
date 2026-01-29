// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'claim_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ClaimModelAdapter extends TypeAdapter<ClaimModel> {
  @override
  final int typeId = 0;

  @override
  ClaimModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ClaimModel(
      claimId: fields[0] as String,
      patientName: fields[1] as String,
      patientId: fields[2] as String,
      hospitalName: fields[3] as String,
      insuranceProvider: fields[4] as String,
      dateOfAdmission: fields[5] as DateTime,
      dateOfDischarge: fields[6] as DateTime?,
      status: fields[7] as ClaimStatus,
      bills: (fields[8] as List).cast<BillModel>(),
      advances: (fields[9] as List).cast<AdvanceModel>(),
      settlements: (fields[10] as List).cast<SettlementModel>(),
      notes: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime,
      statusHistory: (fields[14] as List).cast<StatusHistoryModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, ClaimModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.claimId)
      ..writeByte(1)
      ..write(obj.patientName)
      ..writeByte(2)
      ..write(obj.patientId)
      ..writeByte(3)
      ..write(obj.hospitalName)
      ..writeByte(4)
      ..write(obj.insuranceProvider)
      ..writeByte(5)
      ..write(obj.dateOfAdmission)
      ..writeByte(6)
      ..write(obj.dateOfDischarge)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.bills)
      ..writeByte(9)
      ..write(obj.advances)
      ..writeByte(10)
      ..write(obj.settlements)
      ..writeByte(11)
      ..write(obj.notes)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.statusHistory);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ItemAdapter extends TypeAdapter<Item> {
  @override
  final int typeId = 1;

  @override
  Item read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Item(
      id: fields[0] as String,
      groupId: fields[1] as String,
      name: fields[2] as String,
      cost: fields[3] as int?,
      isPaid: fields[4] as bool,
      sortOrder: fields[5] as int,
      dueDate: fields[6] as DateTime?,
      remindH7: (fields[7] as bool?) ?? false,
      remindH3: (fields[8] as bool?) ?? false,
      remindH1: (fields[9] as bool?) ?? false,
      remindH0: (fields[10] as bool?) ?? false,
      photoPath: fields[11] as String?,
      priority: (fields[12] as int?) ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, Item obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.groupId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.cost)
      ..writeByte(4)
      ..write(obj.isPaid)
      ..writeByte(5)
      ..write(obj.sortOrder)
      ..writeByte(6)
      ..write(obj.dueDate)
      ..writeByte(7)
      ..write(obj.remindH7)
      ..writeByte(8)
      ..write(obj.remindH3)
      ..writeByte(9)
      ..write(obj.remindH1)
      ..writeByte(10)
      ..write(obj.remindH0)
      ..writeByte(11)
      ..write(obj.photoPath)
      ..writeByte(12)
      ..write(obj.priority);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

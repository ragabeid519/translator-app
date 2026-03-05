// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StoredDataAdapter extends TypeAdapter<StoredData> {
  @override
  final int typeId = 0;

  @override
  StoredData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StoredData(
      sourceLang: fields[0] as String,
      targetLang: fields[1] as String,
      text: fields[2] as String,
      translatedText: fields[3] as String,
      matchs: (fields[4] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, StoredData obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.sourceLang)
      ..writeByte(1)
      ..write(obj.targetLang)
      ..writeByte(2)
      ..write(obj.text)
      ..writeByte(3)
      ..write(obj.translatedText)
      ..writeByte(4)
      ..write(obj.matchs);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoredDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

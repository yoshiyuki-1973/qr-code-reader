import 'package:hive/hive.dart';

class QrEntry extends HiveObject {
  String id;
  String rawValue;
  String systemType;
  String title;
  String memo;
  List<String> systemTags;
  List<String> userTags;
  bool favorite;
  DateTime createdAt;
  DateTime? lastUsedAt;

  QrEntry({
    required this.id,
    required this.rawValue,
    required this.systemType,
    this.title = '',
    this.memo = '',
    this.systemTags = const [],
    this.userTags = const [],
    this.favorite = false,
    required this.createdAt,
    this.lastUsedAt,
  });
}

class QrEntryAdapter extends TypeAdapter<QrEntry> {
  @override
  final int typeId = 0;

  @override
  QrEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return QrEntry(
      id: fields[0] as String,
      rawValue: fields[1] as String,
      systemType: fields[2] as String,
      title: fields[3] as String? ?? '',
      memo: fields[4] as String? ?? '',
      systemTags: (fields[5] as List?)?.cast<String>() ?? [],
      userTags: (fields[6] as List?)?.cast<String>() ?? [],
      favorite: fields[7] as bool? ?? false,
      createdAt: fields[8] as DateTime,
      lastUsedAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, QrEntry obj) {
    writer.writeByte(10);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.rawValue);
    writer.writeByte(2);
    writer.write(obj.systemType);
    writer.writeByte(3);
    writer.write(obj.title);
    writer.writeByte(4);
    writer.write(obj.memo);
    writer.writeByte(5);
    writer.write(obj.systemTags);
    writer.writeByte(6);
    writer.write(obj.userTags);
    writer.writeByte(7);
    writer.write(obj.favorite);
    writer.writeByte(8);
    writer.write(obj.createdAt);
    writer.writeByte(9);
    writer.write(obj.lastUsedAt);
  }
}

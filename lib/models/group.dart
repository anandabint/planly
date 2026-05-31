import 'package:hive/hive.dart';

part 'group.g.dart';

/// Sebuah grup keperluan, mis. "Pernikahan" atau "Belanja Bulanan".
/// Item-item ([Item]) terhubung ke grup ini lewat [Item.groupId].
@HiveType(typeId: 0)
class Group {
  /// UUID, dibuat saat grup ditambahkan.
  @HiveField(0)
  final String id;

  /// Nama grup. Wajib diisi.
  @HiveField(1)
  final String title;

  /// Waktu pembuatan, dipakai untuk pengurutan default.
  @HiveField(2)
  final DateTime createdAt;

  const Group({
    required this.id,
    required this.title,
    required this.createdAt,
  });

  Group copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
  }) {
    return Group(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Group(id: $id, title: $title, createdAt: $createdAt)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Group &&
          other.id == id &&
          other.title == title &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, title, createdAt);
}

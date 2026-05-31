import 'package:hive/hive.dart';

part 'item.g.dart';

/// Satu baris keperluan di dalam sebuah [Group].
@HiveType(typeId: 1)
class Item {
  /// UUID, dibuat saat item ditambahkan.
  @HiveField(0)
  final String id;

  /// FK ke [Group.id] pemilik item ini.
  @HiveField(1)
  final String groupId;

  /// Nama item. Wajib diisi.
  @HiveField(2)
  final String name;

  /// Biaya dalam rupiah tanpa desimal.
  /// Null artinya biaya belum diisi dan item ini TIDAK ikut perhitungan total.
  @HiveField(3)
  final int? cost;

  /// Status pembayaran. Default false (belum dibayar).
  @HiveField(4)
  final bool isPaid;

  /// Urutan tampil di dalam grup (manual, bukan alfabetis).
  @HiveField(5)
  final int sortOrder;

  /// Tenggat item. Null artinya tidak ada tenggat dan tidak ada pengingat.
  @HiveField(6)
  final DateTime? dueDate;

  /// Pengingat H-7 sebelum [dueDate]. Default false.
  @HiveField(7)
  final bool remindH7;

  /// Pengingat H-3 sebelum [dueDate]. Default false.
  @HiveField(8)
  final bool remindH3;

  /// Pengingat H-1 sebelum [dueDate]. Default false.
  @HiveField(9)
  final bool remindH1;

  /// Pengingat hari-H ([dueDate]). Default false.
  @HiveField(10)
  final bool remindH0;

  /// Path file foto bukti bayar di app directory. Null artinya tanpa lampiran.
  @HiveField(11)
  final String? photoPath;

  /// Tingkat prioritas: 0 = tidak mendesak (default), 1 = normal, 2 = mendesak.
  @HiveField(12)
  final int priority;

  const Item({
    required this.id,
    required this.groupId,
    required this.name,
    this.cost,
    this.isPaid = false,
    this.sortOrder = 0,
    this.dueDate,
    this.remindH7 = false,
    this.remindH3 = false,
    this.remindH1 = false,
    this.remindH0 = false,
    this.photoPath,
    this.priority = 0,
  });

  /// True jika item ini ikut diperhitungkan dalam total
  /// (punya biaya yang terisi).
  bool get countsTowardTotal => cost != null;

  /// Sisa hari sampai [dueDate], dihitung per tanggal (mengabaikan jam) dari
  /// hari ini. Negatif jika sudah lewat. Null jika item tak punya tenggat.
  int? get daysUntilDue {
    final due = dueDate;
    if (due == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    return dueDay.difference(today).inDays;
  }

  /// True jika item perlu perhatian segera — dipakai untuk dot merah di layar
  /// detail sekaligus badge di daftar grup. Mendesak bila prioritasnya
  /// "mendesak" (2) atau tenggatnya tinggal <= 3 hari. Item yang sudah lunas
  /// ([isPaid]) tidak pernah dianggap mendesak, apa pun prioritasnya.
  bool get isUrgent =>
      !isPaid &&
      (priority == 2 || (daysUntilDue != null && daysUntilDue! <= 3));

  /// Salin item dengan sebagian field diubah.
  ///
  /// Karena [cost], [dueDate], dan [photoPath] boleh null, set
  /// [clearCost]/[clearDueDate]/[clearPhoto] ke true untuk mengosongkannya.
  /// Mengisi nilai sekaligus flag clear-nya tidak diperbolehkan.
  Item copyWith({
    String? id,
    String? groupId,
    String? name,
    int? cost,
    bool clearCost = false,
    bool? isPaid,
    int? sortOrder,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? remindH7,
    bool? remindH3,
    bool? remindH1,
    bool? remindH0,
    String? photoPath,
    bool clearPhoto = false,
    int? priority,
  }) {
    assert(
      !(clearCost && cost != null),
      'Jangan set cost sekaligus clearCost.',
    );
    assert(
      !(clearDueDate && dueDate != null),
      'Jangan set dueDate sekaligus clearDueDate.',
    );
    assert(
      !(clearPhoto && photoPath != null),
      'Jangan set photoPath sekaligus clearPhoto.',
    );
    return Item(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      cost: clearCost ? null : (cost ?? this.cost),
      isPaid: isPaid ?? this.isPaid,
      sortOrder: sortOrder ?? this.sortOrder,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      remindH7: remindH7 ?? this.remindH7,
      remindH3: remindH3 ?? this.remindH3,
      remindH1: remindH1 ?? this.remindH1,
      remindH0: remindH0 ?? this.remindH0,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      priority: priority ?? this.priority,
    );
  }

  @override
  String toString() =>
      'Item(id: $id, groupId: $groupId, name: $name, cost: $cost, '
      'isPaid: $isPaid, sortOrder: $sortOrder, dueDate: $dueDate, '
      'remindH7: $remindH7, remindH3: $remindH3, remindH1: $remindH1, '
      'remindH0: $remindH0, photoPath: $photoPath, priority: $priority)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          other.id == id &&
          other.groupId == groupId &&
          other.name == name &&
          other.cost == cost &&
          other.isPaid == isPaid &&
          other.sortOrder == sortOrder &&
          other.dueDate == dueDate &&
          other.remindH7 == remindH7 &&
          other.remindH3 == remindH3 &&
          other.remindH1 == remindH1 &&
          other.remindH0 == remindH0 &&
          other.photoPath == photoPath &&
          other.priority == priority;

  @override
  int get hashCode => Object.hash(
        id,
        groupId,
        name,
        cost,
        isPaid,
        sortOrder,
        dueDate,
        remindH7,
        remindH3,
        remindH1,
        remindH0,
        photoPath,
        priority,
      );
}

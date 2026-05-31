# Keperluan App — Context for Claude Code

## Deskripsi
Aplikasi Android offline-first untuk mencatat keperluan beserta estimasi biaya.
Menggantikan Google Keep untuk use case: grup keperluan + item + total otomatis.

## Tech Stack
- Flutter (Android only)
- Hive (local database)
- Riverpod (state management)
- intl (format Rupiah)
- uuid (generate ID)

## Struktur Data

### Group
- id: String (UUID)
- title: String (required)
- createdAt: DateTime

### Item
- id: String (UUID)
- groupId: String (FK ke Group)
- name: String (required)
- cost: int? (nullable, rupiah, tanpa desimal)
- isPaid: bool (default false)
- sortOrder: int

## Aturan Bisnis
- Item tanpa biaya (cost null) tidak ikut perhitungan total
- Total "belum dibayar" = sum cost item isPaid=false dan cost tidak null
- Total "sudah dibayar" = sum cost item isPaid=true dan cost tidak null
- Hapus grup = hapus semua item di dalamnya (cascade delete)
- Nama item wajib diisi, biaya boleh kosong
- Urutan item sesuai sortOrder, bukan alfabetis

## Screens
1. Daftar Grup — list semua grup, total belum bayar per grup, tombol tambah
2. Detail Grup — list item, checkbox, summary bar (belum/sudah/total), tambah item
3. Form Item — input nama + biaya, simpan/batal
4. Form Grup — input nama grup, simpan/batal
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Layanan lampiran foto bukti bayar untuk sebuah item.
///
/// Foto yang dipilih (dari kamera/galeri) berada di direktori sementara milik
/// plugin; layanan ini menyalinnya ke sub-folder `item_photos` di dalam app
/// documents directory agar persisten, lalu mengembalikan path salinan itu.
/// Semua anggota statis karena cukup satu instance picker untuk seluruh app.
class PhotoService {
  PhotoService._();

  static final ImagePicker _picker = ImagePicker();
  static final Uuid _uuid = Uuid();

  /// Sub-folder tempat semua foto bukti bayar disimpan.
  static const String _folder = 'item_photos';

  /// Ambil foto dari kamera, simpan ke app directory, kembalikan path-nya.
  /// Mengembalikan null jika pengguna membatalkan.
  static Future<String?> pickFromCamera() => _pickAndPersist(ImageSource.camera);

  /// Ambil foto dari galeri, simpan ke app directory, kembalikan path-nya.
  /// Mengembalikan null jika pengguna membatalkan.
  static Future<String?> pickFromGallery() =>
      _pickAndPersist(ImageSource.gallery);

  /// Hapus file foto pada [path]. Aman dipanggil walau file sudah tidak ada.
  static Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<String?> _pickAndPersist(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      // Kompres secukupnya supaya file bukti bayar tidak terlalu besar.
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (picked == null) return null;
    return _persist(picked);
  }

  /// Salin file sementara [picked] ke `item_photos` dengan nama unik.
  static Future<String> _persist(XFile picked) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}$_folder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final dest =
        '${dir.path}${Platform.pathSeparator}${_uuid.v4()}${_extensionOf(picked.path)}';
    await File(picked.path).copy(dest);
    return dest;
  }

  /// Ekstensi file (termasuk titik) dari [path], default `.jpg` bila tak ada.
  static String _extensionOf(String path) {
    final sep = path.lastIndexOf(RegExp(r'[\\/]'));
    final dot = path.lastIndexOf('.');
    if (dot > sep && dot != -1) return path.substring(dot);
    return '.jpg';
  }
}

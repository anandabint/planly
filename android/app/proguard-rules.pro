# ===========================================================================
# ProGuard / R8 rules untuk Planly (release build).
#
# Minifikasi & resource shrinking diaktifkan di build.gradle.kts. Aturan di
# bawah menjaga kelas/anggota yang dipakai lewat refleksi atau serialisasi
# oleh sejumlah plugin agar tidak ikut di-strip / di-obfuscate.
# ===========================================================================

# --- Flutter (umum) --------------------------------------------------------
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# --- Hive ------------------------------------------------------------------
# Hive berjalan murni di sisi Dart sehingga sebenarnya tidak terpengaruh R8
# (R8 hanya menyentuh kode Java/Kotlin). Disertakan untuk kelengkapan serta
# menjaga atribut anotasi/Signature yang juga dibutuhkan plugin lain.
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod

# --- flutter_local_notifications ------------------------------------------
# Plugin memakai Gson untuk (de)serialisasi detail jadwal notifikasi, jadi
# kelas plugin + modelnya harus dipertahankan utuh.
-keep class com.dexterous.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepclassmembers class com.dexterous.flutterlocalnotifications.models.** { *; }
-dontwarn com.dexterous.**

# Gson (dependensi flutter_local_notifications)
-keep class com.google.gson.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepclassmembers,allowobfuscation class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-dontwarn com.google.gson.**

# --- share_plus ------------------------------------------------------------
-keep class dev.fluttercommunity.plus.share.** { *; }
-dontwarn dev.fluttercommunity.plus.share.**

# --- image_picker ----------------------------------------------------------
-keep class io.flutter.plugins.imagepicker.** { *; }
-dontwarn io.flutter.plugins.imagepicker.**

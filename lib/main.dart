import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'controllers/settings_controller.dart';
import 'data/hive_setup.dart';
import 'l10n/app_localizations.dart';
import 'providers/box_providers.dart';
import 'screens/main_shell.dart';
import 'services/notification_service.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Pertahankan splash native hingga inisialisasi data selesai.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final boxes = await initHive();
  await NotificationService.init();
  // Muat data simbol tanggal (intl) agar DateFormat bisa memformat tanggal
  // sesuai bahasa aktif tanpa perlu koneksi internet.
  await initializeDateFormatting();

  // Inisialisasi selesai — lepas splash agar UI utama tampil.
  FlutterNativeSplash.remove();

  runApp(
    ProviderScope(
      overrides: [
        // Inject box yang sudah dibuka ke provider yang berbasis sinkron.
        groupsBoxProvider.overrideWithValue(boxes.groups),
        itemsBoxProvider.overrideWithValue(boxes.items),
        settingsBoxProvider.overrideWithValue(boxes.settings),
      ],
      child: const PlanlyApp(),
    ),
  );
}

class PlanlyApp extends ConsumerWidget {
  const PlanlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dengarkan darkMode & language agar tema dan bahasa ikut berubah secara
    // reaktif saat diubah di halaman Pengaturan (preferensi dibaca dari Hive
    // box 'settings' lewat SettingsController).
    final darkMode =
        ref.watch(settingsControllerProvider.select((s) => s.darkMode));
    final language =
        ref.watch(settingsControllerProvider.select((s) => s.language));

    return MaterialApp(
      title: 'Planly',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Shell utama dengan bottom navigation; tab default = Groups.
      home: const MainShell(),
    );
  }
}

/// Tema terang sesuai design system Planly.
ThemeData _lightTheme() {
  final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.secondary,
    onSecondary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    error: AppColors.error,
    onError: Colors.white,
    outline: AppColors.border,
  );

  // Font DM Sans di-bundle sebagai asset lokal (lihat pubspec.yaml) sehingga
  // tidak perlu koneksi internet untuk memuat font.
  final textTheme = ThemeData.light().textTheme.apply(
    fontFamily: 'DM Sans',
    bodyColor: AppColors.textPrimary,
    displayColor: AppColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      foregroundColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        fontFamily: 'DM Sans',
        color: AppColors.primary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: const IconThemeData(color: AppColors.primary),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.secondary,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    inputDecorationTheme: const InputDecorationTheme(
      border: UnderlineInputBorder(),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.secondary, width: 2),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.secondary
            : null,
      ),
    ),
  );
}

/// Tema gelap dasar (memakai font yang sama). Polish design system fokus pada
/// tema terang; tema gelap dibuat koheren agar toggle tetap berfungsi.
ThemeData _darkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(secondary: AppColors.secondary),
    textTheme: ThemeData(brightness: Brightness.dark)
        .textTheme
        .apply(fontFamily: 'DM Sans'),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
  );
}

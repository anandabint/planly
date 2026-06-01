import 'package:flutter/material.dart';

/// Route dengan transisi slide horizontal yang halus, dipakai menggantikan
/// [MaterialPageRoute] di seluruh app.
///
/// - Saat **push**: halaman baru meluncur dari kanan ke kiri.
/// - Saat **pop**: halaman teratas meluncur kembali dari kiri ke kanan
///   (Navigator menjalankan animasi yang sama secara terbalik).
///
/// Durasi 250 ms dengan [Curves.easeInOut] agar terasa lembut.
class SlidePageRoute<T> extends PageRouteBuilder<T> {
  SlidePageRoute({required Widget page, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 250),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            );
          },
        );
}

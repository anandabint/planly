import 'package:flutter/material.dart';

/// Kotak abu beranimasi *shimmer* — komponen dasar untuk semua skeleton.
///
/// Sorotan terang bergerak dari kiri ke kanan terus-menerus menggunakan
/// [AnimationController] + [LinearGradient] yang digeser tiap frame.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
    this.shape = BoxShape.rectangle,
  });

  /// Lebar kotak. Bila null, mengisi lebar yang tersedia (mis. dalam Expanded).
  final double? width;
  final double height;
  final double borderRadius;
  final BoxShape shape;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Gradient abu terang-gelap; "highlight" yang bergerak menyapu kotak.
    final base = dark ? const Color(0xFF2C2C2E) : const Color(0xFFE4E7EC);
    final highlight = dark ? const Color(0xFF3A3A3D) : const Color(0xFFF4F6F8);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.shape,
            borderRadius: widget.shape == BoxShape.rectangle
                ? BorderRadius.circular(widget.borderRadius)
                : null,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [base, highlight, base],
              stops: const [0.1, 0.5, 0.9],
              transform: _SlidingGradient(_controller.value),
            ),
          ),
        );
      },
    );
  }
}

/// Menggeser [LinearGradient] secara horizontal agar sorotan bergerak dari
/// luar-kiri ke luar-kanan seiring nilai animasi (0..1), lalu berulang.
class _SlidingGradient extends GradientTransform {
  const _SlidingGradient(this.value);

  final double value;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = bounds.width * (value * 3 - 1.5);
    return Matrix4.translationValues(dx, 0, 0);
  }
}

/// Placeholder satu baris item: ikon bulat + dua baris teks.
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SkeletonBox(width: 40, height: 40, shape: BoxShape.circle),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 160, height: 14),
                SizedBox(height: 8),
                SkeletonBox(width: 100, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder kartu grup — meniru tata letak baris pada daftar grup
/// (ikon membulat + judul + subjudul + ikon menu).
class SkeletonGroupCard extends StatelessWidget {
  const SkeletonGroupCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              SkeletonBox(width: 40, height: 40, borderRadius: 10),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 150, height: 14),
                    SizedBox(height: 10),
                    SkeletonBox(width: 90, height: 12),
                  ],
                ),
              ),
              SizedBox(width: 12),
              SkeletonBox(width: 24, height: 24, borderRadius: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder kartu item — meniru tata letak baris item dalam detail grup
/// (kotak checkbox + nama + nominal).
class SkeletonItemCard extends StatelessWidget {
  const SkeletonItemCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              SkeletonBox(width: 22, height: 22, borderRadius: 4),
              SizedBox(width: 16),
              Expanded(child: SkeletonBox(height: 14)),
              SizedBox(width: 16),
              SkeletonBox(width: 70, height: 14),
            ],
          ),
        ),
      ),
    );
  }
}

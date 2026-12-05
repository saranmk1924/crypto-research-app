// lib/core/common_widget/loading_list.dart
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

/// Shared loading skeleton: 10 shimmering placeholder rows that mimic a coin
/// list item. Shown while the first page of data is loading.
class LoadingList extends StatelessWidget {
  const LoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      // Shimmer colors are picked per theme so the skeleton looks right in both.
      baseColor: dark ? const Color(0xFF1F2733) : const Color(0xFFE3E6EA),
      highlightColor: dark ? const Color(0xFF2B3544) : const Color(0xFFF4F5F7),
      child: ListView.builder(
        // Skeleton is not scrollable; it is replaced once data arrives.
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 10,
        itemBuilder: (_, _) => const _SkeletonRow(),
      ),
    );
  }
}

/// One placeholder row: logo circle on the left, name/symbol lines in the
/// middle, price/change lines on the right.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  /// Builds a grey block (rectangle or circle) used as a skeleton shape.
  Widget _box(double w, double h, {bool circle = false}) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: Colors.white, // shimmer repaints this with its own colors
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _box(32, 32, circle: true), // coin logo
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_box(110, 14), const SizedBox(height: 6), _box(50, 12)],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [_box(80, 14), const SizedBox(height: 6), _box(50, 12)],
          ),
        ],
      ),
    );
  }
}
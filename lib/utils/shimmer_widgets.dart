import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/utils/responsive.dart';

class NimbusShimmer extends StatelessWidget {
  const NimbusShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE1E9F8),
      highlightColor: const Color(0xFFF6F9FF),
      child: child,
    );
  }
}

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE1E9F8),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

Widget regionChipShimmer([double width = 76]) {
  return Container(
    width: width,
    height: 36,
    margin: const EdgeInsets.only(right: 10, top: 10, bottom: 10),
    decoration: BoxDecoration(
      color: const Color(0xFFE1E9F8),
      borderRadius: BorderRadius.circular(99),
    ),
  );
}

class CityCardShimmerTile extends StatelessWidget {
  const CityCardShimmerTile({super.key, this.marginBottom = 14});

  final double marginBottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: marginBottom),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: NimbusShimmer(
        child: Row(
          children: [
            const ShimmerBox(width: 60, height: 60, borderRadius: 16),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 130, height: 16, borderRadius: 8),
                  SizedBox(height: 8),
                  ShimmerBox(width: 160, height: 12, borderRadius: 6),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const ShimmerBox(width: 42, height: 26, borderRadius: 8),
          ],
        ),
      ),
    );
  }
}

class HomeCitiesShimmerList extends StatelessWidget {
  const HomeCitiesShimmerList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.gridColumns(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (columns == 1)
          ...List.generate(itemCount, (_) => const CityCardShimmerTile())
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: 88,
            ),
            itemCount: itemCount * columns,
            itemBuilder: (context, index) =>
                const CityCardShimmerTile(marginBottom: 0),
          ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'Fetching cities…',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.loginScreenSecondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class CityDetailShimmerView extends StatelessWidget {
  const CityDetailShimmerView({super.key, this.cityName});

  final String? cityName;

  @override
  Widget build(BuildContext context) {
    final label = cityName != null && cityName!.isNotEmpty
        ? 'Loading $cityName…'
        : 'Loading weather…';
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NimbusShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ShimmerBox(height: 205, borderRadius: 24),
                const SizedBox(height: 16),
                Row(
                  children: const [
                    Expanded(child: ShimmerBox(height: 82, borderRadius: 18)),
                    SizedBox(width: 12),
                    Expanded(child: ShimmerBox(height: 82, borderRadius: 18)),
                    SizedBox(width: 12),
                    Expanded(child: ShimmerBox(height: 82, borderRadius: 18)),
                  ],
                ),
                const SizedBox(height: 16),
                const ShimmerBox(height: 140, borderRadius: 20),
                const SizedBox(height: 20),
                const ShimmerBox(width: 130, height: 18, borderRadius: 8),
                const SizedBox(height: 12),
                const ShimmerBox(height: 68, borderRadius: 18),
                const SizedBox(height: 12),
                const ShimmerBox(height: 68, borderRadius: 18),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.loginScreenSecondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesShimmerList extends StatelessWidget {
  const FavoritesShimmerList({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.gridColumns(context);
    if (columns == 1) {
      return ListView.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) => _FavoriteCardShimmer(marginBottom: 14),
      );
    }
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        mainAxisExtent: 92,
      ),
      itemCount: itemCount * columns,
      itemBuilder: (context, index) => _FavoriteCardShimmer(marginBottom: 0),
    );
  }
}

class _FavoriteCardShimmer extends StatelessWidget {
  const _FavoriteCardShimmer({required this.marginBottom});

  final double marginBottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: marginBottom),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: NimbusShimmer(
        child: Row(
          children: const [
            ShimmerBox(width: 56, height: 56, borderRadius: 16),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShimmerBox(width: 130, height: 16, borderRadius: 8),
                  SizedBox(height: 8),
                  ShimmerBox(width: 100, height: 12, borderRadius: 6),
                ],
              ),
            ),
            SizedBox(width: 10),
            ShimmerBox(width: 36, height: 36, borderRadius: 99),
            SizedBox(width: 8),
            ShimmerBox(width: 36, height: 36, borderRadius: 99),
          ],
        ),
      ),
    );
  }
}

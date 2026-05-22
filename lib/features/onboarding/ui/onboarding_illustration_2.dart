import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/icons/iconsax.dart';

class OnboardingIllustration2 extends StatelessWidget {
  const OnboardingIllustration2({super.key});

  @override
  Widget build(BuildContext context) {
    final tileSize = 40.r;
    final radius = BorderRadius.circular(10.r);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tiles 1–5: completed (green + white tick)
            for (int i = 0; i < 5; i++) ...[
              Container(
                width: tileSize,
                height: tileSize,
                decoration: BoxDecoration(
                  color: const Color(0xFF1D9E75),
                  borderRadius: radius,
                ),
                child: Center(
                  child: Icon(
                    Iconsax.tick_circle,
                    color: Colors.white,
                    size: tileSize * 0.55,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
            ],

            // Tile 6 — today: green + fire + white ring
            Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                color: const Color(0xFF1D9E75),
                borderRadius: radius,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7),
                  width: 2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1D9E75).withValues(alpha: 0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '🔥',
                  style: TextStyle(fontSize: tileSize * 0.5),
                ),
              ),
            ),
            SizedBox(width: 6.w),

            // Tile 7 — upcoming: outlined, empty
            Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: const Color(0xFF9FE1CB),
                  width: 1.5,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 24.h),

        Text(
          '🔥 5-day streak',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF085041),
          ),
        ),
      ],
    );
  }
}

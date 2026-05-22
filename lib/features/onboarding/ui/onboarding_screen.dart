import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'onboarding_illustration_1.dart';
import 'onboarding_illustration_2.dart';
import 'onboarding_illustration_3.dart';

// ── Page data ─────────────────────────────────────────────────────────────────

const _pages = [
  (
    heading: 'Plant your habits',
    body:
        'Choose what matters to you. Add habits with a custom icon and color — make them truly yours.',
  ),
  (
    heading: 'Build your streak',
    body:
        'Show up every day and watch your streak grow. Rootine tracks your best streak and celebrates milestones.',
  ),
  (
    heading: 'Never miss a day',
    body:
        'Set a personal reminder for each habit. Rootine nudges you gently at the right time — every day.',
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await Hive.box('settings').put('onboarding_done', true);
    if (mounted) context.goNamed('today');
  }

  void _nextPage() => _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top 48 % — illustration panels ──────────────────────────
            Expanded(
              flex: 48,
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: const [
                  _IllustrationPanel(child: OnboardingIllustration1()),
                  _IllustrationPanel(child: OnboardingIllustration2()),
                  _IllustrationPanel(child: OnboardingIllustration3()),
                ],
              ),
            ),

            // ── Bottom 52 % — content ────────────────────────────────────
            Expanded(
              flex: 52,
              child: Padding(
                padding: EdgeInsets.fromLTRB(0, 28.h, 0, 0),
                child: Column(
                  children: [
                    // Page indicator dots
                    _PageDots(currentPage: _currentPage),
                    SizedBox(height: 28.h),

                    // Heading + body (fades when page changes)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _PageText(
                        key: ValueKey(_currentPage),
                        heading: _pages[_currentPage].heading,
                        body: _pages[_currentPage].body,
                      ),
                    ),

                    const Spacer(),

                    // Action buttons
                    Padding(
                      padding:
                          EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _currentPage < 2
                            ? _NavButtons(
                                key: const ValueKey('nav'),
                                onSkip: _finishOnboarding,
                                onNext: _nextPage,
                              )
                            : _FinishButton(
                                key: const ValueKey('finish'),
                                onPressed: _finishOnboarding,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Illustration panel ────────────────────────────────────────────────────────

class _IllustrationPanel extends StatelessWidget {
  const _IllustrationPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE1F5EE),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32.r)),
      ),
      child: child,
    );
  }
}

// ── Page dots ─────────────────────────────────────────────────────────────────

class _PageDots extends StatelessWidget {
  const _PageDots({required this.currentPage});

  final int currentPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final active = i == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: active ? 24.w : 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color:
                active ? const Color(0xFF1D9E75) : const Color(0xFF9FE1CB),
            borderRadius: BorderRadius.circular(4.r),
          ),
        );
      }),
    );
  }
}

// ── Page text (heading + body) ─────────────────────────────────────────────────

class _PageText extends StatelessWidget {
  const _PageText({super.key, required this.heading, required this.body});

  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Text(
            heading,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF085041),
              height: 1.2,
            ),
          ),
        ),
        SizedBox(height: 14.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.sp,
              color: const Color(0xFF5F5E5A),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Navigation buttons ────────────────────────────────────────────────────────

class _NavButtons extends StatelessWidget {
  const _NavButtons({super.key, required this.onSkip, required this.onNext});

  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF9FE1CB),
          ),
          child: Text(
            'Skip',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
          ),
        ),
        FilledButton(
          onPressed: onNext,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1D9E75),
            padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
          ),
          child: Text(
            'Next →',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// ── Finish button ─────────────────────────────────────────────────────────────

class _FinishButton extends StatelessWidget {
  const _FinishButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF1D9E75),
        ),
        child: Text(
          'Start building habits 🌿',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

import 'package:evently_app/core/config/app_config.dart';
import 'package:evently_app/core/theme/app_colors.dart';
import 'package:evently_app/core/utils/context_extention.dart';
import 'package:evently_app/models/onboarding_model.dart';
import 'package:evently_app/ui/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  static const String routeName = '/onboarding';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await Provider.of<AppConfig>(
      context,
      listen: false,
    ).setOnboardingSeen(true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  void _nextPage(int totalPages) {
    if (_currentIndex < totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppConfig>(context);
    final isDark = provider.themeMode == ThemeMode.dark;
    final appColors = isDark ? DarkAppColors() : LightAppColors();
    final pages = OnboardingModel.getOnboardingPages(isDark);
    final currentPage = pages[_currentIndex];
    final isLastPage = _currentIndex == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, isDark, appColors, isLastPage),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Image.asset(
                      pages[index].imagePath,
                      fit: BoxFit.contain,
                    ),
                  );
                },
              ),
            ),
            _buildBottomContent(
              context,
              isDark,
              appColors,
              currentPage,
              isLastPage,
              pages.length,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    bool isDark,
    AppColors appColors,
    bool isLastPage,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentIndex > 0)
            IconButton(
              onPressed: () => _previousPage(),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: context.colors.primary,
              ),
            )
          else
            const SizedBox(width: 40),
          Image.asset(
            'assets/images/app_logo_${isDark ? "dark" : "light"}.png',
            width: MediaQuery.sizeOf(context).width * 0.35,
          ),
          if (!isLastPage)
            _skipButton(
              context,
              appColors: appColors,
              onTap: _completeOnboarding,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Text(
                'Skip',
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            const SizedBox(width: 56),
        ],
      ),
    );
  }

  Widget _skipButton(
    BuildContext context, {
    required AppColors appColors,
    required VoidCallback onTap,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(8),
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: context.colors.onPrimary,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: appColors.strokeColor),
        ),
        child: child,
      ),
    );
  }

  Widget _buildBottomContent(
    BuildContext context,
    bool isDark,
    AppColors appColors,
    OnboardingModel currentPage,
    bool isLastPage,
    int totalPages,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: isDark ? context.colors.surface : context.colors.onPrimary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: SmoothPageIndicator(
              controller: _pageController,
              count: totalPages,
              effect: ExpandingDotsEffect(
                dotHeight: 7,
                dotWidth: 7,
                expansionFactor: 3,
                spacing: 6,
                activeDotColor: context.colors.primary,
                dotColor: appColors.disableColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            currentPage.title,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            currentPage.description,
            style: context.text.bodyMedium?.copyWith(
              color: appColors.secondaryTextColor,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => _nextPage(totalPages),
            child: Text(isLastPage ? 'Get started' : 'Next'),
          ),
        ],
      ),
    );
  }
}

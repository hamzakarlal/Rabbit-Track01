import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    _introController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) _introController.value = 1;
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  Widget _reveal(Widget child, {bool logo = false}) {
    final animation = _introController.drive(CurveTween(
      curve: logo ? const Interval(0, .65, curve: Curves.easeOutBack)
          : const Interval(.15, 1, curve: Curves.easeOutCubic),
    ));
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => Opacity(
        opacity: animation.value.clamp(0.0, 1.0).toDouble(),
        child: logo
            ? Transform.scale(scale: .7 + .3 * animation.value, child: child)
            : Transform.translate(offset: Offset(0, 14 * (1 - animation.value)), child: child),
      ),
    );
  }
  int _page = 0;
  bool _redirecting = false;
  static const _titles = [
    'Rabbit Track',
    'Know every rabbit.',
    'Find your farm rhythm.',
    'See how you’re growing.',
  ];
  static const _images = [
    'assets/images/rabbit_rex.png',
    'assets/images/rabbit_lop.png',
    'assets/images/cage_hutch.jpg',
    'assets/images/rabbit_white.png',
  ];
  static const _descriptions = [
    'Good records. Better care.',
    'From first check-in to full-grown, keep the details that matter close.',
    'Make space for good care with housing, feeding, and health in one place.',
    'Small notes add up. Turn your records into a clearer picture of your farm.',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    if (auth.valueOrNull != null && !_redirecting) {
      _redirecting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/');
      });
    }
    final intro = _page == 0;
    final darkIntro = intro && !kIsWeb;
    return Scaffold(
      backgroundColor: darkIntro
          ? AppColors.primaryDark
          : intro
              ? const Color(0xFFDCE8D5)
              : AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 40,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: intro
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (intro) ...[
                        _reveal(Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.pets,
                            color: AppColors.primaryDark,
                            size: 28,
                          ),
                        ), logo: true),
                        const SizedBox(height: 12),
                        Text(
                          'THE SMALL FARM JOURNAL',
                          style: TextStyle(
                            color: darkIntro
                                ? AppColors.primarySurface
                                : AppColors.textSecondary,
                            fontSize: 10,
                            letterSpacing: 1.7,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _titles[_page].toUpperCase(),
                          style: AppTextStyles.displayLarge.copyWith(
                            color: darkIntro
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          _descriptions[_page],
                          style: TextStyle(
                            color: darkIntro
                                ? AppColors.primarySurface
                                : AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'RABBIT TRACK',
                                style: AppTextStyles.labelSmall.copyWith(
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go('/auth/login'),
                              child: const Text('Skip'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (intro) _reveal(ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(_images[_page], height: 260,
                          width: double.infinity, fit: BoxFit.cover),
                      )) else ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          _images[_page],
                          height: intro ? 260 : 280,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (!intro) ...[
                        const SizedBox(height: 12),
                        Text(
                          '0$_page / 03  ·  GETTING STARTED',
                          style: AppTextStyles.labelSmall.copyWith(
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _titles[_page],
                          style: AppTextStyles.displayMedium,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _descriptions[_page],
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: intro
                              ? FilledButton.styleFrom(
                                  backgroundColor: AppColors.primarySurface,
                                  foregroundColor: AppColors.primaryDark,
                                )
                              : null,
                          onPressed: () {
                            if (_page < 3) {
                              setState(() => _page++);
                            } else {
                              context.go('/auth/register');
                            }
                          },
                          child: Text(
                            intro
                                ? 'Get started  →'
                                : _page == 3
                                ? 'Create account  →'
                                : 'Continue  →',
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/auth/login'),
                        child: Text(
                          intro
                              ? 'Sign in'
                              : 'Already have an account? Sign in',
                          style: TextStyle(
                            color: darkIntro
                                ? AppColors.primarySurface
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

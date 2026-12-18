import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';

class FarmHeaderSlider extends StatefulWidget {
  final String farmName;
  final String location;
  const FarmHeaderSlider({
    super.key,
    required this.farmName,
    required this.location,
  });

  @override
  State<FarmHeaderSlider> createState() => _FarmHeaderSliderState();
}

class _FarmHeaderSliderState extends State<FarmHeaderSlider>
    with WidgetsBindingObserver {
  static const _slideCount = 8;
  final _pages = PageController();
  Timer? _timer;
  int _index = 0;
  bool _paused = false;
  bool _foreground = true;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.of(context).disableAnimations;
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    if (_paused || !_foreground || _reduceMotion) return;
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && _pages.hasClients) {
        _pages.animateToPage(
          (_index + 1) % _slideCount,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _restart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      (
        'assets/images/banner.png',
        'Welcome to your farm',
        widget.location.isEmpty
            ? widget.farmName
            : '${widget.farmName} / ${widget.location}',
        '/farm',
      ),
      (
        'assets/images/a7d3c0781d0dedc861d1255b9006ecd2.jpg',
        'Meet the herd',
        'Explore rabbit profiles and records',
        '/rabbits',
      ),
      (
        'assets/images/ae6d73272db3326382586cf87b40572e.jpg',
        'Breeding & kindling',
        'Review breeding records and expected dates',
        '/breeding',
      ),
      (
        'assets/images/cage_hutch.jpg',
        'A good day to grow',
        widget.location.isEmpty
            ? widget.farmName
            : '${widget.farmName} / ${widget.location}',
        '/farm',
      ),
      (
        'assets/images/0f07b2f0c17f449d0549685cffbb921f.jpg',
        'Know every rabbit',
        'Explore the herd register',
        '/rabbits',
      ),
      (
        'assets/images/cage_condo.jpg',
        'Housing & capacity',
        'Manage hutches and capacity',
        '/cages',
      ),
      (
        'assets/images/ffd161c56cab9dbf82a2d87291a6bea3.jpg',
        'Farm workspace',
        'Open farm tools and operations',
        '/farm',
      ),
      (
        'assets/images/0cb9bfaf9d4e97a6394e14e232dbe16c.jpg',
        'Herd records',
        'Review rabbit profiles and status',
        '/rabbits',
      ),
    ];
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 226,
            child: PageView.builder(
              controller: _pages,
              itemCount: slides.length,
              onPageChanged: (i) {
                setState(() => _index = i);
                _restart();
              },
              itemBuilder: (context, i) {
                final slide = slides[i];
                return Material(
                  color: AppColors.primaryDark,
                  child: InkWell(
                    onTap: () => context.go(slide.$4),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            slide.$1,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            cacheWidth: 960,
                          ),
                        ),
                        Container(
                          color: AppColors.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      slide.$2,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      slide.$3.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFC9D7C5),
                                        fontSize: 9,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 19,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < slides.length; i++)
              Semantics(
                button: true,
                label: 'Show slide ${i + 1}',
                child: InkWell(
                  onTap: () {
                    if (_reduceMotion) {
                      _pages.jumpToPage(i);
                    } else {
                      _pages.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _index ? 20 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.primary
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: _paused ? 'Play slides' : 'Pause slides',
              onPressed: () {
                setState(() => _paused = !_paused);
                _restart();
              },
              icon: Icon(
                _paused ? Icons.play_arrow : Icons.pause,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// lib/screens/create/scene_detection_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import 'style_library_screen.dart';

class SceneDetectionScreen extends StatefulWidget {
  final String imagePath;
  const SceneDetectionScreen({super.key, required this.imagePath});

  @override
  State<SceneDetectionScreen> createState() => _SceneDetectionScreenState();
}

class _SceneDetectionScreenState extends State<SceneDetectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _scanController;
  int _currentStep = 0;
  bool _scanComplete = false;

  final List<Map<String, dynamic>> _analysisSteps = [
    {'label': 'Detecting wall boundaries...', 'icon': Icons.crop_rounded},
    {'label': 'Analyzing structural integrity...', 'icon': Icons.engineering_rounded},
    {'label': 'Measuring light penetration...', 'icon': Icons.wb_sunny_rounded},
    {'label': 'Identifying support columns...', 'icon': Icons.view_column_rounded},
    {'label': 'Mapping floor layout...', 'icon': Icons.grid_4x4_rounded},
  ];

  final List<Map<String, dynamic>> _detectedTags = [
    {
      'label': 'Open Floor Plan',
      'confidence': 0.95,
      'icon': Icons.zoom_out_map,
      'position': const Offset(0.2, 0.3),
    },
    {
      'label': 'Exposed Concrete',
      'confidence': 0.88,
      'icon': Icons.layers_rounded,
      'position': const Offset(0.6, 0.5),
    },
    {
      'label': 'Low-Light Zone',
      'confidence': 0.92,
      'icon': Icons.wb_cloudy_rounded,
      'position': const Offset(0.15, 0.15),
    },
    {
      'label': 'Support Column',
      'confidence': 0.85,
      'icon': Icons.view_column_rounded,
      'position': const Offset(0.75, 0.25),
    },
    {
      'label': 'Level Slab',
      'confidence': 0.91,
      'icon': Icons.foundation_rounded,
      'position': const Offset(0.5, 0.7),
    },
    {
      'label': 'Utility Zone',
      'confidence': 0.78,
      'icon': Icons.plumbing_rounded,
      'position': const Offset(0.3, 0.65),
    },
  ];

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _startAnalysis();
  }

  void _startAnalysis() async {
    for (int i = 0; i < _analysisSteps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) setState(() => _currentStep = i + 1);
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() => _scanComplete = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, animation, _) =>
                StyleLibraryScreen(imagePath: widget.imagePath),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  Widget _buildImageWidget() {
    if (widget.imagePath.startsWith('http')) {
      return Image.network(widget.imagePath, fit: BoxFit.cover);
    }
    return Image.file(File(widget.imagePath), fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(child: _buildImageWidget()),

          // Premium Dark Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.4),
                    Colors.transparent,
                    AppTheme.primaryDark.withValues(alpha: 0.8),
                    AppTheme.primaryDark,
                  ],
                  stops: const [0, 0.4, 0.8, 1.0],
                ),
              ),
            ),
          ),

          // ── SCANNING LINE (TECH EFFECT) ──────────────────────────────────
          if (!_scanComplete)
            AnimatedBuilder(
              animation: _scanController,
              builder: (context, child) {
                return Positioned(
                  top: size.height * _scanController.value,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppTheme.accentNeon.withValues(alpha: 0.8),
                              AppTheme.accentNeon,
                              AppTheme.accentNeon.withValues(alpha: 0.8),
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentNeon.withValues(alpha: 0.6),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.transparent,
                              AppTheme.accentNeon.withValues(alpha: 0.05),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          // ── CORNER BRACKETS ───────────────────────────────────────────────
          if (!_scanComplete) ...[
            _CornerBracket(alignment: Alignment.topLeft, margin: const EdgeInsets.only(top: 100, left: 32)),
            _CornerBracket(alignment: Alignment.topRight, margin: const EdgeInsets.only(top: 100, right: 32), rotation: 1),
            _CornerBracket(alignment: Alignment.bottomLeft, margin: const EdgeInsets.only(bottom: 300, left: 32), rotation: 3),
            _CornerBracket(alignment: Alignment.bottomRight, margin: const EdgeInsets.only(bottom: 300, right: 32), rotation: 2),
          ],

          // ── DETECTION TAGS ────────────────────────────────────────────────
          ...List.generate(_detectedTags.length, (index) {
            final tag = _detectedTags[index];
            final pos = tag['position'] as Offset;
            final shouldShow = _currentStep > (index * _analysisSteps.length / _detectedTags.length).floor();

            if (!shouldShow) return const SizedBox.shrink();

            return Positioned(
              left: size.width * pos.dx,
              top: (size.height - 300) * pos.dy + 80, // Offset to stay in view
              child: _DetectionTag(
                label: tag['label'] as String,
                confidence: tag['confidence'] as double,
                icon: tag['icon'] as IconData,
                delay: Duration(milliseconds: index * 200),
              ),
            );
          }),

          // ── BOTTOM ANALYSIS PANEL ──────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppTheme.primaryDark],
                  stops: const [0, 0.2],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _scanComplete ? "ANALYSIS SUCCESSFUL" : "PROCESSING DATA",
                              style: TextStyle(
                                color: _scanComplete ? AppTheme.accentNeon : AppTheme.sunGlow,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _scanComplete ? "Style library unlocked" : "Mapping environment boundaries",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                overflow: TextOverflow.ellipsis,
                              ),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      if (!_scanComplete)
                        Text(
                          "${(_currentStep / _analysisSteps.length * 100).toInt()}%",
                          style: const TextStyle(color: AppTheme.accentNeon, fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // PROGRESS INDICATORS (TECH PILLS)
                  Row(
                    children: List.generate(_analysisSteps.length, (index) {
                      final isDone = _currentStep > index;
                      final isCurrent = _currentStep == index;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: 6,
                          margin: EdgeInsets.only(right: index == _analysisSteps.length - 1 ? 0 : 8),
                          decoration: BoxDecoration(
                            color: isDone ? AppTheme.accentNeon : isCurrent ? AppTheme.sunGlow : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: isCurrent ? [BoxShadow(color: AppTheme.sunGlow.withValues(alpha: 0.4), blurRadius: 10)] : null,
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // LIVE FEED STATS
                  ...List.generate(_analysisSteps.length, (index) {
                    final step = _analysisSteps[index];
                    final isDone = _currentStep > index;
                    final isCurrent = _currentStep == index;

                    if (!isDone && !isCurrent) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Icon(
                            isDone ? Icons.check_circle_rounded : step['icon'] as IconData,
                            color: isDone ? AppTheme.accentNeon : AppTheme.sunGlow,
                            size: 16,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              step['label'] as String,
                              style: TextStyle(
                                color: isDone ? Colors.white70 : Colors.white,
                                fontSize: 13,
                                fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Spacer(),
                          if (isDone)
                            const Text("LOCALIZED", style: TextStyle(color: AppTheme.accentNeon, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ],
                      ),
                    ).animate().fadeIn().slideX(begin: 0.1);
                  }).reversed.take(3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final Alignment alignment;
  final EdgeInsets margin;
  final int rotation;

  const _CornerBracket({
    required this.alignment,
    required this.margin,
    this.rotation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: margin,
          child: RotatedBox(
            quarterTurns: rotation,
            child: CustomPaint(
              size: const Size(40, 40),
              painter: _BracketPainter(),
            ),
          ),
        ),
      ),
    )
    .animate(onPlay: (c) => c.repeat(reverse: true))
    .fade(begin: 0.2, end: 1.0, duration: 800.ms);
  }
}

class _BracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.accentNeon
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    canvas.drawPath(
      Path()
        ..moveTo(size.width, 0)
        ..lineTo(0, 0)
        ..lineTo(0, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DetectionTag extends StatelessWidget {
  final String label;
  final double confidence;
  final IconData icon;
  final Duration delay;

  const _DetectionTag({
    required this.label,
    required this.confidence,
    required this.icon,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accentNeon.withValues(alpha: 0.4)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.accentNeon),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
              Text("${(confidence * 100).toInt()}% CONFIDENCE", style: const TextStyle(color: AppTheme.accentNeon, fontSize: 8, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay).scale(begin: const Offset(0.5, 0.5), curve: Curves.easeOutBack);
  }
}


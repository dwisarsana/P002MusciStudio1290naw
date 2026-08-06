// lib/screens/create/upload_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_container.dart';
import 'scene_detection_screen.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen>
    with TickerProviderStateMixin {
  bool _isAnalyzing = false;
  String? _selectedImage;
  int _currentTipIndex = 0;
  late final PageController _tipController;
  late final AnimationController _pulseController;

  final List<Map<String, dynamic>> _tips = [
    {
      'icon': Icons.wb_sunny_rounded,
      'title': 'Good Lighting',
      'desc': 'Natural daylight works best for accurate analysis',
      'color': const Color(0xFFFFB74D),
    },
    {
      'icon': Icons.crop_free_rounded,
      'title': 'Full Area Visible',
      'desc': 'Capture the entire space you want to transform',
      'color': const Color(0xFF64B5F6),
    },
    {
      'icon': Icons.straighten_rounded,
      'title': 'Straight Angle',
      'desc': 'Hold your phone level for the best perspective',
      'color': const Color(0xFF81C784),
    },
    {
      'icon': Icons.hd_rounded,
      'title': 'High Resolution',
      'desc': 'Clear photos produce more detailed music studio designs',
      'color': const Color(0xFFB39DDB),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tipController = PageController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Auto-scroll tips
    Future.delayed(const Duration(seconds: 3), _autoScrollTips);
  }

  void _autoScrollTips() {
    if (!mounted) return;
    setState(() {
      _currentTipIndex = (_currentTipIndex + 1) % _tips.length;
    });
    if (_tipController.hasClients) {
      _tipController.animateToPage(
        _currentTipIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
    Future.delayed(const Duration(seconds: 4), _autoScrollTips);
  }

  @override
  void dispose() {
    _tipController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _pickImage() async {
    final ImagePicker picker = ImagePicker();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSourcePicker(),
    );

    if (source == null) return;

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 92,
        maxWidth: 2048,
      );

      if (image != null) {
        HapticFeedback.mediumImpact();
        setState(() {
          _isAnalyzing = true;
          _selectedImage = image.path;
        });

        // Show analysis animation for 1.5s
        await Future.delayed(const Duration(milliseconds: 1500));

        if (mounted) {
          setState(() => _isAnalyzing = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _onContinue() {
    if (_selectedImage != null) {
      HapticFeedback.lightImpact();
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, _) => SceneDetectionScreen(
            imagePath: _selectedImage!,
          ),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  Widget _buildSourcePicker() {
    return GlassContainer(
      color: AppTheme.charcoal,
      opacity: 0.95,
      blur: 30,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            'Add Your MusicStudio Photo',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how you\'d like to capture your space',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white60,
                ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _SourceOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'Camera',
                  subtitle: 'Take a photo now',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SourceOption(
                  icon: Icons.photo_library_rounded,
                  label: 'Gallery',
                  subtitle: 'Choose existing',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5C6BC0), Color(0xFF3949AB)],
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "CAPTURE SPACE",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.help_outline_rounded, color: Colors.white, size: 20),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // ── BACKGROUND GRADIENTS ──────────────────────────────────────
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentNeon.withValues(alpha: 0.05),
              ),
            ).animate().blur(begin: const Offset(100, 100), end: const Offset(80, 80), duration: 4.seconds).fade(begin: 0.3, end: 0.6),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // ── HERO SECTION ───────────────────────────────────────────
                  Column(
                    children: [
                      const Text(
                        "Start Your\nTransformation",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: -1,
                        ),
                      ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentNeon.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.accentNeon.withValues(alpha: 0.2)),
                        ),
                        child: const Text(
                          "AI WILL ANALYZE YOUR music studio SPACE",
                          style: TextStyle(
                            color: AppTheme.accentNeon,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // ── UPLOAD AREA (LARGE PORTAL) ─────────────────────────────
                  GestureDetector(
                    onTap: _isAnalyzing ? null : _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 380,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: _isAnalyzing ? AppTheme.accentNeon : Colors.white.withValues(alpha: 0.1),
                          width: 2,
                        ),
                        boxShadow: [
                          if (_isAnalyzing)
                            BoxShadow(
                              color: AppTheme.accentNeon.withValues(alpha: 0.2),
                              blurRadius: 40,
                              spreadRadius: -10,
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(38),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_selectedImage != null)
                              Positioned.fill(
                                child: Image.file(File(_selectedImage!), fit: BoxFit.cover),
                              )
                            else
                              Positioned.fill(
                                child: Image.asset(
                                  'assets/images/placeholder_upload.jpeg',
                                  fit: BoxFit.cover,
                                  opacity: const AlwaysStoppedAnimation(0.4),
                                ),
                              ),

                            // Glass Overlay when no image
                            if (_selectedImage == null)
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.2),
                                      AppTheme.primaryDark.withValues(alpha: 0.8),
                                    ],
                                  ),
                                ),
                              ),

                            // Center UI
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!_isAnalyzing) ...[
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentNeon.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.add_a_photo_rounded, color: AppTheme.accentNeon, size: 40),
                                  ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                                  const SizedBox(height: 20),
                                  const Text(
                                    "Tap to select image",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "CLEAR & WELL-LIT PHOTOS WORK BEST",
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ] else
                                  Column(
                                    children: [
                                      const SizedBox(
                                        width: 64,
                                        height: 64,
                                        child: CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation(AppTheme.accentNeon),
                                          strokeWidth: 4,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      const Text(
                                        "AI ANALYZING...",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().scale(begin: const Offset(0.95, 0.95), duration: 600.ms, curve: Curves.easeOutCubic),

                  const SizedBox(height: 32),

                  // ── PRO TIPS CAROUSEL ────────────────────────────────────
                  SizedBox(
                    height: 125,
                    child: PageView.builder(
                      controller: _tipController,
                      onPageChanged: (i) => setState(() => _currentTipIndex = i),
                      itemCount: _tips.length,
                      itemBuilder: (context, index) {
                        final tip = _tips[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: (tip['color'] as Color).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(tip['icon'] as IconData, color: tip['color'] as Color, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      tip['title'] as String,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tip['desc'] as String,
                                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                                      maxLines: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),

                  const SizedBox(height: 16),

                  // Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_tips.length, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _currentTipIndex == index ? 24 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _currentTipIndex == index ? AppTheme.accentNeon : Colors.white24,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 40),

                  // ── ACTION BUTTON ──────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _selectedImage != null && !_isAnalyzing ? _onContinue : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentNeon,
                        foregroundColor: AppTheme.primaryDark,
                        disabledBackgroundColor: Colors.white.withValues(alpha: 0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "CONTINUE",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _SourceOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: gradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors.first.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(icon, color: AppTheme.primaryDark, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}


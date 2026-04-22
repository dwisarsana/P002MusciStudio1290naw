// lib/screens/production/custom_studio_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../models/music_studio_style.dart';
import '../../mock/mock_data.dart';
import 'generating_screen.dart';
import 'prompt_preview_screen.dart';
import '../../src/constant.dart';
import '../../services/music_studio_generation_service.dart';
import '../../theme/app_theme.dart';

class CustomStudioScreen extends StatefulWidget {
  final String imagePath;
  final MusicStudioStyle selectedStyle;

  const CustomStudioScreen({
    super.key,
    required this.imagePath,
    required this.selectedStyle,
  });

  @override
  State<CustomStudioScreen> createState() => _CustomStudioScreenState();
}

class _CustomStudioScreenState extends State<CustomStudioScreen>
    with TickerProviderStateMixin {
  // ── Animation nodes ────────────────────────────────────────────────────────
  late final AnimationController _formAnim;

  // ── State variables ────────────────────────────────────────────────────────
  double _density = 0.5;
  double _neonIntensity = 0.3;
  double _amenitiesScale = 0.0;
  double _ambientIntensity = 0.7;
  double _tvScreenSize = 0.5;
  double _colorVibrancy = 0.6;
  double _brightness = 0.6;

  String _roomType = 'Vocal Booth';
  String _atmosphere = 'Cozy';
  String _timeOfDay = 'Golden Hour';
  int _selectedFloor = 0;
  int _selectedWallFinish = 0;
  int _selectedCeilingType = 0;
  int _selectedLighting = 0;
  int _selectedAmenityType = -1;

  // ── Feature toggles ────────────────────────────────────────────────────────
  final Set<String> _activeFeatures = {};

  late TabController _tabController;
  late TextEditingController _promptController;
  bool _isManualPrompt = false;

  // ── Static data ────────────────────────────────────────────────────────────
    static const _roomTypeData = [
    {'name': 'Vocal Booth', 'icon': '🎤', 'color': Color(0xFF5C6BC0), 'desc': 'Isolated vocals'},
    {'name': 'Beat Making', 'icon': '🎹', 'color': Color(0xFFE91E63), 'desc': 'Electronic production'},
    {'name': 'Live Room', 'icon': '🥁', 'color': Color(0xFFFF9800), 'desc': 'Full band recording'},
    {'name': 'Mastering', 'icon': '🎚️', 'color': Color(0xFFFF5722), 'desc': 'Critical listening'},
    {'name': 'Podcasting', 'icon': '🎙️', 'color': Color(0xFF9C27B0), 'desc': 'Broadcast ready'},
    {'name': 'DJ Booth', 'icon': '🎧', 'color': Color(0xFF795548), 'desc': 'Mixing & scratching'},
    {'name': 'Synth Lab', 'icon': '🎛️', 'color': Color(0xFF4CAF50), 'desc': 'Modular heaven'},
    {'name': 'Acoustic Lounge', 'icon': '🎸', 'color': Color(0xFF607D8B), 'desc': 'Warm & woody'},
  ];

    static const _atmosphereData = [
    {'name': 'Professional', 'icon': '🏢', 'color': Color(0xFFFF9800), 'desc': 'Clean & focused'},
    {'name': 'Cyberpunk', 'icon': '⚡', 'color': Color(0xFFE91E63), 'desc': 'Neon & futuristic'},
    {'name': 'Industrial', 'icon': '⚙️', 'color': Color(0xFF607D8B), 'desc': 'Raw & edgy'},
    {'name': 'Creative', 'icon': '🎨', 'color': Color(0xFFFFD700), 'desc': 'Inspiring & colorful'},
    {'name': 'Vintage', 'icon': '📼', 'color': Color(0xFF795548), 'desc': 'Warm analog vibes'},
    {'name': 'Cozy', 'icon': '🛋️', 'color': Color(0xFF4CAF50), 'desc': 'Relaxed workflow'},
  ];

  static const _timeData = [
    {'name': 'Dawn', 'icon': '🌅', 'color': Color(0xFFE1BEE7)},
    {'name': 'Morning', 'icon': '🌤️', 'color': Color(0xFFFFF176)},
    {'name': 'Golden Hour', 'icon': '🌇', 'color': Color(0xFFFFB74D)},
    {'name': 'Afternoon', 'icon': '☀️', 'color': Color(0xFFFF8A65)},
    {'name': 'Evening', 'icon': '🌆', 'color': Color(0xFF9FA8DA)},
    {'name': 'Night', 'icon': '🌃', 'color': Color(0xFF5C6BC0)},
  ];

    static const _wallFinishData = [
    {'name': 'Acoustic Foam', 'icon': '⬛'},
    {'name': 'Wood Diffusers', 'icon': '🪵'},
    {'name': 'Fabric Panels', 'icon': '🔲'},
    {'name': 'Exposed Brick', 'icon': '🧱'},
    {'name': 'Stone Wall', 'icon': '🪨'},
    {'name': 'Concrete', 'icon': '⬜'},
    {'name': 'Sound Blankets', 'icon': '🧶'},
    {'name': 'Gobo Panels', 'icon': '🚧'},
  ];

    static const _ceilingTypeData = [
    {'name': 'Cloud Panels', 'icon': '☁️', 'desc': 'Suspended acoustics'},
    {'name': 'Exposed Pipes', 'icon': '🔧', 'desc': 'Industrial look'},
    {'name': 'Drop Tiles', 'icon': '⏹️', 'desc': 'Acoustic tiles'},
    {'name': 'Wood Beams', 'icon': '🪵', 'desc': 'Warm diffusion'},
    {'name': 'Bass Traps', 'icon': '📐', 'desc': 'Corner treatment'},
    {'name': 'Smooth Drywall', 'icon': '⬛', 'desc': 'Clean & simple'},
  ];

  static const _sectionTabs = ['Vibe', 'Walls', 'Flooring', 'Lighting', 'Amenities'];

  @override
  void initState() {
    super.initState();
    _formAnim = AnimationController(vsync: this, duration: 600.ms);
    _tabController = TabController(length: _sectionTabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _promptController = TextEditingController();
    _updateAutoPrompt();
    _formAnim.forward();
  }

  void _updateAutoPrompt() {
    if (_isManualPrompt) return;
    final prompt = MusicStudioPromptBuilder.build(
      styleName: widget.selectedStyle.name,
      settings: _allSettings,
    );
    _promptController.text = prompt;
  }

  @override
  void dispose() {
    _formAnim.dispose();
    _tabController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _allSettings => {
        'roomType': _roomType,
        'season': _atmosphere,
        'timeOfDay': _timeOfDay,
        'density': _density,
        'flowers': _neonIntensity,
        'water': _amenitiesScale,
        'sunlight': _ambientIntensity,
        'treeSize': _tvScreenSize,
        'colorVibrancy': _colorVibrancy,
        'brightness': _brightness,
        'pathway': _selectedFloor,
        'wallFinish': _selectedWallFinish,
        'ceilingType': _selectedCeilingType,
        'lighting': _selectedLighting,
        'waterFeature': _selectedAmenityType,
        'activeFeatures': _activeFeatures.toList(),
      };

  void _resetAll() {
    HapticFeedback.mediumImpact();
    setState(() {
      _density = 0.5;
      _neonIntensity = 0.3;
      _amenitiesScale = 0.0;
      _ambientIntensity = 0.7;
      _tvScreenSize = 0.5;
      _colorVibrancy = 0.6;
      _brightness = 0.6;
      _roomType = 'Vocal Booth';
      _atmosphere = 'Cozy';
      _timeOfDay = 'Golden Hour';
      _selectedFloor = 0;
      _selectedWallFinish = 0;
      _selectedCeilingType = 0;
      _selectedLighting = 0;
      _selectedAmenityType = -1;
      _activeFeatures.clear();
      _isManualPrompt = false;
      _updateAutoPrompt();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: _styleImage(widget.selectedStyle.imagePath)),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.6),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                  stops: const [0, 0.25, 0.5, 0.75],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildStyleChip(),
                const Spacer(),
                _buildControlPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customize',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  widget.selectedStyle.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _resetAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Reset',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.3);
  }

  Widget _buildStyleChip() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded,
              color: AppTheme.sunGlow.withValues(alpha: 0.8), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$_roomType · $_atmosphere · $_timeOfDay',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  // ── Control panel ──────────────────────────────────────────────────────────
  Widget _buildControlPanel() {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.58,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E).withValues(alpha: 0.97),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(
            height: 44,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: AppTheme.accentNeon,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white38,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.3),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              tabs: _sectionTabs.map((t) => Tab(text: t)).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVibeTab(),
                _buildWallsTab(),
                _buildFlooringTab(),
                _buildLightingTab(),
                _buildAmenitiesTab(),
              ],
            ),
          ),
          _buildGenerateButton(),
        ],
      ),
    ).animate(controller: _formAnim).slideY(begin: 0.3, curve: Curves.easeOutQuint);
  }

  Widget _buildGenerateButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: () async {
            HapticFeedback.mediumImpact();
            final canProceed = await PremiumGate.checkGate(context);
            if (!canProceed) return;
            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PromptPreviewScreen(
                  imagePath: widget.imagePath,
                  style: widget.selectedStyle,
                  settings: _allSettings,
                  initialPrompt: _promptController.text,
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentNeon,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            elevation: 6,
            shadowColor: AppTheme.accentNeon.withValues(alpha: 0.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryDark, size: 20),
              SizedBox(width: 10),
              Text(
                'REVIEW & GENERATE',
                style: TextStyle(
                  color: AppTheme.primaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── TAB 1: Vibe ────────────────────────────────────────────────────────────
  Widget _buildVibeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(label: 'Room Purpose', icon: Icons.home_work_outlined),
          const SizedBox(height: 10),
          SizedBox(
            height: 112,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _roomTypeData.length,
              itemBuilder: (_, i) {
                final d = _roomTypeData[i];
                final isSelected = _roomType == d['name'];
                return _buildVibeCard(
                  icon: d['icon'] as String,
                  name: d['name'] as String,
                  desc: d['desc'] as String,
                  color: d['color'] as Color,
                  isSelected: isSelected,
                  onTap: () => setState(() {
                    _roomType = d['name'] as String;
                    _updateAutoPrompt();
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(label: 'Atmosphere', icon: Icons.auto_awesome_outlined),
          const SizedBox(height: 10),
          SizedBox(
            height: 112,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _atmosphereData.length,
              itemBuilder: (_, i) {
                final d = _atmosphereData[i];
                final isSelected = _atmosphere == d['name'];
                return _buildVibeCard(
                  icon: d['icon'] as String,
                  name: d['name'] as String,
                  desc: d['desc'] as String,
                  color: d['color'] as Color,
                  isSelected: isSelected,
                  onTap: () => setState(() {
                    _atmosphere = d['name'] as String;
                    _updateAutoPrompt();
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(label: 'Lighting Mood', icon: Icons.wb_twilight_outlined),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _timeData.length,
              itemBuilder: (_, i) {
                final t = _timeData[i];
                final isSelected = _timeOfDay == t['name'];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _timeOfDay = t['name'] as String;
                      _updateAutoPrompt();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (t['color'] as Color).withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? (t['color'] as Color).withValues(alpha: 0.6)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t['icon'] as String, style: const TextStyle(fontSize: 15)),
                        const SizedBox(width: 8),
                        Text(
                          t['name'] as String,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── TAB 2: Walls ───────────────────────────────────────────────────────────
  Widget _buildWallsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(label: 'Wall Finish', icon: Icons.format_paint_outlined),
          const SizedBox(height: 10),
          SizedBox(
            height: 98,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _wallFinishData.length,
              itemBuilder: (_, i) {
                final opt = _wallFinishData[i];
                final isSelected = _selectedWallFinish == i;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedWallFinish = i;
                      _updateAutoPrompt();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 82,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accentNeon.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.accentNeon.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(opt['icon'] as String, style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 6),
                        Text(
                          opt['name'] as String,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white54,
                            fontSize: 9,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'Ceiling Style', icon: Icons.roofing_outlined),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_ceilingTypeData.length, (i) {
              final opt = _ceilingTypeData[i];
              final isSelected = _selectedCeilingType == i;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedCeilingType = i;
                    _updateAutoPrompt();
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.secondaryNeon.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.secondaryNeon.withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.08),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(opt['icon'] as String, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (opt['name'] as String).replaceAll('\n', ' '),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          Text(
                            opt['desc'] as String,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          _SliderRow(
            label: 'Furniture Density',
            value: _density,
            icon: Icons.chair_alt_outlined,
            activeColor: AppTheme.accentNeon,
            onChanged: (v) => setState(() {
              _density = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'Minimal',
            rightLabel: 'Dense',
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'TV / Screen Size',
            value: _tvScreenSize,
            icon: Icons.tv_outlined,
            activeColor: const Color(0xFF66BB6A),
            onChanged: (v) => setState(() {
              _tvScreenSize = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'Small',
            rightLabel: 'Huge',
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Neon Intensity',
            value: _neonIntensity,
            icon: Icons.bolt_outlined,
            activeColor: AppTheme.secondaryNeon,
            onChanged: (v) => setState(() {
              _neonIntensity = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'Subtle',
            rightLabel: 'Intense',
          ),
        ],
      ),
    );
  }

  // ── TAB 3: Flooring ────────────────────────────────────────────────────────
  Widget _buildFlooringTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(label: 'Floor Material', icon: Icons.grid_4x4_outlined),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: MockData.acousticTreatmentOptions.length,
              itemBuilder: (_, i) {
                final opt = MockData.acousticTreatmentOptions[i];
                final isSelected = _selectedFloor == i;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedFloor = i;
                      _updateAutoPrompt();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 100,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accentNeon.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.accentNeon.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(opt['icon'] as String, style: const TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(
                          opt['name'] as String,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          _SectionLabel(label: 'Color Control', icon: Icons.palette_outlined),
          const SizedBox(height: 16),
          _SliderRow(
            label: 'Color Vibrancy',
            value: _colorVibrancy,
            icon: Icons.brush_outlined,
            activeColor: AppTheme.secondaryNeon,
            onChanged: (v) => setState(() {
              _colorVibrancy = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'Muted',
            rightLabel: 'Vibrant',
          ),
          const SizedBox(height: 8),
          _SliderRow(
            label: 'Ambient Intensity',
            value: _ambientIntensity,
            icon: Icons.light_mode_outlined,
            activeColor: AppTheme.sunGlow,
            onChanged: (v) => setState(() {
              _ambientIntensity = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'Mood',
            rightLabel: 'Bright',
          ),
        ],
      ),
    );
  }

  // ── TAB 4: Lighting ────────────────────────────────────────────────────────
  Widget _buildLightingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(label: 'Lighting Style', icon: Icons.lightbulb_outline_rounded),
          const SizedBox(height: 10),
          SizedBox(
            height: 118,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: MockData.lightingOptions.length,
              itemBuilder: (_, i) {
                final opt = MockData.lightingOptions[i];
                final isSelected = _selectedLighting == i;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedLighting = i;
                      _updateAutoPrompt();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 96,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.sunGlow.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.sunGlow.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(opt['icon'] as String, style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Flexible(
                          child: Text(
                            opt['name'] as String,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white54,
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          opt['temp'] as String,
                          style: TextStyle(
                            color: isSelected ? AppTheme.sunGlow : Colors.white30,
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          _SliderRow(
            label: 'Brightness',
            value: _brightness,
            icon: Icons.wb_sunny_outlined,
            activeColor: AppTheme.sunGlow,
            onChanged: (v) => setState(() {
              _brightness = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'Dim',
            rightLabel: 'Brilliant',
          ),
          const SizedBox(height: 24),
          _SectionLabel(label: 'Lighting Accents', icon: Icons.auto_awesome_mosaic_outlined),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              '🌃 City View',
              '🕯️ Candle Light',
              '🌈 RGB Stripes',
              '✨ Star Ceiling',
              '🔥 Fireplace Glow',
              '🔆 Spotlights',
            ].map((feat) {
              final isOn = _activeFeatures.contains(feat);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (isOn) {
                      _activeFeatures.remove(feat);
                    } else {
                      _activeFeatures.add(feat);
                    }
                    _updateAutoPrompt();
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                    color: isOn
                        ? AppTheme.sunGlow.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOn
                          ? AppTheme.sunGlow.withValues(alpha: 0.45)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    feat,
                    style: TextStyle(
                      color: isOn ? Colors.white : Colors.white54,
                      fontSize: 12,
                      fontWeight: isOn ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── TAB 5: Amenities ───────────────────────────────────────────────────────
  Widget _buildAmenitiesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SliderRow(
            label: 'Amenities Level',
            value: _amenitiesScale,
            icon: Icons.kitchen_outlined,
            activeColor: AppTheme.skyBlue,
            onChanged: (v) => setState(() {
              _amenitiesScale = v;
              _updateAutoPrompt();
            }),
            leftLabel: 'None',
            rightLabel: 'Fully Loaded',
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'Bar & Drinks', icon: Icons.local_bar_outlined),
          const SizedBox(height: 10),
          SizedBox(
            height: 102,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: MockData.studioGearOptions.length,
              itemBuilder: (_, i) {
                final opt = MockData.studioGearOptions[i];
                final isSelected = _selectedAmenityType == i;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedAmenityType = isSelected ? -1 : i;
                      if (!isSelected && _amenitiesScale < 0.2) {
                        _amenitiesScale = 0.4;
                      }
                      _updateAutoPrompt();
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 86,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.skyBlue.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.skyBlue.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(opt['icon'] as String, style: const TextStyle(fontSize: 26)),
                        const SizedBox(height: 6),
                        Text(
                          opt['name'] as String,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white54,
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'Studio Gear', icon: Icons.storage_outlined),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              '🗄️ Rack Gear',
              '🔌 Patch Bays',
              '🎸 Guitar Stands',
              '🎹 Keyboard Stands',
              '🎤 Mic Stands',
              '📻 Outboard Gear',
            ].map((feat) {
              final isOn = _activeFeatures.contains(feat);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (isOn) {
                      _activeFeatures.remove(feat);
                    } else {
                      _activeFeatures.add(feat);
                    }
                    _updateAutoPrompt();
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                    color: isOn
                        ? AppTheme.skyBlue.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOn
                          ? AppTheme.skyBlue.withValues(alpha: 0.45)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    feat,
                    style: TextStyle(
                      color: isOn ? Colors.white : Colors.white54,
                      fontSize: 12,
                      fontWeight: isOn ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'Studio Vibe', icon: Icons.design_services_outlined),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              '🪴 Studio Plants',
              '📀 Platinum Records',
              '🛋️ Producer Couch',
              '🌋 Lava Lamp',
              '💡 LED Strips',
              '🎧 Headphone Mount',
            ].map((feat) {
              final isOn = _activeFeatures.contains(feat);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (isOn) {
                      _activeFeatures.remove(feat);
                    } else {
                      _activeFeatures.add(feat);
                    }
                    _updateAutoPrompt();
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                    color: isOn
                        ? AppTheme.secondaryNeon.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOn
                          ? AppTheme.secondaryNeon.withValues(alpha: 0.45)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    feat,
                    style: TextStyle(
                      color: isOn ? Colors.white : Colors.white54,
                      fontSize: 12,
                      fontWeight: isOn ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── Shared vibe card widget ────────────────────────────────────────────────
  Widget _buildVibeCard({
    required String icon,
    required String name,
    required String desc,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 120,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.08),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 20)),
                if (isSelected) ...[
                  const Spacer(),
                  Icon(Icons.check_circle_rounded, color: color, size: 15),
                ],
              ],
            ),
            const Spacer(),
            Text(
              name,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              desc,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 9),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable label widget ──────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SectionLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 15),
        const SizedBox(width: 7),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

// ── Reusable slider widget ─────────────────────────────────────────────────
class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color activeColor;
  final ValueChanged<double> onChanged;
  final String leftLabel;
  final String rightLabel;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.activeColor,
    required this.onChanged,
    this.leftLabel = '',
    this.rightLabel = '',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: activeColor, size: 15),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${(value * 100).toInt()}%',
                style: TextStyle(
                  color: activeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: activeColor,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.08),
            thumbColor: Colors.white,
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7, elevation: 4),
            overlayColor: activeColor.withValues(alpha: 0.15),
          ),
          child: Slider(value: value, onChanged: onChanged),
        ),
        if (leftLabel.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(leftLabel,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 10)),
                Text(rightLabel,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 10)),
              ],
            ),
          ),
      ],
    );
  }
}

Widget _styleImage(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.startsWith('http')) return Image.network(path, fit: fit);
  return Image.asset(path, fit: fit);
}

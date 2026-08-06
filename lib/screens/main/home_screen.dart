import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_container.dart';
import '../../mock/mock_data.dart';
import '../../models/music_studio_model.dart';
import '../../services/storage_service.dart';
import '../account/history_screen.dart';
import '../account/settings_screen.dart';
import '../production/upload_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _buildHistoryImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover, errorBuilder: (ctx, err, st) => _errorImg());
    }
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(file, fit: BoxFit.cover, errorBuilder: (ctx, err, st) => _errorImg());
    }
    return _errorImg();
  }

  Widget _errorImg() => Container(
        color: AppTheme.charcoal.withValues(alpha: 0.1),
        child: const Icon(Icons.broken_image_rounded, color: AppTheme.slate, size: 24),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: Stack(
        children: [
          // Background Gradient base
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A1A1A),
                    Color(0xFF0D1117),
                  ],
                ),
              ),
            ),
          ),

          // Decorative Neon Glow
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentNeon.withValues(alpha: 0.05),
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(duration: 3.seconds, begin: 0.02, end: 0.08),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── MODERN IMMERSIVE HEADER ────────────────────────────────────
              SliverAppBar(
                expandedHeight: 340,
                collapsedHeight: 80,
                pinned: true,
                stretch: true,
                backgroundColor: AppTheme.primaryDark,
                elevation: 0,
                leadingWidth: 0,
                leading: const SizedBox(),
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        "assets/images/hero_main.jpeg",
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Image.network(
                          "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?q=80&w=2000&auto=format&fit=crop",
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.3),
                              AppTheme.primaryDark.withValues(alpha: 0.8),
                              AppTheme.primaryDark,
                            ],
                            stops: const [0, 0.7, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: 24,
                        right: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Music Studio AI",
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 42,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1.5,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Revolutionizing interior design\nwith the power of AI.",
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                ),
                actions: [
                  _HeaderIconAction(
                    icon: Icons.history,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIconAction(
                    icon: Icons.settings_outlined,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  ),
                  const SizedBox(width: 16),
                ],
              ),

              // ── MAIN ACTION CARD (MODERN GLASS) ────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(24),
                    color: Colors.white10,
                    opacity: 0.05,
                    blur: 20,
                    borderRadius: BorderRadius.circular(32),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Ready to Start?",
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Snap, Style, and Transform",
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.white60,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: AppTheme.accentNeon.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.accentNeon),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadScreen())),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentNeon,
                            foregroundColor: AppTheme.primaryDark,
                            minimumSize: const Size(double.infinity, 60),
                            elevation: 20,
                            shadowColor: AppTheme.accentNeon.withValues(alpha: 0.3),
                          ),
                          child: const Text("GENERATE MAGIC", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
                        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds, color: Colors.white24),
                      ],
                    ),
                  ),
                ),
              ),

              // ── RECENT VISIONS ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Your Portfolio",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                        child: const Text("SEE ALL", style: TextStyle(color: AppTheme.accentNeon, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: FutureBuilder<List<MusicStudioModel>>(
                  future: context.read<StorageService>().loadMusicStudios(),
                  builder: (context, snapshot) {
                    final musicStudios = snapshot.data ?? [];
                    if (musicStudios.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text("Start your first project to see it here.", style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
                      );
                    }
                    
                    return SizedBox(
                      height: 240,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        physics: const BouncingScrollPhysics(),
                        itemCount: musicStudios.length > 5 ? 5 : musicStudios.length,
                        itemBuilder: (context, index) {
                          final musicStudio = musicStudios[index];
                          return _GlassProjectCard(
                            musicStudio: musicStudio,
                            imageBuilder: _buildHistoryImage,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                          ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.2);
                        },
                      ),
                    );
                  },
                ),
              ),

              // ── EXPLORE STYLES ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Curated Themes",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Professional architectural styles for your music studio",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final style = MockData.styles[index];
                      return _FuturisticStyleCard(
                        name: style.name,
                        image: style.imagePath,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadScreen())),
                      ).animate().fadeIn(delay: (index * 100).ms).scale(begin: const Offset(0.9, 0.9));
                    },
                    childCount: MockData.styles.length > 4 ? 4 : MockData.styles.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderIconAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      onPressed: onTap,
    );
  }
}

class _GlassProjectCard extends StatelessWidget {
  final MusicStudioModel musicStudio;
  final Widget Function(String) imageBuilder;
  final VoidCallback onTap;

  const _GlassProjectCard({required this.musicStudio, required this.imageBuilder, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 190,
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 15,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            fit: StackFit.expand,
            children: [
              imageBuilder(musicStudio.resultImagePath),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.9)],
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentNeon,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        musicStudio.styleName.toUpperCase(),
                        style: const TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.w900, fontSize: 9),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Transformation",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuturisticStyleCard extends StatelessWidget {
  final String name;
  final String image;
  final VoidCallback onTap;

  const _FuturisticStyleCard({required this.name, required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.9)],
              ),
            ),
            padding: const EdgeInsets.all(20),
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Architecture",
                  style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

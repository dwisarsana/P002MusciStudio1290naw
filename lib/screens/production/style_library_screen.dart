// lib/screens/create/style_library_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../mock/mock_data.dart';
import '../../models/music_studio_style.dart';
import 'custom_studio_screen.dart';

class StyleLibraryScreen extends StatefulWidget {
  final String imagePath;
  const StyleLibraryScreen({super.key, required this.imagePath});

  @override
  State<StyleLibraryScreen> createState() => _StyleLibraryScreenState();
}

class _StyleLibraryScreenState extends State<StyleLibraryScreen>
    with TickerProviderStateMixin {
  int _selectedCategoryIndex = 0;
  String _sortBy = 'Popular';
  final Set<String> _favoriteStyles = {};
  bool _isGridView = true;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'All', 'icon': Icons.apps_rounded, 'emoji': '🌍'},
    {'name': 'Futuristic', 'icon': Icons.memory_rounded, 'emoji': '🚀'},
    {'name': 'Entertainment', 'icon': Icons.movie_rounded, 'emoji': '🍿'},
    {'name': 'Active', 'icon': Icons.fitness_center_rounded, 'emoji': '💪'},
    {'name': 'Modern', 'icon': Icons.architecture_rounded, 'emoji': '🏙️'},
    {'name': 'Classic', 'icon': Icons.account_balance_rounded, 'emoji': '🏛️'},
    {'name': 'Workspace', 'icon': Icons.work_rounded, 'emoji': '💻'},
    {'name': 'Relaxation', 'icon': Icons.spa_rounded, 'emoji': '🧘'},
  ];

  List<MusicStudioStyle> get _filteredStyles {
    final category = _categories[_selectedCategoryIndex]['name'] as String;
    var styles = category == 'All'
        ? MockData.styles
        : MockData.styles
            .where((s) => s.category == category)
            .toList();

    if (_sortBy == 'Popular') {
      styles = List.from(styles)
        ..sort((a, b) => b.popularity.compareTo(a.popularity));
    } else if (_sortBy == 'A-Z') {
      styles = List.from(styles)..sort((a, b) => a.name.compareTo(b.name));
    }

    return styles;
  }

  void _showStyleDetail(MusicStudioStyle style) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _StyleDetailSheet(
        style: style,
        isFavorite: _favoriteStyles.contains(style.id),
        onFavorite: () {
          setState(() {
            if (_favoriteStyles.contains(style.id)) {
              _favoriteStyles.remove(style.id);
            } else {
              _favoriteStyles.add(style.id);
            }
          });
        },
        onSelect: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, animation, _) => CustomStudioScreen(
                imagePath: widget.imagePath,
                selectedStyle: style,
              ),
              transitionsBuilder: (_, animation, _, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── PREMIUM APP BAR ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              _AppBarAction(
                icon: _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                onTap: () => setState(() => _isGridView = !_isGridView),
              ),
              const SizedBox(width: 8),
              _AppBarAction(
                icon: Icons.sort_rounded,
                onTap: () {}, // Could implement sort menu
              ),
              const SizedBox(width: 16),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    "assets/images/hero_main.jpeg",
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.1),
                          AppTheme.primaryDark.withValues(alpha: 0.8),
                          AppTheme.primaryDark,
                        ],
                        stops: const [0, 0.7, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Style Library",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    "${_filteredStyles.length} DESIGN THEMES",
                    style: TextStyle(
                      color: AppTheme.accentNeon.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              titlePadding: const EdgeInsets.only(left: 24, bottom: 24),
            ),
          ),

          // ── CATEGORIES (GLASS PILLS) ────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedCategoryIndex == index;
                  final cat = _categories[index];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedCategoryIndex = index);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.accentNeon : Colors.white10,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppTheme.accentNeon.withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                )
                              ]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        children: [
                          Text(cat['emoji'] as String, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text(
                            cat['name'] as String,
                            style: TextStyle(
                              color: isSelected ? AppTheme.primaryDark : Colors.white70,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 0.5,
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

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // ── GRID / LIST ──────────────────────────────────────────────────
          _isGridView ? _buildGrid() : _buildList(),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final styles = _filteredStyles;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final style = styles[index];
            return _StyleGridCard(
              style: style,
              isFavorite: _favoriteStyles.contains(style.id),
              onTap: () => _showStyleDetail(style),
              onFavorite: () {
                HapticFeedback.lightImpact();
                setState(() {
                  if (_favoriteStyles.contains(style.id)) {
                    _favoriteStyles.remove(style.id);
                  } else {
                    _favoriteStyles.add(style.id);
                  }
                });
              },
              index: index,
            );
          },
          childCount: styles.length,
        ),
      ),
    );
  }

  Widget _buildList() {
    final styles = _filteredStyles;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final style = styles[index];
            return _StyleListCard(
              style: style,
              isFavorite: _favoriteStyles.contains(style.id),
              onTap: () => _showStyleDetail(style),
              onFavorite: () {
                HapticFeedback.lightImpact();
                setState(() {
                  if (_favoriteStyles.contains(style.id)) {
                    _favoriteStyles.remove(style.id);
                  } else {
                    _favoriteStyles.add(style.id);
                  }
                });
              },
              index: index,
            );
          },
          childCount: styles.length,
        ),
      ),
    );
  }
}

class _AppBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _AppBarAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _StyleGridCard extends StatelessWidget {
  final MusicStudioStyle style;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final int index;

  const _StyleGridCard({
    required this.style,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: 'style_${style.id}',
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _styleImage(style.imagePath),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.95),
                      ],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: onFavorite,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isFavorite ? Colors.redAccent : Colors.white70,
                        size: 16,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        style.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          height: 1.1,
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: AppTheme.sunGlow, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            style.popularity.toStringAsFixed(1),
                            style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          Text(
                            style.difficulty.toUpperCase(),
                            style: const TextStyle(
                              color: AppTheme.accentNeon,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
    .animate()
    .fadeIn(delay: (index * 50).ms)
    .scale(begin: const Offset(0.95, 0.95), duration: 400.ms, curve: Curves.easeOutCubic);
  }
}

class _StyleListCard extends StatelessWidget {
  final MusicStudioStyle style;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final int index;

  const _StyleListCard({
    required this.style,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _styleImage(style.imagePath, width: 80, height: 80),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.name,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    style.description,
                    style: const TextStyle(fontSize: 12, color: Colors.white54, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.sunGlow, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        style.popularity.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70),
                      ),
                      const Spacer(),
                      Text(
                        style.difficulty.toUpperCase(),
                        style: const TextStyle(color: AppTheme.accentNeon, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
    .animate()
    .fadeIn(delay: (index * 50).ms)
    .slideX(begin: 0.05);
  }
}

class _StyleDetailSheet extends StatelessWidget {
  final MusicStudioStyle style;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onSelect;

  const _StyleDetailSheet({
    required this.style,
    required this.isFavorite,
    required this.onFavorite,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.primaryDark,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(top: 12, bottom: 20),
                    decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Container(
                  height: 300,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _styleImage(style.imagePath),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Row(
                            children: [
                              _CircleAction(
                                icon: isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color:
                                    isFavorite ? Colors.redAccent : Colors.white,
                                onTap: onFavorite,
                              ),
                              const SizedBox(width: 8),
                              _CircleAction(
                                  icon: Icons.share_rounded, onTap: () {}),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              style.name,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.accentNeon.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppTheme.accentNeon
                                      .withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              style.category.toUpperCase(),
                              style: const TextStyle(
                                color: AppTheme.accentNeon,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (style.moodDescription.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          style.moodDescription,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppTheme.accentNeon.withValues(alpha: 0.8),
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        style.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _StatChip(
                            icon: Icons.schedule_rounded,
                            label: style.estimatedTime,
                          ),
                          const SizedBox(width: 10),
                          _StatChip(
                            icon: Icons.trending_up_rounded,
                            label: style.difficulty,
                            color: style.difficulty == 'Easy'
                                ? AppTheme.accentNeon
                                : style.difficulty == 'Medium'
                                    ? AppTheme.sunGlow
                                    : AppTheme.secondaryNeon,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "KEY FEATURES",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...style.keyFeatures.map((feature) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentNeon.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: AppTheme.accentNeon,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  feature,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: onSelect,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentNeon,
                            foregroundColor: AppTheme.primaryDark,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 4,
                            shadowColor:
                                AppTheme.accentNeon.withValues(alpha: 0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.auto_awesome_rounded, size: 20),
                              SizedBox(width: 10),
                              Text(
                                "APPLY THIS STYLE",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleAction({
    required this.icon,
    this.color = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    this.color = Colors.white54,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _styleImage(String path,
    {double? width, double? height, BoxFit fit = BoxFit.cover}) {
  if (path.startsWith('http')) {
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(color: Colors.white10),
    );
  }
  return Image.asset(
    path,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => Container(color: Colors.white10),
  );
}
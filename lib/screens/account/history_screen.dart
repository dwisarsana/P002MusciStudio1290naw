// lib/screens/account/history_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../models/music_studio_model.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────
// Sort options
// ─────────────────────────────────────────────────────────
enum _SortOption { newest, oldest, styleName }

extension _SortOptionLabel on _SortOption {
  String get label {
    switch (this) {
      case _SortOption.newest:
        return 'Newest First';
      case _SortOption.oldest:
        return 'Oldest First';
      case _SortOption.styleName:
        return 'Style Name';
    }
  }

  IconData get icon {
    switch (this) {
      case _SortOption.newest:
        return Icons.arrow_downward_rounded;
      case _SortOption.oldest:
        return Icons.arrow_upward_rounded;
      case _SortOption.styleName:
        return Icons.sort_by_alpha_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────
// Main History Screen
// ─────────────────────────────────────────────────────────
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<MusicStudioModel>> _musicStudiosFuture;
  _SortOption _sortOption = _SortOption.newest;
  bool _isSelecting = false;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _musicStudiosFuture = context.read<StorageService>().loadMusicStudios();
  }

  void _reload() {
    setState(() {
      _isSelecting = false;
      _selectedIds.clear();
      _loadData();
    });
  }

  List<MusicStudioModel> _sort(List<MusicStudioModel> list) {
    final sorted = [...list];
    switch (_sortOption) {
      case _SortOption.newest:
        sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      case _SortOption.oldest:
        sorted.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      case _SortOption.styleName:
        sorted.sort((a, b) => a.styleName.compareTo(b.styleName));
    }
    return sorted;
  }

  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _imgError(),
      );
    }
    final f = File(path);
    if (f.existsSync()) {
      return Image.file(f, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => _imgError());
    }
    return _imgError();
  }

  Widget _imgError() => Container(
        color: AppTheme.primaryDark.withValues(alpha: 0.3),
        child: const Center(
          child: Icon(Icons.broken_image_rounded, color: Colors.white30, size: 32),
        ),
      );

  // ── Delete selected ──────────────────────────────────────
  Future<void> _deleteSelected(List<MusicStudioModel> all) async {
    final confirm = await _showDeleteDialog(
        context, '${_selectedIds.length} item(s)');
    if (!confirm) return;

    if (!mounted) return;
    final storage = context.read<StorageService>();
    final remaining = all.where((g) => !_selectedIds.contains(g.id)).toList();
    await storage.saveMusicStudios(remaining);
    _reload();
  }

  Future<bool> _showDeleteDialog(BuildContext ctx, String label) async {
    return await showDialog<bool>(
          context: ctx,
          builder: (_) => AlertDialog(
            backgroundColor: AppTheme.primaryDark,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Delete MusicStudio?',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            content: Text(
              'Remove $label from your history? This cannot be undone.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete',
                    style: TextStyle(
                        color: Colors.redAccent, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ) ??
        false;
  }

  // ── Sort menu ────────────────────────────────────────────
  void _showSortMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryDark,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                  color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
            const Text('Sort By',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18)),
            const SizedBox(height: 16),
            ..._SortOption.values.map((opt) {
              final selected = _sortOption == opt;
              return GestureDetector(
                onTap: () {
                  setState(() => _sortOption = opt);
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.accentNeon.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? AppTheme.accentNeon.withValues(alpha: 0.5)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(opt.icon,
                          color: selected ? AppTheme.accentNeon : Colors.white54,
                          size: 20),
                      const SizedBox(width: 12),
                      Text(opt.label,
                          style: TextStyle(
                            color: selected ? AppTheme.accentNeon : Colors.white70,
                            fontWeight: selected
                                ? FontWeight.w900
                                : FontWeight.w400,
                            fontSize: 15,
                          )),
                      const Spacer(),
                      if (selected)
                        const Icon(Icons.check_rounded,
                            color: AppTheme.accentNeon, size: 18),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: FutureBuilder<List<MusicStudioModel>>(
          future: _musicStudiosFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentNeon),
                ),
              );
            }

            final all = _sort(snapshot.data ?? []);

            return RefreshIndicator(
              onRefresh: () async {
                _reload();
              },
              color: AppTheme.accentNeon,
              backgroundColor: AppTheme.primaryDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ─────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded,
                                color: Colors.white, size: 18),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TRANSFORMATIONS',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: AppTheme.accentNeon,
                                      letterSpacing: 2,
                                      fontSize: 12)),
                              Text(
                                '${all.length} transformation${all.length == 1 ? '' : 's'}',
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        // Home button
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.home_rounded,
                                color: Colors.white, size: 20),
                          ),
                          onPressed: () => Navigator.of(context)
                              .popUntil((route) => route.isFirst),
                        ),
                        const SizedBox(width: 8),
                        // Sort button
                        _HeaderIconBtn(
                          icon: Icons.sort_rounded,
                          onTap: _showSortMenu,
                          badge: _sortOption != _SortOption.newest
                              ? AppTheme.sunGlow
                              : null,
                        ),
                        const SizedBox(width: 8),
                        // Select / cancel
                        _HeaderIconBtn(
                          icon: _isSelecting
                              ? Icons.close_rounded
                              : Icons.checklist_rounded,
                          onTap: () => setState(() {
                            _isSelecting = !_isSelecting;
                            _selectedIds.clear();
                          }),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: -0.2),

                  // ── Selection toolbar ───────────────────────────────
                  if (_isSelecting && _selectedIds.isNotEmpty)
                    _SelectionBar(
                      count: _selectedIds.length,
                      onDelete: () => _deleteSelected(all),
                      onSelectAll: () => setState(() {
                        if (_selectedIds.length == all.length) {
                          _selectedIds.clear();
                        } else {
                          _selectedIds.addAll(all.map((g) => g.id));
                        }
                      }),
                      allSelected: _selectedIds.length == all.length,
                    ),

                  // ── Empty state ─────────────────────────────────────
                  if (all.isEmpty)
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          height: MediaQuery.of(context).size.height * 0.6,
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.accentNeon
                                      .withValues(alpha: 0.08),
                                ),
                                child: const Icon(Icons.eco_rounded,
                                    size: 52, color: AppTheme.accentNeon),
                              ),
                              const SizedBox(height: 20),
                              Text('No music studios yet',
                                  style:
                                      Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                              const SizedBox(height: 8),
                              Text(
                                'Start creating your first music studio transformation!',
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    // ── List ──────────────────────────────────────────
                    Expanded(
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                        itemCount: all.length,
                        itemBuilder: (context, index) {
                          final musicStudio = all[index];
                          final selected = _selectedIds.contains(musicStudio.id);

                          return _HistoryCard(
                            musicStudio: musicStudio,
                            buildImage: _buildImage,
                            isSelecting: _isSelecting,
                            isSelected: selected,
                            onTap: () {
                              if (_isSelecting) {
                                setState(() {
                                  if (selected) {
                                    _selectedIds.remove(musicStudio.id);
                                  } else {
                                    _selectedIds.add(musicStudio.id);
                                  }
                                });
                              } else {
                                _openDetail(context, musicStudio, all);
                              }
                            },
                            onLongPress: () {
                              HapticFeedback.mediumImpact();
                              if (!_isSelecting) {
                                setState(() {
                                  _isSelecting = true;
                                  _selectedIds.add(musicStudio.id);
                                });
                              }
                            },
                          )
                              .animate()
                              .fadeIn(delay: (index * 60).ms)
                              .slideY(begin: 0.1, end: 0);
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openDetail(BuildContext ctx, MusicStudioModel musicStudio, List<MusicStudioModel> all) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HistoryDetailSheet(
        musicStudio: musicStudio,
        buildImage: _buildImage,
        onDelete: () async {
          Navigator.pop(ctx);
          final confirm = await _showDeleteDialog(ctx, 'this music studio');
          if (!confirm) return;
          if (!mounted) return;
          final storage = context.read<StorageService>();
          final remaining = all.where((g) => g.id != musicStudio.id).toList();
          await storage.saveMusicStudios(remaining);
          _reload();
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// History Card
// ─────────────────────────────────────────────────────────
class _HistoryCard extends StatelessWidget {
  final MusicStudioModel musicStudio;
  final Widget Function(String) buildImage;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _HistoryCard({
    required this.musicStudio,
    required this.buildImage,
    required this.isSelecting,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: isSelected
              ? Border.all(color: AppTheme.accentNeon, width: 2.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              buildImage(musicStudio.resultImagePath),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.9),
                        Colors.black.withValues(alpha: 0.2),
                        Colors.transparent,
                      ],
                      stops: const [0, 0.4, 0.7],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            musicStudio.styleName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDate(musicStudio.timestamp),
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (musicStudio.isFavorite)
                      const Icon(Icons.favorite_rounded,
                          color: Colors.redAccent, size: 20),
                  ],
                ),
              ),
              if (isSelecting)
                Positioned(
                  top: 12,
                  right: 12,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accentNeon
                          : Colors.black.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppTheme.accentNeon : Colors.white54,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: AppTheme.primaryDark, size: 16)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

// ─────────────────────────────────────────────────────────
// History Detail Bottom Sheet
// ─────────────────────────────────────────────────────────
class HistoryDetailSheet extends StatefulWidget {
  final MusicStudioModel musicStudio;
  final Widget Function(String) buildImage;
  final VoidCallback onDelete;

  const HistoryDetailSheet({
    super.key,
    required this.musicStudio,
    required this.buildImage,
    required this.onDelete,
  });

  @override
  State<HistoryDetailSheet> createState() => _HistoryDetailSheetState();
}

class _HistoryDetailSheetState extends State<HistoryDetailSheet> {
  double _sliderX = 0.5;

  @override
  Widget build(BuildContext context) {
    final g = widget.musicStudio;
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      height: screenH * 0.92,
      decoration: const BoxDecoration(
        color: AppTheme.primaryDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: GestureDetector(
              onPanUpdate: (d) {
                setState(() {
                  _sliderX += d.delta.dx / MediaQuery.of(context).size.width;
                  _sliderX = _sliderX.clamp(0.02, 0.98);
                });
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  widget.buildImage(g.originalImagePath),
                  ClipRect(
                    clipper: _RightClipper(_sliderX),
                    child: widget.buildImage(g.resultImagePath),
                  ),
                  Positioned(
                    left: MediaQuery.of(context).size.width * _sliderX - 20,
                    top: 0,
                    bottom: 0,
                    child: SizedBox(
                      width: 40,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(width: 2, color: AppTheme.accentNeon),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppTheme.accentNeon,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.compare_arrows_rounded,
                                size: 20, color: AppTheme.primaryDark),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.styleName,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(
                            "Transformation",
                            style: TextStyle(
                                color: AppTheme.accentNeon.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_rounded, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.fullscreen_rounded),
                        label: const Text("FULL VIEW"),
                        onPressed: () => _openFullscreen(context, g),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white10,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text("DELETE"),
                        onPressed: widget.onDelete,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                          foregroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openFullscreen(BuildContext ctx, MusicStudioModel g) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => _FullscreenView(
          musicStudio: g,
          buildImage: widget.buildImage,
        ),
      ),
    );
  }
}

class _RightClipper extends CustomClipper<Rect> {
  final double x;
  _RightClipper(this.x);
  @override
  Rect getClip(Size size) => Rect.fromLTRB(size.width * x, 0, size.width, size.height);
  @override
  bool shouldReclip(_RightClipper old) => old.x != x;
}

class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? badge;
  const _HeaderIconBtn({required this.icon, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          onPressed: onTap,
        ),
        if (badge != null)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle, border: Border.all(color: AppTheme.primaryDark, width: 2)),
            ),
          ),
      ],
    );
  }
}

class _SelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback onDelete;
  final VoidCallback onSelectAll;
  final bool allSelected;

  const _SelectionBar({required this.count, required this.onDelete, required this.onSelectAll, required this.allSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: AppTheme.accentNeon, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Text('$count selected', style: const TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.w900)),
          const Spacer(),
          TextButton(
            onPressed: onSelectAll,
            child: Text(allSelected ? 'DESELECT ALL' : 'SELECT ALL', style: const TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold, fontSize: 11)),
          ),
          IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_rounded, color: AppTheme.primaryDark)),
        ],
      ),
    ).animate().slideY(begin: 0.2);
  }
}

class _FullscreenView extends StatelessWidget {
  final MusicStudioModel musicStudio;
  final Widget Function(String) buildImage;
  const _FullscreenView({required this.musicStudio, required this.buildImage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            child: buildImage(musicStudio.resultImagePath),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
            ),
          ),
        ],
      ),
    );
  }
}

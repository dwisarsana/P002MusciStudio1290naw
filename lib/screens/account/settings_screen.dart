// lib/screens/account/settings_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/app_theme.dart';
import '../../src/constant.dart'
    show
        manageOrUpgrade,
        checkPremium,
        premiumListenable,
        tokenBalanceListenable,
        isDeveloperModeEnabled,
        setDeveloperMode,
        debugAddTokens,
        debugSetPremium,
        debugSetFreeUser,
        debugResetTokens,
        debugResetDailyUsage;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsOn = true;
  bool _highResExport = true;
  String _aiPrecision = 'High';

  // Developer mode (debug builds only)
  bool _devModeActive = false;

  @override
  void initState() {
    super.initState();
    _refreshPremium();
    if (kDebugMode) _loadDevMode();
  }

  Future<void> _refreshPremium() async {
    await checkPremium();
  }

  Future<void> _loadDevMode() async {
    final on = await isDeveloperModeEnabled();
    if (mounted) setState(() => _devModeActive = on);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // ── Header ──────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Studio Settings',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppTheme.accentNeon,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.home_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                ],
              ).animate().fadeIn(),
              const SizedBox(height: 20),

              // ── Account ─────────────────────────────────────────────────
              _sectionLabel('ACCOUNT'),
              const SizedBox(height: 12),
              ValueListenableBuilder<bool>(
                valueListenable: premiumListenable,
                builder: (context, isPremium, _) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      children: [
                        _buildSettingsRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Membership Status',
                          trailing: _memberBadge(isPremium),
                        ),
                        if (!isPremium) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: Colors.white10),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.stars_rounded,
                                  color: AppTheme.sunGlow, size: 20),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Unlock Unlimited Designs',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 14),
                                ),
                              ),
                              SizedBox(
                                height: 32,
                                child: ElevatedButton(
                                  onPressed: () =>
                                      manageOrUpgrade(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.accentNeon,
                                    foregroundColor: AppTheme.primaryDark,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                  ),
                                  child: const Text('UPGRADE',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900)),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (isPremium) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: Colors.white10),
                          ),
                          _buildSettingsRow(
                            icon: Icons.manage_accounts_outlined,
                            label: 'Manage Subscription',
                            onTap: () => manageOrUpgrade(context),
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: Colors.white10),
                        ),
                        ValueListenableBuilder<int>(
                          valueListenable: tokenBalanceListenable,
                          builder: (context, tokens, _) {
                            return _buildSettingsRow(
                              icon: Icons.toll_outlined,
                              label: 'AI Design Tokens',
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.secondaryNeon
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$tokens tokens',
                                  style: TextStyle(
                                    color: AppTheme.secondaryNeon,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              onTap: () => manageOrUpgrade(context),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // ── Preferences ─────────────────────────────────────────────
              _sectionLabel('PREFERENCES'),
              const SizedBox(height: 12),
              _buildSettingsGroup([
                _buildSettingsRow(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  trailing: Switch(
                    value: _notificationsOn,
                    onChanged: (v) =>
                        setState(() => _notificationsOn = v),
                    activeThumbColor: AppTheme.accentNeon,
                  ),
                ),
                _buildSettingsRow(
                  icon: Icons.auto_awesome_outlined,
                  label: 'AI Model Precision',
                  trailing: Text(_aiPrecision,
                      style: const TextStyle(
                          color: AppTheme.accentNeon,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                  onTap: () => _showPrecisionPicker(),
                ),
                _buildSettingsRow(
                  icon: Icons.hd_outlined,
                  label: 'High Resolution Export',
                  trailing: Switch(
                    value: _highResExport,
                    onChanged: (v) =>
                        setState(() => _highResExport = v),
                    activeThumbColor: AppTheme.accentNeon,
                  ),
                ),
              ]),

              const SizedBox(height: 32),

              // ── Support ──────────────────────────────────────────────────
              _sectionLabel('SUPPORT & INFO'),
              const SizedBox(height: 12),
              _buildSettingsGroup([
                _buildSettingsRow(
                  icon: Icons.help_outline_rounded,
                  label: 'Help Center',
                  onTap: () {},
                ),
                _buildSettingsRow(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy Policy',
                  onTap: () {},
                ),
                _buildSettingsRow(
                  icon: Icons.description_outlined,
                  label: 'Terms of Service',
                  onTap: () {},
                ),
              ]),

              // ── Developer Mode (debug builds ONLY — hidden in release) ──
              if (kDebugMode) ...[
                const SizedBox(height: 32),
                _buildDevSection(),
              ],

              const SizedBox(height: 40),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Music Studio AI v1.0.4',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.2),
                          fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Made with ♥ by Music Studio Team',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.1),
                          fontSize: 10),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: 4),
                      Text(
                        '⚙️ DEBUG BUILD',
                        style: TextStyle(
                            color: Colors.amber.withValues(alpha: 0.5),
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ── Developer mode section ─────────────────────────────────────────────────
  Widget _buildDevSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.developer_mode_rounded,
                color: Colors.amber, size: 14),
            const SizedBox(width: 6),
            Text(
              'DEVELOPER TOOLS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.amber,
                    letterSpacing: 1.5,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              // Toggle dev mode
              ListTile(
                leading: const Icon(Icons.developer_board_rounded,
                    color: Colors.amber, size: 22),
                title: const Text('Developer Mode',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: Text(
                  _devModeActive
                      ? 'Premium checks BYPASSED'
                      : 'Tap to bypass premium gates',
                  style: TextStyle(
                      color: _devModeActive
                          ? Colors.amber
                          : Colors.white38,
                      fontSize: 11),
                ),
                trailing: Switch(
                  value: _devModeActive,
                  onChanged: (v) async {
                    HapticFeedback.mediumImpact();
                    await setDeveloperMode(v);
                    if (mounted) setState(() => _devModeActive = v);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(v
                            ? '🔧 Dev mode ON — premium checks bypassed'
                            : '🔧 Dev mode OFF'),
                        backgroundColor:
                            Colors.amber.withValues(alpha: 0.9),
                      ));
                    }
                  },
                  activeThumbColor: Colors.amber,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
              ),
              const Divider(height: 1, color: Colors.white10, indent: 56),

              // Add 10 trial tokens
              ListTile(
                leading: const Icon(Icons.add_circle_outline_rounded,
                    color: Colors.greenAccent, size: 22),
                title: const Text('Add 10 Trial Tokens',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: const Text('Simulate token purchase',
                    style:
                        TextStyle(color: Colors.white38, fontSize: 11)),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await debugAddTokens(10);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('✅ Added 10 tokens (debug only)')),
                    );
                  }
                },
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
              ),
              const Divider(height: 1, color: Colors.white10, indent: 56),

              // Simulate premium ON
              ListTile(
                leading: const Icon(Icons.workspace_premium_rounded,
                    color: Colors.lightGreen, size: 22),
                title: const Text('Simulate Premium ON',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: const Text('Sets premium state locally',
                    style:
                        TextStyle(color: Colors.white38, fontSize: 11)),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await debugSetPremium(true);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('✅ Premium ON (debug only)')),
                    );
                  }
                },
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
              ),
              const Divider(height: 1, color: Colors.white10, indent: 56),

              // Reset tokens
              ListTile(
                leading: const Icon(Icons.refresh_rounded,
                    color: Colors.orangeAccent, size: 22),
                title: const Text('Reset Tokens to 0',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: const Text('Clears token balance',
                    style:
                        TextStyle(color: Colors.white38, fontSize: 11)),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await debugResetTokens();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('♻️ Tokens reset to 0')),
                    );
                  }
                },
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
              ),
              const Divider(height: 1, color: Colors.white10, indent: 56),

              // Reset to free user
              ListTile(
                leading: const Icon(Icons.person_off_outlined,
                    color: Colors.redAccent, size: 22),
                title: const Text('Reset to Free User',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                subtitle: const Text('Clears premium + tokens + daily',
                    style:
                        TextStyle(color: Colors.white38, fontSize: 11)),
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await debugSetFreeUser();
                  await debugResetDailyUsage();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('♻️ Reset to free user')),
                    );
                  }
                },
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white54,
            letterSpacing: 1.5,
          ),
    );
  }

  Widget _memberBadge(bool premium) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: premium ? AppTheme.accentNeon : Colors.white12,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        premium ? 'PRO' : 'FREE',
        style: TextStyle(
          color: premium ? AppTheme.primaryDark : Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  void _showPrecisionPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Model Precision',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            for (final opt in ['High', 'Medium', 'Low'])
              ListTile(
                title: Text(opt,
                    style: const TextStyle(color: Colors.white)),
                trailing: _aiPrecision == opt
                    ? const Icon(Icons.check_circle_rounded,
                        color: AppTheme.accentNeon)
                    : null,
                onTap: () {
                  setState(() => _aiPrecision = opt);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: children.length,
        separatorBuilder: (context, index) => const Divider(
            height: 1,
            color: Colors.white10,
            indent: 48),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required String label,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.white70, size: 22),
      title:
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded,
              color: Colors.white24, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}

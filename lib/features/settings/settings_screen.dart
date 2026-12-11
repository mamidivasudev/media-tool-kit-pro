import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/ffmpeg_service.dart';
import '../../core/utils/file_utils.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/purple_wave_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          PurpleWaveHeader(
            child: Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                  ),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Settings',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'PocketEdit',
                        style: TextStyle(
                          color: Color(0xFFE9D5FF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.settings_rounded,
                  size: 46,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const _SectionHeader(
                  icon: Icons.palette_rounded,
                  title: 'Appearance',
                ),
                _SettingsCard(isDark: isDark, children: const [_ThemeTile()]),
                const SizedBox(height: 16),
                const _SectionHeader(
                  icon: Icons.storage_rounded,
                  title: 'Storage',
                ),
                _SettingsCard(isDark: isDark, children: const [_CacheTile()]),
                const SizedBox(height: 16),
                const _SectionHeader(
                  icon: Icons.grid_view_rounded,
                  title: 'App',
                ),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.star_rounded,
                      label: 'Rate App',
                      subtitle: 'Enjoying the app? Leave a review',
                      color: Colors.amber,
                      onTap: () => _rateApp(context),
                    ),
                    const Divider(height: 1, indent: 68),
                    _SettingsTile(
                      icon: Icons.share_rounded,
                      label: 'Share App',
                      subtitle: 'Tell your friends about PocketEdit',
                      color: Colors.blue,
                      onTap: () => _shareApp(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _SectionHeader(
                  icon: Icons.verified_user_rounded,
                  title: 'Legal',
                ),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.privacy_tip_rounded,
                      label: 'Privacy Policy',
                      subtitle: 'How we handle your data',
                      color: Colors.green,
                      onTap: () => _showPrivacyPolicy(context),
                    ),
                    const Divider(height: 1, indent: 68),
                    _SettingsTile(
                      icon: Icons.info_rounded,
                      label: 'About',
                      subtitle: 'App version, build info and libraries',
                      color: Colors.deepPurple,
                      badgeText: 'v1.2.0',
                      onTap: () => _showAbout(context),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)],
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.movie_creation_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PocketEdit v1.2.0',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Built with ❤️ using Flutter & FFmpeg',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.6),
                              ),
                        ),
                      ],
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

  void _rateApp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rating would open Play Store in production.'),
      ),
    );
  }

  Future<void> _shareApp(BuildContext context) async {
    await Share.share(
      'Check out PocketEdit – a video, audio & image kit for Android!\n'
      'Merge, trim, compress, extract audio and more – all on your device!',
      subject: 'PocketEdit',
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _PrivacyPolicySheet(),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'PocketEdit',
      applicationVersion: '1.2.0',
      applicationLegalese: '© 2024 PocketEdit. All rights reserved.',
      children: const [
        SizedBox(height: 16),
        Text(
          'A video processing app built with Flutter and FFmpeg. '
          'Edit videos, audio and pictures, make PDFs and GIFs, and read text from images, all on your device '
          'without any cloud. Only the Link Downloader uses the internet.',
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;
  const _SettingsCard({required this.isDark, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? cs.outlineVariant.withValues(alpha: 0.35)
              : const Color(0xFFE7DFF8),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6D28D9).withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(children: children),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, theme, _) {
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)],
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.dark_mode_rounded, color: Colors.white),
          ),
          title: const Text(
            'Dark Mode',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('Switch between light and dark theme'),
          trailing: Switch(
            value: theme.isDark,
            onChanged: theme.toggleDarkMode,
          ),
        );
      },
    );
  }
}

class _CacheTile extends StatefulWidget {
  const _CacheTile();

  @override
  State<_CacheTile> createState() => _CacheTileState();
}

class _CacheTileState extends State<_CacheTile> {
  late Future<int> _size = FFmpegService.instance.cacheSize();

  Future<void> _clear() async {
    final freed = await FFmpegService.instance.clearCache();
    if (!mounted) return;
    setState(() => _size = FFmpegService.instance.cacheSize());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Freed ${FileUtils.formatFileSize(freed)}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _size,
      builder: (context, snap) => _SettingsTile(
        icon: Icons.cleaning_services_rounded,
        label: 'Clear Temporary Files',
        subtitle: 'Free up space by removing cache',
        color: Colors.orange,
        badgeText: snap.data == null ? '...' : FileUtils.formatFileSize(snap.data!),
        onTap: _clear,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final String? badgeText;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badgeText!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 17, color: cs.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyPolicySheet extends StatelessWidget {
  const _PrivacyPolicySheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      expand: false,
      builder: (context, scroll) {
        return ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Privacy Policy',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            const Text(
              'On-device Processing\n'
              'PocketEdit processes all videos, audio, images, and documents locally on your device. '
              'No files, metadata, or personal data are ever uploaded to external servers. '
              'The Link Downloader connects to the website in the link you enter.\n\n'
              'Permissions\n'
              'The app only uses the system file picker for files you explicitly select and gallery write access when you tap Save to Gallery.\n\n'
              'Temporary Files\n'
              'Intermediate files are stored in the app cache directory and can be cleared anytime from Settings.',
            ),
          ],
        );
      },
    );
  }
}

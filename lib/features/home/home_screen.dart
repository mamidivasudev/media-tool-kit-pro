import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

import '../download/download_screen.dart';
import '../../providers/download_provider.dart';
import '../../providers/base_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/compressor_provider.dart';
import '../../providers/converter_provider.dart';
import '../../providers/extract_mp3_provider.dart';
import '../../providers/frame_provider.dart';
import '../../providers/gif_provider.dart';
import '../../providers/image/collage_provider.dart';
import '../../providers/image/exact_size_provider.dart';
import '../../providers/image/image_adjust_provider.dart';
import '../../providers/image/image_compress_provider.dart';
import '../../providers/image/image_convert_provider.dart';
import '../../providers/image/image_crop_provider.dart';
import '../../providers/image/image_extra_providers.dart';
import '../../providers/image/image_frame_provider.dart';
import '../../providers/image/image_resize_provider.dart';
import '../../providers/image/image_rotate_provider.dart';
import '../../providers/image/images_to_pdf_provider.dart';
import '../../providers/image/ocr_provider.dart';
import '../../providers/image/passport_provider.dart';
import '../../providers/image/slideshow_provider.dart';
import '../../providers/image/strip_metadata_provider.dart';
import '../../providers/image/watermark_provider.dart';
import '../../providers/merger_provider.dart';
import '../../providers/remove_audio_provider.dart';
import '../../providers/replace_audio_provider.dart';
import '../../providers/rotate_provider.dart';
import '../../providers/speed_provider.dart';
import '../../providers/splitter_provider.dart';
import '../../providers/trimmer_provider.dart';
import '../../providers/video_extra_providers.dart';
import '../../providers/audio_providers.dart';
import '../../providers/doc_providers.dart';
import '../../widgets/feature_card.dart';
import '../../widgets/purple_wave_header.dart';
import '../audio/audio_screens.dart';
import '../compressor/compressor_screen.dart';
import '../converter/converter_screen.dart';
import '../docs/doc_screens.dart';
import '../extract_mp3/extract_mp3_screen.dart';
import '../frame/frame_screen.dart';
import '../gif/gif_screen.dart';
import '../image/collage_screen.dart';
import '../image/exact_size_screen.dart';
import '../image/image_adjust_screen.dart';
import '../image/image_compress_screen.dart';
import '../image/image_convert_screen.dart';
import '../image/image_crop_screen.dart';
import '../image/image_extra_screens.dart';
import '../image/image_frame_screen.dart';
import '../image/image_resize_screen.dart';
import '../image/image_rotate_screen.dart';
import '../image/images_to_pdf_screen.dart';
import '../image/ocr_screen.dart';
import '../image/passport_screen.dart';
import '../image/slideshow_screen.dart';
import '../image/strip_metadata_screen.dart';
import '../image/watermark_screen.dart';
import '../merger/merger_screen.dart';
import '../remove_audio/remove_audio_screen.dart';
import '../replace_audio/replace_audio_screen.dart';
import '../rotate/rotate_screen.dart';
import '../settings/settings_screen.dart';
import '../speed/speed_screen.dart';
import '../splitter/splitter_screen.dart';
import '../trimmer/trimmer_screen.dart';
import '../video_extra/video_extra_screens.dart';

enum _Category {
  video(
    'Video',
    Icons.movie_creation_rounded,
    'Video Tools',
    'Cut, merge, compress, reverse and convert videos',
  ),
  audio(
    'Audio',
    Icons.music_note_rounded,
    'Audio Tools',
    'Edit, convert, clean and enhance audio',
  ),
  image(
    'Image',
    Icons.image_rounded,
    'Image Tools',
    'Edit, convert, optimize and create images',
  ),
  docs(
    'Docs',
    Icons.description_rounded,
    'Document Tools',
    'Create, edit and manage your documents',
  );

  final String label;
  final IconData icon;
  final String bannerTitle;
  final String bannerSubtitle;
  const _Category(
    this.label,
    this.icon,
    this.bannerTitle,
    this.bannerSubtitle,
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _Category _category = _Category.video;
  int _navIndex = 0; // 0: Home, 1: All Tools, 2: Favorites, 3: History
  final _search = TextEditingController();
  String _query = '';
  final _visited = <_FeatureItem, ExportStatus>{};
  final Map<_Category, bool> _expanded = {
    _Category.video: false,
    _Category.audio: false,
    _Category.image: false,
    _Category.docs: false,
  };
  final PageController _pageController = PageController();
  final ScrollController _allToolsScrollController = ScrollController();

  FavoritesProvider? _favs(BuildContext context, {bool listen = true}) {
    try {
      return listen
          ? context.watch<FavoritesProvider>()
          : context.read<FavoritesProvider>();
    } catch (_) {
      return null;
    }
  }

  void _open(_FeatureItem item) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_visited.containsKey(item)) {
      setState(() => _visited[item] = item.status(context));
    }
    _favs(context, listen: false)?.recordHistory(item.title);
    Navigator.push(context, MaterialPageRoute(builder: (_) => item.screen));
  }

  @override
  void dispose() {
    _search.dispose();
    _pageController.dispose();
    _allToolsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          _buildHeader(context, isDark),
          _buildActiveExportBanner(context),
          Expanded(
            child: _query.isNotEmpty
                ? _buildSearchResults(context)
                : switch (_navIndex) {
                    0 => _buildHomeBody(context),
                    1 => _buildAllToolsBody(context),
                    2 => _buildFavoritesBody(context),
                    _ => _buildHistoryBody(context),
                  },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        backgroundColor: isDark ? cs.surfaceContainerLow : Colors.white,
        indicatorColor: isDark
            ? cs.primary.withValues(alpha: 0.25)
            : const Color(0xFFE9D5FF),
        onDestinationSelected: (i) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _navIndex = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'All Tools',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return PurpleWaveHeader(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFA855F7), Color(0xFF6D28D9)],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                child: const Center(
                  child: CustomPaint(
                    size: Size(30, 30),
                    painter: _AppLogoPainter(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PocketEdit',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'serif',
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        height: 1.1,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Studio · Video · Audio · Image · Docs',
                        maxLines: 1,
                        style: TextStyle(
                          color: Color(0xFFE9D5FF),
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                ),
                icon: const Icon(
                  Icons.settings_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F1638),
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Search 57 tools (e.g., merge, compress, PDF...)',
              hintStyle: TextStyle(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.55)
                    : const Color(0xFF6B5B95),
                fontSize: 13.5,
              ),
              isDense: true,
              filled: true,
              fillColor: isDark
                  ? const Color(0xFF1B1530)
                  : Colors.white.withValues(alpha: 0.94),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.7)
                    : const Color(0xFF5B21B6),
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveExportBanner(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge(_visited.values.toList()),
      builder: (context, _) {
        final active = _visited.entries.where(
          (e) => e.value.state == ProcessingState.processing,
        );
        if (active.isEmpty) return const SizedBox.shrink();
        final entry = active.first;
        final percent = (entry.value.progress * 100).round();
        final file = path.basename(entry.value.inputPath ?? '');
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Card(
            color: cs.primaryContainer,
            child: ListTile(
              dense: true,
              leading: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  value: entry.value.progress > 0 ? entry.value.progress : null,
                  strokeWidth: 3,
                ),
              ),
              title: Text(entry.key.title),
              subtitle: file.isEmpty
                  ? null
                  : Text(file, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Text('$percent%'),
              onTap: () => _open(entry.key),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    final matches = _features.where((f) {
      return f.title.toLowerCase().contains(_query) ||
          f.subtitle.toLowerCase().contains(_query) ||
          f.keywords.toLowerCase().contains(_query);
    }).toList();
    if (matches.isEmpty) {
      return Center(
        child: Text(
          'No tools matching "$_query"',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return _buildTwoColGrid(matches);
  }

  Widget _buildHomeBody(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: _buildCategoryPills(context),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _Category.values.length,
            onPageChanged: (i) =>
                setState(() => _category = _Category.values[i]),
            itemBuilder: (context, i) {
              final cat = _Category.values[i];
              final items =
                  _features.where((f) => f.category == cat).toList();
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                      child: _CategoryBanner(category: cat),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.85,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, idx) => _buildCard(items[idx]),
                        childCount: items.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryPills(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark
              ? cs.outlineVariant.withValues(alpha: 0.35)
              : const Color(0xFFE5DCFA),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6D28D9).withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Row(
        children: [
          for (final c in _Category.values)
            Expanded(
              child: GestureDetector(
                onTap: () => _pageController.animateToPage(
                  c.index,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: _category == c
                        ? const LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        c.icon,
                        size: 16,
                        color: _category == c
                            ? Colors.white
                            : cs.onSurface.withValues(alpha: 0.72),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        c.label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: _category == c
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: _category == c
                              ? Colors.white
                              : cs.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAllToolsBody(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          for (final cat in _Category.values) ...[
            Builder(
              builder: (context) {
                final items =
                    _features.where((f) => f.category == cat).toList();
                final open = _expanded[cat] ?? false;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      for (final c in _Category.values) {
                        _expanded[c] = c == cat ? !open : false;
                      }
                    });
                    if (_allToolsScrollController.hasClients) {
                      _allToolsScrollController.jumpTo(0);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? cs.surfaceContainerLow : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? cs.outlineVariant.withValues(alpha: 0.35)
                            : const Color(0xFFE7DFF8),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(cat.icon, color: cs.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            cat.bannerTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${items.length} Tools',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.65),
                              ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          open
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_expanded[cat] ?? false)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Scrollbar(
                    controller: _allToolsScrollController,
                    thumbVisibility: true,
                    thickness: 3.5,
                    radius: const Radius.circular(4),
                    child: GridView.builder(
                      controller: _allToolsScrollController,
                      padding: const EdgeInsets.only(right: 8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.96,
                      ),
                      itemCount: _features
                          .where((f) => f.category == cat)
                          .length,
                      itemBuilder: (_, idx) {
                        final items = _features
                            .where((f) => f.category == cat)
                            .toList();
                        return _buildCard(items[idx], compact: true);
                      },
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildFavoritesBody(BuildContext context) {
    final favs = _favs(context)?.favorites ?? const <String>{};
    final favItems = _features.where((f) => favs.contains(f.title)).toList();
    if (favItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 52,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'No favorites yet',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the heart icon inside any tool to pin it here.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }
    return _buildTwoColGrid(favItems);
  }

  Widget _buildHistoryBody(BuildContext context) {
    final hist = _favs(context)?.history ?? const <String>[];
    final byTitle = {for (final f in _features) f.title: f};
    final histItems = hist
        .map((t) => byTitle[t])
        .whereType<_FeatureItem>()
        .toList();
    if (histItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.history_rounded,
                size: 52,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'No recent tools',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tools you open will appear here for quick access.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recently opened (${histItems.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => _favs(context, listen: false)?.clearHistory(),
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        Expanded(child: _buildTwoColGrid(histItems)),
      ],
    );
  }

  Widget _buildTwoColGrid(List<_FeatureItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, idx) => _buildCard(items[idx]),
    );
  }

  Widget _buildCard(_FeatureItem feature, {bool compact = false}) {
    final isFav = _favs(context)?.isFavorite(feature.title) ?? false;
    return FeatureCard(
      icon: feature.icon,
      title: feature.title,
      subtitle: feature.subtitle,
      color: feature.color,
      isFavorite: isFav,
      compact: compact,
      onTap: () => _open(feature),
      onLongPress: () => _favs(context, listen: false)?.toggleFavorite(feature.title),
    );
  }

  late final List<_FeatureItem> _features = [
    _FeatureItem(
      icon: Icons.download_rounded,
      title: 'Link Downloader',
      category: _Category.video,
      subtitle: 'Save a file from a direct link',
      color: Colors.blue,
      screen: const DownloadScreen(),
      status: (c) => c.read<DownloadProvider>(),
      keywords: 'download url link save internet',
    ),
    _FeatureItem(
      icon: Icons.merge_type_rounded,
      title: 'Video Merger',
      category: _Category.video,
      subtitle: 'Join multiple videos into one',
      color: Colors.deepPurple,
      screen: const MergerScreen(),
      status: (c) => c.read<MergerProvider>(),
      keywords: 'combine join concatenate',
    ),
    _FeatureItem(
      icon: Icons.volume_off_rounded,
      title: 'Remove Audio',
      category: _Category.audio,
      subtitle: 'Create a silent video',
      color: Colors.indigo,
      screen: const RemoveAudioScreen(),
      status: (c) => c.read<RemoveAudioProvider>(),
      keywords: 'mute silent silence',
    ),
    _FeatureItem(
      icon: Icons.music_note_rounded,
      title: 'Extract Audio',
      category: _Category.audio,
      subtitle: 'Save MP3, M4A or WAV',
      color: Colors.teal,
      screen: const ExtractMp3Screen(),
      status: (c) => c.read<ExtractMp3Provider>(),
      keywords: 'rip sound mp3',
    ),
    _FeatureItem(
      icon: Icons.call_split_rounded,
      title: 'Video Splitter',
      category: _Category.video,
      subtitle: 'Cut into equal parts',
      color: Colors.orange,
      screen: const SplitterScreen(),
      status: (c) => c.read<SplitterProvider>(),
      keywords: 'divide cut segments',
    ),
    _FeatureItem(
      icon: Icons.compress_rounded,
      title: 'Video Compressor',
      category: _Category.video,
      subtitle: 'Reduce video file size',
      color: Colors.blue,
      screen: const CompressorScreen(),
      status: (c) => c.read<CompressorProvider>(),
    ),
    _FeatureItem(
      icon: Icons.content_cut_rounded,
      title: 'Video Trimmer',
      category: _Category.video,
      subtitle: 'Interactive trim timeline',
      color: Colors.pink,
      screen: const TrimmerScreen(),
      status: (c) => c.read<TrimmerProvider>(),
      keywords: 'cut shorten trim',
    ),
    _FeatureItem(
      icon: Icons.swap_horiz_rounded,
      title: 'Video Converter',
      category: _Category.video,
      subtitle: 'MP4, MKV, MOV, WEBM, AVI',
      color: Colors.green,
      screen: const ConverterScreen(),
      status: (c) => c.read<ConverterProvider>(),
    ),
    _FeatureItem(
      icon: Icons.speed_rounded,
      title: 'Speed Changer',
      category: _Category.video,
      subtitle: 'Slow motion or fast forward',
      color: Colors.red,
      screen: const SpeedScreen(),
      status: (c) => c.read<SpeedProvider>(),
      keywords: 'slow motion fast forward',
    ),
    _FeatureItem(
      icon: Icons.rotate_right_rounded,
      title: 'Rotate & Flip',
      category: _Category.video,
      subtitle: 'Fix sideways videos',
      color: Colors.cyan,
      screen: const RotateScreen(),
      status: (c) => c.read<RotateProvider>(),
      keywords: 'flip orientation',
    ),
    _FeatureItem(
      icon: Icons.gif_box_rounded,
      title: 'Video to GIF',
      category: _Category.video,
      subtitle: 'Make an animated GIF',
      color: Colors.amber,
      screen: const GifScreen(),
      status: (c) => c.read<GifProvider>(),
    ),
    _FeatureItem(
      icon: Icons.photo_camera_rounded,
      title: 'Extract Frame',
      category: _Category.video,
      subtitle: 'Save a moment as a picture',
      color: Colors.lightGreen,
      screen: const FrameScreen(),
      status: (c) => c.read<FrameProvider>(),
    ),
    _FeatureItem(
      icon: Icons.library_music_rounded,
      title: 'Add Audio',
      category: _Category.audio,
      subtitle: 'Put new sound on a video',
      color: Colors.deepOrange,
      screen: const ReplaceAudioScreen(),
      status: (c) => c.read<ReplaceAudioProvider>(),
      keywords: 'soundtrack music replace',
    ),
    _FeatureItem(
      icon: Icons.photo_size_select_small_rounded,
      title: 'Image Compressor',
      category: _Category.image,
      subtitle: 'Make pictures smaller',
      color: Colors.blue,
      screen: const ImageCompressScreen(),
      status: (c) => c.read<ImageCompressProvider>(),
      keywords: 'reduce file size shrink',
    ),
    _FeatureItem(
      icon: Icons.aspect_ratio_rounded,
      title: 'Resize Image',
      category: _Category.image,
      subtitle: 'Pixels, percent or presets',
      color: Colors.indigo,
      screen: const ImageResizeScreen(),
      status: (c) => c.read<ImageResizeProvider>(),
    ),
    _FeatureItem(
      icon: Icons.straighten_rounded,
      title: 'Exact Size',
      category: _Category.image,
      subtitle: 'Size in px or cm + KB limit',
      color: Colors.teal,
      screen: const ExactSizeScreen(),
      status: (c) => c.read<ExactSizeProvider>(),
      keywords: 'kilobytes dimensions resize',
    ),
    _FeatureItem(
      icon: Icons.transform_rounded,
      title: 'Image Converter',
      category: _Category.image,
      subtitle: 'JPG, PNG, WEBP',
      color: Colors.green,
      screen: const ImageConvertScreen(),
      status: (c) => c.read<ImageConvertProvider>(),
    ),
    _FeatureItem(
      icon: Icons.picture_as_pdf_rounded,
      title: 'Images to PDF',
      category: _Category.image,
      subtitle: 'Many pictures, one PDF',
      color: Colors.red,
      screen: const ImagesToPdfScreen(),
      status: (c) => c.read<ImagesToPdfProvider>(),
    ),
    _FeatureItem(
      icon: Icons.crop_rounded,
      title: 'Crop Image',
      category: _Category.image,
      subtitle: 'Free or fixed shapes',
      color: Colors.orange,
      screen: const ImageCropScreen(),
      status: (c) => c.read<ImageCropProvider>(),
    ),
    _FeatureItem(
      icon: Icons.rotate_90_degrees_ccw_rounded,
      title: 'Rotate & Flip',
      category: _Category.image,
      subtitle: 'Turn, mirror, straighten',
      color: Colors.cyan,
      screen: const ImageRotateScreen(),
      status: (c) => c.read<ImageRotateProvider>(),
    ),
    _FeatureItem(
      icon: Icons.verified_user_rounded,
      title: 'Remove Metadata',
      category: _Category.image,
      subtitle: 'Hide location and camera info',
      color: Colors.teal,
      screen: const StripMetadataScreen(),
      status: (c) => c.read<StripMetadataProvider>(),
      keywords: 'gps exif privacy',
    ),
    _FeatureItem(
      icon: Icons.tune_rounded,
      title: 'Adjust & Filters',
      category: _Category.image,
      subtitle: 'Brightness, colour, looks',
      color: Colors.pink,
      screen: const ImageAdjustScreen(),
      status: (c) => c.read<ImageAdjustProvider>(),
    ),
    _FeatureItem(
      icon: Icons.branding_watermark_rounded,
      title: 'Watermark',
      category: _Category.image,
      subtitle: 'Add text or a logo',
      color: Colors.lightBlue,
      screen: const WatermarkScreen(),
      status: (c) => c.read<WatermarkProvider>(),
    ),
    _FeatureItem(
      icon: Icons.grid_view_rounded,
      title: 'Collage Maker',
      category: _Category.image,
      subtitle: 'Join pictures into one',
      color: Colors.deepPurple,
      screen: const CollageScreen(),
      status: (c) => c.read<CollageProvider>(),
    ),
    _FeatureItem(
      icon: Icons.crop_free_rounded,
      title: 'Fit to Frame',
      category: _Category.image,
      subtitle: 'Square, story, border',
      color: Colors.amber,
      screen: const ImageFrameScreen(),
      status: (c) => c.read<ImageFrameProvider>(),
    ),
    _FeatureItem(
      icon: Icons.slideshow_rounded,
      title: 'Slideshow Maker',
      category: _Category.image,
      subtitle: 'Pictures to a video',
      color: Colors.deepOrange,
      screen: const SlideshowScreen(),
      status: (c) => c.read<SlideshowProvider>(),
    ),
    _FeatureItem(
      icon: Icons.badge_rounded,
      title: 'Passport Photo',
      category: _Category.image,
      subtitle: 'Crop and print sheet',
      color: Colors.brown,
      screen: const PassportScreen(),
      status: (c) => c.read<PassportProvider>(),
    ),
    _FeatureItem(
      icon: Icons.document_scanner_rounded,
      title: 'Text from Image',
      category: _Category.image,
      subtitle: 'Read and copy text',
      color: Colors.lightGreen,
      screen: const OcrScreen(),
      status: (c) => c.read<OcrProvider>(),
      keywords: 'ocr scan recognize text',
    ),
    _FeatureItem(
      icon: Icons.replay_rounded,
      title: 'Video Reverse',
      category: _Category.video,
      subtitle: 'Play video & audio backwards',
      color: Colors.purple,
      screen: const VideoReverseScreen(),
      status: (c) => c.read<VideoReverseProvider>(),
      keywords: 'backwards rewind',
    ),
    _FeatureItem(
      icon: Icons.burst_mode_rounded,
      title: 'Video to Images',
      category: _Category.video,
      subtitle: 'Extract frame sequence',
      color: Colors.teal,
      screen: const VideoToImagesScreen(),
      status: (c) => c.read<VideoToImagesProvider>(),
      keywords: 'frames burst photos',
    ),
    _FeatureItem(
      icon: Icons.crop_rounded,
      title: 'Video Crop',
      category: _Category.video,
      subtitle: '1:1, 16:9, 9:16, 4:3',
      color: Colors.deepOrange,
      screen: const VideoCropScreen(),
      status: (c) => c.read<VideoCropProvider>(),
      keywords: 'aspect ratio reels',
    ),
    _FeatureItem(
      icon: Icons.branding_watermark_rounded,
      title: 'Video Watermark',
      category: _Category.video,
      subtitle: 'Add logo overlay on video',
      color: Colors.indigo,
      screen: const VideoWatermarkScreen(),
      status: (c) => c.read<VideoWatermarkProvider>(),
      keywords: 'logo brand overlay',
    ),
    _FeatureItem(
      icon: Icons.photo_size_select_actual_rounded,
      title: 'Video Thumbnail',
      category: _Category.video,
      subtitle: 'Frame + title banner',
      color: Colors.amber,
      screen: const VideoThumbnailScreen(),
      status: (c) => c.read<VideoThumbnailProvider>(),
      keywords: 'cover youtube poster',
    ),
    _FeatureItem(
      icon: Icons.subtitles_rounded,
      title: 'Add Subtitles',
      category: _Category.video,
      subtitle: 'Burn SRT, VTT or ASS',
      color: Colors.blueGrey,
      screen: const AddSubtitlesScreen(),
      status: (c) => c.read<AddSubtitlesProvider>(),
      keywords: 'captions srt vtt',
    ),
    _FeatureItem(
      icon: Icons.blur_on_rounded,
      title: 'Video Blur',
      category: _Category.video,
      subtitle: 'Smooth blur effect',
      color: Colors.cyan,
      screen: const VideoBlurScreen(),
      status: (c) => c.read<VideoBlurProvider>(),
      keywords: 'censor privacy',
    ),
    _FeatureItem(
      icon: Icons.hd_rounded,
      title: 'Video Resolution',
      category: _Category.video,
      subtitle: '1080p, 720p, 480p, 360p',
      color: Colors.blue,
      screen: const VideoResolutionScreen(),
      status: (c) => c.read<VideoResolutionProvider>(),
      keywords: 'scale resize hd',
    ),
    _FeatureItem(
      icon: Icons.content_cut_rounded,
      title: 'Audio Trimmer',
      category: _Category.audio,
      subtitle: 'Cut audio start & end',
      color: Colors.pink,
      screen: const AudioTrimmerScreen(),
      status: (c) => c.read<AudioTrimmerProvider>(),
      keywords: 'cut clip mp3',
    ),
    _FeatureItem(
      icon: Icons.queue_music_rounded,
      title: 'Audio Merger',
      category: _Category.audio,
      subtitle: 'Join multiple audio tracks',
      color: Colors.deepPurple,
      screen: const AudioMergerScreen(),
      status: (c) => c.read<AudioMergerProvider>(),
      keywords: 'combine join mp3',
    ),
    _FeatureItem(
      icon: Icons.compress_rounded,
      title: 'Audio Compressor',
      category: _Category.audio,
      subtitle: 'Reduce MP3 file size',
      color: Colors.blue,
      screen: const AudioCompressorScreen(),
      status: (c) => c.read<AudioCompressorProvider>(),
      keywords: 'bitrate shrink',
    ),
    _FeatureItem(
      icon: Icons.swap_horiz_rounded,
      title: 'Audio Converter',
      category: _Category.audio,
      subtitle: 'MP3, M4A, WAV, OGG',
      color: Colors.green,
      screen: const AudioConverterScreen(),
      status: (c) => c.read<AudioConverterProvider>(),
    ),
    _FeatureItem(
      icon: Icons.notifications_active_rounded,
      title: 'Ringtone Maker',
      category: _Category.audio,
      subtitle: 'Clip with smooth fade',
      color: Colors.orange,
      screen: const RingtoneMakerScreen(),
      status: (c) => c.read<RingtoneMakerProvider>(),
      keywords: 'fade ringtone',
    ),
    _FeatureItem(
      icon: Icons.volume_up_rounded,
      title: 'Volume Booster',
      category: _Category.audio,
      subtitle: 'Amplify & normalize audio',
      color: Colors.red,
      screen: const VolumeBoosterScreen(),
      status: (c) => c.read<VolumeBoosterProvider>(),
      keywords: 'louder gain amplify',
    ),
    _FeatureItem(
      icon: Icons.speed_rounded,
      title: 'Audio Speed',
      category: _Category.audio,
      subtitle: '0.5x to 2.0x playback',
      color: Colors.amber,
      screen: const AudioSpeedScreen(),
      status: (c) => c.read<AudioSpeedProvider>(),
      keywords: 'tempo fast slow',
    ),
    _FeatureItem(
      icon: Icons.replay_rounded,
      title: 'Audio Reverse',
      category: _Category.audio,
      subtitle: 'Play audio backwards',
      color: Colors.indigo,
      screen: const AudioReverseScreen(),
      status: (c) => c.read<AudioReverseProvider>(),
    ),
    _FeatureItem(
      icon: Icons.graphic_eq_rounded,
      title: 'Noise Remover',
      category: _Category.audio,
      subtitle: 'Reduce hiss & hum',
      color: Colors.teal,
      screen: const NoiseRemoverScreen(),
      status: (c) => c.read<NoiseRemoverProvider>(),
      keywords: 'denoise clean hiss',
    ),
    _FeatureItem(
      icon: Icons.mic_off_rounded,
      title: 'Vocal Remover',
      category: _Category.audio,
      subtitle: 'Karaoke instrumental mix',
      color: Colors.purple,
      screen: const VocalRemoverScreen(),
      status: (c) => c.read<VocalRemoverProvider>(),
      keywords: 'karaoke instrumental',
    ),
    _FeatureItem(
      icon: Icons.draw_rounded,
      title: 'Image to Sketch',
      category: _Category.image,
      subtitle: 'Pencil drawing effect',
      color: Colors.blueGrey,
      screen: const ImageSketchScreen(),
      status: (c) => c.read<ImageSketchProvider>(),
      keywords: 'pencil drawing art',
    ),
    _FeatureItem(
      icon: Icons.blur_on_rounded,
      title: 'Image Blur',
      category: _Category.image,
      subtitle: 'Gaussian blur effect',
      color: Colors.cyan,
      screen: const ImageBlurScreen(),
      status: (c) => c.read<ImageBlurProvider>(),
    ),
    _FeatureItem(
      icon: Icons.colorize_rounded,
      title: 'Colour Picker',
      category: _Category.image,
      subtitle: 'Tap image for Hex & RGB',
      color: Colors.pink,
      screen: const ColourPickerScreen(),
      status: (c) => c.read<ColourPickerProvider>(),
      keywords: 'eyedropper hex rgb color',
    ),
    _FeatureItem(
      icon: Icons.view_day_rounded,
      title: 'Image Stitching',
      category: _Category.image,
      subtitle: 'Join screenshots vertically',
      color: Colors.indigo,
      screen: const ImageStitchScreen(),
      status: (c) => c.read<ImageStitchProvider>(),
      keywords: 'long screenshot combine',
    ),
    _FeatureItem(
      icon: Icons.dynamic_feed_rounded,
      title: 'Bulk Images',
      category: _Category.image,
      subtitle: 'Batch compress & convert',
      color: Colors.teal,
      screen: const BulkImageScreen(),
      status: (c) => c.read<BulkImageProvider>(),
      keywords: 'batch multiple',
    ),
    _FeatureItem(
      icon: Icons.code_rounded,
      title: 'Image to Base64',
      category: _Category.image,
      subtitle: 'Encode to Base64 / Data URI',
      color: Colors.deepPurple,
      screen: const ImageBase64Screen(),
      status: (c) => c.read<ImageBase64Provider>(),
      keywords: 'data uri developer',
    ),
    _FeatureItem(
      icon: Icons.portrait_rounded,
      title: 'Exam Photo Maker',
      category: _Category.docs,
      subtitle: 'SSC, UPSC, NEET, GATE specs',
      color: Colors.blue,
      screen: const ExamPhotoScreen(),
      status: (c) => c.read<ExamPhotoProvider>(),
      keywords: 'ssc upsc neet gate form',
    ),
    _FeatureItem(
      icon: Icons.gesture_rounded,
      title: 'Signature Resizer',
      category: _Category.docs,
      subtitle: 'Clean ink + portal KB limit',
      color: Colors.indigo,
      screen: const SignatureResizerScreen(),
      status: (c) => c.read<SignatureResizerProvider>(),
      keywords: 'sign ssc upsc bank',
    ),
    _FeatureItem(
      icon: Icons.assignment_ind_rounded,
      title: 'Photo & Signature',
      category: _Category.docs,
      subtitle: 'Combine into one image',
      color: Colors.teal,
      screen: const PhotoSignatureCombinerScreen(),
      status: (c) => c.read<PhotoSignatureCombinerProvider>(),
      keywords: 'application form',
    ),
    _FeatureItem(
      icon: Icons.picture_as_pdf_rounded,
      title: 'Exact Size PDF',
      category: _Category.docs,
      subtitle: 'Fit PDF under KB limit',
      color: Colors.red,
      screen: const ExactSizePdfScreen(),
      status: (c) => c.read<ExactSizePdfProvider>(),
      keywords: 'compress pdf kb',
    ),
    _FeatureItem(
      icon: Icons.visibility_off_rounded,
      title: 'Document Redaction',
      category: _Category.docs,
      subtitle: 'Black out sensitive info',
      color: Colors.blueGrey,
      screen: const DocumentRedactionScreen(),
      status: (c) => c.read<DocumentRedactionProvider>(),
      keywords: 'hide privacy censor',
    ),
    _FeatureItem(
      icon: Icons.credit_card_rounded,
      title: 'ID Card Combiner',
      category: _Category.docs,
      subtitle: 'Front & back on one sheet',
      color: Colors.deepOrange,
      screen: const IdCardCombinerScreen(),
      status: (c) => c.read<IdCardCombinerProvider>(),
      keywords: 'aadhaar pan driving license',
    ),
  ];
}

class _CategoryBanner extends StatelessWidget {
  final _Category category;
  const _CategoryBanner({required this.category});

  List<Color> get _gradientColors => switch (category) {
        _Category.video => const [
            Color(0xFF392396),
            Color(0xFF5D27C9),
            Color(0xFF8538E6),
          ],
        _Category.audio => const [
            Color(0xFF362988),
            Color(0xFF52279B),
            Color(0xFF7B33B8),
          ],
        _Category.image => const [
            Color(0xFF352896),
            Color(0xFF5931D6),
            Color(0xFF8432C8),
          ],
        _Category.docs => const [
            Color(0xFF4325B8),
            Color(0xFF6832E3),
            Color(0xFF9345F0),
          ],
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: _gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6D28D9).withValues(alpha: 0.24),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CategoryBannerArtPainter(category: category),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.bannerTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        category.bannerSubtitle,
                        style: const TextStyle(
                          color: Color(0xFFE9D5FF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 86),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBannerArtPainter extends CustomPainter {
  final _Category category;
  const _CategoryBannerArtPainter({required this.category});

  @override
  void paint(Canvas canvas, Size size) {
    _paintWave(canvas, size);
    switch (category) {
      case _Category.video:
        _paintVideoArt(canvas, size);
      case _Category.audio:
        _paintAudioArt(canvas, size);
      case _Category.image:
        _paintImageArt(canvas, size);
      case _Category.docs:
        _paintDocsArt(canvas, size);
    }
  }

  void _paintWave(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wavePath = Path()
      ..moveTo(w * 0.62, h)
      ..quadraticBezierTo(w * 0.76, h * 0.62, w, h * 0.45)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      wavePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFFA855F7).withValues(alpha: 0.14),
            const Color(0xFFE879F9).withValues(alpha: 0.24),
          ],
        ).createShader(Rect.fromLTWH(w * 0.6, h * 0.35, w * 0.4, h * 0.65)),
    );
  }

  void _paintVideoArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w - 44.0;
    final cy = h * 0.52;

    canvas.drawCircle(
      Offset(cx, cy),
      34,
      Paint()
        ..color = const Color(0xFFA855F7).withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(-0.08);

    // Film frame card
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-27, -19, 54, 40),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      card,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF38BDF8), Color(0xFF4F46E5)],
        ).createShader(card.outerRect),
    );
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: 0.92),
    );

    // Top film perforations
    final holePaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    for (final x in [-19.0, -7.0, 5.0, 17.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 3, -15.5, 6, 3.2),
          const Radius.circular(1),
        ),
        holePaint,
      );
    }

    // Center play circle & triangle
    canvas.drawCircle(
      const Offset(0, 3),
      11.5,
      Paint()..color = Colors.white.withValues(alpha: 0.94),
    );
    final play = Path()
      ..moveTo(-3.2, -2.5)
      ..lineTo(6.2, 3.0)
      ..lineTo(-3.2, 8.5)
      ..close();
    canvas.drawPath(play, Paint()..color = const Color(0xFF5B21B6));

    canvas.restore();
  }

  void _paintImageArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w - 48.0;
    final cy = h * 0.50;

    // Back tilted photo card
    canvas.save();
    canvas.translate(cx - 14, cy + 3);
    canvas.rotate(-0.18);
    _drawPhotoCard(canvas, 38, 30);
    canvas.restore();

    // Front tilted photo card
    canvas.save();
    canvas.translate(cx + 4, cy - 1);
    canvas.rotate(-0.05);
    _drawPhotoCard(canvas, 48, 38);
    canvas.restore();

    // Magic wand circular badge at bottom-right
    final badgeCenter = Offset(cx + 24, cy + 16);
    canvas.drawCircle(
      badgeCenter,
      13.5,
      Paint()
        ..color = const Color(0xFF6D28D9).withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      badgeCenter,
      12.5,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF4338CA)],
        ).createShader(Rect.fromCircle(center: badgeCenter, radius: 12.5)),
    );
    canvas.drawCircle(
      badgeCenter,
      12.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white,
    );
    // Wand shaft + sparkles
    canvas.drawLine(
      badgeCenter + const Offset(-4.5, 4.5),
      badgeCenter + const Offset(3.5, -3.5),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    for (final sp in [
      const Offset(4.5, -4.5),
      const Offset(-3.5, -3.5),
      const Offset(4.5, 3.0),
    ]) {
      canvas.drawCircle(
        badgeCenter + sp,
        1.3,
        Paint()..color = const Color(0xFFF5D0FE),
      );
    }
  }

  void _drawPhotoCard(Canvas canvas, double width, double height) {
    final rect = Rect.fromCenter(center: Offset.zero, width: width, height: height);
    final outer = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(
      outer,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawRRect(outer, Paint()..color = Colors.white);

    final innerRect = rect.deflate(3.2);
    final inner = RRect.fromRectAndRadius(innerRect, const Radius.circular(3.5));
    canvas.save();
    canvas.clipRRect(inner);
    canvas.drawRect(
      innerRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
        ).createShader(innerRect),
    );
    // Sun
    canvas.drawCircle(
      Offset(innerRect.right - width * 0.24, innerRect.top + height * 0.28),
      width * 0.10,
      Paint()..color = const Color(0xFFFACC15),
    );
    // Mountains
    final m1 = Path()
      ..moveTo(innerRect.left, innerRect.bottom)
      ..lineTo(innerRect.left + width * 0.30, innerRect.top + height * 0.36)
      ..lineTo(innerRect.left + width * 0.65, innerRect.bottom)
      ..close();
    canvas.drawPath(m1, Paint()..color = Colors.white.withValues(alpha: 0.92));

    final m2 = Path()
      ..moveTo(innerRect.left + width * 0.36, innerRect.bottom)
      ..lineTo(innerRect.left + width * 0.66, innerRect.top + height * 0.50)
      ..lineTo(innerRect.right, innerRect.bottom)
      ..close();
    canvas.drawPath(m2, Paint()..color = const Color(0xFFBAE6FD));
    canvas.restore();
  }

  void _paintDocsArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w - 46.0;
    final cy = h * 0.50;

    // Back right sheet
    canvas.save();
    canvas.translate(cx + 12, cy + 2);
    canvas.rotate(0.14);
    _drawDocSheet(canvas, 34, 44, const Color(0xFFDDD6FE));
    canvas.restore();

    // Front main white sheet
    canvas.save();
    canvas.translate(cx - 2, cy);
    canvas.rotate(-0.08);
    _drawDocSheet(canvas, 38, 48, Colors.white, drawLines: true, drawSig: true);
    canvas.restore();

    // Red PDF badge overlapping left edge
    canvas.save();
    canvas.translate(cx - 21, cy + 5);
    canvas.rotate(-0.10);
    final badgeRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-14, -9, 28, 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawRRect(badgeRect, Paint()..color = const Color(0xFFEF233C));
    final tp = TextPainter(
      text: const TextSpan(
        text: 'PDF',
        style: TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  void _drawDocSheet(
    Canvas canvas,
    double width,
    double height,
    Color fill, {
    bool drawLines = false,
    bool drawSig = false,
  }) {
    final l = -width / 2;
    final t = -height / 2;
    final r = width / 2;
    final b = height / 2;
    const fold = 9.0;

    final sheet = Path()
      ..moveTo(l + 4, t)
      ..lineTo(r - fold, t)
      ..lineTo(r, t + fold)
      ..lineTo(r, b - 4)
      ..quadraticBezierTo(r, b, r - 4, b)
      ..lineTo(l + 4, b)
      ..quadraticBezierTo(l, b, l, b - 4)
      ..lineTo(l, t + 4)
      ..quadraticBezierTo(l, t, l + 4, t)
      ..close();

    canvas.drawPath(
      sheet,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(sheet, Paint()..color = fill);

    // Folded corner
    final corner = Path()
      ..moveTo(r - fold, t)
      ..lineTo(r - fold, t + fold)
      ..lineTo(r, t + fold)
      ..close();
    canvas.drawPath(corner, Paint()..color = const Color(0xFFC4B5FD));

    if (drawLines) {
      final linePaint = Paint()
        ..color = const Color(0xFFDDD6FE)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      for (final y in [t + 13.0, t + 19.0, t + 25.0]) {
        canvas.drawLine(Offset(l + 6, y), Offset(r - 7, y), linePaint);
      }
    }

    if (drawSig) {
      final sig = Path()
        ..moveTo(r - 16, b - 6)
        ..quadraticBezierTo(r - 12, b - 14, r - 10, b - 7)
        ..quadraticBezierTo(r - 7, b - 4, r - 4, b - 9);
      canvas.drawPath(
        sig,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF4F46E5),
      );
    }
  }

  void _paintAudioArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Glowing audio waveform in the middle-right.
    final waveCenterX = w * 0.64;
    final waveCenterY = h * 0.52;
    const heights = [0.10, 0.20, 0.14, 0.36, 0.24, 0.56, 0.28, 0.42, 0.18, 0.28, 0.12];
    final barGlow = Paint()
      ..color = const Color(0xFFD946EF).withValues(alpha: 0.45)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final barPaint = Paint()
      ..color = const Color(0xFFE9D5FF).withValues(alpha: 0.78)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;

    // Horizontal center glow line behind bars.
    canvas.drawLine(
      Offset(waveCenterX - 38, waveCenterY),
      Offset(waveCenterX + 38, waveCenterY),
      Paint()
        ..color = const Color(0xFFC084FC).withValues(alpha: 0.45)
        ..strokeWidth = 1.2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    for (var i = 0; i < heights.length; i++) {
      final x = waveCenterX + (i - (heights.length - 1) / 2) * 5.2;
      final half = (h * heights[i]) * 0.5;
      final p1 = Offset(x, waveCenterY - half);
      final p2 = Offset(x, waveCenterY + half);
      canvas.drawLine(p1, p2, barGlow);
      canvas.drawLine(p1, p2, barPaint);
    }

    // Stylized 3D purple headphones on the right.
    final cx = w - 42.0;
    final cy = h * 0.54;

    // Soft ambient glow behind headphones.
    canvas.drawCircle(
      Offset(cx, cy),
      34,
      Paint()
        ..color = const Color(0xFFA855F7).withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Headband arc.
    final bandRect = Rect.fromCenter(
      center: Offset(cx, cy - 2),
      width: 52,
      height: 54,
    );
    canvas.drawArc(
      bandRect,
      3.35,
      2.72,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.0
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFFE879F9), Color(0xFF5B21B6)],
        ).createShader(bandRect),
    );
    // Specular highlight on headband.
    canvas.drawArc(
      bandRect,
      3.7,
      1.7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.45),
    );

    // Left (back) earcup.
    final leftCup = Rect.fromCenter(
      center: Offset(cx - 21, cy + 12),
      width: 17,
      height: 28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(leftCup, const Radius.circular(9)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6D28D9), Color(0xFF2E1065)],
        ).createShader(leftCup),
    );

    // Right (front) earcup cushion + shell.
    final rightCushion = Rect.fromCenter(
      center: Offset(cx + 15, cy + 12),
      width: 22,
      height: 30,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rightCushion, const Radius.circular(11)),
      Paint()..color = const Color(0xFF2E1065),
    );

    final rightShell = Rect.fromCenter(
      center: Offset(cx + 20, cy + 12),
      width: 19,
      height: 27,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rightShell, const Radius.circular(10)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9333EA), Color(0xFF4C1D95)],
        ).createShader(rightShell),
    );

    // Glowing neon ring on front earcup.
    final ringRect = Rect.fromCenter(
      center: Offset(cx + 21, cy + 12),
      width: 13,
      height: 20,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(ringRect, const Radius.circular(7)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFFE879F9).withValues(alpha: 0.65)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(ringRect, const Radius.circular(7)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFF5D0FE),
    );
  }

  @override
  bool shouldRepaint(covariant _CategoryBannerArtPainter oldDelegate) =>
      oldDelegate.category != category;
}

class _AppLogoPainter extends CustomPainter {
  const _AppLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // 1. Sweeping 3D filmstrip ribbon wrapping under and to the right.
    final ribbon = Path()
      ..moveTo(2.0 * s, 16.8 * s)
      ..cubicTo(
        5.5 * s,
        22.2 * s,
        16.8 * s,
        21.8 * s,
        21.2 * s,
        14.6 * s,
      )
      ..quadraticBezierTo(22.4 * s, 12.2 * s, 20.6 * s, 9.6 * s)
      ..lineTo(19.2 * s, 10.6 * s)
      ..quadraticBezierTo(20.4 * s, 12.4 * s, 19.4 * s, 14.2 * s)
      ..cubicTo(
        15.6 * s,
        19.8 * s,
        6.2 * s,
        20.2 * s,
        3.2 * s,
        15.6 * s,
      )
      ..close();

    // Filmstrip perforations along the bottom-right curve.
    final holes = Path();
    const holeCenters = [
      Offset(5.2, 18.2),
      Offset(7.9, 19.3),
      Offset(10.8, 19.7),
      Offset(13.8, 19.2),
      Offset(16.6, 17.8),
      Offset(19.0, 15.6),
      Offset(20.5, 12.8),
    ];
    for (final c in holeCenters) {
      holes.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx * s, c.dy * s),
            width: 1.5 * s,
            height: 1.3 * s,
          ),
          Radius.circular(0.25 * s),
        ),
      );
    }

    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.96),
          const Color(0xFFE9D5FF).withValues(alpha: 0.85),
        ],
      ).createShader(Rect.fromLTWH(2 * s, 9 * s, 20 * s, 13 * s));

    canvas.drawPath(
      Path.combine(PathOperation.difference, ribbon, holes),
      ribbonPaint,
    );

    // 2. Clapperboard body with cut-out play triangle.
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(4.6 * s, 8.6 * s, 13.6 * s, 8.6 * s),
          Radius.circular(2.0 * s),
        ),
      );
    final play = Path()
      ..moveTo(9.8 * s, 10.6 * s)
      ..lineTo(14.0 * s, 12.9 * s)
      ..lineTo(9.8 * s, 15.2 * s)
      ..close();
    canvas.drawPath(Path.combine(PathOperation.difference, body, play), paint);

    // 3. Open top clapper bar hinged on the left.
    canvas.save();
    canvas.translate(4.8 * s, 8.3 * s);
    canvas.rotate(-0.24);

    final topBar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, -3.2 * s, 13.8 * s, 3.0 * s),
          Radius.circular(1.3 * s),
        ),
      );
    final cutouts = Path();
    for (final x in [2.3, 5.7, 9.1]) {
      cutouts
        ..moveTo(x * s, -2.7 * s)
        ..lineTo((x + 1.5) * s, -2.7 * s)
        ..lineTo((x + 0.7) * s, -0.7 * s)
        ..lineTo((x - 0.8) * s, -0.7 * s)
        ..close();
    }
    canvas.drawPath(
      Path.combine(PathOperation.difference, topBar, cutouts),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FeatureItem {
  final IconData icon;
  final String title;
  final _Category category;
  final String subtitle;
  final Color color;
  final Widget screen;
  final String keywords;
  final ExportStatus Function(BuildContext) status;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.category,
    required this.subtitle,
    required this.color,
    required this.screen,
    required this.status,
    this.keywords = '',
  });
}

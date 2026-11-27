import 'package:path/path.dart' as path;
import '../../providers/base_provider.dart';
import '../../providers/merger_provider.dart';
import '../../providers/remove_audio_provider.dart';
import '../../providers/extract_mp3_provider.dart';
import '../../providers/splitter_provider.dart';
import '../../providers/compressor_provider.dart';
import '../../providers/trimmer_provider.dart';
import '../../providers/converter_provider.dart';
import '../../providers/speed_provider.dart';
import '../../providers/rotate_provider.dart';
import '../../providers/gif_provider.dart';
import '../../providers/frame_provider.dart';
import '../../providers/replace_audio_provider.dart';
import '../../providers/image/image_compress_provider.dart';
import '../../providers/image/image_resize_provider.dart';
import '../../providers/image/exact_size_provider.dart';
import '../../providers/image/image_convert_provider.dart';
import '../../providers/image/images_to_pdf_provider.dart';
import '../../providers/image/image_crop_provider.dart';
import '../../providers/image/image_rotate_provider.dart';
import '../../providers/image/strip_metadata_provider.dart';
import '../../providers/image/image_adjust_provider.dart';
import '../../providers/image/watermark_provider.dart';
import '../../providers/image/collage_provider.dart';
import '../../providers/image/image_frame_provider.dart';
import '../../providers/image/slideshow_provider.dart';
import '../../providers/image/passport_provider.dart';
import '../../providers/image/ocr_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../../widgets/feature_card.dart';
import '../merger/merger_screen.dart';
import '../remove_audio/remove_audio_screen.dart';
import '../extract_mp3/extract_mp3_screen.dart';
import '../splitter/splitter_screen.dart';
import '../compressor/compressor_screen.dart';
import '../trimmer/trimmer_screen.dart';
import '../converter/converter_screen.dart';
import '../speed/speed_screen.dart';
import '../rotate/rotate_screen.dart';
import '../gif/gif_screen.dart';
import '../frame/frame_screen.dart';
import '../replace_audio/replace_audio_screen.dart';
import '../image/image_compress_screen.dart';
import '../image/image_resize_screen.dart';
import '../image/exact_size_screen.dart';
import '../image/image_convert_screen.dart';
import '../image/images_to_pdf_screen.dart';
import '../image/image_crop_screen.dart';
import '../image/image_rotate_screen.dart';
import '../image/strip_metadata_screen.dart';
import '../image/image_adjust_screen.dart';
import '../image/watermark_screen.dart';
import '../image/collage_screen.dart';
import '../image/image_frame_screen.dart';
import '../image/slideshow_screen.dart';
import '../image/passport_screen.dart';
import '../image/ocr_screen.dart';
import '../settings/settings_screen.dart';

enum _Category {
  video('Video', Icons.movie_rounded),
  audio('Audio', Icons.music_note_rounded),
  image('Image', Icons.image_rounded);

  final String label;
  final IconData icon;
  const _Category(this.label, this.icon);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _Category _category = _Category.video;
  final _search = TextEditingController();
  String _query = '';
  final _visited = <_FeatureItem, ExportStatus>{};

  void _open(_FeatureItem item) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_visited.containsKey(item)) {
      setState(() => _visited[item] = item.status(context));
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => item.screen));
  }

  final PageController _pageController = PageController();

  @override
  void dispose() {
    _search.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: TextField(
              controller: _search,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search 27 video, audio & image tools...',
                hintStyle: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                isDense: true,
                filled: true,
                fillColor: colorScheme.surfaceContainerHigh,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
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
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.55),
                    width: 1.2,
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge(_visited.values.toList()),
            builder: (context, _) {
              final active = _visited.entries.where(
                (e) => e.value.state == ProcessingState.processing,
              );
              if (active.isEmpty) return const SizedBox.shrink();
              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.20,
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final e in active)
                      ListTile(
                        leading: const Icon(Icons.movie_creation_outlined),
                        title: Text(e.key.title),
                        subtitle: Text(
                          e.value.inputPath == null
                              ? 'Exporting'
                              : path.basename(e.value.inputPath!),
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text('${(e.value.progress * 100).floor()}%'),
                        onTap: () => _open(e.key),
                      ),
                  ],
                ),
              );
            },
          ),
          if (_query.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
              child: _buildCategorySelector(context),
            ),
          // PageView gives a smooth, finger-following swipe between tabs.
          Expanded(
            child: IndexedStack(
              index: _query.isEmpty ? 0 : 1,
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: _Category.values.length,
                  onPageChanged: (i) =>
                      setState(() => _category = _Category.values[i]),
                  itemBuilder: (context, i) =>
                      _buildPage(context, _Category.values[i]),
                ),
                if (_query.isNotEmpty) _searchResults(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchResults() {
    final words = _query.split(RegExp(r'\s+'));
    final items = _features.where((item) {
      final text =
          '${item.title} ${item.subtitle} ${item.category.label} ${item.keywords}'
              .toLowerCase();
      return words.every(text.contains);
    }).toList();
    return items.isEmpty
        ? const Center(child: Text('No matching tools'))
        : _grid(items);
  }

  Widget _buildPage(BuildContext context, _Category category) {
    final items = _features.where((f) => f.category == category).toList();
    if (items.isEmpty) return _ComingSoon(category: category);
    return _grid(items);
  }

  Widget _grid(List<_FeatureItem> items) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        12,
        6,
        12,
        16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.25,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildCard(context, items[index]),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: colorScheme.surface,
      centerTitle: false,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  colorScheme.tertiary,
                ],
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.movie_filter_rounded,
              color: colorScheme.onPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Media Toolkit Pro',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: colorScheme.onSurface,
                      ),
                ),
                Text(
                  'Offline studio · Video, audio & image',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.62),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Consumer<ThemeProvider>(
          builder: (context, theme, _) => IconButton(
            icon: Icon(
              theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () => theme.toggleDarkMode(!theme.isDark),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector(BuildContext context) {
    return SegmentedButton<_Category>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero,
      segments: [
        for (final c in _Category.values)
          ButtonSegment(value: c, label: Text(c.label), icon: Icon(c.icon)),
      ],
      selected: {_category},
      onSelectionChanged: (set) => _pageController.animateToPage(
        set.first.index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
    );
  }

  Widget _buildCard(BuildContext context, _FeatureItem feature) {
    return FeatureCard(
      icon: feature.icon,
      title: feature.title,
      subtitle: feature.subtitle,
      color: feature.color,
      onTap: () => _open(feature),
    );
  }

  late final List<_FeatureItem> _features = [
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
  ];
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

/// Shown on a tab that has no tools yet.
class _ComingSoon extends StatelessWidget {
  final _Category category;
  const _ComingSoon({required this.category});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 56,
              color: colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              '${category.label} tools are coming soon',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

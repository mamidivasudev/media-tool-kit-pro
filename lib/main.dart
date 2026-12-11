import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/services/ffmpeg_service.dart';
import 'core/services/file_service.dart';
import 'providers/theme_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/merger_provider.dart';
import 'providers/remove_audio_provider.dart';
import 'providers/extract_mp3_provider.dart';
import 'providers/splitter_provider.dart';
import 'providers/compressor_provider.dart';
import 'providers/trimmer_provider.dart';
import 'providers/converter_provider.dart';
import 'providers/speed_provider.dart';
import 'providers/rotate_provider.dart';
import 'providers/gif_provider.dart';
import 'providers/frame_provider.dart';
import 'providers/replace_audio_provider.dart';
import 'providers/image/image_compress_provider.dart';
import 'providers/image/image_resize_provider.dart';
import 'providers/image/exact_size_provider.dart';
import 'providers/image/image_convert_provider.dart';
import 'providers/image/images_to_pdf_provider.dart';
import 'providers/image/image_crop_provider.dart';
import 'providers/image/image_rotate_provider.dart';
import 'providers/image/strip_metadata_provider.dart';
import 'providers/image/image_adjust_provider.dart';
import 'providers/image/watermark_provider.dart';
import 'providers/image/collage_provider.dart';
import 'providers/image/image_frame_provider.dart';
import 'providers/image/slideshow_provider.dart';
import 'providers/image/passport_provider.dart';
import 'providers/image/ocr_provider.dart';
import 'providers/video_extra_providers.dart';
import 'providers/audio_providers.dart';
import 'providers/image/image_extra_providers.dart';
import 'providers/doc_providers.dart';
import 'providers/download_provider.dart';
import 'features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FFmpegService.instance.clearCache();
  await FileService.instance.clearPickedFiles();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => MergerProvider()),
        ChangeNotifierProvider(create: (_) => DownloadProvider()),
        ChangeNotifierProvider(create: (_) => RemoveAudioProvider()),
        ChangeNotifierProvider(create: (_) => ExtractMp3Provider()),
        ChangeNotifierProvider(create: (_) => SplitterProvider()),
        ChangeNotifierProvider(create: (_) => CompressorProvider()),
        ChangeNotifierProvider(create: (_) => TrimmerProvider()),
        ChangeNotifierProvider(create: (_) => ConverterProvider()),
        ChangeNotifierProvider(create: (_) => SpeedProvider()),
        ChangeNotifierProvider(create: (_) => RotateProvider()),
        ChangeNotifierProvider(create: (_) => GifProvider()),
        ChangeNotifierProvider(create: (_) => FrameProvider()),
        ChangeNotifierProvider(create: (_) => ReplaceAudioProvider()),
        ChangeNotifierProvider(create: (_) => ImageCompressProvider()),
        ChangeNotifierProvider(create: (_) => ImageResizeProvider()),
        ChangeNotifierProvider(create: (_) => ExactSizeProvider()),
        ChangeNotifierProvider(create: (_) => ImageConvertProvider()),
        ChangeNotifierProvider(create: (_) => ImagesToPdfProvider()),
        ChangeNotifierProvider(create: (_) => ImageCropProvider()),
        ChangeNotifierProvider(create: (_) => ImageRotateProvider()),
        ChangeNotifierProvider(create: (_) => StripMetadataProvider()),
        ChangeNotifierProvider(create: (_) => ImageAdjustProvider()),
        ChangeNotifierProvider(create: (_) => WatermarkProvider()),
        ChangeNotifierProvider(create: (_) => CollageProvider()),
        ChangeNotifierProvider(create: (_) => ImageFrameProvider()),
        ChangeNotifierProvider(create: (_) => SlideshowProvider()),
        ChangeNotifierProvider(create: (_) => PassportProvider()),
        ChangeNotifierProvider(create: (_) => OcrProvider()),
        ChangeNotifierProvider(create: (_) => VideoReverseProvider()),
        ChangeNotifierProvider(create: (_) => VideoToImagesProvider()),
        ChangeNotifierProvider(create: (_) => VideoCropProvider()),
        ChangeNotifierProvider(create: (_) => VideoWatermarkProvider()),
        ChangeNotifierProvider(create: (_) => VideoThumbnailProvider()),
        ChangeNotifierProvider(create: (_) => AddSubtitlesProvider()),
        ChangeNotifierProvider(create: (_) => VideoBlurProvider()),
        ChangeNotifierProvider(create: (_) => VideoResolutionProvider()),
        ChangeNotifierProvider(create: (_) => AudioTrimmerProvider()),
        ChangeNotifierProvider(create: (_) => AudioMergerProvider()),
        ChangeNotifierProvider(create: (_) => AudioCompressorProvider()),
        ChangeNotifierProvider(create: (_) => AudioConverterProvider()),
        ChangeNotifierProvider(create: (_) => RingtoneMakerProvider()),
        ChangeNotifierProvider(create: (_) => VolumeBoosterProvider()),
        ChangeNotifierProvider(create: (_) => AudioSpeedProvider()),
        ChangeNotifierProvider(create: (_) => AudioReverseProvider()),
        ChangeNotifierProvider(create: (_) => NoiseRemoverProvider()),
        ChangeNotifierProvider(create: (_) => VocalRemoverProvider()),
        ChangeNotifierProvider(create: (_) => ImageSketchProvider()),
        ChangeNotifierProvider(create: (_) => ImageBlurProvider()),
        ChangeNotifierProvider(create: (_) => ColourPickerProvider()),
        ChangeNotifierProvider(create: (_) => ImageStitchProvider()),
        ChangeNotifierProvider(create: (_) => BulkImageProvider()),
        ChangeNotifierProvider(create: (_) => ImageBase64Provider()),
        ChangeNotifierProvider(create: (_) => ExamPhotoProvider()),
        ChangeNotifierProvider(create: (_) => SignatureResizerProvider()),
        ChangeNotifierProvider(create: (_) => PhotoSignatureCombinerProvider()),
        ChangeNotifierProvider(create: (_) => ExactSizePdfProvider()),
        ChangeNotifierProvider(create: (_) => DocumentRedactionProvider()),
        ChangeNotifierProvider(create: (_) => IdCardCombinerProvider()),
      ],
      child: const VideoToolkitApp(),
    ),
  );
}

class VideoToolkitApp extends StatelessWidget {
  const VideoToolkitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'PocketEdit',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          builder: (context, child) {
            // Status bar icons must contrast with the current theme.
            final dark = Theme.of(context).brightness == Brightness.dark;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: dark ? Brightness.dark : Brightness.light,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const HomeScreen(),
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: const Color(0xFF7C3AED),
      brightness: brightness,
    );
    final colorScheme = isDark
        ? base.copyWith(
            primary: const Color(0xFF8B5CF6),
            surface: const Color(0xFF0E0B1A),
            surfaceContainerLowest: const Color(0xFF090712),
            surfaceContainerLow: const Color(0xFF161226),
            surfaceContainer: const Color(0xFF1D1833),
            surfaceContainerHigh: const Color(0xFF251F40),
            surfaceContainerHighest: const Color(0xFF2F2850),
          )
        : base.copyWith(
            primary: const Color(0xFF6D28D9),
            surface: const Color(0xFFF3EEFF),
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: const Color(0xFFFAF8FF),
            surfaceContainer: const Color(0xFFEDE7FE),
            surfaceContainerHigh: const Color(0xFFE4DBFC),
          );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

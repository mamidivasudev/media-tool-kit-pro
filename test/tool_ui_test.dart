import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_toolkit_pro/features/home/home_screen.dart';
import 'package:video_toolkit_pro/features/remove_audio/remove_audio_screen.dart';
import 'package:video_toolkit_pro/providers/base_provider.dart';
import 'package:video_toolkit_pro/providers/remove_audio_provider.dart';
import 'package:video_toolkit_pro/providers/theme_provider.dart';
import 'package:video_toolkit_pro/widgets/tool_widgets.dart';

class _Audio extends RemoveAudioProvider {
  bool active = false;
  @override
  ProcessingState get state =>
      active ? ProcessingState.processing : ProcessingState.idle;
  @override
  double get progress => 0.62;
  @override
  String get inputPath => 'holiday.mp4';

  void start() {
    active = true;
    notifyListeners();
  }
}

void main() {
  testWidgets('search across categories and reopen an active export', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final tool = _Audio();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<RemoveAudioProvider>.value(value: tool),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'mute');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove Audio'));
    await tester.pumpAndSettle();
    expect(find.byType(RemoveAudioScreen), findsOneWidget);
    tool.start();
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('62%'), findsOneWidget);
    await tester.tap(find.text('holiday.mp4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RemoveAudioScreen), findsOneWidget);
  });

  testWidgets('export action stays visible while settings scroll', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<RemoveAudioProvider>(
        create: (_) => RemoveAudioProvider(),
        child: MaterialApp(
          home: ToolScaffold<RemoveAudioProvider>(
            title: 'Split',
            infoIcon: Icons.content_cut,
            infoText: 'Choose clips',
            progressMessage: 'Exporting',
            primaryAction: (_, _) => const Text('Export 6 clips'),
            children: (_, _) => [
              for (var i = 0; i < 40; i++) ListTile(title: Text('Option $i')),
            ],
          ),
        ),
      ),
    );
    final action = find.text('Export 6 clips');
    final initial = tester.getCenter(action);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(action), initial);
  });
}

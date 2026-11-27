import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_toolkit_pro/widgets/gallery_save_button.dart';

void main() {
  testWidgets('percentage reaches 100 only after a successful save', (
    tester,
  ) async {
    final result = Completer<bool>();
    var saves = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GallerySaveButton(
            save: () {
              saves++;
              return result.future;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save to Gallery'));
    await tester.pump();
    expect(find.text('Saving 0%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Saving 90%'), findsOneWidget);
    await tester.tap(find.text('Saving 90%'));
    expect(saves, 1);
    result.complete(true);
    await tester.pump();
    for (var frame = 0; frame < 20 && find.text('Saving 100%').evaluate().isEmpty; frame++) { await tester.pump(const Duration(milliseconds: 16)); }
    expect(find.text('Saving 100%'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 130));
    expect(find.text('Saved to gallery!'), findsOneWidget);
  });

  testWidgets('failed save restores button and shows error', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GallerySaveButton(save: () async => false)),
      ),
    );
    await tester.tap(find.text('Save to Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save the file.'), findsOneWidget);
    expect(find.text('Save to Gallery'), findsOneWidget);
    expect(find.text('Saving 100%'), findsNothing);
  });
}

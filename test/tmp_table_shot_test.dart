import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kneerehab/core/state/app_state.dart';
import 'package:kneerehab/core/theme/app_theme.dart';
import 'package:kneerehab/data/app_spec.dart';
import 'package:kneerehab/features/report/report_page.dart';

void main() {
  testWidgets('table shot', (tester) async {
    final seeded = [
      for (var i = 0; i < 4; i++)
        {
          'date': DateTime(2026, 12, 10 + i).toIso8601String(),
          'values': {
            'pain': 3 + i,
            'bend': 105 + i * 5,
            'straighten': 4 + i,
            'swelling': 1,
            'confidence': 6 + i,
          },
          'note': '',
        }
    ];
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'en',
      'flags': '{}',
      'steps': <String>[],
      'entries': jsonEncode(seeded),
    });
    final state = AppState();
    await state.load();

    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        theme: buildTheme(spec),
        locale: const Locale('en'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: ReportPage(state: state),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async {
      final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 1.0);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      File('/downloads/kneerehab-report-table.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List() as Uint8List);
    });
  });
}

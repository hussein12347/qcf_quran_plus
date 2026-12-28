import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qcf_quran_plus/src/services/get_page.dart';
import 'package:qcf_quran_plus/src/widgets/quran_line.dart';
import 'package:qcf_quran_plus/src/widgets/quran_page/parsed_quran_data.dart';

void main() {
  testWidgets('a line shows its ayahs from right to left, in order', (
    tester,
  ) async {
    final pages = (GetPage()..getQuran(604)).staticPages;
    var checked = 0;

    // Al-Fatihah, the start of Al-Baqarah, and a page of short surahs.
    for (final page in [pages[0], pages[2], pages[599]]) {
      for (final line in page.lines) {
        if (line.ayahs.length < 2) continue;

        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: 380,
                child: QuranLine(
                  key: UniqueKey(),
                  parsedAyahs: parseLine(line, null),
                  pageNumber: page.pageNumber,
                ),
              ),
            ),
          ),
        );

        // One GestureDetector per ayah; read them by where they are drawn.
        final drawn = [
          for (final e
              in find
                  .descendant(
                    of: find.byType(QuranLine),
                    matching: find.byType(GestureDetector),
                  )
                  .evaluate())
            (
              x: tester.getCenter(find.byElementPredicate((o) => o == e)).dx,
              text: tester
                  .widget<RichText>(
                    find.descendant(
                      of: find.byElementPredicate((o) => o == e),
                      matching: find.byType(RichText),
                    ),
                  )
                  .text
                  .toPlainText(),
            ),
        ]..sort((a, b) => b.x.compareTo(a.x));

        final expected = [for (final ayah in line.ayahs) _glyphs(ayah.qcfData)];

        expect(
          [for (final d in drawn) _glyphs(d.text)],
          expected,
          reason: 'page ${page.pageNumber}',
        );
        checked++;
      }
    }
    expect(checked, greaterThan(10));
  });
}

/// The glyphs alone: spaces are drawn differently from how they are stored.
String _glyphs(String text) => text.replaceAll(RegExp(r'[\s\u200B]'), '');

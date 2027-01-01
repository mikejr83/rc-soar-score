import 'dart:io';

import 'package:flutter/services.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

/// Loads the app's fonts. Without them every letter is a full square, which
/// says nothing about whether a line fits on a phone.
Future<void> loadBrandFonts() async {
  const folder = '../../packages/soar_score_ui/assets/fonts';
  for (final (family, files) in [
    (
      BrandFonts.body,
      [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
      ].map((w) => 'archivo/Archivo-$w'),
    ),
    (
      BrandFonts.display,
      ['Bold', 'ExtraBold'].map((w) => 'league_spartan/LeagueSpartan-$w'),
    ),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        File('$folder/$file.ttf').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
}

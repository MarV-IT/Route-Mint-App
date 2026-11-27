import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';

void main() {
  // The trip screen shows this text on iPhone and Android alike, and
  // Apple's review guideline 2.3.10 asks an iPhone app not to name other
  // mobile platforms.
  test('the likely cause of a GPS gap names no mobile platform, in any '
      'language', () {
    for (final language in AppLanguage.values) {
      final text = AppStrings(language).likelyCauseGpsGap;
      for (final platform in ['Android', 'iOS', 'iPhone']) {
        expect(text, isNot(contains(platform)), reason: '$language');
      }
    }
  });
}

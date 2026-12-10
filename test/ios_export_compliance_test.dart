import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Without this key App Store Connect holds every uploaded build at
  // "Missing Compliance" until someone answers the encryption question by
  // hand. The value is the owner's declaration (given on 2026-12-10) that the
  // app uses no encryption beyond the exempt kinds, such as the system's own
  // HTTPS and Keychain. It has to be revisited if the app ever ships
  // encryption of its own.
  test('Info.plist declares that the app uses no non-exempt encryption', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final declarations = RegExp(
      r'<key>ITSAppUsesNonExemptEncryption</key>\s*<(true|false)/>',
    ).allMatches(plist).toList();

    expect(declarations, hasLength(1));
    expect(declarations.single.group(1), 'false');
  });
}

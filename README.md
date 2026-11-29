# MarV Route

Flutter application for recording trips, mileage, fuel and expenses, with PDF/CSV reports and Firebase account backup.

The main line is 1.0.4 (build 15), with native rating prompts and RevenueCat
Pro subscriptions. Android and iOS builds both carry a RevenueCat key, so Pro
comes only from a store subscription: a monthly and a yearly plan, each with a
7-day free trial for new subscribers. Android sells through Google Play. The
iOS purchase path has not run on a device yet and the App Store subscriptions
are not approved: until they are, an iPhone can only make test purchases
(sandbox or TestFlight). The version on the App Store is still 1.0.0
(build 8). Automatic trip detection is controlled from Home. For
store setup, iPhone testing and build instructions, see
[SUBSCRIPTIONS.md](SUBSCRIPTIONS.md).

## Development

- Flutter **3.47.2**, pinned in CI.
- Android **7.0 / API 24+**; compile/target API 36 with this SDK.
- iOS **15+**; native builds require macOS, Xcode and CocoaPods.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

On macOS, check native iOS compilation with `flutter build ios --release --no-codesign`. For a physical iPhone, open `ios/Runner.xcworkspace` and select your Apple development team and signing profile. The bundle identifier on both platforms is `com.marvroute.app`. The iOS target carries the Sign in with Apple entitlement (`ios/Runner/Runner.entitlements`), so the App ID needs that capability. CI compiles the iOS target without signing on a macOS runner (the build of `8bbb02d` succeeded). Sign in with Apple has not been built with signing or run on a Mac or an iPhone yet. Its button shows Apple's own logo artwork, copied unchanged from Apple Design Resources into `assets/sign_in_with_apple/`; `pubspec.yaml` bundles that folder into the iOS app only, and CI checks that the iOS app holds the files and the Android APK does not. The artwork is Apple's and stays under Apple's licence for Apple Design Resources.

Firebase initializes from `lib/firebase_options.dart`; Android also uses `android/app/google-services.json`. Keep these and `firebase.json` consistent when reconfiguring Firebase. Cloud access depends on the project's deployed authentication settings and Firestore rules. Sign-in uses Firebase Authentication: e-mail and password, Google, and on iOS Sign in with Apple. Each provider must be enabled in the Firebase console. Withdrawing Apple access when an account is deleted also needs the Services ID and OAuth code flow fields of the Apple provider; the owner steps are in [SUBSCRIPTIONS.md](SUBSCRIPTIONS.md).

Android release signing uses local `android/key.properties` when present. Without it, builds use a debug key for local/CI verification; store distribution requires release credentials.

## Legal and tax wording

- **Documents.** The Privacy Policy and Terms of Service live on marvroute.com (`LegalLinks`). The app links to them from the sign-in screen and from Profile → Privacy & Data, with `?lang=` so French and Ukrainian users get their own version. Keep the documents, the store data-safety forms and the app in step: change the policy first when the app starts collecting something new.
- **Location.** `requestLocationWithDisclosure` explains the use of location before the system prompt appears. Do not call `LocationPermissionService.checkAndRequest` directly from a screen.
- **Deduction.** Only the United States has a standard mileage rate a self-employed driver can deduct, so only US users see an amount, always labelled as an estimate (`TaxService.showsDeductionEstimate`). For Canada the app keeps the kilometer log and shows no amount: the CRA per-kilometre figures are employer allowance limits, not a deduction.
- **Licenses.** Profile → About → Open-source licenses shows the notices of the bundled packages.

CI checks analysis/tests, an Android release APK and an unsigned iOS release build. See [MOBILE_QA.md](MOBILE_QA.md) for device acceptance steps and verification limits.

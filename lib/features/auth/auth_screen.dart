import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/auth/auth_service.dart';
import '../../core/localization/app_strings.dart';
import '../../shared/widgets/legal_consent_notice.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.strings,
    required this.onContinueAsGuest,
    this.onAuthenticated,
    this.authService,
  });

  final AppStrings strings;
  final VoidCallback onContinueAsGuest;
  final VoidCallback? onAuthenticated;
  final AuthService? authService;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late final _authService = widget.authService ?? AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  /// True while the last action was the Apple or the Google button. Where
  /// those buttons come first, their progress and their error are shown
  /// next to them and not down by the e-mail form.
  bool _providerAction = false;

  /// Marks that progress line or error, so it can be scrolled into view.
  final _providerFeedbackKey = GlobalKey();

  /// On a short screen the place under the Apple and Google buttons can be
  /// below the edge. Their progress line and their error are brought into
  /// view, or a failed sign-in would seem to do nothing.
  void _revealProviderFeedback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final feedback = _providerFeedbackKey.currentContext;
      if (feedback == null) return;
      Scrollable.ensureVisible(
        feedback,
        duration: const Duration(milliseconds: 200),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validate() {
    final s = widget.strings;
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      return s.fillRequiredFields;
    }
    if (_passwordController.text.length < 6) return s.passwordTooShort;
    if (!_isLogin && _passwordController.text != _confirmController.text) {
      return s.passwordsDoNotMatch;
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    final error = _validate();
    if (error != null) {
      setState(() {
        _providerAction = false;
        _errorMessage = error;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _providerAction = false;
      _errorMessage = null;
    });
    try {
      if (_isLogin) {
        await _authService.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        await _authService.signUpWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
      if (!mounted) return;
      widget.onAuthenticated?.call();
      // Auth state change propagates through AuthGate's StreamBuilder.
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('[Auth] submit failed: ${e.code} ${e.message}');
      }
      if (!mounted) return;
      setState(() => _errorMessage = _mapError(e));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Auth] submit failed: $e');
      }
      if (!mounted) return;
      setState(
        () => _errorMessage = widget.strings.authenticationFailedTryAgain,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _providerAction = false;
        _errorMessage = widget.strings.fillRequiredFields;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _providerAction = false;
      _errorMessage = null;
    });
    try {
      await _authService.sendPasswordResetEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.strings.passwordResetSent)));
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('[Auth] password reset failed: ${e.code} ${e.message}');
      }
      if (!mounted) return;
      setState(() => _errorMessage = _mapError(e));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Auth] password reset failed: $e');
      }
      if (!mounted) return;
      setState(
        () => _errorMessage = widget.strings.authenticationFailedTryAgain,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _providerAction = true;
      _errorMessage = null;
    });
    _revealProviderFeedback();
    try {
      final result = await _authService.signInWithGoogle();
      if (!mounted || result == null) return;
      widget.onAuthenticated?.call();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _mapError(error, isProvider: true));
    } on GoogleSignInException catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = widget.strings.authenticationFailedTryAgain,
      );
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = widget.strings.authenticationFailedTryAgain,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _revealProviderFeedback();
      }
    }
  }

  Future<void> _handleAppleSignIn() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _providerAction = true;
      _errorMessage = null;
    });
    _revealProviderFeedback();
    try {
      final result = await _authService.signInWithApple();
      if (!mounted || result == null) return;
      widget.onAuthenticated?.call();
    } on FirebaseAuthException catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[Auth] Apple sign-in failed: ${error.code} ${error.message}',
        );
      }
      if (!mounted) return;
      setState(() => _errorMessage = _mapError(error, isProvider: true));
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[Auth] Apple sign-in failed: $error');
      }
      if (!mounted) return;
      setState(
        () => _errorMessage = widget.strings.authenticationFailedTryAgain,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _revealProviderFeedback();
      }
    }
  }

  /// [isProvider] marks Google and Apple sign-in, where a rejected
  /// credential has nothing to do with a password and a method that is
  /// switched off in Firebase is not the e-mail and password one.
  String _mapError(FirebaseAuthException e, {bool isProvider = false}) {
    final s = widget.strings;
    return switch (e.code) {
      'email-already-in-use' => s.authEmailAlreadyInUse,
      'invalid-email' => s.authInvalidEmail,
      'weak-password' => s.authWeakPassword,
      'wrong-password' => s.authWrongPassword,
      'invalid-credential' =>
        isProvider ? s.authenticationFailedTryAgain : s.authWrongPassword,
      'user-not-found' => s.authUserNotFound,
      'network-request-failed' => s.networkErrorCheckConnection,
      'too-many-requests' => s.authTooManyRequests,
      'operation-not-allowed' =>
        isProvider ? s.authSignInMethodUnavailable : s.authOperationNotAllowed,
      'account-exists-with-different-credential' => s.authUseExistingSignIn,
      _ => s.authenticationFailedTryAgain,
    };
  }

  void _switchMode(bool login) {
    setState(() {
      _isLogin = login;
      _providerAction = false;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Apple asks not to make people scroll to its button. Where it is
    // offered, the Apple and Google buttons come before the e-mail form.
    final providersFirst = _authService.supportsAppleSignIn;

    Widget errorText({Key? key}) => Text(
      _errorMessage!,
      key: key,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
    );

    final header = <Widget>[
      const SizedBox(height: 16),
      Icon(Icons.route, size: 56, color: cs.primary),
      const SizedBox(height: 8),
      Text(
        'MarV Route',
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: cs.primary,
        ),
      ),
      SizedBox(height: providersFirst ? 24 : 32),
    ];

    final form = <Widget>[
      // ── Mode toggle ──────────────────────────────────────────────────────
      Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: _isLoading ? null : () => _switchMode(true),
              style: TextButton.styleFrom(
                foregroundColor: _isLogin ? cs.primary : cs.onSurfaceVariant,
              ),
              child: Text(
                s.signIn,
                style: TextStyle(
                  fontWeight: _isLogin ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
          Expanded(
            child: TextButton(
              onPressed: _isLoading ? null : () => _switchMode(false),
              style: TextButton.styleFrom(
                foregroundColor: !_isLogin ? cs.primary : cs.onSurfaceVariant,
              ),
              child: Text(
                s.createAccount,
                style: TextStyle(
                  fontWeight: !_isLogin ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),

      // ── Email ────────────────────────────────────────────────────────────
      TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: s.email,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.email_outlined),
        ),
      ),
      const SizedBox(height: 12),

      // ── Password ─────────────────────────────────────────────────────────
      TextField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        decoration: InputDecoration(
          labelText: s.password,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.lock_outlined),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
      ),

      // ── Confirm password (register only) ─────────────────────────────────
      if (!_isLogin) ...[
        const SizedBox(height: 12),
        TextField(
          controller: _confirmController,
          obscureText: _obscureConfirm,
          decoration: InputDecoration(
            labelText: s.confirmPassword,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.lock_outlined),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
        ),
      ],

      // ── Forgot password (login only) ─────────────────────────────────────
      if (_isLogin)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isLoading ? null : _handleForgotPassword,
            child: Text(s.forgotPassword),
          ),
        )
      else
        const SizedBox(height: 12),
    ];

    // Offer the documents before any action that enters the app.
    final legal = <Widget>[
      LegalConsentNotice(strings: s),
      const SizedBox(height: 16),
    ];

    // ── Submit button ────────────────────────────────────────────────────
    // Apple asks that no other sign-in button is larger than its own, so
    // the two match where the Apple button shows.
    final submit = SizedBox(
      height: _authService.supportsAppleSignIn ? _AppleSignInButton.height : 48,
      child: FilledButton(
        onPressed: _isLoading ? null : _handleSubmit,
        child: _isLoading && !(providersFirst && _providerAction)
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(_isLogin ? s.signIn : s.createAccount),
      ),
    );

    final divider = Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            s.orDivider,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );

    final providers = <Widget>[
      // Apple asks for its button to be at least as prominent as any other
      // sign-in option, so it comes first.
      if (_authService.supportsAppleSignIn) ...[
        _AppleSignInButton(
          label: s.continueWithApple,
          onPressed: _isLoading ? null : _handleAppleSignIn,
        ),
        const SizedBox(height: 12),
      ],
      if (_authService.supportsGoogleSignIn) ...[
        OutlinedButton.icon(
          onPressed: _isLoading ? null : _handleGoogleSignIn,
          icon: Image.asset('assets/icons/google_g.png', width: 18, height: 18),
          label: Text(s.continueWithGoogle),
        ),
        const SizedBox(height: 12),
      ],
    ];

    // ── Continue without account ─────────────────────────────────────────
    final guest = OutlinedButton(
      onPressed: _isLoading ? null : widget.onContinueAsGuest,
      child: Text(s.continueWithoutAccount),
    );

    final children = providersFirst
        ? <Widget>[
            ...header,
            ...legal,
            ...providers,
            if (_providerAction && _isLoading) ...[
              LinearProgressIndicator(key: _providerFeedbackKey, minHeight: 2),
              const SizedBox(height: 10),
            ] else if (_providerAction && _errorMessage != null) ...[
              errorText(key: _providerFeedbackKey),
              const SizedBox(height: 12),
            ],
            divider,
            const SizedBox(height: 8),
            ...form,
            if (!_providerAction && _errorMessage != null) ...[
              errorText(),
              const SizedBox(height: 8),
            ],
            submit,
            const SizedBox(height: 12),
            guest,
            const SizedBox(height: 24),
          ]
        : <Widget>[
            ...header,
            ...form,
            if (_errorMessage != null) ...[
              errorText(),
              const SizedBox(height: 8),
            ],
            ...legal,
            submit,
            const SizedBox(height: 20),
            divider,
            const SizedBox(height: 16),
            ...providers,
            guest,
            const SizedBox(height: 24),
          ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A custom Sign in with Apple button made the way Apple describes for a
/// button with a logo and a title: Apple's own logo file as tall as the
/// button, an approved title at 43% of that height, black on light screens
/// and white on dark ones.
class _AppleSignInButton extends StatelessWidget {
  const _AppleSignInButton({required this.label, required this.onPressed});

  /// Apple's default height. Its PNG logo files are for this height only.
  static const double height = 44;

  /// Apple sizes the title at 43% of the button height.
  static const double titleSize = height * 0.43;

  /// Apple's medium logo file is this wide at [height]. The file already
  /// holds the space Apple wants around the logo, so it is shown whole,
  /// neither cropped nor scaled, and nothing is added above or below it.
  static const double logoWidth = 31;

  /// Apple asks for at least 8% of the button's width after the title. The
  /// logo and title stay centred, so the same share is kept on both sides.
  static const double sideMargin = 0.08;

  /// Apple's files come with their own background: the white logo sits on
  /// black and the black logo on white, matching the two button colours.
  /// pubspec.yaml bundles this folder into the iOS app only.
  static const String whiteLogo =
      'assets/sign_in_with_apple/siwa_logo_white.png';
  static const String blackLogo =
      'assets/sign_in_with_apple/siwa_logo_black.png';

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? Colors.white : Colors.black;
    final foreground = dark ? Colors.black : Colors.white;
    final focusColor = Theme.of(context).colorScheme.primary;
    // The logo file is opaque, so the button keeps its own colour while it
    // is switched off and the whole button fades instead. A press or focus
    // highlight would show the file's edges for the same reason, so keyboard
    // focus is marked with a line around the button instead. Apple allows a
    // stroke on the bezel of a custom button.
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: FilledButton(
        onPressed: onPressed,
        style:
            FilledButton.styleFrom(
              backgroundColor: background,
              foregroundColor: foreground,
              disabledBackgroundColor: background,
              disabledForegroundColor: foreground,
              overlayColor: Colors.transparent,
              minimumSize: const Size.fromHeight(height),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.standard,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? BorderSide(
                        color: focusColor,
                        width: 2,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      )
                    : null,
              ),
            ),
        child: FractionallySizedBox(
          widthFactor: 1 - 2 * sideMargin,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                dark ? blackLogo : whiteLogo,
                width: logoWidth,
                height: height,
                excludeFromSemantics: true,
              ),
              // The proportions are fixed, so the title does not follow the
              // text size setting. It shrinks only when the button is too
              // narrow for it.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

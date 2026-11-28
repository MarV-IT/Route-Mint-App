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
      setState(() => _errorMessage = error);
      return;
    }
    setState(() {
      _isLoading = true;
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
      setState(() => _errorMessage = widget.strings.fillRequiredFields);
      return;
    }
    setState(() {
      _isLoading = true;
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
      _errorMessage = null;
    });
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleAppleSignIn() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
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
      if (mounted) setState(() => _isLoading = false);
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
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Icon(Icons.route, size: 56, color: cs.primary),
                  const SizedBox(height: 8),
                  Text(
                    'MarV Route',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Mode toggle ──────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: _isLoading
                              ? null
                              : () => _switchMode(true),
                          style: TextButton.styleFrom(
                            foregroundColor: _isLogin
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          child: Text(
                            s.signIn,
                            style: TextStyle(
                              fontWeight: _isLogin
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextButton(
                          onPressed: _isLoading
                              ? null
                              : () => _switchMode(false),
                          style: TextButton.styleFrom(
                            foregroundColor: !_isLogin
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          child: Text(
                            s.createAccount,
                            style: TextStyle(
                              fontWeight: !_isLogin
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Email ────────────────────────────────────────────────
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

                  // ── Password ─────────────────────────────────────────────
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
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                  ),

                  // ── Confirm password (register only) ─────────────────────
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
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                        ),
                      ),
                    ),
                  ],

                  // ── Forgot password (login only) ──────────────────────────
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

                  // ── Error message ────────────────────────────────────────
                  if (_errorMessage != null) ...[
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: cs.error),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Offer the documents before any action that enters the app.
                  LegalConsentNotice(strings: s),
                  const SizedBox(height: 16),

                  // ── Submit button ────────────────────────────────────────
                  // Apple asks that no other sign-in button is larger than
                  // its own, so the two match where the Apple button shows.
                  SizedBox(
                    height: _authService.supportsAppleSignIn
                        ? _AppleSignInButton.height
                        : 48,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _handleSubmit,
                      child: _isLoading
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
                  ),
                  const SizedBox(height: 20),

                  // ── Divider ───────────────────────────────────────────────
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          s.orDivider,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Apple asks for its button to be at least as prominent as
                  // any other sign-in option, so it comes first.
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
                      icon: Image.asset(
                        'assets/icons/google_g.png',
                        width: 18,
                        height: 18,
                      ),
                      label: Text(s.continueWithGoogle),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── Continue without account ──────────────────────────────
                  OutlinedButton(
                    onPressed: _isLoading ? null : widget.onContinueAsGuest,
                    child: Text(s.continueWithoutAccount),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A custom Sign in with Apple button: an approved title, black on light
/// backgrounds and white on dark ones, Apple's default height, and the
/// title sized to that height the way the system button does.
///
/// One rule is still open. Apple allows only its own logo artwork (Apple
/// Design Resources) on a custom button, and the logo here is the Material
/// icon. Replace it when the artwork is in assets/icons; SUBSCRIPTIONS.md
/// has the owner step.
class _AppleSignInButton extends StatelessWidget {
  const _AppleSignInButton({required this.label, required this.onPressed});

  /// Apple's default height. Its PNG logo files fit this height only.
  static const double height = 44;

  /// Apple sizes the title at 43% of the button height.
  static const double titleSize = height * 0.43;

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: dark ? Colors.white : Colors.black,
        foregroundColor: dark ? Colors.black : Colors.white,
        minimumSize: const Size.fromHeight(height),
      ),
      // The proportions are fixed, so the title does not follow the text
      // size setting. It shrinks only when the button is too narrow.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.apple, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

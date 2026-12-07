import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart';

const _googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

Widget buildGoogleSignInButton({
  required ValueChanged<String> onIdToken,
  required bool signUp,
}) => _GoogleSignInButton(onIdToken: onIdToken, signUp: signUp);

class _GoogleSignInButton extends StatefulWidget {
  final ValueChanged<String> onIdToken;
  final bool signUp;

  const _GoogleSignInButton({required this.onIdToken, required this.signUp});

  @override
  State<_GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<_GoogleSignInButton> {
  StreamSubscription<GoogleSignInAuthenticationEvent>? _subscription;
  String? _error;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (_googleClientId.isEmpty) {
      setState(() => _error = 'Google sign-in needs GOOGLE_CLIENT_ID in Netlify.');
      return;
    }
    try {
      final google = GoogleSignIn.instance;
      await google.initialize(clientId: _googleClientId);
      _subscription = google.authenticationEvents.listen(
        (event) {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            final idToken = event.user.authentication.idToken;
            if (idToken == null || idToken.isEmpty) {
              setState(() => _error = 'Google did not return an ID token.');
              return;
            }
            widget.onIdToken(idToken);
          }
        },
        onError: (Object error) {
          if (mounted) {
            setState(() => _error = 'Google sign-in failed. Please try again.');
          }
        },
      );
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Google sign-in could not be initialized.');
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          _error!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
        ),
      );
    }
    if (!_ready) {
      return const SizedBox(
        height: 44,
        child: Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    return SizedBox(
      height: 44,
      child: Center(
        child: renderButton(
          configuration: GSIButtonConfiguration(
            minimumWidth: 280,
            text: widget.signUp
                ? GSIButtonText.signupWith
                : GSIButtonText.signinWith,
          ),
        ),
      ),
    );
  }
}

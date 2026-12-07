import 'package:flutter/material.dart';

import 'google_sign_in_button_stub.dart'
    if (dart.library.js_interop) 'google_sign_in_button_web.dart' as platform;

class GoogleSignInButton extends StatelessWidget {
  final ValueChanged<String> onIdToken;
  final bool signUp;

  const GoogleSignInButton({
    super.key,
    required this.onIdToken,
    this.signUp = false,
  });

  @override
  Widget build(BuildContext context) => platform.buildGoogleSignInButton(
    onIdToken: onIdToken,
    signUp: signUp,
  );
}

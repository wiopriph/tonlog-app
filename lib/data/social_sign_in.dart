import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import 'account.dart';

final socialSignInProvider = Provider<SocialSignIn>((ref) => SocialSignIn(ref.watch(supabaseProvider)));

/// Sign-in with Google and Apple: the phone gives a token, Supabase checks it and opens the session.
class SocialSignIn {
  const SocialSignIn(this._client);

  final SupabaseClient _client;

  // The Google library is set up once per run, so its nonce lives as long as the run.
  static final String _googleNonce = _newNonce();
  static Future<void>? _googleSetup;

  static String _newNonce() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(32, (_) => random.nextInt(256)));
  }

  // The provider puts the hash into the token; Supabase gets the nonce itself and compares.
  static String _hashed(String nonce) => sha256.convert(utf8.encode(nonce)).toString();

  /// False when the person closed the window without choosing an account.
  Future<bool> withGoogle() async {
    final setup = _googleSetup ??= GoogleSignIn.instance.initialize(
      clientId: defaultTargetPlatform == TargetPlatform.iOS ? AppConfig.googleIosClientId : null,
      serverClientId: AppConfig.googleWebClientId,
      nonce: _hashed(_googleNonce),
    );
    try {
      await setup;
    } on Object {
      _googleSetup = null;
      rethrow;
    }
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return false;
      }
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthException('The provider returned no token');
    }
    await _client.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: idToken, nonce: _googleNonce);
    return true;
  }

  /// False when the person closed the window.
  Future<bool> withApple() async {
    final nonce = _newNonce();
    final AuthorizationCredentialAppleID credential;
    try {
      credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: _hashed(nonce),
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        return false;
      }
      rethrow;
    }
    final idToken = credential.identityToken;
    if (idToken == null) {
      throw const AuthException('The provider returned no token');
    }
    final response = await _client.auth.signInWithIdToken(provider: OAuthProvider.apple, idToken: idToken, nonce: nonce);
    await _saveAppleName(response.user?.id, credential);
    return true;
  }

  // Apple gives the name only at the first sign-in and not inside the token, so it is saved here.
  Future<void> _saveAppleName(String? userId, AuthorizationCredentialAppleID credential) async {
    final name = [credential.givenName, credential.familyName].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
    if (userId == null || name.isEmpty) {
      return;
    }
    try {
      await _client.from('profiles').update({'display_name': name.length > 80 ? name.substring(0, 80) : name}).eq('id', userId);
    } on Object {
      // The name can be set later in the settings.
    }
  }

  /// So that the next sign-in asks which Google account to use.
  static Future<void> forgetGoogle() async {
    if (_googleSetup == null) {
      return;
    }
    try {
      await GoogleSignIn.instance.signOut();
    } on Object {
      // Nothing depends on it: the Supabase session is what signs the person in.
    }
  }
}

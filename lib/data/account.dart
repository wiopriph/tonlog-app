import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'social_sign_in.dart';

class Profile {
  const Profile({required this.id, required this.displayName, this.uiLocale});

  factory Profile.fromRow(Map<String, dynamic> row) {
    return Profile(id: row['id'] as String, displayName: row['display_name'] as String? ?? '', uiLocale: row['ui_locale'] as String?);
  }

  final String id;
  final String displayName;
  final String? uiLocale;
}

class Company {
  const Company({required this.id, required this.name, required this.currencyCode, required this.currencyMinorUnit, required this.timeZone, required this.row});

  factory Company.fromRow(Map<String, dynamic> row) {
    return Company(
      id: row['id'] as String,
      name: row['name'] as String,
      currencyCode: row['currency_code'] as String,
      currencyMinorUnit: (row['currency_minor_unit'] as num).toInt(),
      timeZone: row['time_zone'] as String,
      row: row,
    );
  }

  final String id;
  final String name;
  final String currencyCode;
  final int currencyMinorUnit;
  final String timeZone;

  /// The whole row: later stages read the opening money from it.
  final Map<String, dynamic> row;

  /// Payments and debts are counted from this day; null until the owner sets it.
  String? get trackingStartOn => row['tracking_start_on'] as String?;

  /// Null means the owner has not named the money at the start, which is not the same as zero.
  int? get openingCashMinor => (row['opening_cash_minor'] as num?)?.toInt();

  String get openingCashNote => row['opening_cash_note'] as String? ?? '';
}

class Membership {
  const Membership({required this.id, required this.companyId, required this.role, required this.status});

  factory Membership.fromRow(Map<String, dynamic> row) {
    return Membership(id: row['id'] as String, companyId: row['company_id'] as String, role: row['role'] as String, status: row['status'] as String);
  }

  final String id;
  final String companyId;
  final String role;
  final String status;
}

/// The signed-in user with the profile and, once it is created, the company.
class Account {
  const Account({required this.userId, this.email, this.profile, this.membership, this.company});

  final String userId;
  final String? email;
  final Profile? profile;
  final Membership? membership;
  final Company? company;

  bool get isOwner => membership?.role == 'owner';
}

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final accountProvider = AsyncNotifierProvider<AccountController, Account?>(AccountController.new);

const _refreshAfter = Duration(minutes: 5);

/// Loads the account in the same order as useAccount of the web cabinet. Null means there is no session.
class AccountController extends AsyncNotifier<Account?> {
  DateTime? _loadedAt;

  SupabaseClient get _client => ref.read(supabaseProvider);

  @override
  Future<Account?> build() async {
    final subscription = _client.auth.onAuthStateChange.listen((change) {
      // A revoked or expired session: back to the sign-in screen.
      if (change.event == AuthChangeEvent.signedOut && state.value != null) {
        _loadedAt = null;
        state = const AsyncData(null);
      }
    });
    ref.onDispose(subscription.cancel);
    return _load();
  }

  Future<Map<String, dynamic>?> _fetchMembership(String userId) {
    return _client.from('company_members').select().eq('user_id', userId).neq('status', 'revoked').maybeSingle();
  }

  Future<Account?> _load() async {
    final session = _client.auth.currentSession;
    if (session == null) {
      _loadedAt = null;
      return null;
    }
    final userId = session.user.id;
    final profileRow = await _client.from('profiles').select().eq('id', userId).maybeSingle();

    var membershipRow = await _fetchMembership(userId);
    if (membershipRow != null && membershipRow['status'] == 'invited') {
      await _client.rpc('accept_invitation');
      membershipRow = await _fetchMembership(userId);
    }

    Map<String, dynamic>? companyRow;
    if (membershipRow != null && membershipRow['status'] == 'active') {
      companyRow = await _client.from('companies').select().eq('id', membershipRow['company_id'] as String).maybeSingle();
    }

    _loadedAt = DateTime.now();
    return Account(
      userId: userId,
      email: session.user.email,
      profile: profileRow == null ? null : Profile.fromRow(profileRow),
      membership: companyRow == null || membershipRow == null ? null : Membership.fromRow(membershipRow),
      company: companyRow == null ? null : Company.fromRow(companyRow),
    );
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  /// Called on navigation: the loaded account is kept for five minutes, then read again in the background.
  Future<void> refreshIfStale() async {
    final loadedAt = _loadedAt;
    if (state.isLoading || loadedAt == null || DateTime.now().difference(loadedAt) < _refreshAfter) {
      return;
    }
    _loadedAt = DateTime.now();
    final fresh = await AsyncValue.guard(_load);
    // A failed background refresh keeps what is on screen; the next screen load reports the problem itself.
    if (fresh.hasValue) {
      state = fresh;
    }
  }

  /// After the settings are saved: reads the account again without leaving the screen.
  Future<void> refresh() async {
    final fresh = await AsyncValue.guard(_load);
    if (fresh.hasValue) {
      state = fresh;
    }
  }

  /// After the account is deleted on the server: there is nobody to sign out there, only the local session to drop.
  Future<void> forgetSession() async {
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } on Object {
      // The session of a deleted account is useless either way.
    }
    _loadedAt = null;
    state = const AsyncData(null);
  }

  Future<void> signOut() async {
    await SocialSignIn.forgetGoogle();
    try {
      await _client.auth.signOut();
    } on AuthException {
      // The local session is cleared even when the server cannot be reached.
    }
    _loadedAt = null;
    state = const AsyncData(null);
  }
}

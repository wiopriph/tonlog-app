import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../logic/errors.dart';
import '../logic/settings.dart';
import 'account.dart';

enum InviteOutcome { added, invited }

final settingsDataProvider = Provider<SettingsData>((ref) => SettingsData(ref.watch(supabaseProvider)));

/// Settings and members: the same requests as the web cabinet makes.
class SettingsData {
  const SettingsData(this._client);

  final SupabaseClient _client;

  /// The database refuses a currency change once amounts exist.
  Future<bool> hasAmounts(String companyId) async {
    final data = await _client.rpc<Object?>('company_has_amounts', params: {'p_company_id': companyId});
    return data == true;
  }

  Future<void> saveCompany(String companyId, Map<String, Object?> values) async {
    await _client.from('companies').update(values).eq('id', companyId);
  }

  Future<void> saveProfile(String profileId, {required String displayName, required String locale}) async {
    await _client.from('profiles').update({'display_name': displayName, 'ui_locale': locale}).eq('id', profileId);
  }

  Future<List<Member>> members(String companyId) async {
    final rows = await _client
        .from('company_members')
        .select('id, user_id, role, status, invited_email, created_at, profile:profiles!company_members_user_id_fkey(display_name)')
        .eq('company_id', companyId)
        .order('created_at', ascending: true);
    return [for (final row in rows) Member.fromRow(row)];
  }

  // Sending the email needs the secret key, so the invitation goes through the server of the site.
  Future<InviteOutcome> invite(String email) async {
    final token = _client.auth.currentSession?.accessToken ?? '';
    final http.Response response;
    try {
      response = await http
          .post(
            AppConfig.inviteUrl,
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 30));
    } on Object {
      throw const SiteException(null);
    }
    final Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw const SiteException(null);
    }
    final answer = body is Map<String, dynamic> ? body : const <String, dynamic>{};
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SiteException(answer['statusMessage'] as String?);
    }
    return answer['outcome'] == 'added' ? InviteOutcome.added : InviteOutcome.invited;
  }

  /// Deletes the sign-in; the only owner loses the company too and names it to confirm.
  Future<void> deleteAccount({String companyName = ''}) async {
    final token = _client.auth.currentSession?.accessToken ?? '';
    final http.Response response;
    try {
      response = await http
          .post(
            AppConfig.deleteAccountUrl,
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode({'companyName': companyName}),
          )
          .timeout(const Duration(seconds: 60));
    } on Object {
      throw const SiteException(null);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      Object? body;
      try {
        body = jsonDecode(response.body);
      } on FormatException {
        body = null;
      }
      throw SiteException(body is Map<String, dynamic> ? body['statusMessage'] as String? : null);
    }
  }

  Future<void> revoke(String memberId) async {
    await _client.rpc<Object?>('revoke_member', params: {'p_member_id': memberId});
  }
}

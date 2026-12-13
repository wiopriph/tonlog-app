import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/dashboard.dart';
import '../logic/period.dart';
import 'account.dart';

/// A week the home screen asks the Work tab to show; the Work screen takes it and clears it.
class WorkWeekRequest extends Notifier<String?> {
  @override
  String? build() => null;

  void ask(String monday) => state = monday;

  void clear() => state = null;
}

final workWeekRequestProvider = NotifierProvider<WorkWeekRequest, String?>(WorkWeekRequest.new);

final dashboardDataProvider = Provider<DashboardData>((ref) => DashboardData(ref.watch(supabaseProvider)));

/// The home screen: the same requests as the web cabinet makes.
class DashboardData {
  const DashboardData(this._client);

  final SupabaseClient _client;

  Future<DashboardSummary> summary(Period period) async {
    final data = await _client.rpc<Map<String, dynamic>>('dashboard_summary', params: {'p_from': period.from, 'p_to': period.to});
    return DashboardSummary.fromJson(data);
  }

  Future<bool> hasMachines() async {
    final rows = await _client.from('equipment').select('id').limit(1);
    return rows.isNotEmpty;
  }
}

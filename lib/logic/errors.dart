import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/app_localizations.dart';
import '../l10n/text_lookups.dart';

/// An error answered by the server of the site: the code comes in statusMessage.
class SiteException implements Exception {
  const SiteException(this.code);

  final String? code;
}

/// The code an error carries: Auth errors have a code, database functions raise the code as the message.
String? errorCode(Object? error) {
  final candidates = switch (error) {
    AuthException() => [error.code, error.message],
    PostgrestException() => [error.message, error.code],
    StorageException() => [error.message],
    SiteException() => [error.code],
    String() => [error],
    _ => const <String?>[],
  };
  for (final candidate in candidates) {
    if (candidate != null && candidate != 'unknown' && _isKnown(candidate)) {
      return candidate;
    }
  }
  return null;
}

/// The translated text of an error; anything unknown gets the general one.
String errorText(AppLocalizations texts, Object? error) {
  final code = errorCode(error);
  return (code == null ? null : errorsText(texts, code)) ?? texts.errorsUnknown;
}

bool _isKnown(String code) => _codePattern.hasMatch(code) && _knownCodes.contains(code);

final _codePattern = RegExp(r'^[a-z_]+$');

// KNOWN_ERROR_CODES of the web cabinet (app/utils/errors.ts).
const _knownCodes = <String>{
  'invalid_credentials',
  'email_not_confirmed',
  'weak_password',
  'same_password',
  'over_email_send_rate_limit',
  'over_request_rate_limit',
  'otp_expired',
  'provider_disabled',
  'not_authenticated',
  'already_has_company',
  'invalid_time_zone',
  'not_owner',
  'invalid_email',
  'cannot_invite_self',
  'user_has_company',
  'already_member',
  'member_not_found',
  'invite_failed',
  'invalid_aliases',
  'equipment_not_found',
  'work_date_in_future',
  'invalid_intervals',
  'intervals_overlap',
  'incomplete_work_entry',
  'invalid_work_entry',
  'day_minutes_exceeded',
  'contact_exists',
  'contact_not_found',
  'repair_not_found',
  'expense_not_found',
  'date_in_future',
  'invalid_repair_dates',
  'expense_amount_required',
  'fuel_liters_required',
  'contact_required_for_unpaid',
  'expense_has_payments',
  'invalid_attachment',
  'too_many_attachments',
  'currency_locked',
  'payment_not_found',
  'payment_party_required',
  'payment_before_start',
  'expense_already_paid',
  'payment_expense_mismatch',
  'start_date_required',
  'start_after_payments',
  'employee_exists',
  'employee_not_found',
  'daily_rate_required',
  'timesheet_amount_required',
  'timesheet_note_required',
  'invalid_week',
  'order_not_found',
  'order_in_use',
  'invalid_order_dates',
  'invalid_order_rates',
  'charge_not_found',
  'invalid_charge',
  'charge_equipment_required',
  'invalid_charge_period',
  'charge_rate_required',
  'charge_quantity_required',
  'charge_amount_required',
  'charge_reason_required',
  'work_entry_not_chargeable',
  'work_entry_charged',
  'payment_order_mismatch',
};

import 'company_form.dart';
import 'dates.dart';
import 'money.dart';
import 'validation.dart';

enum SettingsProblem { required, tooLong, date, dateInFuture, startDateRequired, signedAmount }

/// The profile part of the settings: the name is required and short.
Map<String, SettingsProblem> profileProblems(String displayName) {
  final name = displayName.trim();
  if (name.isEmpty) {
    return {'displayName': SettingsProblem.required};
  }
  return name.length > 80 ? {'displayName': SettingsProblem.tooLong} : {};
}

/// The start of tracking: a date not in the future, and money only together with the date.
Map<String, SettingsProblem> startProblems({required String startDate, required String openingCashText, required String today, required int minorUnit}) {
  final problems = <String, SettingsProblem>{};
  final openingCash = openingCashText.trim();
  if (startDate.isNotEmpty && !isIsoDate(startDate)) {
    problems['startDate'] = SettingsProblem.date;
  } else if (startDate.compareTo(today) > 0) {
    problems['startDate'] = SettingsProblem.dateInFuture;
  } else if (startDate.isEmpty && openingCash.isNotEmpty) {
    problems['startDate'] = SettingsProblem.startDateRequired;
  }
  if (openingCash.isNotEmpty && parseSignedAmountInput(openingCash, minorUnit) == null) {
    problems['openingCash'] = SettingsProblem.signedAmount;
  }
  return problems;
}

/// A manager sees the company as it is and changes only the profile.
Map<String, SettingsProblem> settingsProblems({
  required bool isOwner,
  required String name,
  required String currencyCode,
  required String timeZone,
  required String startDate,
  required String openingCashText,
  required String displayName,
  required String today,
  required int minorUnit,
}) {
  final company = <String, SettingsProblem>{};
  if (isOwner) {
    for (final entry in validateCompanyForm(name: name, currencyCode: currencyCode, timeZone: timeZone).entries) {
      company[entry.key] = entry.value == FieldProblem.required ? SettingsProblem.required : SettingsProblem.tooLong;
    }
    company.addAll(startProblems(startDate: startDate, openingCashText: openingCashText, today: today, minorUnit: minorUnit));
  }
  return {...company, ...profileProblems(displayName)};
}

/// Empty means the amount is unknown, which is not the same as zero.
int? openingCashMinor(String text, int minorUnit) => text.trim().isEmpty ? null : parseSignedAmountInput(text, minorUnit);

enum MemberState { owner, manager, invited, revoked }

/// One row of company_members with the name from the profile.
class Member {
  const Member({required this.id, required this.userId, required this.role, required this.status, required this.createdAt, this.invitedEmail, this.displayName});

  factory Member.fromRow(Map<String, dynamic> row) {
    final profile = row['profile'] as Map<String, dynamic>?;
    return Member(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      role: row['role'] as String,
      status: row['status'] as String,
      createdAt: row['created_at'] as String,
      invitedEmail: row['invited_email'] as String?,
      displayName: profile?['display_name'] as String?,
    );
  }

  final String id;
  final String userId;
  final String role;
  final String status;
  final String createdAt;
  final String? invitedEmail;
  final String? displayName;

  bool get _hasName => (displayName ?? '').isNotEmpty;

  String get name => _hasName ? displayName! : invitedEmail ?? '';

  /// The email is a second line only under a name: without a name it is already the title.
  String? get emailDetail => _hasName && (invitedEmail ?? '').isNotEmpty ? invitedEmail : null;

  MemberState get state {
    if (status == 'invited') {
      return MemberState.invited;
    }
    if (status == 'revoked') {
      return MemberState.revoked;
    }
    return role == 'owner' ? MemberState.owner : MemberState.manager;
  }

  /// The owner and a member whose access is already revoked have no actions.
  bool get canBeRevoked => role != 'owner' && status != 'revoked';

  bool get canBeInvitedAgain => canBeRevoked && status == 'invited';
}

/// The email as it is sent to the server; null when it is not an email.
String? inviteEmail(String text) {
  final email = text.trim().toLowerCase();
  return isValidEmail(email) ? email : null;
}

/// The owner deletes the account only when nobody else still has access to the company.
bool hasOtherMembers(List<Member> members, String ownUserId) {
  return members.any((member) => member.userId != ownUserId && member.status != 'revoked');
}

/// The typed confirmation against the company name, as the database compares them.
bool isSameCompanyName(String typed, String companyName) => typed.trim().toLowerCase() == companyName.trim().toLowerCase();

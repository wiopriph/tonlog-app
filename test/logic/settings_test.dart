import 'package:flutter_test/flutter_test.dart';
import 'package:tonlog/logic/settings.dart';

Map<String, SettingsProblem> check({
  bool isOwner = true,
  String name = 'Samui Machines',
  String currencyCode = 'THB',
  String timeZone = 'Asia/Bangkok',
  String startDate = '2026-11-01',
  String openingCash = '',
  String displayName = 'Somchai',
}) {
  return settingsProblems(
    isOwner: isOwner,
    name: name,
    currencyCode: currencyCode,
    timeZone: timeZone,
    startDate: startDate,
    openingCashText: openingCash,
    displayName: displayName,
    today: '2026-12-13',
    minorUnit: 2,
  );
}

Member member({String role = 'manager', String status = 'active', String? email, String? name}) {
  return Member(id: 'one', userId: 'user', role: role, status: status, createdAt: '2026-12-01T08:00:00Z', invitedEmail: email, displayName: name);
}

void main() {
  test('a filled form has no problems', () {
    expect(check(), isEmpty);
    expect(check(startDate: '', openingCash: ''), isEmpty);
    expect(check(openingCash: '-1,500.50'), isEmpty);
    expect(check(openingCash: '0'), isEmpty);
  });

  test('the profile name is required and short', () {
    expect(check(displayName: '  '), {'displayName': SettingsProblem.required});
    expect(check(displayName: 'a' * 81), {'displayName': SettingsProblem.tooLong});
    expect(check(displayName: 'a' * 80), isEmpty);
  });

  test('the company fields are checked for the owner', () {
    expect(check(name: ''), {'name': SettingsProblem.required});
    expect(check(name: 'a' * 121), {'name': SettingsProblem.tooLong});
    expect(check(currencyCode: 'XXX'), {'currencyCode': SettingsProblem.required});
    expect(check(timeZone: ''), {'timeZone': SettingsProblem.required});
  });

  test('the start date is a real date not in the future', () {
    expect(check(startDate: '2026-13-40'), {'startDate': SettingsProblem.date});
    expect(check(startDate: '2026-12-14'), {'startDate': SettingsProblem.dateInFuture});
    expect(check(startDate: '2026-12-13'), isEmpty);
  });

  test('money at the start needs the start date', () {
    expect(check(startDate: '', openingCash: '5000'), {'startDate': SettingsProblem.startDateRequired});
  });

  test('money at the start is a signed amount', () {
    expect(check(openingCash: 'abc'), {'openingCash': SettingsProblem.signedAmount});
    expect(check(openingCash: '10.123'), {'openingCash': SettingsProblem.signedAmount});
  });

  test('a manager is checked only for the profile', () {
    expect(check(isOwner: false, name: '', timeZone: '', startDate: '2027-01-01', openingCash: 'abc'), isEmpty);
    expect(check(isOwner: false, displayName: ''), {'displayName': SettingsProblem.required});
  });

  test('empty money at the start is unknown, zero is zero', () {
    expect(openingCashMinor('', 2), isNull);
    expect(openingCashMinor('  ', 2), isNull);
    expect(openingCashMinor('0', 2), 0);
    expect(openingCashMinor('-1500.5', 2), -150050);
  });

  test('a member is named by the profile, else by the invited email', () {
    expect(member(name: 'Nok', email: 'nok@example.com').name, 'Nok');
    expect(member(name: 'Nok', email: 'nok@example.com').emailDetail, 'nok@example.com');
    expect(member(email: 'nok@example.com').name, 'nok@example.com');
    expect(member(email: 'nok@example.com').emailDetail, isNull);
    expect(member(name: '', email: 'nok@example.com').name, 'nok@example.com');
    expect(member(name: 'Nok').emailDetail, isNull);
  });

  test('the state of a member comes from the status, then from the role', () {
    expect(member(role: 'owner').state, MemberState.owner);
    expect(member().state, MemberState.manager);
    expect(member(status: 'invited').state, MemberState.invited);
    expect(member(status: 'revoked').state, MemberState.revoked);
  });

  test('only a manager with access can be revoked or invited again', () {
    expect(member(role: 'owner').canBeRevoked, isFalse);
    expect(member().canBeRevoked, isTrue);
    expect(member().canBeInvitedAgain, isFalse);
    expect(member(status: 'invited').canBeRevoked, isTrue);
    expect(member(status: 'invited').canBeInvitedAgain, isTrue);
    expect(member(status: 'revoked').canBeRevoked, isFalse);
    expect(member(status: 'revoked').canBeInvitedAgain, isFalse);
  });

  test('other members block deleting the account until their access is revoked', () {
    final owner = Member(id: 'own', userId: 'me', role: 'owner', status: 'active', createdAt: '2026-12-01T08:00:00Z');
    expect(hasOtherMembers([owner], 'me'), isFalse);
    expect(hasOtherMembers([owner, member(status: 'revoked')], 'me'), isFalse);
    expect(hasOtherMembers([owner, member()], 'me'), isTrue);
    expect(hasOtherMembers([owner, member(status: 'invited')], 'me'), isTrue);
  });

  test('the typed company name is compared without case and outer spaces', () {
    expect(isSameCompanyName('  superman demo ', 'Superman Demo'), isTrue);
    expect(isSameCompanyName('Superman', 'Superman Demo'), isFalse);
    expect(isSameCompanyName('', 'Superman Demo'), isFalse);
  });

  test('the invited email is trimmed and lowered', () {
    expect(inviteEmail('  Partner@Example.com '), 'partner@example.com');
    expect(inviteEmail('partner'), isNull);
    expect(inviteEmail(''), isNull);
  });
}

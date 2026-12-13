import '../l10n/l10n.dart';
import 'formats.dart';
import 'payments.dart';

/// The first line of a payment row: the party, or the purchase for a payment without one.
String paymentTitle(AppLocalizations texts, Payment payment, {String? partyName, String? expenseText, bool isPartyHidden = false}) {
  if (isPartyHidden) {
    return payment.isOut ? texts.paymentsOut : texts.paymentsIn;
  }
  return partyName ?? expenseText ?? texts.paymentsNoParty;
}

/// The second line: the date, the purchase when the title is the party, and the notes.
String paymentDetails(AppLocalizations texts, String locale, Payment payment, {String? expenseText, bool isPartyHidden = false}) {
  final hasPartyTitle = isPartyHidden || payment.contactId != null || payment.employeeId != null;
  return [
    formatWorkDate(locale, payment.paymentDate, hasDay: true, month: MonthStyle.short),
    if (hasPartyTitle) ?expenseText,
    if (payment.isAuto) texts.paymentsFromExpense,
    payment.description,
    payment.reference,
  ].where((part) => part.isNotEmpty).join(' · ');
}

/// A change of money with its sign: '+17,000', '-500', and zero without a sign.
String signedAmount(String Function(int amountMinor) format, int amountMinor) => '${amountMinor > 0 ? '+' : ''}${format(amountMinor)}';

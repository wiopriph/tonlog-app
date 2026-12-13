import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../logic/dates.dart';
import '../logic/formats.dart';
import 'account.dart';

/// Money in the currency of the company and the language of the screen, as useMoney in the web cabinet.
class Money {
  const Money({required this.locale, required this.currencyCode, required this.minorUnit});

  final String locale;
  final String currencyCode;
  final int minorUnit;

  String format(int amountMinor) => formatMoney(locale, amountMinor, currencyCode: currencyCode, minorUnit: minorUnit);
}

Money moneyOf(BuildContext context, WidgetRef ref) {
  final company = ref.watch(accountProvider).value?.company;
  return Money(locale: context.localeCode, currencyCode: company?.currencyCode ?? 'THB', minorUnit: company?.currencyMinorUnit ?? 2);
}

/// Today in the time zone of the company.
String companyToday(WidgetRef ref) => todayInTimeZone(ref.read(accountProvider).value?.company?.timeZone ?? 'UTC');

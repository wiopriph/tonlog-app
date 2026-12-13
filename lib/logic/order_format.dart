import '../l10n/app_localizations.dart';
import '../l10n/text_lookups.dart';
import 'formats.dart';
import 'orders.dart';

/// '฿1,000 per hour'; the method alone while the price is not agreed. amount is the formatted rate.
String formatRate(AppLocalizations texts, String method, String? amount) {
  if (amount == null) {
    return pricingMethodsText(texts, method) ?? method;
  }
  return switch (method) {
    'hourly' => texts.pricingRatesHourly(amount),
    'daily' => texts.pricingRatesDaily(amount),
    'weekly' => texts.pricingRatesWeekly(amount),
    'per_trip' => texts.pricingRatesPerTrip(amount),
    _ => texts.pricingRatesFixed(amount),
  };
}

/// '1.5 h', '0.333 week', '12 trips'.
String formatQuantity(AppLocalizations texts, String locale, String method, double quantity) {
  final count = formatNumber(locale, quantity);
  return switch (method) {
    'hourly' => texts.pricingQuantitiesHourly(count),
    'daily' => pricingQuantitiesDailyText(texts, quantity, count),
    'weekly' => pricingQuantitiesWeeklyText(texts, quantity, count),
    'per_trip' => pricingQuantitiesPerTripText(texts, quantity, count),
    _ => texts.pricingQuantitiesFixed,
  };
}

String rateLabel(AppLocalizations texts, String method) {
  return switch (method) {
    'hourly' => texts.chargeFormRateLabelsHourly,
    'daily' => texts.chargeFormRateLabelsDaily,
    'weekly' => texts.chargeFormRateLabelsWeekly,
    'per_trip' => texts.chargeFormRateLabelsPerTrip,
    _ => texts.chargeFormRateLabelsFixed,
  };
}

String methodHelp(AppLocalizations texts, String method) {
  return switch (method) {
    'daily' => texts.orderFormMethodHelpDaily,
    'weekly' => texts.orderFormMethodHelpWeekly,
    'per_trip' => texts.orderFormMethodHelpPerTrip,
    'fixed' => texts.orderFormMethodHelpFixed,
    _ => texts.orderFormMethodHelpHourly,
  };
}

/// '7 Dec' for one day, '7 Dec - 13 Dec' for several.
String chargePeriod(String locale, Charge charge) {
  final from = formatWorkDate(locale, charge.periodFrom, hasDay: true, month: MonthStyle.short);
  if (charge.periodFrom == charge.periodTo) {
    return from;
  }
  return '$from - ${formatWorkDate(locale, charge.periodTo, hasDay: true, month: MonthStyle.short)}';
}

/// The order when several are listed, else the machine; a charge without a machine is named by its note.
String chargeTitle(AppLocalizations texts, Charge charge, {String? orderTitle, String? machineName}) {
  return orderTitle ?? machineName ?? (charge.description.isNotEmpty ? charge.description : (pricingMethodsText(texts, charge.pricingMethod) ?? charge.pricingMethod));
}

/// The second line of a charge row. machineName is passed only when the title is the order.
String chargeDetails(AppLocalizations texts, String locale, Charge charge, {required String title, String? machineName}) {
  return [
    chargePeriod(locale, charge),
    ?machineName,
    charge.pricingMethod == fixedMethod ? texts.pricingMethodsFixed : formatQuantity(texts, locale, charge.pricingMethod, charge.quantity),
    if (charge.description != title) charge.description,
  ].where((part) => part.isNotEmpty).join(' · ');
}

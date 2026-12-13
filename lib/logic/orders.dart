import 'dates.dart';
import 'equipment.dart';
import 'money.dart';

const pricingMethods = ['hourly', 'daily', 'weekly', 'per_trip', 'fixed'];
const fixedMethod = 'fixed';
// A machine of an order is paid by what it does; a fixed price belongs to the whole order.
const machinePricingMethods = ['hourly', 'daily', 'weekly', 'per_trip'];

const roundingSteps = [0, 15, 30, 60];
const defaultRoundingStep = 30;

const orderActive = 'active';
const orderCompleted = 'completed';

// A paid week is six working days.
const _weekDays = 6;

class Order {
  const Order({
    required this.id,
    required this.contactId,
    this.title = '',
    this.place = '',
    this.pricingMethod = 'hourly',
    this.unitPriceMinor,
    this.roundingStepMinutes = defaultRoundingStep,
    this.termsText = '',
    this.startsOn,
    this.endsOn,
    this.status = orderActive,
  });

  factory Order.fromRow(Map<String, dynamic> row) {
    return Order(
      id: row['id'] as String,
      contactId: row['contact_id'] as String,
      title: row['title'] as String? ?? '',
      place: row['place'] as String? ?? '',
      pricingMethod: row['pricing_method'] as String? ?? 'hourly',
      unitPriceMinor: (row['unit_price_minor'] as num?)?.toInt(),
      roundingStepMinutes: (row['rounding_step_minutes'] as num?)?.toInt() ?? defaultRoundingStep,
      termsText: row['terms_text'] as String? ?? '',
      startsOn: row['starts_on'] as String?,
      endsOn: row['ends_on'] as String?,
      status: row['status'] as String? ?? orderActive,
    );
  }

  final String id;
  final String contactId;
  final String title;
  final String place;
  final String pricingMethod;

  /// The price of one unit; for a fixed price, the agreed total. Null while the price is not agreed.
  final int? unitPriceMinor;
  final int roundingStepMinutes;
  final String termsText;
  final String? startsOn;
  final String? endsOn;
  final String status;

  bool get isCompleted => status == orderCompleted;
  bool get isFixed => pricingMethod == fixedMethod;
}

/// The method and the rate of one machine inside an order.
class OrderRate {
  const OrderRate({required this.orderId, required this.equipmentId, required this.pricingMethod, this.unitPriceMinor});

  factory OrderRate.fromRow(Map<String, dynamic> row) {
    return OrderRate(
      orderId: row['order_id'] as String,
      equipmentId: row['equipment_id'] as String,
      pricingMethod: row['pricing_method'] as String? ?? 'hourly',
      unitPriceMinor: (row['unit_price_minor'] as num?)?.toInt(),
    );
  }

  final String orderId;
  final String equipmentId;
  final String pricingMethod;
  final int? unitPriceMinor;
}

/// One row of the order_balances view; a negative balance is an advance from the client.
class OrderBalance {
  const OrderBalance({required this.orderId, this.chargedMinor = 0, this.receivedMinor = 0, this.balanceMinor = 0, this.unchargedCount = 0});

  factory OrderBalance.fromRow(Map<String, dynamic> row) {
    return OrderBalance(
      orderId: row['order_id'] as String,
      chargedMinor: (row['charged_minor'] as num?)?.toInt() ?? 0,
      receivedMinor: (row['received_minor'] as num?)?.toInt() ?? 0,
      balanceMinor: (row['balance_minor'] as num?)?.toInt() ?? 0,
      unchargedCount: (row['uncharged_count'] as num?)?.toInt() ?? 0,
    );
  }

  final String orderId;
  final int chargedMinor;
  final int receivedMinor;
  final int balanceMinor;
  final int unchargedCount;
}

class Charge {
  const Charge({
    required this.id,
    required this.orderId,
    required this.periodFrom,
    required this.periodTo,
    required this.chargeDate,
    required this.pricingMethod,
    required this.amountMinor,
    this.contactId,
    this.equipmentId,
    this.quantity = 1,
    this.unitPriceMinor,
    this.reason = '',
    this.description = '',
    this.needsReview = false,
  });

  factory Charge.fromRow(Map<String, dynamic> row) {
    return Charge(
      id: row['id'] as String,
      orderId: row['order_id'] as String,
      contactId: row['contact_id'] as String?,
      equipmentId: row['equipment_id'] as String?,
      periodFrom: row['period_from'] as String,
      periodTo: row['period_to'] as String,
      chargeDate: row['charge_date'] as String,
      pricingMethod: row['pricing_method'] as String? ?? fixedMethod,
      quantity: (row['quantity'] as num?)?.toDouble() ?? 1,
      unitPriceMinor: (row['unit_price_minor'] as num?)?.toInt(),
      amountMinor: (row['amount_minor'] as num?)?.toInt() ?? 0,
      reason: row['reason'] as String? ?? '',
      description: row['description'] as String? ?? '',
      needsReview: row['needs_review'] as bool? ?? false,
    );
  }

  final String id;
  final String orderId;
  final String? contactId;
  final String? equipmentId;
  final String periodFrom;
  final String periodTo;
  final String chargeDate;
  final String pricingMethod;
  final double quantity;
  final int? unitPriceMinor;
  final int amountMinor;
  final String reason;
  final String description;
  final bool needsReview;
}

typedef Pricing = ({String method, int? unitPriceMinor});

/// The machine's own rate in the order, or the method and rate of the order itself.
/// A fixed price order has no rates by machine.
Pricing pricingFor(Order order, List<OrderRate> rates, String? equipmentId) {
  if (!order.isFixed) {
    for (final rate in rates) {
      if (rate.orderId == order.id && rate.equipmentId == equipmentId) {
        return (method: rate.pricingMethod, unitPriceMinor: rate.unitPriceMinor);
      }
    }
  }
  return (method: order.pricingMethod, unitPriceMinor: order.unitPriceMinor);
}

typedef ChargeCalculation = ({double quantity, int amountMinor});

double roundQuantity(double quantity) => (quantity * 1000).round() / 1000;

/// Time is charged by the hour, trips by the trip; days, weeks and a fixed price take any work.
bool fitsMethod(WorkEntry entry, String method) {
  if (method == 'hourly') {
    return entry.kind == 'time';
  }
  return method == 'per_trip' ? entry.kind == 'trips' : true;
}

/// The same rules as charge_calculation in the database, which has the last word when a charge is saved.
/// The amount comes from the exact fraction: 2 days of a 12 000 week are 4 000, not 0.333 x 12 000.
ChargeCalculation calculateCharge(String method, List<WorkEntry> entries, int unitPriceMinor, int roundingStep) {
  final minutesByDate = <String, int>{};
  var trips = 0;
  for (final entry in entries) {
    minutesByDate[entry.workDate] = (minutesByDate[entry.workDate] ?? 0) + (entry.netMinutes ?? 0);
    trips += entry.tripCount ?? 0;
  }
  final dates = minutesByDate.length;
  switch (method) {
    case 'hourly':
      var minutes = 0;
      for (final dayMinutes in minutesByDate.values) {
        minutes += roundingStep > 0 ? (dayMinutes / roundingStep).ceil() * roundingStep : dayMinutes;
      }
      return (quantity: roundQuantity(minutes / 60), amountMinor: (minutes * unitPriceMinor / 60).round());
    case 'daily':
      return (quantity: dates.toDouble(), amountMinor: dates * unitPriceMinor);
    case 'weekly':
      return (quantity: roundQuantity(dates / _weekDays), amountMinor: (dates * unitPriceMinor / _weekDays).round());
    case 'per_trip':
      return (quantity: trips.toDouble(), amountMinor: trips * unitPriceMinor);
    default:
      return (quantity: 1, amountMinor: 0);
  }
}

final _quantityPattern = RegExp(r'^\d{1,9}(\.\d{0,3})?$');

/// '1.5', '0,333', '12' -> a positive number with up to three decimals. Null when the text is not one.
double? parseQuantityInput(String text) {
  final cleaned = text.trim().replaceFirst(',', '.');
  if (!_quantityPattern.hasMatch(cleaned)) {
    return null;
  }
  final quantity = double.tryParse(cleaned.endsWith('.') ? cleaned.substring(0, cleaned.length - 1) : cleaned);
  return quantity != null && quantity > 0 ? quantity : null;
}

/// 2.0 -> '2', 1.5 -> '1.5': the text a quantity field is filled with.
String quantityInputText(double quantity) {
  return quantity == quantity.truncateToDouble() ? quantity.toInt().toString() : quantity.toString();
}

int sumCharges(Iterable<Charge> charges) {
  var total = 0;
  for (final charge in charges) {
    total += charge.needsReview ? 0 : charge.amountMinor;
  }
  return total;
}

/// For a fixed price: how much of the agreed total is not charged yet. Null for other orders.
int? contractLeft(Order order, int chargedMinor) {
  final total = order.unitPriceMinor;
  if (!order.isFixed || total == null || total == 0) {
    return null;
  }
  return total - chargedMinor;
}

/// What the database puts in when the title of an order is left empty.
String suggestedOrderTitle(String? contactName, String place) {
  return [?contactName, place.trim()].where((part) => part.isNotEmpty).join(', ');
}

String cappedAtToday(String isoDate, String today) => isoDate.compareTo(today) > 0 ? today : isoDate;

/// A quantity typed by hand is still multiplied by the rate until the amount is typed too.
int proposedAmountMinor({required bool isQuantityManual, required double? quantity, required int? unitPriceMinor, required ChargeCalculation calculation}) {
  if (isQuantityManual && quantity != null) {
    return (quantity * (unitPriceMinor ?? 0)).round();
  }
  return calculation.amountMinor;
}

/// Whether the numbers differ from what the ticked work gives: such a charge needs a reason.
bool isChargeByHand({required double? quantity, required int? amountMinor, required ChargeCalculation calculation}) {
  return quantity != calculation.quantity || amountMinor != calculation.amountMinor;
}

/// What a new charge opens with: the oldest uncharged work of the order, unless the link names the machine and the dates.
typedef ChargeDraft = ({String? equipmentId, String? from, String? to, int? amountMinor});

/// uncharged is the clarified uncharged work of the order, the oldest first.
ChargeDraft chargeDraft({
  required Order order,
  required int chargedMinor,
  required List<WorkEntry> uncharged,
  String? equipmentId,
  String? from,
  String? to,
}) {
  final draftEquipmentId = equipmentId ?? (uncharged.isEmpty ? null : uncharged.first.equipmentId);
  final dates = [
    for (final entry in uncharged)
      if (entry.equipmentId == draftEquipmentId) entry.workDate,
  ];
  final left = contractLeft(order, chargedMinor) ?? 0;
  return (
    equipmentId: draftEquipmentId,
    from: isIsoDate(from) ? from : (dates.isEmpty ? null : dates.first),
    to: isIsoDate(to) ? to : (dates.isEmpty ? null : dates.last),
    amountMinor: left > 0 ? left : null,
  );
}

/// Work that can go into a charge of the order: not charged elsewhere, of this order or of none.
List<WorkEntry> chargeableEntries(List<WorkEntry> entries, {required String orderId, String? ownChargeId}) {
  return [
    for (final entry in entries)
      if ((entry.chargeId == null || entry.chargeId == ownChargeId) && (entry.orderId == null || entry.orderId == orderId)) entry,
  ];
}

/// One proposed charge of the week: the uncharged work of one machine for one order.
class ProposalGroup {
  const ProposalGroup({required this.order, required this.equipmentId, required this.method, required this.unitPriceMinor, required this.entries});

  final Order order;
  final String equipmentId;
  final String method;
  final int? unitPriceMinor;
  final List<WorkEntry> entries;

  String get key => '${order.id}|$equipmentId';

  /// A row without a rate is not ticked until the rate is typed.
  bool get hasRate => unitPriceMinor != null && unitPriceMinor != 0;

  ChargeCalculation calculation(int unitPriceMinor) => calculateCharge(method, entries, unitPriceMinor, order.roundingStepMinutes);
}

/// clearEntries is the uncharged work of the week without entries to clarify, in the order it is shown.
List<ProposalGroup> proposalGroups({required List<WorkEntry> clearEntries, required List<Order> orders, required List<OrderRate> rates}) {
  final ordersById = {for (final order in orders) order.id: order};
  final entriesByKey = <String, List<WorkEntry>>{};
  for (final entry in clearEntries) {
    final order = ordersById[entry.orderId];
    if (order == null || order.isFixed || !fitsMethod(entry, pricingFor(order, rates, entry.equipmentId).method)) {
      continue;
    }
    entriesByKey.putIfAbsent('${order.id}|${entry.equipmentId}', () => []).add(entry);
  }
  return [
    for (final groupEntries in entriesByKey.values)
      () {
        final first = groupEntries.first;
        final order = ordersById[first.orderId]!;
        final pricing = pricingFor(order, rates, first.equipmentId);
        return ProposalGroup(order: order, equipmentId: first.equipmentId, method: pricing.method, unitPriceMinor: pricing.unitPriceMinor, entries: groupEntries);
      }(),
  ];
}

typedef ManualOrder = ({Order order, int count});

/// What the week cannot charge by itself: active fixed prices with something left,
/// and work that does not fit the method of its machine. chargedMinor maps an order id to what is charged.
List<ManualOrder> manualOrders({
  required List<WorkEntry> clearEntries,
  required List<ProposalGroup> proposals,
  required List<Order> orders,
  required Map<String, int> chargedMinor,
}) {
  final proposedIds = {
    for (final proposal in proposals)
      for (final entry in proposal.entries) entry.id,
  };
  final counts = <String, int>{};
  for (final entry in clearEntries) {
    final orderId = entry.orderId;
    if (orderId != null && !proposedIds.contains(entry.id)) {
      counts[orderId] = (counts[orderId] ?? 0) + 1;
    }
  }
  final result = <ManualOrder>[];
  for (final order in orders) {
    final left = contractLeft(order, chargedMinor[order.id] ?? 0);
    // Work of a fixed price that is charged in full has nothing left to charge.
    if ((left ?? 1) <= 0) {
      continue;
    }
    if (counts.containsKey(order.id) || (!order.isCompleted && left != null)) {
      result.add((order: order, count: counts[order.id] ?? 0));
    }
  }
  return result;
}

enum ChargeProblem { equipmentRequired, invalidPeriod, date, dateInFuture, rateRequired, quantityRequired, amount, reasonRequired }

enum ChargeField { equipmentId, periodTo, chargeDate, unitPrice, quantity, amount, reason }

/// The checks of the charge form, in the order of the web form.
Map<ChargeField, ChargeProblem> chargeProblems({
  required String method,
  required String? equipmentId,
  required String periodFrom,
  required String periodTo,
  required String chargeDate,
  required String today,
  required String unitPriceText,
  required String quantityText,
  required String amountText,
  required String reason,
  required ChargeCalculation calculation,
  required int minorUnit,
}) {
  final isFixed = method == fixedMethod;
  final quantity = parseQuantityInput(quantityText);
  final amountMinor = parseAmountInput(amountText, minorUnit);
  final isByHand = !isFixed && (quantity != null || amountMinor != null) && isChargeByHand(quantity: quantity, amountMinor: amountMinor, calculation: calculation);
  return {
    if (!isFixed && (equipmentId == null || equipmentId.isEmpty)) ChargeField.equipmentId: ChargeProblem.equipmentRequired,
    if (!isChargePeriodValid(periodFrom, periodTo)) ChargeField.periodTo: ChargeProblem.invalidPeriod,
    if (!isIsoDate(chargeDate))
      ChargeField.chargeDate: ChargeProblem.date
    else if (chargeDate.compareTo(today) > 0)
      ChargeField.chargeDate: ChargeProblem.dateInFuture,
    if (!isFixed && parseAmountInput(unitPriceText, minorUnit) == null) ChargeField.unitPrice: ChargeProblem.rateRequired,
    if (!isFixed && quantity == null) ChargeField.quantity: ChargeProblem.quantityRequired,
    if (amountMinor == null) ChargeField.amount: ChargeProblem.amount,
    if (isByHand && reason.trim().isEmpty) ChargeField.reason: ChargeProblem.reasonRequired,
  };
}

bool isChargePeriodValid(String periodFrom, String periodTo) {
  return isIsoDate(periodFrom) && isIsoDate(periodTo) && periodFrom.compareTo(periodTo) <= 0;
}

/// The first thing that stops a row of the week from being charged; null when the row is ready.
ChargeProblem? proposalProblem({
  required String unitPriceText,
  required String quantityText,
  required String amountText,
  required String reason,
  required ChargeCalculation calculation,
  required int minorUnit,
}) {
  final quantity = parseQuantityInput(quantityText);
  final amountMinor = parseAmountInput(amountText, minorUnit);
  if (parseAmountInput(unitPriceText, minorUnit) == null) {
    return ChargeProblem.rateRequired;
  }
  if (quantity == null) {
    return ChargeProblem.quantityRequired;
  }
  if (amountMinor == null) {
    return ChargeProblem.amount;
  }
  final isByHand = isChargeByHand(quantity: quantity, amountMinor: amountMinor, calculation: calculation);
  return isByHand && reason.trim().isEmpty ? ChargeProblem.reasonRequired : null;
}

enum OrderProblem { required, amount, invalidDates }

typedef OrderRateInput = ({String? equipmentId, String unitPriceText});

/// The checks of the order form, in the order of the web form. Rate rows are named 'rates.0.equipmentId', 'rates.0.unitPrice'.
Map<String, OrderProblem> orderProblems({
  required String? contactId,
  required String method,
  required String unitPriceText,
  required String startsOn,
  required String endsOn,
  required List<OrderRateInput> rates,
  required int minorUnit,
}) {
  final problems = <String, OrderProblem>{
    if (contactId == null || contactId.isEmpty) 'contactId': OrderProblem.required,
    if (unitPriceText.trim().isNotEmpty && parseAmountInput(unitPriceText, minorUnit) == null) 'unitPrice': OrderProblem.amount,
    if (startsOn.isNotEmpty && endsOn.isNotEmpty && endsOn.compareTo(startsOn) < 0) 'endsOn': OrderProblem.invalidDates,
  };
  if (method != fixedMethod) {
    for (var index = 0; index < rates.length; index++) {
      final rate = rates[index];
      if (rate.equipmentId == null || rate.equipmentId!.isEmpty) {
        problems['rates.$index.equipmentId'] = OrderProblem.required;
      }
      if (rate.unitPriceText.trim().isNotEmpty && parseAmountInput(rate.unitPriceText, minorUnit) == null) {
        problems['rates.$index.unitPrice'] = OrderProblem.amount;
      }
    }
  }
  return problems;
}

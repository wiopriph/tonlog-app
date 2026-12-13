import 'package:flutter_test/flutter_test.dart';
import 'package:tonlog/logic/equipment.dart';
import 'package:tonlog/logic/orders.dart';

var _nextId = 0;

WorkEntry _time(String workDate, int minutes, {String equipmentId = 'm1', String? orderId = 'o1', String? chargeId, bool needsReview = false}) {
  return WorkEntry(
    id: 'w${_nextId++}',
    equipmentId: equipmentId,
    workDate: workDate,
    kind: 'time',
    netMinutes: minutes,
    orderId: orderId,
    chargeId: chargeId,
    needsReview: needsReview,
  );
}

WorkEntry _trips(String workDate, int count, {String equipmentId = 'm1', String? orderId = 'o1'}) {
  return WorkEntry(id: 'w${_nextId++}', equipmentId: equipmentId, workDate: workDate, kind: 'trips', tripCount: count, orderId: orderId);
}

Order _order(String id, String method, {int? price, int step = 30, String status = orderActive}) {
  return Order(id: id, contactId: 'c1', title: id, pricingMethod: method, unitPriceMinor: price, roundingStepMinutes: step, status: status);
}

void main() {
  group('calculateCharge', () {
    test('hourly: 140 minutes of one date round up to 2.5 hours', () {
      expect(calculateCharge('hourly', [_time('2026-12-07', 140)], 100000, 30), (quantity: 2.5, amountMinor: 250000));
    });

    test('PR-01: 40 + 40 minutes of one date and one order give 1.5 hours and 1 500', () {
      final entries = [_time('2026-12-07', 40), _time('2026-12-07', 40)];
      expect(calculateCharge('hourly', entries, 100000, 30), (quantity: 1.5, amountMinor: 150000));
    });

    test('hourly: each date is rounded by itself, two dates of 40 minutes give 2 hours', () {
      final entries = [_time('2026-12-07', 40), _time('2026-12-08', 40)];
      expect(calculateCharge('hourly', entries, 100000, 30), (quantity: 2.0, amountMinor: 200000));
    });

    test('hourly without rounding: 140 minutes are 2.333 hours and 233 333', () {
      expect(calculateCharge('hourly', [_time('2026-12-07', 140)], 100000, 0), (quantity: 2.333, amountMinor: 233333));
    });

    test('PR-07: 60 minutes by 1 000 an hour are calculated as 1 hour and 1 000', () {
      expect(calculateCharge('hourly', [_time('2026-12-07', 60)], 100000, 30), (quantity: 1.0, amountMinor: 100000));
    });

    test('daily: entries of three dates are three days, two entries of one date are one day', () {
      final entries = [_time('2026-12-07', 60), _time('2026-12-07', 30), _trips('2026-12-08', 2), _time('2026-12-09', 10)];
      expect(calculateCharge('daily', entries, 500000, 30), (quantity: 3.0, amountMinor: 1500000));
    });

    test('weekly: two dates are 0.333 of a week and the amount comes from the exact fraction', () {
      final entries = [_time('2026-12-07', 60), _time('2026-12-08', 60)];
      expect(calculateCharge('weekly', entries, 1200000, 30), (quantity: 0.333, amountMinor: 400000));
    });

    test('PR-03: machine A for two days and B for four days of a 12 000 week give 4 000 and 8 000', () {
      final first = [for (final day in ['07', '08']) _time('2026-12-$day', 480)];
      final second = [for (final day in ['09', '10', '11', '12']) _time('2026-12-$day', 480, equipmentId: 'm2')];
      expect(calculateCharge('weekly', first, 1200000, 30), (quantity: 0.333, amountMinor: 400000));
      expect(calculateCharge('weekly', second, 1200000, 30), (quantity: 0.667, amountMinor: 800000));
    });

    test('PR-04: five days of six are 0.833 of a week and 10 000', () {
      final entries = [for (final day in ['07', '08', '09', '10', '11']) _time('2026-12-$day', 480)];
      expect(calculateCharge('weekly', entries, 1200000, 30), (quantity: 0.833, amountMinor: 1000000));
    });

    test('weekly: nine days are 1.5 weeks', () {
      final entries = [for (var day = 1; day <= 9; day++) _time('2026-12-0$day', 60)];
      expect(calculateCharge('weekly', entries, 1200000, 30), (quantity: 1.5, amountMinor: 1800000));
    });

    test('per trip: trips are summed', () {
      final entries = [_trips('2026-12-07', 3), _trips('2026-12-08', 1)];
      expect(calculateCharge('per_trip', entries, 150000, 30), (quantity: 4.0, amountMinor: 600000));
    });

    test('fixed: the quantity is one and the amount is typed by hand', () {
      expect(calculateCharge('fixed', [_time('2026-12-07', 60)], 0, 30), (quantity: 1.0, amountMinor: 0));
    });

    test('no work gives nothing', () {
      expect(calculateCharge('hourly', const [], 100000, 30), (quantity: 0.0, amountMinor: 0));
      expect(calculateCharge('weekly', const [], 100000, 30), (quantity: 0.0, amountMinor: 0));
    });
  });

  group('fitsMethod', () {
    test('hours take time, trips take trips, the rest takes any work', () {
      final time = _time('2026-12-07', 60);
      final trips = _trips('2026-12-07', 2);
      expect(fitsMethod(time, 'hourly'), isTrue);
      expect(fitsMethod(trips, 'hourly'), isFalse);
      expect(fitsMethod(trips, 'per_trip'), isTrue);
      expect(fitsMethod(time, 'per_trip'), isFalse);
      for (final method in ['daily', 'weekly', 'fixed']) {
        expect(fitsMethod(time, method), isTrue);
        expect(fitsMethod(trips, method), isTrue);
      }
    });
  });

  group('pricingFor', () {
    final rates = [
      const OrderRate(orderId: 'o1', equipmentId: 'm2', pricingMethod: 'per_trip', unitPriceMinor: 150000),
      const OrderRate(orderId: 'o2', equipmentId: 'm1', pricingMethod: 'daily', unitPriceMinor: 700000),
    ];

    test('a machine with its own row takes its method and rate', () {
      expect(pricingFor(_order('o1', 'hourly', price: 100000), rates, 'm2'), (method: 'per_trip', unitPriceMinor: 150000));
    });

    test('a machine without a row, and a charge without a machine, take the order', () {
      final order = _order('o1', 'hourly', price: 100000);
      expect(pricingFor(order, rates, 'm1'), (method: 'hourly', unitPriceMinor: 100000));
      expect(pricingFor(order, rates, null), (method: 'hourly', unitPriceMinor: 100000));
    });

    test('a fixed price order ignores rates by machine', () {
      final fixedRates = [const OrderRate(orderId: 'o3', equipmentId: 'm1', pricingMethod: 'hourly', unitPriceMinor: 100000)];
      expect(pricingFor(_order('o3', 'fixed', price: 2000000), fixedRates, 'm1'), (method: 'fixed', unitPriceMinor: 2000000));
    });
  });

  group('quantity text', () {
    test('parseQuantityInput', () {
      expect(parseQuantityInput('1.5'), 1.5);
      expect(parseQuantityInput(' 0,333 '), 0.333);
      expect(parseQuantityInput('12'), 12);
      expect(parseQuantityInput('2.'), 2);
      expect(parseQuantityInput('0'), isNull);
      expect(parseQuantityInput('1.2345'), isNull);
      expect(parseQuantityInput('-1'), isNull);
      expect(parseQuantityInput(''), isNull);
      expect(parseQuantityInput('1,5,0'), isNull);
    });

    test('quantityInputText drops the empty fraction', () {
      expect(quantityInputText(2), '2');
      expect(quantityInputText(1.5), '1.5');
      expect(quantityInputText(0.333), '0.333');
    });

    test('a typed quantity equals the calculated one', () {
      final calculation = calculateCharge('weekly', [_time('2026-12-07', 60), _time('2026-12-08', 60)], 1200000, 30);
      expect(parseQuantityInput(quantityInputText(calculation.quantity)), calculation.quantity);
    });
  });

  group('charge by hand', () {
    const calculation = (quantity: 1.0, amountMinor: 100000);

    test('PR-07: the agreed 900 instead of the calculated 1 000 needs a reason', () {
      expect(isChargeByHand(quantity: 1, amountMinor: 90000, calculation: calculation), isTrue);
      expect(isChargeByHand(quantity: 1, amountMinor: 100000, calculation: calculation), isFalse);
    });

    test('a typed quantity is multiplied by the rate until the amount is typed', () {
      expect(proposedAmountMinor(isQuantityManual: true, quantity: 2.5, unitPriceMinor: 100000, calculation: calculation), 250000);
      expect(proposedAmountMinor(isQuantityManual: false, quantity: 2.5, unitPriceMinor: 100000, calculation: calculation), 100000);
      expect(proposedAmountMinor(isQuantityManual: true, quantity: null, unitPriceMinor: 100000, calculation: calculation), 100000);
    });

    test('sumCharges leaves out charges to clarify', () {
      Charge charge(int amountMinor, {bool needsReview = false}) {
        return Charge(
          id: 'c$amountMinor',
          orderId: 'o1',
          periodFrom: '2026-12-07',
          periodTo: '2026-12-13',
          chargeDate: '2026-12-13',
          pricingMethod: 'fixed',
          amountMinor: amountMinor,
          needsReview: needsReview,
        );
      }

      expect(sumCharges([charge(800000), charge(400000), charge(100, needsReview: true)]), 1200000);
    });
  });

  group('charge form checks', () {
    Map<ChargeField, ChargeProblem> check({
      String method = 'hourly',
      String? equipmentId = 'm1',
      String periodFrom = '2026-12-07',
      String periodTo = '2026-12-13',
      String chargeDate = '2026-12-13',
      String unitPriceText = '1000',
      String quantityText = '1',
      String amountText = '1000',
      String reason = '',
    }) {
      return chargeProblems(
        method: method,
        equipmentId: equipmentId,
        periodFrom: periodFrom,
        periodTo: periodTo,
        chargeDate: chargeDate,
        today: '2026-12-13',
        unitPriceText: unitPriceText,
        quantityText: quantityText,
        amountText: amountText,
        reason: reason,
        calculation: (quantity: 1.0, amountMinor: 100000),
        minorUnit: 2,
      );
    }

    test('a charge by the calculation needs no reason', () {
      expect(check(), isEmpty);
    });

    test('PR-07: another amount without a reason is not saved, with a reason it is', () {
      expect(check(amountText: '900'), {ChargeField.reason: ChargeProblem.reasonRequired});
      expect(check(amountText: '900', reason: 'Agreed with the client'), isEmpty);
    });

    test('hours need a machine, a rate and a quantity', () {
      expect(check(equipmentId: null, unitPriceText: '', quantityText: '', amountText: ''), {
        ChargeField.equipmentId: ChargeProblem.equipmentRequired,
        ChargeField.unitPrice: ChargeProblem.rateRequired,
        ChargeField.quantity: ChargeProblem.quantityRequired,
        ChargeField.amount: ChargeProblem.amount,
      });
    });

    test('a fixed price needs only the amount', () {
      expect(check(method: 'fixed', equipmentId: null, unitPriceText: '', quantityText: '', amountText: '12000'), isEmpty);
      expect(check(method: 'fixed', equipmentId: null, unitPriceText: '', quantityText: '', amountText: ''), {ChargeField.amount: ChargeProblem.amount});
    });

    test('the period and the date are checked', () {
      expect(check(periodFrom: '2026-12-14')[ChargeField.periodTo], ChargeProblem.invalidPeriod);
      expect(check(chargeDate: '2026-12-14')[ChargeField.chargeDate], ChargeProblem.dateInFuture);
      expect(check(chargeDate: '')[ChargeField.chargeDate], ChargeProblem.date);
    });
  });

  group('new charge draft', () {
    test('opens on the oldest uncharged work of the order: its machine and its dates', () {
      final uncharged = [_time('2026-12-08', 60, equipmentId: 'm2'), _time('2026-12-09', 60), _time('2026-12-11', 60, equipmentId: 'm2')];
      expect(
        chargeDraft(order: _order('o1', 'hourly', price: 100000), chargedMinor: 0, uncharged: uncharged),
        (equipmentId: 'm2', from: '2026-12-08', to: '2026-12-11', amountMinor: null),
      );
    });

    test('a link with the machine and the dates wins', () {
      final uncharged = [_time('2026-12-08', 60, equipmentId: 'm2'), _time('2026-12-09', 60)];
      expect(
        chargeDraft(order: _order('o1', 'hourly'), chargedMinor: 0, uncharged: uncharged, equipmentId: 'm1', from: '2026-12-07', to: '2026-12-13'),
        (equipmentId: 'm1', from: '2026-12-07', to: '2026-12-13', amountMinor: null),
      );
    });

    test('PR-09: a fixed price offers what is left of the agreed total', () {
      final order = _order('o1', 'fixed', price: 1200000);
      expect(chargeDraft(order: order, chargedMinor: 800000, uncharged: const []).amountMinor, 400000);
      expect(chargeDraft(order: order, chargedMinor: 1200000, uncharged: const []).amountMinor, isNull);
    });
  });

  group('work offered to a charge', () {
    test('charged elsewhere and work of another order are not offered; own work and work without an order are', () {
      final own = _time('2026-12-07', 60, chargeId: 'ch1');
      final free = _time('2026-12-07', 60, orderId: null);
      final entries = [own, _time('2026-12-07', 60, chargeId: 'ch2'), _time('2026-12-07', 60, orderId: 'o2'), free];
      expect(chargeableEntries(entries, orderId: 'o1', ownChargeId: 'ch1'), [own, free]);
      expect(chargeableEntries(entries, orderId: 'o1'), [free]);
    });
  });

  group('charge the week', () {
    final orders = [
      _order('hours', 'hourly', price: 100000),
      _order('weeks', 'weekly', price: 1200000),
      _order('no-price', 'daily'),
      _order('fixed-left', 'fixed', price: 2000000),
      _order('fixed-done', 'fixed', price: 2000000),
      _order('fixed-open', 'fixed'),
      _order('done', 'daily', price: 500000, status: orderCompleted),
    ];
    final rates = [const OrderRate(orderId: 'hours', equipmentId: 'truck', pricingMethod: 'per_trip', unitPriceMinor: 150000)];

    test('one row for each order and machine, by the rate of the machine or of the order', () {
      final entries = [
        _time('2026-12-07', 40, equipmentId: 'digger', orderId: 'hours'),
        _trips('2026-12-07', 3, equipmentId: 'truck', orderId: 'hours'),
        _time('2026-12-07', 40, equipmentId: 'digger', orderId: 'hours'),
        _time('2026-12-08', 480, equipmentId: 'digger', orderId: 'weeks'),
        _time('2026-12-09', 480, equipmentId: 'digger', orderId: 'weeks'),
        _trips('2026-12-09', 1, equipmentId: 'truck', orderId: 'hours'),
      ];
      final groups = proposalGroups(clearEntries: entries, orders: orders, rates: rates);
      expect([for (final group in groups) group.key], ['hours|digger', 'hours|truck', 'weeks|digger']);
      expect([for (final group in groups) group.method], ['hourly', 'per_trip', 'weekly']);
      expect(groups[0].calculation(groups[0].unitPriceMinor!), (quantity: 1.5, amountMinor: 150000));
      expect(groups[1].calculation(groups[1].unitPriceMinor!), (quantity: 4.0, amountMinor: 600000));
      expect(groups[2].calculation(groups[2].unitPriceMinor!), (quantity: 0.333, amountMinor: 400000));
    });

    test('PR-02: 40 minutes for each of two orders in one day give one hour to each', () {
      final twoOrders = [_order('a', 'hourly', price: 100000), _order('b', 'hourly', price: 100000)];
      final entries = [_time('2026-12-07', 40, orderId: 'a'), _time('2026-12-07', 40, orderId: 'b')];
      final groups = proposalGroups(clearEntries: entries, orders: twoOrders, rates: const []);
      expect([for (final group in groups) group.calculation(100000)], [(quantity: 1.0, amountMinor: 100000), (quantity: 1.0, amountMinor: 100000)]);
    });

    test('a row without a rate is built but not ticked; a completed order with work is offered too', () {
      final entries = [_time('2026-12-07', 60, orderId: 'no-price'), _time('2026-12-07', 60, equipmentId: 'm2', orderId: 'done')];
      final groups = proposalGroups(clearEntries: entries, orders: orders, rates: rates);
      expect([for (final group in groups) group.hasRate], [false, true]);
    });

    test('work without an order, of a fixed price and work that does not fit the method get no row', () {
      final entries = [
        _time('2026-12-07', 60, orderId: null),
        _time('2026-12-07', 60, orderId: 'fixed-left'),
        _trips('2026-12-07', 2, equipmentId: 'digger', orderId: 'hours'),
        _time('2026-12-07', 60, equipmentId: 'truck', orderId: 'hours'),
      ];
      expect(proposalGroups(clearEntries: entries, orders: orders, rates: rates), isEmpty);
    });

    test('charged by hand: fixed prices with something left and work that does not fit', () {
      final entries = [
        _time('2026-12-07', 60, equipmentId: 'digger', orderId: 'hours'),
        _trips('2026-12-07', 2, equipmentId: 'digger', orderId: 'hours'),
        _time('2026-12-07', 60, orderId: 'fixed-done'),
        _time('2026-12-08', 60, orderId: 'fixed-open'),
      ];
      final proposals = proposalGroups(clearEntries: entries, orders: orders, rates: rates);
      final manual = manualOrders(clearEntries: entries, proposals: proposals, orders: orders, chargedMinor: {'fixed-left': 500000, 'fixed-done': 2000000});
      expect([for (final item in manual) (item.order.id, item.count)], [('hours', 1), ('fixed-left', 0), ('fixed-open', 1)]);
    });

    test('contractLeft: only for a fixed price with an agreed total', () {
      expect(contractLeft(_order('o', 'fixed', price: 1200000), 800000), 400000);
      expect(contractLeft(_order('o', 'fixed', price: 1200000), 1500000), -300000);
      expect(contractLeft(_order('o', 'fixed'), 0), isNull);
      expect(contractLeft(_order('o', 'hourly', price: 100000), 0), isNull);
    });

    test('a row of the week: the rate, the quantity, the amount, then the reason', () {
      ChargeProblem? problem({String unitPrice = '1000', String quantity = '1.5', String amount = '1500', String reason = ''}) {
        return proposalProblem(
          unitPriceText: unitPrice,
          quantityText: quantity,
          amountText: amount,
          reason: reason,
          calculation: (quantity: 1.5, amountMinor: 150000),
          minorUnit: 2,
        );
      }

      expect(problem(), isNull);
      expect(problem(unitPrice: ''), ChargeProblem.rateRequired);
      expect(problem(quantity: ''), ChargeProblem.quantityRequired);
      expect(problem(amount: 'x'), ChargeProblem.amount);
      expect(problem(quantity: '2', amount: '2000'), ChargeProblem.reasonRequired);
      expect(problem(quantity: '2', amount: '2000', reason: 'Minimum call-out'), isNull);
    });
  });

  group('order form checks', () {
    Map<String, OrderProblem> check({
      String? contactId = 'c1',
      String method = 'hourly',
      String unitPriceText = '',
      String startsOn = '',
      String endsOn = '',
      List<OrderRateInput> rates = const [],
    }) {
      return orderProblems(contactId: contactId, method: method, unitPriceText: unitPriceText, startsOn: startsOn, endsOn: endsOn, rates: rates, minorUnit: 2);
    }

    test('the client is required, the rate may stay empty', () {
      expect(check(), isEmpty);
      expect(check(contactId: null), {'contactId': OrderProblem.required});
      expect(check(unitPriceText: 'abc'), {'unitPrice': OrderProblem.amount});
    });

    test('the end is not before the start', () {
      expect(check(startsOn: '2026-12-07', endsOn: '2026-12-06'), {'endsOn': OrderProblem.invalidDates});
      expect(check(startsOn: '2026-12-07', endsOn: '2026-12-07'), isEmpty);
    });

    test('a rate row needs its machine; rows of a fixed price are not checked', () {
      const rows = [(equipmentId: 'm1', unitPriceText: ''), (equipmentId: null, unitPriceText: 'x')];
      expect(check(rates: rows), {'rates.1.equipmentId': OrderProblem.required, 'rates.1.unitPrice': OrderProblem.amount});
      expect(check(method: 'fixed', rates: rows), isEmpty);
    });

    test('the title is suggested from the client and the place', () {
      expect(suggestedOrderTitle('Villa Lamai', ' Lamai '), 'Villa Lamai, Lamai');
      expect(suggestedOrderTitle('Villa Lamai', ''), 'Villa Lamai');
      expect(suggestedOrderTitle(null, ''), '');
    });
  });
}

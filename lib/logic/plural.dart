/// Index of the plural form (0, 1 or 2) for texts stored as three forms per language.
int pluralIndex(String locale, num choice) {
  final count = choice.abs();
  if (locale.startsWith('ru')) {
    return _russianPlural(count);
  }
  if (locale.startsWith('th')) {
    return 0;
  }
  // Two forms: exactly as the web picks them, a value up to one takes the first.
  if (count == 0) {
    return 1;
  }
  return count > 1 ? 1 : 0;
}

// 1 рейс, 2 рейса, 5 рейсов. A fraction takes the second form: 1,5 дня.
int _russianPlural(num count) {
  if (count != count.truncate()) {
    return 1;
  }
  final whole = count.truncate();
  final lastTwo = whole % 100;
  final last = whole % 10;
  if (last == 1 && lastTwo != 11) {
    return 0;
  }
  if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) {
    return 1;
  }
  return 2;
}

class CurrencyOption {
  const CurrencyOption(this.code, this.minorUnit);

  final String code;
  final int minorUnit;
}

// The same short list as in the web cabinet; minor unit follows ISO 4217.
const currencies = <CurrencyOption>[
  CurrencyOption('THB', 2),
  CurrencyOption('USD', 2),
  CurrencyOption('EUR', 2),
  CurrencyOption('RUB', 2),
  CurrencyOption('GBP', 2),
  CurrencyOption('CNY', 2),
  CurrencyOption('JPY', 0),
  CurrencyOption('SGD', 2),
  CurrencyOption('MYR', 2),
  CurrencyOption('VND', 0),
  CurrencyOption('IDR', 2),
  CurrencyOption('LAK', 2),
  CurrencyOption('KHR', 2),
];

CurrencyOption? findCurrency(String code) {
  for (final currency in currencies) {
    if (currency.code == code) {
      return currency;
    }
  }
  return null;
}

import 'currencies.dart';

enum FieldProblem { required, tooLong }

/// Field name -> problem, the same checks as validateCompanyForm in the web cabinet.
Map<String, FieldProblem> validateCompanyForm({required String name, required String currencyCode, required String timeZone}) {
  final problems = <String, FieldProblem>{};
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) {
    problems['name'] = FieldProblem.required;
  } else if (trimmedName.length > 120) {
    problems['name'] = FieldProblem.tooLong;
  }
  if (findCurrency(currencyCode) == null) {
    problems['currencyCode'] = FieldProblem.required;
  }
  if (timeZone.isEmpty) {
    problems['timeZone'] = FieldProblem.required;
  }
  return problems;
}

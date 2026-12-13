import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Grows after every saved change, so open screens of other tabs reload instead of showing old rows.
class DataChanges extends Notifier<int> {
  @override
  int build() => 0;

  void mark() => state += 1;
}

final dataChangesProvider = NotifierProvider<DataChanges, int>(DataChanges.new);

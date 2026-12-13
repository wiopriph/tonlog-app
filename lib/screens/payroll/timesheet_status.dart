import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

// Icons instead of letters, so the week table reads the same in every language.
IconData timesheetStatusIcon(String status) {
  return switch (status) {
    'worked' => LucideIcons.check,
    'available' => LucideIcons.clock,
    'sick' => LucideIcons.thermometer,
    'leave' => LucideIcons.userMinus,
    'day_off' => LucideIcons.moon,
    _ => LucideIcons.banknote,
  };
}

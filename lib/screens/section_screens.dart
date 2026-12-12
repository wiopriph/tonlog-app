import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../widgets/paper.dart';

// The sections are empty at stage 0: only the frame and the title. Each one is filled at its own stage.

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => PaperPage(children: [PaperTopBar(title: context.texts.homeTitle)]);
}

class WorkScreen extends StatelessWidget {
  const WorkScreen({super.key});

  @override
  Widget build(BuildContext context) => PaperPage(children: [PaperTopBar(title: context.texts.workIndexTitle)]);
}

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) => PaperPage(children: [PaperTopBar(title: context.texts.expensesIndexTitle)]);
}

class MoneyScreen extends StatelessWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context) => PaperPage(children: [PaperTopBar(title: context.texts.moneyIndexTitle)]);
}

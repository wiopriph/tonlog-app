import 'dart:convert';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import '../theme/paper.dart';
import 'basics.dart';
import 'forms.dart';

class PickerItem {
  const PickerItem({required this.value, required this.label, this.description, this.searchText});

  final String value;
  final String label;
  final String? description;
  final String? searchText;
}

// A short list is seen at a glance and needs neither the search nor the recent ones.
const _longList = 8;
const _recentLimit = 3;

/// What the window returned: a chosen value (null for "none") or the name of a new item to create.
class PickerResult {
  const PickerResult.chosen(this.value) : newName = null;
  const PickerResult.create(String name) : value = null, newName = name;

  final String? value;
  final String? newName;
}

/// One way to choose from a directory: a window with a list, a search and the recently chosen on top.
Future<PickerResult?> showPicker(
  BuildContext context, {
  required String title,
  required List<PickerItem> items,
  String? value,
  String? placeholder,
  String? recentKey,
  bool isClearable = false,
  bool canCreate = false,
}) {
  return showPaperSheet<PickerResult>(
    context,
    title: title,
    isTall: items.length > _longList || canCreate,
    builder: (sheetContext) => _PickerList(
      items: items,
      value: value,
      placeholder: placeholder,
      recentKey: recentKey,
      isClearable: isClearable,
      canCreate: canCreate,
    ),
  );
}

class _PickerList extends StatefulWidget {
  const _PickerList({required this.items, this.value, this.placeholder, this.recentKey, required this.isClearable, required this.canCreate});

  final List<PickerItem> items;
  final String? value;
  final String? placeholder;
  final String? recentKey;
  final bool isClearable;
  final bool canCreate;

  @override
  State<_PickerList> createState() => _PickerListState();
}

class _PickerListState extends State<_PickerList> {
  final _query = TextEditingController();
  List<String> _recentValues = [];

  String? get _storageKey => widget.recentKey == null ? null : 'tonlog-recent-${widget.recentKey}';
  bool get _isLong => widget.items.length > _longList;
  String get _needle => _query.text.trim().toLowerCase();

  @override
  void initState() {
    super.initState();
    _readRecent();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _readRecent() async {
    final key = _storageKey;
    if (key == null) {
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    try {
      final saved = jsonDecode(preferences.getString(key) ?? '[]');
      if (mounted && saved is List) {
        setState(() => _recentValues = saved.whereType<String>().toList());
      }
    } on FormatException {
      // A broken saved list: the window simply opens without the recent ones.
    }
  }

  Future<void> _choose(String? chosen) async {
    final key = _storageKey;
    if (chosen != null && key != null) {
      final next = [chosen, ..._recentValues.where((item) => item != chosen)].take(_recentLimit).toList();
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(key, jsonEncode(next));
    }
    if (mounted) {
      Navigator.of(context).pop(PickerResult.chosen(chosen));
    }
  }

  Widget _row({required Widget child, required VoidCallback onTap}) {
    return Tap(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: PaperSize.row),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.line))),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: child,
      ),
    );
  }

  Widget _itemRow(PickerItem item) {
    final colors = context.colors;
    return _row(
      onTap: () => _choose(item.value),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.7),
              child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(item.description ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
            ),
            if (item.value == widget.value) const Icon(LucideIcons.check, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(text, style: context.text.caption.copyWith(color: context.colors.muted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final needle = _needle;
    final foundItems = widget.items.where((item) {
      return [item.label, item.description, item.searchText].any((text) => text != null && text.toLowerCase().contains(needle));
    }).toList();
    final recentItems = _isLong
        ? [for (final recent in _recentValues) ...widget.items.where((item) => item.value == recent)]
        : <PickerItem>[];
    final canCreateNow = widget.canCreate && needle.isNotEmpty && !widget.items.any((item) => item.label.toLowerCase() == needle);

    final rows = <Widget>[];
    if (needle.isEmpty) {
      if (widget.isClearable) {
        rows.add(_row(
          onTap: () => _choose(null),
          child: Row(
            children: [
              Expanded(child: Text(widget.placeholder ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value.copyWith(color: colors.muted))),
              if (widget.value == null) const Icon(LucideIcons.check, size: 18),
            ],
          ),
        ));
      }
      if (recentItems.isNotEmpty) {
        rows.add(_heading(texts.appPickerRecent));
        rows.addAll(recentItems.map(_itemRow));
        rows.add(_heading(texts.commonAll));
      }
    }
    rows.addAll(foundItems.map(_itemRow));
    if (canCreateNow) {
      final name = _query.text.trim();
      rows.add(_row(
        onTap: () => Navigator.of(context).pop(PickerResult.create(name)),
        child: Row(
          children: [
            const Icon(LucideIcons.plus, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(texts.appPickerCreate(name), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value.copyWith(fontWeight: FontWeight.w500))),
          ],
        ),
      ));
    } else if (foundItems.isEmpty) {
      rows.add(Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.line))),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(texts.appPickerNothingFound, style: context.text.label.copyWith(color: colors.muted)),
      ));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isLong || widget.canCreate)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SearchField(
              controller: _query,
              placeholder: widget.canCreate ? texts.appPickerSearchOrCreate : texts.commonSearch,
              onChanged: (_) => setState(() {}),
              isOnPaper: true,
            ),
          ),
        // A short list takes only the height of its rows; a long one fills the tall window.
        if (_isLong || widget.canCreate)
          Expanded(child: ListView(padding: EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom), children: rows))
        else
          Flexible(child: ListView(shrinkWrap: true, padding: EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom + 8), children: rows)),
      ],
    );
  }
}

/// The value of a form row that opens the picker window.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.title,
    required this.items,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.recentKey,
    this.hint,
    this.isClearable = false,
    this.isDisabled = false,
    this.onCreate,
  });

  final String title;
  final List<PickerItem> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? placeholder;
  final String? recentKey;
  final String? hint;
  final bool isClearable;
  final bool isDisabled;
  final ValueChanged<String>? onCreate;

  Future<void> _open(BuildContext context) async {
    final result = await showPicker(
      context,
      title: title,
      items: items,
      value: value,
      placeholder: placeholder,
      recentKey: recentKey,
      isClearable: isClearable,
      canCreate: onCreate != null,
    );
    if (result == null) {
      return;
    }
    if (result.newName != null) {
      onCreate?.call(result.newName!);
    } else {
      onChanged(result.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    PickerItem? selected;
    for (final item in items) {
      if (item.value == value) {
        selected = item;
      }
    }
    final valueColor = selected == null ? colors.faint : (isDisabled ? colors.muted : colors.ink);
    return Tap(
      onTap: isDisabled ? null : () => _open(context),
      label: '$title: ${selected?.label ?? placeholder ?? ''}',
      minSize: 40,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(selected?.label ?? placeholder ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value.copyWith(color: valueColor)),
                if (selected != null && hint != null)
                  Text(hint!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(context.text.note).copyWith(color: colors.muted)),
              ],
            ),
          ),
          if (!isDisabled) Icon(LucideIcons.chevronRight, size: 18, color: colors.muted),
        ],
      ),
    );
  }
}

/// A filter in the filter row. With items it opens the picker window; without them it is switched by a press.
class FilterChipButton extends StatelessWidget {
  const FilterChipButton({super.key, required this.label, required this.isSelected, required this.onTap, this.hasArrow = false, this.icon});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool hasArrow;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isSelected ? colors.card : colors.ink;
    return Tap(
      onTap: onTap,
      radius: 17,
      child: Center(
        widthFactor: 1,
        child: Container(
          height: PaperSize.chip,
          constraints: const BoxConstraints(maxWidth: 192),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? colors.ink : colors.card,
            border: Border.all(color: isSelected ? colors.ink : colors.line),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(icon, size: 16, color: isSelected ? colors.card : colors.muted)),
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.label.copyWith(color: foreground))),
              if (hasArrow) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(LucideIcons.chevronDown, size: 16, color: foreground)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filters in one row; the ones that do not fit scroll sideways.
class FilterRow extends StatelessWidget {
  const FilterRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: PaperSize.minTap,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) => children[index],
      ),
    );
  }
}

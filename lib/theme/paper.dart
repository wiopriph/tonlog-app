import 'package:material_ui/material_ui.dart';

/// Colors of the "Paper" design system. Widgets take them from here and never write values of their own.
class PaperColors extends ThemeExtension<PaperColors> {
  const PaperColors();

  Color get paper => const Color(0xFFF6F5F0);
  Color get card => const Color(0xFFFFFFFF);
  Color get ink => const Color(0xFF272D27);
  Color get muted => const Color(0xFF666B60);
  Color get faint => const Color(0xFFA7AB9F);
  Color get line => const Color(0xFFDDDFD5);
  Color get fill => const Color(0xFFE6E9DF);
  Color get review => const Color(0xFFEDC544);
  Color get reviewBg => const Color(0xFFFBF3D3);
  Color get reviewLine => const Color(0xFFE6C551);
  Color get reviewInk => const Color(0xFF7A5C00);
  Color get danger => const Color(0xFFA3392B);
  Color get brandYellow => const Color(0xFFEDC544);
  Color get brandDot => const Color(0xFFB18A19);

  @override
  PaperColors copyWith() => this;

  @override
  PaperColors lerp(ThemeExtension<PaperColors>? other, double t) => this;
}

/// Text roles of the design system. Thai text needs a taller line, so the set is built per language.
class PaperText extends ThemeExtension<PaperText> {
  PaperText({required bool isThai}) : _minHeight = isThai ? 1.4 : 0;

  final double _minHeight;

  TextStyle _style(double size, double lineHeight, FontWeight weight) {
    final height = lineHeight / size;
    return TextStyle(fontSize: size, height: height < _minHeight ? _minHeight : height, fontWeight: weight, letterSpacing: 0);
  }

  static const _tabular = [FontFeature.tabularFigures()];

  TextStyle get mainNumber => _style(34, 40, FontWeight.w600).copyWith(fontFeatures: _tabular);
  TextStyle get formAmount => _style(26, 32, FontWeight.w600).copyWith(fontFeatures: _tabular);
  TextStyle get sectionTitle => _style(22, 28, FontWeight.w600);
  TextStyle get periodTotal => _style(20, 24, FontWeight.w600).copyWith(fontFeatures: _tabular);
  TextStyle get screenTitle => _style(18, 24, FontWeight.w600);
  TextStyle get value => _style(16, 22, FontWeight.w400);
  TextStyle get button => _style(16, 22, FontWeight.w600);
  TextStyle get listTitle => _style(15, 20, FontWeight.w400);
  TextStyle get listTitleStrong => _style(15, 20, FontWeight.w500);
  TextStyle get label => _style(14, 18, FontWeight.w400);
  TextStyle get note => _style(13, 18, FontWeight.w400);
  TextStyle get caption => _style(12, 16, FontWeight.w400);
  TextStyle get tab => _style(11, 14, FontWeight.w400);
  TextStyle get tabSelected => _style(11, 14, FontWeight.w600);

  TextStyle numeric(TextStyle style) => style.copyWith(fontFeatures: _tabular);

  @override
  PaperText copyWith() => this;

  @override
  PaperText lerp(ThemeExtension<PaperText>? other, double t) => other is PaperText ? other : this;
}

/// Sizes of the design system; the grid step is 4.
class PaperSize {
  static const pagePadding = 12.0;
  static const blockGap = 8.0;
  static const blockRadius = 10.0;
  static const fieldRadius = 8.0;
  static const sheetRadius = 14.0;
  static const row = 48.0;
  static const smallButton = 36.0;
  static const chip = 34.0;
  static const dayCell = 44.0;
  static const addButton = 56.0;
  static const bottomBar = 56.0;
  static const minTap = 44.0;
  static const labelWidth = 92.0;
  static const contentWidth = 672.0;
  static const maxTextScale = 1.3;
}

extension PaperContext on BuildContext {
  PaperColors get colors => Theme.of(this).extension<PaperColors>()!;
  PaperText get text => Theme.of(this).extension<PaperText>()!;
}

ThemeData buildPaperTheme({required bool isThai}) {
  const colors = PaperColors();
  final text = PaperText(isThai: isThai);
  final scheme = ColorScheme.light(
    primary: colors.ink,
    onPrimary: colors.card,
    secondary: colors.ink,
    onSecondary: colors.card,
    surface: colors.card,
    onSurface: colors.ink,
    error: colors.danger,
    onError: colors.card,
    outline: colors.line,
    outlineVariant: colors.line,
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.paper,
    canvasColor: colors.card,
    dividerColor: colors.line,
    splashFactory: NoSplash.splashFactory,
    highlightColor: colors.ink.withValues(alpha: 0.06),
    hoverColor: Colors.transparent,
    extensions: [colors, text],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: colors.ink, displayColor: colors.ink).copyWith(
          bodyLarge: text.value.copyWith(color: colors.ink),
          bodyMedium: text.value.copyWith(color: colors.ink),
          titleMedium: text.value.copyWith(color: colors.ink),
        ),
    iconTheme: IconThemeData(color: colors.ink, size: 20),
    dividerTheme: DividerThemeData(color: colors.line, thickness: 1, space: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(PaperSize.sheetRadius))),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.ink,
      selectionColor: colors.review.withValues(alpha: 0.5),
      selectionHandleColor: colors.ink,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: colors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PaperSize.sheetRadius), side: BorderSide(color: colors.line)),
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbColor: WidgetStatePropertyAll(colors.card),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? colors.ink : colors.line),
    ),
  );
}

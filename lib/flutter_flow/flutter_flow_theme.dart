// ignore_for_file: overridden_fields, annotate_overrides

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:shared_preferences/shared_preferences.dart';

const kThemeModeKey = '__theme_mode__';
const kPageBackgroundColor = Color(0xFFF4F1F8);
const kComponentBackgroundColor = Color(0xFFFFFFFF);
const kPrimaryTextColor = Color(0xFF000000);
const kDarkPageBackgroundColor = Color(0xFF12111A);
const kDarkComponentBackgroundColor = Color(0xFF000000);
const kSecondaryTextColor = Color(0xFF000000);
const kDarkPrimaryTextColor = Color(0xFFFFFFFF);
const kDarkSecondaryTextColor = Color(0xFFFFFFFF);
const kComponentBorderColor = Color(0xFFE8E2F0);
const kDarkComponentBorderColor = Color(0x00000000);

SharedPreferences? _prefs;

abstract class FlutterFlowTheme {
  static Future initialize() async =>
      _prefs = await SharedPreferences.getInstance();

  static ThemeMode get themeMode {
    final darkMode = _prefs?.getBool(kThemeModeKey);
    return darkMode == null
        ? ThemeMode.system
        : darkMode
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  static void saveThemeMode(ThemeMode mode) => mode == ThemeMode.system
      ? _prefs?.remove(kThemeModeKey)
      : _prefs?.setBool(kThemeModeKey, mode == ThemeMode.dark);

  static FlutterFlowTheme of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? DarkModeTheme()
        : LightModeTheme();
  }

  @Deprecated('Use primary instead')
  Color get primaryColor => primary;
  @Deprecated('Use secondary instead')
  Color get secondaryColor => secondary;
  @Deprecated('Use tertiary instead')
  Color get tertiaryColor => tertiary;
  Color get ctaColor => cTAs;

  late Color primary;
  late Color secondary;
  late Color tertiary;
  late Color alternate;
  late Color primaryText;
  late Color secondaryText;
  late Color primaryBackground;
  late Color secondaryBackground;
  late Color componentBorder;
  late Color announcementQuestion;
  late Color announcementReminder;
  late Color announcementChange;
  late Color accent1;
  late Color accent2;
  late Color accent3;
  late Color accent4;
  late Color success;
  late Color warning;
  late Color error;
  late Color info;

  late Color cTAs;
  late Color disabledState;
  late Color gradientPurple;
  late Color lineColor;
  late Color customColor5;
  late Color adminChip;
  late Color teacherChip;
  late Color dancerIndepChip;
  late Color parentChip;
  late Color completedCorrections;
  late Color partialCorrections;
  late Color notStartedCorrections;
  late Color quoteText;
  late Color quoteDancer;
  late Color checklist;
  late Color audio;
  late Color video;
  late Color gradientBase;
  late Color authGradient;
  late Color photo;
  late Color customColor1;
  late Color performance;
  late Color classes;
  late Color conventions;
  late Color badge;
  late Color clas;
  late Color routine;
  late Color fileGradientBase;
  late Color fileGradientStop;
  late Color softblue;
  late Color anotherblue;
  late Color calmblue;
  late Color gentlelavendar;
  late Color finish;
  late Color casual;
  late Color planned;
  late Color important;
  late Color essential;
  late Color outift1;
  late Color outfit2;
  late Color outfit3;
  late Color outfit4;
  late Color outfit5;
  late Color outfit6;
  late Color mark;
  late Color walkthrough;
  late Color fullOut;
  late Color drill;
  late Color mindset;
  late Color idea;
  late Color perf;
  late Color comp;
  late Color convention;
  late Color rehearsal;
  late Color dance_class;
  late Color private;
  late Color other;

  FFDesignTokens get designToken => FFDesignTokens(this);

  @Deprecated('Use displaySmallFamily instead')
  String get title1Family => displaySmallFamily;
  @Deprecated('Use displaySmall instead')
  TextStyle get title1 => typography.displaySmall;
  @Deprecated('Use headlineMediumFamily instead')
  String get title2Family => typography.headlineMediumFamily;
  @Deprecated('Use headlineMedium instead')
  TextStyle get title2 => typography.headlineMedium;
  @Deprecated('Use headlineSmallFamily instead')
  String get title3Family => typography.headlineSmallFamily;
  @Deprecated('Use headlineSmall instead')
  TextStyle get title3 => typography.headlineSmall;
  @Deprecated('Use titleMediumFamily instead')
  String get subtitle1Family => typography.titleMediumFamily;
  @Deprecated('Use titleMedium instead')
  TextStyle get subtitle1 => typography.titleMedium;
  @Deprecated('Use titleSmallFamily instead')
  String get subtitle2Family => typography.titleSmallFamily;
  @Deprecated('Use titleSmall instead')
  TextStyle get subtitle2 => typography.titleSmall;
  @Deprecated('Use bodyMediumFamily instead')
  String get bodyText1Family => typography.bodyMediumFamily;
  @Deprecated('Use bodyMedium instead')
  TextStyle get bodyText1 => typography.bodyMedium;
  @Deprecated('Use bodySmallFamily instead')
  String get bodyText2Family => typography.bodySmallFamily;
  @Deprecated('Use bodySmall instead')
  TextStyle get bodyText2 => typography.bodySmall;

  String get displayLargeFamily => typography.displayLargeFamily;
  bool get displayLargeIsCustom => typography.displayLargeIsCustom;
  TextStyle get displayLarge => typography.displayLarge;
  String get displayMediumFamily => typography.displayMediumFamily;
  bool get displayMediumIsCustom => typography.displayMediumIsCustom;
  TextStyle get displayMedium => typography.displayMedium;
  String get displaySmallFamily => typography.displaySmallFamily;
  bool get displaySmallIsCustom => typography.displaySmallIsCustom;
  TextStyle get displaySmall => typography.displaySmall;
  String get headlineLargeFamily => typography.headlineLargeFamily;
  bool get headlineLargeIsCustom => typography.headlineLargeIsCustom;
  TextStyle get headlineLarge => typography.headlineLarge;
  String get headlineMediumFamily => typography.headlineMediumFamily;
  bool get headlineMediumIsCustom => typography.headlineMediumIsCustom;
  TextStyle get headlineMedium => typography.headlineMedium;
  String get headlineSmallFamily => typography.headlineSmallFamily;
  bool get headlineSmallIsCustom => typography.headlineSmallIsCustom;
  TextStyle get headlineSmall => typography.headlineSmall;
  String get titleLargeFamily => typography.titleLargeFamily;
  bool get titleLargeIsCustom => typography.titleLargeIsCustom;
  TextStyle get titleLarge => typography.titleLarge;
  String get titleMediumFamily => typography.titleMediumFamily;
  bool get titleMediumIsCustom => typography.titleMediumIsCustom;
  TextStyle get titleMedium => typography.titleMedium;
  String get titleSmallFamily => typography.titleSmallFamily;
  bool get titleSmallIsCustom => typography.titleSmallIsCustom;
  TextStyle get titleSmall => typography.titleSmall;
  String get labelLargeFamily => typography.labelLargeFamily;
  bool get labelLargeIsCustom => typography.labelLargeIsCustom;
  TextStyle get labelLarge => typography.labelLarge;
  String get labelMediumFamily => typography.labelMediumFamily;
  bool get labelMediumIsCustom => typography.labelMediumIsCustom;
  TextStyle get labelMedium => typography.labelMedium;
  String get labelSmallFamily => typography.labelSmallFamily;
  bool get labelSmallIsCustom => typography.labelSmallIsCustom;
  TextStyle get labelSmall => typography.labelSmall;
  String get bodyLargeFamily => typography.bodyLargeFamily;
  bool get bodyLargeIsCustom => typography.bodyLargeIsCustom;
  TextStyle get bodyLarge => typography.bodyLarge;
  String get bodyMediumFamily => typography.bodyMediumFamily;
  bool get bodyMediumIsCustom => typography.bodyMediumIsCustom;
  TextStyle get bodyMedium => typography.bodyMedium;
  String get bodySmallFamily => typography.bodySmallFamily;
  bool get bodySmallIsCustom => typography.bodySmallIsCustom;
  TextStyle get bodySmall => typography.bodySmall;

  Typography get typography => ThemeTypography(this);
}

class LightModeTheme extends FlutterFlowTheme {
  @Deprecated('Use primary instead')
  Color get primaryColor => primary;
  @Deprecated('Use secondary instead')
  Color get secondaryColor => secondary;
  @Deprecated('Use tertiary instead')
  Color get tertiaryColor => tertiary;

  late Color primary = const Color(0xFF8002B4);
  late Color secondary = const Color(0xFF1800AD);
  late Color tertiary = const Color(0xFF682179);
  late Color alternate = kComponentBorderColor;
  late Color componentBorder = kComponentBorderColor;
  late Color primaryText = kPrimaryTextColor;
  late Color secondaryText = kSecondaryTextColor;
  late Color primaryBackground = kComponentBackgroundColor;
  late Color secondaryBackground = kComponentBackgroundColor;
  late Color accent1 = const Color(0xFF3B82F6);
  late Color announcementQuestion = const Color(0xFF2563EB);
  late Color announcementReminder = const Color(0xFF8002B4);
  late Color announcementChange = const Color(0xFFC94F83);
  late Color accent2 = const Color(0x4D39D2C0);
  late Color accent3 = const Color(0x4DEE8B60);
  late Color accent4 = const Color(0xCCFFFFFF);
  late Color success = const Color(0xFF0091FF);
  late Color warning = const Color(0xFFF5A524);
  late Color error = const Color(0xFFB00020);
  late Color info = const Color(0xFF3B82F6);

  late Color cTAs = const Color(0xFF2563EB);
  late Color disabledState = const Color(0xFFB4B4B4);
  late Color gradientPurple = const Color(0xFFE2CDF4);
  late Color lineColor = const Color(0xFF57636C);
  late Color customColor5 = const Color(0xFFED49A9);
  late Color adminChip = const Color(0xFF0891B2);
  late Color teacherChip = const Color(0xFF3B82F6);
  late Color dancerIndepChip = const Color(0xFF8B5CF6);
  late Color parentChip = const Color(0xFF10B981);
  late Color completedCorrections = const Color(0xFF059669);
  late Color partialCorrections = const Color(0xFFD97706);
  late Color notStartedCorrections = const Color(0xFF94A3B8);
  late Color quoteText = const Color(0xFFE8D5FF);
  late Color quoteDancer = const Color(0xFFC084FC);
  late Color checklist = const Color(0xFFB681E6);
  late Color audio = const Color(0xFFD14A7F);
  late Color video = const Color(0xFF944694);
  late Color gradientBase = const Color(0xFFFFFFFF);
  late Color authGradient = const Color(0xFF5C6BC0);
  late Color photo = const Color(0xFFA855F7);
  late Color customColor1 = const Color(0xFF06D3BC);
  late Color performance = const Color(0xFF0EA5E9);
  late Color classes = const Color(0xFF10B981);
  late Color conventions = const Color(0xFFF97316);
  late Color badge = const Color(0xFFE6A800);
  late Color clas = const Color(0xFF0C447C);
  late Color routine = const Color(0xFF3C3489);
  late Color fileGradientBase = const Color(0xFFC47DC4);
  late Color fileGradientStop = const Color(0xFFF5E8F5);
  late Color softblue = const Color(0xFFCADEF4);
  late Color anotherblue = const Color(0xFFA2C6EC);
  late Color calmblue = const Color(0xFFC1DAFC);
  late Color gentlelavendar = const Color(0xFFD2C7FA);
  late Color finish = const Color(0xFFFAF8FF);
  late Color casual = const Color(0xFFF3EEFC);
  late Color planned = const Color(0xFFE1D2F7);
  late Color important = const Color(0xFFB58AE8);
  late Color essential = const Color(0xFF7C3AED);
  late Color outift1 = const Color(0xFF8E24AA);
  late Color outfit2 = const Color(0xFFD4A017);
  late Color outfit3 = const Color(0xFFC2185B);
  late Color outfit4 = const Color(0xFFE91E8C);
  late Color outfit5 = const Color(0xFF00796B);
  late Color outfit6 = const Color(0xFF3F51B5);
  late Color mark = const Color(0xFFB77900);
  late Color walkthrough = const Color(0xFF2563A8);
  late Color fullOut = const Color(0xFF16803C);
  late Color drill = const Color(0xFF60A5FA);
  late Color mindset = const Color(0xFFF4C95D);
  late Color idea = const Color(0xFFC084FC);
  late Color perf = const Color(0xFF7C13A4);
  late Color comp = const Color(0xFF633B83);
  late Color convention = const Color(0xFF7C134A);
  late Color rehearsal = const Color(0xFF826CED);
  late Color dance_class = const Color(0xFF0B0A4E);
  late Color private = const Color(0xFF0B4784);
  late Color other = const Color(0xFF2AAEB6);
}

abstract class Typography {
  String get displayLargeFamily;
  bool get displayLargeIsCustom;
  TextStyle get displayLarge;
  String get displayMediumFamily;
  bool get displayMediumIsCustom;
  TextStyle get displayMedium;
  String get displaySmallFamily;
  bool get displaySmallIsCustom;
  TextStyle get displaySmall;
  String get headlineLargeFamily;
  bool get headlineLargeIsCustom;
  TextStyle get headlineLarge;
  String get headlineMediumFamily;
  bool get headlineMediumIsCustom;
  TextStyle get headlineMedium;
  String get headlineSmallFamily;
  bool get headlineSmallIsCustom;
  TextStyle get headlineSmall;
  String get titleLargeFamily;
  bool get titleLargeIsCustom;
  TextStyle get titleLarge;
  String get titleMediumFamily;
  bool get titleMediumIsCustom;
  TextStyle get titleMedium;
  String get titleSmallFamily;
  bool get titleSmallIsCustom;
  TextStyle get titleSmall;
  String get labelLargeFamily;
  bool get labelLargeIsCustom;
  TextStyle get labelLarge;
  String get labelMediumFamily;
  bool get labelMediumIsCustom;
  TextStyle get labelMedium;
  String get labelSmallFamily;
  bool get labelSmallIsCustom;
  TextStyle get labelSmall;
  String get bodyLargeFamily;
  bool get bodyLargeIsCustom;
  TextStyle get bodyLarge;
  String get bodyMediumFamily;
  bool get bodyMediumIsCustom;
  TextStyle get bodyMedium;
  String get bodySmallFamily;
  bool get bodySmallIsCustom;
  TextStyle get bodySmall;
}

class ThemeTypography extends Typography {
  ThemeTypography(this.theme);

  final FlutterFlowTheme theme;

  String get displayLargeFamily => 'Garet';
  bool get displayLargeIsCustom => true;
  TextStyle get displayLarge => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 64.0,
  );
  String get displayMediumFamily => 'Garet';
  bool get displayMediumIsCustom => true;
  TextStyle get displayMedium => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 44.0,
  );
  String get displaySmallFamily => 'Garet';
  bool get displaySmallIsCustom => true;
  TextStyle get displaySmall => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 36.0,
  );
  String get headlineLargeFamily => 'Garet';
  bool get headlineLargeIsCustom => true;
  TextStyle get headlineLarge => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 32.0,
  );
  String get headlineMediumFamily => 'Garet';
  bool get headlineMediumIsCustom => true;
  TextStyle get headlineMedium => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 28.0,
  );
  String get headlineSmallFamily => 'Garet';
  bool get headlineSmallIsCustom => true;
  TextStyle get headlineSmall => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 24.0,
  );
  String get titleLargeFamily => 'Garet';
  bool get titleLargeIsCustom => true;
  TextStyle get titleLarge => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 20.0,
  );
  String get titleMediumFamily => 'Garet';
  bool get titleMediumIsCustom => true;
  TextStyle get titleMedium => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 18.0,
  );
  String get titleSmallFamily => 'Garet';
  bool get titleSmallIsCustom => true;
  TextStyle get titleSmall => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.w600,
    fontSize: 16.0,
  );
  String get labelLargeFamily => 'Garet';
  bool get labelLargeIsCustom => true;
  TextStyle get labelLarge => TextStyle(
    fontFamily: 'Garet',
    color: theme.secondaryText,
    fontWeight: FontWeight.normal,
    fontSize: 16.0,
  );
  String get labelMediumFamily => 'Garet';
  bool get labelMediumIsCustom => true;
  TextStyle get labelMedium => TextStyle(
    fontFamily: 'Garet',
    color: theme.secondaryText,
    fontWeight: FontWeight.normal,
    fontSize: 14.0,
  );
  String get labelSmallFamily => 'Garet';
  bool get labelSmallIsCustom => true;
  TextStyle get labelSmall => TextStyle(
    fontFamily: 'Garet',
    color: theme.secondaryText,
    fontWeight: FontWeight.normal,
    fontSize: 12.0,
  );
  String get bodyLargeFamily => 'Garet';
  bool get bodyLargeIsCustom => true;
  TextStyle get bodyLarge => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.normal,
    fontSize: 16.0,
  );
  String get bodyMediumFamily => 'Garet';
  bool get bodyMediumIsCustom => true;
  TextStyle get bodyMedium => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.normal,
    fontSize: 14.0,
  );
  String get bodySmallFamily => 'Garet';
  bool get bodySmallIsCustom => true;
  TextStyle get bodySmall => TextStyle(
    fontFamily: 'Garet',
    color: theme.primaryText,
    fontWeight: FontWeight.normal,
    fontSize: 12.0,
  );
}

class DarkModeTheme extends FlutterFlowTheme {
  @Deprecated('Use primary instead')
  Color get primaryColor => primary;
  @Deprecated('Use secondary instead')
  Color get secondaryColor => secondary;
  @Deprecated('Use tertiary instead')
  Color get tertiaryColor => tertiary;

  late Color primary = const Color(0xFFA78BFA);
  late Color secondary = const Color(0xFF6366F1);
  late Color tertiary = const Color(0xFFBA8CBE);
  late Color alternate = kDarkComponentBorderColor;
  late Color componentBorder = kDarkComponentBorderColor;
  late Color primaryText = kDarkPrimaryTextColor;
  late Color secondaryText = kDarkSecondaryTextColor;
  late Color primaryBackground = kDarkComponentBackgroundColor;
  late Color secondaryBackground = kDarkComponentBackgroundColor;
  late Color accent1 = const Color(0xFF60A5FA);
  late Color announcementQuestion = const Color(0xFF60A5FA);
  late Color announcementReminder = const Color(0xFFB77AE8);
  late Color announcementChange = const Color(0xFFF08AB3);
  late Color accent2 = const Color(0x4D39D2C0);
  late Color accent3 = const Color(0x4DEE8B60);
  late Color accent4 = const Color(0xB2262D34);
  late Color success = const Color(0xFF06B6D4);
  late Color warning = const Color(0xFFFFD166);
  late Color error = const Color(0xFFB00020);
  late Color info = const Color(0xFF60A5FA);

  late Color cTAs = const Color(0xFF60A5FA);
  late Color disabledState = const Color(0xFFB4B4B4);
  late Color gradientPurple = const Color(0xFFE2CDF4);
  late Color lineColor = const Color(0xFFF6D1F8);
  late Color customColor5 = const Color(0xFFED49A9);
  late Color adminChip = const Color(0xFF22D3EE);
  late Color teacherChip = const Color(0xFF60A5FA);
  late Color dancerIndepChip = const Color(0xFFA78BFA);
  late Color parentChip = const Color(0xFF34D399);
  late Color completedCorrections = const Color(0xFF10B981);
  late Color partialCorrections = const Color(0xFFF59E0B);
  late Color notStartedCorrections = const Color(0xFF64748B);
  late Color quoteText = const Color(0xFFE8D5FF);
  late Color quoteDancer = const Color(0xFFC084FC);
  late Color checklist = const Color(0xFF7B2FBE);
  late Color audio = const Color(0xFFFF87B6);
  late Color video = const Color(0xFFC57AC5);
  late Color gradientBase = const Color(0xFF000000);
  late Color authGradient = const Color(0xFF5C6BC0);
  late Color photo = const Color(0xFFC084FC);
  late Color customColor1 = const Color(0xFF06D3BC);
  late Color performance = const Color(0xFF38BDF8);
  late Color classes = const Color(0xFF34D399);
  late Color conventions = const Color(0xFFFB923C);
  late Color badge = const Color(0xFFFFD54A);
  late Color clas = const Color(0xFF85B7EB);
  late Color routine = const Color(0xFFAFA9EC);
  late Color fileGradientBase = const Color(0xFF3D1A3D);
  late Color fileGradientStop = const Color(0xFF1C1020);
  late Color softblue = const Color(0xFF0D1321);
  late Color anotherblue = const Color(0xFF131D33);
  late Color calmblue = const Color(0xFF182845);
  late Color gentlelavendar = const Color(0xFF202B4F);
  late Color finish = const Color(0xFF292B45);
  late Color casual = const Color(0xFF9D6FF0);
  late Color planned = const Color(0xFF6E48C9);
  late Color important = const Color(0xFF4A3873);
  late Color essential = const Color(0xFF382C52);
  late Color outift1 = const Color(0xFFC77DFF);
  late Color outfit2 = const Color(0xFFD4A017);
  late Color outfit3 = const Color(0xFFC2185B);
  late Color outfit4 = const Color(0xFFE91E8C);
  late Color outfit5 = const Color(0xFF00796B);
  late Color outfit6 = const Color(0xFF3F51B5);
  late Color mark = const Color(0xFFF4C95D);
  late Color walkthrough = const Color(0xFF60A5FA);
  late Color fullOut = const Color(0xFF4ADE80);
  late Color drill = const Color(0xFF2563A8);
  late Color mindset = const Color(0xFFB77900);
  late Color idea = const Color(0xFF7E22CE);
  late Color perf = const Color(0xFFA83BD0);
  late Color comp = const Color(0xFFA77BD1);
  late Color convention = const Color(0xFFB52C70);
  late Color rehearsal = const Color(0xFFA08CF7);
  late Color dance_class = const Color(0xFF7774D8);
  late Color private = const Color(0xFF347FC4);
  late Color other = const Color(0xFF43C6CE);
}

class FFDesignTokens {
  const FFDesignTokens(this.theme);
  final FlutterFlowTheme theme;
  FFSpacing get spacing => const FFSpacing();
  FFRadius get radius => const FFRadius();
  FFShadows get shadow => FFShadows(theme);
}

class FFSpacing {
  const FFSpacing();
  double get xs => 4.0;
  double get sm => 8.0;
  double get md => 16.0;
  double get lg => 24.0;
  double get xl => 32.0;
}

class FFRadius {
  const FFRadius();
  double get sm => 8.0;
  double get md => 12.0;
  double get lg => 16.0;
  double get full => 9999.0;
}

class FFShadows {
  const FFShadows(this.theme);
  final FlutterFlowTheme theme;
  Color get _neutral => theme.primaryText.withValues(alpha: 0.10);
  BoxShadow get sm => BoxShadow(
    blurRadius: 3.0,
    color: theme.primaryText.withValues(alpha: 0.07),
    offset: const Offset(0.0, 1.0),
  );
  BoxShadow get md => BoxShadow(
    blurRadius: 6.0,
    color: _neutral,
    offset: const Offset(0.0, 3.0),
  );
  BoxShadow get lg => BoxShadow(
    blurRadius: 12.0,
    color: _neutral,
    offset: const Offset(0.0, 5.0),
  );
  BoxShadow get xl => BoxShadow(
    blurRadius: 18.0,
    color: _neutral,
    offset: const Offset(0.0, 8.0),
  );
  BoxShadow get success => BoxShadow(
    blurRadius: 12.0,
    color: theme.success.withValues(alpha: 0.24),
    offset: const Offset(0.0, 4.0),
  );
  BoxShadow get error => BoxShadow(
    blurRadius: 12.0,
    color: theme.error.withValues(alpha: 0.24),
    offset: const Offset(0.0, 4.0),
  );
}

extension TextStyleHelper on TextStyle {
  TextStyle override({
    TextStyle? font,
    String? fontFamily,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    FontStyle? fontStyle,
    bool useGoogleFonts = false,
    TextDecoration? decoration,
    double? lineHeight,
    List<Shadow>? shadows,
    String? package,
  }) {
    if (useGoogleFonts && fontFamily != null && fontFamily.isNotEmpty) {
      font = GoogleFonts.getFont(
        fontFamily,
        fontWeight: fontWeight ?? this.fontWeight,
        fontStyle: fontStyle ?? this.fontStyle,
      );
    }

    return font != null
        ? font.copyWith(
            color: color ?? this.color,
            fontSize: fontSize ?? this.fontSize,
            letterSpacing: letterSpacing ?? this.letterSpacing,
            fontWeight: fontWeight ?? this.fontWeight,
            fontStyle: fontStyle ?? this.fontStyle,
            decoration: decoration,
            height: lineHeight,
            shadows: shadows,
          )
        : copyWith(
            fontFamily: fontFamily,
            package: package,
            color: color,
            fontSize: fontSize,
            letterSpacing: letterSpacing,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            decoration: decoration,
            height: lineHeight,
            shadows: shadows,
          );
  }
}

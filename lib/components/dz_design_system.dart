import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../flutter_flow/flutter_flow_theme.dart';

ThemeData applyDzDesignSystemTheme(ThemeData base, FlutterFlowTheme colors) {
  final radius = BorderRadius.circular(colors.designToken.radius.md);
  final outline = RoundedRectangleBorder(borderRadius: radius);

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: colors.primary,
      foregroundColor: Colors.white,
      centerTitle: true,
      titleSpacing: 16,
      toolbarHeight: 64,
      iconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: colors.typography.titleLarge.copyWith(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      hintStyle: colors.typography.bodyMedium.copyWith(
        color: colors.secondaryText,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.alternate),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.error, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.disabledState),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.primaryBackground,
      elevation: 3,
      shadowColor: colors.designToken.shadow.md.color,
      shape: outline,
      titleTextStyle: colors.typography.titleLarge,
      contentTextStyle: colors.typography.bodyMedium.copyWith(
        color: colors.secondaryText,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.primary,
      contentTextStyle: colors.typography.bodyMedium.copyWith(
        color: Colors.white,
      ),
      shape: outline,
      elevation: 0,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.secondaryBackground,
      elevation: 0,
      shape: outline,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(elevation: 0, shape: outline),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        elevation: 0,
        shape: outline,
        side: BorderSide(color: colors.primary),
      ),
    ),
  );
}

class DzPageNavigationIcon extends StatelessWidget {
  const DzPageNavigationIcon({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _DzPageNavigationIconPainter()),
  );
}

class DzPageBackButton extends StatelessWidget {
  const DzPageBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route.fullscreenDialog) {
      return const CloseButton();
    }

    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.maybePop(context),
      icon: const DzPageNavigationIcon(size: 24),
    );
  }
}

Widget? dzPageBackButtonForRoute(BuildContext context) {
  if (!(ModalRoute.of(context)?.impliesAppBarDismissal ?? false)) return null;
  return const DzPageBackButton();
}

class _DzPageNavigationIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 500, size.height / 500);

    final paint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    final topArrow = Path()
      ..moveTo(133, 32)
      ..lineTo(96, 65)
      ..lineTo(134, 102);
    final topLine = Path()
      ..moveTo(117, 65)
      ..lineTo(405, 65);
    final upperLine = Path()
      ..moveTo(153, 93)
      ..lineTo(437, 93);
    final diagonal = Path()
      ..moveTo(66, 467)
      ..lineTo(371, 66)
      ..lineTo(405, 66)
      ..lineTo(105, 466);
    final lowerLine = Path()
      ..moveTo(66, 445)
      ..lineTo(350, 445);
    final bottomLine = Path()
      ..moveTo(105, 466)
      ..lineTo(380, 466);

    canvas
      ..drawPath(topArrow, paint)
      ..drawPath(topLine, paint)
      ..drawPath(upperLine, paint)
      ..drawPath(diagonal, paint)
      ..drawPath(lowerLine, paint)
      ..drawPath(bottomLine, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DzPageNavigationIconPainter oldDelegate) =>
      false;
}

enum DzPeriod { daily, weekly, monthly, yearly }

extension DzPeriodLabel on DzPeriod {
  String get label => name;
}

class DzPeriodSelector extends StatelessWidget {
  const DzPeriodSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DzPeriod value;
  final ValueChanged<DzPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = FlutterFlowTheme.of(context);
    final radius = BorderRadius.circular(colors.designToken.radius.sm);

    return PopupMenuButton<DzPeriod>(
      tooltip: 'Select period',
      onSelected: onChanged,
      itemBuilder: (context) => DzPeriod.values
          .map(
            (period) => PopupMenuItem<DzPeriod>(
              value: period,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: _periodOption(
                context,
                period.label,
                selected: period == value,
                radius: radius,
              ),
            ),
          )
          .toList(),
      child: _periodOption(
        context,
        value.label,
        selected: true,
        radius: radius,
        trailing: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
      ),
    );
  }
}

Widget _periodOption(
  BuildContext context,
  String label, {
  required bool selected,
  required BorderRadius radius,
  Widget? trailing,
}) {
  final colors = FlutterFlowTheme.of(context);
  return Container(
    constraints: const BoxConstraints(minWidth: 88, minHeight: 36),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: selected ? colors.primary : colors.secondaryBackground,
      borderRadius: radius,
      border: selected ? null : Border.all(color: colors.primary),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: colors.typography.labelMedium.copyWith(
            color: selected ? _onColor(colors.primary) : colors.primary,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 4),
          IconTheme(
            data: IconThemeData(color: _onColor(colors.primary)),
            child: trailing,
          ),
        ],
      ],
    ),
  );
}

class DzSearchField extends StatelessWidget {
  const DzSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search...',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final colors = FlutterFlowTheme.of(context);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: colors.typography.bodyMedium.copyWith(color: colors.primaryText),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(Icons.search_rounded, color: colors.secondaryText),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.clear_rounded),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

class DzOptionButton extends StatelessWidget {
  const DzOptionButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final Widget label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = FlutterFlowTheme.of(context);
    final radius = BorderRadius.circular(colors.designToken.radius.sm);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? colors.primary : Colors.transparent,
        foregroundColor: selected ? _onColor(colors.primary) : colors.primary,
        side: BorderSide(color: colors.primary),
        shape: RoundedRectangleBorder(borderRadius: radius),
        elevation: 0,
      ),
      child: label,
    );
  }
}

enum DzActionIcon { add, delete }

class DzActionIconButton extends StatelessWidget {
  const DzActionIconButton({
    super.key,
    required this.action,
    required this.onPressed,
    this.tooltip,
    this.iconSize = 22,
    this.buttonSize = 40,
  });

  final DzActionIcon action;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double iconSize;
  final double buttonSize;

  @override
  Widget build(BuildContext context) {
    final colors = FlutterFlowTheme.of(context);
    final isAdd = action == DzActionIcon.add;
    final color = isAdd ? colors.primary : colors.error;
    final radius = BorderRadius.circular(colors.designToken.radius.sm);
    final icon = Icon(
      isAdd ? Icons.add_rounded : Icons.delete_outline_rounded,
      size: iconSize,
    );

    if (isAdd) {
      return SizedBox(
        width: buttonSize,
        height: buttonSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -4,
              top: -4,
              width: 48,
              height: 48,
              child: IconButton(
                tooltip: tooltip ?? 'Add',
                onPressed: onPressed,
                style: IconButton.styleFrom(
                  fixedSize: const Size(48, 48),
                  padding: EdgeInsets.zero,
                ),
                icon: Container(
                  width: buttonSize,
                  height: buttonSize,
                  decoration: BoxDecoration(color: color, borderRadius: radius),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.add_rounded,
                    size: iconSize,
                    color: _onColor(color),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: buttonSize,
      height: buttonSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -4,
            top: -4,
            width: 48,
            height: 48,
            child: IconButton(
              tooltip: tooltip ?? 'Delete',
              onPressed: onPressed,
              color: color,
              style: IconButton.styleFrom(
                fixedSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              icon: icon,
            ),
          ),
        ],
      ),
    );
  }
}

void showDzSuccessSnackBar(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 4),
}) {
  return _showDzSnackBar(
    context,
    message: message,
    duration: duration,
    color: FlutterFlowTheme.of(context).success,
    shadow: FlutterFlowTheme.of(context).designToken.shadow.success,
  );
}

void showDzDeletionSnackBar(
  BuildContext context, {
  required String message,
  VoidCallback? onUndo,
  Duration duration = const Duration(seconds: 4),
}) {
  return _showDzSnackBar(
    context,
    message: message,
    duration: duration,
    color: FlutterFlowTheme.of(context).error,
    shadow: FlutterFlowTheme.of(context).designToken.shadow.error,
    onUndo: onUndo,
  );
}

void _showDzSnackBar(
  BuildContext context, {
  required String message,
  required Duration duration,
  required Color color,
  required BoxShadow shadow,
  VoidCallback? onUndo,
}) {
  final radius = BorderRadius.circular(
    FlutterFlowTheme.of(context).designToken.radius.md,
  );
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          boxShadow: [shadow],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: _onColor(color)),
              ),
            ),
            if (onUndo != null)
              IconButton(
                tooltip: 'Undo',
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  onUndo();
                },
                color: _onColor(color),
                icon: const Icon(Icons.undo_rounded),
              ),
          ],
        ),
      ),
      duration: duration,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
  );
}

Future<bool?> showDzConfirmationDialog(
  BuildContext context, {
  required String heading,
  required String message,
  String cancelLabel = 'Back',
  String confirmLabel = 'Confirm',
  FutureOr<void> Function()? onCancel,
  FutureOr<void> Function()? onConfirm,
  bool barrierDismissible = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => DzConfirmationDialog(
      heading: heading,
      message: message,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      onCancel: onCancel,
      onConfirm: onConfirm,
    ),
  );
}

class DzConfirmationDialog extends StatelessWidget {
  const DzConfirmationDialog({
    super.key,
    required this.heading,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
    this.onCancel,
    this.onConfirm,
  });

  final String heading;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
  final FutureOr<void> Function()? onCancel;
  final FutureOr<void> Function()? onConfirm;

  Future<void> _close(BuildContext context, bool confirmed) async {
    await (confirmed ? onConfirm : onCancel)?.call();
    if (context.mounted) Navigator.of(context).pop(confirmed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = FlutterFlowTheme.of(context);
    final radius = BorderRadius.circular(colors.designToken.radius.sm);

    return AlertDialog(
      title: Text(heading),
      content: Text(message),
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      actionsOverflowButtonSpacing: 8,
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        FilledButton(
          onPressed: () => _close(context, false),
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: _onColor(colors.error),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => _close(context, true),
          style: FilledButton.styleFrom(
            backgroundColor: colors.cTAs,
            foregroundColor: _onColor(colors.cTAs),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

Future<String?> showDzTextFormDialog(
  BuildContext context, {
  required String heading,
  required String message,
  String? hintText,
  String saveLabel = 'Save',
  String? cancelLabel,
  String initialValue = '',
  TextInputType? keyboardType,
  int maxLines = 1,
  int? maxLength,
  List<TextInputFormatter>? inputFormatters,
  String? Function(String?)? validator,
  ValueChanged<String>? onSave,
  bool barrierDismissible = true,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => DzTextFormDialog(
      heading: heading,
      message: message,
      hintText: hintText,
      saveLabel: saveLabel,
      cancelLabel: cancelLabel,
      initialValue: initialValue,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      validator: validator,
      onSave: onSave,
    ),
  );
}

class DzTextFormDialog extends StatefulWidget {
  const DzTextFormDialog({
    super.key,
    required this.heading,
    required this.message,
    this.hintText,
    required this.saveLabel,
    this.cancelLabel,
    required this.initialValue,
    this.keyboardType,
    required this.maxLines,
    this.maxLength,
    this.inputFormatters,
    this.validator,
    this.onSave,
  });

  final String heading;
  final String message;
  final String? hintText;
  final String saveLabel;
  final String? cancelLabel;
  final String initialValue;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSave;

  @override
  State<DzTextFormDialog> createState() => _DzTextFormDialogState();
}

class _DzTextFormDialogState extends State<DzTextFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final value = _controller.text;
    widget.onSave?.call(value);
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = FlutterFlowTheme.of(context);
    final radius = BorderRadius.circular(colors.designToken.radius.sm);

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(widget.heading),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.message),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              keyboardType: widget.keyboardType,
              maxLines: widget.maxLines,
              maxLength: widget.maxLength,
              inputFormatters: widget.inputFormatters,
              validator: widget.validator,
              decoration: InputDecoration(hintText: widget.hintText),
              style: colors.typography.bodyMedium.copyWith(
                color: colors.primaryText,
              ),
              cursorColor: colors.primary,
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.cancelLabel case final cancelLabel?)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              cancelLabel,
              style: colors.typography.labelLarge.copyWith(color: colors.error),
            ),
          ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: colors.cTAs,
            foregroundColor: _onColor(colors.cTAs),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}

Color _onColor(Color background) =>
    ThemeData.estimateBrightnessForColor(background) == Brightness.dark
    ? Colors.white
    : Colors.black;

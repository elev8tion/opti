import 'package:flutter/material.dart';
import '../core/theme.dart';

class ThemedDialog extends StatelessWidget {
  final Widget child;
  
  const ThemedDialog({
    super.key,
    required this.child,
  });
  
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: OptiTheme.primary,
            foregroundColor: OptiTheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: OptiTheme.primary,
            side: const BorderSide(color: OptiTheme.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: OptiTheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: OptiTheme.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: OptiTheme.spacingMd,
            vertical: OptiTheme.spacingMd,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            borderSide: BorderSide(color: OptiTheme.primary.withValues(alpha: 0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            borderSide: BorderSide(color: OptiTheme.primary.withValues(alpha: 0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            borderSide: const BorderSide(color: OptiTheme.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            borderSide: const BorderSide(color: OptiTheme.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OptiTheme.radiusStandard),
            borderSide: const BorderSide(color: OptiTheme.error, width: 2),
          ),
        ),
      ),
      child: child,
    );
  }
}

// Helper function to show themed dialogs
Future<T?> showThemedDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (context) => ThemedDialog(child: builder(context)),
  );
}
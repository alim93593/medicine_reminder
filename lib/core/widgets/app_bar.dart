import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppAppBar extends HookWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showLeading;
  final Widget? leading;
  final VoidCallback? onLeadingPressed;
  final double elevation;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;
  final double? toolbarHeight;
  final SystemUiOverlayStyle? systemOverlayStyle;
  final bool centerTitle;

  const AppAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.showLeading = true,
    this.leading,
    this.onLeadingPressed,
    this.elevation = 0,
    this.backgroundColor,
    this.bottom,
    this.toolbarHeight,
    this.systemOverlayStyle,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final canPop = useMemoized(
      () => ModalRoute.of(context)?.canPop ?? false,
      [],
    );

    return AppBar(
      title: titleWidget ??
          Text(
            title ?? '',
            style: context.textStyles.bold18.copyWith(
              color: colors.onSurface,
            ),
          ),
      centerTitle: centerTitle,
      forceMaterialTransparency: false,
      leading: showLeading
          ? (leading ??
              (canPop
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                      onPressed: onLeadingPressed ?? () => Navigator.pop(context),
                    )
                  : null))
          : const SizedBox.shrink(),
      automaticallyImplyLeading: false,
      actions: actions,
      elevation: elevation,
      shadowColor: isDark
          ? Colors.transparent
          : colors.outline.withValues(alpha: 0.3),
      backgroundColor: backgroundColor ?? colors.surface,
      surfaceTintColor: Colors.transparent,
      bottom: bottom,
      toolbarHeight: toolbarHeight,
      systemOverlayStyle:
          systemOverlayStyle ??
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    toolbarHeight ?? kToolbarHeight + (bottom != null ? bottom!.preferredSize.height : 0),
  );
}

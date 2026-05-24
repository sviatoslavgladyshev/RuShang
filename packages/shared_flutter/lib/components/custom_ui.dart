import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:expandly/constants.dart';

// ============================================================================
// SHADCN-STYLED CUSTOM UI LIBRARY
// Replaces ALL Material / Cupertino design widgets with clean, custom ones.
// We still import material.dart for basic primitives (Text, Column, Row, etc.)
// but avoid using Material Design component widgets.
// ============================================================================

// ---------------------------------------------------------------------------
// AppScaffold – replaces Scaffold
// ---------------------------------------------------------------------------
class AppScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool useSafeArea;
  final bool resizeToAvoidBottomInset;

  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.useSafeArea = false,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
    final bottomInset = resizeToAvoidBottomInset
        ? MediaQuery.of(context).viewInsets.bottom
        : 0.0;

    Widget content = body;
    if (useSafeArea) {
      content = SafeArea(
        top: appBar == null,
        child: content,
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: ColoredBox(
        color: bg,
        child: Column(
          children: [
            if (appBar != null)
              SafeArea(
                bottom: false,
                child: appBar!,
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: content,
              ),
            ),
            if (bottomNavigationBar != null) bottomNavigationBar!,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppTopBar – replaces AppBar
// ---------------------------------------------------------------------------
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBackButton;
  final Color? backgroundColor;
  final double height;
  final bool centerTitle;
  final double titleSpacing;

  const AppTopBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.showBackButton = false,
    this.backgroundColor,
    this.height = 52,
    this.centerTitle = false,
    this.titleSpacing = 13,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final showBack = showBackButton && canPop;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 18,
        );

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          if (leading != null)
            leading!
          else if (showBack)
            _AppBackButton(onPressed: () => Navigator.pop(context)),
          if (centerTitle)
            Expanded(
              child: Center(
                child: DefaultTextStyle(
                  style: titleStyle ?? const TextStyle(),
                  child: title ?? const SizedBox.shrink(),
                ),
              ),
            )
          else ...[
            if (leading != null || showBack) SizedBox(width: titleSpacing),
            Expanded(
              child: DefaultTextStyle(
                style: titleStyle ?? const TextStyle(),
                child: title ?? const SizedBox.shrink(),
              ),
            ),
          ],
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

class _AppBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _AppBackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
          ),
        ),
        child: Center(
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            size: 23,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppTextButton – replaces TextButton
// ---------------------------------------------------------------------------
class AppTextButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? foregroundColor;

  const AppTextButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = foregroundColor ??
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);
    return GestureDetector(
      onTap: onPressed,
      child: Padding(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: DefaultTextStyle(
          style: TextStyle(
            color: onPressed == null ? color.withValues(alpha: 0.4) : color,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppIconButton – replaces IconButton
// ---------------------------------------------------------------------------
class AppIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final double size;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final String? tooltip;

  const AppIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.size = 40,
    this.color,
    this.padding,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(4),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: color ?? Theme.of(context).colorScheme.onSurface,
              ),
              child: icon,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppCard – replaces Material Card
// ---------------------------------------------------------------------------
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double borderRadius;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius = 12,
    this.border,
    this.boxShadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? Theme.of(context).cardColor;
    Widget content = Container(
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ??
            Border.all(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.06),
            ),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
      ),
      child: child,
    );
    if (onTap != null) {
      content = GestureDetector(onTap: onTap, child: content);
    }
    return content;
  }
}

// ---------------------------------------------------------------------------
// AppListTile – replaces ListTile
// ---------------------------------------------------------------------------
class AppListTile extends StatelessWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final double minLeadingWidth;

  const AppListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.contentPadding,
    this.minLeadingWidth = 24,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: contentPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: minLeadingWidth),
                child: leading!,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    DefaultTextStyle(
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                        height: 1.2,
                      ),
                      child: title!,
                    ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    DefaultTextStyle(
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                      child: subtitle!,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppDivider – replaces Material Divider
// ---------------------------------------------------------------------------
class AppDivider extends StatelessWidget {
  final double thickness;
  final double indent;
  final double endIndent;
  final Color? color;
  final double? height;

  const AppDivider({
    super.key,
    this.thickness = 1,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final h = height ?? thickness;
    return Padding(
      padding: EdgeInsets.only(left: indent, right: endIndent),
      child: Container(
        height: h,
        color: color ??
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppTabBar – replaces Material TabBar
// ---------------------------------------------------------------------------
class AppTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;
  final EdgeInsetsGeometry? padding;

  const AppTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabChanged,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(4),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final selected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).scaffoldBackgroundColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  tabs[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppExpansionTile – replaces Material ExpansionTile
// ---------------------------------------------------------------------------
class AppExpansionTile extends StatefulWidget {
  final Widget title;
  final Widget? leading;
  final List<Widget> children;
  final bool initiallyExpanded;
  final EdgeInsetsGeometry? tilePadding;
  final EdgeInsetsGeometry? childrenPadding;
  final Color? iconColor;
  final Color? collapsedIconColor;
  final Color? textColor;

  const AppExpansionTile({
    super.key,
    required this.title,
    this.leading,
    this.children = const [],
    this.initiallyExpanded = false,
    this.tilePadding,
    this.childrenPadding,
    this.iconColor,
    this.collapsedIconColor,
    this.textColor,
  });

  @override
  State<AppExpansionTile> createState() => _AppExpansionTileState();
}

class _AppExpansionTileState extends State<AppExpansionTile>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late AnimationController _ctrl;
  late Animation<double> _rotation;
  late Animation<double> _heightFactor;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: _expanded ? 1.0 : 0.0,
    );
    _rotation = Tween(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _heightFactor = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _ctrl.forward();
    } else {
      _ctrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _toggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: widget.tilePadding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (widget.leading != null) ...[
                  widget.leading!,
                  const SizedBox(width: 12),
                ],
                Expanded(child: widget.title),
                RotationTransition(
                  turns: _rotation,
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowDown01,
                    size: 20,
                    color: _expanded
                        ? (widget.iconColor ??
                            Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5))
                        : (widget.collapsedIconColor ??
                            Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
        ClipRect(
          child: Align(
            heightFactor: _heightFactor.value,
            alignment: Alignment.topCenter,
            child: AnimatedBuilder(
              animation: _heightFactor,
              builder: (_, child) => Align(
                heightFactor: _heightFactor.value,
                alignment: Alignment.topCenter,
                child: child,
              ),
              child: Padding(
                padding: widget.childrenPadding ?? EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widget.children,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// AppPopupMenu – replaces PopupMenuButton
// ---------------------------------------------------------------------------
class AppPopupMenu<T> extends StatelessWidget {
  final List<AppPopupMenuItem<T>> items;
  final ValueChanged<T>? onSelected;
  final Widget? icon;
  final EdgeInsetsGeometry? padding;

  const AppPopupMenu({
    super.key,
    required this.items,
    this.onSelected,
    this.icon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showMenu(context),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(8),
        child: icon ??
            HugeIcon(
              icon: HugeIcons.strokeRoundedMoreVertical,
              color: Theme.of(context).colorScheme.onSurface,
            ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero),
            ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (ctx) => Stack(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(ctx),
            child: const SizedBox.expand(),
          ),
          Positioned(
            right: MediaQuery.of(context).size.width - position.right,
            top: position.top,
            child: _AppPopupMenuContent<T>(
              items: items,
              onSelected: (val) {
                Navigator.pop(ctx);
                onSelected?.call(val);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AppPopupMenuContent<T> extends StatelessWidget {
  final List<AppPopupMenuItem<T>> items;
  final ValueChanged<T> onSelected;

  const _AppPopupMenuContent({
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 240),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items.map((item) {
            return GestureDetector(
              onTap: () => onSelected(item.value),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      item.icon!,
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: item.child),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class AppPopupMenuItem<T> {
  final T value;
  final Widget child;
  final Widget? icon;

  const AppPopupMenuItem({
    required this.value,
    required this.child,
    this.icon,
  });
}

// ---------------------------------------------------------------------------
// showAppBottomSheet – replaces showModalBottomSheet
// ---------------------------------------------------------------------------
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isDismissible = true,
  double? height,
  Color? backgroundColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    clipBehavior: Clip.hardEdge,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      height: height ?? MediaQuery.of(ctx).size.height * 0.75,
      decoration: BoxDecoration(
        color: backgroundColor ?? Theme.of(ctx).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color:
                  Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// AppTextField – replaces Material TextField
// ---------------------------------------------------------------------------
class _AppInputTokens {
  static Color borderColor(ThemeData theme, bool hasFocus) {
    return hasFocus
        ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
        : theme.colorScheme.onSurface.withValues(alpha: 0.15);
  }

  static List<BoxShadow>? boxShadow(ThemeData theme, bool hasFocus) {
    if (!hasFocus) return null;
    return [
      BoxShadow(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
        blurRadius: 6,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static TextStyle inputTextStyle(ThemeData theme) {
    return TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: theme.colorScheme.onSurface,
    );
  }

  static TextStyle hintStyle(ThemeData theme) {
    return TextStyle(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
      fontWeight: FontWeight.w400,
    );
  }

  static const EdgeInsets contentPadding =
      EdgeInsets.symmetric(horizontal: 14, vertical: 12);
}

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final bool enabled;
  final bool autofocus;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;
  final Color? cursorColor;
  final bool readOnly;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final List<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;

  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.enabled = true,
    this.autofocus = false,
    this.style,
    this.contentPadding,
    this.cursorColor,
    this.readOnly = false,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _focusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    _hasFocus = _focusNode.hasFocus;
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _hasFocus = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = _AppInputTokens.borderColor(theme, _hasFocus);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: _hasFocus ? 1.5 : 1),
        boxShadow: _AppInputTokens.boxShadow(theme, _hasFocus),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: widget.textInputAction,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        readOnly: widget.readOnly,
        maxLength: widget.maxLength,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        textAlign: widget.textAlign,
        textAlignVertical: widget.textAlignVertical,
        cursorColor: widget.cursorColor ?? theme.colorScheme.onSurface,
        style: widget.style ?? _AppInputTokens.inputTextStyle(theme),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: _AppInputTokens.hintStyle(theme),
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.suffixIcon,
          prefixText: widget.prefixText,
          suffixText: widget.suffixText,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding:
              widget.contentPadding ?? _AppInputTokens.contentPadding,
          counterText: '',
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppTextFormField – replaces Material TextFormField
// ---------------------------------------------------------------------------
class AppTextFormField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final bool enabled;
  final bool autofocus;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;
  final String? initialValue;
  final bool readOnly;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final AutovalidateMode? autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;

  const AppTextFormField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.onFieldSubmitted,
    this.validator,
    this.onSaved,
    this.textInputAction,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.enabled = true,
    this.autofocus = false,
    this.style,
    this.contentPadding,
    this.initialValue,
    this.readOnly = false,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.autovalidateMode,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
  });

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late FocusNode _focusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    _hasFocus = _focusNode.hasFocus;
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AppTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      if (oldWidget.focusNode == null) {
        _focusNode.dispose();
      }
      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_onFocusChange);
      _hasFocus = _focusNode.hasFocus;
    }
  }

  void _onFocusChange() {
    setState(() => _hasFocus = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = _AppInputTokens.borderColor(theme, _hasFocus);
    TextEditingController? effectiveController = widget.controller;
    if (effectiveController != null) {
      try {
        // If a disposed controller is passed during rebuild, fallback safely.
        effectiveController.value;
      } catch (_) {
        effectiveController = null;
      }
    }
    final effectiveInitialValue =
        effectiveController == null ? widget.initialValue : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelText != null) ...[
          Text(
            widget.labelText!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: _hasFocus ? 1.5 : 1),
            boxShadow: _AppInputTokens.boxShadow(theme, _hasFocus),
          ),
          child: TextFormField(
            controller: effectiveController,
            focusNode: _focusNode,
            initialValue: effectiveInitialValue,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureText,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onFieldSubmitted,
            validator: widget.validator,
            onSaved: widget.onSaved,
            textInputAction: widget.textInputAction,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            readOnly: widget.readOnly,
            maxLength: widget.maxLength,
            textCapitalization: widget.textCapitalization,
            autovalidateMode: widget.autovalidateMode,
            inputFormatters: widget.inputFormatters,
            textAlign: widget.textAlign,
            textAlignVertical: widget.textAlignVertical,
            cursorColor: theme.colorScheme.onSurface,
            style: widget.style ?? _AppInputTokens.inputTextStyle(theme),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: _AppInputTokens.hintStyle(theme),
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
              prefixText: widget.prefixText,
              suffixText: widget.suffixText,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding:
                  widget.contentPadding ?? _AppInputTokens.contentPadding,
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// AppSpinner – replaces CircularProgressIndicator / CupertinoActivityIndicator
// ---------------------------------------------------------------------------
class AppSpinner extends StatefulWidget {
  final double size;
  final Color? color;

  const AppSpinner({super.key, this.size = 8, this.color});

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color ??
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final delay = i * 0.2;
          final t = ((_ctrl.value - delay) % 1.0).clamp(0.0, 1.0);
          final scale = 0.5 + 0.5 * sin(t * pi);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.size * 0.4),
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: AppSpinner(size: 10));
  }
}

class AppPullToRefresh extends StatefulWidget {
  const AppPullToRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
    this.triggerDistance = 72,
  });

  final Widget child;
  final Future<void> Function() onRefresh;
  final double triggerDistance;

  @override
  State<AppPullToRefresh> createState() => _AppPullToRefreshState();
}

class _AppPullToRefreshState extends State<AppPullToRefresh> {
  double _dragOffset = 0;
  bool _isRefreshing = false;

  bool get _isArmed => _dragOffset >= widget.triggerDistance;

  Future<void> _triggerRefresh() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
      _dragOffset = widget.triggerDistance;
    });

    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _dragOffset = 0;
        });
      }
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (_isRefreshing) return false;

    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification.metrics.pixels > notification.metrics.minScrollExtent) {
      if (_dragOffset != 0) {
        setState(() => _dragOffset = 0);
      }
      return false;
    }

    if (notification is OverscrollNotification && notification.overscroll < 0) {
      setState(() {
        _dragOffset = (_dragOffset + (-notification.overscroll)).clamp(
          0,
          widget.triggerDistance * 1.6,
        );
      });
    }

    if (notification is ScrollEndNotification) {
      if (_isArmed) {
        unawaited(_triggerRefresh());
      } else if (_dragOffset != 0) {
        setState(() => _dragOffset = 0);
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_dragOffset / widget.triggerDistance).clamp(0.0, 1.0);

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              height: _isRefreshing ? 48 : (_dragOffset > 0 ? 40 : 0),
              alignment: Alignment.center,
              child: Opacity(
                opacity: _isRefreshing ? 1 : progress,
                child: const AppSpinner(size: 6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// AppCheckbox – fully custom, no Material Checkbox.
// ---------------------------------------------------------------------------
class AppCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;
  final Color? activeColor;
  final Color? borderColor;

  const AppCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 20,
    this.activeColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final active = activeColor ?? Theme.of(context).colorScheme.onSurface;
    final border = borderColor ??
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4);
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: value ? active : Colors.transparent,
          borderRadius: BorderRadius.circular(size * 0.25),
          border: Border.all(
            color: value ? active : border,
            width: 1.5,
          ),
        ),
        child: value
            ? HugeIcon(
                icon: HugeIcons.strokeRoundedTick02,
                size: size * 0.7,
                color: value ? Colors.white : Colors.transparent)
            : null,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppSwitch – fully custom toggle.
// ---------------------------------------------------------------------------
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final trackColor = value
        ? Theme.of(context).colorScheme.onSurface
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15);
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: trackColor,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AppDialog – replaces AlertDialog.
// ---------------------------------------------------------------------------
class AppDialog extends StatelessWidget {
  final String? title;
  final String? content;
  final Widget? contentWidget;
  final List<AppDialogAction> actions;

  const AppDialog({
    super.key,
    this.title,
    this.content,
    this.contentWidget,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 300,
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Text(
                title!,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            if (title != null && (content != null || contentWidget != null))
              const SizedBox(height: 12),
            if (contentWidget != null) contentWidget!,
            if (content != null && contentWidget == null)
              Text(
                content!,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: actions.map((a) {
                  return Expanded(
                    child: Padding(
                      padding:
                          EdgeInsets.only(left: actions.indexOf(a) > 0 ? 8 : 0),
                      child: GestureDetector(
                        onTap: a.onPressed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: a.isDestructive
                                ? errorColor
                                : (a.isPrimary
                                    ? Theme.of(context).colorScheme.onSurface
                                    : Colors.transparent),
                            borderRadius: BorderRadius.circular(10),
                            border: (!a.isPrimary && !a.isDestructive)
                                ? Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.2),
                                  )
                                : null,
                          ),
                          child: Text(
                            a.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: (a.isPrimary || a.isDestructive)
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppDialogAction {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isDestructive;

  const AppDialogAction({
    required this.label,
    this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });
}

Future<T?> showAppDialog<T>({
  required BuildContext context,
  String? title,
  String? content,
  Widget? contentWidget,
  List<AppDialogAction> actions = const [],
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black38,
    builder: (_) => AppDialog(
      title: title,
      content: content,
      contentWidget: contentWidget,
      actions: actions,
    ),
  );
}

Future<void> showAppLoading(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black26,
    builder: (_) => const AppLoadingOverlay(),
  );
}

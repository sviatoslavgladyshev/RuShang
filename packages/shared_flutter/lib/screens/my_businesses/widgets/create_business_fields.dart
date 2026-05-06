part of '../views/my_businesses_screen.dart';

class _CreateBusinessSection extends StatelessWidget {
  const _CreateBusinessSection({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.child,
  });

  final String eyebrow;
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(defaultPadding * 1.15),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: blackColor10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: blackColor40,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: blackColor,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: blackColor60,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: defaultPadding),
          child,
        ],
      ),
    );
  }
}

class _CreateBusinessCategoryChip extends StatelessWidget {
  const _CreateBusinessCategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
  });

  final String label;
  final IconData icon;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? blackColor : blackColor10,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isSelected ? 0.1 : 0.03),
            blurRadius: isSelected ? 20 : 10,
            offset: Offset(0, isSelected ? 9 : 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? blackColor : blackColor60),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isSelected ? blackColor : blackColor80,
                  fontWeight: FontWeight.w700,
                ),
          ),
          if (isSelected) ...[
            const SizedBox(width: 10),
            Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: blackColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 12, color: whiteColor),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreateBusinessField extends StatefulWidget {
  const _CreateBusinessField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final String? errorText;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  State<_CreateBusinessField> createState() => _CreateBusinessFieldState();
}

class _CreateBusinessFieldState extends State<_CreateBusinessField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final hasError =
        widget.errorText != null && widget.errorText!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: hasError ? errorColor : blackColor80,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.fromLTRB(
            16,
            widget.maxLines > 1 ? 16 : 12,
            16,
            widget.maxLines > 1 ? 16 : 12,
          ),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: hasError
                  ? errorColor.withValues(alpha: 0.6)
                  : (isFocused ? blackColor40 : blackColor10),
              width: isFocused ? 1.4 : 1,
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 9),
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: widget.maxLines > 1 ? 2 : 0),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: isFocused ? blackColor : blackColor40,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  focusNode: _focusNode,
                  controller: widget.controller,
                  keyboardType: widget.keyboardType,
                  maxLines: widget.maxLines,
                  cursorColor: blackColor,
                  onChanged: widget.onChanged,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: blackColor,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    filled: false,
                    hintText: widget.hintText,
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: blackColor40,
                          height: 1.4,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: errorColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}

class _CreateBusinessLogoPlaceholder extends StatelessWidget {
  const _CreateBusinessLogoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_photo_alternate_outlined, color: blackColor40),
          const SizedBox(height: 5),
          Text(
            'Logo',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: blackColor60,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

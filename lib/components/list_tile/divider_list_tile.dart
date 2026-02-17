import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/components/shadcn_separator.dart';
import 'package:shop/constants.dart';

class DividerListTile extends StatelessWidget {
  const DividerListTile({
    super.key,
    this.isShowForwordArrow = true,
    required this.title,
    required this.press,
    this.leading,
    this.minLeadingWidth,
    this.isShowDivider = true,
  });

  final bool isShowForwordArrow;
  final bool isShowDivider;
  final Widget title;
  final Widget? leading;
  final double? minLeadingWidth;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Theme(
          data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: lightGreyColor.withOpacity(0.06),
          ),
          child: ListTile(
            minLeadingWidth: minLeadingWidth,
            leading: leading,
            onTap: press,
            title: title,
            trailing: isShowForwordArrow
                ? SvgPicture.asset(
                    "assets/icons/miniRight.svg",
                    colorFilter: ColorFilter.mode(
                        Theme.of(context).iconTheme.color!.withOpacity(0.4),
                        BlendMode.srcIn),
                  )
                : null,
          ),
        ),
        if (isShowDivider)
          ShadSeparator.horizontal(
            thickness: 1,
            margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
            color: lightGreyColor,
          ),
      ],
    );
  }
}

class DividerListTileWithTrilingText extends StatelessWidget {
  const DividerListTileWithTrilingText({
    super.key,
    required this.svgSrc,
    required this.title,
    required this.trilingText,
    required this.press,
    this.isShowArrow = true,
  });

  final String svgSrc;
  final String title;
  final String trilingText;
  final VoidCallback press;
  final bool isShowArrow;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Theme(
          data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: lightGreyColor.withOpacity(0.06),
          ),
          child: ListTile(
            onTap: press,
            minLeadingWidth: 24,
            leading: SvgPicture.asset(
              svgSrc,
              height: 24,
              width: 24,
              colorFilter: ColorFilter.mode(
                  Theme.of(context).iconTheme.color!, BlendMode.srcIn),
            ),
            title: Text(
              title,
              style: const TextStyle(fontSize: 14, height: 1),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    trilingText,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 4),
                SvgPicture.asset(
                  "assets/icons/miniRight.svg",
                  colorFilter: ColorFilter.mode(
                      Theme.of(context).iconTheme.color!.withOpacity(0.4),
                      BlendMode.srcIn),
                ),
              ],
            ),
          ),
        ),
        if (isShowArrow)
          ShadSeparator.horizontal(
            thickness: 1,
            margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
            color: lightGreyColor,
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:expandly/l10n/app_localizations.dart';

/// Reusable collection of icon widgets (SVGs + helpers) used across the app.
class CategoryIcons {
  // WeChat SVG (kept inline so it can be used without adding new asset files)
  // SVG content for the WeChat logo (paths only) — background removed so we can render it on a circular background
  static const String _weChatIconSvg = r'''<?xml version="1.0" encoding="utf-8"?>
<svg width="800px" height="800px" viewBox="0 0 300 300" xmlns="http://www.w3.org/2000/svg">
<g fill="#FFFFFF">
<path d="M200.803 111.88c-24.213 1.265-45.268 8.605-62.362 25.188-17.271 16.754-25.155 37.284-23 62.734-9.464-1.172-18.084-2.462-26.753-3.192-2.994-.252-6.547.106-9.083 1.537-8.418 4.75-16.488 10.113-26.053 16.092 1.755-7.938 2.891-14.889 4.902-21.575 1.479-4.914.794-7.649-3.733-10.849-29.066-20.521-41.318-51.232-32.149-82.85 8.483-29.25 29.315-46.989 57.621-56.236 38.635-12.62 82.054.253 105.547 30.927 8.485 11.08 13.688 23.516 15.063 38.224zm-111.437-9.852c.223-5.783-4.788-10.993-10.74-11.167-6.094-.179-11.106 4.478-11.284 10.483-.18 6.086 4.475 10.963 10.613 11.119 6.085.154 11.186-4.509 11.411-10.435zm58.141-11.171c-5.974.11-11.022 5.198-10.916 11.004.109 6.018 5.061 10.726 11.204 10.652 6.159-.074 10.83-4.832 10.772-10.977-.051-6.032-4.981-10.79-11.06-10.679z"/>
<path d="M255.201 262.83c-7.667-3.414-14.7-8.536-22.188-9.318-7.459-.779-15.3 3.524-23.104 4.322-23.771 2.432-45.067-4.193-62.627-20.432-33.397-30.89-28.625-78.254 10.014-103.568 34.341-22.498 84.704-14.998 108.916 16.219 21.129 27.24 18.646 63.4-7.148 86.284-7.464 6.623-10.15 12.073-5.361 20.804.884 1.612.985 3.653 1.498 5.689zm-87.274-84.499c4.881.005 8.9-3.815 9.085-8.636.195-5.104-3.91-9.385-9.021-9.406-5.06-.023-9.299 4.318-9.123 9.346.166 4.804 4.213 8.69 9.059 8.696zm56.261-18.022c-4.736-.033-8.76 3.844-8.953 8.629-.205 5.117 3.772 9.319 8.836 9.332 4.898.016 8.768-3.688 8.946-8.562.19-5.129-3.789-9.364-8.829-9.399z"/>
</g>
</svg>
''';

  /// Return a widget for WeChat icon
  static Widget weChat({double size = 24}) {
    // Render a circular green background with the white WeChat SVG centered inside
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFF2DC100),
      child: SvgPicture.string(
        _weChatIconSvg,
        width: size * 0.78,
        height: size * 0.78,
      ),
    );
  }

  // Telegram icon paths (white) rendered on a circular blue background
  static const String _telegramIconSvg = r'''<?xml version="1.0" encoding="utf-8"?>
<svg viewBox="0 0 240 240" xmlns="http://www.w3.org/2000/svg">
<g fill="#FFFFFF">
<path d="M98 175c-3.9 0-3.2-1.5-4.6-5.2L82 132.2 152.8 88l8.3 2.2-6.9 18.8L98 175z"/>
<path d="M98 175c3 0 4.3-1.4 6-3 2.6-2.5 36-35 36-35l-20.5-5-19 12-2.5 30v1z"/>
<path d="M100 144.4l48.4 35.7c5.5 3 9.5 1.5 10.9-5.1L179 82.2c2-8.1-3.1-11.7-8.4-9.3L55 117.5c-7.9 3.2-7.8 7.6-1.4 9.5l29.7 9.3L152 93c3.2-2 6.2-.9 3.8 1.3L100 144.4z"/>
</g>
</svg>
''';

  static Widget telegram({double size = 24}) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFF37AEE2),
      child: SvgPicture.string(
        _telegramIconSvg,
        width: size * 0.9,
        height: size * 0.9,
      ),
    );
  }

  // Instagram white paths rendered on a circular gradient background
  static const String _instagramIconSvg = r'''<?xml version="1.0" encoding="utf-8"?>
<svg viewBox="0 0 32 32" xmlns="http://www.w3.org/2000/svg">
<g fill="#FFFFFF">
<path d="M23 10.5C23 11.3284 22.3284 12 21.5 12C20.6716 12 20 11.3284 20 10.5C20 9.67157 20.6716 9 21.5 9C22.3284 9 23 9.67157 23 10.5Z"/>
<path fill-rule="evenodd" clip-rule="evenodd" d="M16 21C18.7614 21 21 18.7614 21 16C21 13.2386 18.7614 11 16 11C13.2386 11 11 13.2386 11 16C11 18.7614 13.2386 21 16 21ZM16 19C17.6569 19 19 17.6569 19 16C19 14.3431 17.6569 13 16 13C14.3431 13 13 14.3431 13 16C13 17.6569 14.3431 19 16 19Z"/>
<path fill-rule="evenodd" clip-rule="evenodd" d="M6 15.6C6 12.2397 6 10.5595 6.65396 9.27606C7.2292 8.14708 8.14708 7.2292 9.27606 6.65396C10.5595 6 12.2397 6 15.6 6H16.4C19.7603 6 21.4405 6 22.7239 6.65396C23.8529 7.2292 24.7708 8.14708 25.346 9.27606C26 10.5595 26 12.2397 26 15.6V16.4C26 19.7603 26 21.4405 25.346 22.7239C24.7708 23.8529 23.8529 24.7708 22.7239 25.346C21.4405 26 19.7603 26 16.4 26H15.6C12.2397 26 10.5595 26 9.27606 25.346C8.14708 24.7708 7.2292 23.8529 6.65396 22.7239C6 21.4405 6 19.7603 6 16.4V15.6ZM15.6 8H16.4C18.1132 8 19.2777 8.00156 20.1779 8.0751C21.0548 8.14674 21.5032 8.27659 21.816 8.43597C22.5686 8.81947 23.1805 9.43139 23.564 10.184C23.7234 10.4968 23.8533 10.9452 23.9249 11.8221C23.9984 12.7223 24 13.8868 24 15.6V16.4C24 18.1132 23.9984 19.2777 23.9249 20.1779C23.8533 21.0548 23.7234 21.5032 23.564 21.816C23.1805 22.5686 22.5686 23.1805 21.816 23.564C21.5032 23.7234 21.0548 23.8533 20.1779 23.9249C19.2777 23.9984 18.1132 24 16.4 24H15.6C13.8868 24 12.7223 23.9984 11.8221 23.9249C10.9452 23.8533 10.4968 23.7234 10.184 23.564C9.43139 23.1805 8.81947 22.5686 8.43597 21.816C8.27659 21.5032 8.14674 21.0548 8.0751 20.1779C8.00156 19.2777 8 18.1132 8 16.4V15.6C8 13.8868 8.00156 12.7223 8.0751 11.8221C8.14674 10.9452 8.27659 10.4968 8.43597 10.184C8.81947 9.43139 9.43139 8.81947 10.184 8.43597C10.4968 8.27659 10.9452 8.14674 11.8221 8.0751C12.7223 8.00156 13.8868 8 15.6 8Z"/>
</g>
</svg>
''';

  static Widget instagram({double size = 24}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Color(0xFFB13589), Color(0xFFC62F94), Color(0xFF8A3AC8)]),
      ),
      child: Center(
        child: SvgPicture.string(
          _instagramIconSvg,
          width: size * 0.9,
          height: size * 0.9,
        ),
      ),
    );
  }

  // Phone icon (white path) rendered on a circular green gradient background
  static const String _phoneIconSvg = r'''<?xml version="1.0" encoding="UTF-8"?>
<svg viewBox="0 0 1024 1024" xmlns="http://www.w3.org/2000/svg">
<path d="M235.208333,446.779167 C197.264583,378.020833 182.8,322.589834 182.8,285.15 C182.8,247.710166 192.003056,236.971962 201.341632,228.296918 C210.680208,219.621875 252.790625,193.671875 259.965625,188.832292 C267.140625,183.992708 294.525,174.5875 311.698155,199.27951 C328.87131,223.971519 361.210417,273.547917 383.50625,306.482292 C418.492708,353.13125 390.619792,373.609375 381.616667,385.883333 C365.049683,408.469098 355.510417,414.039706 355.510417,441.772917 C355.510417,469.506127 433.054201,548.297169 451.595833,567.710417 C469.996421,586.97599 547.262176,654.677552 571.204167,658.297917 C595.314583,661.94375 627.591625,636.430123 634.454167,629.960417 C669.364583,603.170833 689.070833,623.48125 705.151258,632.309752 C721.231683,641.138253 793.886212,686.389512 816.401051,701.642778 C837.591488,716.896044 836.267086,740.469273 836.267086,740.469273 C836.267086,740.469273 821.191667,784.458353 787.264201,818.122263 C778.922405,826.399257 764.749362,836.148849 728.9905,836.148849 C693.231637,836.148849 655.025,829.620833 564.225,779.708333 C489.928962,738.868014 419.104098,674.914834 382.020833,637.475 C343.613167,600.035166 278.55078,525.320544 235.208333,446.779167 Z" fill="#FFFFFF"/>
</svg>
''';

  static Widget phone({double size = 24}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFF01B41F), Color(0xFF009E1A)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
      child: Center(
        child: SvgPicture.string(
          _phoneIconSvg,
          width: size * 0.9,
          height: size * 0.9,
        ),
      ),
    );
  }

  /// Return a representative icon widget for a category title.
  /// Falls back to a Material icon when SVG is not provided.
  static Widget categoryIconForTitle(BuildContext context, String title, {double size = 28}) {
    final l10n = AppLocalizations.of(context)!;
    if (title == l10n.restaurants) return Icon(Icons.restaurant, size: size, color: Theme.of(context).colorScheme.primary);
    if (title == l10n.entertainment) return Icon(Icons.movie, size: size, color: Theme.of(context).colorScheme.primary);
    if (title == l10n.food) return Icon(Icons.fastfood, size: size, color: Theme.of(context).colorScheme.primary);
    if (title == l10n.business) return Icon(Icons.business_center, size: size, color: Theme.of(context).colorScheme.primary);
    if (title == l10n.beauty) return Icon(Icons.spa, size: size, color: Theme.of(context).colorScheme.primary);
    // default
    return Icon(Icons.category, size: size, color: Theme.of(context).colorScheme.primary);
  }
}

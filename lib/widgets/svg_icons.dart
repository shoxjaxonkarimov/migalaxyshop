import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgIcons {
  static const String _iphoneSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <rect x="5" y="2" width="14" height="20" rx="3" ry="3"></rect>
  <line x1="12" y1="18" x2="12.01" y2="18"></line>
  <path d="M10 4h4"></path>
</svg>
''';

  static const String _headphonesSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M3 18v-6a9 9 0 0 1 18 0v6"></path>
  <path d="M21 19a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3zM3 19a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2H3z"></path>
</svg>
''';

  static const String _watchSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="12" r="7"></circle>
  <polyline points="12 9 12 12 13.5 13.5"></polyline>
  <path d="M16.51 17.35l-.85 3.65a1 1 0 0 1-.97.77H9.31a1 1 0 0 1-.97-.77l-.85-3.65"></path>
  <path d="M7.49 6.65l.85-3.65a1 1 0 0 1 .97-.77h5.38a1 1 0 0 1 .97.77l.85 3.65"></path>
</svg>
''';

  static const String _speakerSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <rect x="4" y="2" width="16" height="20" rx="2" ry="2"></rect>
  <circle cx="12" cy="14" r="4"></circle>
  <line x1="12" y1="6" x2="12.01" y2="6"></line>
</svg>
''';

  static const String _voucherSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M2 9a3 3 0 0 1 0 6v4a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-4a3 3 0 0 1 0-6V5a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2v4z"></path>
  <path d="M13 11l2 2 4-4"></path>
</svg>
''';

  static const String _giftSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="20 12 20 22 4 22 4 12"></polyline>
  <rect x="2" y="7" width="20" height="5"></rect>
  <line x1="12" y1="22" x2="12" y2="7"></line>
  <path d="M12 7H7.5a2.5 2.5 0 0 1 0-5C11 2 12 7 12 7z"></path>
  <path d="M12 7h4.5a2.5 2.5 0 0 0 0-5C13 2 12 7 12 7z"></path>
</svg>
''';

  static const String _telegramSvg = '''
<svg viewBox="0 0 24 24" fill="currentColor">
  <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm4.64 6.8c-.15 1.58-.8 5.42-1.13 7.19-.14.75-.42 1-.68 1.03-.58.05-1.02-.38-1.58-.75-.88-.58-1.38-.94-2.23-1.5-.99-.65-.35-1.01.22-1.59.15-.15 2.71-2.48 2.76-2.69.01-.03.01-.14-.07-.2-.08-.06-.19-.04-.27-.02-.12.02-1.96 1.25-5.54 3.69-.52.36-1 .54-1.43.53-.48-.01-1.4-.27-2.09-.49-.84-.27-1.51-.42-1.45-.89.03-.25.38-.51 1.07-.78 4.2-1.83 7.01-3.04 8.42-3.63 4.01-1.67 4.84-1.96 5.39-1.97.12 0 .39.03.57.17.15.12.2.28.22.42.02.14.01.32 0 .42z"/>
</svg>
''';

  static const String _instagramSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect>
  <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path>
  <line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line>
</svg>
''';

  static Widget getIconByName(
    String iconName, {
    double size = 24,
    Color color = Colors.white,
  }) {
    String rawSvg;
    switch (iconName.toLowerCase()) {
      case 'iphone':
        rawSvg = _iphoneSvg;
        break;
      case 'headphones':
        rawSvg = _headphonesSvg;
        break;
      case 'watch':
        rawSvg = _watchSvg;
        break;
      case 'speaker':
        rawSvg = _speakerSvg;
        break;
      case 'voucher':
        rawSvg = _voucherSvg;
        break;
      case 'telegram':
        rawSvg = _telegramSvg;
        break;
      case 'instagram':
        rawSvg = _instagramSvg;
        break;
      default:
        rawSvg = _giftSvg;
        break;
    }

    return SvgPicture.string(
      rawSvg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

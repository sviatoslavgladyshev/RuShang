import 'dart:convert';

class HttpJson {
  HttpJson._();

  static dynamic decode(String body, {required String context}) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return <String, dynamic>{};

    if (_looksLikeHtml(trimmed)) {
      throw FormatException(
        'Expected JSON for $context, but received HTML. '
        'Check API URL, auth, or upstream server configuration.',
      );
    }

    try {
      return jsonDecode(trimmed);
    } on FormatException {
      final preview = trimmed.length > 120
          ? '${trimmed.substring(0, 120)}...'
          : trimmed;
      throw FormatException(
        'Invalid JSON for $context. Response starts with: $preview',
      );
    }
  }

  static bool _looksLikeHtml(String text) {
    final lower = text.toLowerCase();
    return lower.startsWith('<!doctype html') ||
        lower.startsWith('<html') ||
        lower.startsWith('<head') ||
        lower.startsWith('<body');
  }
}

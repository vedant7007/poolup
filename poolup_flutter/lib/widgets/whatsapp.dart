import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/errors.dart';

/// Public link to the PoolUp web app, used in shared messages.
String appLink() {
  if (kIsWeb && Uri.base.hasAuthority) {
    final host = Uri.base.host;
    if (host != 'localhost' && host != '127.0.0.1') return Uri.base.origin;
  }
  return 'https://poolup.serverpod.space';
}

/// Opens WhatsApp with [text] prefilled (the person picks the chat). Free,
/// no account needed: https://wa.me/?text=... works on phones and on the
/// web. If nothing can open it, the text goes to the clipboard and
/// [fallbackMessage] is shown.
Future<void> shareOnWhatsApp(
  String text, {
  required String fallbackMessage,
}) async {
  HapticFeedback.lightImpact();
  final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: text));
  scaffoldMessengerKey.currentState?.showSnackBar(
    SnackBar(content: Text(fallbackMessage)),
  );
}

/// WhatsApp brand green, used only for the WhatsApp icon tint.
const whatsAppGreen = Color(0xFF1FA855);

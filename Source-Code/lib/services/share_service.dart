import 'package:flutter/services.dart';

import '../models/service_request.dart';

/// Platform-safe sharing helper copying formatted request details to the clipboard.
class ShareService {
  const ShareService();

  Future<String> shareRequest(ServiceRequest request) async {
    final summary = StringBuffer()
      ..writeln('Servixa Request: ${request.title}')
      ..writeln('Category: ${request.category.label}')
      ..writeln('Status: ${request.status.label}${request.isUrgent ? ' (Urgent)' : ''}')
      ..writeln('Area: ${request.neighbourhood} — ${request.locationDetail}')
      ..writeln('Details: ${request.description}');

    final text = summary.toString().trim();
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      // Fallback silently in environments without clipboard service.
    }
    return text;
  }
}

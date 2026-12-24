// The server's start: mail for password resets and address confirmations,
// from the environment. Imports only dartvel_core, so the web build leaves it out.
import 'dart:io' as io;

import 'package:dartvel_core/dartvel.dart';

@DVBoot(entries: {DVEntryKind.server})
Future<void> _startOrganiser(DVBoot boot) async {
  final Map<String, String> environment = io.Platform.environment;
  final String smtpHost = environment['ORGANISER_SMTP_HOST'] ?? '';
  if (smtpHost.isEmpty) return;
  const DVNotificationsService().mail.useProvider(SmtpMailProvider(host: smtpHost, port: int.tryParse(environment['ORGANISER_SMTP_PORT'] ?? '') ?? 25, clientName: 'organiser'));
  const DVNotificationsService().useMailSender(DVMailAddress(environment['ORGANISER_MAIL_FROM'] ?? 'alerts@danieleffiong.com', name: 'Organiser'));
}

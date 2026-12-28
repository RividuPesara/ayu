import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

// the backend sends these in english and stores them, so only the display changes
const Map<String, String> _keys = {
  'normal': 'server.normal',
  'anxiety': 'server.anxiety',
  'stress': 'server.stress',
  'depression': 'server.depression',
  'fragile': 'server.fragile',
  'mainly low': 'server.mainlyLow',
  'mainly neutral': 'server.mainlyNeutral',
  'maybe reach out to someone you trust, you’re not alone': 'server.fragileMessage',
  'take it easy today and give yourself a few breaks.': 'server.lowMessage',
  'you’re doing okay, keep checking in with yourself': 'server.neutralMessage',
  'capsule': 'tracker.typeCapsule',
  'injection': 'tracker.typeInjection',
  'jan': 'month.short.1',
  'feb': 'month.short.2',
  'mar': 'month.short.3',
  'apr': 'month.short.4',
  'may': 'month.short.5',
  'jun': 'month.short.6',
  'jul': 'month.short.7',
  'aug': 'month.short.8',
  'sep': 'month.short.9',
  'oct': 'month.short.10',
  'nov': 'month.short.11',
  'dec': 'month.short.12',
  'mon': 'weekday.short.1',
  'tue': 'weekday.short.2',
  'wed': 'weekday.short.3',
  'thu': 'weekday.short.4',
  'fri': 'weekday.short.5',
  'sat': 'weekday.short.6',
  'sun': 'weekday.short.7',
};

String serverText(BuildContext context, String value) {
  final key = _keys[value.trim().toLowerCase()];
  return key == null || !context.isSinhala ? value : context.t(key);
}

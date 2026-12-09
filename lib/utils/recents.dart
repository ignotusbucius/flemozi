import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

/// Recently used emojis / GIFs, most recent first, persisted in the config box.
const recentEmojisKey = 'recentEmojis';
const recentGifsKey = 'recentGifs';
const maxRecents = 20;

bool _frozen = false;
Timer? _thawTimer;
final _shown = <String, List<String>>{};

List<String> _stored(String key) {
  final raw = Hive.box('flemozi.config').get(key, defaultValue: const []);
  return (raw as List).whereType<String>().toList();
}

Future<void> recordRecent(String key, String value) async {
  final list = _stored(key)
    ..remove(value)
    ..insert(0, value);
  if (list.length > maxRecents) list.removeRange(maxRecents, list.length);
  await Hive.box('flemozi.config').put(key, list);
}

/// The list to display. While an auto-paste is hiding and re-showing the
/// picker the list is frozen, so the "Recently used" row does not reshuffle
/// under the pointer when inserting several items in a row; the new order
/// shows up the next time the picker is opened or the tab is switched.
List<String> displayedRecents(String key) {
  if (!_frozen || !_shown.containsKey(key)) _shown[key] = _stored(key);
  return _shown[key]!;
}

void freezeRecents() {
  _thawTimer?.cancel();
  _frozen = true;
}

void thawRecentsSoon() {
  _thawTimer?.cancel();
  _thawTimer = Timer(const Duration(seconds: 1), () => _frozen = false);
}

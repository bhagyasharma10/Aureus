import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preference_provider.dart';

const _morning = [
  'Good morning',
  'Rise and shine',
  'Morning',
  'Off to a good start',
];

const _afternoon = [
  'Good afternoon',
  'Hope your day is going well',
  'Afternoon',
  'Making progress today',
];

const _evening = [
  'Good evening',
  'Winding down',
  'Evening',
  'Hope today went well',
];

const _night = [
  'Working late',
  'Still going',
  'Good evening',
  'Burning the midnight oil',
];

/// A short, time-of-day-aware greeting for the Dashboard header.
/// Computed once per session (cached by Riverpod until
/// [profileNameProvider] changes) rather than re-randomized on every
/// navigation -- a greeting that changes every time you look at it
/// reads as broken, not lively.
final greetingProvider = Provider<String>((ref) {
  final name = ref.watch(profileNameProvider).trim();

  final hour = DateTime.now().hour;
  final pool = hour < 12
      ? _morning
      : hour < 17
          ? _afternoon
          : hour < 22
              ? _evening
              : _night;

  final phrase = pool[Random().nextInt(pool.length)];

  return name.isEmpty ? '$phrase!' : '$phrase, $name';
});
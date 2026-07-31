import 'package:flutter/widgets.dart';

final class AppRadius {
  AppRadius._();

  static const Radius small = Radius.circular(8);

  static const Radius medium = Radius.circular(12);

  static const Radius large = Radius.circular(16);

  static const Radius extraLarge = Radius.circular(24);

  static const BorderRadius card =
      BorderRadius.all(medium);

  static const BorderRadius dialog =
      BorderRadius.all(large);

  static const BorderRadius button =
      BorderRadius.all(medium);
}
import 'package:flutter/material.dart';

final class AureusMotion {
  AureusMotion._();

  static const Duration instant =
      Duration(milliseconds: 100);

  static const Duration fast =
      Duration(milliseconds: 200);

  static const Duration normal =
      Duration(milliseconds: 300);

  static const Duration slow =
      Duration(milliseconds: 500);

  static const Curve standard =
      Curves.easeInOutCubic;

  static const Curve emphasized =
      Curves.easeOutCubic;

  static const Curve decelerate =
      Curves.easeOut;

  static const Curve accelerate =
      Curves.easeIn;
}
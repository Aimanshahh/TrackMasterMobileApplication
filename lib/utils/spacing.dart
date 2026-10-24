import 'package:flutter/material.dart';
import 'size_config.dart';

class Spacing {
  Spacing._();

  static EdgeInsets all(double val) =>
      EdgeInsets.all(SizeConfig.widthMultiplier * val);

  static EdgeInsets h(double val) =>
      EdgeInsets.symmetric(horizontal: SizeConfig.widthMultiplier * val);

  static EdgeInsets v(double val) =>
      EdgeInsets.symmetric(vertical: SizeConfig.heightMultiplier * val);

  static EdgeInsets hv(double h, double v) => EdgeInsets.symmetric(
        horizontal: SizeConfig.widthMultiplier * h,
        vertical: SizeConfig.heightMultiplier * v,
      );

  static EdgeInsets only({
    double left = 0,
    double right = 0,
    double top = 0,
    double bottom = 0,
  }) =>
      EdgeInsets.only(
        left: SizeConfig.widthMultiplier * left,
        right: SizeConfig.widthMultiplier * right,
        top: SizeConfig.heightMultiplier * top,
        bottom: SizeConfig.heightMultiplier * bottom,
      );

  static Widget x(double val) =>
      SizedBox(width: SizeConfig.widthMultiplier * val);

  static Widget y(double val) =>
      SizedBox(height: SizeConfig.heightMultiplier * val);

  // ─── BORDER RADIUS ──────────────────────────────────────────────────────────
  static BorderRadius radius(double val) =>
      BorderRadius.circular(SizeConfig.widthMultiplier * val);

  static BorderRadius radiusOnly({
    double topLeft = 0,
    double topRight = 0,
    double bottomLeft = 0,
    double bottomRight = 0,
  }) =>
      BorderRadius.only(
        topLeft: Radius.circular(SizeConfig.widthMultiplier * topLeft),
        topRight: Radius.circular(SizeConfig.widthMultiplier * topRight),
        bottomLeft: Radius.circular(SizeConfig.widthMultiplier * bottomLeft),
        bottomRight: Radius.circular(SizeConfig.widthMultiplier * bottomRight),
      );

  // ─── ICON SIZE ──────────────────────────────────────────────────────────────
  static double icon(double val) => SizeConfig.widthMultiplier * val;

  // ─── FONT SIZE ──────────────────────────────────────────────────────────────
  static double font(double val) => SizeConfig.textMultiplier * val;
}

import 'package:flutter/material.dart';

/// Full design-system color palette for TrackMaster.
/// DO NOT use raw color literals anywhere else in the project — always reference AppColors.
class AppColors {
  AppColors._();

  static const Color kGrayBackground = Color(0XFFECECEC);
  static const Color kPrimary = Color(0xFFFF0000);
  static const Color kBorderRed = Color(0xffAE031E);
  static const Color kTrackRed = Color(0xFFFFC9C9);
  static const Color kgreenLight = Color(0xffBCD414);
  static const Color kbackground = Color(0xFFECE6E6);
  static const Color korangelight = Color(0XFFFF7F2E);
  static const Color kbluelight = Color(0XFF67A8FF);
  static const Color kgrey = Color(0xFF9E9E9E);
  static const Color kerror = Color(0xFFF44336);
  static const Color kWhite = Color(0xFFFFFFFF);
  static const Color kbottomsheet = Color(0xFFECECEC);
  // App-wide background color
  static const Color kAppBackground = Color(0xFFFCFDFF);

  static const Color kGrey50 = Color(0xFFBFC6CC);
  static const Color kGrey40 = Color(0xFF829597);
  static const Color kLightGreyBorder = Color(0xFFF0F3F2);
  static const Color kLighterGreyBorderColor = Color(0xFFDBDCDE);
  static const Color kGreyFillColor = Color(0xFFEFF0F1);

  // Sign-in screen semantic colors
  static const Color kSubtitleColor =
      Color(0xFF575757); // subtitle & field label text
  static const Color kHintIconColor =
      Color(0xFF8C8FA5); // hint text & prefix/suffix icons

  // Footer Button disable Color
  static const Color kdisableColor = Color(0xFFE7E8F8);
  static const Color kdisableTxtColor = Color(0xFFA29DDC);

  static const Color disableButtonBorderColor = Color(0xFFD4D5F1);
  static const Color kTransparent = Color(0x00000000);
  static const Color kBlack = Color(0xFF000000);
  static const Color kRed = Color(0xFFF44336);
  static const Color klightRedColor = Color(0xFFE9655D);
  static const Color klightYellowColor = Color(0xFFDBDD62);
  static const Color klightGreenColor = Color(0xFF71C370);

  static const Color klightGrey = Color(0XFFF2F2F2);
  static const Color kborderGrey = Color(0XFF6F6F6F);

  static const Color kLightOrangeDotColor = Color(0xFFFF8A7F);
  static const Color yellowishBrownColor = Color(0xFFEAC46D);
  static const Color pinkColor = Color(0xFFE991A3);
  static const Color skyBlueColor = Color(0xFF57A1D7);
  static const Color greenColor = Color(0xFF7FB994);
  static const Color kbackgroundColor = Color(0xFFD8D8D8);
  static const Color kdimblueColor = Color(0xFF333B69);

  static const Color kgreydark = Color(0xFF858585);

  // Custom graph colors
  static const Color graphParked = Color(0xFFD592CD);
  static const Color graphRunning = Color(0xFFA53D86);
  static const Color graphIdle = Color(0xFFE91E63);
  static const Color graphInactive = Color(0xFFE57373);

  // Custom settings colors
  static const Color referEmailBlue = Color(0XFF325CF0);
  static const Color earnedPointsGreen = Color(0XFF0EBA0A);
  static const Color dropdownBg = Color(0XFFD9D9D9);
  static const Color kDriveStartRed = Color(0xffF34949);
  static const Color kDriveEndRed = Color(0xffFF5F68);
  static const Color kVehicleSummaryAppBarBg = Color(0xffe32a46);
  static const Color kVehicleSummaryContainerBg = Color(0xffED2F4D);
  static const Color kCyan = Color(0xFF00BCD4);
  static const Color kGreenAccent = Color(0xFF69F0AE);

  // New semantic colors to replace raw colors
  static const Color kLightRedBg = Color(0xFFFEEAEA);
  static const Color kWhatsAppGreen = Color(0xFF25D366);
  static const Color kLightRedHighlight = Color(0xFFFFF0F0);
  static const Color kLightGreyBg = Color(0xFFF5F5F5);
  static const Color kSpeedometerMediumPink = Color(0xFFFA6E6E);
  static const Color kScaffoldBg = kAppBackground;

  // Premium, decent color representing 'Parked' state (trendy indigo-violet)
  static const Color kParkedColor = Color(0xFF6C5DD3);

  // ─── Playback screen colors ────────────────────────────────────────────────
  /// Play/Pause button background (charcoal near-black)
  static const Color kPlayPauseButton = Color(0xFF212121);

  // ─── Shared Header Gradient ────────────────────────────────────────────────
  static const LinearGradient kHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kBorderRed, kPrimary],
  );
}

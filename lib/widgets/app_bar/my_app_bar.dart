import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:track_master/widgets/button/circular_icon_button.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double height;
  final double elevation;
  final double bottomHeight;
  final String? title;
  final String? backIcon;
  final bool isBack;
  final bool isHome;
  final Widget? bottomWidget;
  final bool isCenter;
  final bool isWidget;
  final String? actionTitle;
  final Widget? actionWidget;
  final Function()? onTapAction;
  final Function()? onTapBack;

  const MyAppBar({
    super.key,
    this.title,
    this.elevation = 0,
    this.backIcon,
    this.isBack = false,
    this.isCenter = true,
    this.isHome = false,
    this.bottomWidget,
    this.height = kToolbarHeight,
    this.bottomHeight = 30.0,
    this.actionTitle,
    this.actionWidget,
    this.onTapBack,
    this.onTapAction,
    this.isWidget = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      elevation: elevation,
      backgroundColor: AppColors.kWhite,
      systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.kWhite),
      centerTitle: isCenter,
      flexibleSpace: isWidget
          ? Padding(
              padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CircularIconButton(
                      icon: Icons.arrow_back_ios_new,
                      onTap: onTapBack ??
                          () {
                            Nav.back();
                          },
                    ),
                  ),
                  Text(
                    title!,
                    style: const TextStyle(
                      color: AppColors.kBlack,
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            )
          : null,
      title: isWidget
          ? null
          : title != null
              ? CustomTextWidget(
                  text: title ?? "",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                    color: AppColors.kBlack,
                  ),
                )
              : isHome
                  ? const SizedBox(
                      child: Icon(Icons.abc_outlined),
                    )
                  : null,
      actions: [
        if (onTapAction != null && actionWidget == null)
          GestureDetector(
            onTap: onTapAction,
            child: Row(
              children: [
                CustomTextWidget(
                  text: actionTitle ?? "",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.kWhite,
                  ),
                ),
                const SizedBox(
                  width: 16,
                )
              ],
            ),
          ),
        if (onTapAction != null && actionWidget != null) actionWidget!
      ],
      bottom: bottomWidget != null
          ? PreferredSize(
              preferredSize: Size.fromHeight(bottomHeight),
              child: bottomWidget!,
            )
          : null,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}

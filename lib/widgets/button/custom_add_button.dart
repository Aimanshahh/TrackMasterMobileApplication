import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';

class CustomAddButton extends StatelessWidget {
  final Color color;
  final IconData icon;
  final bool isCheck;
  const CustomAddButton({
    super.key,
    this.color = AppColors.kBlack,
    this.icon = Icons.add,
    this.isCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 15.0),
      child: Container(
        height: 31,
        width: 31,
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(5),
        ),
        child: isCheck
            ? null
            : Center(
                child: Icon(icon, size: 18, color: color),
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';

class CustomDrawerHeader extends StatelessWidget {
  const CustomDrawerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40, bottom: 40, left: 20),
      child: Row(
        children: [
          // Profile Image with border
          Stack(
            children: [
              const CircleAvatar(
                radius: 35,
                backgroundImage: NetworkImage('https://res.cloudinary.com/demo/image/facebook/s--ZuJGmG2B--/65646572251'),
              ),
              // Green dot indicator
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  height: 15,
                  width: 15,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.klightGreenColor,
                    border: Border.all(
                      color: AppColors.klightGreenColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // User Information
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jackson D.',
                style: TextStyle(
                  color: AppColors.kWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Admin',
                style: TextStyle(
                  color: AppColors.kWhite.withValues(alpha: 0.70),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Back arrow
          Container(
            height: 50,
            width: 50,
            decoration: const BoxDecoration(
                  color: AppColors.klightGreenColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25,),
                    bottomLeft: Radius.circular(25,),
                  )
            ),
            child: Center(
              child: IconButton(
                onPressed: () {
                  Nav.back();
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.kWhite,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:track_master/widgets/drawer/custom_drawer_header.dart';
import 'package:track_master/widgets/drawer/custom_drawer_items.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFF0F172A), // Background color of the drawer
        child: const Column(
          children: [
            // Profile Section
            CustomDrawerHeader(),
            // Menu Items
            CustomDrawerItems()
          ],
        ),
      ),
    );
  }
}

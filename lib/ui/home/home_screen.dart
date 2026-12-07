import 'package:evently_app/core/utils/context_extention.dart';
import 'package:evently_app/core/utils/icons_extension.dart';
import 'package:evently_app/ui/event_managment/event_managment_screen.dart';
import 'package:evently_app/ui/home/tabs/favorite_tab.dart';
import 'package:evently_app/ui/home/tabs/home_tab.dart';
import 'package:evently_app/ui/home/tabs/profile_tab.dart';
import 'package:flutter/material.dart';
import 'package:iconsx_plus/iconsx_plus.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "/home";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  List<Widget> tabs = [
    HomeTab(),
    FavoriteTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: tabs[selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, EventManagementScreen.routeName);
        },
        child: Icons.add.toIcon,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Iconsax.home_outline.toIcon,
            activeIcon: Iconsax.home_bold.toIcon,
            label: context.locale.home,
          ),
          BottomNavigationBarItem(
            icon: Iconsax.heart_outline.toIcon,
            activeIcon: Iconsax.heart_bold.toIcon,
            label: context.locale.favorite,
          ),
          BottomNavigationBarItem(
            icon: Iconsax.user_outline.toIcon,
            activeIcon: Iconsax.user_bold.toIcon,
            label: context.locale.profile,
          ),
        ],
      ),
    );
  }
}

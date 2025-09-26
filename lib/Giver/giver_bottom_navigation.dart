import 'package:credbro/Giver/giver_home_page.dart';
import 'package:credbro/Giver/giver_messaging.dart';
import 'package:credbro/Giver/giver_profile_page.dart';
import 'package:credbro/Giver/giver_wishlist.dart';
import 'package:flutter/material.dart';

class GiverBottomNavigation extends StatefulWidget {
  const GiverBottomNavigation({super.key});

  @override
  State<GiverBottomNavigation> createState() => _GiverBottomNavigationState();
}

class _GiverBottomNavigationState extends State<GiverBottomNavigation> {

  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const GiverHomePage(),
    const GiverMessaging(),
    const GiverWishlist(),
    const GiverProfilePage(),
  ];

  final List<String> _iconPaths = [
    'assets/icons/home.png',
    'assets/icons/wallet.png',
    'assets/icons/analysis.png',
    'assets/icons/user.png',
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF3B6AFF),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        padding: EdgeInsets.symmetric(
          vertical: screenWidth * 0.040,
          horizontal: screenWidth * 0.1,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(_iconPaths.length, (index) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = index;
                });
              },
              child: Opacity(
                opacity: _selectedIndex == index ? 1.0 : 0.4,
                child: Image.asset(
                  _iconPaths[index],
                  height: screenWidth * 0.12,
                  color: Colors.white,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

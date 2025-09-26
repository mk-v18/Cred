import 'package:credbro/Taker/taker_home_page.dart';
import 'package:credbro/Taker/taker_message.dart';
import 'package:credbro/Taker/taker_profile_page.dart';
import 'package:credbro/Taker/taker_wishlist.dart';
import 'package:flutter/material.dart';


class TakerBottomNavigation extends StatefulWidget {
  const TakerBottomNavigation({super.key});

  @override
  State<TakerBottomNavigation> createState() => _TakerBottomNavigationState();
}

class _TakerBottomNavigationState extends State<TakerBottomNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const TakerHomePage(),
    const TakerMessage(),
    const TakerWishlist(),
    const ProfilePage(),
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

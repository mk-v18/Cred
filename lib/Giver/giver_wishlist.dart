import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Taker/models/user_model.dart';
import '../Taker/widgets/user_card.dart';

class GiverWishlist extends StatefulWidget {
  const GiverWishlist({super.key});

  @override
  State<GiverWishlist> createState() => _GiverWishlistState();
}

class _GiverWishlistState extends State<GiverWishlist> {
  List<UserModel> wishlistUsers = [];

  @override
  void initState() {
    super.initState();
    loadWishlistUsers();
  }

  Future<void> loadWishlistUsers() async {
    final String response =
    await rootBundle.loadString('assets/credbro_users.json');
    final data = jsonDecode(response);
    final allUsers = data['users'] as List;

    // Filter only users who are in the wishlist and giver enabled
    setState(() {
      wishlistUsers = allUsers
          .where((u) =>
      u['wishlist'] == true &&
          u['roles']['giver']['enabled'] == true)
          .map((u) => UserModel.fromJson(u, role: 'giver'))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  "Giver Wishlist",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: wishlistUsers.length,
                itemBuilder: (context, index) {
                  return UserCard(user: wishlistUsers[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

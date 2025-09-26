import 'package:credbro/Giver/giver_bottom_navigation.dart';
import 'package:credbro/Taker/taker_bottom_navigation.dart';
import 'package:credbro/start/category_selection.dart';
import 'package:credbro/start/loan_details.dart';
import 'package:credbro/start/personal_details.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:credbro/logs/otp.dart';


class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

  Future<Widget> checkUserFlow(User user) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (doc.exists) {
        final data = doc.data();
        if (data == null || data['category'] == null) {
          return const CategorySelectionPage(); // No category selected
        } else if (data['category'] == 'Giver' && (data['loanDetails'] == null || data['loanDetails']['amount'] == null)) {
          return const LoanDetails(); // Giver has not selected amount
        } else {
          return const GiverBottomNavigation(); // All set
        }
      } else {
        return const PersonalDetailsPage(); // User doc doesn't exist
      }
    } catch (e) {
      return Scaffold(
        body: Center(child: Text("Error loading user data: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          if (user == null) {
            return const OtpSignupPage(); // Not logged in
          } else {
            // Logged in — now check Firestore
            return FutureBuilder<Widget>(
              future: checkUserFlow(user),
              builder: (context, futureSnapshot) {
                if (futureSnapshot.connectionState == ConnectionState.done) {
                  return futureSnapshot.data!;
                } else {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
              },
            );
          }
        }

        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

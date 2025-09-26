import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:credbro/start/loan_details.dart';
import 'package:credbro/start/payment.dart';

class CategorySelectionPage extends StatelessWidget {
  const CategorySelectionPage({super.key});

  Future<void> _handleCategorySelect(BuildContext context, String category) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final uid = user.uid;

    try {
      // 🔥 Get the base user details
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!userDoc.exists) return;

      final userData = userDoc.data()!;

      // 🔥 Update category in users collection
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'category': category,
      });

      // 📌 Create entry in Takers or Givers collection
      final collectionName = category == 'Taker' ? 'Takers' : 'Givers';
      await FirebaseFirestore.instance.collection(collectionName).doc(uid).set({
        ...userData, // copy all existing user fields (name, phone, location, etc.)
        'category': category,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 🚀 Navigate based on category
      if (category == 'Taker') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PaymentPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoanDetails()),
        );
      }
    } catch (e) {
      debugPrint('Error selecting category: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Category"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _handleCategorySelect(context, 'Taker'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "I'm a Taker",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _handleCategorySelect(context, 'Giver'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "I'm a Giver",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

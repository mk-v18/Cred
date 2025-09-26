import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:credbro/Giver/giver_bottom_navigation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoanDetails extends StatefulWidget {
  const LoanDetails({super.key});

  @override
  State<LoanDetails> createState() => _LoanDetailsState();
}

class _LoanDetailsState extends State<LoanDetails> {
  final TextEditingController _amountController = TextEditingController();

  final List<String> properties = [
    "Gold", "Bike", "Car", "Auto",
    "Laptop", "Mobile", "Vehicles",
    "Electronics", "Land Docs", "Others"
  ];

  final List<String> selectedProperties = [];
  bool _isLoading = false;

  Future<void> _saveLoanDetails() async {
    final amount = _amountController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    if (amount.isEmpty || selectedProperties.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter amount and select properties")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'loanDetails': {
          'amount': amount,
          'properties': selectedProperties,
          'timestamp': FieldValue.serverTimestamp(),
        },
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Loan details saved successfully")),
      );

      // ✅ Navigate to Bottom Navigation Bar page
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const GiverBottomNavigation()), // replace HomePage with your BottomNavBar page
            (route) => false,
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving loan details: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: width * 0.06),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 70),
              const Text(
                "Loan Details",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: height * 0.005),
              Text(
                "Enter loan details to continue",
                style: TextStyle(fontSize: width * 0.035, color: Colors.grey),
              ),
              SizedBox(height: height * 0.01),
              Image.asset(
                'assets/images/loan_details.png',
                height: height * 0.20,
              ),
              SizedBox(height: height * 0.04),

              // Amount input
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Amount range",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: width * 0.04),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Ex: 10,000",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B6AFF), width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B6AFF), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B6AFF), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              SizedBox(height: height * 0.03),

              // Property required
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Property required",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: width * 0.04),
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: properties.map((property) {
                  final isSelected = selectedProperties.contains(property);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF3B6AFF) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF3B6AFF)),
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedProperties.remove(property);
                          } else {
                            selectedProperties.add(property);
                          }
                        });
                      },
                      child: Text(
                        property,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: height * 0.06),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveLoanDetails,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B6AFF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Save",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: height * 0.04),
            ],
          ),
        ),
      ),
    );
  }
}

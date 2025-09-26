import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class GiverProfilePage extends StatefulWidget {
  const GiverProfilePage({super.key});

  @override
  State<GiverProfilePage> createState() => _GiverProfilePageState();
}

class _GiverProfilePageState extends State<GiverProfilePage> {
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();

  List<String> categories = [
    "Gold", "Bike", "Car", "Auto",
    "Laptop", "Mobile", "Vehicles",
    "Electronics", "Land Docs", "Others"
  ];
  Set<String> selectedCategories = {};

  bool _isChanged = false;
  bool _isLoading = true;
  String? _docId;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  /// Fetch Giver Data from Firestore
  Future<void> _fetchUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final doc =
      await FirebaseFirestore.instance.collection("users").doc(uid).get();

      if (doc.exists) {
        final data = doc.data()!;
        if (data["category"] == "Giver") {
          _docId = uid;
          _nameController.text = data["name"] ?? "";
          _locationController.text = data["location"] ?? "";
          _phoneController.text = data["phone"] ?? "";
          _amountController.text = data["amount"] ?? "";
          selectedCategories = Set<String>.from(data["properties"] ?? []);
        }
      }
    } catch (e) {
      debugPrint("Error fetching giver data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Save Changes to Firestore
  Future<void> _saveChanges() async {
    if (_docId == null) return;
    try {
      await FirebaseFirestore.instance.collection("users").doc(_docId).update({
        "name": _nameController.text.trim(),
        "location": _locationController.text.trim(),
        "phone": _phoneController.text.trim(),
        "amount": _amountController.text.trim(),
        "properties": selectedCategories.toList(),
      });
      setState(() => _isChanged = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
    } catch (e) {
      debugPrint("Error saving giver data: $e");
    }
  }

  Widget _buildTextField(
      String label,
      String hint,
      TextEditingController controller, {
        bool enabled = true,
        bool readOnly = false,
        Widget? suffixIcon,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          readOnly: readOnly,
          onChanged: (_) => setState(() => _isChanged = true),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            suffixIcon: suffixIcon,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: Color(0xFF3B6AFF), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: Color(0xFF3B6AFF), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: Color(0xFF3B6AFF), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  SizedBox(width: 30), // Spacer
                  Text(
                    "Profile",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
                  ),
                  Icon(Icons.settings_outlined,
                      color: Colors.black, size: 26),
                ],
              ),
              const SizedBox(height: 20),

              // Profile Image
              Stack(
                alignment: Alignment.center,
                children: [
                  const CircleAvatar(
                    radius: 58,
                    backgroundColor: Color(0xFFD9D9D9),
                    child: Icon(Icons.camera_alt_outlined,
                        size: 35, color: Color(0xFF3B6AFF)),
                  ),
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                      Border.all(color: Color(0xFF3B6AFF), width: 2.5),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Full Name
              _buildTextField("Full Name", "Enter name", _nameController),
              const SizedBox(height: 16),

              // Location
              _buildTextField(
                "Location",
                "choose location",
                _locationController,
                readOnly: true,
                suffixIcon:
                const Icon(Icons.my_location, color: Color(0xFF3B6AFF)),
              ),
              const SizedBox(height: 16),

              // Mobile
              _buildTextField("Mobile No", "+91 98765 43210", _phoneController,
                  enabled: false),
              const SizedBox(height: 16),

              // Amount
              _buildTextField("Amount", "Ex: 10,000", _amountController),
              const SizedBox(height: 16),

              // Property Required
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Property required",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: categories.map((cat) {
                  final isSelected = selectedCategories.contains(cat);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedCategories.remove(cat);
                        } else {
                          selectedCategories.add(cat);
                        }
                        _isChanged = true;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border:
                        Border.all(color: const Color(0xFF3B6AFF)),
                        color: isSelected
                            ? const Color(0xFF3B6AFF)
                            : Colors.white,
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF3B6AFF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              // Save Changes Button (Only if data changed)
              if (_isChanged)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B6AFF),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: const Text(
                      "Save Changes",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              if (_isChanged) const SizedBox(height: 12),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF3B6AFF)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Color(0xFF3B6AFF),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

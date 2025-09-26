import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../Taker/models/user_model.dart';
import '../Taker/widgets/user_card.dart';

class TakerHomePage extends StatefulWidget {
  const TakerHomePage({super.key});

  @override
  State<TakerHomePage> createState() => _TakerHomePageState();
}

class _TakerHomePageState extends State<TakerHomePage> {
  List<UserModel> allUsers = [];
  List<UserModel> filteredUsers = [];

  double? _filterAmount;
  String? _selectedProperty;

  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    fetchCurrentUserLocation();
    fetchUsersFromDB();

    // Load Banner Ad
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111', // Test Ad ID
      size: AdSize.largeBanner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          setState(() {
            _isBannerAdReady = true;
          });
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          setState(() {
            _isBannerAdReady = false;
          });
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  String? _userLocation;

  Future<void> fetchCurrentUserLocation() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return; // Not logged in
      final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (doc.exists) {
        setState(() {
          _userLocation = doc.data()?['location'] ?? 'Unknown';
        });
      }
    } catch (e) {
      print("Error fetching location: $e");
    }
  }



  Future<void> fetchUsersFromDB() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('category', isEqualTo: 'Giver') // Only Givers
          .get();

      allUsers = snapshot.docs.map((doc) {
        return UserModel.fromJson(doc.data(), role: 'giver');
      }).toList();

      applyFilter();
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  void applyFilter() {
    setState(() {
      filteredUsers = allUsers.where((user) {
        final matchAmount = _filterAmount == null ||
            (_filterAmount! >= user.minAmount &&
                _filterAmount! <= user.maxAmount);
        final matchProperty = _selectedProperty == null ||
            user.documents.contains(_selectedProperty);
        return matchAmount && matchProperty;
      }).toList();
    });
  }

  void _openFilterSheet() {
    TextEditingController amountController = TextEditingController();
    String? selectedProperty = _selectedProperty;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  hintText: 'Enter amount you want',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedProperty,
                decoration: InputDecoration(
                  labelText: 'Property',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: ['Aadhar', 'PAN', 'Salary Slip'].map((doc) {
                  return DropdownMenuItem<String>(
                    value: doc,
                    child: Text(doc),
                  );
                }).toList(),
                onChanged: (val) {
                  selectedProperty = val;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[100],
                  foregroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _filterAmount =
                        double.tryParse(amountController.text.trim());
                    _selectedProperty = selectedProperty;
                  });
                  Navigator.pop(context);
                  applyFilter();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
                  child: Text("Apply filter"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 15),
              // Top Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("CredBro",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.indigo),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.blue, size: 16),
                              SizedBox(width: 4),
                              Text("Taker", style: TextStyle(color: Colors.blue)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.notifications_none),
                      ],
                    ),
                  ],
                ),
              ),
              // Search Bar
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      _userLocation ?? 'Loading...',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Banner Ad
              _isBannerAdReady
                  ? Container(
                alignment: Alignment.center,
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              )
                  : const SizedBox(
                height: 60,
                child: Center(child: Text("Loading Ad...")),
              ),
              const SizedBox(height: 16),

              // Filter Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Filter",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    GestureDetector(
                      onTap: _openFilterSheet,
                      child: const Icon(Icons.tune),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Filtered Users
              ...filteredUsers.take(5).map((user) => UserCard(user: user)),
              const Padding(
                padding: EdgeInsets.only(left: 16, top: 24, bottom: 8),
                child: Text("Other Matches",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              ...filteredUsers.skip(5).map((user) => UserCard(user: user)),
            ],
          ),
        ),
      ),
    );
  }
}

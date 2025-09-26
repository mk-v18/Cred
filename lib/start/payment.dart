import 'package:credbro/start/payment_fail.dart';
import 'package:credbro/start/payment_success.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late Razorpay _razorpay;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _openCheckout() {
    final user = FirebaseAuth.instance.currentUser;

    var options = {
      'key': 'rzp_test_iUsvSvPsR86ha0', // replace with your Razorpay key
      'amount': 9900, // ₹99.00 in paise
      'name': 'CredBro',
      'description': 'Registration Fee',
      'prefill': {
        'contact': user?.phoneNumber ?? '9999999999',
        'email': user?.email ?? 'test@example.com',
      },
      'external': {
        'wallets': ['paytm'], // add Paytm wallet
      },
      'method': {
        'upi': true,
        'card': true,
        'netbanking': true,
        'wallet': true,
      }
    };

    try {
      _razorpay.open(options);
      setState(() => _isProcessing = true);
    } catch (e) {
      debugPrint('Error: $e');
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance.collection('payments').add({
      'userId': user?.uid ?? 'guest',
      'paymentId': response.paymentId,
      'amount': 99,
      'status': 'success',
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() => _isProcessing = false);

    // Navigate to success page
    final now = DateTime.now().toIso8601String();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentSuccessPage(
          paymentId: response.paymentId ?? "N/A",
          time: now,
        ),
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance.collection('payments').add({
      'userId': user?.uid ?? 'guest',
      'code': response.code,
      'message': response.message,
      'status': 'failed',
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() => _isProcessing = false);

    // Navigate to failure page
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentFailedPage(
          errorCode: response.code.toString(),
          errorMessage: response.message ?? "Unknown error",
        ),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    setState(() => _isProcessing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet: ${response.walletName}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.png', // Background
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: height * 0.10),
                  Text(
                    "Registration Fee",
                    style: TextStyle(
                      fontSize: width * 0.08,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: height * 0.04),
                  Container(
                    width: width * 0.3,
                    height: width * 0.3,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3B6AFF),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "₹99",
                      style: TextStyle(
                        fontSize: width * 0.07,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.02),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF3B6AFF),
                      side: const BorderSide(color: Color(0xFF3B6AFF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.08,
                        vertical: height * 0.012,
                      ),
                    ),
                    child: const Text(
                      'Lifetime Access',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  SizedBox(height: height * 0.04),
                  Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        _buildFeature(width, "Unlimited access to features"),
                        _buildFeature(width, "Priority customer support"),
                        _buildFeature(width, "All updates included"),
                        _buildFeature(width, "One-time payment"),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _openCheckout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isProcessing ? Colors.grey : Color(0xFF3B6AFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isProcessing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                        "Get Started",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.07),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeature(double width, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Image.asset(
            'assets/icons/check.png',
            width: 20,
            height: 20,
            color: Color(0xFF3B6AFF),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: width * 0.045,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

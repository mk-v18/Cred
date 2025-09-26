import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import '../Taker/taker_bottom_navigation.dart';// replace with your actual home screen widget

class PaymentSuccessPage extends StatefulWidget {
  final String paymentId;
  final String time;

  const PaymentSuccessPage({
    super.key,
    required this.paymentId,
    required this.time,
  });

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiTop;
  late ConfettiController _confettiBottom;
  late AnimationController _iconController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _confettiTop =
    ConfettiController(duration: const Duration(seconds: 3))..play();
    _confettiBottom =
    ConfettiController(duration: const Duration(seconds: 3))..play();

    _iconController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _scaleAnimation =
        CurvedAnimation(parent: _iconController, curve: Curves.elasticOut);
    _iconController.forward();
  }

  @override
  void dispose() {
    _confettiTop.dispose();
    _confettiBottom.dispose();
    _iconController.dispose();
    super.dispose();
  }

  String get formattedTime {
    try {
      final parsedTime = DateTime.parse(widget.time);
      return DateFormat("dd MMM yyyy, hh:mm a").format(parsedTime);
    } catch (_) {
      return widget.time;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 200),

                    // ✅ Success Icon with bounce
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: screenWidth * 0.25,
                        height: screenWidth * 0.25,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B6AFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Payment Successful Text
                    const Text(
                      "Payment Successful",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Payment ID & Time
                    Text(
                      "Payment ID: ${widget.paymentId}\nDate & Time: $formattedTime ",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Ad Placeholder
                    Container(
                      width: double.infinity,
                      height: screenHeight * 0.3,
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Text(
                        "Ad",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B6AFF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const TakerBottomNavigation()),
                                (route) => false,
                          );
                        },
                        child: const Text(
                          "Continue",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),

            // 🎊 Confetti from top
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiTop,
                blastDirection: pi / 2, // downward
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                maxBlastForce: 30,
                minBlastForce: 5,
                gravity: 0.3,
              ),
            ),

            // 🎊 Confetti from bottom
            Align(
              alignment: Alignment.bottomCenter,
              child: ConfettiWidget(
                confettiController: _confettiBottom,
                blastDirection: -pi / 2, // upward
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                maxBlastForce: 30,
                minBlastForce: 5,
                gravity: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:credbro/start/payment.dart';
import 'package:flutter/material.dart';

class PaymentFailedPage extends StatefulWidget {
  final String errorCode;
  final String errorMessage;

  const PaymentFailedPage({
    super.key,
    required this.errorCode,
    required this.errorMessage,
  });

  @override
  State<PaymentFailedPage> createState() => _PaymentFailedPageState();
}

class _PaymentFailedPageState extends State<PaymentFailedPage>
    with TickerProviderStateMixin {
  late AnimationController _iconController;
  late AnimationController _textController;
  late AnimationController _buttonController;

  late Animation<double> _iconScale;
  late Animation<Offset> _textSlide;
  late Animation<double> _buttonFade;

  @override
  void initState() {
    super.initState();

    // Icon animation
    _iconController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _iconScale =
        CurvedAnimation(parent: _iconController, curve: Curves.elasticOut);

    // Text animation
    _textController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _textSlide =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(parent: _textController, curve: Curves.easeOut),
        );

    // Button animation
    _buttonController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _buttonFade =
        CurvedAnimation(parent: _buttonController, curve: Curves.easeIn);

    // Trigger animations in sequence
    _iconController.forward().then((_) {
      _textController.forward().then((_) {
        _buttonController.forward();
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _textController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height:200),
                // Failed icon with animation
                ScaleTransition(
                  scale: _iconScale,
                  child: Container(
                    height: size.height * 0.12,
                    width: size.height * 0.12,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF3B6AFF),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Animated text
                SlideTransition(
                  position: _textSlide,
                  child: Column(
                    children: [
                      const Text(
                        "Payment Unsuccessful",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Error Code: ${widget.errorCode}\n${widget.errorMessage}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Ad placeholder (static for now)
                Container(
                  height: size.height * 0.3,
                  width: double.infinity,
                  color: Colors.grey[300],
                  alignment: Alignment.center,
                  child: const Text(
                    "Ad",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const Spacer(),

                // Animated button
                FadeTransition(
                  opacity: _buttonFade,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B6AFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const PaymentPage()),
                        );
                      },
                      child: const Text(
                        "Continue",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

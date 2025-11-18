import 'package:flutter/material.dart';

// Import sign_in.dart and sign_up.dart
import 'sign_in.dart' as signin;
import 'sign_up.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white, // Background color for the entire page
        ),
        child: Column(
          children: [
            // Top Image Section
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ), // Rounded corners as specified
                child: Stack(
                  children: [
                    // Background image
                    Positioned.fill(
                      child: Image.asset(
                        'assets/ladyimage.png', // Replace with your asset
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Section
            Expanded(
              flex: 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // Align to center horizontally
                  //mainAxisAlignment: MainAxisAlignment.left, // Align vertically
                  children: [
                    // Title
                    const Text(
                      'Welcome to ScanBizzy',
                      style: TextStyle(
                        fontFamily: 'Libre Franklin', // Font family
                        fontSize: 24, // Font size
                        fontWeight: FontWeight.w700, // Bold weight
                        color: Color(0xFF42A5F5), // Blue color
                      ),
                    ),
                    const SizedBox(height: 11),

                    // Subtitle
                    const Text(
                      'Scan and Save Visiting Card Details for Easy Access.',
                      textAlign: TextAlign.left, // Align text to center
                      style: TextStyle(
                        fontFamily: 'Maven Pro', // Font family
                        fontSize: 17, // Font size
                        fontWeight: FontWeight.w300, // Normal weight
                        color: Colors.black, // Black text
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Sign Up Button with smaller size
                    Center(
                      child: SizedBox(
                        width: 262, // Fixed width for button
                        height: 41, // Fixed height for button
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF42A5F5), // Blue button
                            foregroundColor: Colors.white, // White text
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30), // Rounded corners
                            ),
                          ),
                          onPressed: () {
                            // Navigate to Sign Up Screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const SignUpPage()),
                            );
                          },
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 16, // Smaller font size
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Sign In Button with smaller size
                    Center(
                      child: SizedBox(
                        width: 262, // Fixed width for button
                        height: 41, // Fixed height for button
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFFB6B4B4), // Gray outline
                            ),
                            foregroundColor: Colors.black, // Blue text
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30), // Rounded corners
                            ),
                          ),
                          onPressed: () {
                            // Navigate to Sign In Screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => signin.SignInPage()),
                            );
                          },
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                              fontSize: 16, // Smaller font size
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

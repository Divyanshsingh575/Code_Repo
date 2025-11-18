import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/gestures.dart';
import 'sign_in.dart'; // Import the existing SignInPage
import 'air_tabel.dart'; // Import AirtableService
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Text controllers for user input
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final TextEditingController confirmPasswordController =
        TextEditingController();

    // Instance of AirtableService
    final AirtableService airtableService = AirtableService();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 24,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title and Form
                const Text("Join ScanBizzy Today!",
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF42A5F5))),
                const SizedBox(height: 10),
                const Text("Sign Up",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF42A5F5))),
                const SizedBox(height: 20),

                // Full Name Input
                const Text(
                  "Full Name",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 370,
                  height: 41,
                  child: TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Full Name',
                      prefixIcon: const Icon(Icons.person),
                      suffixIcon: const Icon(Icons.edit),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 255, 255, 255),
                      contentPadding: const EdgeInsets.fromLTRB(12, 15, 12, 0),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Email Input
                const Text(
                  "Email",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 370,
                  height: 41,
                  child: TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      hintText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      suffixIcon: const Icon(Icons.edit),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 255, 255, 255),
                      contentPadding: const EdgeInsets.fromLTRB(12, 15, 12, 0),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Password Input
                const Text(
                  "Password",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 370,
                  height: 41,
                  child: TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: const Icon(Icons.edit),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 255, 255, 255),
                      contentPadding: const EdgeInsets.fromLTRB(12, 15, 12, 0),
                    ),
                  ),
                ),
                const SizedBox(height: 17),

                // Confirm Password Input
                const Text(
                  "Confirm Password",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 370,
                  height: 41,
                  child: TextField(
                    controller: confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Confirm Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: const Icon(Icons.edit),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 255, 255, 255),
                      contentPadding: const EdgeInsets.fromLTRB(12, 15, 12, 0),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // OR Divider
                Row(
                  children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('OR',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),

                // Continue With Text
                const Center(
                  child: Text(
                    'Continue With',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Social Media Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Google Sign-In button with Circle Avatar
                    CircleAvatar(
                      radius: 35, // Adjusted radius for larger circle
                      backgroundColor: Colors.grey.shade200,
                      child: CircleAvatar(
                        radius: 28, // Inner circle to hold the icon
                        backgroundColor: Colors
                            .white, // White background for the inner circle
                        child: IconButton(
                          icon: SvgPicture.asset(
                            'assets/Goggle.svg', // Make sure to use the correct asset path
                            width: 28,
                            height: 30,
                          ),
                          onPressed: () => _signInWithGoogle(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // Apple button with Circle Avatar
                    CircleAvatar(
                      radius: 35, // Adjusted radius for larger circle
                      backgroundColor: Colors.grey.shade200,
                      child: CircleAvatar(
                        radius: 28, // Inner circle to hold the icon
                        backgroundColor: Colors
                            .white, // White background for the inner circle
                        child: SvgPicture.asset(
                          'assets/Apple.svg', // Ensure you use the correct asset path
                          width: 33,
                          height: 36,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // Phone button with Circle Avatar
                    CircleAvatar(
                      radius: 35, // Adjusted radius for larger circle
                      backgroundColor: Colors.grey.shade200,
                      child: CircleAvatar(
                        radius: 28, // Inner circle to hold the icon
                        backgroundColor: Colors
                            .white, // White background for the inner circle
                        child: SvgPicture.asset(
                          'assets/Phone.svg', // Correct asset path for Phone icon
                          width: 28,
                          height: 28,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Sign Up Button
                Center(
                  child: SizedBox(
                    width: 262,
                    height: 41,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF42A5F5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(60)),
                      ),
                      onPressed: () async {
                        final name = nameController.text;
                        final email = emailController.text;
                        final password = passwordController.text;
                        final confirmPassword = confirmPasswordController.text;

                        // Validation
                        if (name.isEmpty ||
                            email.isEmpty ||
                            password.isEmpty ||
                            confirmPassword.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("All fields are required.")),
                          );
                          return;
                        }

                        if (password != confirmPassword) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Passwords do not match.")),
                          );
                          return;
                        }

                        // Call Airtable API to create user
                        bool success = await airtableService.createUser(
                            name, email, password, confirmPassword);

                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Sign up successful!")),
                          );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SignInPage()),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Sign up failed. Please try again.")),
                          );
                        }
                      },
                      child: const Text("Sign Up",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    ),
                  ),
                ),

                // Sign In Prompt
                const SizedBox(height: 20),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: "Already have an Account? ",
                      style: const TextStyle(color: Colors.grey),
                      children: [
                        TextSpan(
                          text: "Sign In",
                          style: const TextStyle(
                              color: Color(0xFF42A5F5),
                              fontWeight: FontWeight.bold),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => SignInPage()),
                              );
                            },
                        ),
                      ],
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

  // Sign-in with Google method
  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      GoogleSignIn googleSignIn = GoogleSignIn(scopes: ['email']);
      GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser != null) {
        GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        UserCredential userCredential =
            await FirebaseAuth.instance.signInWithCredential(credential);
        final user = userCredential.user;
        if (user != null) {
          // Go to HomeScreen after successful Google sign-in
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ScanBizzyHome()),
          );
        }
      }
    } catch (error) {
      print('Error signing in with Google: $error');
    }
  }
}

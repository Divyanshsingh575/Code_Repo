import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'package:crypto/crypto.dart'; // Import the crypto package
import 'enter_code.dart';

class ForGet extends StatefulWidget {
  const ForGet({super.key});

  @override
  State<StatefulWidget> createState() => _CodiaPage();
}

class _CodiaPage extends State<ForGet> {
  final TextEditingController emailController = TextEditingController();
  bool isLoading = false;
  String feedbackMessage = '';

  // SMTP Email Configuration
  final String smtpServer = 'smtp.gmail.com'; // Use your SMTP server
  final int smtpPort = 587; // Port number for the SMTP server
  final String smtpUsername = 'trickydkb@gmail.com'; // Replace with your email
  final String smtpPassword =
      'dwtaocenfsofprmq'; // Replace with your app password

  // Airtable API configuration
  final String airtableApiUrl =
      'https://api.airtable.com/v0/appH7IY8BhMtDkXE9/Reader'; // Replace with your Airtable base URL
  final String airtableApiUrl2 =
      'https://api.airtable.com/v0/appH7IY8BhMtDkXE9/Forget'; // Replace with your Airtable base URL
  final String airtableApiKey =
      / Replace with your Airtable API key

  // Function to check if email exists in Airtable
  Future<bool> checkEmailInAirtable(String email) async {
    final response = await http.get(
      Uri.parse(airtableApiUrl),
      headers: {
        'Authorization': 'Bearer $airtableApiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      for (var record in data['records']) {
        if (record['fields']['Email'] == email) {
          return true; // Email found in Airtable
        }
      }
      return false; // Email not found
    } else {
      throw Exception('Failed to load Airtable data');
    }
  }

  // Function to save OTP to Airtable
  Future<void> saveOtpToAirtable(
      String email, String otp, String userId) async {
    final url = Uri.parse(airtableApiUrl2);
    final timestamp = DateTime.now().toIso8601String();

    // The data to send to Airtable
    final data = {
      "fields": {
        "verify_email": email,
        "otp": otp,
        "user_id": userId, // Save the user ID to Airtable
        "timestamp": timestamp, // Save the OTP to the Forget table
      }
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $airtableApiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        print("OTP and user ID saved successfully in Airtable");
      } else {
        throw Exception('Failed to save OTP to Airtable');
      }
    } catch (e) {
      debugPrint('Error saving OTP to Airtable: $e');
    }
  }

  // Function to generate a unique user ID from the email
  String generateUserId(String email) {
    // Generate a SHA-256 hash from the email
    var bytes = utf8.encode(email); // Convert email to bytes
    var hash = sha256.convert(bytes); // Generate the hash
    return hash.toString(); // Return the user ID as the hash string
  }

  // Function to send the verification code
  Future<void> sendVerificationCode(String email) async {
    setState(() {
      isLoading = true;
      feedbackMessage = '';
    });

    try {
      // Check if email exists in Airtable
      bool emailExists = await checkEmailInAirtable(email);

      if (!emailExists) {
        setState(() {
          feedbackMessage = 'Email is not registered.';
        });
        return;
      }

      // Proceed to send the verification code if email is registered
      final smtpServerConfig = SmtpServer(
        smtpServer,
        port: smtpPort,
        username: smtpUsername,
        password: smtpPassword,
      );

      final random = Random();
      final verificationCode =
          (1000 + random.nextInt(9000)).toString(); // Generate OTP

      final message = Message()
        ..from = Address(smtpUsername, 'Your App Name')
        ..recipients.add(email)
        ..subject = 'Password Reset Verification Code'
        ..text = 'Your verification code is: $verificationCode';

      await send(message, smtpServerConfig);

      // Generate a unique user ID from the email
      String userId = generateUserId(email); // Generate user ID

      // Save the OTP and user ID in Airtable
      await saveOtpToAirtable(email, verificationCode, userId);

      setState(() {
        feedbackMessage =
            'Verification code sent successfully to $email.\nPlease check your inbox.';
      });
      // Navigate to the OTP verification screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ForgetPasswordPage(email: email),
        ),
      );
    } catch (e) {
      setState(() {
        feedbackMessage = 'Failed to send verification code. Please try again.';
      });
      debugPrint('Error sending email: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      // Wrap the whole widget tree with Material
      child: Container(
        color: Colors.white,
        child: Container(
          width: 430,
          height: 932,
          decoration: BoxDecoration(
            color: const Color(0xffececec),
          ),
          child: Stack(
            children: [
              // Email input box with updated prefixIcon
              Positioned(
                left: 30,
                width: 370,
                top: 259,
                height: 41,
                child: Container(
                  width: 370,
                  height: 41,
                  decoration: BoxDecoration(
                    color: const Color(0xffffffff),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller:
                        emailController, // Link the TextField to the controller
                    decoration: InputDecoration(
                      border: InputBorder.none, // Remove the default border
                      contentPadding: EdgeInsets.symmetric(
                          vertical: 5.0,
                          horizontal: 16.0), // Padding inside the TextField
                      hintText: 'Enter your email', // Optional: Add a hint text
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(
                            8.0), // Optional padding around the icon
                        child: SvgPicture.asset(
                          'assets/email_icon.svg', // Ensure this is the correct path
                          width: 18.0, // Specify the width for the icon
                          height: 18.0, // Specify the height for the icon
                        ),
                      ),
                    ),
                    keyboardType: TextInputType
                        .emailAddress, // Set the keyboard type for email input
                  ),
                ),
              ),
              Positioned(
                left: 120,
                top: 101,
                child: Text(
                  'Forget Password',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 24,
                      color: const Color(0xff42a5f5),
                      fontFamily: 'LibreFranklin-Bold',
                      fontWeight: FontWeight.normal),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Positioned(
                left: 46,
                width: 340,
                top: 174,
                child: Text(
                  'Enter E-mail Address for Verification Code',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff000000),
                      fontFamily: 'Poppins-Medium',
                      fontWeight: FontWeight.normal),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Button for submitting the email
              Positioned(
                left: 90,
                width: 230,
                top: 390,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          final email = emailController.text.trim();
                          if (email.isEmpty || !email.contains('@')) {
                            setState(() {
                              feedbackMessage =
                                  'Please enter a valid email address.';
                            });
                          } else {
                            sendVerificationCode(email);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 10),
                    backgroundColor: const Color(0xff42a5f5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Submit',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
              // Feedback Message Below the Email Input
              Positioned(
                left: 30,
                top: 310, // Adjust the position below the email input box
                child: Text(
                  feedbackMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: feedbackMessage.startsWith('Failed')
                        ? Colors.red
                        : Colors.green,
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

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'confirm_password.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ForgetPasswordPage(
          email: 'user@example.com'), // Passing the email here
    );
  }
}

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({super.key, required this.email});

  final String
      email; // The email field that is passed to the ForgetPasswordPage

  @override
  _ForgetPasswordPageState createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  final int codeLength = 4;
  final List<TextEditingController> _otpControllers =
      List.generate(4, (_) => TextEditingController());
  final String airtableBaseUrl =
      'https://api.airtable.com/v0/appH7IY8BhMtDkXE9/Forget';
  final String airtableApiKey =
       // Replace with your Airtable API Key

  // Function to check OTP against Airtable and validate the expiration time
  Future<String?> validateOtp(String email, String enteredOtp) async {
    final response = await http.get(
      Uri.parse('$airtableBaseUrl?filterByFormula={verify_email}="$email"'),
      headers: {
        'Authorization': 'Bearer $airtableApiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final records = data['records'];

      if (records.isNotEmpty) {
        final storedOtp = records[0]['fields']['otp']; // OTP field in Airtable
        final storedEmail =
            records[0]['fields']['verify_email']; // Email field in Airtable
        final timestampString =
            records[0]['fields']['timestamp']; // Timestamp field in Airtable

        // Parse the timestamp from Airtable and calculate the time difference
        final DateTime storedTime = DateTime.parse(timestampString);
        final DateTime currentTime = DateTime.now();
        final Duration timeDifference = currentTime.difference(storedTime);

        // Check if OTP is valid and if it expired (after 40 seconds)
        if (storedOtp == enteredOtp && timeDifference.inSeconds <= 40) {
          return storedEmail; // Return the email if OTP is valid
        }
      }
    }
    return null; // Return null if OTP is invalid or expired
  }

  // Focus on the next field when the user enters a value
  void _onOtpChanged(String value, int index) {
    if (value.length == 1 && index < codeLength - 1) {
      FocusScope.of(context).nextFocus(); // Move focus to the next field
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.start, // Align content at the top
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40), // Adding space at the top
            const Text(
              'Forget Password',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Enter OTP here',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(codeLength, (index) {
                return SizedBox(
                  width: 50,
                  child: TextField(
                    controller: _otpControllers[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: const BorderSide(color: Colors.black12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: const BorderSide(color: Colors.blue),
                      ),
                    ),
                    onChanged: (value) {
                      _onOtpChanged(value, index);
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),
            Container(
              width: 262, // Set width to 262px
              height: 41, // Set height to 41px
              margin: const EdgeInsets.only(top: 30), // Set top margin
              child: ElevatedButton(
                onPressed: () async {
                  // Concatenate OTP entered in all boxes
                  String enteredOtp = _otpControllers
                      .map((controller) => controller.text)
                      .join('');

                  // Call Airtable API to validate OTP and get the email
                  String? email = await validateOtp(widget.email, enteredOtp);

                  if (email != null) {
                    // If OTP is correct, navigate to the Confirm page with the email
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            Confirm(email: email), // Pass the email dynamically
                      ),
                    );
                  } else {
                    // If OTP is incorrect or expired, show error message
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Error'),
                          content:
                              const Text('OTP is either incorrect or expired.'),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: const Text('OK'),
                            ),
                          ],
                        );
                      },
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding:
                      EdgeInsets.zero, // Padding removed to fit button size
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
    );
  }
}

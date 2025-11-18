import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'sign_in.dart';

class Confirm extends StatefulWidget {
  final String email; // Receive email from previous screen

  const Confirm({required this.email, super.key});

  @override
  State<StatefulWidget> createState() => _CodiaPageState();
}

class _CodiaPageState extends State<Confirm> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  String? _errorMessage;

  final String airtableApiKey =
      
  final String airtableBaseId = 'appH7IY8BhMtDkXE9';
  final String airtableTableName = 'Reader';

  // Fetch record by email from Airtable
  Future<String?> fetchRecordIdByEmail(String email) async {
    print("Fetching record for email: $email"); // Log the email being fetched

    final url = Uri.parse(
        'https://api.airtable.com/v0/$airtableBaseId/$airtableTableName?filterByFormula=({email}="$email")');
    final headers = {
      'Authorization': 'Bearer $airtableApiKey',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['records'] != null && data['records'].isNotEmpty) {
          print(
              "Fetched record data: ${data['records'][0]}"); // Log the fetched record data
          return data['records'][0]['id']; // Fetch the record ID
        } else {
          print(
              "No matching record found for email: $email"); // Log if no record found
          return null;
        }
      } else {
        print("Failed to fetch record: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Error fetching record: $e");
      return null;
    }
  }

  // Update password in Airtable
  Future<void> updateAirtablePassword(
      String recordId, String newPassword) async {
    final url = Uri.parse(
        'https://api.airtable.com/v0/$airtableBaseId/$airtableTableName');
    final headers = {
      'Authorization': 'Bearer $airtableApiKey',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      "records": [
        {
          "id": recordId,
          "fields": {
            "password": newPassword,
            "confirm_password": newPassword,
          }
        }
      ]
    });

    try {
      final response = await http.patch(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        print("Password updated successfully in Airtable");
      } else {
        print("Failed to update Airtable: ${response.body}");
      }
    } catch (e) {
      print("Error updating password: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xffececec),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 89,
              top: 101,
              child: const Text(
                'Create New Password',
                textAlign: TextAlign.left,
                style: TextStyle(
                  decoration: TextDecoration.none,
                  fontSize: 24,
                  color: Color(0xff42a5f5),
                  fontFamily: 'LibreFranklin-Bold',
                ),
              ),
            ),
            // Password Input Field
            Positioned(
              left: 30,
              width: 370,
              top: 242,
              height: 41,
              child: TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  hintText: 'Enter New Password',
                ),
              ),
            ),
            Positioned(
              left: 30,
              width: 370,
              top: 351,
              height: 41,
              child: TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  hintText: 'Confirm Password',
                ),
              ),
            ),
            // Done Button
            Positioned(
              left: 85,
              width: 262,
              top: 445,
              height: 41,
              child: GestureDetector(
                onTap: () async {
                  setState(() {
                    if (_newPasswordController.text.isEmpty ||
                        _confirmPasswordController.text.isEmpty) {
                      _errorMessage = "Fields cannot be empty.";
                    } else if (_newPasswordController.text !=
                        _confirmPasswordController.text) {
                      _errorMessage = "Passwords do not match.";
                    } else {
                      _errorMessage = null;
                    }
                  });

                  if (_errorMessage == null) {
                    final email = widget.email;
                    final password = _newPasswordController.text;

                    // Fetch record ID by email
                    final recordId = await fetchRecordIdByEmail(email);

                    if (recordId != null) {
                      await updateAirtablePassword(recordId, password);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("Password updated successfully!")),
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => SignInPage()),
                      );
                    } else {
                      setState(() {
                        _errorMessage =
                            "No matching record found for this email.";
                      });
                    }
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff42a5f5),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontFamily: 'MavenPro-Bold',
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Error Message Display
            if (_errorMessage != null)
              Positioned(
                left: 30,
                width: 370,
                top: 500,
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontFamily: 'Poppins-Medium',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

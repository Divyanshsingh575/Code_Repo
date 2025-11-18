import 'dart:convert';
import 'package:http/http.dart' as http;

class AirtableService {
  final String apiKey =
       // Replace with your Airtable API key
  final String baseId =
      'appH7IY8BhMtDkXE9'; // Replace with your Airtable Base ID
  final String tableName = 'Reader'; // Replace with your table name

  // Method to create a new user in Airtable
  Future<bool> createUser(String name, String email, String password,
      String confirmPassword) async {
    if (password != confirmPassword) {
      print('Passwords do not match');
      return false;
    }

    final url = Uri.https('api.airtable.com', '/v0/$baseId/$tableName');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fields': {
          'Name': name,
          'Email': email,
          'password': password,
          'confirm_password': confirmPassword,
        },
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('Failed to create user: ${response.body}');
      return false;
    }
  }

  // Method to sign in a user
  Future<bool> signIn(String email, String password) async {
    final url = Uri.https('api.airtable.com', '/v0/$baseId/$tableName');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final records = data['records'];

      for (var record in records) {
        final fields = record['fields'];
        final storedEmail = fields['Email'];
        final storedPassword = fields['password'];

        if (storedEmail == email && storedPassword == password) {
          return true;
        }
      }

      print('Invalid email or password');
      return false;
    } else {
      print('Failed to fetch user data: ${response.body}');
      return false;
    }
  }

  // Method to fetch a user's profile data
  Future<Map<String, dynamic>?> fetchUserProfile(String email) async {
    final url = Uri.https('api.airtable.com', '/v0/$baseId/$tableName');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final records = data['records'];

      for (var record in records) {
        final fields = record['fields'];
        final storedEmail = fields['Email'];

        if (storedEmail == email) {
          return fields; // Return the user's profile data
        }
      }

      print('User not found');
      return null;
    } else {
      print('Failed to fetch user data: ${response.body}');
      return null;
    }
  }
}

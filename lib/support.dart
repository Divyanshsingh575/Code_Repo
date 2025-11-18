import 'package:flutter/material.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome to (App Name) Support"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: "How Can We Help You?",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            SizedBox(height: 24.0),
            Text(
              "Directly Connect with us via:",
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold,color: Colors.blue),
            ),
            SizedBox(height: 8.0),
            ListTile(
              leading: Icon(Icons.phone),
              title: Text("+91 844 775 1586 (IN)"),
            ),
            ListTile(
              leading: Icon(Icons.phone),
              title: Text("+44 139 258 1535 (UK)"),
            ),
            ListTile(
              leading: Icon(Icons.email),
              title: Text("contact@bayslope.com"),
            ),
            SizedBox(height: 24.0),
            Text(
              "Frequently Asked Questions:",
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold,color: Colors.blue),
            ),
            SizedBox(height: 8.0),
            _buildFAQSection("General Questions", [
              {
                "question": "What is [App Name]?",
                "answer": "[App Name] is a smart app that simplifies visiting card management...",
              },
              {
                "question": "How does the app scan and save card details?",
                "answer": "Simply use the scanning feature to capture both sides of the visiting card...",
              },
            ]),
            _buildFAQSection("Features and Usage", [
              {
                "question": "Can I scan both sides of a card?",
                "answer": "Yes, the app allows you to scan both the front and back of the card...",
              },
              {
                "question": "What is the 'Your All Cards' feature?",
                "answer": "This section stores all your scanned visiting cards in one place...",
              },
              {
                "question": "What does the 'Saved Conferences' feature do?",
                "answer": "This feature helps you organize and store visiting cards collected during conferences...",
              },
              {
                "question": "Can I create a visiting card manually?",
                "answer": "Yes, you can manually enter card details if scanning is not possible...",
              },
              {
                "question": "How does the 'Upload Picture from Gallery' feature work?",
                "answer": "You can upload images of visiting cards from your phone's gallery...",
              },
            ]),
            _buildFAQSection("Data and Export", [
              {
                "question": "How is the data stored and exported?",
                "answer": "All card details are securely stored within the app...",
              },
              {
                "question": "Can I edit the scanned data?",
                "answer": "Yes, the app allows you to review and edit the extracted data...",
              },
              {
                "question": "How do I create or manage my profile?",
                "answer": "You can create and customize your profile in the 'Profile' section...",
              },
              {
                "question": "What if I face issues with the app?",
                "answer": "You can contact us via the 'Support' section for help...",
              },
            ]),
            _buildFAQSection("Other Questions", [
              {
                "question": "Is there a limit to the number of cards I can scan?",
                "answer": "No, there's no limit—you can scan and store as many cards as you need...",
              },
              {
                "question": "Does the app support multiple languages?",
                "answer": "Currently, the app supports English. We are working on adding more languages soon...",
              },
              {
                "question": "Can I share my scanned data with others?",
                "answer": "Yes, the app allows you to export the data in a CSV file...",
              },
              {
                "question": "Is my data secure?",
                "answer": "Absolutely. Your data is securely stored and not shared with third parties...",
              },
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQSection(String title, List<Map<String, String>> faqs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text(
          title,
          style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8.0),
        ...faqs.map((faq) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faq["question"]!,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4.0),
                  Text(faq["answer"]!),
                ],
              ),
            )),
      ],
    );
  }
}

void main() => runApp(MaterialApp(home: SupportPage()));

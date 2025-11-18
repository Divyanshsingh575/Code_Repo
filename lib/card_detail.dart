import 'package:flutter/material.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class CardDetails extends StatefulWidget {
  final File image;
  final Map<dynamic, dynamic> labels;
  final String type;

  const CardDetails({
    Key? key,
    required this.image,
    required this.labels,
    required this.type,
  }) : super(key: key);

  @override
  _CardDetailsState createState() => _CardDetailsState();
}

class _CardDetailsState extends State<CardDetails> {
  final TextEditingController _commentController = TextEditingController();
  String _comment = '';

  @override
  void initState() {
    super.initState();
    _loadComment(); // Load the comment for this specific card
  }

  // Generate a unique key for SharedPreferences using the image path
  String get _uniqueKey => 'comment_${widget.image.path}';

  // Load the comment for this specific card
  void _loadComment() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _comment = prefs.getString(_uniqueKey) ?? ''; // Use the unique key
    });
  }

  // Save the comment for this specific card
  void _saveComment(String comment) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_uniqueKey, comment); // Use the unique key
  }

  // Function to show the comment input dialog
  void _showCommentDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Comment'),
          content: TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              hintText: 'Enter your comment here...',
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _comment = _commentController.text;
                  _saveComment(_comment); // Save the comment for this card
                });
                _commentController.clear();
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> convertedLabels = Map<String, String>.from(
      widget.labels
          .map((key, value) => MapEntry(key.toString(), value.toString())),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFededed),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Title section with blue background
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 53.0, horizontal: 16.0),
              child: Column(
                children: [
                  const Text(
                    'Your Card',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const SizedBox(height: 3),
                  // Search bar
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: const TextStyle(
                        color: Color.fromARGB(179, 166, 115, 115),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF6F6F6),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 4.0,
                        horizontal: 13.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 0),
            // "Card Details" text at the top, just before the image
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Card Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Image section
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 180,
                width: 320,
                child: Image.file(
                  widget.image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // Display all labels
                  ...convertedLabels.entries.map((entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 190,
                              child: Text(
                                '${entry.key}: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 20),
                  // Display the comment if it exists
                  if (_comment.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Comment:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _comment,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  // Add Comments Button
                  Center(
                    child: ElevatedButton(
                      onPressed: _showCommentDialog,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Add Comments',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

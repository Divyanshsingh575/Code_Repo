import 'package:flutter/material.dart';
import 'package:flutter_application_1/add_manually.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'card_detail.dart';
import 'dart:io';
// Add this
// For JSON encoding/decoding

class AllCards extends StatelessWidget {
  final List<Map<String, dynamic>> processedImages;
  final String eventName;

  const AllCards({
    super.key,
    required this.processedImages,
    required this.eventName,
    required frontLabels,
    required backLabels,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFededed),
      body: Column(
        children: [
          // Back Button (SVG) with shadow
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 50.0, left: 16.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.09),
                        blurRadius: 20.0,
                        offset: Offset(1, 2),
                      ),
                    ],
                  ),
                  child: SvgPicture.asset(
                    'assets/home/backbutton.svg',
                    height: 37.0,
                    width: 37.0,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10.0, bottom: 20.0),
            child: Center(
              child: Text(
                'Your All Card',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF42A5F5),
                ),
              ),
            ),
          ),
          // Add New Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildAddNewButton(context),
          ),
          const SizedBox(height: 15.0),
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search your cards...',
                hintStyle: TextStyle(
                  color: Colors.grey.withOpacity(0.6),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.grey.withOpacity(0.6),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Color(0xFFF6F6F6),
                contentPadding: EdgeInsets.symmetric(vertical: 9),
              ),
            ),
          ),
          const SizedBox(height: 25.0),
          // Conference Name
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                eventName,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF42A5F5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16.0),
          // Image List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: processedImages.length,
              itemBuilder: (context, index) {
                final imageData = processedImages[index];
                final image = _getImageFromData(imageData);
                final labels =
                    imageData['labels'] ?? imageData['frontLabels'] ?? {};

                return GestureDetector(
                  onTap: () {
                    if (image != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CardDetails(
                            image: image,
                            labels: labels,
                            type: imageData['type'] ?? 'Card',
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Image not found!"),
                        ),
                      );
                    }
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                        vertical: 9.0, horizontal: 33),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13.0),
                      child: image != null
                          ? Image.file(
                              image,
                              fit: BoxFit.cover,
                              height: 190,
                              width: double.infinity,
                            )
                          : Container(
                              height: 190,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: const Center(
                                child: Text(
                                  "No Image",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  File? _getImageFromData(Map<String, dynamic> imageData) {
    if (imageData['image'] is File) {
      return imageData['image'] as File;
    } else if (imageData['imagePath'] is String) {
      return File(imageData['imagePath']);
    }
    return null;
  }

  Widget _buildAddNewButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddManuallyPage(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF42A5F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.add, color: Colors.white),
            SizedBox(width: 8),
            Text('ADD NEW', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';

const String GEMINI_API_KEY =
    // Replace with your API key

class CardProcessing {
  late final GenerativeModel model;

  CardProcessing() {
    model = GenerativeModel(
      model: 'gemini-1.5-flash-8b',
      apiKey: GEMINI_API_KEY,
    );
  }

  Future<Map<String, String>> processWithGemini(String text) async {
    try {
      final prompt =
          '''Analyze the following business card text and extract all relevant details. Label each piece of information with the appropriate category and ensure the format adheres to the specified structure.

Text to analyze:
$text

Format your response as "LABEL: value" pairs, one per line. Ensure the following labels are included if present in the text, and follow this exact sequence:

1. Name: [value]
2. Job Title or Designation: [value]
3. Company Name: [value]
4. Phone Number: [value] (include all phone numbers found, separated by commas)(format phone numbers with an apostrophe `'` at the beginning to prevent CSV issues, e.g., '+1-123-456-7890')
5. Email Address: [value]
6. Address: [value]
7. Website: [value]
8. Other important Labels: [value] (e.g., Logo, Website, Social Media, etc.)

### Additional Instructions:
1. Strict Sequence: The labels must appear in the exact sequence specified above, regardless of the order in which they appear on the business card.

2. Missing Information: If any of the above labels are missing in the text, still include the label in the output but set its value to "--" (e.g., Name: --).

3. Phone Numbers: If multiple phone numbers are found, collect all of them, prefix each with an apostrophe (`'`) to prevent CSV formatting issues (e.g., `'+1-123-456-7890'`), and list them under the "Phone Number" label, separated by commas. If no phone number is found, set the value to "--".

4. Email Address: Extract all valid email addresses, including personal emails (e.g., dkn@gmail.com) and professional emails (e.g., example@domain.com or example+gmdomain.com). If multiple email addresses are found, list them under the "Email Address" label, separated by commas. If no email address is found, set the value to "--".

5. Website: Extract website URLs in the format www.example.com or https://example.com.

If multiple websites are found, list them under the "Website" label, separated by commas.

If no website is found, set the value to "--".

6. Address: Extract the full address, including street, city, state, and country, if available.

If no address is found, set the value to "--".

7. New Information: If any unexpected or additional information is found on the card (e.g., fax number, tagline, QR code, etc.), label it under "Other important Labels" or create a new relevant label if necessary.

8. Precision: Only include labels that are actually present in the text. Be precise and accurate.


Example Output:
Name: John Doe
Job Title or Designation: Marketing Manager
Company Name: ABC Corp
Phone Number: '+1-123-456-7890', '+1-987-654-3210'
Email Address: john.doe@abccorp.com,dkn@gmail.com
Address: 123 Main St, New York, NY, USA
Website: www.abccorp.com
Other important Labels: Logo: [Description or mention of logo if present], Social Media: @johndoe

''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception('Empty response from Gemini');
      }

      final Map<String, String> labeledText = {};
      final lines = response.text!.split('\n');

      for (var line in lines) {
        if (line.contains(':')) {
          final parts = line.split(':');
          if (parts.length >= 2) {
            final key = parts[0].trim().toUpperCase();
            final value = parts.sublist(1).join(':').trim();
            if (key.isNotEmpty && value.isNotEmpty) {
              labeledText[key] = value;
            }
          }
        }
      }

      if (labeledText.isEmpty) {
        throw Exception('No valid labeled pairs found in response');
      }

      return labeledText;
    } catch (e) {
      print('Error processing with Gemini: $e');
      return {
        'ERROR': 'Failed to process text with Gemini: ${e.toString()}',
        'RAW_TEXT': text
      };
    }
  }

  Future<String> processImage(File imageFile) async {
    try {
      final InputImage inputImage = InputImage.fromFile(imageFile);
      final textRecognizer = GoogleMlKit.vision.textRecognizer();
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      String extractedText = recognizedText.text.trim();
      if (extractedText.isEmpty) {
        throw Exception('No text detected in image');
      }

      return extractedText;
    } catch (e) {
      print('Error processing image: $e');
      return 'Error: Failed to extract text from image';
    } finally {
      GoogleMlKit.vision.textRecognizer().close();
    }
  }

  Future<String> processImageForBarcode(File imageFile) async {
    try {
      final InputImage inputImage = InputImage.fromFile(imageFile);
      final barcodeScanner = GoogleMlKit.vision.barcodeScanner();
      final List<Barcode> barcodes =
          await barcodeScanner.processImage(inputImage);
      return barcodes.isNotEmpty
          ? (barcodes[0].rawValue ?? 'No barcode found')
          : 'No barcode detected';
    } finally {
      GoogleMlKit.vision.barcodeScanner().close();
    }
  }

  // Add this method to your CardProcessing class
  Future<void> saveToCSV(
    List<Map<String, String>> labelMaps, {
    required String eventName,
    required String eventDate,
  }) async {
    try {
      // Get the app's documents directory
      final directory = await getExternalStorageDirectory();
      final path = '${directory!.path}/Test.csv';
      final file = File(path);
      print("CSV Path: $path");

      List<List<dynamic>> rows = [];

      // Check if file exists
      bool fileExists = await file.exists();
      if (fileExists) {
        try {
          // Read existing CSV data
          String existingCsv = await file.readAsString();
          rows = const CsvToListConverter().convert(existingCsv);

          // If file is empty or has no headers, create headers
          if (rows.isEmpty) {
            rows.add(['Event Name', 'Event Date', ...labelMaps.first.keys]);
          }
        } catch (e) {
          print("Error reading existing CSV: $e");
          // If there's an error reading, start fresh
          rows = [
            ['Event Name', 'Event Date', ...labelMaps.first.keys],
          ];
        }
      } else {
        // Create new file with headers
        rows = [
          ['Event Name', 'Event Date', ...labelMaps.first.keys],
        ];
      }

      // Add a new row for each label map
      for (var labels in labelMaps) {
        rows.add([eventName, eventDate, ...labels.values]);
      }

      // Convert to CSV and write to file
      String csv = const ListToCsvConverter().convert(rows);
      await file.writeAsString(csv);
      print('CSV saved successfully at: $path');
    } catch (e) {
      print('Error saving to CSV: $e');
      rethrow;
    }
  }
}

class BizzyCardScanner extends StatefulWidget {
  const BizzyCardScanner({super.key});

  @override
  State<BizzyCardScanner> createState() => _BizzyCardScannerState();
}

class _BizzyCardScannerState extends State<BizzyCardScanner> {
  final ScanBizzyState _state = ScanBizzyState();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Card Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _state.showEventDialog(context, setState),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (_state.eventName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Card(
                  child: ListTile(
                    title: Text('Event: ${_state.eventName}'),
                    subtitle: Text('Date: ${_state.eventDate}'),
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _state.pickImage(true, setState),
                  child: const Text('Front Image'),
                ),
                ElevatedButton(
                  onPressed: () => _state.pickImage(false, setState),
                  child: const Text('Back Image'),
                ),
              ],
            ),
            if (_state.frontImage != null) ...[
              Image.file(_state.frontImage!),
              _state.buildBusinessCardDisplay(_state.frontImageLabels),
            ],
            if (_state.backImage != null) ...[
              Image.file(_state.backImage!),
              _state.buildBusinessCardDisplay(_state.backImageLabels),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _state.showCameraOptions(context, setState),
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}

class ScanBizzyState {
  File? frontImage;
  File? selectedImage;
  File? backImage;
  String frontImageText = "";
  String backImageText = "";
  Map<String, String> frontImageLabels = {};
  Map<String, String> backImageLabels = {};
  final CardProcessing cardProcessing = CardProcessing();
  String eventName = '';
  String eventDate = '';
  final TextEditingController eventNameController = TextEditingController();
  final TextEditingController eventDateController = TextEditingController();
  final ImagePicker picker = ImagePicker();
  List<File> selectedImages = [];
  Map<String, Map<String, String>> bulkImageLabels = {};

  Widget buildBusinessCardDisplay(Map<String, String> labels) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: labels.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key.toUpperCase().replaceAll('_', ' '),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    entry.value,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  const Divider(),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> pickImage(bool isFront, Function setState) async {
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          if (isFront) {
            frontImage = File(pickedFile.path);
            processCardImage(frontImage!, 'front', setState);
          } else {
            backImage = File(pickedFile.path);
            processCardImage(backImage!, 'back', setState);
          }
        });
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> processCardImage(
      File image, String side, Function setState) async {
    try {
      String extractedText = await cardProcessing.processImage(image);
      print('Extracted text: $extractedText'); // Debug log

      Map<String, String> labeledText =
          await cardProcessing.processWithGemini(extractedText);
      print('Gemini response: $labeledText'); // Debug log

      setState(() {
        if (side == 'front') {
          frontImageText = extractedText;
          frontImageLabels = labeledText;
        } else {
          backImageText = extractedText;
          backImageLabels = labeledText;
        }
      });
    } catch (e) {
      print('Error processing card image: $e');
    }
  }

  Future<void> processBulkImages(
      List<File> images, ScanBizzyState state, Function setState) async {
    try {
      for (int i = 0; i < images.length; i++) {
        // Process image and extract text
        String extractedText =
            await state.cardProcessing.processImage(images[i]);
        print('ML Kit Response for Image ${i + 1}: $extractedText');

        // Add a longer delay of 10 seconds after every 5 images
        if (i > 0 && i % 5 == 0) {
          print(
              'Processed 5 images, pausing for 10 seconds to avoid rate limiting...');
          await Future.delayed(const Duration(seconds: 5));
        }

        // Also add a small delay between each image
        if (i > 0) {
          await Future.delayed(const Duration(seconds: 1));
        }

        try {
          // Process extracted text with Gemini
          Map<String, String> labeledText =
              await state.cardProcessing.processWithGemini(extractedText);
          print('Gemini Response for Image ${i + 1}: $labeledText');

          // Update state with key-value pairs for bulk images
          setState(() {
            state.bulkImageLabels['Image_${i + 1}'] = labeledText;
          });

          // Show progress to user
          print('Processed ${i + 1} of ${images.length} images');
        } catch (geminiError) {
          print(
              'Error processing with Gemini for image ${i + 1}: $geminiError');

          // If we hit a quota error, take a longer pause
          if (geminiError.toString().contains('quota')) {
            print('Quota limit reached, pausing for 30 seconds...');
            await Future.delayed(const Duration(seconds: 30));

            // Retry the current image
            i--; // Decrement i to retry the current image
            continue;
          }

          // For other errors, store the error in the labels
          setState(() {
            state.bulkImageLabels['Image_${i + 1}'] = {
              'ERROR': 'Failed to process with Gemini: $geminiError',
              'RAW_TEXT': extractedText
            };
          });
        }
      }
    } catch (e) {
      print('Error in bulk processing: $e');
    }
  }

  void showEventDialog(BuildContext context, Function setState) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Enter Event Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: eventNameController,
                decoration: const InputDecoration(labelText: "Event Name"),
              ),
              TextField(
                controller: eventDateController,
                decoration:
                    const InputDecoration(labelText: "Event Date (Optional)"),
                keyboardType: TextInputType.datetime,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  eventName = eventNameController.text;

                  // Format the date based on user input or fallback to today's date
                  if (eventDateController.text.isEmpty) {
                    // Use today's date if no input is provided
                    eventDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
                  } else {
                    // Parse and format the user input
                    try {
                      DateTime parsedDate = DateFormat('dd-MM-yyyy')
                          .parseStrict(eventDateController.text);
                      eventDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      // Handle invalid input
                      eventDate = "Invalid Date Format";
                    }
                  }
                });
                Navigator.pop(context);
              },
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  Future<void> showCameraOptions(
      BuildContext context, Function setState) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_front_outlined),
              title:
                  const Text('Capture Front'), // Changed to match functionality
              onTap: () {
                Navigator.pop(context);
                captureFrontCamera(setState);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_rear_outlined),
              title:
                  const Text('Capture Back'), // Changed to match functionality
              onTap: () {
                Navigator.pop(context);
                captureBackCamera(setState);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> captureFrontCamera(Function setState) async {
    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );
      if (pickedFile != null) {
        setState(() {
          frontImage = File(pickedFile.path); // Directly set frontImage
        });
        await processCardImage(
            frontImage!, 'front', setState); // Process the image
      }
    } catch (e) {
      print('Error capturing front camera: $e');
    }
  }

  Future<void> captureBackCamera(Function setState) async {
    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (pickedFile != null) {
        setState(() {
          backImage = File(pickedFile.path); // Directly set backImage
        });
        await processCardImage(
            backImage!, 'back', setState); // Process the image
      }
    } catch (e) {
      print('Error capturing back camera: $e');
    }
  }

  Future<void> gallary(BuildContext context, Function setState) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Select From Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final List<XFile> pickedFiles = await picker.pickMultiImage();
                if (pickedFiles.isNotEmpty) {
                  if (pickedFiles.length > 50) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('You can only select up to 50 images.'),
                      ),
                    );
                  } else {
                    setState(() {
                      selectedImages =
                          pickedFiles.map((file) => File(file.path)).toList();
                    });
                    processBulkImages(selectedImages, this, setState);
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}

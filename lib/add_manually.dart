import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'save_conference.dart'; // Ensure this import points to your SaveConference page

class AddManuallyPage extends StatefulWidget {
  const AddManuallyPage({super.key});

  @override
  _AddManuallyPageState createState() => _AddManuallyPageState();
}

class _AddManuallyPageState extends State<AddManuallyPage> {
  // Controllers for form fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _jobController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _industryController = TextEditingController();
  final TextEditingController _conferenceController = TextEditingController();

  File? _image;
  final ImagePicker _picker = ImagePicker();

  // Image picker function with compression
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Compress image to 70% quality
      );
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking image: ${e.toString()}")),
      );
    }
  }

  // Validate email format
  bool _validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  // Validate phone number format
  bool _validatePhone(String phone) {
    final phoneRegex =
        RegExp(r'^[0-9]{10}$'); // Assumes a 10-digit phone number
    return phoneRegex.hasMatch(phone);
  }

  // Handle save and navigation
  void _handleSave() {
    // Validate required fields
    if (_nameController.text.isEmpty || _image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please provide at least a name and image")),
      );
      return;
    }

    // Validate email format (if provided)
    if (_emailController.text.isNotEmpty &&
        !_validateEmail(_emailController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid email address")),
      );
      return;
    }

    // Validate phone number format (if provided)
    if (_phoneController.text.isNotEmpty &&
        !_validatePhone(_phoneController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please enter a valid 10-digit phone number")),
      );
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Save"),
        content: const Text("Are you sure you want to save this card?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close the dialog
              _saveAndNavigate(); // Proceed with saving and navigation
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // Save data and navigate to SaveConference
  void _saveAndNavigate() {
    // Create the processed image data
    final processedImage = {
      'imagePath': _image!.path,
      'timestamp': DateTime.now().toString(),
    };

    // Create front labels (all optional except name)
    final Map<String, String> frontLabels = {
      'name': _nameController.text,
    };

    // Add optional front labels if they're not empty
    if (_jobController.text.isNotEmpty) {
      frontLabels['job'] = _jobController.text;
    }
    if (_companyController.text.isNotEmpty) {
      frontLabels['company'] = _companyController.text;
    }
    if (_addressController.text.isNotEmpty) {
      frontLabels['address'] = _addressController.text;
    }
    if (_phoneController.text.isNotEmpty) {
      frontLabels['phone'] = _phoneController.text;
    }
    if (_emailController.text.isNotEmpty) {
      frontLabels['email'] = _emailController.text;
    }
    if (_websiteController.text.isNotEmpty) {
      frontLabels['website'] = _websiteController.text;
    }

    // Create back labels (all optional)
    final Map<String, String> backLabels = {};
    if (_industryController.text.isNotEmpty) {
      backLabels['industry'] = _industryController.text;
    }

    // Navigate to SaveConference with the data
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaveConference(
          frontLabels: frontLabels,
          backLabels: backLabels,
          eventName: _conferenceController.text.isNotEmpty
              ? _conferenceController.text
              : "Unnamed Conference",
          eventDate: DateTime.now().toString(),
          processedImages: [processedImage],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFededed),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Navigation Bar
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      color: Colors.blue[700],
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          "Add Card Manually",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Image Picker
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: 500,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(18),
                      image: _image != null
                          ? DecorationImage(
                              image: FileImage(_image!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _image == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.add_a_photo_outlined,
                                size: 48,
                                color: Colors.black54,
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Tap to add image",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),

                const SizedBox(height: 24),

                // Form Fields
                _buildTextField(
                  label: "Name",
                  controller: _nameController,
                  required: true,
                ),
                _buildTextField(
                  label: "Job Title",
                  controller: _jobController,
                ),
                _buildTextField(
                  label: "Company",
                  controller: _companyController,
                ),
                _buildTextField(
                  label: "Address",
                  controller: _addressController,
                ),
                _buildTextField(
                  label: "Phone",
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                _buildTextField(
                  label: "Email",
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                _buildTextField(
                  label: "Website",
                  controller: _websiteController,
                ),
                _buildTextField(
                  label: "Industry",
                  controller: _industryController,
                ),
                _buildTextField(
                  label: "Conference Name",
                  controller: _conferenceController,
                ),

                const SizedBox(height: 32),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF42A5F5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Save Card",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            required ? "$label*" : label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.blue[700],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue.shade700, width: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Dispose all controllers
    _nameController.dispose();
    _jobController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _industryController.dispose();
    _conferenceController.dispose();
    super.dispose();
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CodiaPage extends StatefulWidget {
  const CodiaPage({super.key});

  @override
  State<StatefulWidget> createState() => _CodiaPage();
}

class _CodiaPage extends State<CodiaPage> {
  File? _profileImage;
  bool _isEditing = false; // Flag to toggle editing mode
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _joinedDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Load saved user data when the page is initialized
  }

  // Function to pick an image using ImagePicker
  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final savedImage = await _saveImageLocally(pickedFile);
        setState(() {
          _profileImage = savedImage;
        });
        await _saveImagePath(savedImage.path); // Save the image path
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  // Save the picked image locally in the app's directory
  Future<File> _saveImageLocally(XFile pickedFile) async {
    final directory = await getApplicationDocumentsDirectory();
    final path = directory.path;
    final fileName = pickedFile.name;

    final File newImage = await File(pickedFile.path).copy('$path/$fileName');
    return newImage;
  }

  // Save the image path to SharedPreferences
  Future<void> _saveImagePath(String imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', imagePath);
  }

  // Load saved user data from SharedPreferences
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _userNameController.text = prefs.getString('username') ?? 'vishal@123';
      _contactController.text = prefs.getString('contact') ?? '+1234567890';
      _emailController.text = prefs.getString('email') ?? 'vishalbayslope@123';
      _joinedDateController.text =
          prefs.getString('joined_date') ?? '01/01/2022';

      // Load the profile image if the path is saved
      final imagePath = prefs.getString('profile_image_path');
      if (imagePath != null) {
        _profileImage = File(imagePath);
      }
    });
  }

  // Save the user data to SharedPreferences
  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('username', _userNameController.text);
    await prefs.setString('contact', _contactController.text);
    await prefs.setString('email', _emailController.text);
    await prefs.setString('joined_date', _joinedDateController.text);
  }

  // Show a dialog to edit a specific field (username, email, contact)
  Future<void> _showEditDialog(String field) async {
    TextEditingController controller;
    String currentValue;

    if (field == 'username') {
      controller = _userNameController;
      currentValue = _userNameController.text;
    } else if (field == 'email') {
      controller = _emailController;
      currentValue = _emailController.text;
    } else if (field == 'contact') {
      controller = _contactController;
      currentValue = _contactController.text;
    } else {
      controller = _joinedDateController;
      currentValue = _joinedDateController.text;
    }

    // Open dialog for field update
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit $field'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Enter new $field',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  if (field == 'username') {
                    _userNameController.text = controller.text;
                  } else if (field == 'email') {
                    _emailController.text = controller.text;
                  } else if (field == 'contact') {
                    _contactController.text = controller.text;
                  } else {
                    _joinedDateController.text = controller.text;
                  }
                });
                Navigator.of(context).pop();
                _saveUserData(); // Save updated data
              },
              child: Text('Save'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog without saving
              },
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Container(
          width: 430,
          height: 932,
          decoration: BoxDecoration(
            color: const Color(0xffececec),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 174,
                width: 83,
                top: 88,
                child: Text(
                  'Profile',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    fontSize: 24,
                    color: const Color(0xff42a5f5),
                    fontFamily: 'MavenPro-Bold',
                    fontWeight: FontWeight.normal,
                  ),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Back functionality added to the existing SVG image
              Positioned(
                left: 32,
                width: 37,
                top: 51,
                height: 37,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context); // Navigate back
                  },
                  child: SvgPicture.asset(
                    'assets/Group_profile.svg',
                    width: 37,
                    height: 37,
                  ),
                ),
              ),
              Positioned(
                left: 127,
                width: 176,
                top: 164,
                height: 176,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 88,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!)
                        : null,
                    child: _profileImage == null
                        ? Icon(
                            Icons.camera_alt,
                            color: Colors.grey[700],
                            size: 50,
                          )
                        : null,
                  ),
                ),
              ),
              Positioned(
                left: 169,
                width: 94,
                top: 362,
                child: Text(
                  'Hey Vishal!',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    fontSize: 18,
                    color: const Color(0xff1e67b0),
                    fontFamily: 'MavenPro-Bold',
                    fontWeight: FontWeight.normal,
                  ),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Positioned(
                left: 108,
                width: 95,
                top: 441,
                height: 20,
                child: Text(
                  'User Name:',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff42a5f5),
                      fontFamily: 'MavenPro-Bold',
                      fontWeight: FontWeight.normal),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Positioned(
                left: 225,
                width: 150,
                top: 441,
                child: GestureDetector(
                  onTap: () =>
                      _showEditDialog('username'), // Show dialog for username
                  child: Text(
                    _userNameController.text,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff000000),
                      fontFamily: 'MavenPro-Medium',
                      fontWeight: FontWeight.normal,
                    ),
                    maxLines: 9999,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Positioned(
                left: 108,
                width: 95,
                top: 483,
                height: 20,
                child: Text(
                  'Email:',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff42a5f5),
                      fontFamily: 'MavenPro-Bold',
                      fontWeight: FontWeight.normal),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Positioned(
                left: 225,
                width: 152,
                top: 483,
                height: 20,
                child: GestureDetector(
                  onTap: () =>
                      _showEditDialog('email'), // Show dialog for email
                  child: Text(
                    _emailController.text,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff000000),
                      fontFamily: 'MavenPro-Medium',
                      fontWeight: FontWeight.normal,
                    ),
                    maxLines: 9999,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Positioned(
                left: 108,
                width: 75,
                top: 525,
                height: 20,
                child: Text(
                  'Contact:',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff42a5f5),
                      fontFamily: 'MavenPro-Bold',
                      fontWeight: FontWeight.normal),
                  maxLines: 9999,
                ),
              ),
              Positioned(
                left: 225,
                width: 150,
                top: 525,
                child: GestureDetector(
                  onTap: () =>
                      _showEditDialog('contact'), // Show dialog for contact
                  child: Text(
                    _contactController.text,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff000000),
                      fontFamily: 'MavenPro-Medium',
                      fontWeight: FontWeight.normal,
                    ),
                    maxLines: 9999,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Positioned(
                left: 362,
                width: 14,
                top: 417,
                height: 14,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isEditing = !_isEditing; // Toggle editing mode
                      if (!_isEditing) {
                        // Save data when editing is finished
                        _saveUserData();
                      }
                    });
                  },
                  child: SvgPicture.asset(
                    'assets/cuida_edit-outline.svg',
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
              // Added "Joined Date" section
              Positioned(
                left: 108,
                width: 104,
                top: 567,
                height: 20,
                child: Text(
                  'Joined Date:',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff42a5f5),
                      fontFamily: 'MavenPro-Bold',
                      fontWeight: FontWeight.normal),
                  maxLines: 9999,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Positioned(
                left: 225,
                width: 150,
                top: 567,
                height: 20,
                child: GestureDetector(
                  onTap: () => _showEditDialog(
                      'joined_date'), // Show dialog for joined date
                  child: Text(
                    _joinedDateController.text,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      decoration: TextDecoration.none,
                      fontSize: 16,
                      color: const Color(0xff000000),
                      fontFamily: 'MavenPro-Medium',
                      fontWeight: FontWeight.normal,
                    ),
                    maxLines: 9999,
                    overflow: TextOverflow.ellipsis,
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

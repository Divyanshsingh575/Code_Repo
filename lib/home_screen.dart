import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'add_manually.dart';
import 'backend/card_processing.dart';
import 'dart:io';
import 'profile.dart';
import 'save_conference.dart';
import 'package:share_plus/share_plus.dart';
import 'support.dart';
import 'sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SizeConfig {
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;

  static void init(BuildContext context) {
    final mediaQueryData = MediaQuery.of(context);
    screenWidth = mediaQueryData.size.width;
    screenHeight = mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;
  }

  static double getProportionalWidth(double width) {
    return blockSizeHorizontal * width;
  }

  static double getProportionalHeight(double height) {
    return blockSizeVertical * height;
  }
}

class ScanBizzyHome extends StatefulWidget {
  const ScanBizzyHome({super.key});
  @override
  _ScanBizzyHomeState createState() => _ScanBizzyHomeState();
}

class _ScanBizzyHomeState extends State<ScanBizzyHome> {
  final ScanBizzyState _state = ScanBizzyState();
  final TextEditingController _userNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _state.showEventDialog(context, setState);
    });
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userNameController.text = prefs.getString('username') ?? 'Guest';
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context); // Initialize SizeConfig

    return Scaffold(
      backgroundColor: Color(0xFFededed),
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            // Former AppBar content
            Container(
              color: Color(0xFFededed),
              padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.getProportionalWidth(2),
                vertical: SizeConfig.getProportionalHeight(1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 0,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                        child: SvgPicture.asset(
                          'assets/home/side.svg',
                          width: SizeConfig.getProportionalWidth(7),
                          height: SizeConfig.getProportionalHeight(4),
                        ),
                      ),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  Column(
                    children: [
                      SizedBox(height: SizeConfig.getProportionalHeight(1)),
                      Text(
                        "LOGO",
                        style: TextStyle(
                          color: Colors.black,
                          letterSpacing: 6,
                          fontSize: SizeConfig.getProportionalWidth(5),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: SizeConfig.getProportionalHeight(0.5)),
                    ],
                  ),
                  if (_state.frontImageText.isNotEmpty ||
                      _state.backImageText.isNotEmpty ||
                      _state.bulkImageLabels.isNotEmpty)
                    Container(
                      margin: EdgeInsets.only(
                          right: SizeConfig.getProportionalWidth(2)),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(60),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 30,
                            spreadRadius: 0,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: SvgPicture.asset(
                          'assets/home/reload.svg',
                          width: SizeConfig.getProportionalWidth(10),
                          height: SizeConfig.getProportionalHeight(5),
                        ),
                        onPressed: () {
                          setState(() {
                            _state.frontImage = null;
                            _state.backImage = null;
                            _state.frontImageText = '';
                            _state.backImageText = '';
                            _state.frontImageLabels.clear();
                            _state.backImageLabels.clear();
                            _state.bulkImageLabels.clear();
                            _state.eventName = '';
                            _state.eventDate = '';
                            _state.selectedImages.clear();
                            _state.showEventDialog(context, setState);
                          });
                        },
                      ),
                    )
                  else
                    SizedBox(width: SizeConfig.getProportionalWidth(10)),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildEventInfo(),
                  _buildImageButtons(),
                  Container(
                    margin: EdgeInsets.all(SizeConfig.getProportionalWidth(4)),
                    padding: EdgeInsets.all(SizeConfig.getProportionalWidth(4)),
                    width: SizeConfig.getProportionalWidth(90),
                    height: SizeConfig.getProportionalHeight(40),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFFffffff), width: 1),
                      borderRadius: BorderRadius.circular(23),
                      color: Colors.grey.shade100,
                    ),
                    child: _state.frontImageText.isNotEmpty ||
                            _state.backImageText.isNotEmpty ||
                            _state.bulkImageLabels.isNotEmpty
                        ? SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_state.frontImageLabels.isNotEmpty) ...[
                                  Text(
                                    "Front Details",
                                    style: TextStyle(
                                      fontSize:
                                          SizeConfig.getProportionalWidth(4),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(
                                      height:
                                          SizeConfig.getProportionalHeight(1)),
                                  ..._state.frontImageLabels.entries
                                      .map((entry) {
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical:
                                              SizeConfig.getProportionalHeight(
                                                  1)),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width:
                                                SizeConfig.getProportionalWidth(
                                                    40),
                                            child: Text(
                                              "${entry.key}: ",
                                              style: TextStyle(
                                                fontSize: SizeConfig
                                                    .getProportionalWidth(4),
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF42A5F5),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              entry.value,
                                              style: TextStyle(
                                                fontSize: SizeConfig
                                                    .getProportionalWidth(4),
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                                if (_state.backImageLabels.isNotEmpty) ...[
                                  SizedBox(
                                      height:
                                          SizeConfig.getProportionalHeight(2)),
                                  Text(
                                    "Back Details",
                                    style: TextStyle(
                                      fontSize:
                                          SizeConfig.getProportionalWidth(4),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(
                                      height:
                                          SizeConfig.getProportionalHeight(1)),
                                  ..._state.backImageLabels.entries
                                      .map((entry) {
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical:
                                              SizeConfig.getProportionalHeight(
                                                  1)),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width:
                                                SizeConfig.getProportionalWidth(
                                                    40),
                                            child: Text(
                                              "${entry.key}: ",
                                              style: TextStyle(
                                                fontSize: SizeConfig
                                                    .getProportionalWidth(4),
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF42A5F5),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              entry.value,
                                              style: TextStyle(
                                                fontSize: SizeConfig
                                                    .getProportionalWidth(4),
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                                if (_state.bulkImageLabels.isNotEmpty) ...[
                                  SizedBox(
                                      height:
                                          SizeConfig.getProportionalHeight(2)),
                                  Text(
                                    "Bulk Images Details",
                                    style: TextStyle(
                                      fontSize:
                                          SizeConfig.getProportionalWidth(4),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(
                                      height:
                                          SizeConfig.getProportionalHeight(1)),
                                  ..._state.bulkImageLabels.entries
                                      .map((imageEntry) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${imageEntry.key}:",
                                          style: TextStyle(
                                            fontSize:
                                                SizeConfig.getProportionalWidth(
                                                    4),
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        ...(imageEntry.value)
                                            .entries
                                            .map((entry) {
                                          return Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: SizeConfig
                                                    .getProportionalHeight(1)),
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: SizeConfig
                                                      .getProportionalWidth(40),
                                                  child: Text(
                                                    "${entry.key}: ",
                                                    style: TextStyle(
                                                      fontSize: SizeConfig
                                                          .getProportionalWidth(
                                                              4),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF42A5F5),
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    entry.value,
                                                    style: TextStyle(
                                                      fontSize: SizeConfig
                                                          .getProportionalWidth(
                                                              4),
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                        SizedBox(
                                            height: SizeConfig
                                                .getProportionalHeight(2)),
                                      ],
                                    );
                                  }),
                                ],
                              ],
                            ),
                          )
                        : Center(),
                  ),
                  SizedBox(height: SizeConfig.getProportionalHeight(1)),
                  _buildActionButtons(),
                ],
              ),
            ),
            Container(
              padding:
                  EdgeInsets.only(bottom: SizeConfig.getProportionalHeight(1)),
              child: _buildBottomButtons(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () => _state.pickImage(true, setState),
            child: _buildButtonContainer(
              svgPath: 'assets/home/front.svg',
              label: 'Front Side of Card',
              image: _state.frontImage,
            ),
          ),
          GestureDetector(
            onTap: () => _state.pickImage(false, setState),
            child: _buildButtonContainer(
              svgPath: 'assets/home/Union.svg',
              label: 'Back Side of Card',
              image: _state.backImage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonContainer({
    required String svgPath,
    required String label,
    File? image,
  }) {
    return Container(
      height: 154,
      width: 163,
      decoration: BoxDecoration(
        color: Color(0xFFffffff),
        borderRadius: BorderRadius.circular(17),
        boxShadow: [],
      ),
      child: image != null
          ? Column(
              children: [
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(color: Colors.black54, fontSize: 16),
                ),
                const SizedBox(height: 7),
                Container(
                  height: 80,
                  width: 155,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: FileImage(image),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  svgPath,
                  width: 40,
                  height: 40,
                  colorFilter: const ColorFilter.mode(
                    Color.fromARGB(255, 162, 146, 255),
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(color: Colors.black54, fontSize: 16),
                ),
              ],
            ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            'Save Conference',
            'assets/home/pluse.svg',
            () {
              // Create a list to store all selected images and their types
              List<Map<String, dynamic>> processedImages = [];

              // Handle front image if exists
              if (_state.frontImage != null) {
                processedImages.add({
                  'image': _state.frontImage,
                  'type': 'front',
                  'labels': _state.frontImageLabels,
                });
              }

              // Handle back image if exists
              if (_state.backImage != null) {
                processedImages.add({
                  'image': _state.backImage,
                  'type': 'back',
                  'labels': _state.backImageLabels,
                });
              }

              // Handle bulk images
              for (var i = 0; i < _state.selectedImages.length; i++) {
                String currentImageKey = "Image_${i + 1}";
                Map<String, String> currentImageLabels =
                    _state.bulkImageLabels[currentImageKey] ?? {};

                processedImages.add({
                  'image': _state.selectedImages[i],
                  'type': 'bulk_${i + 1}',
                  'labels': currentImageLabels,
                });
              }

              // Navigate to SaveConference with all data
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SaveConference(
                    frontLabels:
                        _state.frontImageLabels, // Pass front image labels
                    backLabels:
                        _state.backImageLabels, // Pass back image labels
                    eventName: _state.eventName,
                    processedImages: processedImages,
                    eventDate: _state.eventDate,
                  ),
                ),
              ).then((_) {
                // After returning from SaveConference, reset the state
                setState(() {
                  _state.frontImage = null;
                  _state.backImage = null;
                  _state.frontImageText = '';
                  _state.backImageText = '';
                  _state.frontImageLabels.clear();
                  _state.backImageLabels.clear();
                  _state.eventName = '';
                  _state.eventDate = '';
                  _state.selectedImages.clear();
                  _state.bulkImageLabels.clear();
                });

                // Show a success message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data saved successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );

                // Show the event dialog again
                _state.showEventDialog(context, setState);
              });
            },
          ),
          _buildActionButton(
            'Add Manually',
            'assets/home/pluse.svg',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddManuallyPage()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
      String label, String svgPath, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Color(0xFF42A5F5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              // fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 6), // Space between text and icon
          SvgPicture.asset(
            svgPath,
            width: 15,
            height: 15,
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 7),
      child: GestureDetector(
        // Wrap the Column with GestureDetector
        onTap: () =>
            _state.showEventDialog(context, setState), // Show dialog on tap
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              // Using Row to add an edit icon
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Conference Name: ',
                          style: const TextStyle(
                              fontSize: 16, color: Color(0xFF42A5F5)),
                        ),
                        TextSpan(
                          text: _state.eventName.isNotEmpty
                              ? _state.eventName
                              : 'No Event Name Set',
                          style: const TextStyle(
                              fontSize: 16, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
                // Optional: adds edit icon
              ],
            ),
            SizedBox(height: 5),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Date of Conference: ',
                    style: const TextStyle(fontSize: 14, color: Colors.blue),
                  ),
                  TextSpan(
                    text: _state.eventDate.isNotEmpty
                        ? _state.eventDate
                        : 'No Event Date Set',
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildIconButton(
            'assets/home/camera.svg',
            'Camera',
            onPressed: () => _state.showCameraOptions(context, setState),
          ),
          _buildIconButton(
            'assets/home/upload.svg',
            'Upload',
            onPressed: () => _state.gallary(context, setState),
          ),
          _buildIconButton(
            'assets/home/share.svg',
            'Share CSV File',
            onPressed: () async {
              try {
                final csvPath =
                    '/storage/emulated/0/Android/data/com.example.flutter_application_1/files/Test.csv';

                // Check if file exists
                final file = File(csvPath);
                if (await file.exists()) {
                  // Share the CSV file
                  await Share.shareXFiles(
                    [XFile(csvPath)],
                    subject: 'Business Cards CSV',
                    text: 'Here is the exported business cards data.',
                  );
                } else {
                  try {
                    if (_state.frontImageLabels.isNotEmpty ||
                        _state.backImageLabels.isNotEmpty ||
                        _state.bulkImageLabels.isNotEmpty) {
                      // Create a list to hold all label maps
                      List<Map<String, String>> allLabelMaps = [];

                      // Add front image labels (if available)
                      if (_state.frontImageLabels.isNotEmpty) {
                        allLabelMaps.add(_state.frontImageLabels);
                      }

                      // Add back image labels (if available)
                      if (_state.backImageLabels.isNotEmpty) {
                        allLabelMaps.add(_state.backImageLabels);
                      }

                      // Add bulk image labels (if available)
                      if (_state.bulkImageLabels.isNotEmpty) {
                        for (var entry in _state.bulkImageLabels.entries) {
                          allLabelMaps
                              .add(entry.value); // Add each bulk image's labels
                        }
                      }

                      // Save all label maps to CSV
                      await _state.cardProcessing.saveToCSV(
                        allLabelMaps,
                        eventName: _state.eventName, // Pass eventName
                        eventDate: _state.eventDate, // Pass eventDate
                      );

                      // Share the CSV file
                      await Share.shareXFiles(
                        [XFile(csvPath)],
                        subject: 'Business Cards CSV',
                        text: 'Here is the exported business cards data.',
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'No data available to share. Please scan a card first.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error creating CSV file: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error sharing CSV file: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          _buildIconButton(
            'assets/home/view.svg',
            'View CSV',
            onPressed: () async {
              try {
                // Check if there are any labels to save (front, back, or bulk)
                if (_state.frontImageLabels.isNotEmpty ||
                    _state.backImageLabels.isNotEmpty ||
                    _state.bulkImageLabels.isNotEmpty) {
                  // Create a list to hold all label maps
                  List<Map<String, String>> allLabelMaps = [];

                  // Add front image labels (if available)
                  if (_state.frontImageLabels.isNotEmpty) {
                    allLabelMaps.add(_state.frontImageLabels);
                  }

                  // Add back image labels (if available)
                  if (_state.backImageLabels.isNotEmpty) {
                    allLabelMaps.add(_state.backImageLabels);
                  }

                  // Add bulk image labels (if available)
                  if (_state.bulkImageLabels.isNotEmpty) {
                    for (var entry in _state.bulkImageLabels.entries) {
                      allLabelMaps
                          .add(entry.value); // Add each bulk image's labels
                    }
                  }

                  // Save all label maps to CSV
                  await _state.cardProcessing.saveToCSV(
                    allLabelMaps,
                    eventName: _state.eventName, // Pass eventName
                    eventDate: _state.eventDate, // Pass eventDate
                  );

                  // Show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Labels saved successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _viewCSVFiles();
                } else {
                  // Show message if no labels are available to save
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('No labels to save. Please scan a card first.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              } catch (e) {
                // Show error message if something goes wrong
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error saving labels: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          _buildIconButton(
            'assets/home/support.svg',
            'support',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SupportPage()),
              );
            },
          ),
        ],
      ),
    );
  }

  void _viewCSVFiles() async {
    final directory = await Directory(
            '/storage/emulated/0/Android/data/com.example.flutter_application_1/files')
        .create(recursive: true);
    final files = directory
        .listSync()
        .where((file) => file.path.endsWith('.csv'))
        .toList();
    if (files.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No CSV files found'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Your CSV Files'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: files.length,
              itemBuilder: (context, index) {
                final file = files[index];
                final fileName = file.path.split('/').last;
                return ListTile(
                  leading: Icon(Icons.file_present),
                  title: Text(fileName),
                  onTap: () async {
                    try {
                      final contents = await File(file.path).readAsString();
                      final List<List<dynamic>> csvData =
                          const CsvToListConverter().convert(contents);
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.9,
                              height: MediaQuery.of(context).size.height * 0.8,
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        fileName,
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.share),
                                            onPressed: () async {
                                              await Share.shareXFiles(
                                                [XFile(file.path)],
                                                subject: 'Business Cards CSV',
                                                text:
                                                    'Here is the exported business cards data.',
                                              );
                                            },
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.close),
                                            onPressed: () =>
                                                Navigator.pop(context),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                  Expanded(
                                    child: Scrollbar(
                                      thumbVisibility: true,
                                      thickness: 8,
                                      child: Scrollbar(
                                        thumbVisibility: true,
                                        thickness: 8,
                                        notificationPredicate: (notification) =>
                                            notification.depth == 1,
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.vertical,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color:
                                                        Colors.grey.shade300),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: csvData.map((row) {
                                                  return Row(
                                                    children: row.map((cell) {
                                                      return Container(
                                                        padding:
                                                            EdgeInsets.all(8),
                                                        decoration:
                                                            BoxDecoration(
                                                          border: Border.all(
                                                            color: Colors
                                                                .grey.shade300,
                                                          ),
                                                        ),
                                                        constraints:
                                                            BoxConstraints(
                                                          minWidth: 100,
                                                        ),
                                                        child: Text(
                                                          cell?.toString() ??
                                                              '',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error reading file: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              child: Text('Close'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  Widget _buildIconButton(
    String svgPath,
    String label, {
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.4),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: SvgPicture.asset(
              svgPath,
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                Color.fromARGB(255, 0, 0, 0),
                BlendMode.srcIn,
              ),
            ),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: Color.fromARGB(255, 255, 255, 255),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF42A5F5),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                ),
              ),
              child: SingleChildScrollView(
                // Make header scrollable if needed
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 283, // Fixed width
                      decoration: BoxDecoration(
                        color: Color(0xFF42A5F5),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(70),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(17.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LOGO',
                              style: TextStyle(
                                color: const Color.fromARGB(255, 6, 126, 255),
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 30),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CodiaPage(),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/home/profile.svg', // Add your SVG image path here
                                    width: 40,
                                    height: 40,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Hi ${_userNameController.text}!', // Dynamic username display
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Menu Items
            ListTile(
              leading: SvgPicture.asset(
                'assets/home/home.svg',
                width: 27,
                height: 27,
              ),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: SvgPicture.asset(
                'assets/home/save_card.svg',
                width: 25,
                height: 25,
              ),
              title: const Text('Your CSV Files'),
              onTap: () {
                Navigator.pop(
                  context,
                );
                _viewCSVFiles();
              },
            ),
            ListTile(
              leading: SvgPicture.asset(
                'assets/home/allcard.svg',
                width: 25,
                height: 25,
              ),
              title: const Text('Your All Cards'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SaveConference.viewOnly(),
                  ),
                );
              },
            ),
            ListTile(
              leading: SvgPicture.asset(
                'assets/home/saveconfrance.svg',
                width: 25,
                height: 25,
              ),
              title: const Text('Saved Conferences'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SaveConference.viewOnly(),
                  ),
                );
              },
            ),
            ListTile(
              leading: SvgPicture.asset(
                'assets/home/Faq.svg',
                width: 25,
                height: 25,
              ),
              title: const Text('FAQ'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SupportPage()),
                );
              },
            ),
            ListTile(
                leading: SvgPicture.asset(
                  'assets/home/support.svg',
                  width: 25,
                  height: 25,
                ),
                title: const Text('Support'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SupportPage()),
                  );
                }),
            Spacer(),
            Padding(
              padding: const EdgeInsets.all(40.0),
              child: Align(
                alignment:
                    Alignment.centerRight, // Aligning the button to the right
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SignInPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF42A5F5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 10),
                    minimumSize: Size(double.infinity, 20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment
                        .spaceBetween, // Space between the text and SVG
                    children: [
                      Expanded(
                        child: Text(
                          'Signout',
                          textAlign:
                              TextAlign.center, // This will center the text
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            right:
                                17), // Adjust this value to move the SVG to the left
                        child: SvgPicture.asset(
                          'assets/signout_profile.svg',
                          width: 25,
                          height: 25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ), // Closing parenthesis for Column widget
    ); // Closing parenthesis for Drawer widget
  }
}

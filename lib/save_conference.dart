import 'package:flutter/material.dart';
import 'package:flutter_application_1/add_manually.dart';
import 'all_card.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';

class SaveConference extends StatefulWidget {
  final Map<String, String> frontLabels;
  final Map<String, String> backLabels;
  final String eventName;
  final String eventDate;
  final List<Map<String, dynamic>> processedImages;
  final bool isViewOnly;

  const SaveConference({
    super.key,
    required this.frontLabels,
    required this.backLabels,
    required this.eventName,
    required this.eventDate,
    required this.processedImages,
  }) : isViewOnly = false;

  const SaveConference.viewOnly({super.key})
      : frontLabels = const {},
        backLabels = const {},
        eventName = '',
        eventDate = '',
        processedImages = const [],
        isViewOnly = true;

  @override
  _SaveConferenceState createState() => _SaveConferenceState();
}

class _SaveConferenceState extends State<SaveConference> {
  List<Map<String, dynamic>> conferences = [];
  List<Map<String, dynamic>> _filteredConferences = [];
  TextEditingController searchController = TextEditingController();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadConferences();
    if (!widget.isViewOnly && widget.eventName.isNotEmpty && !_isInitialized) {
      await _updateConferences();
      _isInitialized = true;
    }
    searchController.addListener(_filterConferences);
  }

  Future<void> _loadConferences() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? encodedData = prefs.getString('savedConferences');
      if (encodedData != null) {
        List<dynamic> decodedData = jsonDecode(encodedData);
        setState(() {
          conferences = decodedData.map((conference) {
            return {
              'name': conference['name'],
              'date': conference['date'],
              'images': (conference['images'] as List<dynamic>).map((image) {
                return {
                  'image': File(image['imagePath']),
                  'labels': image['labels'],
                  'frontLabels': image['frontLabels'],
                  'backLabels': image['backLabels'],
                  'type': image['type'],
                };
              }).toList(),
              'frontLabels':
                  Map<String, String>.from(conference['frontLabels']),
              'backLabels': Map<String, String>.from(conference['backLabels']),
            };
          }).toList();
          _filteredConferences = List.from(conferences);
        });
      }
    } catch (e) {
      print('Error loading conferences: $e');
    }
  }

  Future<void> _saveConferences() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<Map<String, dynamic>> encodedConferences =
          conferences.map((conference) {
        return {
          'name': conference['name'],
          'date': conference['date'],
          'images': (conference['images'] as List<dynamic>).map((image) {
            return {
              'imagePath': image['image'] is File
                  ? (image['image'] as File).path
                  : image['image'].path,
              'labels': image['labels'],
              'frontLabels': image['frontLabels'],
              'backLabels': image['backLabels'],
              'type': image['type'],
            };
          }).toList(),
          'frontLabels': conference['frontLabels'],
          'backLabels': conference['backLabels'],
        };
      }).toList();

      await prefs.setString('savedConferences', jsonEncode(encodedConferences));
    } catch (e) {
      print('Error saving conferences: $e');
    }
  }

  Future<void> _updateConferences() async {
    if (widget.eventName.isEmpty) return;

    setState(() {
      int existingIndex =
          conferences.indexWhere((conf) => conf['name'] == widget.eventName);

      if (existingIndex != -1) {
        // Update existing conference
        Map<String, dynamic> existingConference = conferences[existingIndex];

        // Merge processedImages
        List<Map<String, dynamic>> updatedImages = [
          ...List<Map<String, dynamic>>.from(existingConference['images']),
          ...widget.processedImages.map((image) {
            return {
              ...image,
              'frontLabels': widget.frontLabels,
              'backLabels': widget.backLabels,
            };
          }).toList(),
        ];

        // Merge frontLabels
        Map<String, String> mergedFrontLabels = {
          ...Map<String, String>.from(existingConference['frontLabels']),
          ...widget.frontLabels,
        };

        // Merge backLabels
        Map<String, String> mergedBackLabels = {
          ...Map<String, String>.from(existingConference['backLabels']),
          ...widget.backLabels,
        };

        // Update the conference
        conferences[existingIndex] = {
          'name': widget.eventName,
          'date': widget.eventDate,
          'images': updatedImages,
          'frontLabels': mergedFrontLabels,
          'backLabels': mergedBackLabels,
        };
      } else {
        // Add new conference
        conferences.add({
          'name': widget.eventName,
          'date': widget.eventDate,
          'images': widget.processedImages.map((image) {
            return {
              ...image,
              'frontLabels': widget.frontLabels,
              'backLabels': widget.backLabels,
            };
          }).toList(),
          'frontLabels': widget.frontLabels,
          'backLabels': widget.backLabels,
        });
      }

      _filteredConferences = List.from(conferences);
    });

    await _saveConferences();
  }

  void _filterConferences() {
    final query = searchController.text.toLowerCase();
    setState(() {
      _filteredConferences = conferences.where((conference) {
        final name = conference['name'].toString().toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFededed),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircularButton(
                    SvgPicture.asset(
                      'assets/home/backbutton.svg',
                      width: 37,
                      height: 37,
                    ),
                    () => Navigator.pop(context),
                  ),
                  _buildCircularButton(
                    SvgPicture.asset(
                      'assets/home/reload.svg',
                      width: 37,
                      height: 37,
                    ),
                    () => setState(() {}),
                  ),
                ],
              ),
              const SizedBox(height: 19),
              Text(
                'Saved Conferences',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[400],
                ),
              ),
              const SizedBox(height: 26),
              _buildSearchBar(),
              const SizedBox(height: 16),
              _buildAddNewButton(),
              const SizedBox(height: 16),
              Expanded(
                child: _filteredConferences.isEmpty
                    ? _buildEmptyState()
                    : _buildConferenceList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircularButton(Widget icon, Function onPressed) {
    return GestureDetector(
      onTap: () => onPressed(),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
        ),
        child: icon,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          hintText: 'Search by Conferences Name',
          hintStyle: TextStyle(
            color: Colors.grey.withOpacity(0.6),
          ),
          border: InputBorder.none,
          icon: Icon(Icons.search, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildAddNewButton() {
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
          backgroundColor: Colors.blue[400],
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

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No saved conferences found!',
        style: TextStyle(fontSize: 16, color: Colors.grey),
      ),
    );
  }

  Widget _buildConferenceList() {
    return ListView.builder(
      itemCount: _filteredConferences.length,
      itemBuilder: (context, index) {
        final conference = _filteredConferences[index];
        return Row(
          children: [
            Container(
              width: MediaQuery.of(context).size.width * 0.7,
              height: 55,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Color(0xFFF6F6F6),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: ListTile(
                title: Text(
                  conference['name'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AllCards(
                        processedImages: conference['images'],
                        eventName: conference['name'],
                        frontLabels: conference['frontLabels'],
                        backLabels: conference['backLabels'],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'all_card.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  static List<Map<String, dynamic>> conferences = [];
  List<Map<String, dynamic>> _filteredConferences = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (!widget.isViewOnly && widget.eventName.isNotEmpty) {
      // Find index of existing conference with same name
      int existingIndex =
          conferences.indexWhere((conf) => conf['name'] == widget.eventName);

      if (existingIndex != -1) {
        // Cast the existing images to the correct type
        List<Map<String, dynamic>> existingImages =
            List<Map<String, dynamic>>.from(
                conferences[existingIndex]['images']);

        // Update existing conference data
        conferences[existingIndex] = {
          'name': widget.eventName,
          'date': widget.eventDate,
          'images': [
            ...existingImages, // Now properly typed
            ...widget.processedImages,
          ],
          'frontLabels': {
            ...conferences[existingIndex]['frontLabels'],
            ...widget.frontLabels,
          },
          'backLabels': {
            ...conferences[existingIndex]['backLabels'],
            ...widget.backLabels,
          },
        };
      } else {
        // Add new conference if it doesn't exist
        conferences.add({
          'name': widget.eventName,
          'date': widget.eventDate,
          'images': widget.processedImages,
          'frontLabels': widget.frontLabels,
          'backLabels': widget.backLabels,
        });
      }
    }
    _filteredConferences = List.from(conferences);
    searchController.addListener(_filterConferences);
  }

  void _filterConferences() {
    final query = searchController.text.toLowerCase();
    setState(() {
      _filteredConferences = conferences.where((conference) {
        final name = conference['name'].toLowerCase();
        return name.contains(query); // Check if the name contains the query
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
                      'assets/home/backbutton.svg', // Path to your SVG asset
                      width: 37, // Adjust width as needed
                      height: 37, // Adjust height as needed
                    ),
                    () => Navigator.pop(context),
                  ),
                  _buildCircularButton(
                    SvgPicture.asset(
                      'assets/home/reload.svg', // Path to your refresh SVG asset
                      width: 37, // Adjust width as needed
                      height: 37, // Adjust height as needed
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
          // Adjust the color as needed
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
            color:
                Colors.grey.withOpacity(0.6), // Reduced opacity for hint text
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
        onPressed: () {},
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
              height: 55, // Adjust width here (80% of screen width)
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
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

class NewMovieScreen extends StatefulWidget {
  const NewMovieScreen({super.key});

  @override
  State<NewMovieScreen> createState() => _NewMovieScreenState();
}

class _NewMovieScreenState extends State<NewMovieScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController newLibraryController = TextEditingController();

  String? selectedLibrary;
  double rating = 3.0; // default rating
  File? _posterFile;

  Future<void> _pickPoster() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _posterFile = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var libraryBox = Hive.box('libraries');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Movie"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Poster Picker
            GestureDetector(
              onTap: _pickPoster,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[300],
                  image: _posterFile != null
                      ? DecorationImage(
                    image: FileImage(_posterFile!),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
                child: _posterFile == null
                    ? const Center(
                  child: Icon(Icons.add_a_photo,
                      size: 50, color: Colors.black54),
                )
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Movie Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Rating (Slider)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Rating",
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Slider(
                  value: rating,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: "$rating Stars",
                  onChanged: (val) {
                    setState(() {
                      rating = val;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Dropdown for existing libraries
            ValueListenableBuilder(
              valueListenable: libraryBox.listenable(),
              builder: (context, box, _) {
                final libraries = box.keys.cast<String>().toList();

                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: "Choose Library",
                    border: OutlineInputBorder(),
                  ),
                  value: selectedLibrary,
                  items: libraries.map((lib) {
                    return DropdownMenuItem<String>(
                      value: lib,
                      child: Text(lib),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedLibrary = value;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 16),

            // Create new library field
            TextField(
              controller: newLibraryController,
              decoration: const InputDecoration(
                labelText: "Or Create New Library",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                var movieBox = Hive.box('movies');
                var libraryBox = Hive.box('libraries');

                String libraryName =
                    selectedLibrary ?? newLibraryController.text.trim();

                if (libraryName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Please select or create a library")),
                  );
                  return;
                }

                // Save movie
                movieBox.add({
                  'title': titleController.text,
                  'description': descController.text,
                  'library': libraryName,
                  'rating': rating,
                  'poster': _posterFile?.path, // save local image path
                });

                // Ensure library exists
                if (!libraryBox.containsKey(libraryName)) {
                  libraryBox.put(libraryName, []);
                }

                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                "Save Movie",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}

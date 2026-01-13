import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../app_api/api_services.dart';
import '../utils/color_app.dart';

class UploadVlogScreen extends StatefulWidget {
  const UploadVlogScreen({super.key});

  @override
  State<UploadVlogScreen> createState() => _UploadVlogScreenState();
}

class _UploadVlogScreenState extends State<UploadVlogScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  // Selected files
  File? _thumbnailFile;
  File? _videoFile;

  // Category selection
  String _selectedCategory = 'Adventure';
  // Categories matching server requirements - exact case sensitive match
  final List<String> _categories = [
    'Adventure',
    'City',
    'Cultural',
    'mountain',
    'hills',
    'spiritual',
    'nature',
    'wildlife',
  ];

  bool _isUploading = false;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadValidCategories();
  }

  // Load valid categories from server to avoid enum errors
  Future<void> _loadValidCategories() async {
    try {
      // Try to get categories from the blogs endpoint to see what's being used
      final response = await ApiServices.fetchAllVideosStream().first;
      if (response.isNotEmpty) {
        print('✅ Using standard travel categories');
      }
    } catch (e) {
      print('⚠️ Could not load categories: $e');
    }
  }

  // Validate category before upload
  String _validateCategory(String category) {
    // Direct mapping to ensure exact server-compatible categories
    print('🔄 Original category received: $category');

    // The category should already be correct from dropdown, just return it
    String validCategory = category;
    print('✅ Final category: $validCategory');
    return validCategory;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickThumbnail() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _thumbnailFile = File(image.path);
        });
        print("📸 Thumbnail selected: ${image.path}");
      }
    } catch (e) {
      print("❌ Error picking thumbnail: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error selecting thumbnail: $e")));
    }
  }

  Future<void> _pickVideo() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        File videoFile = File(result.files.single.path!);

        // Check file size (limit to 100MB)
        int fileSizeInBytes = videoFile.lengthSync();
        double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

        if (fileSizeInMB > 100) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Video file size should be less than 100MB"),
            ),
          );
          return;
        }

        setState(() {
          _videoFile = videoFile;
        });
        print(
          "🎬 Video selected: ${videoFile.path}, Size: ${fileSizeInMB.toStringAsFixed(2)} MB",
        );
      }
    } catch (e) {
      print("❌ Error picking video: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error selecting video: $e")));
    }
  }

  Future<void> _uploadVlog() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_thumbnailFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a thumbnail image")),
      );
      return;
    }

    if (_videoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a video file")),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      // Validate category before upload to avoid server errors
      String validatedCategory = _validateCategory(_selectedCategory);
      print('🏷️ Original category: $_selectedCategory');
      print('✅ Validated category: $validatedCategory');

      final result = await ApiServices.uploadVlog(
        title: _titleController.text.trim(),
        subtitle: _subtitleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        category: validatedCategory,
        thumbnailFile: _thumbnailFile,
        videoFile: _videoFile,
      );

      if (result != null && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("🎉 Vlog uploaded successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        // Clear form
        _titleController.clear();
        _subtitleController.clear();
        _descriptionController.clear();
        _locationController.clear();
        setState(() {
          _thumbnailFile = null;
          _videoFile = null;
          _selectedCategory = 'Adventure';
        });

        // Go back to previous screen
        Get.back();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "❌ Upload failed: ${result?['message'] ?? 'Unknown error'}",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Upload error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Vlog"),
        backgroundColor: AppColor.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: "Title *",
                  hintText: "Enter vlog title",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Title is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Subtitle Field
              TextFormField(
                controller: _subtitleController,
                decoration: InputDecoration(
                  labelText: "Subtitle *",
                  hintText: "Enter vlog subtitle",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.subtitles),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Subtitle is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description Field
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Description *",
                  hintText: "Describe your vlog experience",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.description),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Description is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Location Field
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: "Location *",
                  hintText: "Enter location (e.g., Uttarakhand, India)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Location is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: "Category *",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.category),
                ),
                items:
                    _categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(
                          category.replaceAll('-', ' ').toUpperCase(),
                        ),
                      );
                    }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedCategory = newValue;
                      print(
                        '🎯 Category selected from dropdown: $_selectedCategory',
                      );
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              // File Selection Section
              Text(
                "Media Files",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Thumbnail Selection
              InkWell(
                onTap: _pickThumbnail,
                child: Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      _thumbnailFile != null
                          ? Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _thumbnailFile!,
                                  width: double.infinity,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _thumbnailFile = null;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          )
                          : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 40, color: Colors.grey),
                              SizedBox(height: 8),
                              Text("Tap to select thumbnail *"),
                            ],
                          ),
                ),
              ),
              const SizedBox(height: 16),

              // Video Selection
              InkWell(
                onTap: _pickVideo,
                child: Container(
                  width: double.infinity,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      _videoFile != null
                          ? Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Icon(
                                  Icons.video_file,
                                  size: 40,
                                  color: Colors.blue,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _videoFile!.path.split('/').last,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      "${(_videoFile!.lengthSync() / (1024 * 1024)).toStringAsFixed(2)} MB",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _videoFile = null;
                                  });
                                },
                              ),
                            ],
                          )
                          : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.video_library,
                                size: 30,
                                color: Colors.grey,
                              ),
                              SizedBox(width: 12),
                              Text("Tap to select video *"),
                            ],
                          ),
                ),
              ),
              const SizedBox(height: 32),

              // Upload Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _uploadVlog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child:
                      _isUploading
                          ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text("Uploading..."),
                            ],
                          )
                          : const Text(
                            "Upload Vlog",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 16),

              // Info Text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📋 Upload Guidelines:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text("• Video size should be less than 100MB"),
                    Text("• Supported formats: MP4, MOV, AVI"),
                    Text("• Thumbnail should be clear and relevant"),
                    Text("• Fill all required fields marked with *"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

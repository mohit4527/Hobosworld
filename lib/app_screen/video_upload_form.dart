import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/utils/color_app.dart';
import 'package:image_picker/image_picker.dart';
import '../app_model/popular_category_model.dart';
import '../app_model/video_upload_model.dart';
import '../utils/sharedPrefManager.dart';

class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({super.key});

  @override
  _VideoUploadScreenState createState() => _VideoUploadScreenState();
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  File? _videoFile;
  File? _thumbnailFile;
  String? userid;
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _thumnailhide = true;
  bool _videohide = true;
  late Future<List<PopularCategoryModel>?> _popularFuture;
  String? selectedCategory = 'Select Category';
  List<PopularCategoryModel> _categoryList = [];

  @override
  void initState() {
    super.initState();
    _popularFuture = ApiServices.fetchPopularList();
    _fetchUserId();
  }

  // Get responsive values based on screen width
  bool _isTablet(double width) => width > 700;
  
  double _getContainerHeight(double width) {
    return _isTablet(width) ? 200 : 150;
  }

  double _getIconSize(double width) {
    return _isTablet(width) ? 70 : 50;
  }

  double _getFontSize(double width, double baseSize) {
    return _isTablet(width) ? baseSize * 1.2 : baseSize;
  }

  EdgeInsets _getScreenPadding(double width) {
    if (_isTablet(width)) {
      return EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0);
    }
    return EdgeInsets.all(16.0);
  }

  double _getFieldSpacing(double width) {
    return _isTablet(width) ? 20.0 : 10.0;
  }

  Future<void> _fetchUserId() async {
    try {
      String? fetchedUserId = await SharedPrefManager.instance.admin_id;
      print("OtherPage fetched userId: $fetchedUserId");
      if (mounted) {
        setState(() {
          userid = fetchedUserId;
        });
      }
    } catch (e) {
      print("Error fetching user ID: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch user ID: ${e.toString()}")),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    print("📹 _pickVideo called");
    try {
      print("📹 Attempting to pick video...");
      final XFile? pickedFile = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 10),
      );
      print("📹 Picker returned: ${pickedFile?.path ?? 'null'}");
      if (pickedFile != null) {
        print("📹 Video selected: ${pickedFile.path}");
        setState(() {
          _videoFile = File(pickedFile.path);
          _videohide = false;
        });
        print("✅ Video file set successfully");
      } else {
        print("⚠️ No video selected (user cancelled)");
      }
    } catch (e, stackTrace) {
      print("❌ Error picking video: $e");
      print("Stack trace: $stackTrace");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to pick video: ${e.toString()}"),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _pickThumbnail() async {
    print("🖼️ _pickThumbnail called");
    try {
      print("🖼️ Attempting to pick image...");
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      print("🖼️ Picker returned: ${pickedFile?.path ?? 'null'}");
      if (pickedFile != null) {
        print("🖼️ Image selected: ${pickedFile.path}");
        setState(() {
          _thumbnailFile = File(pickedFile.path);
          _thumnailhide = false;
        });
        print("✅ Thumbnail file set successfully");
      } else {
        print("⚠️ No image selected (user cancelled)");
      }
    } catch (e, stackTrace) {
      print("❌ Error picking thumbnail: $e");
      print("Stack trace: $stackTrace");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to pick thumbnail: ${e.toString()}"),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _submit() async {
  print("\n================= 🚀 SUBMIT CALLED =================\n");

  if (_isUploading) {
    print("⚠️ Upload already in progress");
    return;
  }

  print("🔍 USER ID: $userid");
  print("🎬 VIDEO FILE: ${_videoFile?.path}");
  print("🖼️ THUMBNAIL FILE: ${_thumbnailFile?.path}");
  print("📝 TITLE: '${_titleController.text.trim()}'");
  print("📝 SUBTITLE: '${_subtitleController.text.trim()}'");
  print("📍 LOCATION: '${_locationController.text.trim()}'");
  print("📄 DESCRIPTION: '${_descriptionController.text.trim()}'");
  print("📂 SELECTED CATEGORY: $selectedCategory");

  String? selectedId = getSelectedCategoryId();
  print("📂 CATEGORY ID FETCHED FROM LIST: $selectedId");

  print("\n----------------------------------------------------\n");

  if (userid == null || userid!.isEmpty) {
    print("❌ User ID not available");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("User ID not loaded. Please try again.")),
    );
    return;
  }

  if (_videoFile == null) {
    print("❌ No video selected.");
    setState(() { _videohide = true; });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please select a video")),
    );
    return;
  }

  if (_thumbnailFile == null) {
    print("❌ No thumbnail selected.");
    setState(() { _thumnailhide = true; });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please select a thumbnail")),
    );
    return;
  }

  if (_titleController.text.trim().isEmpty) {
    print("❌ Title empty.");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please enter a title")),
    );
    return;
  }

  if (_titleController.text.trim().length < 10) {
    print("❌ Title must be 10 characters.");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Title must be at least 10 characters long")),
    );
    return;
  }

  if (selectedId == null) {
    print("❌ Category ID is NULL. Category not selected.");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please select a category")),
    );
    return;
  }

  setState(() => _isUploading = true);

  print("\n================= 🚀 STARTING UPLOAD =================");

  print("📦 Sending Data Payload:");
  print("➡️ user_id: $userid");
  print("➡️ title: ${_titleController.text.trim()}");
  print("➡️ subtitle: ${_subtitleController.text.trim()}");
  print("➡️ location: ${_locationController.text.trim()}");
  print("➡️ category_id: $selectedId");
  print("➡️ description: ${_descriptionController.text.trim()}");
  print("➡️ video path: ${_videoFile!.path}");
  print("➡️ thumbnail path: ${_thumbnailFile!.path}");
  print("========================================================\n");

  try {
    VideoData? videoModel = await ApiServices.uploadVideo(
      _videoFile!,
      _thumbnailFile!,
      userid!,
      _titleController.text.trim(),
      _subtitleController.text.trim(),
      _locationController.text.trim(),
      selectedId,
      _descriptionController.text.trim(),
    );

    print("🎉 SERVER RESPONSE OBJECT: $videoModel");

    if (videoModel != null) {
      print("✅ Upload SUCCESS!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Video uploaded successfully"), backgroundColor: Colors.green),
      );

      setState(() {
        _videoFile = null;
        _thumbnailFile = null;
        _videohide = true;
        _thumnailhide = true;
        _titleController.clear();
        _subtitleController.clear();
        _locationController.clear();
        _descriptionController.clear();
        selectedCategory = 'Select Category';
      });
    } else {
      print("⚠️ Upload failed — model NULL");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: No response from server")),
      );
    }
  } catch (e, stack) {
    print("\n❌ EXCEPTION DURING UPLOAD:");
    print("ERROR: $e");
    print("STACK TRACE:\n$stack\n");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Upload Error: $e"), backgroundColor: Colors.red),
    );
  } finally {
    print("📌 Upload finished");
    setState(() => _isUploading = false);
  }
}

  String? getSelectedCategoryId() {
  if (selectedCategory == null || selectedCategory == 'Select Category') {
    return null;
  }
  try {
    final matched = _categoryList.firstWhere(
      (cat) => cat.title == selectedCategory,
      orElse: () => PopularCategoryModel(id: 0, title: '', image: '', category: ''),
    );
    return matched.id != 0 ? matched.id.toString() : null;  // Convert int to String
  } catch (e) {
    print("Error getting category ID: $e");
    return null;
  }
}

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = _isTablet(screenWidth);
    final containerHeight = _getContainerHeight(screenWidth);
    final iconSize = _getIconSize(screenWidth);
    final screenPadding = _getScreenPadding(screenWidth);
    final fieldSpacing = _getFieldSpacing(screenWidth);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Upload Vlog",
          style: TextStyle(
            color: Colors.white,
            fontSize: _getFontSize(screenWidth, 20),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColor.buttonBlue,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: screenPadding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 800 : double.infinity,
            ),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Video Picker
                  GestureDetector(
                    onTap: _isUploading ? null : _pickVideo,
                    child: Container(
                      height: containerHeight,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _isUploading ? Colors.grey[400] : Colors.grey[300],
                        borderRadius: BorderRadius.circular(isTablet ? 16 : 10),
                        border: Border.all(
                          color: _videohide ? Colors.red : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: _videoFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.video_library,
                                    size: iconSize,
                                    color: Colors.black54,
                                  ),
                                  SizedBox(height: isTablet ? 12 : 8),
                                  Text(
                                    "Tap to select video",
                                    style: TextStyle(
                                      fontSize: _getFontSize(screenWidth, 14),
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: iconSize * 0.8,
                                    color: Colors.green,
                                  ),
                                  SizedBox(height: isTablet ? 12 : 8),
                                  Text(
                                    "Video Selected",
                                    style: TextStyle(
                                      fontSize: _getFontSize(screenWidth, 16),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  if (_videohide)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        "Please select video",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: _getFontSize(screenWidth, 14),
                        ),
                      ),
                    ),
                  SizedBox(height: fieldSpacing),

                  // Thumbnail Picker
                  GestureDetector(
                    onTap: _isUploading ? null : _pickThumbnail,
                    child: Container(
                      height: containerHeight,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _isUploading ? Colors.grey[400] : Colors.grey[300],
                        borderRadius: BorderRadius.circular(isTablet ? 16 : 10),
                        border: Border.all(
                          color: _thumnailhide ? Colors.red : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: _thumbnailFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image,
                                    size: iconSize,
                                    color: Colors.black54,
                                  ),
                                  SizedBox(height: isTablet ? 12 : 8),
                                  Text(
                                    "Tap to select thumbnail",
                                    style: TextStyle(
                                      fontSize: _getFontSize(screenWidth, 14),
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: iconSize * 0.8,
                                    color: Colors.green,
                                  ),
                                  SizedBox(height: isTablet ? 12 : 8),
                                  Text(
                                    "Thumbnail Selected",
                                    style: TextStyle(
                                      fontSize: _getFontSize(screenWidth, 16),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  if (_thumnailhide)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        "Please select thumbnail",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: _getFontSize(screenWidth, 14),
                        ),
                      ),
                    ),
                  SizedBox(height: fieldSpacing),

                  // Title TextField
                  TextField(
                    controller: _titleController,
                    enabled: !_isUploading,
                    style: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                    decoration: InputDecoration(
                      labelText: "Title",
                      labelStyle: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                      hintText: "Minimum 10 characters",
                      hintStyle: TextStyle(fontSize: _getFontSize(screenWidth, 14)),
                      counterText: "",
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16 : 12,
                        vertical: isTablet ? 16 : 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      ),
                    ),
                    maxLength: 100,
                  ),
                  SizedBox(height: fieldSpacing),

                  // Subtitle TextField
                  TextField(
                    controller: _subtitleController,
                    enabled: !_isUploading,
                    style: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                    decoration: InputDecoration(
                      labelText: "Subtitle",
                      labelStyle: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16 : 12,
                        vertical: isTablet ? 16 : 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      ),
                    ),
                  ),
                  SizedBox(height: fieldSpacing),

                  // Location TextField
                  TextField(
                    controller: _locationController,
                    enabled: !_isUploading,
                    style: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                    decoration: InputDecoration(
                      labelText: "Location",
                      labelStyle: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16 : 12,
                        vertical: isTablet ? 16 : 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      ),
                    ),
                  ),
                  SizedBox(height: fieldSpacing),

                  // Category Dropdown
                  FutureBuilder<List<PopularCategoryModel>?>(
                    future: _popularFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Container(
                          height: isTablet ? 60 : 50,
                          alignment: Alignment.center,
                          child: CircularProgressIndicator(strokeWidth: isTablet ? 3 : 2),
                        );
                      } else if (snapshot.hasError) {
                        return Container(
                          padding: EdgeInsets.all(isTablet ? 16 : 12),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                          ),
                          child: Text(
                            'Error: ${snapshot.error}',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: _getFontSize(screenWidth, 14),
                            ),
                          ),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Container(
                          padding: EdgeInsets.all(isTablet ? 16 : 12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                          ),
                          child: Text(
                            'No categories found',
                            style: TextStyle(fontSize: _getFontSize(screenWidth, 14)),
                          ),
                        );
                      } else {
                        _categoryList = snapshot.data!;
                        List<String> categories = _categoryList.map((item) => item.title).toList();
                        categories.insert(0, 'Select Category');
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 16 : 12,
                            vertical: isTablet ? 4 : 0,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                          ),
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCategory,
                            isExpanded: true,
                            style: TextStyle(
                              fontSize: _getFontSize(screenWidth, 16),
                              color: Colors.black87,
                            ),
                            items: categories.map((String category) {
                              return DropdownMenuItem<String>(
                                value: category,
                                child: Text(category),
                              );
                            }).toList(),
                            onChanged: _isUploading
                                ? null
                                : (String? newValue) {
                                    setState(() {
                                      selectedCategory = newValue!;
                                      getSelectedCategoryId();
                                    });
                                  },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 0,
                                vertical: isTablet ? 12 : 8,
                              ),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  SizedBox(height: fieldSpacing),

                  // Description TextField
                  TextField(
                    controller: _descriptionController,
                    enabled: !_isUploading,
                    maxLines: isTablet ? 6 : 4,
                    style: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                    decoration: InputDecoration(
                      labelText: "Description",
                      labelStyle: TextStyle(fontSize: _getFontSize(screenWidth, 16)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      ),
                      contentPadding: EdgeInsets.all(isTablet ? 16 : 12),
                    ),
                  ),
                  SizedBox(height: fieldSpacing * 2),

                  // Submit Button
                  GestureDetector(
                    onTap: _isUploading ? null : _submit,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 18 : 15,
                      ),
                      decoration: BoxDecoration(
                        color: _isUploading ? Colors.grey : AppColor.buttonBlue,
                        borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
                        boxShadow: _isUploading
                            ? null
                            : [
                                BoxShadow(
                                  color: AppColor.buttonBlue.withOpacity(0.3),
                                  blurRadius: isTablet ? 12 : 8,
                                  offset: Offset(0, isTablet ? 6 : 4),
                                ),
                              ],
                      ),
                      child: Center(
                        child: _isUploading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: isTablet ? 24 : 20,
                                    height: isTablet ? 24 : 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: isTablet ? 3 : 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  SizedBox(width: isTablet ? 16 : 10),
                                  Text(
                                    "Uploading...",
                                    style: TextStyle(
                                      fontSize: _getFontSize(screenWidth, 18),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                "Submit",
                                style: TextStyle(
                                  fontSize: _getFontSize(screenWidth, 18),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: fieldSpacing),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
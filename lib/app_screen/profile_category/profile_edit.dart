import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/utils/sharedPrefManager.dart';
import 'package:image_picker/image_picker.dart';
import '../../app_model/user_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  File? _imageFile;
  String? existingImageUrl;
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  String? userId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();
    _loadUserData();
  }

  // Get responsive dimensions
  double _getAvatarRadius(double width) {
    if (width > 1200) return 80;
    if (width > 800) return 70;
    if (width > 600) return 65;
    return 60;
  }

  double _getFontSize(
    double width, {
    bool isTitle = false,
    bool isSmall = false,
  }) {
    if (isSmall) {
      if (width > 1200) return 14;
      if (width > 800) return 13;
      return 12;
    }
    if (isTitle) {
      if (width > 1200) return 22;
      if (width > 800) return 20;
      return 18;
    }
    if (width > 1200) return 18;
    if (width > 800) return 17;
    return 16;
  }

  double _getHorizontalPadding(double width) {
    if (width > 1200) return width * 0.25; // 25% padding on large screens
    if (width > 800) return width * 0.15; // 15% padding on tablets
    if (width > 600) return 32;
    return 16;
  }

  double _getVerticalPadding(double width) {
    if (width > 800) return 24;
    return 16;
  }

  double _getSpacing(double width) {
    if (width > 800) return 32;
    if (width > 600) return 24;
    return 16;
  }

  Future<void> pickImageFromGallery() async {
    final picker = ImagePicker();
    print("🔍 Pehle wali image: $_imageFile");
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      File selectedImage = File(pickedFile.path);
      print("📥 Nayi image mili: ${selectedImage.path}");

      setState(() {
        _imageFile = selectedImage;
      });

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator()),
      );

      // ✅ Get user_id from SharedPreferences
      String? userId = await SharedPrefManager.instance.admin_id;
      print("🆔 User ID from SharedPreferences: $userId");

      if (userId != null) {
        // ✅ Call API to update profile image
        UserModel? updatedUser = await ApiServices.updateProfileImage(
          userId,
          selectedImage,
        );

        // Close loading dialog
        Navigator.pop(context);

        if (updatedUser != null) {
          // ✅ Save updated user data to SharedPreferences
          await SharedPrefManager.instance.saveData(updatedUser);
          print("✅ Profile image updated and saved successfully!");
          print("🖼️ Nayi profile image server par update ho gayi.");

          setState(() {
            existingImageUrl = updatedUser.image;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Profile image updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          print("❌ Failed to update profile image");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update profile image'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        // Close loading dialog
        Navigator.pop(context);
        print("❌ User ID is null");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User not logged in. Please login again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      print("❌ No image selected");
    }
  }

  Future<void> _loadUserData() async {
    setState(() {
      isLoading = true;
    });

    final user = await SharedPrefManager.instance.getUser();
    if (user != null) {
      setState(() {
        nameController.text = user.name ?? '';
        emailController.text = user.email ?? '';
        phoneController.text = user.phone ?? '';
        existingImageUrl = user.image;
        print(
          "Name ${user.name}, Email ${user.email}, Phone ${user.phone}, Image ${user.image}",
        );
        userId = user.id;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void updateProfile(BuildContext context) async {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User ID not found! Please try again.')),
      );
      return;
    }

    // Validation
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Name cannot be empty!')));
      return;
    }

    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Email cannot be empty!')));
      return;
    }

    if (phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Phone cannot be empty!')));
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    // Before update
    final currentUser = await SharedPrefManager.instance.getUser();
    print("Before Update: ${currentUser?.toJson()}");

    try {
      final result = await ApiServices.updateUserProfile(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
      );

      // Close loading
      Navigator.pop(context);

      if (result != null && result['success'] == true) {
        // Update the user data in SharedPreferences
        final userData = result['user'];
        if (userData != null) {
          final updatedUser = UserModel.fromJson(userData);
          await SharedPrefManager.instance.saveData(updatedUser);
          print("After Update: ${updatedUser.toJson()}");
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Go back to profile screen - it will refresh automatically
        Navigator.pop(context);
      } else {
        String errorMessage = 'Update failed!';
        if (result != null && result['message'] != null) {
          errorMessage = result['message'];
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      // Close loading
      Navigator.pop(context);

      String errorMessage = 'Update failed!';
      if (e.toString().contains('timeout') ||
          e.toString().contains('Timeout')) {
        errorMessage =
            'Connection timeout! Please check your internet and try again.';
      } else if (e.toString().contains('Connection')) {
        errorMessage =
            'Connection error! Please check your internet connection.';
      } else if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized')) {
        errorMessage = 'Session expired! Please login again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = _getHorizontalPadding(screenWidth);
    final verticalPadding = _getVerticalPadding(screenWidth);
    final spacing = _getSpacing(screenWidth);
    final avatarRadius = _getAvatarRadius(screenWidth);
    final titleFontSize = _getFontSize(screenWidth, isTitle: true);
    final normalFontSize = _getFontSize(screenWidth);
    final smallFontSize = _getFontSize(screenWidth, isSmall: true);

    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            "Edit Profile",
            style: TextStyle(fontSize: titleFontSize),
          ),
          centerTitle: true,
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            "Edit Profile",
            style: TextStyle(fontSize: titleFontSize),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: screenWidth > 800 ? 80 : 60,
                  color: Colors.red,
                ),
                SizedBox(height: spacing),
                Text(
                  'Failed to load user data',
                  style: TextStyle(fontSize: normalFontSize),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing),
                ElevatedButton(
                  onPressed: () {
                    _loadUserData();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing * 1.5,
                      vertical: spacing * 0.75,
                    ),
                  ),
                  child: Text(
                    'Retry',
                    style: TextStyle(fontSize: normalFontSize),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Profile", style: TextStyle(fontSize: titleFontSize)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.check, size: normalFontSize + 8),
            onPressed: () {
              Get.back();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: screenWidth > 1200 ? 800 : double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: spacing * 0.5),

                    // Profile Image with Camera Icon
                    Center(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: pickImageFromGallery,
                            child: Hero(
                              tag: 'profile_image',
                              child: CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: Colors.grey[300],
                                backgroundImage:
                                    _imageFile != null
                                        ? FileImage(_imageFile!)
                                            as ImageProvider
                                        : (existingImageUrl != null &&
                                            existingImageUrl!.isNotEmpty)
                                        ? NetworkImage(existingImageUrl!)
                                        : NetworkImage(
                                              'https://tse4.mm.bing.net/th?id=OIP.cEie_pmgXcu1Blpul3mrfgHaFj&pid=Api&P=0&h=180',
                                            )
                                            as ImageProvider,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: pickImageFromGallery,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blue,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: avatarRadius * 0.3,
                                  backgroundColor: Colors.blue,
                                  child: Icon(
                                    Icons.camera_alt,
                                    size: avatarRadius * 0.3,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: spacing * 0.625),

                    Center(
                      child: Text(
                        'Tap to change profile picture',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: smallFontSize,
                        ),
                      ),
                    ),

                    SizedBox(height: spacing * 1.5),

                    // Input Fields
                    buildTextField(
                      "Name",
                      nameController,
                      screenWidth,
                      normalFontSize,
                    ),

                    SizedBox(height: spacing * 0.75),

                    buildTextField(
                      "Email",
                      emailController,
                      screenWidth,
                      normalFontSize,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    SizedBox(height: spacing * 0.75),

                    buildTextField(
                      "Phone",
                      phoneController,
                      screenWidth,
                      normalFontSize,
                      keyboardType: TextInputType.phone,
                    ),

                    SizedBox(height: spacing * 1.875),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          updateProfile(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          padding: EdgeInsets.symmetric(
                            vertical: spacing * 0.9375,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          'Save Changes',
                          style: TextStyle(
                            fontSize: normalFontSize,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: spacing),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(
    String label,
    TextEditingController controller,
    double screenWidth,
    double fontSize, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: fontSize),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: fontSize),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blueGrey, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: screenWidth > 800 ? 20 : 16,
          vertical: screenWidth > 800 ? 18 : 14,
        ),
      ),
    );
  }
}

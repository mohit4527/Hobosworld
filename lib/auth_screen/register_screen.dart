import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../utils/color_app.dart';
import 'login_screen.dart';

class register_screen extends StatefulWidget {
  const register_screen({super.key});

  @override
  State<register_screen> createState() => _register_screenState();
}

class _register_screenState extends State<register_screen> {
  final _formkey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool isLoading = false;
  bool _acceptedPrivacyPolicy = false;
  File? _selectedImage;

  final Uri _privacyPolicyUrl = Uri.parse(
    'https://doc-hosting.flycricket.io/hobosworld-privacy-policy/6811e936-5668-4555-a53a-d7e2a8028a65/privacy',
  );
  final Uri _termsOfUseUrl = Uri.parse(
    'https://doc-hosting.flycricket.io/hobosworld-terms-of-use/29768d02-1814-4afe-a8a2-57da3b22d444/terms',
  );

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Image picker method
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Function to open URLs
  Future<void> _launchUrl(Uri url) async {
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open link'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening link: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _registration() async {
    // Validate form first
    if (!_formkey.currentState!.validate()) {
      return;
    }

    // Check if privacy policy is accepted
    if (!_acceptedPrivacyPolicy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please accept the Terms & Privacy Policy to continue"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String phone = _numberController.text.trim();
    String password = _passwordController.text.trim();

    // Show loading
    setState(() {
      isLoading = true;
    });

    print("Sending Data: name=$name, email=$email, phone=$phone");

    try {
      final result = await ApiServices.registerUser(
        name: name,
        email: email,
        password: password,
        phoneNumber: phone.isNotEmpty ? phone : '',
        imageFile: _selectedImage,
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      if (result != null && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Registered successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        // Registration successful - navigate to login screen
        print("✅ Registration successful - navigating to login screen");

        // Navigate to login screen with user credentials pre-filled
        Get.off(
          () => LoginScreen(
            preFilledEmail: _emailController.text.trim(),
            preFilledPassword: _passwordController.text.trim(),
          ),
        );

        // Show success message on login screen
        Future.delayed(Duration(milliseconds: 500), () {
          Get.snackbar(
            "Registration Successful! 🎉",
            "Account created successfully. Please login to continue.",
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
            icon: Icon(Icons.check_circle, color: Colors.white),
            margin: EdgeInsets.all(16),
          );
        });
      } else {
        final message = result?['message'] ?? "Registration failed!";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final horizontalPadding = isTablet ? screenSize.width * 0.15 : 24.0;
    final logoSize = isTablet ? 150.0 : 120.0;
    final titleFontSize = isTablet ? 34.0 : 28.0;
    final headingFontSize = isTablet ? 28.0 : 24.0;
    final subtitleFontSize = isTablet ? 16.0 : 14.0;
    final textFieldFontSize = isTablet ? 18.0 : 16.0;
    final buttonHeight = isTablet ? 64.0 : 56.0;
    final buttonTextSize = isTablet ? 20.0 : 18.0;
    final maxContentWidth = isTablet ? 600.0 : double.infinity;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Form(
                  key: _formkey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: isTablet ? 60 : 50),
                      // Logo
                      Container(
                        height: logoSize,
                        width: logoSize,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.grey[100],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(
                            'https://tse4.mm.bing.net/th?id=OIP._vX2p7q291nKkcAklT1SywHaE7&pid=Api&P=0&h=180',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.image,
                                size: 60,
                                color: Colors.grey,
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 25 : 20),
                      // App Name
                      Text(
                        "HOBOSWORLD",
                        style: TextStyle(
                          color: AppColor.darkBlue,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: isTablet ? 30 : 25),

                      // Profile Image Picker
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: isTablet ? 120 : 100,
                          height: isTablet ? 120 : 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[100],
                            border: Border.all(
                              color: AppColor.darkBlue.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child:
                              _selectedImage != null
                                  ? ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: Image.file(
                                      _selectedImage!,
                                      fit: BoxFit.cover,
                                      width: isTablet ? 120 : 100,
                                      height: isTablet ? 120 : 100,
                                    ),
                                  )
                                  : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.add_a_photo,
                                        size: isTablet ? 32 : 28,
                                        color: AppColor.darkBlue,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "Add Photo",
                                        style: TextStyle(
                                          color: AppColor.darkBlue,
                                          fontSize: isTablet ? 14 : 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 30 : 25),
                      // Heading
                      Text(
                        "Create an Account",
                        style: TextStyle(
                          color: AppColor.darkBlue,
                          fontSize: headingFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: isTablet ? 12 : 8),
                      // Subtitle
                      Text(
                        "Please fill this detail to create an account",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: subtitleFontSize,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: isTablet ? 40 : 30),
                      // Name Field
                      TextFormField(
                        keyboardType: TextInputType.name,
                        controller: _nameController,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: textFieldFontSize,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.person,
                            color: AppColor.darkBlue,
                            size: isTablet ? 28 : 24,
                          ),
                          hintText: "Enter your name",
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: textFieldFontSize,
                          ),
                          filled: true,
                          fillColor: const Color(0xffE8F5E9),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 22 : 18,
                          ),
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
                            borderSide: const BorderSide(
                              color: AppColor.darkBlue,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1,
                            ),
                          ),
                          errorStyle: TextStyle(fontSize: isTablet ? 14 : 12),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Name is required';
                          }
                          if (value.length < 3) {
                            return 'Name must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: isTablet ? 20 : 16),
                      // Email Field
                      TextFormField(
                        keyboardType: TextInputType.emailAddress,
                        controller: _emailController,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: textFieldFontSize,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.email,
                            color: AppColor.darkBlue,
                            size: isTablet ? 28 : 24,
                          ),
                          hintText: "Enter your email",
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: textFieldFontSize,
                          ),
                          filled: true,
                          fillColor: const Color(0xffE8F5E9),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 22 : 18,
                          ),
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
                            borderSide: const BorderSide(
                              color: AppColor.darkBlue,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1,
                            ),
                          ),
                          errorStyle: TextStyle(fontSize: isTablet ? 14 : 12),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email is required';
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(value)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: isTablet ? 20 : 16),
                      // Password Field
                      TextFormField(
                        keyboardType: TextInputType.visiblePassword,
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: textFieldFontSize,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.lock,
                            color: AppColor.darkBlue,
                            size: isTablet ? 28 : 24,
                          ),
                          hintText: "Enter your password",
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: textFieldFontSize,
                          ),
                          filled: true,
                          fillColor: const Color(0xffE8F5E9),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 22 : 18,
                          ),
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
                            borderSide: const BorderSide(
                              color: AppColor.darkBlue,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1,
                            ),
                          ),
                          errorStyle: TextStyle(fontSize: isTablet ? 14 : 12),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: AppColor.darkBlue,
                              size: isTablet ? 28 : 24,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: isTablet ? 20 : 16),
                      // Phone Number Field (OPTIONAL)
                      TextFormField(
                        keyboardType: TextInputType.phone,
                        controller: _numberController,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: textFieldFontSize,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.phone,
                            color: AppColor.darkBlue,
                            size: isTablet ? 28 : 24,
                          ),
                          hintText: "Enter Your Number (Optional)",
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: textFieldFontSize,
                          ),
                          filled: true,
                          fillColor: const Color(0xffE8F5E9),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 22 : 18,
                          ),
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
                            borderSide: const BorderSide(
                              color: AppColor.darkBlue,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1,
                            ),
                          ),
                          errorStyle: TextStyle(fontSize: isTablet ? 14 : 12),
                        ),
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              value.length < 10) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: isTablet ? 28 : 20),
                      // Privacy Policy Checkbox
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: isTablet ? 28 : 24,
                            width: isTablet ? 28 : 24,
                            child: Checkbox(
                              value: _acceptedPrivacyPolicy,
                              onChanged: (value) {
                                setState(() {
                                  _acceptedPrivacyPolicy = value ?? false;
                                });
                              },
                              activeColor: AppColor.darkBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          SizedBox(width: isTablet ? 16 : 12),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: isTablet ? 16 : 14,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(text: "I agree to the "),
                                  TextSpan(
                                    text: "Privacy Policy",
                                    style: TextStyle(
                                      color: AppColor.darkBlue,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer:
                                        TapGestureRecognizer()
                                          ..onTap =
                                              () =>
                                                  _launchUrl(_privacyPolicyUrl),
                                  ),
                                  const TextSpan(text: " and "),
                                  TextSpan(
                                    text: "Terms of Use",
                                    style: TextStyle(
                                      color: AppColor.darkBlue,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer:
                                        TapGestureRecognizer()
                                          ..onTap =
                                              () => _launchUrl(_termsOfUseUrl),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isTablet ? 40 : 30),
                      // Sign Up Button
                      SizedBox(
                        width: double.infinity,
                        height: buttonHeight,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _registration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.darkBlue,
                            disabledBackgroundColor: AppColor.darkBlue
                                .withOpacity(0.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child:
                              isLoading
                                  ? SizedBox(
                                    height: isTablet ? 28 : 24,
                                    width: isTablet ? 28 : 24,
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                  : Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      fontSize: buttonTextSize,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 28 : 20),
                      // Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Already have an account? ",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: isTablet ? 17 : 15,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => const LoginScreen());
                            },
                            child: Text(
                              "Login",
                              style: TextStyle(
                                color: AppColor.darkBlue,
                                fontSize: isTablet ? 17 : 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isTablet ? 60 : 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/app_screen/profile_category/profile_edit.dart';
import 'package:hobosworld/app_screen/upload_vlog_screen.dart';
import 'package:hobosworld/app_screen/user_got_trip_screen.dart';
import 'package:hobosworld/app_screen/video_upload_form.dart';
import 'package:hobosworld/app_screen/my_videos_screen.dart';
import 'package:hobosworld/auth_screen/login_screen.dart';
import 'package:hobosworld/utils/color_app.dart';
import 'package:get/get.dart';
import 'package:hobosworld/utils/sharedPrefManager.dart';
import '../app_model/reward_model.dart';

class profile_screen extends StatefulWidget {
  const profile_screen({super.key});

  @override
  State<profile_screen> createState() => _profile_screenState();
}

class _profile_screenState extends State<profile_screen> {
  String? name;
  String? email;
  String? image;
  String? user_id;
  int? totalReward;
  final bool _dialogShown = false;

  // ✅ Login status check
  bool isLoggedIn = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // ✅ Check if user is logged in
  Future<void> _checkLoginStatus() async {
    print("🔍 PROFILE SCREEN - Checking login status...");

    // 🔧 Get detailed information first
    String? token = await SharedPrefManager.instance.getToken();
    String? userId = await SharedPrefManager.instance.admin_id;
    String? userName = await SharedPrefManager.instance.username;
    String? userEmail = await SharedPrefManager.instance.email;

    print("📊 PROFILE LOGIN DEBUG:");
    print(
      "🎫 Token: ${token != null ? 'EXISTS (${token.length} chars)' : 'NULL'}",
    );
    print("🆔 User ID: ${userId ?? 'NULL'}");
    print("👤 User Name: ${userName ?? 'NULL'}");
    print("📧 User Email: ${userEmail ?? 'NULL'}");

    // 🔧 Use the correct isUserLoggedIn method from SharedPrefManager
    bool loggedIn = await SharedPrefManager.instance.isUserLoggedIn;
    print(
      "🔍 Final login check result: ${loggedIn ? '✅ LOGGED IN' : '❌ NOT LOGGED IN'}",
    );

    if (!loggedIn) {
      print("⚠️ USER NOT LOGGED IN - Analysis:");
      print("   - Token missing: ${token == null}");
      print("   - Token empty: ${token?.isEmpty == true}");
      print("   - User ID missing: ${userId == null}");
    }

    if (mounted) {
      setState(() {
        isLoggedIn = loggedIn;
        isLoading = false;
      });
    }

    if (loggedIn) {
      print("✅ User is logged in - fetching data");
      _fetchUserData();
    } else {
      print("❌ User is not logged in");
    }
  }

  Future<void> _fetchUserData() async {
    String? userId = await SharedPrefManager.instance.admin_id;
    print("fetchId $userId");
    if (userId != null) {
      fetchReward(userId);
    }
    String? fetchedName = await SharedPrefManager.instance.username;
    print("fetchedName $fetchedName");
    String? fetchedEmail = await SharedPrefManager.instance.email;
    print("fetchedEmail $fetchedEmail");
    String? fetchimage = await SharedPrefManager.instance.image;
    print("fetchedImage $fetchimage");
    setState(() {
      user_id = userId;
      name = fetchedName;
      email = fetchedEmail;
      image = fetchimage;
    });
  }

  void logoutUser() async {
    // 🚪 Show confirmation dialog before logout
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text(
                'Logout',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
          actions: [
            // ❌ Cancel Button
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            // ✅ Logout Button
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog first

                // 🚪 Perform actual logout
                await SharedPrefManager.instance.loggout();
                setState(() {
                  isLoggedIn = false;
                });

                // ✅ Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 8),
                        Text("Logged out successfully!"),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        );
      },
    );
  }

  void fetchReward(String userID) async {
    try {
      Reward reward = await ApiServices.getUserReward(userID);
      setState(() {
        totalReward = reward.totalReward;
        if (totalReward != null && totalReward! >= 333) {
          _showCongratsDialog();
          showTripText = true;
        }
      });
    } catch (e) {
      print('❌ Error fetching reward: $e');
      // 🔧 Set default reward instead of crashing
      setState(() {
        totalReward = 0; // Default to 0 if API fails
      });
    }
  }

  bool showTripText = false;

  // 🖼️ Get profile image with proper error handling
  ImageProvider _getProfileImage() {
    // 🔧 Default fallback image
    const String defaultImage =
        'https://tse4.mm.bing.net/th?id=OIP.cEie_pmgXcu1Blpul3mrfgHaFj&pid=Api&P=0&h=180';

    if (image == null || image!.isEmpty) {
      print("🖼️ No image found, using default");
      return NetworkImage(defaultImage);
    }

    String imageUrl;
    if (image!.startsWith('http')) {
      imageUrl = image!;
    } else {
      imageUrl = 'https://s1.gyanpith.com$image';
    }

    print("🖼️ Loading profile image: $imageUrl");

    return NetworkImage(imageUrl);
  }

  void _showCongratsDialog() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.white,
            child: Container(
              padding: EdgeInsets.all(isTablet ? 32 : 20),
              width: isTablet ? 400 : screenWidth * 0.8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emoji_events,
                    color: Colors.amber,
                    size: isTablet ? 80 : 60,
                  ),
                  SizedBox(height: isTablet ? 24 : 20),
                  Text(
                    '🎉 Congratulations! 🎉',
                    style: TextStyle(
                      fontSize: isTablet ? 26 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: isTablet ? 16 : 10),
                  Text(
                    'You have reached 330 reward points!',
                    style: TextStyle(fontSize: isTablet ? 18 : 16),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: isTablet ? 28 : 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 32 : 24,
                        vertical: isTablet ? 16 : 12,
                      ),
                    ),
                    onPressed: () {
                      Get.to(() => TripListScreen());
                    },
                    child: Text(
                      'Check Trip',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 18 : 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final isTablet = screenWidth > 600;

    // Responsive values
    final headerHeight = isTablet ? 280.0 : 230.0;
    final topPadding = isTablet ? 80.0 : 60.0;
    final avatarRadius = isTablet ? 70.0 : 50.0;
    final nameFontSize = isTablet ? 28.0 : 22.0;
    final emailFontSize = isTablet ? 18.0 : 14.0;
    final buttonPaddingH = isTablet ? 32.0 : 24.0;
    final buttonPaddingV = isTablet ? 16.0 : 12.0;
    final iconSize = isTablet ? 32.0 : 24.0;
    final listTileFontSize = isTablet ? 18.0 : 16.0;

    // ✅ Loading state
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[100],
        body: Center(
          child: CircularProgressIndicator(color: AppColor.primaryBlue),
        ),
      );
    }

    // ✅ Not logged in - Show login prompt
    if (!isLoggedIn) {
      return Scaffold(
        backgroundColor: Colors.grey[100],
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 100 : 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.account_circle_outlined,
                  size: isTablet ? 120 : 100,
                  color: AppColor.primaryBlue.withOpacity(0.5),
                ),
                SizedBox(height: isTablet ? 32 : 24),
                Text(
                  "Please Login",
                  style: TextStyle(
                    fontSize: isTablet ? 32 : 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: isTablet ? 16 : 12),
                Text(
                  "Login to view your profile, upload vlogs, and access exclusive features!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isTablet ? 18 : 16,
                    color: Colors.black54,
                  ),
                ),
                SizedBox(height: isTablet ? 40 : 32),
                ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() => LoginScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryBlue,
                    shape: StadiumBorder(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 48 : 32,
                      vertical: isTablet ? 20 : 16,
                    ),
                    minimumSize: Size(isTablet ? 250 : 200, isTablet ? 60 : 56),
                  ),
                  icon: Icon(
                    Icons.login,
                    color: Colors.white,
                    size: isTablet ? 28 : 24,
                  ),
                  label: Text(
                    "Login Now",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 20 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ✅ Logged in - Show profile
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          Container(color: Colors.white),
          // Header Background
          Positioned(
            child: Container(
              height: headerHeight,
              decoration: BoxDecoration(
                color: AppColor.buttonBlue,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
            ),
          ),
          // My Trips Text
          if (showTripText)
            Positioned(
              top: isTablet ? 50 : 40,
              right: isTablet ? 50 : 40,
              child: GestureDetector(
                onTap: () {
                  Get.to(() => TripListScreen());
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 16 : 12,
                    vertical: isTablet ? 8 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "My Trips",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 18 : 14,
                    ),
                  ),
                ),
              ),
            ),
          // Scrollable Profile Content
          Positioned.fill(
            top: topPadding,
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? screenWidth * 0.15 : 16,
                ),
                child: Column(
                  children: [
                    SizedBox(height: isTablet ? 20 : 0),
                    // Profile Picture
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: isTablet ? 5 : 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: isTablet ? 8 : 6,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: avatarRadius,
                        backgroundImage: _getProfileImage(),
                        onBackgroundImageError: (exception, stackTrace) {
                          print("🖼️ Profile image error: $exception");
                          // Image error will be handled by _getProfileImage method
                        },
                      ),
                    ),
                    SizedBox(height: isTablet ? 16 : 10),
                    // Name
                    Text(
                      name ?? 'Username',
                      style: TextStyle(
                        fontSize: nameFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isTablet ? 8 : 4),
                    // Email
                    Text(
                      email ?? 'username@gmail.com',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: emailFontSize,
                      ),
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isTablet ? 16 : 10),
                    // Coins/Checkmark Badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 20 : 16,
                        vertical: isTablet ? 10 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryBlue,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            "assets/photos/checkpick.png",
                            height: isTablet ? 28 : 20,
                            width: isTablet ? 28 : 20,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isTablet ? 24 : 15),
                    // Edit Profile Button
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfileScreen(),
                          ),
                        ).then((_) {
                          _fetchUserData();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.buttonBlue,
                        shape: StadiumBorder(),
                        padding: EdgeInsets.symmetric(
                          horizontal: buttonPaddingH,
                          vertical: buttonPaddingV,
                        ),
                        minimumSize: Size(
                          isTablet ? 200 : 150,
                          isTablet ? 56 : 48,
                        ),
                      ),
                      icon: Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: isTablet ? 24 : 20,
                      ),
                      label: Text(
                        "Edit Profile",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 18 : 16,
                        ),
                      ),
                    ),
                    SizedBox(height: isTablet ? 32 : 20),
                    Divider(
                      thickness: 1.2,
                      indent: isTablet ? 40 : 0,
                      endIndent: isTablet ? 40 : 0,
                    ),
                    SizedBox(height: isTablet ? 16 : 8),
                    // Upload Vlog Button
                    _buildMenuItem(
                      icon: Icons.video_call,
                      iconColor: AppColor.primaryBlue,
                      title: "Upload Vlog",
                      fontSize: listTileFontSize,
                      iconSize: iconSize,
                      onTap: () {
                        Get.to(() => const UploadVlogScreen());
                      },
                    ),
                    SizedBox(height: isTablet ? 16 : 8),
                    // My Videos Button
                    _buildMenuItem(
                      icon: Icons.video_library,
                      iconColor: Colors.purple,
                      title: "My Videos",
                      fontSize: listTileFontSize,
                      iconSize: iconSize,
                      onTap: () {
                        Get.to(() => MyVideosScreen());
                      },
                    ),
                    SizedBox(height: isTablet ? 16 : 8),
                    // Log Out Button
                    _buildMenuItem(
                      icon: Icons.logout,
                      iconColor: Colors.red,
                      title: "Log Out",
                      fontSize: listTileFontSize,
                      iconSize: iconSize,
                      onTap: () {
                        logoutUser();
                      },
                    ),
                    SizedBox(height: isTablet ? 40 : 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required double fontSize,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: iconSize),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: iconSize * 0.6,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

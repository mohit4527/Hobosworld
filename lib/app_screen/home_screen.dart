import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/app_model/banner_model.dart';
import 'package:hobosworld/app_model/popular_api_model.dart' as PopularAPI;
import 'package:hobosworld/app_model/video_upload_model.dart';
import 'package:hobosworld/app_model/intro_videos_model.dart';
import 'package:hobosworld/app_screen/intro_videos.dart';
import 'package:hobosworld/app_screen/intro_video_detail_screen.dart';
import 'package:hobosworld/app_screen/popular_now_packages_screen/popular_package_Screen.dart';
import 'package:hobosworld/app_screen/profile_category/video_detail_screen.dart';
import 'package:hobosworld/app_screen/blog_video_detail_screen.dart';
import 'package:hobosworld/app_screen/profile_screen.dart';
import 'package:hobosworld/auth_screen/login_screen.dart';

import 'package:hobosworld/app_screen/setting_screen.dart';
import 'package:hobosworld/app_screen/support_screen.dart';
import 'package:hobosworld/app_screen/user_got_trip_screen.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../app_model/reward_model.dart';
import '../app_model/video_youtube_model.dart';
import '../utils/color_app.dart';
import '../utils/sharedPrefManager.dart';

class home_screen extends StatefulWidget {
  const home_screen({super.key});

  @override
  State<home_screen> createState() => _home_screenState();
}

class _home_screenState extends State<home_screen> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ❌ COMMENTED OUT - API call for popular categories
  // late Future<List<PopularCategoryModel>?> _popularFuture;

  late Future<List<YoutubeModel>> futureVideos;
  late Future<BannerModel?> _bannerFuture;
  late Future<PopularAPI.PopularModel?> _popularFuture;
  late Future<IntroVideosModel?> _introVideosFuture;
  late Stream<List<VideoData>> _videoStream;
  bool _isLoading = true;
  bool isUserLoggedIn = false;

  String? name;
  String? email;
  String? image;
  int? totalReward;
  String? user_id;
  bool showTripText = false;

  // ✅ STATIC DATA for Popular Categories
  final List<Map<String, dynamic>> staticPopularCategories = [
    {
      'id': '1',
      'category': 'Adventure Trips',
      'image':
          'https://images.unsplash.com/photo-1551632811-561732d1e306?w=500',
      'rating': '4.8',
    },
    {
      'id': '2',
      'category': 'Beach Paradise',
      'image':
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=500',
      'rating': '4.9',
    },
    {
      'id': '3',
      'category': 'Mountain Trekking',
      'image':
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=500',
      'rating': '4.7',
    },
    {
      'id': '4',
      'category': 'City Tours',
      'image':
          'https://images.unsplash.com/photo-1514565131-fce0801e5785?w=500',
      'rating': '4.6',
    },
    {
      'id': '5',
      'category': 'Wildlife Safari',
      'image':
          'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=500',
      'rating': '4.8',
    },
    {
      'id': '6',
      'category': 'Cultural Heritage',
      'image':
          'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=500',
      'rating': '4.5',
    },
  ];

  @override
  void initState() {
    super.initState();
    // 🔄 Add observer for app lifecycle changes
    WidgetsBinding.instance.addObserver(this);

    // ❌ COMMENTED OUT - API call
    // _popularFuture = ApiServices.fetchPopularList();

    futureVideos = ApiServices.fetchYoutubeVideos();
    _bannerFuture = ApiServices.getBanners();
    _popularFuture = ApiServices.getPopularCategories();
    // 🎬 Initialize video stream - will be updated when login status changes
    _videoStream = ApiServices.fetchAllVideosStream(showUserContent: false);

    // 🚀 INITIALIZE INTRO VIDEOS IMMEDIATELY
    _introVideosFuture = ApiServices.fetchIntroVideos(adminOnly: true);

    _initializeUserData();
    _checkLoginAndInitIntroVideos();

    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    // 🗑️ Remove observer to prevent memory leaks
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // 🔄 Refresh content when app comes to foreground
      print("📱 App resumed - refreshing video content");
      _refreshVideoContent();
    }
  }

  Future<void> _initializeUserData() async {
    await _fetchUserData();

    if (user_id != null && user_id!.isNotEmpty) {
      print("✅ user_id loaded: $user_id. Fetching reward...");
      await fetchReward(user_id!);
    } else {
      print("⚠ user_id is still null after fetching user data");
    }

    // 🔄 Refresh video content based on current login status
    _refreshVideoContent();
  }

  // 🎬 Check login status and initialize intro videos
  Future<void> _checkLoginAndInitIntroVideos() async {
    try {
      bool loggedIn = await SharedPrefManager.instance.isUserLoggedIn;
      setState(() {
        isUserLoggedIn = loggedIn;
      });
      print("🔐 User login status: $loggedIn");

      // Initialize intro videos and main videos based on login status
      if (loggedIn) {
        // Show all videos (admin + user)
        _introVideosFuture = ApiServices.fetchIntroVideos(adminOnly: false);
        _videoStream = ApiServices.fetchAllVideosStream(showUserContent: true);
        print("🎬 Showing ALL videos (admin + user content)");
      } else {
        // Show only admin videos
        _introVideosFuture = ApiServices.fetchIntroVideos(adminOnly: true);
        _videoStream = ApiServices.fetchAllVideosStream(showUserContent: false);
        print("🎬 Showing ADMIN ONLY videos");
      }

      // Trigger rebuild with updated intro videos and main videos
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print("❌ Error checking login status: $e");
      // Default to admin only videos
      _introVideosFuture = ApiServices.fetchIntroVideos(adminOnly: true);
    }
  }

  // 🔄 Refresh user data (call this after login)
  Future<void> refreshUserData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    await _initializeUserData();

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _confirmDelete(String videoId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Video"),
          content: Text("Are you sure you want to delete this video?"),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Delete"),
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteVideo(videoId);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteVideo(String videoId) async {
    try {
      bool isDeleted = await ApiServices.deleteVideo(videoId);
      if (isDeleted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Video deleted successfully")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to delete video: $e")));
    }
  }

  // 🎛️ Video Options Menu - Report & Other Actions
  void _showVideoOptionsMenu(BuildContext context, VideoData video) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),

              // Video title
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  video.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(height: 20),

              // Report Option
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.report, color: Colors.red[600]),
                ),
                title: Text(
                  'Report Video',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Report inappropriate content',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showReportDialog(context, video);
                },
              ),

              Divider(height: 1),

              // Cancel Option
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.close, color: Colors.grey[600]),
                ),
                title: Text(
                  'Cancel',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                onTap: () => Navigator.pop(context),
              ),

              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // 🚨 Report Dialog for Home Screen Videos
  void _showReportDialog(BuildContext context, VideoData video) {
    String selectedReason = '';
    final TextEditingController commentController = TextEditingController();
    bool isTablet = MediaQuery.of(context).size.width > 600;

    final Map<String, String> reportReasons = {
      'Sexual Content': 'sexual',
      'Violence & Graphic Content': 'violence',
      'Harassment & Bullying': 'harassment',
      'Hate Speech': 'hate',
      'Spam or Misleading': 'spam',
      'Copyright Violation': 'copyright',
      'Other': 'other',
    };

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.report, color: Colors.red[600], size: 24),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Report Video',
                      style: TextStyle(
                        fontSize: isTablet ? 20 : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              content: Container(
                width: isTablet ? 400 : double.maxFinite,
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.of(context).size.height *
                      0.7, // 🔧 PREVENT OVERFLOW!
                ),
                child: SingleChildScrollView(
                  // 🔧 MAKE ENTIRE CONTENT SCROLLABLE!
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Why are you reporting this video?',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 10), // 🔧 REDUCED SPACING
                      // Report reasons - COMPACT VERSION
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: 160,
                        ), // 🔧 REDUCED HEIGHT
                        child: SingleChildScrollView(
                          child: Column(
                            children:
                                reportReasons.keys.map((reasonLabel) {
                                  return RadioListTile<String>(
                                    title: Text(
                                      reasonLabel,
                                      style: TextStyle(
                                        fontSize:
                                            isTablet
                                                ? 14
                                                : 12, // 🔧 SMALLER FONT
                                        color: Colors.black87,
                                      ),
                                    ),
                                    value: reasonLabel,
                                    groupValue: selectedReason,
                                    onChanged: (value) {
                                      setState(() {
                                        selectedReason = value!;
                                      });
                                    },
                                    activeColor: Colors.red[600],
                                    contentPadding: EdgeInsets.zero,
                                    dense: true, // 🔧 COMPACT RADIO BUTTONS
                                  );
                                }).toList(),
                          ),
                        ),
                      ),

                      SizedBox(height: 12), // 🔧 REDUCED SPACING
                      // Additional comments - COMPACT VERSION
                      Text(
                        'Additional comments (optional):',
                        style: TextStyle(
                          fontSize: isTablet ? 13 : 11, // 🔧 SMALLER FONT
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 6), // 🔧 REDUCED SPACING
                      TextField(
                        controller: commentController,
                        decoration: InputDecoration(
                          hintText: 'Provide more details...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.all(
                            10,
                          ), // 🔧 SMALLER PADDING
                          isDense: true, // 🔧 COMPACT TEXT FIELD
                        ),
                        maxLines: 2, // 🔧 REDUCED FROM 3 TO 2
                        maxLength: 500,
                        style: TextStyle(
                          fontSize: isTablet ? 13 : 12,
                        ), // 🔧 SMALLER FONT
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      selectedReason.isNotEmpty
                          ? () {
                            Navigator.pop(context);
                            _submitReport(
                              video,
                              reportReasons[selectedReason]!,
                              commentController.text.trim(),
                            );
                          }
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('Submit Report'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 📤 Submit Report for Home Screen Video
  void _submitReport(VideoData video, String reason, String details) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Submitting report...'),
            ],
          ),
        );
      },
    );

    try {
      // 🎯 Use original blog ID for report API!
      String blogIdForReport = video.originalBlogId ?? video.id.toString();
      print('🚨 Submitting report for video: ${video.title}');
      print('🆔 Video Integer ID: ${video.id}');
      print('🆔 Original Blog ID: ${video.originalBlogId}');
      print('🆔 Using ID for report: $blogIdForReport');
      print('📝 Reason: $reason, Details: $details');
      print(
        '🔍 Video object debug: originalBlogId is ${video.originalBlogId == null ? "NULL" : "NOT NULL"}',
      );

      bool success = await ApiServices.reportVideo(
        blogIdForReport,
        reason,
        details,
      );

      Navigator.of(context).pop(); // Close loading dialog

      if (success) {
        // Show success message
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              icon: Icon(Icons.check_circle, color: Colors.green, size: 48),
              title: Text('Report Submitted'),
              content: Text(
                'Report submitted successfully. Thank you for helping keep our community safe.',
                textAlign: TextAlign.center,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        throw Exception('Report submission failed');
      }
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog
      print('❌ Error submitting report: $e');

      // Show error message
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            icon: Icon(Icons.error, color: Colors.red, size: 48),
            title: Text('Report Failed'),
            content: Text(
              'Failed to submit report: ${e.toString()}',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  String getVideoId(String url) {
    return YoutubePlayer.convertUrlToId(url) ?? "";
  }

  final String whatsappChannelUrl =
      "https://whatsapp.com/channel/0029VbAe0vTHwXb49DTvMf2l";

  Future<void> _launchURL() async {
    final Uri url = Uri.parse(whatsappChannelUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw "Could not launch $whatsappChannelUrl";
    }
  }

  Future<void> _fetchUserData() async {
    try {
      String? userId = await SharedPrefManager.instance.admin_id;
      String? fetchedName = await SharedPrefManager.instance.username;
      String? fetchimage = await SharedPrefManager.instance.image;

      print("✅ Fetched userId: $userId");
      print("✅ Fetched name: $fetchedName");
      print("✅ Fetched image RAW: $fetchimage");

      // Debug: Construct full image URL
      if (fetchimage != null && fetchimage.isNotEmpty) {
        final fullImageUrl =
            fetchimage.startsWith('http')
                ? fetchimage
                : 'https://s1.gyanpith.com$fetchimage';
        print("🖼️ Full image URL would be: $fullImageUrl");
      }

      if (mounted) {
        setState(() {
          user_id = userId;
          name = fetchedName;
          image = fetchimage;
        });
      }
    } catch (e) {
      print("❌ Error fetching user data: $e");
    }
  }

  // 🔄 Force refresh user data for testing
  Future<void> _refreshUserData() async {
    print("🔄 Force refreshing user data...");
    await _fetchUserData();
  }

  Future<void> fetchReward(String userID) async {
    try {
      Reward reward = await ApiServices.getUserReward(userID);
      if (mounted) {
        setState(() {
          totalReward = reward.totalReward;

          if (totalReward != null && totalReward! >= 333) {
            _showCongratsDialog();
            showTripText = true;
          }
        });
      }
      print("✅ Total reward: $totalReward");
    } catch (e) {
      print('❌ Error fetching reward: $e');
    }
  }

  void _showCongratsDialog() {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.white,
            child: Container(
              padding: const EdgeInsets.all(20),
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events, color: Colors.amber, size: 60),
                  SizedBox(height: 20),
                  Text(
                    '🎉 Congratulations! 🎉',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'You have reached 333 reward points!',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      Get.to(() => TripListScreen());
                    },
                    child: Text(
                      'Check Trip',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  // Responsive Helper Methods
  bool _isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600;
  }

  double _getResponsiveValue(
    BuildContext context,
    double mobile,
    double tablet,
  ) {
    return _isTablet(context) ? tablet : mobile;
  }

  int _getCrossAxisCount(BuildContext context) {
    if (_isTablet(context)) {
      return MediaQuery.of(context).size.width > 900 ? 4 : 3;
    }
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = _isTablet(context);
    final horizontalPadding = _getResponsiveValue(context, 15.0, 40.0);
    final verticalSpacing = _getResponsiveValue(context, 10.0, 20.0);

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context, isTablet),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: _getResponsiveValue(context, 50.0, 70.0)),
            _buildAppBar(context, horizontalPadding),
            SizedBox(height: verticalSpacing),
            _buildTitle(context),
            SizedBox(height: verticalSpacing),
            _buildCarousel(context, horizontalPadding),
            SizedBox(height: _getResponsiveValue(context, 20.0, 30.0)),
            _buildSectionHeader(context, horizontalPadding),
            SizedBox(height: verticalSpacing / 2),
            _buildPopularCategories(context, horizontalPadding),
            _buildTravelEarnBanner(context, horizontalPadding),

            // 🎬 NEW - Intro Videos Section (BIGGER SPACE!)
            SizedBox(height: _getResponsiveValue(context, 25.0, 35.0)),
            _buildIntroVideosSection(context, horizontalPadding),

            // 📺 More space before user videos to give intro videos prominence
            SizedBox(height: _getResponsiveValue(context, 40.0, 50.0)),
            _buildVideoGrid(context, horizontalPadding),

            SizedBox(height: _getResponsiveValue(context, 80.0, 100.0)),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, bool isTablet) {
    return Drawer(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColor.buttonBlue),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 15),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name ?? 'Hobosworld',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 22 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Adventure Trips",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: isTablet ? 16 : 14,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 20 : 16,
                          vertical: isTablet ? 8 : 6,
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
                              height: isTablet ? 24 : 20,
                              width: isTablet ? 24 : 20,
                            ),
                            SizedBox(width: 5),
                            Text(
                              totalReward == null
                                  ? 'Trips 0'
                                  : 'Trips $totalReward',
                              style: TextStyle(
                                fontSize: isTablet ? 19 : 17,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(Icons.person, "Profile", () async {
            print("🎯 DRAWER - Profile button clicked");

            // Detailed debug before checking login
            String? token = await SharedPrefManager.instance.getToken();
            String? userId = await SharedPrefManager.instance.admin_id;

            print("📊 DRAWER DEBUG:");
            print("🎫 Token exists: ${token != null}");
            print("🆔 User ID: ${userId ?? 'NULL'}");

            // Check if user is logged in before navigating to profile
            bool isLoggedIn = await SharedPrefManager.instance.isUserLoggedIn;
            print(
              "🔍 Drawer Profile Click - Login Status: ${isLoggedIn ? '✅ LOGGED IN' : '❌ NOT LOGGED IN'}",
            );

            if (isLoggedIn) {
              print("✅ Navigating to profile screen");
              Get.to(() => profile_screen());
            } else {
              print("❌ User not logged in - showing login prompt");
              // Show login prompt or navigate to login screen
              Get.snackbar(
                "Login Required",
                "Please login to view your profile",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColor.primaryBlue,
                colorText: Colors.white,
                duration: Duration(seconds: 2),
              );
              Get.to(() => LoginScreen());
            }
          }, isTablet),
          _buildDrawerItem(
            Icons.info_outline,
            "Intro Videos",
            () => Get.to(() => intro_videos()),
            isTablet,
          ),
          _buildDrawerItem(
            Icons.support,
            "Support",
            () => Get.to(SupportScreen()),
            isTablet,
          ),
          _buildDrawerItem(
            Icons.settings,
            "Settings",
            () => Get.to(SettingsScreen()),
            isTablet,
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.all(isTablet ? 20.0 : 16.0),
            child: Text(
              "Version 1.0.1",
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: isTablet ? 14 : 12,
              ),
            ),
          ),
          SizedBox(height: isTablet ? 80 : 60),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    VoidCallback onTap,
    bool isTablet,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppColor.primaryBlue,
        size: isTablet ? 28 : 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: isTablet ? 18 : 16,
          fontWeight: FontWeight.bold, // 🔧 Made text bold
          color: Colors.grey[800], // 🎨 Better color contrast
        ),
      ),
      onTap: () {
        onTap();
        _scaffoldKey.currentState?.closeDrawer();
      },
    );
  }

  Widget _buildAppBar(BuildContext context, double horizontalPadding) {
    final isTablet = _isTablet(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                child: Padding(
                  padding: EdgeInsets.all(isTablet ? 18.0 : 14.0),
                  child: Icon(
                    Icons.menu,
                    color: AppColor.darkOrange,
                    size: isTablet ? 32 : 28,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Home",
                    style: TextStyle(
                      color: AppColor.darkOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 20 : 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  _launchURL();
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColor.darkBlue,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 16.0 : 12.0,
                      vertical: isTablet ? 10.0 : 6.0,
                    ),
                    child: Text(
                      "Join channel",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 16 : 14,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: isTablet ? 12 : 7),
              CircleAvatar(
                radius: isTablet ? 32 : 25,
                backgroundImage: _getHomeProfileImage(),
                onBackgroundImageError: (exception, stackTrace) {
                  print("🖼️ Home screen profile image error: $exception");
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final isTablet = _isTablet(context);
    return Text(
      'HOBOSWORLD',
      style: TextStyle(
        fontSize: isTablet ? 36 : 28,
        fontWeight: FontWeight.bold,
        foreground:
            Paint()
              ..shader = LinearGradient(
                colors: [Colors.deepOrange, Colors.red, AppColor.buttonBlue],
              ).createShader(Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
      ),
    );
  }

  Widget _buildCarousel(BuildContext context, double horizontalPadding) {
    final isTablet = _isTablet(context);
    final carouselHeight = isTablet ? 250.0 : 170.0;

    return FutureBuilder<BannerModel?>(
      future: _bannerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  height: carouselHeight,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Container(
              height: carouselHeight,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 50, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      'Failed to load banners',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else if (!snapshot.hasData ||
            snapshot.data?.data == null ||
            snapshot.data!.data!.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Container(
              height: carouselHeight,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  'No banners available',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ),
          );
        }

        final bannerData = snapshot.data!.data!;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: CarouselSlider(
            options: CarouselOptions(
              height: carouselHeight,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: isTablet ? 0.75 : 0.9,
              initialPage: 0,
              enlargeFactor: 0.15,
              enableInfiniteScroll: true,
            ),
            items:
                bannerData.map((banner) {
                  return Builder(
                    builder: (context) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 8.0 : 6.0,
                        ),
                        child: _buildBannerItem(context, banner),
                      );
                    },
                  );
                }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, double horizontalPadding) {
    final isTablet = _isTablet(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Text(
              "Popular Now ",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: isTablet ? 22 : 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 NEW API-BASED Popular Categories in HORIZONTAL SCROLL FORMAT
  Widget _buildPopularCategories(
    BuildContext context,
    double horizontalPadding,
  ) {
    final isTablet = _isTablet(context);
    final cardHeight = isTablet ? 250.0 : 220.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isTablet ? 8 : 10,
      ),
      child: SizedBox(
        height: cardHeight,
        child: FutureBuilder<PopularAPI.PopularModel?>(
          future: _popularFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                separatorBuilder:
                    (context, index) => SizedBox(width: isTablet ? 16.0 : 12.0),
                itemBuilder:
                    (context, index) => SizedBox(
                      width: isTablet ? 200.0 : 170.0,
                      child: _buildShimmerCard(),
                    ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 50, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      'Failed to load popular categories',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            } else if (!snapshot.hasData ||
                snapshot.data?.data == null ||
                snapshot.data!.data!.isEmpty) {
              return Center(
                child: Text(
                  'No popular categories available',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              );
            }

            final popularData = snapshot.data!.data!;

            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: popularData.length,
              separatorBuilder:
                  (context, index) => SizedBox(width: isTablet ? 16.0 : 12.0),
              itemBuilder: (context, index) {
                final item = popularData[index];
                return GestureDetector(
                  onTap: () {
                    debugPrint("🎯 Clicked on: ${item.title}, ID: ${item.sId}");
                    Get.to(
                      () => PopularPackageScreen(
                        title: item.title ?? 'Popular Category',
                        categoriesId: item.sId ?? '',
                      ),
                    );
                  },
                  child: SizedBox(
                    width: isTablet ? 200.0 : 170.0,
                    child: _buildApiCard(item, isTablet),
                  ),
                );
              },
            );
          },
        ),
      ),
    );

    /* ❌ COMMENTED OUT - Original HORIZONTAL SCROLL version
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isTablet ? 8 : 10,
      ),
      child: SizedBox(
        height: cardHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: staticPopularCategories.length,
          separatorBuilder: (context, index) => SizedBox(width: isTablet ? 16.0 : 8.0),
          itemBuilder: (context, index) {
            final item = staticPopularCategories[index];
            return GestureDetector(
              onTap: () {
                debugPrint("Clicked on: ${item['category']}, ID: ${item['id']}");
                Get.to(() => PopularPackageScreen(
                      title: item['category'],
                      categoriesId: item['id'].toString(),
                    ));
              },
              child: _buildStaticCard(item, isTablet),
            );
          },
        ),
      ),
    );
    */

    /* ❌ COMMENTED OUT - Original API call version
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isTablet ? 8 : 10,
      ),
      child: FutureBuilder<List<PopularCategoryModel>?>(
        future: _popularFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SizedBox(
              height: cardHeight,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(right: isTablet ? 16.0 : 8.0),
                  child: buildShimmerCard(),
                ),
              ),
            );
          } else if (snapshot.hasError) {
            print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
            print("❌ POPULAR CATEGORIES ERROR");
            print("Error Type: ${snapshot.error.runtimeType}");
            print("Error Message: ${snapshot.error}");
            print("Stack Trace: ${snapshot.stackTrace}");
            print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 20),
                Icon(Icons.error_outline, size: isTablet ? 60 : 50, color: Colors.red[300]),
                SizedBox(height: 12),
                Text(
                  "Failed to load categories",
                  style: TextStyle(
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    snapshot.error.toString(),
                    style: TextStyle(
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _popularFuture = ApiServices.fetchPopularList();
                    });
                  },
                  icon: Icon(Icons.refresh),
                  label: Text("Retry"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 24 : 20,
                      vertical: isTablet ? 12 : 10,
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 20),
                Icon(Icons.category_outlined, size: isTablet ? 60 : 50, color: Colors.grey[400]),
                SizedBox(height: 12),
                Text(
                  "No categories available",
                  style: TextStyle(
                    fontSize: isTablet ? 16 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 20),
              ],
            );
          }

          final popularList = snapshot.data!;

          return SizedBox(
            height: cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: popularList.length,
              separatorBuilder: (context, index) =>
                  SizedBox(width: isTablet ? 16.0 : 8.0),
              itemBuilder: (context, index) {
                final item = popularList[index];
                return GestureDetector(
                  onTap: () {
                    debugPrint("Clicked on: ${item.title}, ID: ${item.id}");
                    Get.to(() => PopularPackageScreen(
                          title: item.category,
                          categoriesId: item.id.toString(),
                        ));
                  },
                  child: _buildCard(item, isTablet),
                );
              },
            ),
          );
        },
      ),
    );
    */
  }

  Widget _buildTravelEarnBanner(
    BuildContext context,
    double horizontalPadding,
  ) {
    final isTablet = _isTablet(context);

    return _isLoading
        ? Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: isTablet ? 70 : 60,
            margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              color: AppColor.primaryBlue.withOpacity(0.5),
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Container(width: 120, height: 20, color: Colors.white),
              ),
            ),
          ),
        )
        : Container(
          height: isTablet ? 60 : 48,
          margin: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColor.primaryBlue.withOpacity(0.9),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              "Travel",
              style: TextStyle(
                fontSize: isTablet ? 20 : 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        );
  }

  Widget _buildVideoGrid(BuildContext context, double horizontalPadding) {
    final crossAxisCount = _getCrossAxisCount(context);
    final isTablet = _isTablet(context);

    return StreamBuilder<List<VideoData>>(
      stream: _videoStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading(context, crossAxisCount, isTablet);
        } else if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "No videos available",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "No videos found",
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          );
        }

        final videos = snapshot.data!;
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 10,
            ),
            child: StaggeredGrid.count(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: isTablet ? 16 : 10,
              crossAxisSpacing: isTablet ? 16 : 10,
              children: List.generate(videos.length, (index) {
                final video = videos[index];
                return GestureDetector(
                  onTap: () {
                    print('🎬 Video tapped: ${video.title}');
                    print('🔗 Video URL: ${video.videoUrl}');
                    print('🆔 Video ID: ${video.id}');

                    // Check if this is a blog video or regular video
                    bool isBlogVideo =
                        video.videoUrl.contains('blog') ||
                        video.videoUrl.contains('/uploads/') ||
                        video.videoUrl.isEmpty == false &&
                            (video.videoUrl.startsWith(
                                  'https://s1.gyanpith.com',
                                ) ||
                                video.videoUrl.startsWith(
                                  'http://s1.gyanpith.com',
                                ));

                    print('📱 Is blog video: $isBlogVideo');

                    if (isBlogVideo && video.videoUrl.isNotEmpty) {
                      // This is a blog video, use blog video detail screen
                      print('➡️ Navigating to BlogVideoDetailScreen');
                      Get.to(
                        BlogVideoDetailScreen(video: video, isMyVideo: false),
                        transition: Transition.fadeIn,
                      );
                    } else if (video.id is int && video.id > 0) {
                      // This is a regular video, use regular detail screen
                      print('➡️ Navigating to DetailScreen');
                      Get.to(
                        DetailScreen(videoId: video.id, title: video.title),
                        transition: Transition.fadeIn,
                      );
                    } else {
                      // Fallback: try blog video detail screen
                      print('⚠️ Fallback: Using BlogVideoDetailScreen');
                      Get.to(
                        BlogVideoDetailScreen(video: video, isMyVideo: false),
                        transition: Transition.fadeIn,
                      );
                    }
                  },
                  onLongPress: () {
                    _showVideoOptionsMenu(context, video);
                  },
                  child: _buildVideoCard(video, index, isTablet),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoCard(VideoData video, int index, bool isTablet) {
    // ⚖️ UNIFORM SIZE FOR ALL CARDS!
    final imageHeight = isTablet ? 200.0 : 160.0; // 💪 SAME HEIGHT FOR ALL!

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  video.imgThumnail,
                  height: imageHeight,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: imageHeight,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print('🚫 Image load error: ${video.imgThumnail} - $error');
                    return Container(
                      height: imageHeight,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            color: Colors.grey[600],
                            size: 40,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Image not found',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: isTablet ? 70 : 50,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(isTablet ? 12 : 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: TextStyle(
                    fontSize: isTablet ? 16 : 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading(
    BuildContext context,
    int crossAxisCount,
    bool isTablet,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 16 : 10),
        child: StaggeredGrid.count(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: isTablet ? 16 : 10,
          crossAxisSpacing: isTablet ? 16 : 10,
          children: List.generate(6, (index) {
            return Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height:
                          isTablet
                              ? (index % 2 == 0 ? 200 : 260)
                              : (index % 2 == 0 ? 140 : 180),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(isTablet ? 12 : 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: isTablet ? 18 : 16,
                            width: double.infinity,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 4),
                          Container(
                            height: isTablet ? 14 : 12,
                            width: isTablet ? 120 : 100,
                            color: Colors.grey[300],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ✅ NEW METHOD - Build card from static data (for grid view)
  Widget _buildStaticCard(Map<String, dynamic> item, bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Image.network(
                item['image'] ?? '',
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 120,
                    color: Colors.grey[300],
                    child: Icon(Icons.broken_image, color: Colors.grey[600]),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  } else {
                    return Container(
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(isTablet ? 12.0 : 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 📝 Enhanced title
                  Text(
                    item['category'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 17 : 15, // 🔧 Slightly larger
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  SizedBox(height: isTablet ? 8 : 6),
                  // 🎨 Clean bottom section without like/rating
                  Row(
                    children: [
                      // 📂 Category tag
                      Container(
                        decoration: BoxDecoration(
                          color: AppColor.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 8 : 6,
                          vertical: isTablet ? 3 : 2,
                        ),
                        child: Text(
                          'Category',
                          style: TextStyle(
                            fontSize: isTablet ? 10 : 9,
                            fontWeight: FontWeight.w600,
                            color: AppColor.primaryBlue,
                          ),
                        ),
                      ),
                      Spacer(),
                      // 🚀 Action indicator
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        padding: EdgeInsets.all(isTablet ? 6 : 4),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.green[600],
                          size: isTablet ? 12 : 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 Build API Card for Popular Categories
  Widget _buildApiCard(PopularAPI.PopularData item, bool isTablet) {
    return Container(
      height: isTablet ? 220 : 200, // 🔧 Increased height for better content
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // 🎨 More rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, 6),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🖼️ Enhanced Image section with overlay
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Image.network(
                  item.getImageUrl(),
                  height: isTablet ? 130 : 110, // 🔧 Increased height
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    print("🖼️ Image error for ${item.getImageUrl()}: $error");
                    return Container(
                      height: isTablet ? 130 : 110,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.blue[400]!,
                            Colors.purple[400]!,
                            Colors.orange[300]!,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.video_collection_outlined,
                              color: Colors.white,
                              size: isTablet ? 45 : 35,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Popular Content',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: isTablet ? 14 : 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // 🔥 Trending badge overlay
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.orange[600],
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.3),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 12,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'HOT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // 📝 Enhanced Content section
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(12), // 🔧 Increased padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 📋 Title with better styling
                  Text(
                    item.title ?? 'Popular Destination',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 16 : 14, // 🔧 Increased font size
                      color: Colors.grey[800],
                      height: 1.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  SizedBox(height: 6),
                  // 📝 Subtitle/description
                  Text(
                    'Discover amazing places and experiences',
                    style: TextStyle(
                      fontSize: isTablet ? 12 : 10,
                      color: Colors.grey[600],
                      height: 1.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Spacer(),
                  // 🎯 Enhanced bottom section
                  Row(
                    children: [
                      // 📂 Category tag with better design
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColor.primaryBlue.withOpacity(0.8),
                              AppColor.primaryBlue.withOpacity(0.6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, size: 12, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'Popular',
                              style: TextStyle(
                                fontSize: isTablet ? 11 : 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      // 🚀 Action button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey[600],
                          size: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔄 Build Shimmer Card for Loading
  Widget _buildShimmerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    color: Colors.grey[300],
                  ),
                  SizedBox(height: 8),
                  Container(height: 12, width: 100, color: Colors.grey[300]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🎨 Build Banner Item for Carousel
  Widget _buildBannerItem(BuildContext context, BannerData banner) {
    final isTablet = _isTablet(context);
    final itemHeight = isTablet ? 240.0 : 160.0;

    return Container(
      height: itemHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            // Background Image
            Container(
              width: double.infinity,
              height: itemHeight,
              child: Image.network(
                banner.getImageUrl(),
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Container(
                    color: Colors.grey[300],
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primaryBlue,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[300],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_not_supported,
                          size: 50,
                          color: Colors.grey[600],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Image not available',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Gradient Overlay
            Container(
              width: double.infinity,
              height: itemHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (banner.title != null && banner.title!.isNotEmpty)
                    Text(
                      banner.title!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 20 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (banner.description != null &&
                      banner.description!.isNotEmpty) ...[
                    SizedBox(height: 4),
                    Text(
                      banner.description!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: isTablet ? 14 : 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* ❌ COMMENTED OUT - Original _buildCard method for API data
  Widget _buildCard(PopularCategoryModel item, bool isTablet) {
    return Container(
      width: isTablet ? 240 : 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              item.image ?? '',
              height: isTablet ? 140 : 100,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                } else {
                  return Container(
                    height: isTablet ? 140 : 100,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: isTablet ? 140 : 100,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 12.0 : 8.0, vertical: isTablet ? 8.0 : 4.0),
            child: Text(
              item.category,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: isTablet ? 17 : 15),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 8, vertical: isTablet ? 8 : 6),
            child: Row(
              children: [
                Icon(Icons.favorite, color: AppColor.primaryBlue, size: isTablet ? 18 : 16),
                SizedBox(width: 4),
                Spacer(),
                Icon(Icons.star, color: Colors.amber, size: isTablet ? 18 : 16),
                SizedBox(width: 4),
                Text(
                  "4.5",
                  style: TextStyle(
                    fontSize: isTablet ? 15 : 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.amber[800],
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: EdgeInsets.only(right: isTablet ? 12.0 : 8.0, bottom: isTablet ? 8 : 2),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(isTablet ? 8 : 6),
                child: Icon(Icons.arrow_forward, color: Colors.white, size: isTablet ? 14 : 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
  */

  // 🎬 Build Intro Videos Section
  Widget _buildIntroVideosSection(
    BuildContext context,
    double horizontalPadding,
  ) {
    final isTablet = _isTablet(context);
    final cardHeight =
        isTablet ? 230.0 : 195.0; // 🔧 UPDATED: 150+80=230, 130+65=195

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Container(
          margin: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Intro Videos",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: isTablet ? 22 : 18,
                ),
              ),
              if (isUserLoggedIn)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "All Videos",
                    style: TextStyle(
                      color: AppColor.primaryBlue,
                      fontSize: isTablet ? 12 : 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Admin Only",
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: isTablet ? 12 : 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 12),
        // Videos List
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: SizedBox(
            height: cardHeight,
            child: FutureBuilder<IntroVideosModel?>(
              future: _introVideosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    separatorBuilder:
                        (context, index) =>
                            SizedBox(width: isTablet ? 16.0 : 12.0),
                    itemBuilder:
                        (context, index) => SizedBox(
                          width: isTablet ? 280.0 : 220.0,
                          child: _buildIntroVideoShimmer(isTablet),
                        ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          'Failed to load intro videos',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                } else if (!snapshot.hasData ||
                    snapshot.data?.data == null ||
                    snapshot.data!.data.isEmpty) {
                  return Center(
                    child: Text(
                      'No intro videos available',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  );
                }

                final introVideos = snapshot.data!.data;

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: introVideos.length,
                  separatorBuilder:
                      (context, index) =>
                          SizedBox(width: isTablet ? 16.0 : 12.0),
                  itemBuilder: (context, index) {
                    final video = introVideos[index];
                    return GestureDetector(
                      onTap: () {
                        debugPrint("🎬 Playing intro video: ${video.title}");
                        // Navigate to intro video detail screen
                        Get.to(
                          () => IntroVideoDetailScreen(
                            video: video,
                            allVideos: introVideos,
                            currentIndex: index,
                          ),
                          transition: Transition.fadeIn,
                        );
                      },
                      child: SizedBox(
                        width: isTablet ? 280.0 : 220.0,
                        child: _buildIntroVideoCard(video, isTablet),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // 🖼️ YouTube Thumbnail Helper
  String _getYoutubeThumbnail(String videoUrl) {
    print('🔍 Getting thumbnail for URL: $videoUrl');
    try {
      // Extract YouTube video ID from URL
      final uri = Uri.parse(videoUrl);
      String? videoId;
      
      print('🌐 Host: ${uri.host}');
      
      if (uri.host.contains('youtube.com')) {
        videoId = uri.queryParameters['v'];
        print('📺 YouTube.com - Video ID: $videoId');
      } else if (uri.host.contains('youtu.be')) {
        videoId = uri.pathSegments.first;
        print('📺 Youtu.be - Video ID: $videoId');
      } else {
        print('❌ Not a YouTube URL: ${uri.host}');
      }
      
      if (videoId != null && videoId.isNotEmpty) {
        final thumbnailUrl = 'https://img.youtube.com/vi/$videoId/maxresdefault.jpg';
        print('✅ Generated thumbnail URL: $thumbnailUrl');
        return thumbnailUrl;
      }
    } catch (e) {
      print('❌ Error extracting YouTube thumbnail: $e');
    }
    print('❌ Returning empty thumbnail URL');
    return ''; // Return empty if not YouTube or extraction fails
  }

  // 🎬 Build Video Thumbnail Fallback (for non-YouTube videos)
  Widget _buildVideoThumbnailFallback(IntroVideoData video, bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColor.primaryBlue.withOpacity(0.8),
            AppColor.darkBlue.withOpacity(0.9),
            AppColor.primaryBlue.withOpacity(0.7),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Video icon pattern background
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: Center(
                child: Icon(
                  Icons.video_library,
                  size: isTablet ? 60 : 50,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Main content overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.4),
                ],
              ),
            ),
          ),
          // Video info display
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Video format indicator
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'VIDEO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 12 : 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              SizedBox(height: 8),
              // Duration placeholder (if available)
              if (video.description.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '▶ Preview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 10 : 8,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // 🎬 Build Intro Video Card
  Widget _buildIntroVideoCard(IntroVideoData video, bool isTablet) {
    final thumbnailHeight = isTablet ? 150.0 : 130.0; // 🔧 FIXED OVERFLOW!
    final infoHeight = isTablet ? 80.0 : 65.0; // 🔧 BALANCED SIZE!

    return Container(
      height: thumbnailHeight + infoHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video Thumbnail with actual image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              width: double.infinity,
              height: thumbnailHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Smart thumbnail system - YouTube or generated placeholder
                  Builder(
                    builder: (context) {
                      final youtubeThumbUrl = _getYoutubeThumbnail(video.getVideoUrl());
                      
                      if (youtubeThumbUrl.isNotEmpty) {
                        // YouTube thumbnail
                        return Image.network(
                          youtubeThumbUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print('❌ YouTube thumbnail failed, using fallback');
                            return _buildVideoThumbnailFallback(video, isTablet);
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColor.primaryBlue.withOpacity(0.3),
                                    AppColor.primaryBlue.withOpacity(0.5),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                        );
                      } else {
                        // Not YouTube - create custom thumbnail
                        return _buildVideoThumbnailFallback(video, isTablet);
                      }
                    },
                  ),
                  // Semi-transparent overlay for better text visibility
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                  // Video play icon (centered)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(isTablet ? 16 : 12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          size: isTablet ? 40 : 32,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // Video title overlay at bottom with better gradient
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.8),
                          ],
                        ),
                      ),
                      child: Text(
                        video.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 12 : 10,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 2,
                              color: Colors.black.withOpacity(0.5),
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  // Admin badge with better styling
                  if (video.isAdminContent)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade600,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'ADMIN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 10 : 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Video Info - Updated design with better overflow handling
          Container(
            height: infoHeight,
            padding: EdgeInsets.all(isTablet ? 12.0 : 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (video.subtitle.isNotEmpty) ...[
                        Flexible(
                          child: Text(
                            video.subtitle,
                            style: TextStyle(
                              fontSize: isTablet ? 12 : 10,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        SizedBox(height: 4),
                      ],
                      if (video.description.isNotEmpty)
                        Flexible(
                          child: Text(
                            video.description,
                            style: TextStyle(
                              fontSize: isTablet ? 11 : 9,
                              color: Colors.grey[500],
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: isTablet ? 2 : 1,
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_circle_outline,
                            color: AppColor.primaryBlue,
                            size: isTablet ? 16 : 14,
                          ),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Watch',
                              style: TextStyle(
                                fontSize: isTablet ? 12 : 10,
                                color: AppColor.primaryBlue,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔄 Build Shimmer for Intro Videos
  Widget _buildIntroVideoShimmer(bool isTablet) {
    final thumbnailHeight = isTablet ? 120.0 : 100.0;
    final infoHeight = isTablet ? 70.0 : 55.0;

    return Container(
      height: thumbnailHeight + infoHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: thumbnailHeight,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Container(
              height: infoHeight,
              padding: EdgeInsets.all(isTablet ? 12.0 : 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: isTablet ? 14 : 12,
                        width: double.infinity,
                        color: Colors.grey[300],
                      ),
                      if (isTablet) ...[
                        SizedBox(height: 4),
                        Container(
                          height: 10,
                          width: 120,
                          color: Colors.grey[300],
                        ),
                      ],
                    ],
                  ),
                  Container(
                    height: isTablet ? 10 : 9,
                    width: isTablet ? 80 : 60,
                    color: Colors.grey[300],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔄 Refresh video content based on current login status
  void _refreshVideoContent() async {
    bool loggedIn = await SharedPrefManager.instance.isUserLoggedIn;
    setState(() {
      isUserLoggedIn = loggedIn;
      if (loggedIn) {
        _videoStream = ApiServices.fetchAllVideosStream(showUserContent: true);
        print("🔄 Refreshed: Showing ALL videos (user logged in)");
      } else {
        _videoStream = ApiServices.fetchAllVideosStream(showUserContent: false);
        print("🔄 Refreshed: Showing ADMIN ONLY videos (user not logged in)");
      }
    });
  }

  // 🖼️ Get profile image for home screen with proper error handling
  ImageProvider _getHomeProfileImage() {
    // 🔧 Default fallback image
    const String defaultImage =
        'https://tse4.mm.bing.net/th?id=OIP.cEie_pmgXcu1Blpul3mrfgHaFj&pid=Api&P=0&h=180';

    if (image == null || image!.isEmpty) {
      print("🖼️ Home: No profile image found, using default");
      return NetworkImage(defaultImage);
    }

    String imageUrl;
    if (image!.startsWith('http')) {
      imageUrl = image!;
    } else {
      imageUrl = 'https://s1.gyanpith.com$image'; // 🔧 Fixed: Removed extra !
    }

    print("🖼️ Home: Loading profile image: $imageUrl");

    return NetworkImage(imageUrl);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/app_model/video_upload_model.dart';
import 'package:hobosworld/app_screen/profile_category/video_detail_screen.dart';
import 'package:hobosworld/app_screen/blog_video_detail_screen.dart';
import 'package:hobosworld/utils/color_app.dart';
import 'package:hobosworld/utils/sharedPrefManager.dart';
import 'package:shimmer/shimmer.dart';

class MyVideosScreen extends StatefulWidget {
  const MyVideosScreen({super.key});

  @override
  State<MyVideosScreen> createState() => _MyVideosScreenState();
}

class _MyVideosScreenState extends State<MyVideosScreen> {
  List<VideoData> userVideos = [];
  bool isLoading = true;
  String? errorMessage;
  String? userId;

  @override
  void initState() {
    super.initState();
    _initializeAndFetchVideos();
  }

  Future<void> _initializeAndFetchVideos() async {
    // Check if user is logged in by checking token
    final token = await SharedPrefManager.instance.getToken();
    if (token != null && token.isNotEmpty) {
      await _fetchUserVideos();
    } else {
      setState(() {
        isLoading = false;
        errorMessage = "User not logged in. Please login to view your videos.";
      });
    }
  }

  Future<void> _getUserId() async {
    try {
      String? fetchedUserId = await SharedPrefManager.instance.admin_id;
      setState(() {
        userId = fetchedUserId;
      });
      print("📱 Fetched User ID: $userId");
    } catch (e) {
      print("❌ Error fetching user ID: $e");
    }
  }

  Future<void> _fetchUserVideos() async {
    try {
      print("🎬 Fetching my videos using new API");
      List<VideoData> videos = await ApiServices.fetchMyVideos();
      setState(() {
        userVideos = videos;
        isLoading = false;
        errorMessage = null;
      });
      print("✅ Successfully fetched ${videos.length} user videos");
    } catch (e) {
      print("❌ Error fetching user videos: $e");
      setState(() {
        isLoading = false;
        errorMessage = "Failed to load videos: ${e.toString()}";
      });
    }
  }

  Future<void> _refreshVideos() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    await _fetchUserVideos();
  }

  void _confirmDelete(String videoId, String videoTitle) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("🗑️ Delete Video"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Are you sure you want to delete this video?"),
              SizedBox(height: 8),
              Text(
                '"$videoTitle"',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red[700],
                ),
              ),
              SizedBox(height: 8),
              Text(
                "This action cannot be undone.",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Delete", style: TextStyle(color: Colors.red)),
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
    print('🆆 My Videos Screen - Attempting to delete video ID: $videoId');

    try {
      bool isDeleted = await ApiServices.deleteVideo(videoId);
      if (isDeleted) {
        print('✅ Video deleted successfully from My Videos');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ Video deleted successfully"),
            backgroundColor: Colors.green,
          ),
        );
        // Refresh the list after deletion
        await _refreshVideos();
      } else {
        print('❌ Failed to delete video from My Videos');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Failed to delete video"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('❌ Error deleting video from My Videos: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "❌ Error: ${e.toString().replaceAll('Exception: ', '')}",
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
    }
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
    final crossAxisCount = _getCrossAxisCount(context);
    final horizontalPadding = _getResponsiveValue(context, 15.0, 40.0);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'My Videos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 24 : 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColor.primaryBlue,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshVideos,
            tooltip: "Refresh Videos",
          ),
        ],
      ),
      body: _buildBody(context, isTablet, crossAxisCount, horizontalPadding),
    );
  }

  Widget _buildBody(
    BuildContext context,
    bool isTablet,
    int crossAxisCount,
    double horizontalPadding,
  ) {
    if (isLoading) {
      return _buildShimmerLoading(context, crossAxisCount, isTablet);
    }

    if (errorMessage != null) {
      return _buildErrorState(context, isTablet);
    }

    if (userVideos.isEmpty) {
      return _buildEmptyState(context, isTablet);
    }

    return RefreshIndicator(
      onRefresh: _refreshVideos,
      color: AppColor.primaryBlue,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with count
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.video_library,
                      color: AppColor.primaryBlue,
                      size: isTablet ? 28 : 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'You have uploaded ${userVideos.length} video${userVideos.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              // Videos Grid
              StaggeredGrid.count(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: isTablet ? 16 : 10,
                crossAxisSpacing: isTablet ? 16 : 10,
                children: List.generate(userVideos.length, (index) {
                  final video = userVideos[index];
                  return GestureDetector(
                    onTap: () {
                      print('🎬 My Video tapped: ${video.title}');
                      print('🔗 Video URL: ${video.videoUrl}');

                      // Use BlogVideoDetailScreen for user's own uploaded videos
                      Get.to(
                        () => BlogVideoDetailScreen(
                          video: video,
                          isMyVideo: true,
                        ),
                        transition: Transition.fadeIn,
                      );
                    },
                    onLongPress: () {
                      String blogIdForDelete =
                          video.originalBlogId ?? video.id.toString();
                      _confirmDelete(blogIdForDelete, video.title);
                    },
                    child: _buildVideoCard(video, index, isTablet),
                  );
                }),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoCard(VideoData video, int index, bool isTablet) {
    // ⚖️ UNIFORM SIZE FOR ALL MY VIDEOS CARDS!
    final imageHeight = isTablet ? 220.0 : 160.0; // 🎯 SAME HEIGHT FOR ALL!

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
            offset: Offset(0, 2),
          ),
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
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryBlue,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: imageHeight,
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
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
              // Play button overlay
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(12),
                child: Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: isTablet ? 40 : 30,
                ),
              ),
              // Delete button (top right)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    String blogIdForDelete =
                        video.originalBlogId ?? video.id.toString();
                    _confirmDelete(blogIdForDelete, video.title);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: isTablet ? 20 : 16,
                    ),
                  ),
                ),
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
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  video.description.isEmpty
                      ? 'No description'
                      : video.description,
                  style: TextStyle(
                    fontSize: isTablet ? 14 : 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 40 : 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_library_outlined,
              size: isTablet ? 120 : 100,
              color: Colors.grey[400],
            ),
            SizedBox(height: isTablet ? 24 : 16),
            Text(
              'No Videos Uploaded Yet',
              style: TextStyle(
                fontSize: isTablet ? 28 : 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: isTablet ? 12 : 8),
            Text(
              'You haven\'t uploaded any videos yet.\nStart creating and sharing your vlogs!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            SizedBox(height: isTablet ? 32 : 24),
            ElevatedButton.icon(
              onPressed: () {
                Get.back(); // Go back to profile
                // Navigate to upload screen
                Get.toNamed('/upload-vlog');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryBlue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 32 : 24,
                  vertical: isTablet ? 16 : 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              icon: Icon(Icons.video_call, size: isTablet ? 24 : 20),
              label: Text(
                'Upload Your First Video',
                style: TextStyle(
                  fontSize: isTablet ? 18 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 40 : 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 80 : 64,
              color: Colors.red[300],
            ),
            SizedBox(height: isTablet ? 24 : 16),
            Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: isTablet ? 24 : 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: isTablet ? 12 : 8),
            Text(
              errorMessage ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: isTablet ? 32 : 24),
            ElevatedButton.icon(
              onPressed: _refreshVideos,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryBlue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 32 : 24,
                  vertical: isTablet ? 16 : 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              icon: Icon(Icons.refresh, size: isTablet ? 24 : 20),
              label: Text(
                'Try Again',
                style: TextStyle(
                  fontSize: isTablet ? 18 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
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
        child: Column(
          children: [
            // Header shimmer
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 16),
            // Grid shimmer
            StaggeredGrid.count(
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
          ],
        ),
      ),
    );
  }
}

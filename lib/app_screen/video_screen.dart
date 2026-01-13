import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/app_screen/profile_category/video_detail_screen.dart';
import 'package:hobosworld/utils/color_app.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shimmer/shimmer.dart';

import '../app_model/video_upload_model.dart';

class video_screen extends StatefulWidget {
  const video_screen({super.key});

  @override
  State<video_screen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<video_screen> {
  late Stream<List<VideoData>> _videoStream;

  @override
  void initState() {
    super.initState();
    _videoStream = ApiServices.fetchTripVideoStream();
  }

  // Get responsive cross axis count based on screen width
  int _getCrossAxisCount(double width) {
    if (width > 1000) {
      return 4; // Large tablets/iPad Pro landscape
    } else if (width > 700) {
      return 3; // iPad Air/standard tablets
    } else if (width > 500) {
      return 2; // Large phones/small tablets
    } else {
      return 2; // Phones
    }
  }

  // Get responsive spacing
  double _getSpacing(double width) {
    if (width > 700) {
      return 20.0; // Tablets
    } else {
      return 16.0; // Phones
    }
  }

  // Get responsive padding
  EdgeInsets _getContainerPadding(double width) {
    if (width > 700) {
      return const EdgeInsets.all(24.0); // Tablets
    } else {
      return const EdgeInsets.all(16.0); // Phones
    }
  }

  // Get responsive image height
  double _getImageHeight(double width, int index) {
    double baseHeight = (index % 2 == 0) ? 160 : 200;
    if (width > 700) {
      return baseHeight * 1.2; // 20% larger on tablets
    }
    return baseHeight;
  }

  void _confirmDelete(String videoId) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 700;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Delete Video",
            style: TextStyle(
              fontSize: isTablet ? 22 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Are you sure you want to delete this video?",
            style: TextStyle(fontSize: isTablet ? 18 : 16),
          ),
          actions: [
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(fontSize: isTablet ? 18 : 16),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                "Delete",
                style: TextStyle(
                  fontSize: isTablet ? 18 : 16,
                  color: Colors.red,
                ),
              ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Video deleted successfully")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete video: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final crossAxisCount = _getCrossAxisCount(screenWidth);
    final spacing = _getSpacing(screenWidth);
    final containerPadding = _getContainerPadding(screenWidth);
    final isTablet = screenWidth > 700;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'All Videos',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 24 : 20,
          ),
        ),
        backgroundColor: AppColor.buttonBlue,
        elevation: 4,
      ),
      body: StreamBuilder<List<VideoData>>(
        stream: _videoStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading(screenWidth, crossAxisCount, spacing, containerPadding);
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 32.0 : 16.0),
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: isTablet ? 18 : 16),
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No videos found",
                style: TextStyle(fontSize: isTablet ? 20 : 16),
              ),
            );
          }

          final videos = snapshot.data!;
          return SingleChildScrollView(
            padding: containerPadding,
            child: StaggeredGrid.count(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              children: List.generate(videos.length, (index) {
                final video = videos[index];
                final imageHeight = _getImageHeight(screenWidth, index);

                return GestureDetector(
                  onTap: () {
                    Get.to(
                      DetailScreen(
                        videoId: video.id,
                        title: video.title,
                      ),
                      transition: Transition.fadeIn,
                    );
                  },
                  onLongPress: () {
                    _confirmDelete(video.id.toString());
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: isTablet ? 8 : 6,
                          offset: Offset(0, isTablet ? 4 : 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail with overlay
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(isTablet ? 20 : 16),
                              ),
                              child: Image.network(
                                video.imgThumnail,
                                height: imageHeight,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return Container(
                                    height: imageHeight,
                                    alignment: Alignment.center,
                                    child: CircularProgressIndicator(
                                      strokeWidth: isTablet ? 3 : 2,
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: imageHeight,
                                    color: Colors.grey.shade300,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.broken_image,
                                      size: isTablet ? 56 : 40,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              ),
                            ),
                            // Gradient Overlay
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(isTablet ? 20 : 16),
                                  ),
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
                            ),
                            // Play Icon
                            Positioned.fill(
                              child: Center(
                                child: Icon(
                                  Icons.play_circle_fill,
                                  color: Colors.white,
                                  size: isTablet ? 64 : 48,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Video Info
                        Padding(
                          padding: EdgeInsets.all(isTablet ? 16 : 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video.title,
                                style: TextStyle(
                                  fontSize: isTablet ? 18 : 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: isTablet ? 10 : 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: isTablet ? 16 : 14,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(width: isTablet ? 6 : 4),
                                  Text(
                                    "2 min",
                                    style: TextStyle(
                                      fontSize: isTablet ? 14 : 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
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
          );
        },
      ),
    );
  }

  Widget _buildShimmerLoading(
    double screenWidth,
    int crossAxisCount,
    double spacing,
    EdgeInsets padding,
  ) {
    final isTablet = screenWidth > 700;
    final shimmerItemCount = crossAxisCount * 3; // 3 rows

    return SingleChildScrollView(
      child: Padding(
        padding: padding,
        child: StaggeredGrid.count(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          children: List.generate(shimmerItemCount, (index) {
            final imageHeight = _getImageHeight(screenWidth, index);

            return Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(isTablet ? 20 : 12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: isTablet ? 6 : 4,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: imageHeight,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(isTablet ? 20 : 12),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(isTablet ? 16 : 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: isTablet ? 18 : 16,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          SizedBox(height: isTablet ? 10 : 6),
                          Container(
                            height: isTablet ? 16 : 12,
                            width: isTablet ? 120 : 100,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          SizedBox(height: isTablet ? 8 : 4),
                          Container(
                            height: isTablet ? 14 : 12,
                            width: isTablet ? 80 : 60,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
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
}
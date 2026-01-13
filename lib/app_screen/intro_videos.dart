import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../app_api/api_services.dart';
import '../app_model/intro_videos_model.dart';
import '../app_screen/intro_video_detail_screen.dart';
import '../utils/color_app.dart';

class intro_videos extends StatefulWidget {
  const intro_videos({super.key});

  @override
  State<intro_videos> createState() => _intro_videosState();
}

class _intro_videosState extends State<intro_videos> {
  late Future<IntroVideosModel?> futureIntroVideos;

  @override
  void initState() {
    super.initState();
    // Show all intro videos (admin + user videos)
    futureIntroVideos = ApiServices.fetchIntroVideos(adminOnly: false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    // Responsive values
    final horizontalPadding = isTablet ? size.width * 0.1 : 10.0;
    final cardMargin = isTablet ? 16.0 : 10.0;
    final borderRadius = isTablet ? 20.0 : 15.0;
    final titleFontSize = isTablet ? 20.0 : 16.0;
    final buttonFontSize = isTablet ? 16.0 : 14.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: isTablet ? 28 : 24,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Intro Video',
          style: TextStyle(
            color: Colors.white,
            fontSize: isTablet ? 22 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColor.buttonBlue,
        elevation: 2,
        centerTitle: isTablet ? true : false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              SizedBox(height: isTablet ? 20 : 10),
              FutureBuilder<IntroVideosModel?>(
                future: futureIntroVideos,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return buildShimmerLoading(
                      isTablet,
                      cardMargin,
                      borderRadius,
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(isTablet ? 40 : 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: isTablet ? 80 : 60,
                              color: Colors.red[300],
                            ),
                            SizedBox(height: isTablet ? 20 : 16),
                            Text(
                              "Error: ${snapshot.error}",
                              style: TextStyle(
                                fontSize: isTablet ? 18 : 16,
                                color: Colors.red[700],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  } else if (!snapshot.hasData ||
                      snapshot.data?.data == null ||
                      snapshot.data!.data.isEmpty) {
                    return buildNoVideosFound(isTablet);
                  } else {
                    final videoList = snapshot.data!.data;
                    return ListView.builder(
                      itemCount: videoList.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final video = videoList[index];
                        return GestureDetector(
                          onTap: () {
                            debugPrint(
                              "🎬 Navigating to detail screen for: ${video.title}",
                            );
                            // Navigate to full detail screen
                            Get.to(
                              () => IntroVideoDetailScreen(
                                video: video,
                                allVideos: videoList,
                                currentIndex: index,
                              ),
                              transition: Transition.fadeIn,
                            );
                          },
                          child: Card(
                            margin: EdgeInsets.symmetric(vertical: cardMargin),
                            elevation: isTablet ? 4 : 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(borderRadius),
                            ),
                            child: Column(
                              children: [
                                // Video Player Section
                                ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(borderRadius),
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: VideoPlayerWidget(
                                      videoUrl: video.getVideoUrl(),
                                    ),
                                  ),
                                ),
                                // Video Details Section
                                Container(
                                  padding: EdgeInsets.all(
                                    isTablet ? 20.0 : 12.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.vertical(
                                      bottom: Radius.circular(borderRadius),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: isTablet ? 6 : 5,
                                        spreadRadius: isTablet ? 3 : 2,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              video.title,
                                              style: TextStyle(
                                                fontSize: titleFontSize,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                                height: 1.3,
                                              ),
                                              maxLines: isTablet ? 3 : 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (video.subtitle.isNotEmpty) ...[
                                              SizedBox(height: 4),
                                              Text(
                                                video.subtitle,
                                                style: TextStyle(
                                                  fontSize: titleFontSize - 2,
                                                  color: Colors.grey[600],
                                                  height: 1.2,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                            // Admin badge
                                            if (video.isAdminContent) ...[
                                              SizedBox(height: 4),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  'ADMIN CONTENT',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: isTablet ? 10 : 8,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            SizedBox(height: isTablet ? 8 : 5),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: isTablet ? 12 : 8),
                                      Flexible(
                                        flex: 1,
                                        child: GestureDetector(
                                          onTap: () {
                                            debugPrint(
                                              "📋 Navigating to detail screen for: ${video.title}",
                                            );
                                            // Navigate to full detail screen
                                            Get.to(
                                              () => IntroVideoDetailScreen(
                                                video: video,
                                                allVideos: videoList,
                                                currentIndex: index,
                                              ),
                                              transition: Transition.fadeIn,
                                            );
                                          },
                                          child: Container(
                                            constraints: BoxConstraints(
                                              maxWidth: isTablet ? 120 : 100,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: isTablet ? 14 : 10,
                                              vertical: isTablet ? 10 : 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColor.darkBlue,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    isTablet ? 12 : 10,
                                                  ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColor.darkBlue
                                                      .withOpacity(0.3),
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    'Details',
                                                    style: TextStyle(
                                                      fontSize: buttonFontSize,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: isTablet ? 6 : 4,
                                                ),
                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  color: Colors.white,
                                                  size: isTablet ? 14 : 12,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
              SizedBox(height: isTablet ? 40 : 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildShimmerLoading(
    bool isTablet,
    double cardMargin,
    double borderRadius,
  ) {
    return ListView.builder(
      itemCount: 5,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Card(
          margin: EdgeInsets.symmetric(vertical: cardMargin),
          elevation: isTablet ? 4 : 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Column(
            children: [
              // Video shimmer
              ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(borderRadius),
                ),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              // Details shimmer
              Container(
                padding: EdgeInsets.all(isTablet ? 20.0 : 12.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(borderRadius),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: isTablet ? 6 : 5,
                      spreadRadius: isTablet ? 3 : 2,
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(
                              height: isTablet ? 20 : 16,
                              width: double.infinity,
                              color: Colors.white,
                              margin: EdgeInsets.only(bottom: 8),
                            ),
                          ),
                          Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(
                              height: isTablet ? 16 : 12,
                              width: isTablet ? 200 : 150,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isTablet ? 16 : 12),
                    Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        height: isTablet ? 44 : 36,
                        width: isTablet ? 120 : 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            isTablet ? 12 : 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildNoVideosFound(bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 60 : 40,
          horizontal: isTablet ? 40 : 20,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_library_outlined,
              size: isTablet ? 120 : 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: isTablet ? 30 : 20),
            Text(
              'No videos found.',
              style: TextStyle(
                fontSize: isTablet ? 24 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isTablet ? 12 : 8),
            Text(
              'Check back later for new content!',
              style: TextStyle(
                fontSize: isTablet ? 18 : 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Video Player Widget for MP4 files
class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: false,
        looping: false,
        aspectRatio: 16 / 9,
        materialProgressColors: ChewieProgressColors(
          playedColor: Colors.amber,
          handleColor: Colors.amberAccent,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.grey[300]!,
        ),
        placeholder: Container(
          color: Colors.black,
          child: Center(child: CircularProgressIndicator(color: Colors.amber)),
        ),
        errorBuilder: (context, errorMessage) {
          return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.red[300], size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Error loading video',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    errorMessage,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.red[300], size: 48),
              SizedBox(height: 16),
              Text(
                'Error loading video',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _errorMessage,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        color: Colors.black,
        child: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    return Chewie(controller: _chewieController!);
  }
}

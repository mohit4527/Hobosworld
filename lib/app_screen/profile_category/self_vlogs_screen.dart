import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/utils/color_app.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import '../../app_model/video_upload_model.dart';

class VideoScreen extends StatefulWidget {
  final String userId;
  const VideoScreen({super.key, required this.userId});

  @override
  _VideoScreenState createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late Future<List<VideoData>> futureVideos;

  @override
  void initState() {
    super.initState();
    futureVideos = ApiServices.fetchSelfVideo(widget.userId);
  }

  // Get responsive cross axis count for grid
  int _getCrossAxisCount(double width) {
    if (width > 1200) return 3;
    if (width > 800) return 2;
    if (width > 600) return 2;
    return 1;
  }

  // Get responsive card height
  double _getCardHeight(double width) {
    if (width > 1200) return 220;
    if (width > 800) return 200;
    return 200;
  }

  // Get responsive padding
  double _getPadding(double width) {
    if (width > 1200) return 16;
    if (width > 800) return 12;
    return 10;
  }

  // Get responsive font sizes
  double _getFontSize(double width, {bool isTitle = false}) {
    if (isTitle) {
      if (width > 1200) return 22;
      if (width > 800) return 20;
      return 18;
    }
    if (width > 1200) return 18;
    if (width > 800) return 17;
    return 16;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(screenWidth);
    final cardHeight = _getCardHeight(screenWidth);
    final padding = _getPadding(screenWidth);
    final titleFontSize = _getFontSize(screenWidth, isTitle: true);
    final normalFontSize = _getFontSize(screenWidth);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.buttonBlue,
        title: Text(
          'My Videos',
          style: TextStyle(color: Colors.white, fontSize: titleFontSize),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<List<VideoData>>(
          future: futureVideos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return buildShimmerLoading(
                screenWidth,
                crossAxisCount,
                cardHeight,
                padding,
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(padding * 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: screenWidth > 800 ? 80 : 60,
                        color: Colors.red,
                      ),
                      SizedBox(height: padding * 2),
                      Text(
                        "Error: ${snapshot.error}",
                        style: TextStyle(fontSize: normalFontSize),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return buildNoVideosFound(context, screenWidth);
            } else {
              final videoList = snapshot.data!;

              // Use GridView for tablets/iPads, ListView for phones
              if (crossAxisCount > 1) {
                return GridView.builder(
                  padding: EdgeInsets.all(padding),
                  physics: BouncingScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: screenWidth > 800 ? 1.4 : 1.5,
                    crossAxisSpacing: padding,
                    mainAxisSpacing: padding,
                  ),
                  itemCount: videoList.length,
                  itemBuilder: (context, index) {
                    return buildVideoCard(
                      context,
                      videoList[index],
                      screenWidth,
                      cardHeight,
                      normalFontSize,
                    );
                  },
                );
              } else {
                return ListView.builder(
                  padding: EdgeInsets.all(padding),
                  physics: BouncingScrollPhysics(),
                  itemCount: videoList.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: padding),
                      child: buildVideoCard(
                        context,
                        videoList[index],
                        screenWidth,
                        cardHeight,
                        normalFontSize,
                      ),
                    );
                  },
                );
              }
            }
          },
        ),
      ),
    );
  }

  Widget buildVideoCard(
    BuildContext context,
    VideoData video,
    double screenWidth,
    double cardHeight,
    double fontSize,
  ) {
    return GestureDetector(
      onTap: () {
        Get.to(() => VideoDetailPage(video: video));
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              // Video thumbnail
              Image.network(
                video.imgThumnail,
                height: cardHeight,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: cardHeight,
                    color: Colors.grey[300],
                    child: Center(
                      child: CircularProgressIndicator(
                        value:
                            loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: cardHeight,
                    color: Colors.grey[300],
                    child: Icon(
                      Icons.error,
                      size: screenWidth > 800 ? 60 : 48,
                      color: Colors.red,
                    ),
                  );
                },
              ),

              // Play button overlay
              Positioned.fill(
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.3),
                    ),
                    padding: EdgeInsets.all(screenWidth > 800 ? 12 : 8),
                    child: Icon(
                      Icons.play_arrow,
                      size: screenWidth > 800 ? 48 : 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Title gradient overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.black.withOpacity(0.6),
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth > 800 ? 16 : 12,
                    vertical: screenWidth > 800 ? 12 : 10,
                  ),
                  child: Text(
                    video.title,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VideoView extends StatefulWidget {
  final String videoUrl;
  const VideoView({super.key, required this.videoUrl});

  @override
  _VideoViewState createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _initializeVideoPlayerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(height: 200, color: Colors.white),
          );
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else {
          return AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          );
        }
      },
    );
  }
}

class VideoDetailPage extends StatefulWidget {
  final VideoData video;
  const VideoDetailPage({super.key, required this.video});

  @override
  _VideoDetailPageState createState() => _VideoDetailPageState();
}

class _VideoDetailPageState extends State<VideoDetailPage> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.video.videoUrl),
      )
      ..initialize()
          .then((_) {
            setState(() {
              _isInitialized = true;
            });
            _controller.play();
          })
          .catchError((error) {
            print('Video player initialization error: $error');
            setState(() {
              _isInitialized = false;
            });
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _toggleFullScreen() {
    if (MediaQuery.of(context).orientation == Orientation.portrait) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar:
          isLandscape
              ? null
              : AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            return Stack(
              children: [
                // Video Player
                Center(
                  child:
                      _isInitialized
                          ? AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: VideoPlayer(_controller),
                          )
                          : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: Colors.white),
                              SizedBox(height: 16),
                              Text(
                                'Loading video...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth > 800 ? 18 : 16,
                                ),
                              ),
                            ],
                          ),
                ),

                // Controls overlay
                if (_isInitialized)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _controller.value.isPlaying
                              ? _controller.pause()
                              : _controller.play();
                        });
                      },
                      child: Container(
                        color: Colors.transparent,
                        child: Center(
                          child: AnimatedOpacity(
                            opacity: _controller.value.isPlaying ? 0.0 : 1.0,
                            duration: Duration(milliseconds: 300),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withOpacity(0.5),
                              ),
                              padding: EdgeInsets.all(
                                screenWidth > 800 ? 20 : 16,
                              ),
                              child: Icon(
                                Icons.play_arrow,
                                size: screenWidth > 800 ? 64 : 48,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Bottom controls
                if (_isInitialized && orientation == Orientation.portrait)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Play/Pause button
                        FloatingActionButton(
                          backgroundColor: Colors.blueGrey,
                          heroTag: 'play_pause',
                          onPressed: () {
                            setState(() {
                              _controller.value.isPlaying
                                  ? _controller.pause()
                                  : _controller.play();
                            });
                          },
                          child: Icon(
                            _controller.value.isPlaying
                                ? Icons.pause
                                : Icons.play_arrow,
                            color: Colors.white,
                            size: screenWidth > 800 ? 32 : 28,
                          ),
                        ),

                        // Fullscreen button
                        FloatingActionButton(
                          backgroundColor: Colors.blueGrey,
                          heroTag: 'fullscreen',
                          onPressed: _toggleFullScreen,
                          child: Icon(
                            Icons.fullscreen,
                            color: Colors.white,
                            size: screenWidth > 800 ? 32 : 28,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Landscape back button
                if (isLandscape)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: screenWidth > 800 ? 32 : 28,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Shimmer loading widget
Widget buildShimmerLoading(
  double screenWidth,
  int crossAxisCount,
  double cardHeight,
  double padding,
) {
  if (crossAxisCount > 1) {
    return GridView.builder(
      padding: EdgeInsets.all(padding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: screenWidth > 800 ? 1.4 : 1.5,
        crossAxisSpacing: padding,
        mainAxisSpacing: padding,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return buildShimmerCard(cardHeight, screenWidth);
      },
    );
  } else {
    return ListView.builder(
      padding: EdgeInsets.all(padding),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: padding),
          child: buildShimmerCard(cardHeight, screenWidth),
        );
      },
    );
  }
}

Widget buildShimmerCard(double height, double screenWidth) {
  return Card(
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(height: height, color: Colors.white),
      ),
    ),
  );
}

// No videos found widget
Widget buildNoVideosFound(BuildContext context, double screenWidth) {
  return Center(
    child: SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: screenWidth > 800 ? 40 : 20,
          horizontal: screenWidth > 800 ? 60 : 20,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: screenWidth > 800 ? 400 : 300,
              ),
              child: Lottie.asset(
                'assets/json/not_found.json',
                height: screenWidth > 800 ? 350 : 300,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: screenWidth > 800 ? 30 : 20),
            Text(
              'No videos found.',
              style: TextStyle(
                fontSize: screenWidth > 800 ? 22 : 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenWidth > 800 ? 12 : 8),
            Text(
              'Upload your first video to get started!',
              style: TextStyle(
                fontSize: screenWidth > 800 ? 16 : 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

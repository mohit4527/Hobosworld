import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../app_model/intro_videos_model.dart';
import '../utils/color_app.dart';

class IntroVideoDetailScreen extends StatefulWidget {
  final IntroVideoData video;
  final List<IntroVideoData> allVideos;
  final int currentIndex;

  const IntroVideoDetailScreen({
    super.key,
    required this.video,
    required this.allVideos,
    required this.currentIndex,
  });

  @override
  State<IntroVideoDetailScreen> createState() => _IntroVideoDetailScreenState();
}

class _IntroVideoDetailScreenState extends State<IntroVideoDetailScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  int _currentVideoIndex = 0;
  late List<IntroVideoData> _videos;

  @override
  void initState() {
    super.initState();
    _videos = widget.allVideos;
    _currentVideoIndex = widget.currentIndex;
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      setState(() {
        _isInitialized = false;
        _hasError = false;
      });

      final currentVideo = _videos[_currentVideoIndex];
      print("🎬 Initializing video player for: ${currentVideo.title}");
      print("🔗 Video path: ${currentVideo.video}");

      // Use the getVideoUrl method to get full URL
      String videoUrl = currentVideo.getVideoUrl();

      print("🌐 Full video URL: $videoUrl");

      if (videoUrl.isEmpty || currentVideo.video.isEmpty) {
        throw Exception('Video URL is empty or invalid');
      }

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
      );
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        aspectRatio: 16 / 9,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColor.primaryBlue,
          handleColor: AppColor.primaryBlue,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.grey[300]!,
        ),
        placeholder: Container(
          color: Colors.black,
          child: Center(
            child: CircularProgressIndicator(color: AppColor.primaryBlue),
          ),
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
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      );

      setState(() {
        _isInitialized = true;
        _hasError = false;
      });

      print("✅ Video player initialized successfully");
    } catch (e) {
      print("❌ Error initializing video player: $e");
      setState(() {
        _isInitialized = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  void _playNextVideo() {
    if (_currentVideoIndex < _videos.length - 1) {
      setState(() {
        _currentVideoIndex++;
      });
      _disposePlayer();
      _initializePlayer();
    }
  }

  void _playPreviousVideo() {
    if (_currentVideoIndex > 0) {
      setState(() {
        _currentVideoIndex--;
      });
      _disposePlayer();
      _initializePlayer();
    }
  }

  void _disposePlayer() {
    _chewieController?.dispose();
    _videoPlayerController.dispose();
  }

  @override
  void dispose() {
    _disposePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final currentVideo = _videos[_currentVideoIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          currentVideo.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: isTablet ? 20 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (currentVideo.isAdminContent)
            Container(
              margin: EdgeInsets.only(right: 16, top: 12, bottom: 12),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'ADMIN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Video Player Section
          Container(
            width: double.infinity,
            height: isTablet ? 400 : 250,
            color: Colors.black,
            child: _buildVideoPlayer(),
          ),

          // Video Controls
          if (_videos.length > 1)
            Container(
              color: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed:
                        _currentVideoIndex > 0 ? _playPreviousVideo : null,
                    icon: Icon(Icons.skip_previous, size: 20),
                    label: Text('Previous'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                  Text(
                    '${_currentVideoIndex + 1} of ${_videos.length}',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  ElevatedButton.icon(
                    onPressed:
                        _currentVideoIndex < _videos.length - 1
                            ? _playNextVideo
                            : null,
                    icon: Icon(Icons.skip_next, size: 20),
                    label: Text('Next'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Video Details Section
          Expanded(
            child: Container(
              color: Colors.white,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isTablet ? 24 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      currentVideo.title,
                      style: TextStyle(
                        fontSize: isTablet ? 24 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    if (currentVideo.subtitle.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Text(
                        currentVideo.subtitle,
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],

                    SizedBox(height: 16),

                    // Description Section
                    if (currentVideo.description.isNotEmpty) ...[
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        currentVideo.description,
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 24),
                    ],

                    // Other Videos Section
                    if (_videos.length > 1) ...[
                      Text(
                        'Other Intro Videos',
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 12),
                      ...List.generate(_videos.length, (index) {
                        if (index == _currentVideoIndex)
                          return SizedBox.shrink();
                        final video = _videos[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _currentVideoIndex = index;
                            });
                            _disposePlayer();
                            _initializePlayer();
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColor.primaryBlue.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.play_arrow,
                                    color: AppColor.primaryBlue,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        video.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (video.subtitle.isNotEmpty)
                                        Text(
                                          video.subtitle,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                    ],
                                  ),
                                ),
                                if (video.isAdminContent)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'ADMIN',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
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
                'Failed to load video',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              SizedBox(height: 8),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _errorMessage,
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializePlayer,
                child: Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized || _chewieController == null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColor.primaryBlue),
              SizedBox(height: 16),
              Text('Loading video...', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );
    }

    return Chewie(controller: _chewieController!);
  }
}

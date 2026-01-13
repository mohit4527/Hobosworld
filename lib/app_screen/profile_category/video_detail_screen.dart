import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:hobosworld/app_api/api_services.dart';
import '../../app_model/video_upload_model.dart';
import '../../utils/color_app.dart';

class DetailScreen extends StatefulWidget {
  final int videoId;
  final String title;

  const DetailScreen({super.key, required this.videoId, required this.title});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<VideoData> _futureVideoData;
  VideoPlayerController? _controller;
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  VideoData? videoDetails;

  @override
  void initState() {
    super.initState();
    print('🎬 DetailScreen: Initializing for videoId: ${widget.videoId}');
    _futureVideoData = ApiServices.fetchdetailallvideo(widget.videoId);
    _futureVideoData
        .then((videoData) {
          print('✅ DetailScreen: Video data fetched successfully');
          print('🔗 Video URL: ${videoData.videoUrl}');
          videoDetails = videoData;

          if (videoData.videoUrl.isNotEmpty) {
            _controller = VideoPlayerController.networkUrl(
                Uri.parse(videoData.videoUrl),
              )
              ..initialize()
                  .then((_) {
                    if (mounted) {
                      setState(() {
                        isLoading = false;
                      });
                    }
                    print('✅ DetailScreen: Video player initialized');
                  })
                  .catchError((error) {
                    print(
                      '❌ DetailScreen: Video player initialization failed: $error',
                    );
                    if (mounted) {
                      setState(() {
                        isLoading = false;
                        hasError = true;
                        errorMessage = 'Failed to load video player';
                      });
                    }
                  });
          } else {
            print('❌ DetailScreen: Empty video URL');
            if (mounted) {
              setState(() {
                isLoading = false;
                hasError = true;
                errorMessage = 'Video URL is empty';
              });
            }
          }
        })
        .catchError((error) {
          print('❌ DetailScreen: API error: $error');
          if (mounted) {
            setState(() {
              isLoading = false;
              hasError = true;
              errorMessage = 'Failed to load video details';
              videoDetails = null;
            });
          }
        });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _showReportDialog(BuildContext context, bool isTablet, VideoData video) {
    // Map UI labels to API enum values
    final Map<String, String> reportReasons = {
      'Sexual Content': 'sexual',
      'Violence or Harmful Content': 'violence',
      'Harassment or Bullying': 'harassment',
      'Hate Speech': 'hate',
      'Spam or Misleading': 'spam',
      'Copyright Infringement': 'copyright',
      'Other': 'other',
    };

    String? selectedReason;
    final TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.flag, color: Colors.red, size: isTablet ? 28 : 24),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Why are you reporting this video?',
                      style: TextStyle(
                        fontSize: isTablet ? 16 : 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      child: SingleChildScrollView(
                        child: Column(
                          children:
                              reportReasons.keys.map((reasonLabel) {
                                return RadioListTile<String>(
                                  title: Text(
                                    reasonLabel,
                                    style: TextStyle(
                                      fontSize: isTablet ? 14 : 12,
                                    ),
                                  ),
                                  value: reasonLabel,
                                  groupValue: selectedReason,
                                  onChanged: (String? value) {
                                    setState(() {
                                      selectedReason = value;
                                    });
                                  },
                                  activeColor: AppColor.primaryBlue,
                                  dense: true,
                                );
                              }).toList(),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Additional Comments (Optional):',
                      style: TextStyle(
                        fontSize: isTablet ? 16 : 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Provide more details...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColor.primaryBlue),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: isTablet ? 16 : 14,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      selectedReason != null
                          ? () {
                            _submitReport(
                              selectedReason!,
                              commentController.text.trim(),
                              video,
                            );
                            Navigator.of(context).pop();
                          }
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Submit Report',
                    style: TextStyle(
                      fontSize: isTablet ? 16 : 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _submitReport(
    String reasonLabel,
    String comment,
    VideoData video,
  ) async {
    try {
      // Map UI label to API enum value
      final Map<String, String> reasonMap = {
        'Sexual Content': 'sexual',
        'Violence or Harmful Content': 'violence',
        'Harassment or Bullying': 'harassment',
        'Hate Speech': 'hate',
        'Spam or Misleading': 'spam',
        'Copyright Infringement': 'copyright',
        'Other': 'other',
      };

      final String apiReason = reasonMap[reasonLabel] ?? 'other';
      final String details =
          comment.isNotEmpty ? comment : 'No additional details provided';

      print('🚨 Submitting report for video: ${video.id}');
      print('📝 Reason: $reasonLabel -> $apiReason');
      print('💬 Details: $details');

      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('Submitting report...'),
            ],
          ),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );

      // Call API
      bool success = await ApiServices.reportVideo(
        video.id.toString(),
        apiReason,
        details,
      );

      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Report submitted successfully. Thank you for helping keep our community safe.',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ Error submitting report: $e');

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Failed to submit report: ${e.toString()}',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Responsive values
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    final screenWidth = size.width;

    // Responsive padding
    final horizontalPadding = isTablet ? screenWidth * 0.08 : 20.0;
    final verticalPadding = isTablet ? 32.0 : 24.0;

    // Responsive sizes
    final videoPlayerMaxWidth = isTablet ? 800.0 : screenWidth;
    final buttonSize = isTablet ? 64.0 : 54.0;
    final buttonPadding = isTablet ? 18.0 : 16.0;
    final titleFontSize = isTablet ? 28.0 : 24.0;
    final descriptionFontSize = isTablet ? 18.0 : 16.0;
    final borderRadius = isTablet ? 24.0 : 20.0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryBlue,
        title: Text(
          widget.title,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 22 : 20,
          ),
        ),
        elevation: 5,
        centerTitle: true,
      ),
      body:
          isLoading
              ? Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColor.primaryBlue,
                ),
              )
              : (hasError || videoDetails == null)
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: isTablet ? 64 : 48,
                      color: Colors.redAccent,
                    ),
                    SizedBox(height: 16),
                    Text(
                      errorMessage.isNotEmpty
                          ? errorMessage
                          : 'Failed to load video details',
                      style: TextStyle(
                        fontSize: isTablet ? 20 : 18,
                        color: Colors.redAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryBlue,
                      ),
                      child: Text(
                        'Go Back',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
              : SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isTablet ? 1000 : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Video Player - Centered on tablet
                        Center(
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: videoPlayerMaxWidth,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(borderRadius),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: isTablet ? 16 : 12,
                                  offset: Offset(0, isTablet ? 8 : 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(borderRadius),
                              child:
                                  (_controller != null &&
                                          _controller!.value.isInitialized)
                                      ? AspectRatio(
                                        aspectRatio:
                                            _controller!.value.aspectRatio,
                                        child: VideoPlayer(_controller!),
                                      )
                                      : Container(
                                        height: isTablet ? 300 : 240,
                                        color: Colors.black,
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: AppColor.primaryBlue,
                                          ),
                                        ),
                                      ),
                            ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 24 : 18),

                        // Play/Pause Button - Centered
                        Center(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(50),
                            onTap: () {
                              if (_controller != null) {
                                setState(() {
                                  _controller!.value.isPlaying
                                      ? _controller!.pause()
                                      : _controller!.play();
                                });
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColor.primaryBlue.withOpacity(0.85),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColor.primaryBlue.withOpacity(
                                      0.6,
                                    ),
                                    blurRadius: isTablet ? 16 : 12,
                                    offset: Offset(0, isTablet ? 6 : 4),
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(buttonPadding),
                              child: Icon(
                                (_controller?.value.isPlaying ?? false)
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_fill,
                                color: Colors.white,
                                size: buttonSize,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: isTablet ? 36 : 28),

                        // Title - Responsive font and padding
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 20 : 0,
                          ),
                          child: Text(
                            videoDetails!.title,
                            style: TextStyle(
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                              height: 1.3,
                            ),
                          ),
                        ),

                        SizedBox(height: isTablet ? 18 : 14),

                        // Description - Responsive font and padding
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 20 : 0,
                          ),
                          child: Text(
                            videoDetails!.description,
                            style: TextStyle(
                              fontSize: descriptionFontSize,
                              color: Colors.grey[800],
                              height: 1.6,
                            ),
                          ),
                        ),

                        SizedBox(height: isTablet ? 24 : 18),

                        // Report Button
                        if (videoDetails != null)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 20 : 0,
                            ),
                            child: ElevatedButton.icon(
                              onPressed:
                                  () => _showReportDialog(
                                    context,
                                    isTablet,
                                    videoDetails!,
                                  ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[50],
                                foregroundColor: Colors.red[700],
                                side: BorderSide(color: Colors.red[300]!),
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 24 : 16,
                                  vertical: isTablet ? 16 : 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              icon: Icon(
                                Icons.flag_outlined,
                                size: isTablet ? 20 : 18,
                              ),
                              label: Text(
                                'Report Video',
                                style: TextStyle(
                                  fontSize: isTablet ? 16 : 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                        SizedBox(height: isTablet ? 40 : 30),

                        // Additional spacing for bottom
                        SizedBox(height: isTablet ? 20 : 10),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }
}

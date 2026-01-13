import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../app_model/video_upload_model.dart';
import '../utils/color_app.dart';
import '../app_api/api_services.dart';

class BlogVideoDetailScreen extends StatefulWidget {
  final VideoData video;
  final bool isMyVideo; // true if from My Videos, false if from Home Screen

  const BlogVideoDetailScreen({
    super.key,
    required this.video,
    this.isMyVideo = false,
  });

  @override
  State<BlogVideoDetailScreen> createState() => _BlogVideoDetailScreenState();
}

class _BlogVideoDetailScreenState extends State<BlogVideoDetailScreen> {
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
      print("🎬 Initializing video player for: ${widget.video.videoUrl}");

      if (widget.video.videoUrl.isEmpty) {
        throw Exception('Video URL is empty');
      }

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.video.videoUrl),
      );
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: false,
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

      print("✅ Video player initialized successfully");
    } catch (e) {
      print("❌ Error initializing video player: $e");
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

  // Check if report button should be shown (not for My Videos from profile)
  bool _shouldShowReportButton() {
    // Hide report button for My Videos (user's own videos)
    return !widget.isMyVideo;
  }

  void _showReportDialog(BuildContext context, bool isTablet) {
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
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 10), // 🔧 REDUCED SPACING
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
                                                ? 13
                                                : 11, // 🔧 SMALLER FONT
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
                      SizedBox(height: 12), // 🔧 REDUCED SPACING
                      Text(
                        'Additional Comments (Optional):',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12, // 🔧 SMALLER FONT
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 6), // 🔧 REDUCED SPACING
                      TextField(
                        controller: commentController,
                        maxLines: 2, // 🔧 REDUCED FROM 3 TO 2
                        style: TextStyle(
                          fontSize: isTablet ? 13 : 12,
                        ), // 🔧 SMALLER FONT
                        decoration: InputDecoration(
                          hintText: 'Provide more details...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColor.primaryBlue),
                          ),
                          contentPadding: EdgeInsets.all(
                            10,
                          ), // 🔧 SMALLER PADDING
                          isDense: true, // 🔧 COMPACT TEXT FIELD
                        ),
                      ),
                    ],
                  ),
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

  void _submitReport(String reasonLabel, String comment) async {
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

      print('🚨 Submitting report for video: ${widget.video.id}');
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

      // Call API - Use original blog ID for report!
      String blogIdForReport =
          widget.video.originalBlogId ?? widget.video.id.toString();
      print('🚨 Blog Video Detail Report for: ${widget.video.title}');
      print('🆔 Video Integer ID: ${widget.video.id}');
      print('🆔 Original Blog ID: ${widget.video.originalBlogId}');
      print('🎯 Using ID for report: $blogIdForReport');
      print(
        '🔍 Video object debug: originalBlogId is ${widget.video.originalBlogId == null ? "NULL" : "NOT NULL"}',
      );

      bool success = await ApiServices.reportVideo(
        blogIdForReport,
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
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.video.title,
          style: TextStyle(color: Colors.white, fontSize: isTablet ? 20 : 18),
        ),
        backgroundColor: AppColor.primaryBlue,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video Player Section
          Container(
            width: double.infinity,
            color: Colors.black,
            child: AspectRatio(aspectRatio: 16 / 9, child: _buildVideoPlayer()),
          ),

          // Video Details Section
          Expanded(
            child: Container(
              color: Colors.grey[50],
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isTablet ? 24 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      widget.video.title,
                      style: TextStyle(
                        fontSize: isTablet ? 24 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    // Subtitle (if available)
                    if (widget.video.subtitle.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Text(
                        widget.video.subtitle,
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 16,
                          color: AppColor.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    SizedBox(height: 16),

                    // Description
                    if (widget.video.description.isNotEmpty) ...[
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
                        widget.video.description,
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 16),
                    ],

                    // Created Date
                    if (widget.video.created.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: isTablet ? 20 : 18,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Uploaded: ${_formatDate(widget.video.created)}',
                            style: TextStyle(
                              fontSize: isTablet ? 14 : 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                    ],

                    // Report Button (only for home screen videos, not My Videos)
                    if (_shouldShowReportButton()) ...[
                      ElevatedButton.icon(
                        onPressed: () => _showReportDialog(context, isTablet),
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
                      SizedBox(height: 20),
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
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _isInitialized = false;
                  });
                  _initializePlayer();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryBlue,
                ),
                child: Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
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

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}

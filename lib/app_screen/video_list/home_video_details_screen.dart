import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/utils/color_app.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../app_model/home_intro_detail_model.dart';

class home_video_detail_screen extends StatefulWidget {
  final String videoId;
  const home_video_detail_screen({super.key, required this.videoId});

  @override
  State<home_video_detail_screen> createState() => _VideoDetailPageState();
}

class _VideoDetailPageState extends State<home_video_detail_screen> {
  late Future<HomeIntroDetailModel> _futuredetail;

  @override
  void initState() {
    super.initState();
    _futuredetail = ApiServices.fetchVideoDetail(widget.videoId.toString());
  }

  String getVideoId(String url) {
    return YoutubePlayer.convertUrlToId(url) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        if (orientation == Orientation.landscape) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        } else {
          SystemChrome.setEnabledSystemUIMode(
            SystemUiMode.manual,
            overlays: SystemUiOverlay.values,
          );
        }

        return Scaffold(
          appBar: orientation == Orientation.portrait
              ? AppBar(
                  backgroundColor: AppColor.buttonBlue,
                  title: Text(
                    'Videos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: MediaQuery.of(context).size.width > 600 ? 22 : 20,
                    ),
                  ),
                )
              : null,
          body: FutureBuilder<HomeIntroDetailModel>(
            future: _futuredetail,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.buttonBlue,
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: MediaQuery.of(context).size.width > 600 ? 18 : 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              } else if (snapshot.hasData) {
                final videoDetail = snapshot.data!;
                return orientation == Orientation.landscape
                    ? _buildLandscapeView(videoDetail)
                    : _buildPortraitView(videoDetail);
              } else {
                return Center(
                  child: Text(
                    'No data available',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width > 600 ? 18 : 16,
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildPortraitView(HomeIntroDetailModel videoDetail) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    
    // Responsive values
    final horizontalPadding = isTablet ? size.width * 0.08 : 16.0;
    final verticalPadding = isTablet ? 24.0 : 16.0;
    final borderRadius = isTablet ? 20.0 : 15.0;
    final titleFontSize = isTablet ? 28.0 : 24.0;
    final subtitleFontSize = isTablet ? 20.0 : 18.0;
    final descriptionFontSize = isTablet ? 18.0 : 16.0;
    final spacing = isTablet ? 20.0 : 16.0;

    return SingleChildScrollView(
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
              // Video Player Container
              Container(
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
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: YoutubePlayer(
                      controller: YoutubePlayerController(
                        initialVideoId: getVideoId(videoDetail.videos),
                        flags: YoutubePlayerFlags(
                          autoPlay: true,
                          mute: false,
                        ),
                      ),
                      showVideoProgressIndicator: true,
                      progressIndicatorColor: Colors.amber,
                      progressColors: ProgressBarColors(
                        playedColor: Colors.amber,
                        handleColor: Colors.amberAccent,
                      ),
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: spacing),

              // Title
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12 : 0,
                ),
                child: Text(
                  videoDetail.title,
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                ),
              ),

              SizedBox(height: isTablet ? 12 : 8),

              // Subtitle
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12 : 0,
                ),
                child: Text(
                  videoDetail.subtitle,
                  style: TextStyle(
                    fontSize: subtitleFontSize,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ),

              SizedBox(height: spacing),

              // Description
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12 : 0,
                ),
                child: Text(
                  videoDetail.description,
                  style: TextStyle(
                    fontSize: descriptionFontSize,
                    color: Colors.grey[800],
                    height: 1.6,
                  ),
                ),
              ),

              SizedBox(height: spacing),

              // Bottom spacing
              SizedBox(height: isTablet ? 20 : 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeView(HomeIntroDetailModel videoDetail) {
    return Center(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: YoutubePlayer(
          controller: YoutubePlayerController(
            initialVideoId: getVideoId(videoDetail.videos),
            flags: YoutubePlayerFlags(
              autoPlay: true,
              mute: false,
            ),
          ),
          showVideoProgressIndicator: true,
          progressIndicatorColor: Colors.amber,
          progressColors: ProgressBarColors(
            playedColor: Colors.amber,
            handleColor: Colors.amberAccent,
          ),
        ),
      ),
    );
  }
}
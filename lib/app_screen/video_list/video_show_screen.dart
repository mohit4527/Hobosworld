import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class video_show_screen extends StatefulWidget {
  const video_show_screen({super.key});

  @override
  _video_show_screenState createState() => _video_show_screenState();
}

class _video_show_screenState extends State<video_show_screen> {
  final List<String> videoUrls = [
    'https://www.youtube.com/watch?v=mQkdJcDbwB8&pp=ygUYdGhyaWxsZXIgYWR2ZW50dXJlIHZpZGVv',
    'https://www.youtube.com/watch?v=jwErAY9QjMA&pp=ygUYdGhyaWxsZXIgYWR2ZW50dXJlIHZpZGVv',
    'https://www.youtube.com/watch?v=2Vv-BfVoq4g'
  ];

  String getVideoId(String url) {
    return YoutubePlayer.convertUrlToId(url) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    // Responsive values
    final horizontalPadding = isTablet ? size.width * 0.08 : 10.0;
    final cardMargin = isTablet ? 16.0 : 10.0;
    final borderRadius = isTablet ? 20.0 : 15.0;
    final titleFontSize = isTablet ? 22.0 : 20.0;
    final videoTitleFontSize = isTablet ? 18.0 : 16.0;
    final textPadding = isTablet ? 14.0 : 10.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Video List',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: titleFontSize,
          ),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Grid layout for tablet, list for mobile
          if (isTablet && constraints.maxWidth > 900) {
            return _buildGridView(
              horizontalPadding,
              cardMargin,
              borderRadius,
              videoTitleFontSize,
              textPadding,
            );
          } else {
            return _buildListView(
              horizontalPadding,
              cardMargin,
              borderRadius,
              videoTitleFontSize,
              textPadding,
              isTablet,
            );
          }
        },
      ),
    );
  }

  Widget _buildListView(
    double horizontalPadding,
    double cardMargin,
    double borderRadius,
    double videoTitleFontSize,
    double textPadding,
    bool isTablet,
  ) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: cardMargin,
      ),
      itemCount: videoUrls.length,
      itemBuilder: (context, index) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 800 : double.infinity,
            ),
            child: _buildVideoCard(
              index,
              cardMargin,
              borderRadius,
              videoTitleFontSize,
              textPadding,
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridView(
    double horizontalPadding,
    double cardMargin,
    double borderRadius,
    double videoTitleFontSize,
    double textPadding,
  ) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: cardMargin,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: cardMargin,
        mainAxisSpacing: cardMargin,
        childAspectRatio: 1.2,
      ),
      itemCount: videoUrls.length,
      itemBuilder: (context, index) {
        return _buildVideoCard(
          index,
          0, // No extra margin in grid
          borderRadius,
          videoTitleFontSize,
          textPadding,
        );
      },
    );
  }

  Widget _buildVideoCard(
    int index,
    double cardMargin,
    double borderRadius,
    double videoTitleFontSize,
    double textPadding,
  ) {
    return Card(
      margin: EdgeInsets.symmetric(
        vertical: cardMargin,
        horizontal: cardMargin > 0 ? 0 : 0,
      ),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Video Player
          ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(borderRadius),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: YoutubePlayer(
                controller: YoutubePlayerController(
                  initialVideoId: getVideoId(videoUrls[index]),
                  flags: YoutubePlayerFlags(
                    autoPlay: false,
                    mute: false,
                  ),
                ),
                showVideoProgressIndicator: true,
                progressIndicatorColor: Colors.blueAccent,
                progressColors: ProgressBarColors(
                  playedColor: Colors.blueAccent,
                  handleColor: Colors.blue,
                ),
              ),
            ),
          ),

          // Video Title
          Padding(
            padding: EdgeInsets.all(textPadding),
            child: Text(
              'Video ${index + 1}',
              style: TextStyle(
                fontSize: videoTitleFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
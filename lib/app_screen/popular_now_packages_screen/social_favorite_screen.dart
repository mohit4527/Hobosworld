import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../utils/color_app.dart';

class social_favorite_screen extends StatefulWidget {
  final String title;
  const social_favorite_screen({super.key, required this.title});

  @override
  State<social_favorite_screen> createState() => _social_favorite_screenState();
}

class _social_favorite_screenState extends State<social_favorite_screen> {
  // Dummy Data for different grid contents
  final List<String> videoThumbnails = [
    'https://tse1.mm.bing.net/th?id=OIP.nz6D-hX-hfeTLtT4z-fOeQHaEK&pid=Api&P=0&h=180',
    'https://tse4.mm.bing.net/th?id=OIP.0_iOzt9KpKbFHQK-uPYThwHaFh&pid=Api&P=0&h=180',
    'https://tse2.mm.bing.net/th?id=OIP.Foo_K4a6WRAZC3NgvDAP4wHaE7&pid=Api&P=0&h=180',
    'https://tse3.mm.bing.net/th?id=OIP.ZLdyiyJFlp7lDruotzxJzAHaEI&pid=Api&P=0&h=180',
  ];

  final List<String> videoTitles = [
    'Goa',
    'Manali',
    'Jammu & kashmir',
    'Shimla',
  ];

  // Get responsive cross axis count based on screen width
  int _getCrossAxisCount(double width) {
    if (width > 1200) {
      return 4; // Large tablets/desktops
    } else if (width > 800) {
      return 3; // iPad landscape
    } else if (width > 600) {
      return 2; // iPad portrait / large phones
    } else {
      return 2; // Phones
    }
  }

  // Get responsive item height based on screen width
  double _getItemHeight(double width, int index) {
    double baseHeight;
    if (width > 1200) {
      baseHeight = 200;
    } else if (width > 800) {
      baseHeight = 180;
    } else if (width > 600) {
      baseHeight = 160;
    } else {
      baseHeight = 140;
    }
    // Alternate heights for staggered effect
    return (index % 2 == 0) ? baseHeight : baseHeight + 40;
  }

  // Get responsive spacing
  double _getSpacing(double width) {
    if (width > 1200) {
      return 16;
    } else if (width > 800) {
      return 14;
    } else if (width > 600) {
      return 12;
    } else {
      return 10;
    }
  }

  // Get responsive padding
  double _getPadding(double width) {
    if (width > 1200) {
      return 24;
    } else if (width > 800) {
      return 20;
    } else if (width > 600) {
      return 16;
    } else {
      return 10;
    }
  }

  // Get responsive font size
  double _getFontSize(double width) {
    if (width > 1200) {
      return 18;
    } else if (width > 800) {
      return 17;
    } else if (width > 600) {
      return 16;
    } else {
      return 15;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final crossAxisCount = _getCrossAxisCount(screenWidth);
    final spacing = _getSpacing(screenWidth);
    final padding = _getPadding(screenWidth);
    final fontSize = _getFontSize(screenWidth);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryBlue,
        title: Text(
          widget.title,
          style: TextStyle(
            fontSize: fontSize + 2, // Slightly larger for AppBar
          ),
        ),
        elevation: 2,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: StaggeredGrid.count(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              children: List.generate(videoThumbnails.length, (index) {
                final itemHeight = _getItemHeight(screenWidth, index);
                
                return StaggeredGridTile.fit(
                  crossAxisCellCount: 1,
                  child: GestureDetector(
                    onTap: () {
                      // Add your navigation logic here
                      print('Tapped on ${videoTitles[index]}');
                    },
                    child: SizedBox(
                      height: itemHeight,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Image with border radius
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              videoThumbnails[index],
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: Colors.grey[300],
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                    size: 40,
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          // Gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.7),
                                  Colors.black.withOpacity(0.4),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.3, 0.7],
                              ),
                            ),
                          ),
                          
                          // Title text
                          Positioned(
                            bottom: padding * 0.8,
                            left: padding * 0.8,
                            right: padding * 0.8,
                            child: Text(
                              videoTitles[index],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: fontSize,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(0, 1),
                                    blurRadius: 3,
                                    color: Colors.black.withOpacity(0.5),
                                  ),
                                ],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          
                          // Optional: Favorite icon
                          Positioned(
                            top: padding * 0.6,
                            right: padding * 0.6,
                            child: Container(
                              padding: EdgeInsets.all(padding * 0.4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.favorite,
                                color: Colors.red,
                                size: fontSize + 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/app_model/popular_detail_model.dart';
import 'package:hobosworld/app_screen/popular_now_packages_screen/populuar_detail_page.dart';
import 'package:hobosworld/utils/color_app.dart';

class PopularPackageScreen extends StatefulWidget {
  final String title;
  final String categoriesId;

  const PopularPackageScreen({
    super.key,
    required this.title,
    required this.categoriesId,
  });

  @override
  State<PopularPackageScreen> createState() => _PopularPackageScreenState();
}

class _PopularPackageScreenState extends State<PopularPackageScreen> {
  // 🔥 NEW API-BASED approach
  late Future<PopularDetailModel?> _popularDetailFuture;

  /* ❌ REPLACED WITH API DATA - Static videos no longer used
  final Map<String, List<Map<String, dynamic>>> staticCategoryVideos = {
    '1': [ // Adventure Trips
      {
        'id': 'adv1',
        'title': 'Mountain Climbing Adventure',
        'image': 'https://images.unsplash.com/photo-1483728642387-6c3bdd6c93e5?w=500',
      },
      {
        'id': 'adv2',
        'title': 'White Water Rafting Experience',
        'image': 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=500',
      },
      {
        'id': 'adv3',
        'title': 'Rock Climbing Expedition',
        'image': 'https://images.unsplash.com/photo-1522163182402-834f871fd851?w=500',
      },
      {
        'id': 'adv4',
        'title': 'Paragliding Adventure',
        'image': 'https://images.unsplash.com/photo-1540039155733-5bb30b53aa14?w=500',
      },
      {
        'id': 'adv5',
        'title': 'Bungee Jumping Thrill',
        'image': 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=500',
      },
      {
        'id': 'adv6',
        'title': 'Zip Line Experience',
        'image': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=500',
      },
    ],
    '2': [ // Beach Paradise
      {
        'id': 'beach1',
        'title': 'Tropical Beach Sunset',
        'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=500',
      },
      {
        'id': 'beach2',
        'title': 'Maldives Island Escape',
        'image': 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=500',
      },
      {
        'id': 'beach3',
        'title': 'Beach Water Sports',
        'image': 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=500',
      },
      {
        'id': 'beach4',
        'title': 'Coastal Paradise Tour',
        'image': 'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?w=500',
      },
      {
        'id': 'beach5',
        'title': 'Snorkeling Adventure',
        'image': 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=500',
      },
      {
        'id': 'beach6',
        'title': 'Beach Camping Night',
        'image': 'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=500',
      },
    ],
    '3': [ // Mountain Trekking
      {
        'id': 'mtn1',
        'title': 'Himalayan Trek',
        'image': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=500',
      },
      {
        'id': 'mtn2',
        'title': 'Alpine Mountain Views',
        'image': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=500',
      },
      {
        'id': 'mtn3',
        'title': 'Mountain Peak Expedition',
        'image': 'https://images.unsplash.com/photo-1483728642387-6c3bdd6c93e5?w=500',
      },
      {
        'id': 'mtn4',
        'title': 'Valley Hiking Trail',
        'image': 'https://images.unsplash.com/photo-1551632811-561732d1e306?w=500',
      },
      {
        'id': 'mtn5',
        'title': 'Snow Mountain Trek',
        'image': 'https://images.unsplash.com/photo-1519904981063-b0cf448d479e?w=500',
      },
      {
        'id': 'mtn6',
        'title': 'Mountain Sunrise View',
        'image': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=500',
      },
    ],
    '4': [ // City Tours
      {
        'id': 'city1',
        'title': 'Paris City Lights',
        'image': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500',
      },
      {
        'id': 'city2',
        'title': 'New York Skyline',
        'image': 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?w=500',
      },
      {
        'id': 'city3',
        'title': 'Tokyo Street Culture',
        'image': 'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=500',
      },
      {
        'id': 'city4',
        'title': 'Dubai Architecture Tour',
        'image': 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=500',
      },
      {
        'id': 'city5',
        'title': 'London Heritage Walk',
        'image': 'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?w=500',
      },
      {
        'id': 'city6',
        'title': 'Singapore City Experience',
        'image': 'https://images.unsplash.com/photo-1525625293386-3f8f99389edd?w=500',
      },
    ],
    '5': [ // Wildlife Safari
      {
        'id': 'wild1',
        'title': 'African Safari Adventure',
        'image': 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=500',
      },
      {
        'id': 'wild2',
        'title': 'Jungle Wildlife Tour',
        'image': 'https://images.unsplash.com/photo-1535338803023-e940c97f4069?w=500',
      },
      {
        'id': 'wild3',
        'title': 'Tiger Reserve Visit',
        'image': 'https://images.unsplash.com/photo-1456926631375-92c8ce872def?w=500',
      },
      {
        'id': 'wild4',
        'title': 'Elephant Sanctuary',
        'image': 'https://images.unsplash.com/photo-1564760055775-d63b17a55c44?w=500',
      },
      {
        'id': 'wild5',
        'title': 'Bird Watching Safari',
        'image': 'https://images.unsplash.com/photo-1535083783855-76ae62b2914e?w=500',
      },
      {
        'id': 'wild6',
        'title': 'Amazon Rainforest Tour',
        'image': 'https://images.unsplash.com/photo-1516026672322-bc52d61a55d5?w=500',
      },
    ],
    '6': [ // Cultural Heritage
      {
        'id': 'cult1',
        'title': 'Taj Mahal Heritage',
        'image': 'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=500',
      },
      {
        'id': 'cult2',
        'title': 'Ancient Temples Tour',
        'image': 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=500',
      },
      {
        'id': 'cult3',
        'title': 'Historical Monuments',
        'image': 'https://images.unsplash.com/photo-1512813498716-3e640fed3f39?w=500',
      },
      {
        'id': 'cult4',
        'title': 'Cultural Village Experience',
        'image': 'https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?w=500',
      },
      {
        'id': 'cult5',
        'title': 'Palace Architecture Tour',
        'image': 'https://images.unsplash.com/photo-1548013146-72479768bada?w=500',
      },
      {
        'id': 'cult6',
        'title': 'Traditional Art & Craft',
        'image': 'https://images.unsplash.com/photo-1568322445389-f64ac2515020?w=500',
      },
    ],
  };
  */

  @override
  void initState() {
    super.initState();

    // 🔥 NEW API call for popular category detail
    _popularDetailFuture = ApiServices.getPopularCategoryDetail(
      widget.categoriesId,
    );

    print("🆔 Category Id: ${widget.categoriesId}");
    print("📋 Category Title: ${widget.title}");
  }

  // ❌ REMOVED - _getCategoryVideos method (replaced with API data)

  // Calculate responsive values based on screen size
  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 4; // Large tablets/desktop
    if (width >= 900) return 3; // iPad landscape
    if (width >= 600) return 3; // iPad portrait
    return 2; // Phone
  }

  double _getItemHeight(BuildContext context, int index) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) {
      // Tablet: larger heights
      return (index % 2 == 0) ? 200 : 260;
    } else if (width >= 600) {
      // Small tablet
      return (index % 2 == 0) ? 170 : 220;
    } else {
      // Phone
      return (index % 2 == 0) ? 140 : 180;
    }
  }

  double _getHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 24; // Tablet
    if (width >= 600) return 16; // Small tablet
    return 10; // Phone
  }

  double _getGridSpacing(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 16; // Tablet
    if (width >= 600) return 12; // Small tablet
    return 10; // Phone
  }

  double _getFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 18; // Tablet
    if (width >= 600) return 17; // Small tablet
    return 16; // Phone
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = _getCrossAxisCount(context);
    final horizontalPadding = _getHorizontalPadding(context);
    final gridSpacing = _getGridSpacing(context);
    final fontSize = _getFontSize(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryBlue,
        title: Text(widget.title),
        centerTitle: MediaQuery.of(context).size.width >= 600,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: gridSpacing,
          ),
          child: FutureBuilder<PopularDetailModel?>(
            future: _popularDetailFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildLoadingGrid(crossAxisCount, gridSpacing);
              } else if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Failed to load category details',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _popularDetailFuture =
                                ApiServices.getPopularCategoryDetail(
                                  widget.categoriesId,
                                );
                          });
                        },
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                );
              } else if (!snapshot.hasData ||
                  snapshot.data?.data?.items == null ||
                  snapshot.data!.data!.items!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.video_library_outlined,
                        size: 60,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No items available for this category',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              final popularDetail = snapshot.data!.data!;
              final items = popularDetail.items!;

              return StaggeredGrid.count(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: gridSpacing,
                crossAxisSpacing: gridSpacing,
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final itemHeight = _getItemHeight(context, index);

                  return GestureDetector(
                    onTap: () {
                      Get.to(
                        () => DestinationDetailsScreen(
                          imageUrl: item.getImageUrl(),
                          title: item.title ?? 'Popular Item',
                          videoId: item.title ?? 'item_$index',
                        ),
                      );
                    },
                    child: _buildApiVideoCard(
                      item: item,
                      height: itemHeight,
                      fontSize: fontSize,
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );

    /* ❌ COMMENTED OUT - Original FutureBuilder with API call
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryBlue,
        title: Text(widget.title),
        centerTitle: MediaQuery.of(context).size.width >= 600,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: gridSpacing,
          ),
          child: FutureBuilder<List<ShowVideoCategoryModel>?>(
            future: videosFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Error: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text(
                    'No data available',
                    style: TextStyle(fontSize: 16),
                  ),
                );
              } else {
                final videos = snapshot.data!;
                return StaggeredGrid.count(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: gridSpacing,
                  crossAxisSpacing: gridSpacing,
                  children: List.generate(videos.length, (index) {
                    final video = videos[index];
                    final itemHeight = _getItemHeight(context, index);
                    
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => DestinationDetailsScreen(
                              imageUrl: video.image,
                              title: video.title,
                              videoId: video.id,
                            ));
                      },
                      child: _buildVideoCard(
                        video: video,
                        height: itemHeight,
                        fontSize: fontSize,
                      ),
                    );
                  }),
                );
              }
            },
          ),
        ),
      ),
    );
    */
  }

  // ✅ Updated to work with static Map data
  Widget _buildVideoCard({
    required Map<String, dynamic> video,
    required double height,
    required double fontSize,
  }) {
    return Stack(
      children: [
        // Image
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            video['image'],
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ),
        // Gradient overlay
        Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.8),
                Colors.black.withOpacity(0.4),
                Colors.transparent,
              ],
              stops: const [0.0, 0.3, 1.0],
            ),
          ),
        ),
        // Title text with better positioning
        Positioned(
          bottom: 12,
          left: 12,
          right: 12,
          child: Text(
            video['title'],
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              shadows: const [
                Shadow(
                  offset: Offset(0, 1),
                  blurRadius: 3,
                  color: Colors.black54,
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /* ❌ COMMENTED OUT - Original _buildVideoCard for API model
  Widget _buildVideoCard({
    required ShowVideoCategoryModel video,
    required double height,
    required double fontSize,
  }) {
    return Stack(
      children: [
        // Image
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            video.image,
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            },
          ),
        ),
        // Gradient overlay
        Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.8),
                Colors.black.withOpacity(0.4),
                Colors.transparent,
              ],
              stops: const [0.0, 0.3, 1.0],
            ),
          ),
        ),
        // Title text with better positioning
        Positioned(
          bottom: 12,
          left: 12,
          right: 12,
          child: Text(
            video.title,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              shadows: const [
                Shadow(
                  offset: Offset(0, 1),
                  blurRadius: 3,
                  color: Colors.black54,
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
  */

  // 🔄 Build Loading Grid for API data
  Widget _buildLoadingGrid(int crossAxisCount, double gridSpacing) {
    return StaggeredGrid.count(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: gridSpacing,
      crossAxisSpacing: gridSpacing,
      children: List.generate(6, (index) {
        final itemHeight = _getItemHeight(context, index);
        return Container(
          height: itemHeight,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: CircularProgressIndicator(color: AppColor.primaryBlue),
          ),
        );
      }),
    );
  }

  // 🔥 Build API Video Card for PopularItems
  Widget _buildApiVideoCard({
    required PopularItems item,
    required double height,
    required double fontSize,
  }) {
    return Stack(
      children: [
        // Image
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            item.getImageUrl(),
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColor.primaryBlue),
                ),
              );
            },
          ),
        ),
        // Gradient overlay
        Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
            ),
          ),
        ),
        // Content
        Positioned(
          bottom: 12,
          left: 12,
          right: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title ?? 'Popular Item',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                SizedBox(height: 4),
                Text(
                  item.subtitle!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: fontSize * 0.8,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        // Image indicator (since these are images, not videos)
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.image, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }
}

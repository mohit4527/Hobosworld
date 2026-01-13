import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../utils/color_app.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String videoId;

  const DestinationDetailsScreen({
    required this.imageUrl,
    required this.title,
    required this.videoId,
    super.key,
  });

  @override
  State<DestinationDetailsScreen> createState() =>
      _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState extends State<DestinationDetailsScreen> {
  // ❌ COMMENTED OUT - API call
  // late Future<ShowVideoCategoryModel> videoFuture;

  VideoPlayerController? _controller;
  bool isLoading = true;
  bool isControllerInitialized = false;

  // ❌ COMMENTED OUT - API data
  // ShowVideoCategoryModel? videoDetails;

  // ✅ STATIC VIDEO DETAILS - Different data for each video
  final Map<String, Map<String, dynamic>> staticVideoDetails = {
    // Adventure Trips Videos
    'adv1': {
      'title': 'Mountain Climbing Adventure',
      'description':
          'Experience the thrill of scaling majestic mountain peaks. This adventure takes you through challenging terrains, breathtaking views, and unforgettable moments at high altitudes. Perfect for adventure seekers looking for their next big challenge.',
      'subtitle': 'Conquer the Heights',
      'categoryName': 'Adventure Trips',
      'userName': 'Mountain Explorer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    },
    'adv2': {
      'title': 'White Water Rafting Experience',
      'description':
          'Dive into the excitement of white water rafting! Navigate through roaring rapids, feel the adrenaline rush, and create memories that will last a lifetime. Suitable for both beginners and experienced rafters.',
      'subtitle': 'Ride the Rapids',
      'categoryName': 'Adventure Trips',
      'userName': 'River Runner',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    },
    'adv3': {
      'title': 'Rock Climbing Expedition',
      'description':
          'Test your limits with our rock climbing expedition. Scale vertical cliffs, challenge your strength and endurance, and enjoy panoramic views from the top. Expert guides ensure your safety throughout.',
      'subtitle': 'Reach New Heights',
      'categoryName': 'Adventure Trips',
      'userName': 'Cliff Master',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    },
    'adv4': {
      'title': 'Paragliding Adventure',
      'description':
          'Soar like a bird with our paragliding experience! Feel the wind beneath your wings as you glide over stunning landscapes. This unforgettable aerial adventure offers views you\'ve never seen before.',
      'subtitle': 'Fly High',
      'categoryName': 'Adventure Trips',
      'userName': 'Sky Rider',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    },
    'adv5': {
      'title': 'Bungee Jumping Thrill',
      'description':
          'Take the ultimate leap of faith! Experience the pure adrenaline rush of bungee jumping from incredible heights. Feel your heart race as you free fall before bouncing back up.',
      'subtitle': 'Leap of Faith',
      'categoryName': 'Adventure Trips',
      'userName': 'Thrill Seeker',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    },
    'adv6': {
      'title': 'Zip Line Experience',
      'description':
          'Zoom through the forest canopy on our thrilling zip line course. Experience speed, height, and breathtaking views as you glide from tree to tree. Perfect for adventure lovers of all ages.',
      'subtitle': 'Glide Through Nature',
      'categoryName': 'Adventure Trips',
      'userName': 'Zip Master',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    },

    // Beach Paradise Videos
    'beach1': {
      'title': 'Tropical Beach Sunset',
      'description':
          'Relax and unwind on pristine tropical beaches. Watch stunning sunsets, feel the warm sand between your toes, and let the sound of waves wash your worries away. Paradise found!',
      'subtitle': 'Sunset Paradise',
      'categoryName': 'Beach Paradise',
      'userName': 'Beach Wanderer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    },
    'beach2': {
      'title': 'Maldives Island Escape',
      'description':
          'Discover the beauty of Maldives\' crystal-clear waters and white sandy beaches. Snorkel with colorful fish, relax in overwater bungalows, and enjoy world-class hospitality.',
      'subtitle': 'Island Dreams',
      'categoryName': 'Beach Paradise',
      'userName': 'Island Explorer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    },
    'beach3': {
      'title': 'Beach Water Sports',
      'description':
          'Get your adrenaline pumping with exciting water sports! Try jet skiing, parasailing, banana boat rides, and more. Perfect for those who love action-packed beach adventures.',
      'subtitle': 'Ride the Waves',
      'categoryName': 'Beach Paradise',
      'userName': 'Water Sports Pro',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    },
    'beach4': {
      'title': 'Coastal Paradise Tour',
      'description':
          'Explore stunning coastal landscapes, hidden coves, and secret beaches. Enjoy boat rides, beach walks, and discover the natural beauty of untouched coastlines.',
      'subtitle': 'Coastal Beauty',
      'categoryName': 'Beach Paradise',
      'userName': 'Coast Explorer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    },
    'beach5': {
      'title': 'Snorkeling Adventure',
      'description':
          'Dive into an underwater wonderland! Snorkel through vibrant coral reefs, swim with tropical fish, and discover the magical marine life beneath the waves.',
      'subtitle': 'Underwater World',
      'categoryName': 'Beach Paradise',
      'userName': 'Ocean Diver',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    },
    'beach6': {
      'title': 'Beach Camping Night',
      'description':
          'Experience the magic of camping under the stars on a beautiful beach. Enjoy bonfires, stargazing, and the peaceful sound of ocean waves all night long.',
      'subtitle': 'Stars & Waves',
      'categoryName': 'Beach Paradise',
      'userName': 'Beach Camper',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    },

    // Mountain Trekking Videos
    'mtn1': {
      'title': 'Himalayan Trek',
      'description':
          'Embark on an epic journey through the mighty Himalayas. Trek through remote villages, Buddhist monasteries, and witness some of the world\'s highest peaks.',
      'subtitle': 'Roof of the World',
      'categoryName': 'Mountain Trekking',
      'userName': 'Himalayan Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    },
    'mtn2': {
      'title': 'Alpine Mountain Views',
      'description':
          'Discover the breathtaking beauty of Alpine mountains. Trek through meadows filled with wildflowers, crystal-clear lakes, and enjoy panoramic mountain views.',
      'subtitle': 'Alpine Beauty',
      'categoryName': 'Mountain Trekking',
      'userName': 'Alpine Trekker',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    },
    'mtn3': {
      'title': 'Mountain Peak Expedition',
      'description':
          'Challenge yourself with a multi-day expedition to conquer mountain peaks. Experience high-altitude trekking, camping, and the satisfaction of reaching the summit.',
      'subtitle': 'Summit Quest',
      'categoryName': 'Mountain Trekking',
      'userName': 'Peak Climber',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    },
    'mtn4': {
      'title': 'Valley Hiking Trail',
      'description':
          'Explore scenic valley trails surrounded by towering mountains. Perfect for moderate hikers looking to enjoy nature\'s beauty at a comfortable pace.',
      'subtitle': 'Valley Wonders',
      'categoryName': 'Mountain Trekking',
      'userName': 'Valley Walker',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    },
    'mtn5': {
      'title': 'Snow Mountain Trek',
      'description':
          'Experience the thrill of trekking through snow-covered mountains. Walk on glaciers, cross snow bridges, and witness the pristine beauty of winter landscapes.',
      'subtitle': 'Winter Wonderland',
      'categoryName': 'Mountain Trekking',
      'userName': 'Snow Trekker',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    },
    'mtn6': {
      'title': 'Mountain Sunrise View',
      'description':
          'Wake up early to witness magical sunrises from mountain peaks. Watch as the first rays of sun paint the mountains in gold, creating unforgettable moments.',
      'subtitle': 'Dawn at Heights',
      'categoryName': 'Mountain Trekking',
      'userName': 'Sunrise Seeker',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    },

    // City Tours Videos
    'city1': {
      'title': 'Paris City Lights',
      'description':
          'Experience the romance and beauty of Paris at night. Visit the Eiffel Tower, stroll along the Seine, and discover why Paris is called the City of Light.',
      'subtitle': 'City of Romance',
      'categoryName': 'City Tours',
      'userName': 'Paris Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    },
    'city2': {
      'title': 'New York Skyline',
      'description':
          'Discover the city that never sleeps! Visit iconic landmarks like Times Square, Central Park, and the Statue of Liberty. Experience the energy of NYC.',
      'subtitle': 'Big Apple Adventure',
      'categoryName': 'City Tours',
      'userName': 'NYC Explorer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    },
    'city3': {
      'title': 'Tokyo Street Culture',
      'description':
          'Immerse yourself in Tokyo\'s vibrant street culture. Explore bustling markets, neon-lit districts, traditional temples, and modern skyscrapers all in one city.',
      'subtitle': 'Modern Tradition',
      'categoryName': 'City Tours',
      'userName': 'Tokyo Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    },
    'city4': {
      'title': 'Dubai Architecture Tour',
      'description':
          'Marvel at Dubai\'s stunning modern architecture. Visit Burj Khalifa, Palm Jumeirah, and witness how a desert city became a global metropolis.',
      'subtitle': 'Desert Oasis',
      'categoryName': 'City Tours',
      'userName': 'Dubai Expert',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    },
    'city5': {
      'title': 'London Heritage Walk',
      'description':
          'Walk through centuries of history in London. Visit Buckingham Palace, Tower Bridge, Westminster Abbey, and experience British culture and tradition.',
      'subtitle': 'Royal Heritage',
      'categoryName': 'City Tours',
      'userName': 'London Historian',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    },
    'city6': {
      'title': 'Singapore City Experience',
      'description':
          'Explore Singapore\'s perfect blend of cultures, cuisines, and modern marvels. Visit Gardens by the Bay, Marina Bay Sands, and vibrant Chinatown.',
      'subtitle': 'Garden City',
      'categoryName': 'City Tours',
      'userName': 'Singapore Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    },

    // Wildlife Safari Videos
    'wild1': {
      'title': 'African Safari Adventure',
      'description':
          'Embark on an unforgettable African safari! Witness lions, elephants, giraffes, and more in their natural habitat. Experience the raw beauty of African wildlife.',
      'subtitle': 'Wild Africa',
      'categoryName': 'Wildlife Safari',
      'userName': 'Safari Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    },
    'wild2': {
      'title': 'Jungle Wildlife Tour',
      'description':
          'Venture deep into lush jungles to discover exotic wildlife. Spot rare birds, monkeys, and other jungle creatures in their natural environment.',
      'subtitle': 'Jungle Expedition',
      'categoryName': 'Wildlife Safari',
      'userName': 'Jungle Explorer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    },
    'wild3': {
      'title': 'Tiger Reserve Visit',
      'description':
          'Visit protected tiger reserves and witness these majestic big cats in the wild. Learn about conservation efforts and the importance of protecting endangered species.',
      'subtitle': 'Tiger Territory',
      'categoryName': 'Wildlife Safari',
      'userName': 'Wildlife Photographer',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    },
    'wild4': {
      'title': 'Elephant Sanctuary',
      'description':
          'Spend time with gentle giants at an elephant sanctuary. Feed, bathe, and learn about these intelligent creatures while supporting ethical wildlife tourism.',
      'subtitle': 'Gentle Giants',
      'categoryName': 'Wildlife Safari',
      'userName': 'Elephant Keeper',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    },
    'wild5': {
      'title': 'Bird Watching Safari',
      'description':
          'A paradise for bird lovers! Spot hundreds of colorful bird species, from tiny hummingbirds to magnificent eagles. Perfect for photography enthusiasts.',
      'subtitle': 'Feathered Friends',
      'categoryName': 'Wildlife Safari',
      'userName': 'Bird Watcher',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    },
    'wild6': {
      'title': 'Amazon Rainforest Tour',
      'description':
          'Explore the world\'s largest rainforest! Discover incredible biodiversity, indigenous cultures, and the most diverse ecosystem on Earth.',
      'subtitle': 'Lungs of Earth',
      'categoryName': 'Wildlife Safari',
      'userName': 'Amazon Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    },

    // Cultural Heritage Videos
    'cult1': {
      'title': 'Taj Mahal Heritage',
      'description':
          'Visit one of the Seven Wonders of the World! Explore the magnificent Taj Mahal and learn about its romantic history and stunning Mughal architecture.',
      'subtitle': 'Monument of Love',
      'categoryName': 'Cultural Heritage',
      'userName': 'Heritage Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    },
    'cult2': {
      'title': 'Ancient Temples Tour',
      'description':
          'Journey through centuries-old temples filled with intricate carvings, spiritual energy, and architectural marvels. Experience ancient wisdom and traditions.',
      'subtitle': 'Sacred Spaces',
      'categoryName': 'Cultural Heritage',
      'userName': 'Temple Historian',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    },
    'cult3': {
      'title': 'Historical Monuments',
      'description':
          'Explore significant historical monuments that tell stories of empires, battles, and civilizations. Walk through living museums of human achievement.',
      'subtitle': 'History Alive',
      'categoryName': 'Cultural Heritage',
      'userName': 'History Buff',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    },
    'cult4': {
      'title': 'Cultural Village Experience',
      'description':
          'Immerse yourself in traditional village life. Experience local customs, authentic cuisine, traditional dances, and the warmth of rural hospitality.',
      'subtitle': 'Village Life',
      'categoryName': 'Cultural Heritage',
      'userName': 'Village Guide',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    },
    'cult5': {
      'title': 'Palace Architecture Tour',
      'description':
          'Step into royal history with tours of magnificent palaces. Marvel at grand halls, intricate artwork, and learn about the lives of kings and queens.',
      'subtitle': 'Royal Splendor',
      'categoryName': 'Cultural Heritage',
      'userName': 'Palace Curator',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    },
    'cult6': {
      'title': 'Traditional Art & Craft',
      'description':
          'Discover centuries-old art and craft traditions. Watch master artisans at work, learn traditional techniques, and take home authentic handmade souvenirs.',
      'subtitle': 'Artistic Heritage',
      'categoryName': 'Cultural Heritage',
      'userName': 'Craft Master',
      'videoUrl':
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    },
  };

  @override
  void initState() {
    super.initState();

    // ❌ COMMENTED OUT - API call
    // videoFuture = ApiServices.fetchSingleVideo(widget.videoId);

    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // Check if we have static video details for this videoId
      final details = staticVideoDetails[widget.videoId];

      if (details != null && details['videoUrl'] != null) {
        print("🎬 Initializing video player with URL: ${details['videoUrl']}");

        // Dispose any existing controller first
        if (_controller != null) {
          await _controller!.dispose();
        }

        // Initialize video player with static URL
        _controller = VideoPlayerController.networkUrl(
            Uri.parse(details['videoUrl']),
          )
          ..initialize()
              .then((_) {
                if (mounted) {
                  print("✅ Video player initialized successfully");
                  setState(() {
                    isLoading = false;
                    isControllerInitialized = true;
                  });
                }
              })
              .catchError((error) {
                if (mounted) {
                  print("❌ Error initializing video: $error");
                  setState(() {
                    isLoading = false;
                    isControllerInitialized = false;
                  });
                }
              });
      } else {
        // No video available - this is image-only content from API
        print("📷 No video URL found, showing image content only");
        if (mounted) {
          setState(() {
            isLoading = false;
            isControllerInitialized = false; // No video to initialize
          });
        }
      }

      /* ❌ COMMENTED OUT - Original API call
      videoDetails = await videoFuture;
      _controller = VideoPlayerController.network(videoDetails!.videos)
        ..initialize().then((_) {
          if (mounted) {
            setState(() {
              isLoading = false;
              isControllerInitialized = true;
            });
          }
        }).catchError((error) {
          if (mounted) {
            setState(() {
              isLoading = false;
            });
          }
          print("Error initializing video: $error");
        });
      */
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      print("Error fetching video details: $e");
    }
  }

  // ✅ Get video details (static or dynamic)
  Map<String, dynamic>? _getVideoDetails() {
    // First check static data
    final staticData = staticVideoDetails[widget.videoId];
    if (staticData != null) {
      return staticData;
    }

    // If no static data, create dynamic data from widget properties
    if (widget.title.isNotEmpty) {
      return {
        'title': widget.title,
        'subtitle':
            widget.title, // Use title as subtitle if no separate subtitle
        'description':
            'Explore this amazing ${widget.title} experience. Discover beautiful moments and create unforgettable memories.',
        'categoryName': 'Popular Destination',
        'userName': 'Explorer',
        'videoUrl': null, // No video for API items
      };
    }

    return null;
  }

  @override
  void dispose() {
    print("🧹 Disposing video controller");
    try {
      _controller?.dispose();
      print("✅ Video controller disposed successfully");
    } catch (e) {
      print("⚠️ Error disposing controller: $e");
    }
    super.dispose();
  }

  // Responsive sizing methods
  double _getHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 120; // Large tablets - centered content
    if (width >= 900) return 80; // iPad landscape
    if (width >= 600) return 40; // iPad portrait
    return 16; // Phone
  }

  double _getVerticalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 24;
    if (width >= 600) return 20;
    return 16;
  }

  double _getTitleFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 28;
    if (width >= 600) return 24;
    return 22;
  }

  double _getDescriptionFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 18;
    if (width >= 600) return 17;
    return 16;
  }

  double _getInfoFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 17;
    if (width >= 600) return 16;
    return 16;
  }

  double _getIconSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 56;
    if (width >= 600) return 48;
    return 40;
  }

  double _getVideoHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) return 400;
    if (width >= 600) return 350;
    return 250;
  }

  double _getBorderRadius(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 600) return 16;
    return 12;
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = _getHorizontalPadding(context);
    final verticalPadding = _getVerticalPadding(context);
    final titleFontSize = _getTitleFontSize(context);
    final descriptionFontSize = _getDescriptionFontSize(context);
    final infoFontSize = _getInfoFontSize(context);
    final iconSize = _getIconSize(context);
    final videoHeight = _getVideoHeight(context);
    final borderRadius = _getBorderRadius(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    // ✅ Get static video details
    final videoDetails = _getVideoDetails();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryBlue,
        title: Text(widget.title),
        elevation: 4,
        centerTitle: isTablet,
      ),
      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColor.primaryBlue,
                ),
              )
              : videoDetails == null
              ? Center(
                child: Padding(
                  padding: EdgeInsets.all(horizontalPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: iconSize * 1.5,
                        color: Colors.grey,
                      ),
                      SizedBox(height: verticalPadding),
                      const Text(
                        'Failed to load video details',
                        style: TextStyle(fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
              : SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // For very large screens, limit content width
                    final maxWidth =
                        constraints.maxWidth > 1200
                            ? 1200.0
                            : constraints.maxWidth;

                    return Center(
                      child: Container(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                            vertical: verticalPadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Video Player
                              _buildVideoPlayer(
                                videoHeight: videoHeight,
                                borderRadius: borderRadius,
                              ),
                              SizedBox(height: verticalPadding),

                              // Video Controls (only show if there's a video and not an image)
                              if (widget.imageUrl.isEmpty &&
                                  videoDetails['videoUrl'] != null &&
                                  isControllerInitialized &&
                                  _controller != null) ...[
                                _buildVideoControls(iconSize: iconSize),
                                SizedBox(height: verticalPadding * 1.5),
                              ] else
                                SizedBox(height: verticalPadding * 1.5),

                              // Title
                              Text(
                                videoDetails['title'],
                                style: TextStyle(
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.w700,
                                  height: 1.3,
                                ),
                              ),
                              SizedBox(height: verticalPadding * 0.5),

                              // Description
                              Text(
                                videoDetails['description'],
                                style: TextStyle(
                                  fontSize: descriptionFontSize,
                                  color: Colors.grey[800],
                                  height: 1.6,
                                ),
                              ),
                              SizedBox(height: verticalPadding * 1.5),

                              // Info Cards
                              _buildInfoCard(
                                videoDetails: videoDetails,
                                infoFontSize: infoFontSize,
                                borderRadius: borderRadius,
                                isTablet: isTablet,
                              ),
                              SizedBox(height: verticalPadding),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
    );
  }

  Widget _buildVideoPlayer({
    required double videoHeight,
    required double borderRadius,
  }) {
    // For popular now cards, always show image instead of video
    if (widget.imageUrl.isNotEmpty) {
      return _buildImageDisplay(
        videoHeight: videoHeight,
        borderRadius: borderRadius,
      );
    }

    // Fallback for other cases
    final videoDetails = _getVideoDetails();
    final hasVideo = videoDetails != null && videoDetails['videoUrl'] != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child:
            hasVideo &&
                    isControllerInitialized &&
                    _controller != null &&
                    _controller!.value.isInitialized
                ? AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                )
                : widget.imageUrl.isNotEmpty
                ? Container(
                  height: videoHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(borderRadius),
                    child: Image.network(
                      'https://s1.gyanpith.com/api/${widget.imageUrl}',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: videoHeight,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: videoHeight,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              size: 50,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: videoHeight,
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                    ),
                  ),
                )
                : Container(
                  height: videoHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(borderRadius),
                    color: isLoading ? Colors.black : Colors.grey[300],
                  ),
                  child: Center(
                    child:
                        isLoading
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : const Text(
                              'Content not available',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                  ),
                ),
      ),
    );
  }

  // 🖼️ Build image display with tap to view full image
  Widget _buildImageDisplay({
    required double videoHeight,
    required double borderRadius,
  }) {
    // Check if imageUrl is already a full URL or needs base URL
    String imageUrl;
    if (widget.imageUrl.startsWith('http')) {
      imageUrl = widget.imageUrl; // Already full URL
    } else {
      imageUrl =
          'https://s1.gyanpith.com/api/${widget.imageUrl}'; // Add base URL
    }

    print("🖼️ IMAGE DEBUG:");
    print("   - Widget imageUrl: '${widget.imageUrl}'");
    print("   - Final imageUrl: '$imageUrl'");
    print("   - ImageUrl empty: ${widget.imageUrl.isEmpty}");

    return GestureDetector(
      onTap: () {
        // Show full screen image
        _showFullScreenImage(imageUrl);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Container(
            height: videoHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Stack(
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: videoHeight,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: videoHeight,
                        color: Colors.grey[200],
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
                      print("❌ IMAGE LOAD ERROR:");
                      print("   - URL: '$imageUrl'");
                      print("   - Error: $error");
                      return Container(
                        height: videoHeight,
                        color: Colors.grey[300],
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported,
                                size: 50,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Image failed to load',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // Tap indicator
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.zoom_in, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔍 Show full screen image
  void _showFullScreenImage(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.9),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(10),
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 100,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVideoControls({required double iconSize}) {
    if (!isControllerInitialized ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            iconSize: iconSize,
            icon: Icon(
              _controller!.value.isPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
              color: AppColor.primaryBlue,
            ),
            onPressed: () {
              setState(() {
                _controller!.value.isPlaying
                    ? _controller!.pause()
                    : _controller!.play();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required Map<String, dynamic>? videoDetails, // ✅ Add this parameter
    required double infoFontSize,
    required double borderRadius,
    required bool isTablet,
  }) {
    if (videoDetails == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      padding: EdgeInsets.all(isTablet ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoTile(
            "📂 Category",
            videoDetails['categoryName'], // ✅ Fixed
            infoFontSize,
          ),
          SizedBox(height: isTablet ? 16 : 12),
          _infoTile(
            "👤 Created by",
            videoDetails['userName'], // ✅ Fixed
            infoFontSize,
          ),
          SizedBox(height: isTablet ? 16 : 12),
          _infoTile(
            "🎬 Subtitle",
            videoDetails['subtitle'], // ✅ Fixed
            infoFontSize,
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value, double fontSize) {
    return RichText(
      text: TextSpan(
        text: "$label: ",
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w400,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

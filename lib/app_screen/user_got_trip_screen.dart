import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hobosworld/app_api/api_services.dart';
import 'package:hobosworld/utils/color_app.dart';
import '../app_model/get_trip_model.dart';
import '../app_model/get_user_trip_detail_model.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({super.key});

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  late Future<List<GetTripModel>?> _gettrip;

  @override
  void initState() {
    super.initState();
    _gettrip = ApiServices.gettrip();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final isTablet = screenWidth > 600;

    // Responsive values
    final horizontalPadding = isTablet ? screenWidth * 0.1 : 16.0;
    final cardMargin = isTablet ? 12.0 : 8.0;
    final imageSize = isTablet ? 140.0 : 100.0;
    final titleFontSize = isTablet ? 22.0 : 18.0;
    final addressFontSize = isTablet ? 16.0 : 14.0;
    final iconSize = isTablet ? 22.0 : 18.0;
    final cardPadding = isTablet ? 12.0 : 8.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Trips',
          style: TextStyle(
            fontSize: isTablet ? 22 : 18,
          ),
        ),
        backgroundColor: AppColor.buttonBlue,
        centerTitle: true,
      ),
      body: FutureBuilder<List<GetTripModel>?>(
        future: _gettrip,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: isTablet ? 4 : 3,
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 32 : 20),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: TextStyle(
                    fontSize: isTablet ? 18 : 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.travel_explore,
                    size: isTablet ? 80 : 64,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: isTablet ? 20 : 16),
                  Text(
                    'No trips available',
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          } else {
            List<GetTripModel> tripList = snapshot.data!;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? 900 : double.infinity,
                ),
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isTablet ? 20 : 8,
                  ),
                  physics: BouncingScrollPhysics(),
                  itemCount: tripList.length,
                  itemBuilder: (context, index) {
                    final trip = tripList[index];
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => TripDetailScreen(tripId: trip.id));
                        print("check id ${trip.id}");
                      },
                      child: Card(
                        margin: EdgeInsets.only(bottom: cardMargin * 2),
                        elevation: isTablet ? 6 : 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            isTablet ? 16 : 12,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(cardPadding),
                          child: Row(
                            children: [
                              // Trip Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 14 : 10,
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: trip.image,
                                  width: imageSize,
                                  height: imageSize,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: imageSize,
                                    height: imageSize,
                                    color: Colors.grey.shade200,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: isTablet ? 3 : 2,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    width: imageSize,
                                    height: imageSize,
                                    color: Colors.grey.shade200,
                                    child: Icon(
                                      Icons.error,
                                      size: isTablet ? 40 : 32,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: isTablet ? 16 : 12),

                              // Trip Details
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      trip.name,
                                      style: TextStyle(
                                        fontSize: titleFontSize,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: isTablet ? 10 : 6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          color: Colors.blueGrey,
                                          size: iconSize,
                                        ),
                                        SizedBox(width: isTablet ? 6 : 4),
                                        Expanded(
                                          child: Text(
                                            trip.address,
                                            style: TextStyle(
                                              fontSize: addressFontSize,
                                              color: Colors.grey[600],
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Arrow Icon
                              Icon(
                                Icons.arrow_forward_ios,
                                size: isTablet ? 20 : 16,
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(width: isTablet ? 8 : 4),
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
        },
      ),
    );
  }
}

class TripDetailScreen extends StatefulWidget {
  final int tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Future<GetUserTripDetailModel> _fetchtripdetail;

  @override
  void initState() {
    super.initState();
    _fetchtripdetail = ApiServices.fetchtripdetail(widget.tripId);
    print("check api in getrip detail ${widget.tripId}");
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final isTablet = screenWidth > 600;

    // Responsive values
    final horizontalPadding = isTablet ? screenWidth * 0.12 : 16.0;
    final carouselHeight = isTablet ? 350.0 : 200.0;
    final titleFontSize = isTablet ? 28.0 : 24.0;
    final addressFontSize = isTablet ? 18.0 : 16.0;
    final descriptionFontSize = isTablet ? 18.0 : 16.0;
    final iconSize = isTablet ? 22.0 : 18.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Trip Details',
          style: TextStyle(
            fontSize: isTablet ? 22 : 18,
          ),
        ),
        backgroundColor: AppColor.buttonBlue,
        centerTitle: true,
      ),
      body: FutureBuilder<GetUserTripDetailModel>(
        future: _fetchtripdetail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: isTablet ? 4 : 3,
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 32 : 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: isTablet ? 80 : 64,
                      color: Colors.red.shade300,
                    ),
                    SizedBox(height: isTablet ? 20 : 16),
                    Text(
                      'Error: ${snapshot.error}',
                      style: TextStyle(
                        fontSize: isTablet ? 18 : 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: isTablet ? 80 : 64,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: isTablet ? 20 : 16),
                  Text(
                    'No data available',
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          } else {
            final trip = snapshot.data!;
            return SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 900 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Carousel Slider
                      if (trip.images != null && trip.images!.isNotEmpty)
                        CarouselSlider(
                          options: CarouselOptions(
                            height: carouselHeight,
                            viewportFraction: 1.0,
                            initialPage: 0,
                            enableInfiniteScroll: trip.images!.length > 1,
                            autoPlay: trip.images!.length > 1,
                            autoPlayInterval: Duration(seconds: 3),
                            autoPlayAnimationDuration:
                                Duration(milliseconds: 800),
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enlargeCenterPage: false,
                            enlargeFactor: 0.0,
                            scrollDirection: Axis.horizontal,
                          ),
                          items: trip.images!.map((imageUrl) {
                            return Builder(
                              builder: (BuildContext context) {
                                return Container(
                                  width: screenWidth,
                                  margin: EdgeInsets.zero,
                                  child: CachedNetworkImage(
                                    imageUrl: imageUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey.shade200,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: isTablet ? 4 : 3,
                                        ),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: Colors.grey.shade200,
                                      child: Icon(
                                        Icons.error,
                                        size: isTablet ? 60 : 48,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),

                      SizedBox(height: isTablet ? 24 : 12),

                      // Content Section
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Trip Name
                            Text(
                              trip.name ?? 'Unknown Trip',
                              style: TextStyle(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),

                            SizedBox(height: isTablet ? 12 : 6),

                            // Location
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: Colors.grey,
                                  size: iconSize,
                                ),
                                SizedBox(width: isTablet ? 8 : 4),
                                Expanded(
                                  child: Text(
                                    trip.address ?? 'No address',
                                    style: TextStyle(
                                      fontSize: addressFontSize,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: isTablet ? 24 : 12),

                            // Divider
                            Divider(
                              thickness: 1,
                              color: Colors.grey.shade300,
                            ),

                            SizedBox(height: isTablet ? 16 : 12),

                            // Description Label
                            Text(
                              'Description',
                              style: TextStyle(
                                fontSize: isTablet ? 20 : 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),

                            SizedBox(height: isTablet ? 12 : 8),

                            // Description Content
                            Text(
                              trip.description ?? 'No description available',
                              style: TextStyle(
                                fontSize: descriptionFontSize,
                                color: Colors.black87,
                                height: 1.6,
                              ),
                            ),

                            SizedBox(height: isTablet ? 40 : 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
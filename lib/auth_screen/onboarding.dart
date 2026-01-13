import 'package:carousel_indicator_simple/carousel_indicator_simple.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hobosworld/auth_screen/register_screen.dart';

import '../utils/color_app.dart';

class onboarding_screen extends StatefulWidget {
  const onboarding_screen({super.key});

  @override
  State<onboarding_screen> createState() => _onboarding_screenState();
}

class _onboarding_screenState extends State<onboarding_screen> {
  late PageController _pageController;
  int _currentPage = 0;
  late List<Slide> _slides;

  @override
  void initState() {
    super.initState();
    _currentPage = 0;

    _slides = [
      Slide("assets/freepick/introfive.png", provider.discover, provider.healthy),
      Slide("assets/freepick/introfour.png", provider.order, provider.orderthe),
      Slide("assets/freepick/introtwo.png", provider.lets, provider.cooking),
    ];

    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<Widget> _buildSlides() {
    return _slides.map(_buildSlide).toList();
  }

  Widget _buildSlide(Slide slide) {
    return Container(
      color: AppColor.background,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final screenWidth = constraints.maxWidth;
            final isTablet = screenWidth > 600;
            
            // Responsive image height calculation
            final imageHeight = isTablet 
                ? screenHeight * 0.5  // 50% of screen for tablets
                : screenHeight * 0.55; // 55% for phones

            return SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: isTablet ? 40 : 20),
                    Container(
                      height: imageHeight,
                      width: screenWidth,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 60 : 20,
                        vertical: isTablet ? 40 : 20,
                      ),
                      child: Image(
                        image: AssetImage(slide.image),
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: isTablet ? 20 : 10),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _handlingOnPageChanged(int page) {
    setState(() => _currentPage = page);
  }

  Widget sliderText(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final horizontalPadding = isTablet ? screenSize.width * 0.15 : 30.0;
    final fontSize = isTablet ? 28.0 : 22.0;
    final subTextSize = isTablet ? 18.0 : 14.0;
    final buttonWidth = isTablet ? screenSize.width * 0.4 : screenSize.width * 0.6;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: isTablet ? 35 : 30),
          SizedBox(
            width: screenSize.width,
            child: Text(
              _currentPage == 0
                  ? "Adventure is Calling!".tr
                  : _currentPage == 1
                      ? "Unleash Your Inner Explorer!".tr
                      : "One Life. One World. Explore It!".tr,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: fontSize,
                color: Colors.white,
                fontFamily: 'SofiaProBold',
                height: 1.3,
              ),
            ),
          ),
          SizedBox(height: isTablet ? 20 : 15),
          SizedBox(
            width: isTablet ? screenSize.width * 0.7 : screenSize.width * 0.90,
            child: Text(
              _currentPage == 0
                  ? "Pack your bags, set your soul free, and let the journey begin".tr
                  : _currentPage == 1
                      ? "From forests to deserts, embark on adventures that define you.".tr
                      : "Adventure awaits at every turn. Make the most of it!".tr,
              textAlign: TextAlign.center,
              maxLines: 3,
              style: TextStyle(
                fontSize: subTextSize,
                color: Colors.white,
                height: 1.6,
              ),
            ),
          ),
          SizedBox(height: isTablet ? 20 : 15),
          CarouselIndicatorSimple(
            itemsCount: 3,
            activeIndex: _currentPage,
            activeIndicatorColor: AppColor.darkBlue,
            inactiveIndicatorColor: AppColor.darkBlue.withOpacity(0.5),
          ),
          SizedBox(height: isTablet ? 35 : 30),
          ElevatedButton(
            onPressed: () {
              if (_currentPage < 2) {
                _pageController.animateToPage(
                  _currentPage + 1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              } else {
                Get.off(() => register_screen());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColor.darkBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              minimumSize: Size(buttonWidth, isTablet ? 55 : 45),
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 40 : 30,
                vertical: isTablet ? 16 : 12,
              ),
            ),
            child: Text(
              _currentPage < 2 ? "Next" : "Start",
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: isTablet ? 20 : 15),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isTablet = screenSize.width > 600;
    final bottomContainerHeight = isTablet ? 320.0 : 250.0;

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            PageView(
              controller: _pageController,
              onPageChanged: _handlingOnPageChanged,
              physics: const BouncingScrollPhysics(),
              children: _buildSlides(),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: bottomContainerHeight,
                width: screenSize.width,
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: sliderText(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Slide {
  String image;
  String heading;
  String subtext;

  Slide(this.image, this.heading, this.subtext);
}

class provider {
  static String discover = "Adventure is Calling!";
  static String healthy =
      "Pack your bags, set your soul free, and let the journey begin";
  static String order = "Unleash Your Inner Explorer!";
  static String orderthe =
      "From forests to deserts, embark on adventures that define you.";
  static String lets = "One Life. One World. Explore It!";
  static String cooking =
      "Adventure awaits at every turn. Make the most of it!";
  static String getstart = "Get Started";
  static String skip = "Skip";
  static String next = "Next";
}
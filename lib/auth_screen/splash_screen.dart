import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app_screen/home_screen.dart';
import '../utils/color_app.dart';
import '../utils/sharedPrefManager.dart';

class splash_screen extends StatefulWidget {
  const splash_screen({super.key});

  @override
  State<splash_screen> createState() => _splash_screenState();
}

class _splash_screenState extends State<splash_screen> {
  @override
  void initState() {
    super.initState();
    _checkLoginAndNavigate();
  }

  // 🏠 Always navigate to home screen regardless of login status
  Future<void> _checkLoginAndNavigate() async {
    // Show splash for 3 seconds
    await Future.delayed(Duration(seconds: 3));

    // Check login status for logging purposes
    bool isLoggedIn = await SharedPrefManager.instance.isUserLoggedIn;

    if (isLoggedIn) {
      print("✅ User is logged in - going to home screen");
    } else {
      print(
        "🏠 User not logged in - still going to home screen (home first approach)",
      );
    }

    // 🏠 Always go to home screen
    Get.off(() => home_screen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/haikei/circlebg.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/freepick/traveling.png',
                  height: 250,
                  fit: BoxFit.cover,
                ),
                SizedBox(height: 20),
                Text(
                  "Travel, enjoy and live a new and full life",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Find beautiful tourist destinations at affordable prices",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                SizedBox(height: 30),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  onPressed: () async {
                    // 🏠 Get Started button - always go to home screen
                    bool isLoggedIn =
                        await SharedPrefManager.instance.isUserLoggedIn;

                    if (isLoggedIn) {
                      print("✅ User is logged in - going to home screen");
                    } else {
                      print(
                        "🏠 User not logged in - still going to home screen (home first approach)",
                      );
                    }

                    // 🏠 Always go to home screen
                    Get.off(() => home_screen());
                  },
                  child: Text(
                    "Get Started",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

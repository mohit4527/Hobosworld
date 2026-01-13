import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:hobosworld/app_screen/home_screen.dart';
import 'package:hobosworld/app_screen/profile_screen.dart';
import 'package:hobosworld/app_screen/video_screen.dart';
import 'package:hobosworld/utils//color_app.dart';


class mainpage extends StatefulWidget {
  const mainpage({super.key});

  @override
  State<mainpage> createState() => _mainpageState();
}

class _mainpageState extends State<mainpage> {
  int _currentIndex = 0;

  final List<Widget> _selectIndex = <Widget>[
    home_screen(),
    video_screen(),
    profile_screen(),
  ];

  void _onItemTaped(int index){
    setState(() {
      _currentIndex = index;
    });
  }


  @override
  void initState() {
    super.initState();

    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.contains(ConnectivityResult.none)) {
        // No internet
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Disconnected'),
            content: Text('Please connect to the internet'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              )
            ],
          ),
        );
      } else {
        print("Internet connected ✅");
      }
    });

  }



  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        bool exitApp = await _showExitDialog(context);
        return exitApp; // If true, exit the app; if false, stay
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Show the selected page content here
            _selectIndex.elementAt(_currentIndex),
            //
            // Floating Bottom Navigation



            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18), // 30px gap from the bottom
                child: Container(
                  width: 280, // Custom width
                  height: 55, // Height of Bottom Navigation
                  decoration: BoxDecoration(
                    color: AppColor.buttonBlue,
                    borderRadius: BorderRadius.circular(20), // Rounded corners
                    boxShadow:[
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: BottomNavigationBar(
                    backgroundColor: Colors.transparent, // Transparent to show rounded corners
                    type: BottomNavigationBarType.fixed,
                    selectedItemColor: AppColor.buttonOrange,
                    unselectedItemColor: Colors.grey[400],
                    showSelectedLabels: true,
                    showUnselectedLabels: false,
                    iconSize: 20,
                    elevation: 0, // No elevation for BottomNavigationBar itself
                    items: [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.video_library_rounded),
                        label: 'Videos',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person),
                        label: 'Profile',
                      ),

                    ],
                    currentIndex: _currentIndex,
                    onTap: _onItemTaped,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Row(
          children: [
            Icon(Icons.exit_to_app, color: AppColor.darkBlue),
            SizedBox(width: 10),
            Text(
              "Exit App?",
              style: TextStyle(color: AppColor.darkBlue),
            ),
          ],
        ),
        content: Text(
          "Are you sure you want to exit from this app?",
          style: TextStyle(color: AppColor.darkBlue),
        ),
        actions: [
          TextButton.icon(
            icon: Icon(Icons.cancel, color: AppColor.primaryBlue),
            label: Text(
              "No",
              style: TextStyle(color: AppColor.primaryBlue),
            ),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton.icon(
            icon: Icon(Icons.check_circle, color: AppColor.darkBlue),
            label: Text(
              "Yes",
              style: TextStyle(color: AppColor.darkBlue),
            ),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      )
    ) ??
        false; // Default false if dialog is dismissed
  }

}

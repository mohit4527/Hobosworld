import 'package:flutter/material.dart';
import 'package:hobosworld/auth_screen/splash_screen.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Sorry, no internet connection.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // You can add logic to retry the connection check here
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => splash_screen()),
                );
              },
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

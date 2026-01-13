
import 'package:flutter/material.dart';
import 'package:hobosworld/app_model/slider_model.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

Future<List<Map<String, String>>> fetchCourses() async {
  await Future.delayed(Duration(milliseconds: 100)); // Simulating API delay
  return [
    {
      "title": "Top Hills Places",
      "image":
      "https://tse4.mm.bing.net/th?id=OIP.AjD5MJM73q4ISQm9cBAEswHaHa&pid=Api&P=0&h=180"
    },
    {
      "title": "Adventure Hills",
      "image":
      "https://tse1.mm.bing.net/th?id=OIP.d7o6par0BjoTbb_URe93OAHaE7&pid=Api&P=0&h=180"
    },
    {
      "title": "Popular Adventure",
      "image":
      "https://tse4.mm.bing.net/th?id=OIP.7mjyKWBD-UKvHEHzC9C8CQHaEK&pid=Api&P=0&h=180"
    },
    {
      "title": "Rishikesh",
      "image":
      "https://tse1.mm.bing.net/th?id=OIP.vnZ3BJW5psMs3CoGp413ugHaE8&pid=Api&P=0&h=180"
    }
  ];
}

// home screen pr jo hai uske ilye
Future<List<Map<String, String>>> fetchitems() async {
  await Future.delayed(Duration(milliseconds: 100));
  return [
  {
    'image': 'https://tse4.mm.bing.net/th?id=OIP.Gjia9fukF5tPenebgGrE3gHaDL&pid=Api&P=0&h=180',
    'title': 'Beautiful Beach',
    'location': 'Goa, India'
  },
  {
    'image': 'https://tse4.mm.bing.net/th?id=OIP.xN4qH1M-GM5JHbVmjloA_AHaEo&pid=Api&P=0&h=180',
    'title': 'Mountain View',
    'location': 'Manali, India'
  },
  {
    'image': 'https://tse4.mm.bing.net/th?id=OIP.u7tL4kQx9D4O6ZmUoc6T4QHaE8&pid=Api&P=0&h=180',
    'title': 'City Skyline',
    'location': 'Mumbai, India'
  },
];
 }

 //=============== home screen popular now data



// Widget buildCard({required String title, required String imageUrl}) {
//   return Card(
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.circular(15),
//     ),
//     elevation: 5,
//     shadowColor: Colors.blueGrey.withOpacity(0.5),
//     child: ClipRRect(
//       borderRadius: BorderRadius.circular(15),
//       child: Stack(
//         children: [
//           Image.network(
//             imageUrl,
//             width: 160,
//             height: 200,
//             fit: BoxFit.cover,
//           ),
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Colors.black.withOpacity(0.8),
//                     Colors.transparent,
//                   ],
//                   begin: Alignment.bottomCenter, // Start from bottom
//                   end: Alignment.topCenter, // Fade out upwards
//                 ),
//               ),
//               child: Text(
//                title, // Title for each image
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// yaha se alag data hai slider card ke liye hai ye data


// ye call kraana hai courselslider ke liye futurebuilder mai jaha slider mai dynamic data show krana hai
Widget CardItem(BuildContext context, CardSliderModel item) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      image: DecorationImage(
        image: NetworkImage(item.image),
        fit: BoxFit.cover,
      ),
    ),
    child: Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.center,
                colors: [
                  item.color.withOpacity(0.9),
                  item.color.withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          top: 25,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                item.subtitle,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          bottom: 20,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              item.buttonText,
              style: TextStyle(
                color: item.color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

final List<Map<String, dynamic>> cardData = [
  {
    "title": "Summits & Soulmates",
    "subtitle": "Together, we conquermountains and \nmake memories.",
    "image": "https://tse4.mm.bing.net/th?id=OIP.8UNcOLapipKz6gfXLCS8XAHaEo&pid=Api&P=0&h=180",
    "color": Colors.blue, // 1st card ka color
    "buttonText": "Start",
  },
  {
    "title": "Where Land Meets the Infinite\n Blue",
    "subtitle": "Step into the wild, let the ocean\n be your guide.",
    "image": "https://tse4.mm.bing.net/th?id=OIP.lutwU0zETQcmMi2n0gzOSQHaDK&pid=Api&P=0&h=180",
    "color": Colors.green, // 2nd card ka color
    "buttonText": "Enroll",
  },
  {
    "title": "Chasing Heights, Embracing \nHorizons",
    "subtitle": "A journey beyond limits, where every \nstep is a story.",
    "image": "https://tse2.mm.bing.net/th?id=OIP.WCvhO51s308HruQNDM3dDgHaDd&pid=Api&P=0&h=180",
    "color": Colors.blueGrey, // 1st card ka color
    "buttonText": "Start",
  },
  {
    "title": "Ride the Waves, Rule the\n Sand!",
    "subtitle": "Experience the thrill of speed where the\n ocean meets adventure.",
    "image": "https://tse3.mm.bing.net/th?id=OIP.zjQJ8TVJjOwetRJNncKanAHaE8&pid=Api&P=0&h=180",
    "color": Colors.orange, // 3rd card ka color
    "buttonText": "Join Now",
  },
];



// Widget cardItem(BuildContext context, Map<String, dynamic> item) {
//   return Container(
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(15),
//       image: DecorationImage(
//         image: NetworkImage(item['image']), // Background image
//         fit: BoxFit.cover,
//       ),
//     ),
//     child: Stack(
//       children: [
//         // Gradient Overlay
//         Positioned.fill(
//           child: Container(
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(15),
//               gradient: LinearGradient(
//                 begin: Alignment.centerLeft,
//                 end: Alignment.center,
//                 colors: [
//                   (item['color'] as Color).withOpacity(0.9), // Dynamic color at Left
//                   (item['color'] as Color).withOpacity(0.3), // Transparent at Center
//                 ],
//               ),
//             ),
//           ),
//         ),
//         // Text Content
//         Positioned(
//           left: 20,
//           top: 25,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 item['title'],
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 5),
//               Text(
//                 item['subtitle'],
//                 style: TextStyle(
//                   color: Colors.white70,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         // Button
//         Positioned(
//           left: 20,
//           bottom: 20,
//           child: Container(
//             padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: Text(
//               item['buttonText'],
//               style: TextStyle(
//                 color: item['color'],
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

Widget cardItem(BuildContext context, CardSliderModel item) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(15),
    child: Stack(
      fit: StackFit.expand,
      children: [
        // Image with fallback and loading
        Image.network(
          item.image ?? '',
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Image.network(
              'https://tse3.mm.bing.net/th?id=OIP.GIcYCS1tl4mHcDmO9m2YHgHaGo&pid=Api&P=0&h=180',
              fit: BoxFit.cover,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Image.network(
              'https://tse3.mm.bing.net/th?id=OIP.GIcYCS1tl4mHcDmO9m2YHgHaGo&pid=Api&P=0&h=180',
              fit: BoxFit.cover,
            );
          },
        ),

        // Gradient Overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.center,
              colors: [
                item.color.withOpacity(0.9),
                item.color.withOpacity(0.3),
              ],
            ),
          ),
        ),

        // Text Content
        Positioned(
          left: 20,
          top: 25,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                item.subtitle,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        // Button
        Positioned(
          left: 20,
          bottom: 20,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              item.buttonText,
              style: TextStyle(
                color: item.color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}


final List<String> videoUrls = [
  'https://www.youtube.com/watch?v=mQkdJcDbwB8&pp=ygUYdGhyaWxsZXIgYWR2ZW50dXJlIHZpZGVv',
  'https://www.youtube.com/watch?v=jwErAY9QjMA&pp=ygUYdGhyaWxsZXIgYWR2ZW50dXJlIHZpZGVv',
  'https://www.youtube.com/watch?v=2Vv-BfVoq4g'
];
String getVideoId(String url) {
  return YoutubePlayer.convertUrlToId(url) ?? '';
}


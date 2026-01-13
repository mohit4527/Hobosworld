// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
// import 'package:get/get.dart';
// import 'package:hobosworld/app_screen/popular_now_packages_screen/populuar_detail_page.dart';
//
// import '../../utils/color_app.dart';
//
// class top_destination_screen extends StatefulWidget {
//   final String title;
//   top_destination_screen({required this.title});
//
//   @override
//   State<top_destination_screen> createState() => _top_destination_screenState();
// }
//
// class _top_destination_screenState extends State<top_destination_screen> {
//
//   // Dummy Data for different grid contents
//   final List<String> videoThumbnails = [
//     'https://tse4.mm.bing.net/th?id=OIP.DPI96NRbY9KVDj49y7J3cQHaFA&pid=Api&P=0&h=180',
//     'https://tse3.mm.bing.net/th?id=OIP.pRsoVjLEIu7aPw1amdydVgHaEc&pid=Api&P=0&h=180',
//     'https://tse4.mm.bing.net/th?id=OIP.34PpEjRHvw_tlfGfSzXu4gHaFx&pid=Api&P=0&h=180',
//     'https://tse4.mm.bing.net/th?id=OIP.6i7pk4T7I4DBNijtXU4jIAHaDm&pid=Api&P=0&h=180',
//     'https://tse3.mm.bing.net/th?id=OIP.m8aPovUBAz9kTPc387WraAHaEo&pid=Api&P=0&h=180',
//   ];
//
//   final List<String> videoTitles = [
//     'Kedarnath',
//     'Manali',
//     'Shimla',
//     'Rishikesh',
//     'Best Trip'
//   ];
//
//
//   @override
//   Widget build(BuildContext context) {
//     // Based on title, change the grid content
//     return Scaffold(
//         appBar: AppBar(
//           backgroundColor:AppColor.primaryBlue,
//           title: Text(widget.title),
//         ),
//         body: Padding(
//           padding: EdgeInsets.all(10),
//           child: StaggeredGrid.count(
//             crossAxisCount: 2,
//             mainAxisSpacing: 10,
//             crossAxisSpacing: 10,
//             children: List.generate(videoThumbnails.length, (index) {
//               return GestureDetector(
//                 onTap: (){
//                   Get.to(()=>DestinationDetailsScreen(imageUrl: videoThumbnails[index], title: videoTitles[index]));
//                 },
//                 child: Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: Image.network(
//                         videoThumbnails[index],
//                         width: double.infinity,
//                         height: (index % 2 == 0) ? 140 : 180, // Alternate Heights
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                     Container(
//                       width: double.infinity,  // Full width le raha hai
//                       height: (index % 2 == 0) ? 140 : 180, // Image ke size jitna height
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(12),
//                         gradient: LinearGradient(
//                           begin: Alignment.bottomCenter,
//                           end: Alignment.topCenter,
//                           colors: [
//                             Colors.black.withOpacity(0.8), // More opacity for visibility
//                             Colors.transparent,
//                           ],
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       bottom: 10,
//                       right: 10,
//                       child: Text(
//                         videoTitles[index],
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }),
//           ),
//         )
//
//     );
//   }
// }
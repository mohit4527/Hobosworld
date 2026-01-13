import 'package:flutter/material.dart';

class CardSliderModel {
  final int id;
  final String title;
  final String subtitle;
  final String image;
  final Color color;
  final String buttonText;

  CardSliderModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.color,
    required this.buttonText,
  });

  // Factory constructor for converting JSON to model with null safety
  factory CardSliderModel.fromJson(Map<String, dynamic> json) {
    // Default button texts based on position
    String getDefaultButtonText(int position) {
      position = position % 4;
      switch (position) {
        case 0:
          return "Start";
        case 1:
          return "Enroll";
        case 2:
          return "Start";
        case 3:
          return "Join Now";
        default:
          return "Start";
      }
    }

    // Handle null values and ensure type safety
    return CardSliderModel(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? 'Adventure Awaits',
      subtitle: json['subtitle']?.toString() ?? 'Explore the world of adventures',
      image: json['image']?.toString() ?? 'https://placeholder.com/400x200',
      color: getColorFromString(json['color']?.toString(), json['position'] ?? 0),
      buttonText: json['buttonText']?.toString() ?? getDefaultButtonText(json['position'] ?? 0),
    );
  }

  // Helper function to convert string to Color with null safety
  static Color getColorFromString(String? colorString, int position) {
    if (colorString == null || colorString.isEmpty) {
      // Assign colors based on position if color string is null or empty
      position = position % 4;
      switch (position) {
        case 0:
          return Colors.blue;
        case 1:
          return Colors.green;
        case 2:
          return Colors.blueGrey;
        case 3:
          return Colors.orange;
        default:
          return Colors.blue;
      }
    }

    // Handle color string if provided
    switch (colorString.toLowerCase()) {
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'bluegrey':
      case 'blue_grey':
      case 'blue grey':
        return Colors.blueGrey;
      default:
        return Colors.blue;
    }
  }
}
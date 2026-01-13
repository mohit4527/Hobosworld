import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hobosworld/app_api/constants.dart';
import 'package:hobosworld/app_model/get_user_trip_detail_model.dart';
import 'package:hobosworld/app_model/popular_category_model.dart';
import 'package:hobosworld/app_model/popular_now_model.dart';
import 'package:hobosworld/app_model/video_youtube_model.dart';
import 'package:http/http.dart' as http;

import '../app_model/banner_model.dart';
import '../app_model/get_trip_model.dart';
import '../app_model/home_intro_detail_model.dart';
import '../app_model/popular_api_model.dart' as PopularAPI;
import '../app_model/popular_detail_model.dart';
import '../app_model/reward_model.dart';
import '../app_model/show_video_category_model.dart';
import '../app_model/slider_model.dart';
import '../app_model/user_model.dart';
import '../app_model/video_upload_model.dart';
import '../app_model/intro_videos_model.dart';
import '../utils/sharedPrefManager.dart';

class ApiServices {
  static String? errorMessage;

  // ✅ NEW AUTHENTICATION APIS

  // Register API
  static Future<Map<String, dynamic>?> registerUser({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    File? imageFile,
  }) async {
    print('\n🚀 ========== REGISTER API START ==========');
    print('📧 Email: $email');
    print('👤 Name: $name');
    print('📱 Phone: $phoneNumber');
    print('🔐 Password: ${password.isNotEmpty ? "[PROVIDED]" : "[EMPTY]"}');
    print('🖼️ Image: ${imageFile != null ? "[PROVIDED]" : "[NOT PROVIDED]"}');

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/auth/register');
      print('🌐 API URL: $url');

      // Create multipart request
      final request = http.MultipartRequest('POST', url);

      // Add form fields
      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['password'] = password;
      request.fields['phoneNumber'] = phoneNumber;

      // Add image file if provided
      if (imageFile != null) {
        final imageStream = http.ByteStream(imageFile.openRead());
        final imageLength = await imageFile.length();
        final multipartFile = http.MultipartFile(
          'img',
          imageStream,
          imageLength,
          filename: 'profile_image.jpg',
        );
        request.files.add(multipartFile);
        print('📷 Image file added to request');
      }

      print('📦 Request Fields: ${request.fields}');
      print('📦 Files Count: ${request.files.length}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📤 Register Response Status: ${response.statusCode}');
      print('📤 Register Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true) {
          // Save complete user data and token after registration
          await SharedPrefManager.instance.saveUserFromApiResponse(jsonData);
          print('✅ REGISTRATION SUCCESSFUL - User data saved!');
          print('🚀 ========== REGISTER API END ==========\n');
          return jsonData;
        } else {
          print('❌ Registration failed: ${jsonData['message']}');
        }
      } else {
        print('❌ HTTP Error: Status ${response.statusCode}');
      }
      print('🚀 ========== REGISTER API END ==========\n');
      return null;
    } catch (e) {
      print('❌ Register Exception: $e');
      print('🚀 ========== REGISTER API END ==========\n');
      return null;
    }
  }

  // Login API
  static Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    print('\n🔐 ========== LOGIN API START ==========');
    print('📧 Email: $email');
    print('🔐 Password: ${password.isNotEmpty ? "[PROVIDED]" : "[EMPTY]"}');

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/auth/login');
      print('🌐 API URL: $url');

      final requestBody = {'email': email, 'password': password};
      print('📦 Request Body: $requestBody');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📤 Login Response Status: ${response.statusCode}');
      print('📤 Login Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true) {
          // Save complete user data and token
          await SharedPrefManager.instance.saveUserFromApiResponse(jsonData);
          print('✅ LOGIN SUCCESSFUL - User data saved!');
          print('🔐 ========== LOGIN API END ==========\n');
          return jsonData;
        } else {
          print('❌ Login failed: ${jsonData['message']}');
        }
      } else {
        print('❌ HTTP Error: Status ${response.statusCode}');
      }
      print('🔐 ========== LOGIN API END ==========\n');
      return null;
    } catch (e) {
      print('❌ Login Exception: $e');
      print('🔐 ========== LOGIN API END ==========\n');
      return null;
    }
  }

  // Get Profile API
  static Future<Map<String, dynamic>?> getUserProfile() async {
    print('\n👤 ========== GET PROFILE API START ==========');

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('👤 ========== GET PROFILE API END ==========\n');
        return null;
      }
      print('🎫 Token Found: ${token.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.BaseUrl}/auth/profile');
      print('🌐 API URL: $url');
      print('🔑 Authorization Header: Bearer ${token.substring(0, 20)}...');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📤 Get Profile Response Status: ${response.statusCode}');
      print('📤 Get Profile Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true) {
          print('✅ PROFILE FETCHED SUCCESSFULLY!');
          print('👤 User Data: ${jsonData['user']}');
          print('👤 ========== GET PROFILE API END ==========\n');
          return jsonData;
        } else {
          print('❌ Profile fetch failed: ${jsonData['message']}');
        }
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
      } else {
        print('❌ HTTP Error: Status ${response.statusCode}');
      }
      print('👤 ========== GET PROFILE API END ==========\n');
      return null;
    } catch (e) {
      print('❌ Get Profile Exception: $e');
      print('👤 ========== GET PROFILE API END ==========\n');
      return null;
    }
  }

  // Update Profile API
  static Future<Map<String, dynamic>?> updateUserProfile({
    String? name,
    String? email,
    String? phone,
    String? password,
  }) async {
    print('\n✏️ ========== UPDATE PROFILE API START ==========');
    print('👤 Name to update: ${name ?? "[NOT PROVIDED]"}');
    print('📧 Email to update: ${email ?? "[NOT PROVIDED]"}');
    print('📱 Phone to update: ${phone ?? "[NOT PROVIDED]"}');
    print(
      '🔐 Password to update: ${password != null ? "[PROVIDED]" : "[NOT PROVIDED]"}',
    );

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('✏️ ========== UPDATE PROFILE API END ==========\n');
        return null;
      }
      print('🎫 Token Found: ${token.substring(0, 20)}...');

      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (email != null) body['email'] = email;
      if (phone != null) body['phone'] = phone;
      if (password != null) body['password'] = password;
      print('📦 Request Body: $body');

      final url = Uri.parse('${AppConstants.BaseUrl}/auth/profile');
      print('🌐 API URL: $url');
      print('🔑 Authorization Header: Bearer ${token.substring(0, 20)}...');

      final response = await http
          .put(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(
            Duration(seconds: 30),
            onTimeout: () {
              print('⏰ Profile update request timeout');
              throw TimeoutException(
                'Profile update request timeout',
                Duration(seconds: 30),
              );
            },
          );

      print('📤 Update Profile Response Status: ${response.statusCode}');
      print('📤 Update Profile Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true) {
          print('✅ PROFILE UPDATED SUCCESSFULLY!');
          print('👤 Updated User Data: ${jsonData['user']}');
          print('✏️ ========== UPDATE PROFILE API END ==========\n');
          return jsonData;
        } else {
          print('❌ Profile update failed: ${jsonData['message']}');
        }
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
      } else {
        print('❌ HTTP Error: Status ${response.statusCode}');
      }
      print('✏️ ========== UPDATE PROFILE API END ==========\n');
      return null;
    } catch (e) {
      print('❌ Update Profile Exception: $e');
      print('✏️ ========== UPDATE PROFILE API END ==========\n');
      return null;
    }
  }

  // Update Profile with Image API
  static Future<Map<String, dynamic>?> updateUserProfileWithImage({
    String? name,
    String? email,
    String? phone,
    String? password,
    File? imageFile,
  }) async {
    print('\n🖼️ ========== UPDATE PROFILE WITH IMAGE API START ==========');
    print('👤 Name to update: ${name ?? "[NOT PROVIDED]"}');
    print('📧 Email to update: ${email ?? "[NOT PROVIDED]"}');
    print('📱 Phone to update: ${phone ?? "[NOT PROVIDED]"}');
    print(
      '🔐 Password to update: ${password != null ? "[PROVIDED]" : "[NOT PROVIDED]"}',
    );
    print('🖼️ Image: ${imageFile != null ? "[PROVIDED]" : "[NOT PROVIDED]"}');

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('🖼️ ========== UPDATE PROFILE WITH IMAGE API END ==========\n');
        return null;
      }
      print('🎫 Token Found: ${token.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.BaseUrl}/auth/profile');
      print('🌐 API URL: $url');

      // Create multipart request
      final request = http.MultipartRequest('PUT', url);

      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';

      // Add form fields if provided
      if (name != null) request.fields['name'] = name;
      if (email != null) request.fields['email'] = email;
      if (phone != null) request.fields['phone'] = phone;
      if (password != null) request.fields['password'] = password;

      // Add image file if provided
      if (imageFile != null) {
        final imageStream = http.ByteStream(imageFile.openRead());
        final imageLength = await imageFile.length();
        final multipartFile = http.MultipartFile(
          'img',
          imageStream,
          imageLength,
          filename: 'profile_image.jpg',
        );
        request.files.add(multipartFile);
        print('📷 Image file added to request');
      }

      print('📦 Request Fields: ${request.fields}');
      print('📦 Files Count: ${request.files.length}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📤 Update Profile Response Status: ${response.statusCode}');
      print('📤 Update Profile Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true) {
          // Update SharedPreferences with new data
          await SharedPrefManager.instance.saveUserFromApiResponse(jsonData);
          print('✅ PROFILE UPDATED SUCCESSFULLY WITH IMAGE!');
          print('👤 Updated User Data: ${jsonData['user']}');
          print(
            '🖼️ ========== UPDATE PROFILE WITH IMAGE API END ==========\n',
          );
          return jsonData;
        } else {
          print('❌ Profile update failed: ${jsonData['message']}');
        }
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
      } else {
        print('❌ HTTP Error: Status ${response.statusCode}');
      }
      print('🖼️ ========== UPDATE PROFILE WITH IMAGE API END ==========\n');
      return null;
    } catch (e) {
      print('❌ Update Profile with Image Exception: $e');
      print('🖼️ ========== UPDATE PROFILE WITH IMAGE API END ==========\n');
      return null;
    }
  }

  // ✅ END NEW AUTHENTICATION APIS

  // static Future<List<VideoData>> fetchVideoList() async {
  //   try {
  //     final url = Uri.parse('${AppConstants.BaseUrl}/show_uservideo');
  //     final response = await http.get(url);
  //
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //
  //       if (data['res']== "success") {
  //         List<VideoData> list = (data['data'] as List)
  //             .map((item) => VideoData.fromJson(item))
  //             .toList();
  //         return list;
  //       } else {
  //         throw Exception("Error: ${data['msg']}");
  //       }
  //     } else {
  //       throw Exception("Failed to load data: ${response.statusCode}");
  //     }
  //   } on SocketException {
  //     throw Exception("No Internet Connection");
  //   } catch (e) {
  //     throw Exception("Something went wrong: $e");
  //   }
  // }

  // Replace your fetchPopularList method in api_services.dart with this:

  // Replace your fetchPopularList method in api_services.dart with this:

  static Future<List<PopularCategoryModel>?> fetchPopularList() async {
    try {
      print("📡 Fetching popular categories...");

      final url = Uri.parse('${AppConstants.BaseUrl}/popular-categories');
      print("📡 URL: $url");

      final response = await http
          .get(url, headers: {"Accept": "application/json"})
          .timeout(Duration(seconds: 15));

      print("📡 Status Code: ${response.statusCode}");
      print("📡 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("📡 Decoded JSON: $jsonData");

        // ✅ FIX: Check for BOTH formats
        // Format 1: {"success": true, "data": [...]}  ← Your popular-categories API
        // Format 2: {"res": "success", "data": [...]} ← Your other APIs

        bool isSuccess = false;

        // Check if using "success" boolean format
        if (jsonData.containsKey('success') && jsonData['success'] == true) {
          isSuccess = true;
          print("📡 Using 'success' boolean format");
        }
        // Check if using "res" string format
        else if (jsonData.containsKey('res') &&
            jsonData['res'].toString().toLowerCase() == "success") {
          isSuccess = true;
          print("📡 Using 'res' string format");
        }

        if (isSuccess) {
          // ✅ Check if data exists
          if (jsonData['data'] != null && jsonData['data'] is List) {
            List<dynamic> jsonList = jsonData['data'];

            if (jsonList.isEmpty) {
              print("⚠️ Data array is empty - no categories available");
              return []; // Return empty list, not null
            }

            List<PopularCategoryModel> list =
                jsonList
                    .map((item) => PopularCategoryModel.fromJson(item))
                    .toList();

            print("✅ Successfully fetched ${list.length} categories");
            return list;
          } else {
            print("⚠️ 'data' key is null or not a list");
            return []; // Return empty list
          }
        } else {
          // ✅ Better error message
          String errorMsg =
              jsonData['msg'] ??
              jsonData['message'] ??
              'Unknown error from API';
          print("❌ API returned error: $errorMsg");
          throw Exception('API Error: $errorMsg');
        }
      } else {
        print("❌ HTTP Error: ${response.statusCode}");
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } on SocketException {
      print("❌ No Internet Connection");
      throw Exception('No Internet Connection');
    } on FormatException catch (e) {
      print("❌ Invalid JSON Format: $e");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("❌ Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("❌ Unexpected Error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  static Future<UserModel?> userRegistration(Map<String, dynamic> body) async {
    try {
      print('userRegistration Sending body: $body');

      final uri = Uri.parse('${AppConstants.BaseUrl}/sign_up');
      print("userRegistration API URL: $uri");

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json', // ✅ Changed to JSON
          'Accept': 'application/json',
        },
        body: jsonEncode(body), // ✅ Encode to JSON string
      );

      print("userRegistration Status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        print('userRegistration JSON Response: $jsonResponse');

        errorMessage = jsonResponse['message'];

        // ✅ Check for 'success' key instead of 'res'
        if (jsonResponse['success'] == true) {
          final userModel = UserModel.fromJson(jsonResponse['data']);
          await SharedPrefManager.instance.saveData(userModel);
          print("✅ Registration successful, user saved");
          return userModel;
        } else {
          print("❌ Server Message: $errorMessage");
          return null;
        }
      } else if (response.statusCode == 422) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        errorMessage = jsonResponse['message'] ?? 'Validation failed';
        print("⚠️ Validation Error: $errorMessage");
        return null;
      } else {
        errorMessage = 'Failed with status: ${response.statusCode}';
        print("❌ Error: $errorMessage");
        return null;
      }
    } on SocketException {
      errorMessage = 'No Internet connection';
      print("🌐 Error: $errorMessage");
      return null;
    } on TimeoutException {
      errorMessage = 'Connection Timeout';
      print("⏰ Error: $errorMessage");
      return null;
    } catch (e) {
      errorMessage = 'Exception: $e';
      print("❌ Exception: $e");
      return null;
    }
  }

  static Future<UserModel?> userLoggedIn(String email, String password) async {
    final url = Uri.parse('${AppConstants.BaseUrl}/login_email');
    print('🔹 userLogin URL: $url');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({"email": email, "password": password}),
      );

      print('🔹 userLogin Response Code: ${response.statusCode}');
      print('🔹 userLogin Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['success'] == true) {
          final data = jsonResponse['data'];
          final token = jsonResponse['token'];

          if (data != null && token != null) {
            final user = UserModel.fromJson(data);
            await SharedPrefManager.instance.saveData(user);
            await SharedPrefManager.instance.saveToken(token);
            return user;
          }
        } else {
          print('❌ Login failed: ${jsonResponse["message"]}');
        }
      } else {
        print('❌ Login failed with status code: ${response.statusCode}');
      }
      return null;
    } on SocketException {
      print('🌐 userLogin Error: No internet connection');
      return null;
    } on TimeoutException {
      print('⏰ userLogin Error: Request timeout');
      return null;
    } catch (e) {
      print('❌ userLogin Exception: $e');
      return null;
    }
  }

  // ❌ DEPRECATED: Old profile update method - replaced by updateUserProfile
  // This method was causing 404 errors due to incorrect endpoint
  @deprecated
  static Future<UserModel?> fetchProfile(Map<String, dynamic> body) async {
    print(
      "⚠️ WARNING: fetchProfile is deprecated. Use updateUserProfile instead.",
    );
    return null;
  }

  static Future<UserModel?> updateProfileImage(
    String userId,
    File imageFile,
  ) async {
    var url = Uri.parse('${AppConstants.BaseUrl}/update_profile_image');
    var request = http.MultipartRequest('POST', url);

    request.fields['user_id'] = userId;
    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      if (jsonResponse['res'] == 'success') {
        final data = UserModel.fromJson(jsonResponse['data']);
        await SharedPrefManager.instance.saveData(data);
        return data;
      } else {
        print("Server error: ${jsonResponse['msg']}");
        return null;
      }
    } else {
      print("HTTP Error: ${response.statusCode}");
      return null;
    }
  }

  // static Future<VideoData?> uploadVideo(
  //     File videoFile,
  //     File thumbnailFile,
  //     String title,
  //     String subtitle,
  //     String location,
  //     String description,
  //     ) async {
  //   var uri = Uri.parse('${AppConstants.BaseUrl}/add_video'); // Replace with your actual upload endpoint
  //   var request = http.MultipartRequest('POST', uri);
  //
  //   request.files.add(await http.MultipartFile.fromPath('videos', videoFile.path));
  //   request.files.add(await http.MultipartFile.fromPath('image', thumbnailFile.path));
  //   request.fields['title'] = title;
  //   request.fields['subtitle'] = subtitle;
  //   request.fields['location'] = location;
  //   request.fields['description'] = description;
  //
  //   var response = await request.send();
  //
  //   if (response.statusCode == 200) {
  //     var responseBody = await response.stream.bytesToString();
  //     var jsonResponse = json.decode(responseBody);
  //     if (jsonResponse['res'] == 'success') {
  //       return VideoData.fromJson(jsonResponse['data']);
  //     } else {
  //       throw Exception('yaha kuch error hai ${jsonResponse['message']}');
  //     }
  //   } else {
  //     throw Exception('Failed to upload video');
  //   }
  // }

  static Future<VideoData?> uploadVideo(
    File videoFile,
    File thumbnailFile,
    String userid,
    String title,
    String subtitle,
    String location,
    String id,
    String description,
  ) async {
    try {
      // Verify file existence
      if (!await videoFile.exists()) {
        throw Exception('Video file does not exist at: ${videoFile.path}');
      }
      if (!await thumbnailFile.exists()) {
        throw Exception(
          'Thumbnail file does not exist at: ${thumbnailFile.path}',
        );
      }

      print(id);

      var uri = Uri.parse('${AppConstants.BaseUrl}/add_video');
      var request = http.MultipartRequest('POST', uri);

      // Add files and fields
      request.files.add(
        await http.MultipartFile.fromPath('videos', videoFile.path),
      );
      request.files.add(
        await http.MultipartFile.fromPath('image', thumbnailFile.path),
      );
      request.fields['user_id'] = userid;
      request.fields['title'] = title;
      request.fields['subtitle'] = subtitle;
      request.fields['location'] = location;
      request.fields['category_id'] = id.toString();
      request.fields['description'] = description;

      // Add headers if needed
      // request.headers['Authorization'] = 'Bearer your_token_here';
      request.headers['Content-Type'] = 'multipart/form-data';

      // Send request with timeout
      var response = await request.send().timeout(
        Duration(seconds: 60),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      // Log response details
      print('Response status code: ${response.statusCode}');
      var responseBody = await response.stream.bytesToString();
      print('Response body: $responseBody');

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(responseBody);
        if (jsonResponse['res'] == 'success') {
          return VideoData.fromJson(jsonResponse['data']);
        } else {
          throw Exception('Upload failed: ${jsonResponse['message']}');
        }
      } else {
        throw Exception(
          'Failed to upload video: Status ${response.statusCode}, Body: $responseBody',
        );
      }
    } catch (e) {
      print('Error during upload: $e');
      throw Exception('Failed to upload video: $e');
    }
  }

  static Stream<List<VideoData>> fetchTripVideoStream() async* {
    print("\n🎬 ========== TRIP VIDEO STREAM START ==========");
    print("🔄 Starting trip video stream...");

    var uri = Uri.parse('${AppConstants.BaseUrl}/blogs');
    print("🌐 Trip Video Stream URL: $uri");

    try {
      var response = await http.get(uri);
      print("📊 Trip Video Response Status: ${response.statusCode}");
      print("📥 Trip Video Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);

        if (jsonResponse['res'] == "success") {
          List<dynamic> result = jsonResponse['data'];
          List<VideoData> videoList =
              result.map((item) => VideoData.fromJson(item)).toList();
          print(
            "✅ Trip videos parsed successfully! Count: ${videoList.length}",
          );
          print("🎬 ========== TRIP VIDEO STREAM END ==========\n");
          yield videoList;
        } else {
          print("❌ Trip Video API Error: ${jsonResponse['message']}");
          print("🎬 ========== TRIP VIDEO STREAM END ==========\n");
          throw Exception('Server error: ${jsonResponse['message']}');
        }
      } else {
        print("❌ Trip Video HTTP Error: Status ${response.statusCode}");
        print("🎬 ========== TRIP VIDEO STREAM END ==========\n");
        throw Exception('Failed to fetch video details');
      }
    } catch (e) {
      print("💥 Trip Video Stream Error: $e");
      print("🎬 ========== TRIP VIDEO STREAM END ==========\n");
      throw Exception('Error: $e');
    }
  }

  static Future<List<PopularModel>?> fetchpopularproductlist(
    String categoriesId,
  ) async {
    print("\n🔥 ========== POPULAR PRODUCTS API START ==========");
    print("🆔 Category ID: $categoriesId");
    print("📡 Fetching popular products from server...");

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/show_trip');
      print("🌐 Popular Products URL: $url");

      final requestBody = jsonEncode({"categories_id": categoriesId});
      print("📤 Request Body: $requestBody");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: requestBody,
      );

      print("📊 Popular Products Response Status: ${response.statusCode}");
      print("📥 Popular Products Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("Decoded JSON data: $jsonData");

        if (jsonData['res'] == "success") {
          List<PopularModel> jsonList =
              (jsonData['data'] as List)
                  .map((item) => PopularModel.fromJson(item))
                  .toList();
          print(
            "✅ Popular products parsed successfully! Count: ${jsonList.length}",
          );
          print("🔥 ========== POPULAR PRODUCTS API END ==========\n");
          return jsonList;
        } else {
          print(
            "❌ Popular Products API Error: Response did not indicate success",
          );
          print("🔥 ========== POPULAR PRODUCTS API END ==========\n");
        }
      } else {
        print("❌ Popular Products HTTP Error: Status ${response.statusCode}");
        print("🔥 ========== POPULAR PRODUCTS API END ==========\n");
      }
      return null;
    } on SocketException {
      print("💥 Popular Products SocketException: No Internet Connection");
      print("🔥 ========== POPULAR PRODUCTS API END ==========\n");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("FormatException: Invalid JSON Format");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("TimeoutException: Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  // 🗑️ Delete Video API - My Videos Screen
  static Future<bool> deleteVideo(String videoId) async {
    print('\n🗑️ ========== DELETE VIDEO API START ==========');

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('🗑️ ========== DELETE VIDEO API END ==========\n');
        throw Exception('User not authenticated');
      }
      print('🎟️ Token Found: ${token.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.BaseUrl}/blogs/$videoId');
      print('🌌 Delete Video URL: $url');
      print('🆆 Video ID to delete: $videoId');

      final response = await http
          .delete(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            Duration(seconds: 30),
            onTimeout: () {
              print('⏰ Delete Video request timeout');
              throw TimeoutException(
                'Delete Video request timeout',
                Duration(seconds: 30),
              );
            },
          );

      print('📊 Delete Video Response Status: ${response.statusCode}');
      print('📥 Delete Video Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Video deleted successfully!');
        print('🗑️ ========== DELETE VIDEO API END ==========\n');
        return true;
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
        print('🗑️ ========== DELETE VIDEO API END ==========\n');
        throw Exception('User not authenticated');
      } else if (response.statusCode == 404) {
        print('❌ Video not found - ID: $videoId');
        print('🗑️ ========== DELETE VIDEO API END ==========\n');
        throw Exception('Video not found');
      } else {
        print('❌ Delete Video HTTP Error: Status ${response.statusCode}');
        print('🗑️ ========== DELETE VIDEO API END ==========\n');
        throw Exception(
          'Failed to delete video: Server returned ${response.statusCode}',
        );
      }
    } on TimeoutException {
      print('⏰ Delete Video request timeout');
      print('🗑️ ========== DELETE VIDEO API END ==========\n');
      throw Exception('Request timeout, please try again later');
    } catch (e) {
      print('❌ Delete Video error: $e');
      print('🗑️ ========== DELETE VIDEO API END ==========\n');
      if (e.toString().contains('not authenticated')) {
        rethrow;
      }
      throw Exception('Failed to delete video: $e');
    }
  }

  static Future<List<YoutubeModel>> fetchYoutubeVideos() async {
    print("\n🎥 ========== YOUTUBE VIDEOS API START ==========");
    print("📡 Fetching YouTube videos from server...");

    try {
      final url = Uri.parse("${AppConstants.BaseUrl}/show_uservideo");
      print("🌐 YouTube Videos URL: $url");

      final response = await http.get(
        url,
        headers: {"Accept": "application/json"},
      );
      print("📊 YouTube Videos Response Status: ${response.statusCode}");
      print("📥 YouTube Videos Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print(" jsonData ===> $jsonData"); // Print the parsed JSON data

        if (jsonData['msg'] == "Video data retrieved successfully") {
          List<dynamic> jsonList = jsonData['data'];
          List<YoutubeModel> data =
              jsonList.map((item) => YoutubeModel.fromJson(item)).toList();
          print("✅ YouTube videos parsed successfully! Count: ${data.length}");
          print("🎥 ========== YOUTUBE VIDEOS API END ==========\n");
          return data;
        } else {
          print('❌ YouTube Videos API Error: ${jsonData['msg']}');
          print("🎥 ========== YOUTUBE VIDEOS API END ==========\n");
        }
      } else {
        print("❌ YouTube Videos HTTP Error: Status ${response.statusCode}");
        print("🎥 ========== YOUTUBE VIDEOS API END ==========\n");
      }
      return [];
    } on SocketException {
      print("💥 YouTube Videos SocketException: No Internet Connection");
      print("🎥 ========== YOUTUBE VIDEOS API END ==========\n");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("💥 YouTube Videos FormatException: Invalid JSON Format");
      print("🎥 ========== YOUTUBE VIDEOS API END ==========\n");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("💥 YouTube Videos TimeoutException: Request Timeout");
      print("🎥 ========== YOUTUBE VIDEOS API END ==========\n");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  // 🎬 Fetch All Videos (Blogs + Videos) for Home Screen
  static Stream<List<VideoData>> fetchAllVideosStream({
    bool showUserContent = false,
  }) async* {
    print('\n🎬 ========== ALL VIDEOS STREAM START ==========');
    print('🔄 Starting all videos stream (blogs + videos)...');
    print(
      '👥 Show user content: $showUserContent (${showUserContent ? "All videos" : "Admin only"})',
    );

    try {
      List<VideoData> allVideos = [];

      // 1. Fetch uploaded blogs/vlogs
      try {
        final blogsUri = Uri.parse('${AppConstants.BaseUrl}/blogs');
        print('🌐 Blogs URL: $blogsUri');

        final blogsResponse = await http.get(
          blogsUri,
          headers: {'Accept': 'application/json'},
        );

        print('📊 Blogs Response Status: ${blogsResponse.statusCode}');
        print('📥 Blogs Response Body: ${blogsResponse.body}');

        if (blogsResponse.statusCode == 200) {
          final blogsJson = json.decode(blogsResponse.body);
          if (blogsJson['success'] == true && blogsJson['data'] != null) {
            List<dynamic> blogsData = blogsJson['data'];
            for (var blog in blogsData) {
              // 🔍 Check if we should include this video based on login status
              bool isAdminContent = blog['isAdminContent'] == true;

              if (!showUserContent && !isAdminContent) {
                // 🚫 Skip user videos when not logged in
                print(
                  '🚫 Skipping user video: ${blog['title']} (User not logged in)',
                );
                continue;
              }

              // 🎯 Convert blog to VideoData format using fromJson to capture originalBlogId
              VideoData blogVideo = VideoData.fromJson(blog);

              print(
                '🎬 Blog ${isAdminContent ? "(Admin)" : "(User)"} converted: ${blog['title']} (Original: ${blog['_id']}, ID: ${blogVideo.id})',
              );
              allVideos.add(blogVideo);
            }
            print(
              '✅ Blogs processed: ${blogsData.length} total, ${allVideos.length} included based on login status',
            );
          }
        } else {
          print(
            '⚠️ Blogs fetch failed with status: ${blogsResponse.statusCode}',
          );
        }
      } catch (e) {
        print('⚠️ Error fetching blogs: $e');
      }

      // 2. Fetch existing videos
      try {
        final videosUri = Uri.parse('${AppConstants.BaseUrl}/blogs');
        print('🌐 Videos URL: $videosUri');

        final videosResponse = await http.get(videosUri);
        print('📊 Videos Response Status: ${videosResponse.statusCode}');
        print('📥 Videos Response Body: ${videosResponse.body}');

        if (videosResponse.statusCode == 200) {
          final videosJson = json.decode(videosResponse.body);
          if (videosJson['res'] == 'success' && videosJson['data'] != null) {
            List<dynamic> videosData = videosJson['data'];
            for (var video in videosData) {
              // 🔍 Check if we should include this video based on login status
              bool isAdminContent = video['isAdminContent'] == true;

              if (!showUserContent && !isAdminContent) {
                // 🚫 Skip user videos when not logged in
                print(
                  '🚫 Skipping user video: ${video['title']} (User not logged in)',
                );
                continue;
              }

              print(
                '🎬 Video ${isAdminContent ? "(Admin)" : "(User)"} added: ${video['title']}',
              );
              allVideos.add(VideoData.fromJson(video));
            }
            print('✅ Videos fetched: ${videosData.length}');
          }
        } else {
          print(
            '⚠️ Videos fetch failed with status: ${videosResponse.statusCode}',
          );
        }
      } catch (e) {
        print('⚠️ Error fetching videos: $e');
      }

      print('✅ Total videos combined: ${allVideos.length}');
      print('🎬 ========== ALL VIDEOS STREAM END ==========\n');
      yield allVideos;
    } catch (e) {
      print('💥 All Videos Stream Error: $e');
      print('🎬 ========== ALL VIDEOS STREAM END ==========\n');
      throw Exception('Error fetching all videos: $e');
    }
  }

  static Future<List<VideoData>> fetchSelfVideo(String userId) async {
    print("\n🎬 ========== FETCH SELF VIDEOS START ==========");
    print("👤 User ID: $userId");
    print("📡 Fetching user's uploaded videos...");

    try {
      List<VideoData> userVideos = [];

      // Fetch from blogs endpoint (where uploaded vlogs are stored)
      final url = Uri.parse("${AppConstants.BaseUrl}/blogs");
      print("🌐 Self Videos URL: $url");

      final response = await http.get(
        url,
        headers: {"Accept": "application/json"},
      );

      print("📊 Self Videos Response Status: ${response.statusCode}");
      print("📥 Self Videos Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true && jsonData['data'] != null) {
          List<dynamic> allBlogs = jsonData['data'];

          // Filter blogs by user ID
          List<dynamic> userBlogs =
              allBlogs
                  .where((blog) => blog['user']?.toString() == userId)
                  .toList();

          print("✅ User's blogs found: ${userBlogs.length}");

          for (var blog in userBlogs) {
            // Convert blog to VideoData format
            // 🎯 Convert user blog to VideoData format using fromJson to capture originalBlogId
            VideoData blogVideo = VideoData.fromJson(blog);
            userVideos.add(blogVideo);
            print(
              '🎯 User blog converted: ${blog['title']} (Original: ${blog['_id']}, ID: ${blogVideo.id})',
            );
          }

          print("🎯 User videos converted: ${userVideos.length}");
          print("🎬 ========== FETCH SELF VIDEOS END ==========\n");
          return userVideos;
        } else {
          print("❌ Blogs API Error: ${jsonData['message'] ?? 'Unknown error'}");
        }
      } else {
        print("❌ Self Videos HTTP Error: Status ${response.statusCode}");
      }

      print("🎬 ========== FETCH SELF VIDEOS END ==========\n");
      return userVideos;
    } on SocketException {
      print("SocketException: No Internet Connection");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("FormatException: Invalid JSON Format");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("TimeoutException: Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  static Future<Reward> getUserReward(String? userId) async {
    try {
      print("🏆 Fetching user rewards for ID: $userId");

      final url = Uri.parse(
        '${AppConstants.BaseUrl}/user-rewards',
      ); // 🔧 Fixed endpoint
      print("📤 Sending request to: $url");
      print("📦 Request Body: user_id = $userId");

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'user_id': userId}),
          )
          .timeout(
            Duration(seconds: 30),
            onTimeout: () {
              print("⏰ User rewards request timeout");
              throw TimeoutException(
                'User rewards request timeout',
                Duration(seconds: 30),
              );
            },
          );

      print("📥 Response Status Code: ${response.statusCode}");
      print("📥 Raw Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("✅ User rewards fetched successfully: $jsonData");
        return Reward.fromJson(jsonData);
      } else {
        print("❌ Failed to fetch reward. Error Code: ${response.statusCode}");
        throw Exception('Failed to load reward');
      }
    } on TimeoutException {
      print("⏰ User rewards request timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("❌ Error fetching reward: $e");
      throw Exception('Failed to load reward: $e');
    }
  }

  static Future<List<GetTripModel>> gettrip() async {
    print("get trip response method call");
    try {
      final url = Uri.parse("${AppConstants.BaseUrl}/show_Usertrip");
      final response = await http.get(
        url,
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        print("get trip response $response");
        final jsonData = jsonDecode(response.body);
        print("get trip response ${response.body}");
        if (jsonData['res'] == "success") {
          List<dynamic> jsonList = jsonData['data'];
          List<GetTripModel> data =
              jsonList.map((item) => GetTripModel.fromJson(item)).toList();
          return data;
        } else {
          throw Exception(
            "yaha statuscode theek hai yanhi ${response.statusCode}",
          );
        }
      } else {
        print("yaha response handle kro ${response.body}");
        throw Exception(" yaha response check kro ${response.statusCode}");
      }
    } on SocketException {
      print("SocketException: No Internet Connection");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("FormatException: Invalid JSON Format");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("TimeoutException: Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  // static Future<YoutubeModel> fetchdetailallvideo(int id) async{
  //   try{
  //     final url = Uri.parse("${AppConstants.BaseUrl}/show-video");
  //     final response = await http.post(url,
  //       headers: {'Content-Type': 'application/x-www-form-urlencoded'},
  //       body: jsonEncode({"id":id}),
  //     );
  //     if(response.statusCode == 200){
  //       final jsonData = json.decode(response.body);
  //       return YoutubeModel.fromJson(jsonData);
  //     }else{
  //       throw Exception('Failed to load video details: ${response.statusCode}');
  //     }
  //
  //   }on SocketException {
  //     print("SocketException: No Internet Connection");
  //     throw Exception('No Internet Connection');
  //   } on FormatException {
  //     print("FormatException: Invalid JSON Format");
  //     throw Exception('Invalid JSON Format');
  //   } on TimeoutException {
  //     print("TimeoutException: Request Timeout");
  //     throw Exception('Request Timeout, please try again later');
  //   } catch (e) {
  //     print("Unexpected error: $e");
  //     throw Exception('Something went wrong: $e');
  //   }
  // }

  static Future<GetUserTripDetailModel> fetchtripdetail(int id) async {
    try {
      print("👉 Step 1: Preparing URL");
      final url = Uri.parse("${AppConstants.BaseUrl}/get-single-trip");

      print("👉 Step 2: Sending POST request with ID: $id");
      final response = await http.post(
        url,
        headers: {"Content-type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      print(
        "👉 Step 3: Response received with status code: ${response.statusCode}",
      );

      if (response.statusCode == 200) {
        print("👉 Response body: ${response.body}");
        final jsonData = json.decode(response.body);

        print("👉 Decoded JSON: $jsonData");
        return GetUserTripDetailModel.fromJson(jsonData);
      } else {
        print("❌ Step 6: Failed with status code: ${response.statusCode}");
        throw Exception('Failed to load video details: ${response.statusCode}');
      }
    } on SocketException {
      print("❌ SocketException: No Internet Connection");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("❌ FormatException: Invalid JSON Format");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("❌ TimeoutException: Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("❌ Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  static Future<HomeIntroDetailModel> fetchVideoDetail(String id) async {
    // ✅ Safely convert String to int
    int videoId;
    try {
      videoId = int.parse(id);
    } catch (e) {
      throw Exception('Invalid video ID format: $id');
    }

    final response = await http.post(
      Uri.parse('${AppConstants.BaseUrl}/show-uservideo'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        // ✅ Use plain map
        'id': videoId,
      }),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['res'] == 'success') {
        return HomeIntroDetailModel.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Failed to load video detail');
      }
    } else {
      throw Exception('Failed to load video detail: ${response.statusCode}');
    }
  }

  static Future<VideoData> fetchdetailallvideo(int id) async {
    final response = await http.post(
      Uri.parse('${AppConstants.BaseUrl}/show-video'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, int>{'id': id}),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['res'] == 'success') {
        return VideoData.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Failed to load video detail');
      }
    } else {
      throw Exception('Failed to load video detail');
    }
  }

  // you can call this method on courselslider with futurebuilder
  static Future<List<CardSliderModel>> fetchCardData() async {
    try {
      final response = await http.get(
        Uri.parse("${AppConstants.BaseUrl}/show_slider"),
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);

        if (responseBody['res'] == "success") {
          List<dynamic> jsonList = responseBody['data'];

          // Add position index to each item for color and button text selection
          for (int i = 0; i < jsonList.length; i++) {
            jsonList[i]['position'] = i;
          }

          List<CardSliderModel> data =
              jsonList.map((item) => CardSliderModel.fromJson(item)).toList();

          return data;
        } else {
          print("API error: ${responseBody['message'] ?? 'Unknown error'}");
          throw Exception(
            "API returned error: ${responseBody['message'] ?? 'Unknown error'}",
          );
        }
      } else {
        print("HTTP error: ${response.statusCode}");
        throw Exception("Failed to load card data: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching card data: $e");
      // Return empty list instead of throwing to avoid crashes
      return [];
    }
  }

  static Future<List<ShowVideoCategoryModel>?> fetchCategoryVideos(
    String categoryId,
  ) async {
    print("\n📹 ========== CATEGORY VIDEOS API START ==========");
    print("🆔 Category ID: $categoryId");
    print("📡 Fetching category videos from server...");

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/show_catvideo');
      print("🌐 Category Videos URL: $url");

      final requestBody = jsonEncode({"category_id": categoryId});
      print("📤 Request Body: $requestBody");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: requestBody,
      );

      print("📊 Category Videos Response Status: ${response.statusCode}");
      print("📥 Category Videos Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("Decoded JSON data: $jsonData");

        if (jsonData['res'] == "success") {
          List<ShowVideoCategoryModel> jsonList =
              (jsonData['data'] as List)
                  .map((item) => ShowVideoCategoryModel.fromJson(item))
                  .toList();
          print(
            "✅ Category videos parsed successfully! Count: ${jsonList.length}",
          );
          print("📹 ========== CATEGORY VIDEOS API END ==========\n");
          return jsonList;
        } else {
          print(
            "❌ Category Videos API Error: Response did not indicate success",
          );
          print("📹 ========== CATEGORY VIDEOS API END ==========\n");
        }
      } else {
        print("❌ Category Videos HTTP Error: Status ${response.statusCode}");
        print("📹 ========== CATEGORY VIDEOS API END ==========\n");
      }
      return null;
    } on SocketException {
      print("💥 Category Videos SocketException: No Internet Connection");
      print("📹 ========== CATEGORY VIDEOS API END ==========\n");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("💥 Category Videos FormatException: Invalid JSON Format");
      print("📹 ========== CATEGORY VIDEOS API END ==========\n");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("TimeoutException: Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  static Future<ShowVideoCategoryModel> fetchSingleVideo(String videoId) async {
    try {
      print("Fetching single video with ID: $videoId");

      final url = Uri.parse('${AppConstants.BaseUrl}/single_video');
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"video_id": videoId}),
      );

      print("Response status code: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("Decoded JSON data: $jsonData");

        if (jsonData['res'] == "success" && jsonData['data'] != null) {
          // Handle the case where data is a List instead of a Map
          if (jsonData['data'] is List) {
            if ((jsonData['data'] as List).isNotEmpty) {
              // Take the first item from the list
              ShowVideoCategoryModel video = ShowVideoCategoryModel.fromJson(
                jsonData['data'][0],
              );
              print("Fetched video: ${video.title}");
              return video;
            } else {
              print("Data list is empty");
              throw Exception("Data list is empty  ${response.statusCode}");
            }
          } else if (jsonData['data'] is Map) {
            // Original code for when data is a Map
            ShowVideoCategoryModel video = ShowVideoCategoryModel.fromJson(
              jsonData['data'],
            );
            print("Fetched video: ${video.title}");
            return video;
          } else {
            print("Data is neither a List nor a Map");
            throw Exception(
              "Data is neither a List nor a Map  ${response.statusCode}",
            );
          }
        } else {
          print("Response did not indicate success or data is null");
        }
      } else {
        print("Failed to fetch data: Status code ${response.statusCode}");
      }
      throw Exception(
        "Failed to fetch data: Status code  ${response.statusCode}",
      );
    } on SocketException {
      print("SocketException: No Internet Connection");
      throw Exception('No Internet Connection');
    } on FormatException {
      print("FormatException: Invalid JSON Format");
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print("TimeoutException: Request Timeout");
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print("Unexpected error: $e");
      throw Exception('Something went wrong: $e');
    }
  }

  // 🎨 Get Banners API
  static Future<BannerModel?> getBanners() async {
    print("🔄 Starting getBanners API call...");

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/banners');
      print("📡 Banners URL: $url");

      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(Duration(seconds: 15));

      print("📊 Banners Response Status: ${response.statusCode}");
      print("📥 Banners Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print(
            "✅ Banners fetched successfully! Count: ${data['data']?.length ?? 0}",
          );
          return BannerModel.fromJson(data);
        } else {
          print("❌ Banners API returned success: false");
          return null;
        }
      } else {
        print("❌ Get Banners Failed - Status: ${response.statusCode}");
        return null;
      }
    } on SocketException {
      print("💥 Banners SocketException: No Internet Connection");
      return null;
    } on TimeoutException {
      print("💥 Banners TimeoutException: Request Timeout");
      return null;
    } catch (e) {
      print("💥 Get Banners Error: $e");
      return null;
    }
  }

  // 🔥 Get Popular Categories API
  static Future<PopularAPI.PopularModel?> getPopularCategories() async {
    print("🔄 Starting getPopularCategories API call...");

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/popular');
      print("📡 Popular Categories URL: $url");

      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(Duration(seconds: 15));

      print("📊 Popular Categories Response Status: ${response.statusCode}");
      print("📥 Popular Categories Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print(
            "✅ Popular categories fetched successfully! Count: ${data['data']?.length ?? 0}",
          );
          return PopularAPI.PopularModel.fromJson(data);
        } else {
          print("❌ Popular Categories API returned success: false");
          return null;
        }
      } else {
        print(
          "❌ Get Popular Categories Failed - Status: ${response.statusCode}",
        );
        return null;
      }
    } on SocketException {
      print("💥 Popular Categories SocketException: No Internet Connection");
      return null;
    } on TimeoutException {
      print("💥 Popular Categories TimeoutException: Request Timeout");
      return null;
    } catch (e) {
      print("💥 Get Popular Categories Error: $e");
      return null;
    }
  }

  // 🎯 Get Popular Category Detail API
  static Future<PopularDetailModel?> getPopularCategoryDetail(
    String categoryId,
  ) async {
    print("🔄 Starting getPopularCategoryDetail API call...");
    print("🆔 Category ID: $categoryId");

    try {
      final url = Uri.parse('${AppConstants.BaseUrl}/popular/$categoryId');
      print("📡 Popular Detail URL: $url");

      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(Duration(seconds: 15));

      print("📊 Popular Detail Response Status: ${response.statusCode}");
      print("📥 Popular Detail Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print("✅ Popular category detail fetched successfully!");
          print("📋 Title: ${data['data']?['title']}");
          print("🏞️ Items Count: ${data['data']?['items']?.length ?? 0}");
          return PopularDetailModel.fromJson(data);
        } else {
          print("❌ Popular Detail API returned success: false");
          return null;
        }
      } else {
        print("❌ Get Popular Detail Failed - Status: ${response.statusCode}");
        return null;
      }
    } on SocketException {
      print("💥 Popular Detail SocketException: No Internet Connection");
      return null;
    } on TimeoutException {
      print("💥 Popular Detail TimeoutException: Request Timeout");
      return null;
    } catch (e) {
      print("💥 Get Popular Detail Error: $e");
      return null;
    }
  }

  // 📹 Upload Vlog API
  static Future<Map<String, dynamic>?> uploadVlog({
    required String title,
    required String subtitle,
    required String description,
    required String location,
    required String category,
    required File? thumbnailFile,
    required File? videoFile,
  }) async {
    print("\n📹 ========== UPLOAD VLOG API START ==========");
    print("📝 Title: $title");
    print("📄 Subtitle: $subtitle");
    print("📋 Description: $description");
    print("📍 Location: $location");
    print("🏷️ Category: $category");
    print("🖼️ Thumbnail: ${thumbnailFile?.path ?? 'Not provided'}");
    print("🎬 Video: ${videoFile?.path ?? 'Not provided'}");

    try {
      String? token = await SharedPrefManager.instance.getToken();
      if (token == null || token.isEmpty) {
        print("❌ No token found for upload vlog!");
        return {"success": false, "message": "Authentication required"};
      }
      print("🎫 Token Found: ${token.substring(0, 20)}...");

      final url = Uri.parse('${AppConstants.BaseUrl}/blogs');
      print("📡 Upload Vlog URL: $url");

      // Create multipart request
      var request = http.MultipartRequest('POST', url);

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      print("🔐 Authorization header added");

      // Add form fields
      request.fields['title'] = title;
      request.fields['subtitle'] = subtitle;
      request.fields['description'] = description;
      request.fields['location'] = location;
      request.fields['category'] = category;

      print("📝 Form fields added:");
      request.fields.forEach((key, value) {
        print("   $key: $value");
      });

      // Add thumbnail file if provided
      if (thumbnailFile != null && thumbnailFile.existsSync()) {
        var thumbnailMultipart = await http.MultipartFile.fromPath(
          'thumbnail',
          thumbnailFile.path,
        );
        request.files.add(thumbnailMultipart);
        print(
          "🖼️ Thumbnail file added: ${thumbnailFile.path.split('/').last}",
        );
      } else {
        print("⚠️ No thumbnail file provided or file doesn't exist");
      }

      // Add video file if provided
      if (videoFile != null && videoFile.existsSync()) {
        var videoMultipart = await http.MultipartFile.fromPath(
          'video',
          videoFile.path,
        );
        request.files.add(videoMultipart);
        print("🎬 Video file added: ${videoFile.path.split('/').last}");
      } else {
        print("⚠️ No video file provided or file doesn't exist");
      }

      print("📤 Sending upload request...");

      // Send request
      var streamedResponse = await request.send().timeout(Duration(minutes: 5));
      var response = await http.Response.fromStream(streamedResponse);

      print("📊 Upload Vlog Response Status: ${response.statusCode}");
      print("📥 Upload Vlog Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        print("✅ Vlog uploaded successfully!");
        print("📹 ========== UPLOAD VLOG API END ==========\n");
        return {
          "success": true,
          "data": data,
          "message": "Vlog uploaded successfully",
        };
      } else {
        print("❌ Upload Vlog Failed - Status: ${response.statusCode}");
        final errorData = json.decode(response.body);
        print("📹 ========== UPLOAD VLOG API END ==========\n");
        return {
          "success": false,
          "message": errorData['message'] ?? 'Upload failed',
        };
      }
    } on SocketException {
      print("💥 Upload Vlog SocketException: No Internet Connection");
      print("📹 ========== UPLOAD VLOG API END ==========\n");
      return {"success": false, "message": "No internet connection"};
    } on TimeoutException {
      print("💥 Upload Vlog TimeoutException: Request Timeout (5 min limit)");
      print("📹 ========== UPLOAD VLOG API END ==========\n");
      return {"success": false, "message": "Upload timeout - please try again"};
    } catch (e) {
      print("💥 Upload Vlog Error: $e");
      print("📹 ========== UPLOAD VLOG API END ==========\n");
      return {"success": false, "message": "Upload failed: $e"};
    }
  }

  // 🎬 Fetch Intro Videos API
  static Future<IntroVideosModel?> fetchIntroVideos({
    bool adminOnly = false,
  }) async {
    print('\n🎬 ========== INTRO VIDEOS API START ==========');
    print('🔒 Admin Only: $adminOnly');

    try {
      final url = Uri.parse('${AppConstants.IntroVideosBaseUrl}/');
      print('🌐 Intro Videos URL: $url');

      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      print('📊 Intro Videos Response Status: ${response.statusCode}');
      print('📥 Intro Videos Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final introVideosModel = IntroVideosModel.fromJson(jsonData);

        if (adminOnly) {
          // Filter only admin content
          final adminVideos =
              introVideosModel.data
                  .where((video) => video.isAdminContent == true)
                  .toList();
          print('✅ Admin videos filtered: ${adminVideos.length}');
          print('🎬 ========== INTRO VIDEOS API END ==========\n');
          return IntroVideosModel(success: true, data: adminVideos);
        } else {
          print('✅ All intro videos fetched: ${introVideosModel.data.length}');
          print('🎬 ========== INTRO VIDEOS API END ==========\n');
          return introVideosModel;
        }
      } else {
        print('❌ Intro Videos HTTP Error: Status ${response.statusCode}');
        print('🎬 ========== INTRO VIDEOS API END ==========\n');
        return null;
      }
    } on SocketException {
      print('💥 Intro Videos SocketException: No Internet Connection');
      print('🎬 ========== INTRO VIDEOS API END ==========\n');
      throw Exception('No Internet Connection');
    } on FormatException {
      print('💥 Intro Videos FormatException: Invalid JSON Format');
      print('🎬 ========== INTRO VIDEOS API END ==========\n');
      throw Exception('Invalid JSON Format');
    } on TimeoutException {
      print('💥 Intro Videos TimeoutException: Request Timeout');
      print('🎬 ========== INTRO VIDEOS API END ==========\n');
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print('💥 Intro Videos Unexpected error: $e');
      print('🎬 ========== INTRO VIDEOS API END ==========\n');
      throw Exception('Something went wrong: $e');
    }
  }

  // 🔄 Convert IntroVideoData to VideoData for compatibility
  static VideoData convertIntroVideoToVideoData(IntroVideoData introVideo) {
    return VideoData(
      id: introVideo.id.hashCode.abs(), // Convert string ID to int
      userId: introVideo.createdBy,
      title: introVideo.title,
      subtitle: introVideo.subtitle,
      description: introVideo.description,
      imgThumnail:
          'https://via.placeholder.com/300x200?text=${Uri.encodeComponent(introVideo.title)}',
      videoUrl: introVideo.getVideoUrl(),
      created: introVideo.createdAt,
      updated: introVideo.updatedAt,
    );
  }

  // 🎬 Fetch User's Own Videos (My Videos) - Uses blogs/my endpoint
  static Future<List<VideoData>> fetchMyVideos() async {
    print('\n🎬 ========== MY VIDEOS API START ==========');

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('🎬 ========== MY VIDEOS API END ==========\n');
        throw Exception('User not authenticated');
      }
      print('🎫 Token Found: ${token.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.BaseUrl}/blogs/my');
      print('🌐 My Videos URL: $url');

      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            Duration(seconds: 30),
            onTimeout: () {
              print('⏰ My Videos request timeout');
              throw TimeoutException(
                'My Videos request timeout',
                Duration(seconds: 30),
              );
            },
          );

      print('📊 My Videos Response Status: ${response.statusCode}');
      print('📥 My Videos Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        // Check if response has the expected structure
        if (jsonData['data'] != null) {
          List<dynamic> videosJson = jsonData['data'] as List;
          List<VideoData> myVideos =
              videosJson
                  .map((videoJson) => VideoData.fromJson(videoJson))
                  .toList();

          print('✅ My videos fetched successfully: ${myVideos.length} videos');
          print('🎬 ========== MY VIDEOS API END ==========\n');
          return myVideos;
        } else {
          print('⚠️ No videos data found in response');
          print('🎬 ========== MY VIDEOS API END ==========\n');
          return [];
        }
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
        print('🎬 ========== MY VIDEOS API END ==========\n');
        throw Exception('User not authenticated');
      } else {
        print('❌ My Videos HTTP Error: Status ${response.statusCode}');
        print('🎬 ========== MY VIDEOS API END ==========\n');
        throw Exception(
          'Failed to load videos: Server returned ${response.statusCode}',
        );
      }
    } on TimeoutException {
      print('⏰ My Videos request timeout');
      print('🎬 ========== MY VIDEOS API END ==========\n');
      throw Exception('Request timeout, please try again later');
    } catch (e) {
      print('❌ My Videos error: $e');
      print('🎬 ========== MY VIDEOS API END ==========\n');
      if (e.toString().contains('not authenticated')) {
        rethrow;
      }
      throw Exception('Failed to load my videos: $e');
    }
  }

  // 🎬 Fetch User's Own Intro Videos (My Videos)
  static Future<IntroVideosModel?> fetchMyIntroVideos() async {
    print('\n🎬 ========== MY INTRO VIDEOS API START ==========');

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('🎬 ========== MY INTRO VIDEOS API END ==========\n');
        return null;
      }
      print('🎫 Token Found: ${token.substring(0, 20)}...');

      final url = Uri.parse(
        '${AppConstants.IntroVideosBaseUrl}/intro-videos/my',
      );
      print('🌐 My Intro Videos URL: $url');

      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            Duration(seconds: 30),
            onTimeout: () {
              print('⏰ My Intro Videos request timeout');
              throw TimeoutException(
                'My Intro Videos request timeout',
                Duration(seconds: 30),
              );
            },
          );

      print('📊 My Intro Videos Response Status: ${response.statusCode}');
      print('📥 My Intro Videos Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final introVideosModel = IntroVideosModel.fromJson(jsonData);
        print('✅ My intro videos fetched: ${introVideosModel.data.length}');
        print('🎬 ========== MY INTRO VIDEOS API END ==========\n');
        return introVideosModel;
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
        print('🎬 ========== MY INTRO VIDEOS API END ==========\n');
        return null;
      } else {
        print('❌ My Intro Videos HTTP Error: Status ${response.statusCode}');
        print('🎬 ========== MY INTRO VIDEOS API END ==========\n');
        return null;
      }
    } on TimeoutException {
      print('⏰ My Intro Videos request timeout');
      print('🎬 ========== MY INTRO VIDEOS API END ==========\n');
      throw Exception('Request Timeout, please try again later');
    } catch (e) {
      print('❌ My Intro Videos error: $e');
      print('🎬 ========== MY INTRO VIDEOS API END ==========\n');
      throw Exception('Failed to load my videos: $e');
    }
  }

  // 🚨 Report Video API
  static Future<bool> reportVideo(
    String videoId,
    String reason,
    String details,
  ) async {
    print('\n🚨 ========== REPORT VIDEO API START ==========');

    try {
      final token = await SharedPrefManager.instance.getToken();
      if (token == null) {
        print('❌ No token found in SharedPreferences');
        print('🚨 ========== REPORT VIDEO API END ==========\n');
        throw Exception('User not authenticated');
      }
      print('🎫 Token Found: ${token.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.BaseUrl}/blogs/$videoId/report');
      print('🌐 Report Video URL: $url');
      print('📝 Report Details: Reason=$reason, Details=$details');

      // 📦 CREATE AND LOG PAYLOAD
      final Map<String, dynamic> payload = {
        'reason': reason,
        'details': details,
      };

      final String payloadJson = json.encode(payload);
      print('📦 REPORT API PAYLOAD:');
      print('   Raw Map: $payload');
      print('   JSON String: $payloadJson');
      print('   Payload Size: ${payloadJson.length} bytes');

      // 🔑 LOG HEADERS
      final Map<String, String> headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      print('🔑 REQUEST HEADERS:');
      headers.forEach((key, value) {
        if (key == 'Authorization') {
          print('   $key: Bearer ${value.substring(7, 27)}...[TRUNCATED]');
        } else {
          print('   $key: $value');
        }
      });

      final response = await http
          .post(url, headers: headers, body: payloadJson)
          .timeout(
            Duration(seconds: 30),
            onTimeout: () {
              print('⏰ Report Video request timeout');
              throw TimeoutException(
                'Report Video request timeout',
                Duration(seconds: 30),
              );
            },
          );

      print('📊 Report Video Response Status: ${response.statusCode}');
      print('📥 Report Video Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Video reported successfully');
        print('🚨 ========== REPORT VIDEO API END ==========\n');
        return true;
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - Invalid or expired token');
        print('🚨 ========== REPORT VIDEO API END ==========\n');
        throw Exception('User not authenticated');
      } else {
        print('❌ Report Video HTTP Error: Status ${response.statusCode}');
        print('🚨 ========== REPORT VIDEO API END ==========\n');
        throw Exception(
          'Failed to report video: Server returned ${response.statusCode}',
        );
      }
    } on TimeoutException {
      print('⏰ Report Video request timeout');
      print('🚨 ========== REPORT VIDEO API END ==========\n');
      throw Exception('Request timeout, please try again later');
    } catch (e) {
      print('❌ Report Video error: $e');
      print('🚨 ========== REPORT VIDEO API END ==========\n');
      if (e.toString().contains('not authenticated')) {
        rethrow;
      }
      throw Exception('Failed to report video: $e');
    }
  }
}

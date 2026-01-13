import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_model/user_model.dart';

class SharedPrefManager {
  static const String SHAREDPREF_USERNAME = "username";
  static const String _KEYUSER = "userkey";

  SharedPrefManager.Constructor();
  static SharedPrefManager instance = SharedPrefManager.Constructor();

  Future<void> saveData(UserModel user) async {
    try {
      SharedPreferences preF = await SharedPreferences.getInstance();
      String userJson = jsonEncode(user.toJson());
      bool success = await preF.setString(_KEYUSER, userJson);

      if (success) {
        print("✅ User data saved successfully to SharedPreferences");
        // Force immediate flush to disk
        await preF.reload();
      } else {
        print("❌ Failed to save user data to SharedPreferences");
      }
    } catch (e) {
      print("❌ Error in saveData: $e");
      rethrow;
    }
  }

  Future<UserModel?> getUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_KEYUSER);

    if (data == null) {
      return null;
    }

    return UserModel.fromJson(jsonDecode(data));
  }

  Future<bool> get isLoggedIn async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_KEYUSER) != null;
  }

  Future<UserModel?> get user async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_KEYUSER);

    if (data == null) {
      return null;
    }

    return UserModel.fromJson(jsonDecode(data));
  }

  Future<String?> get username async {
    final UserModel? user = await this.user;
    return user?.name;
  }

  Future<String?> get email async {
    final UserModel? user = await this.user;
    return user?.email;
  }

  Future<String?> get image async {
    final UserModel? user = await this.user;
    return user?.image;
  }

  Future<String?> get admin_id async {
    final UserModel? user = await this.user;
    return user?.id;
  }

  Future<String?> get userNumber async {
    final UserModel? user = await this.user;
    return user?.phone;
  }

  Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      bool success = await prefs.setString('token', token);

      if (success) {
        print("✅ Token saved successfully to SharedPreferences");
        // Force immediate flush to disk
        await prefs.reload();
      } else {
        print("❌ Failed to save token to SharedPreferences");
      }
    } catch (e) {
      print("❌ Error in saveToken: $e");
      rethrow;
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> loggout() async {
    print("🚪 LOGOUT CALLED - Clearing user data...");
    print("🚪 Stack trace: ${StackTrace.current}");

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_KEYUSER);
    await prefs.remove('token');
    print("🚪 User logged out - all data cleared");
  }

  // 🆔 Save user data from API response
  Future<void> saveUserFromApiResponse(Map<String, dynamic> apiResponse) async {
    try {
      print("💾 SAVING USER DATA FROM API RESPONSE...");
      print("📦 Full API Response: $apiResponse");

      if (apiResponse['user'] != null) {
        final userData = apiResponse['user'];
        final imageValue = userData['img'] ?? userData['image'];
        print("🖼️ DEBUG - img field: ${userData['img']}");
        print("🖼️ DEBUG - image field: ${userData['image']}");
        print("🖼️ DEBUG - final imageValue: $imageValue");

        final user = UserModel(
          id: userData['_id'] ?? userData['id'] ?? '',
          name: userData['name'] ?? '',
          email: userData['email'] ?? '',
          phone: userData['phone'] ?? '',
          password: '', // We don't store password from API response
          image: imageValue,
        );
        await saveData(user);
        print(
          "✅ User data saved: ${user.name} (${user.email}) with image: ${user.image}",
        );
        print("📍 User ID saved: ${user.id}");
      } else {
        print("⚠️ WARNING: No user data found in API response!");
      }

      if (apiResponse['token'] != null) {
        await saveToken(apiResponse['token']);
        print(
          "🎫 Token saved successfully: ${apiResponse['token'].toString().substring(0, 20)}...",
        );
      } else {
        print("⚠️ WARNING: No token found in API response!");
      }

      // Force SharedPreferences to flush to disk
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      // Immediate verification
      final savedUser = await getUser();
      final savedToken = await getToken();
      print("🔍 IMMEDIATE VERIFICATION:");
      print("👤 Saved user: ${savedUser?.name} (ID: ${savedUser?.id})");
      print("🎫 Saved token exists: ${savedToken != null}");

      // Double check with fresh SharedPreferences instance
      await Future.delayed(Duration(milliseconds: 100));
      final freshUser = await getUser();
      final freshToken = await getToken();
      print("🔍 FRESH VERIFICATION:");
      print("👤 Fresh user: ${freshUser?.name} (ID: ${freshUser?.id})");
      print("🎫 Fresh token exists: ${freshToken != null}");
    } catch (e) {
      print("❌ Error saving user data: $e");
      print("📍 Stack trace: ${StackTrace.current}");
    }
  }

  // 🔍 Check if user is logged in and token is valid
  Future<bool> get isUserLoggedIn async {
    // Force reload SharedPreferences to get latest data
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final user = await getUser();
    final token = await getToken();

    print("🔍 DEBUG - User: ${user?.name} (${user?.email})");
    print("🔍 DEBUG - Token exists: ${token != null}");
    print("🔍 DEBUG - Token not empty: ${token?.isNotEmpty}");

    final isLoggedIn = user != null && token != null && token.isNotEmpty;
    print("🔍 Login check: ${isLoggedIn ? 'LOGGED IN' : 'NOT LOGGED IN'}");
    if (isLoggedIn) {
      print("👤 Logged in user: ${user.name} (${user.email})");
      print("🖼️ User image: ${user.image}");
    }
    return isLoggedIn;
  }
}

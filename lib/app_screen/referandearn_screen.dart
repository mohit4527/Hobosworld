import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

class ReferAndEarnScreen extends StatefulWidget {
  const ReferAndEarnScreen({super.key});

  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {
  String referralCode = "";

  @override
  void initState() {
    super.initState();
    loadReferralCode();
  }

  Future<void> loadReferralCode() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? code = prefs.getString("referral_code");

  setState(() {
    referralCode = code ?? generateReferralCode();
  });
  
  // Save the generated code if it didn't exist
  if (code == null) {
    await prefs.setString("referral_code", referralCode);
  }
}

  String generateReferralCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random random = Random();
    String randomPart = List.generate(
      5,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
    return "HOBOS-$randomPart";
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final isTablet = screenWidth > 600;

    // Responsive values
    final horizontalPadding = isTablet ? screenWidth * 0.15 : 20.0;
    final verticalPadding = isTablet ? 32.0 : 20.0;
    final iconSize = isTablet ? 80.0 : 64.0;
    final titleFontSize = isTablet ? 24.0 : 20.0;
    final subtitleFontSize = isTablet ? 16.0 : 14.0;
    final labelFontSize = isTablet ? 18.0 : 16.0;
    final codeFontSize = isTablet ? 22.0 : 18.0;
    final buttonPadding = isTablet ? 18.0 : 14.0;
    final buttonFontSize = isTablet ? 18.0 : 16.0;
    final spacing = isTablet ? 40.0 : 30.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Refer & Earn More",
          style: TextStyle(
            fontSize: isTablet ? 22 : 18,
          ),
        ),
        centerTitle: true,
      ),
      body: referralCode.isEmpty
          ? Center(
              child: CircularProgressIndicator(
                strokeWidth: isTablet ? 4 : 3,
              ),
            )
          : SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isTablet ? 600 : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: isTablet ? 20 : 0),

                        // Gift Card Section
                        Container(
                          padding: EdgeInsets.all(isTablet ? 32 : 20),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(
                              isTablet ? 24 : 20,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.1),
                                blurRadius: isTablet ? 12 : 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.card_giftcard,
                                color: Colors.blue,
                                size: iconSize,
                              ),
                              SizedBox(height: isTablet ? 16 : 10),
                              Text(
                                "Invite your friends & earn rewards!",
                                style: TextStyle(
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: isTablet ? 12 : 8),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 20 : 10,
                                ),
                                child: Text(
                                  "Share your unique referral code and earn exciting rewards when they sign up.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: subtitleFontSize,
                                    color: Colors.grey[600],
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: spacing),

                        // Referral Code Label
                        Text(
                          "Your Referral Code",
                          style: TextStyle(
                            fontSize: labelFontSize,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),

                        SizedBox(height: isTablet ? 16 : 10),

                        // Referral Code Box
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 20,
                            vertical: isTablet ? 16 : 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.blueAccent,
                              width: isTablet ? 2 : 1.5,
                            ),
                            borderRadius: BorderRadius.circular(
                              isTablet ? 16 : 12,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.08),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  referralCode,
                                  style: TextStyle(
                                    fontSize: codeFontSize,
                                    letterSpacing: isTablet ? 2.0 : 1.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue.shade900,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 12),
                              Material(
                                color: Colors.blue.shade100,
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 12 : 8,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    isTablet ? 12 : 8,
                                  ),
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: referralCode),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Referral code copied!",
                                          style: TextStyle(
                                            fontSize: isTablet ? 16 : 14,
                                          ),
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        margin: EdgeInsets.all(
                                          isTablet ? 20 : 16,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.all(isTablet ? 12 : 8),
                                    child: Icon(
                                      Icons.copy,
                                      color: Colors.blue,
                                      size: isTablet ? 28 : 24,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: spacing),

                        // Share Button
                        ElevatedButton.icon(
                          onPressed: () {
                            Share.share(
                              "Join HobosWorld using my referral code: $referralCode",
                            );
                          },
                          icon: Icon(
                            Icons.share,
                            size: isTablet ? 24 : 20,
                          ),
                          label: Text(
                            "Share Now",
                            style: TextStyle(
                              fontSize: buttonFontSize,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: buttonPadding,
                              horizontal: isTablet ? 32 : 24,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                isTablet ? 16 : 12,
                              ),
                            ),
                            elevation: isTablet ? 3 : 2,
                          ),
                        ),

                        SizedBox(height: isTablet ? 40 : 20),

                        // How it Works Section (Optional Enhancement)
                        if (isTablet)
                          Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "How It Works",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 16),
                                _buildHowItWorksStep(
                                  number: "1",
                                  text: "Share your referral code",
                                  icon: Icons.share,
                                ),
                                SizedBox(height: 12),
                                _buildHowItWorksStep(
                                  number: "2",
                                  text: "Friends sign up using your code",
                                  icon: Icons.person_add,
                                ),
                                SizedBox(height: 12),
                                _buildHowItWorksStep(
                                  number: "3",
                                  text: "You both earn rewards!",
                                  icon: Icons.celebration,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildHowItWorksStep({
    required String number,
    required String text,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
        Icon(
          icon,
          color: Colors.blue.shade300,
          size: 24,
        ),
      ],
    );
  }
}
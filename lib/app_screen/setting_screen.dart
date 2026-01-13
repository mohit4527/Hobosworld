import 'package:flutter/material.dart';
import 'package:hobosworld/app_screen/accdeletionscreen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final isTablet = screenWidth > 600;

    // Responsive values
    final horizontalPadding = isTablet ? screenWidth * 0.15 : 0.0;
    final titleFontSize = isTablet ? 22.0 : 18.0;
    final listTileFontSize = isTablet ? 18.0 : 16.0;
    final iconSize = isTablet ? 28.0 : 24.0;
    final verticalPadding = isTablet ? 16.0 : 12.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: TextStyle(
            fontSize: titleFontSize,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: isTablet ? 20 : 8,
        ),
        physics: BouncingScrollPhysics(),
        children: [
          // Center content on tablet
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 700 : double.infinity,
              ),
              child: Column(
                children: [
                  if (isTablet) SizedBox(height: 10),

                  // Delete Account Option
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AccountDeletionScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(
                        isTablet ? 12 : 8,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 20 : 16,
                          vertical: verticalPadding,
                        ),
                        decoration: BoxDecoration(
                          border: isTablet
                              ? Border.all(
                                  color: Colors.grey.shade200,
                                  width: 1,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(
                            isTablet ? 12 : 0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.privacy_tip,
                              size: iconSize,
                              color: Colors.red.shade400,
                            ),
                            SizedBox(width: isTablet ? 20 : 16),
                            Expanded(
                              child: Text(
                                "Delete Account",
                                style: TextStyle(
                                  fontSize: listTileFontSize,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: iconSize * 0.6,
                              color: Colors.grey.shade400,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (isTablet) SizedBox(height: 12),

                  // Divider
                  if (!isTablet)
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 56,
                    ),

                  // Add more settings options here in future
                  // Example structure for additional items:
                  /*
                  _buildSettingsItem(
                    context: context,
                    icon: Icons.notifications,
                    title: "Notifications",
                    iconColor: Colors.blue,
                    isTablet: isTablet,
                    onTap: () {
                      // Navigate to notifications settings
                    },
                  ),
                  */
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method for future settings items
  Widget _buildSettingsItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconColor,
    required bool isTablet,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final listTileFontSize = isTablet ? 18.0 : 16.0;
    final iconSize = isTablet ? 28.0 : 24.0;
    final verticalPadding = isTablet ? 16.0 : 12.0;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(
              isTablet ? 12 : 8,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 20 : 16,
                vertical: verticalPadding,
              ),
              decoration: BoxDecoration(
                border: isTablet
                    ? Border.all(
                        color: Colors.grey.shade200,
                        width: 1,
                      )
                    : null,
                borderRadius: BorderRadius.circular(
                  isTablet ? 12 : 0,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: iconSize,
                    color: iconColor,
                  ),
                  SizedBox(width: isTablet ? 20 : 16),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: listTileFontSize,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  trailing ??
                      Icon(
                        Icons.arrow_forward_ios,
                        size: iconSize * 0.6,
                        color: Colors.grey.shade400,
                      ),
                ],
              ),
            ),
          ),
        ),
        if (isTablet) SizedBox(height: 12),
        if (!isTablet)
          Divider(
            height: 1,
            thickness: 0.5,
            indent: 56,
          ),
      ],
    );
  }
}
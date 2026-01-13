import 'package:flutter/material.dart';
import 'package:hobosworld/utils/sharedPrefManager.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  _AccountDeletionScreenState createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  bool _isDeleting = false;
  bool _confirmChecked = false;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  // Email bhejne ka function - ye automatically email app open karega
  Future<void> _sendDeletionRequestEmail() async {
    setState(() {
      _isDeleting = true;
    });

    try {
      // User ki details lo
      String? userId = await SharedPrefManager.instance.admin_id;
      String? userEmail = "user@example.com"; // Agar aapke paas email saved hai
      
      // Email content
      String subject = Uri.encodeComponent('Account Deletion Request - User ID: $userId');
      String body = Uri.encodeComponent('''
Hello Support Team,

I would like to request the deletion of my account.

User ID: $userId
Email: $userEmail
Reason: ${_reasonController.text.trim().isEmpty ? 'Not specified' : _reasonController.text.trim()}
Request Date: ${DateTime.now().toString()}

Please delete all my personal data including:
- Profile information
- Uploaded videos and content
- Comments and interactions
- All associated data

Thank you.
      ''');

      // Email URI banao
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: 'support@hobosworld.com', // Apna support email dalo
        query: 'subject=$subject&body=$body',
      );

      // Email app open karo
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        
        // Success message
        if (mounted) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.email, color: Colors.blue),
                  SizedBox(width: 10),
                  Expanded(child: Text("Request Sent")),
                ],
              ),
              content: Text(
                "Your account deletion request has been sent via email. Our support team will process your request within 30 days.\n\nYou will receive a confirmation email once your account is deleted.",
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Dialog close
                    Navigator.of(context).pop(); // Screen close
                  },
                  child: Text("OK"),
                ),
              ],
            ),
          );
        }
      } else {
        throw Exception("Could not open email app");
      }
    } catch (e) {
      print("❌ Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Could not open email app. Please email us at support@hobosworld.com"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  Future<void> _openPrivacyPolicy() async {
    final Uri url = Uri.parse('https://doc-hosting.flycricket.io/hobosworld/f02e85e3-c09e-4dc0-946b-158b4f2f928d/privacy');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw Exception("Could not launch URL");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open privacy policy")),
      );
    }
  }

  Future<void> _contactSupport() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@hobosworld.com',
      query: 'subject=${Uri.encodeComponent("Account Support")}',
    );
    
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        throw Exception("Could not launch email");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Email: support@hobosworld.com")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Delete Account", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
      body: _isDeleting
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text("Opening email app..."),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Warning Icon
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 60,
                        color: Colors.red,
                      ),
                    ),
                  ),

                  SizedBox(height: 30),

                  // Title
                  Text(
                    "Delete Your Account",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  // Warning Text
                  Text(
                    "Before you proceed, please note:",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),

                  SizedBox(height: 20),

                  // What will be deleted
                  _buildWarningCard(
                    icon: Icons.delete_forever,
                    title: "What will be deleted:",
                    items: [
                      "Your profile and personal information",
                      "All uploaded videos and content",
                      "Your followers and following lists",
                      "Comments and interactions",
                      "Subscription and purchase history",
                      "All app data and preferences",
                    ],
                  ),

                  SizedBox(height: 20),

                  // Important Note
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Important",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Account deletion is permanent and cannot be undone. You will have 30 days to cancel this request after submitting.",
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30),

                  // Reason for deletion (optional)
                  Text(
                    "Tell us why you're leaving (Optional)",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: _reasonController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: "Your feedback helps us improve...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),

                  SizedBox(height: 30),

                  // Confirmation Checkbox
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _confirmChecked,
                          onChanged: (value) {
                            setState(() {
                              _confirmChecked = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            "I understand that this action is permanent and cannot be undone",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30),

                  // Delete Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _confirmChecked ? () async {
                        // Final confirmation dialog
                        bool? confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text("Delete Account?"),
                            content: Text(
                              "This will send an account deletion request to our support team via email. Are you sure you want to continue?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: Text("Send Request"),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true) {
                          await _sendDeletionRequestEmail();
                        }
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        disabledBackgroundColor: Colors.grey,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Request Account Deletion",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Alternative Options
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: _contactSupport,
                        icon: Icon(Icons.email_outlined, size: 18),
                        label: Text("Contact Support"),
                      ),
                      Text(" | "),
                      TextButton.icon(
                        onPressed: _openPrivacyPolicy,
                        icon: Icon(Icons.privacy_tip_outlined, size: 18),
                        label: Text("Privacy Policy"),
                      ),
                    ],
                  ),

                  SizedBox(height: 10),

                  // Manual deletion info
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.help_outline, color: Colors.blue, size: 20),
                            SizedBox(width: 8),
                            Text(
                              "Can't send email?",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          "You can also email us directly at:\nsupport@hobosworld.com",
                          style: TextStyle(fontSize: 13),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Include your User ID in the email for faster processing.",
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildWarningCard({
    required IconData icon,
    required String title,
    required List<String> items,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[900],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...items.map((item) => Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("• ", style: TextStyle(fontSize: 16)),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
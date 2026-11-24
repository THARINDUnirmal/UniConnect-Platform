import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/view/login/auth_wrapper.dart';

class SettingsScreen extends StatefulWidget {
  final UserModel userData;
  const SettingsScreen({super.key, required this.userData});

  static const Color primaryColor = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF8FAFC);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final currentUser = FirebaseAuth.instance.currentUser;

  Future<void> logoutFunction({required BuildContext context}) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: 370,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            Lottie.asset(
              "assets/lotties/Alert 1.json",
              width: 100,
              repeat: false,
            ),
            const SizedBox(height: 10),
            const Text(
              "Logout",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Are you sure you want to logout?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () async {
                    await AuthServices().logOut(context: context);

                    if (context.mounted) {
                      Navigator.pop(context);
                    }

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => AuthWrapper()),
                    );
                  },
                  child: logoutButton("Yes", Colors.red, true),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: logoutButton("No", Colors.white, false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SettingsScreen.backgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Manage your account and preferences',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      SizedBox(height: 22),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Color(0xFFDBEAFE),
                            child: currentUser!.isAnonymous
                                ? ClipRRect(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      30,
                                    ),
                                    child: Image(
                                      image: NetworkImage(
                                        "https://th.bing.com/th/id/OIP.vmoycMUOmbcs0Vw-1iIdVAHaHa?w=176&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
                                      ),
                                    ),
                                  )
                                : widget.userData.photoUrl.isEmpty
                                ? Icon(
                                    Icons.person,
                                    size: 36,
                                    color: SettingsScreen.primaryColor,
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      30,
                                    ),
                                    child: Image(
                                      image: NetworkImage(
                                        widget.userData.photoUrl,
                                      ),
                                    ),
                                  ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.55,
                                  child: Text(
                                    overflow: TextOverflow.ellipsis,
                                    currentUser!.isAnonymous
                                        ? "Anonymous User"
                                        : widget.userData.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 4),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.55,
                                  child: Text(
                                    overflow: TextOverflow.ellipsis,
                                    currentUser!.isAnonymous
                                        ? "Anonymous"
                                        : widget.userData.userEmail,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Settings options
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _sectionTitle('GENERAL'),
                      _settingsItem(
                        context,
                        icon: Icons.person_outline,
                        title: 'Account',
                        subtitle: 'Manage your personal information',
                      ),
                      _settingsItem(
                        context,
                        icon: Icons.lock_outline,
                        title: 'Privacy & Security',
                        subtitle: 'Manage your privacy settings',
                      ),
                      _settingsItem(
                        context,
                        icon: Icons.notifications_none,
                        title: 'Notifications',
                        subtitle: 'Manage notification preferences',
                      ),
                      const SizedBox(height: 18),
                      _sectionTitle('PREFERENCES'),
                      _settingsItem(
                        context,
                        icon: Icons.verified_outlined,
                        title: 'Approval',
                        subtitle: 'View approval settings',
                      ),
                      _settingsItem(
                        context,
                        icon: Icons.language,
                        title: 'Language',
                        subtitle: 'Choose your preferred language',
                      ),
                      const SizedBox(height: 18),
                      _sectionTitle('SUPPORT'),
                      _settingsItem(
                        context,
                        icon: Icons.help_outline,
                        title: 'Help & Support',
                        subtitle: 'Get help with UniConnect',
                      ),
                      _settingsItem(
                        context,
                        icon: Icons.info_outline,
                        title: 'About Us',
                        subtitle: 'Learn more about UniConnect',
                      ),
                    ],
                  ),
                ),

                // Log out
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await logoutFunction(context: context);
                        setState(() {});
                      },
                      icon: const Icon(Icons.logout, size: 19),
                      label: const Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.red.shade200),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _settingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: SettingsScreen.primaryColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title page is not connected yet.'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connect your authentication logout here.'),
                ),
              );
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

Widget logoutButton(String text, Color color, bool isYes) {
  return Container(
    width: 120,
    height: 50,
    decoration: BoxDecoration(
      color: isYes ? color : Colors.white,
      border: Border.all(color: Colors.red, width: isYes ? 0 : 2),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Center(
      child: Text(
        text,
        style: TextStyle(
          color: isYes ? Colors.white : Colors.red,
          fontSize: 16,
        ),
      ),
    ),
  );
}

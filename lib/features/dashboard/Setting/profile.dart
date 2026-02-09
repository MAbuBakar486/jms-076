import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/theme_service.dart';
import '../../auth/login/LoginController.dart';
import '../widgets/custome_Appbar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';

class ProfileSettingsView extends StatelessWidget {
  const ProfileSettingsView({super.key});

  Future<void> launchMyURL(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.put(LoginController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(title: 'Profile Setting'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 100,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Profile Card
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                    Colors.white.withOpacity(0.06),
                    Colors.white.withOpacity(0.02),
                  ]
                      : [
                    Colors.black.withOpacity(0.04),
                    Colors.black.withOpacity(0.02),
                  ],
                ),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.27)
                      : Colors.black.withOpacity(0.27),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// GLOW AVATAR
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4FC3F7), Color(0xFF1976D2)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blueAccent.withOpacity(0.6),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Obx(() {
                          if (controller.isProfileLoading.value) {
                            return shimmerCircle();
                          }

                          return CircleAvatar(
                            radius: 44,
                            backgroundColor: Colors.black,
                            backgroundImage: controller.pic.value.isNotEmpty
                                ? NetworkImage(controller.pic.value)
                                : const NetworkImage(
                                    'https://i.pravatar.cc/150?img=3',
                                  ),
                          );
                        }),
                      ),

                      const SizedBox(height: 16),

                      /// NAME
                      Obx(() {
                        if (controller.isProfileLoading.value) {
                          return shimmerLine(width: 140, height: 18);
                        }

                        return Text(
                          controller.name.value,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        );
                      }),

                      const SizedBox(height: 6),

                      /// ROLE
                      Obx(() {
                        if (controller.isProfileLoading.value) {
                          return shimmerLine(width: 80, height: 12);
                        }

                        return Text(
                          'Role : ${controller.role.value}',
                          style: GoogleFonts.notoSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade300,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            /// Account Section
            _SectionTitle(title: 'Account'),
            const SizedBox(height: 8),

            _SettingTile(
              icon: Icons.person_outline,
              title: 'Edit Profile',
              onTap: () {
                Get.toNamed('/edit-profile');
              },
            ),
            _SettingTile(
              icon: Icons.lock_outline,
              title: 'Reset Password',
              onTap: () {
                Get.toNamed('/resetProfile');
              },
            ),

            const SizedBox(height: 24),

            /// General Section
            _SectionTitle(title: 'General'),
            const SizedBox(height: 8),
            Builder(
              builder: (context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return _SettingTile(
                  icon: isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  title: isDark
                      ? 'Change to Light Mode'
                      : 'Change to Dark Mode',
                  onTap: () {
                     Get.find<ThemeService>().switchTheme();
                  },
                );
              },
            ),
            _SettingTile(
              icon: Icons.notifications_none,
              title: 'Notification Settings',
              onTap: () {
                Get.toNamed('/notification');
              },
            ),
            _SettingTile(
              icon: Icons.chat_outlined,
              title: 'Contact on Whatsapp',
              onTap: () async {
                try {
                  await launchMyURL("http://wa.me/923037778240");
                } catch (e) {
                  print("#### Caught exception: ${e.toString()}");
                }
              },
            ),

            const SizedBox(height: 32),

            /// Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 56),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    controller.logout();
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class ServicesBottomSheet extends StatelessWidget {
  const ServicesBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 310,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E), // dark theme like screenshot
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              'Other Services',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 10),
          _bottomSheetTile(
            context,
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () {
              Navigator.pop(context);
              // Navigate to Edit Profile
            },
          ),
          _bottomSheetTile(
            context,
            icon: Icons.lock_outline,
            title: 'Reset Password',
            onTap: () {
              Navigator.pop(context);
              // Reset password logic
            },
          ),
          _bottomSheetTile(
            context,
            icon: Icons.notifications_none,
            title: 'Notification Settings',
            onTap: () {
              Navigator.pop(context);
              // Notification settings
            },
          ),
        ],
      ),
    );
  }

  Widget _bottomSheetTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
              color: isDark ? Colors.yellow.shade300 : Colors.grey.shade300, 
              width: 1),
          color: isDark ? Colors.black12 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          leading: Icon(icon, color: isDark ? Colors.white : Colors.black87),
          title: Text(
            title,
            style: TextStyle(
                color: isDark ? Colors.white : Colors.black87, 
                fontSize: 16),
          ),
          trailing: Icon(Icons.chevron_right, 
              color: isDark ? Colors.white54 : Colors.black54),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.headlineSmall?.copyWith(color: theme.hintColor),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: isDark ? Colors.yellow.shade300 : Colors.black, width: 1),
          // color: isDark ? Colors.transparent :Colors.black12,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark? Colors.white: Colors.black87,
                ))),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

///Shimmer effect
Widget shimmerCircle({double size = 88}) {
  return Shimmer.fromColors(
    baseColor: Colors.grey.shade800,
    highlightColor: Colors.grey.shade700,
    child: Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    ),
  );
}

Widget shimmerLine({double width = 120, double height = 14}) {
  return Shimmer.fromColors(
    baseColor: Colors.grey.shade800,
    highlightColor: Colors.grey.shade700,
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  );
}

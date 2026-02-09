import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    this.showBackButton = false,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Get.theme.scaffoldBackgroundColor,
      // backgroundColor: Colors.transparent,
      centerTitle: true,
      leading: showBackButton
          ? IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.arrow_back_ios,
                color: Get.theme.iconTheme.color,
                size: 20,
              ),
            )
          : null,
      title: Text(
        title,
        style: GoogleFonts.sora(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: Get.theme.textTheme.bodyLarge?.color,
        ),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

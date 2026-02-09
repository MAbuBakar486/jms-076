import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../AllUiControllers/ResetPassword.dart';
import '../../dashboard/widgets/custome_Appbar.dart';

class ResetPasswordView extends GetView<ResetPasswordController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(title: 'Reset Password Here',showBackButton: true,),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),

                /// Heading
                Text(
                  "Reset Password",
                  style: GoogleFonts.sora(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),

                const SizedBox(height: 14),

                /// Description (Justified)
                Text(
                  "Create a strong new password for your account. "
                      "Make sure your password is unique and not used "
                      "anywhere else for better security.",
                  textAlign: TextAlign.justify,
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    height: 1.5,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),

                const SizedBox(height: 40),

                /// Password Field (Modern)
                TextField(
                  controller: controller.emailController,
                  obscureText: false,
                  decoration: InputDecoration(
                    labelText: "Enter Email",
                    labelStyle: GoogleFonts.manrope(),
                    filled: true,
                    fillColor: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: theme.iconTheme.color),
                  ),
                ),

                SizedBox(height: 40,),
                /// Button
                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.resetPassword,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : Text(
                        "Reset Password",
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


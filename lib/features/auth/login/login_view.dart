import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:saifiapp/routes/app_routes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'LoginController.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 40),

                /// App Title
                Text(
                  "The Journey Loop",
                  style: GoogleFonts.sora(
                    textStyle: theme.textTheme.titleMedium,
                      color: isDark ? Colors.white : Colors.black
                  ),
                ),

                const SizedBox(height: 30),

                /// Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      if (!isDark)
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome Back",
                        style: GoogleFonts.sora(
                          textStyle: theme.textTheme.headlineSmall,
                          fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Fill out the information below in order to access your account.",
                        style: GoogleFonts.manrope(
                          textStyle: theme.textTheme.bodySmall,
                            color: isDark ? Colors.white : Colors.black
                        ),
                      ),

                      const SizedBox(height: 24),

                      /// Email
                      _InputField(
                        hint: "Email",
                        icon: Icons.email_outlined,
                        controller: Get.find<LoginController>().emailController,
                      ),

                      const SizedBox(height: 16),

                      /// Password
                      _InputField(
                        hint: "Password",
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: Get.find<LoginController>().passwordController,
                      ),

                      const SizedBox(height: 24),

                      /// Sign In Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Get.find<LoginController>().onSignIn();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3CD184),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            "Sign In",
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatefulWidget {
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextEditingController controller;

  const _InputField({
    required this.hint,
    required this.icon,
    this.isPassword = false,
    required this.controller,
  });

  @override
  State<_InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<_InputField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      style: const TextStyle(
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: GoogleFonts.manrope(),
        prefixIcon: Icon(widget.icon),
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            _obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        )
            : null,
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor ??
            theme.colorScheme.surfaceVariant.withOpacity(0.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}


// class _InputField extends StatelessWidget {
//   final String hint;
//   final IconData icon;
//   final bool isPassword;
//   final TextEditingController controller;
//
//   const _InputField({
//     required this.hint,
//     required this.icon,
//     this.isPassword = false,
//     required this.controller,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return TextField(
//       controller: controller,
//       obscureText: isPassword,
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: GoogleFonts.manrope(),
//         prefixIcon: Icon(icon),
//         suffixIcon: isPassword
//             ? const Icon(Icons.visibility_off_outlined)
//             : null,
//         filled: true,
//         fillColor: theme.inputDecorationTheme.fillColor ??
//             theme.colorScheme.surfaceVariant.withOpacity(0.4),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(18),
//           // borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }
// }


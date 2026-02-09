// import 'package:flutter/material.dart';
//
// class OnboardingPage extends StatelessWidget {
//   final String image;
//   final String title;
//   final String subtitle;
//
//   const OnboardingPage({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.subtitle,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 24),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           /// Image with animation
//           TweenAnimationBuilder(
//             tween: Tween<double>(begin: 0.85, end: 1),
//             duration: const Duration(milliseconds: 800),
//             curve: Curves.easeOutExpo,
//             builder: (context, value, child) {
//               return Transform.scale(
//                 scale: value,
//                 child: Opacity(
//                   opacity: value,
//                   child: child,
//                 ),
//               );
//             },
//             child: CircleAvatar(
//               radius: 110,
//               backgroundImage: AssetImage(image),
//             ),
//           ),
//
//           const SizedBox(height: 40),
//
//           /// Title
//           AnimatedOpacity(
//             duration: const Duration(milliseconds: 600),
//             opacity: 1,
//             child: Text(
//               title,
//               textAlign: TextAlign.center,
//               style: theme.textTheme.headlineSmall
//                   ?.copyWith(fontWeight: FontWeight.bold),
//             ),
//           ),
//
//           const SizedBox(height: 10),
//
//           /// Subtitle
//           Text(
//             subtitle,
//             textAlign: TextAlign.center,
//             style: theme.textTheme.bodyMedium,
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

// class OnboardingPage extends StatelessWidget {
//   final String image;
//   final String title;
//   final String subtitle;
//
//   const OnboardingPage({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.subtitle,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 28),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Spacer(),
//
//           /// Image Card
//           Center(
//             child: Container(
//               height: 320,
//               width: 260,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(26),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(.08),
//                     blurRadius: 20,
//                     offset: const Offset(0, 12),
//                   )
//                 ],
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(18),
//                 child: Image.network(
//                   image,
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 50),
//
//           /// Title
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 26,
//               fontWeight: FontWeight.w700,
//               height: 1.3,
//             ),
//           ),
//
//           const SizedBox(height: 12),
//
//           /// Subtitle
//           if (subtitle.isNotEmpty)
//             Text(
//               subtitle,
//               style: TextStyle(
//                 fontSize: 15,
//                 color: Colors.grey.shade600,
//               ),
//             ),
//
//           const Spacer(flex: 2),
//         ],
//       ),
//     );
//   }
// }

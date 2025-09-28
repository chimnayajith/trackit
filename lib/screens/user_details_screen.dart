// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../models/user.dart';
// import '../utils/screenshot_prevention.dart';
// import 'dart:math' as math;

// class UserDetailsScreen extends StatefulWidget {
//   final User user;
  
//   const UserDetailsScreen({super.key, required this.user});

//   @override
//   State<UserDetailsScreen> createState() => _UserDetailsScreenState();
// }

// class _UserDetailsScreenState extends State<UserDetailsScreen> with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _slideAnimation;
  
//   final List<Color> _avatarGradients = [
//     const Color(0xFF614385),
//     const Color(0xFF516395),
//   ];
  
//   @override
//   void initState() {
//     super.initState();
//     ScreenshotPrevention.disableScreenshots();
    
//     // Setup animations
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
    
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
//       ),
//     );
    
//     _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
//       ),
//     );
    
//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
  
//   // Helper function to get initials from name
//   String _getInitials(String name) {
//     final names = name.split(' ');
//     if (names.length >= 2) {
//       return '${names[0][0]}${names[1][0]}'.toUpperCase();
//     } else if (names.isNotEmpty) {
//       return names[0][0].toUpperCase();
//     }
//     return '';
//   }
  
//   // Generate consistent avatar color from name
//   List<Color> _getAvatarGradientColors(String name) {
//     // Create a deterministic seed from the name
//     int seed = 0;
//     for (int i = 0; i < name.length; i++) {
//       seed += name.codeUnitAt(i);
//     }
//     final random = math.Random(seed);
    
//     // Pre-defined pleasing gradient pairs
//     final gradientPairs = [
//       [const Color(0xFF614385), const Color(0xFF516395)], // Deep purple to blue
//       [const Color(0xFF5C258D), const Color(0xFF4389A2)], // Purple to teal
//       [const Color(0xFFff5f6d), const Color(0xFFffc371)], // Coral to amber
//       [const Color(0xFF2980B9), const Color(0xFF6DD5FA)], // Blue to cyan
//       [const Color(0xFF8E2DE2), const Color(0xFF4A00E0)], // Vibrant purple
//       [const Color(0xFF1A2980), const Color(0xFF26D0CE)], // Deep blue to teal
//       [const Color(0xFF4776E6), const Color(0xFF8E54E9)], // Blue to purple
//     ];
    
//     return gradientPairs[random.nextInt(gradientPairs.length)] as List<Color>;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final avatarColors = _getAvatarGradientColors(widget.user.name);
//     final darkMode = Theme.of(context).brightness == Brightness.dark;
//     final backgroundColor = darkMode ? Colors.black : Colors.white;
//     final textColor = darkMode ? Colors.white : Colors.black;
//     final subtleColor = darkMode ? Colors.white70 : Colors.black54;
    
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         systemOverlayStyle: SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: darkMode ? Brightness.light : Brightness.dark,
//         ),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios_rounded, color: textColor),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title: Text(
//           'Student Details',
//           style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
//         ),
//       ),
//       body: AnimatedBuilder(
//         animation: _animationController,
//         builder: (context, child) {
//           return Stack(
//             children: [
//               // Top background gradient
//               Positioned(
//                 top: 0,
//                 left: 0,
//                 right: 0,
//                 height: 240,
//                 child: Opacity(
//                   opacity: _fadeAnimation.value * 0.8,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: avatarColors.map((c) => c.withOpacity(0.7)).toList(),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
              
//               // Floating pattern decoration
//               Positioned(
//                 top: -30,
//                 right: -30,
//                 child: Opacity(
//                   opacity: _fadeAnimation.value * 0.15,
//                   child: Transform.rotate(
//                     angle: -0.2,
//                     child: Container(
//                       height: 200,
//                       width: 200,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(30),
//                         border: Border.all(color: Colors.white, width: 5),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
              
//               SafeArea(
//                 child: SingleChildScrollView(
//                   physics: const BouncingScrollPhysics(),
//                   child: Padding(
//                     padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Top profile section
//                         Transform.translate(
//                           offset: Offset(0, _slideAnimation.value),
//                           child: Opacity(
//                             opacity: _fadeAnimation.value,
//                             child: Center(
//                               child: Column(
//                                 children: [
//                                   Hero(
//                                     tag: 'avatar-${widget.user.roll}',
//                                     child: Container(
//                                       width: 120,
//                                       height: 120,
//                                       decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         gradient: LinearGradient(
//                                           begin: Alignment.topLeft,
//                                           end: Alignment.bottomRight,
//                                           colors: avatarColors,
//                                         ),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: avatarColors[0].withOpacity(0.3),
//                                             blurRadius: 15,
//                                             spreadRadius: 2,
//                                           ),
//                                         ],
//                                       ),
//                                       child: Center(
//                                         child: Text(
//                                           _getInitials(widget.user.name),
//                                           style: const TextStyle(
//                                             fontSize: 42,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(height: 20),
//                                   Text(
//                                     widget.user.name,
//                                     style: TextStyle(
//                                       fontSize: 26,
//                                       fontWeight: FontWeight.bold,
//                                       color: textColor,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 20,
//                                       vertical: 8,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       gradient: LinearGradient(
//                                         colors: [
//                                           avatarColors[0].withOpacity(0.2),
//                                           avatarColors[1].withOpacity(0.2),
//                                         ],
//                                       ),
//                                       borderRadius: BorderRadius.circular(30),
//                                     ),
//                                     child: Text(
//                                       widget.user.club,
//                                       style: TextStyle(
//                                         color: avatarColors[0],
//                                         fontWeight: FontWeight.bold,
//                                         letterSpacing: 0.5,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),

//                         const SizedBox(height: 40),
                        
//                         // Details cards
//                         Transform.translate(
//                           offset: Offset(0, _slideAnimation.value),
//                           child: Opacity(
//                             opacity: _fadeAnimation.value,
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 color: darkMode ? Colors.grey[900] : Colors.grey[50],
//                                 borderRadius: BorderRadius.circular(20),
//                                 boxShadow: darkMode ? [] : [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.08),
//                                     blurRadius: 10,
//                                     spreadRadius: 1,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Padding(
//                                     padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
//                                     child: Text(
//                                       'INFORMATION',
//                                       style: TextStyle(
//                                         fontSize: 13,
//                                         fontWeight: FontWeight.bold,
//                                         letterSpacing: 1.2,
//                                         color: subtleColor,
//                                       ),
//                                     ),
//                                   ),
//                                   _buildDetailItem(
//                                     icon: Icons.badge_rounded,
//                                     color: avatarColors[0],
//                                     title: 'Roll Number',
//                                     value: widget.user.roll,
//                                   ),
//                                   const Divider(),
//                                   _buildDetailItem(
//                                     icon: Icons.person_rounded,
//                                     color: avatarColors[1],
//                                     title: 'Full Name',
//                                     value: widget.user.name,
//                                   ),
//                                   const Divider(),
//                                   _buildDetailItem(
//                                     icon: Icons.group_rounded,
//                                     color: avatarColors[0],
//                                     title: 'Club',
//                                     value: widget.user.club,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
                        
//                         const SizedBox(height: 30),
                        
//                         const SizedBox(height: 40),
                        
//                         // Buttons
//                         Transform.translate(
//                           offset: Offset(0, _slideAnimation.value),
//                           child: Opacity(
//                             opacity: _fadeAnimation.value,
//                             child: Row(
//                               children: [
//                                 Expanded(
//                                   child: ElevatedButton(
//                                     onPressed: () {
//                                       Navigator.of(context).pop();
//                                     },
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: avatarColors[0],
//                                       foregroundColor: Colors.white,
//                                       padding: const EdgeInsets.symmetric(vertical: 16),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(14),
//                                       ),
//                                       elevation: 5,
//                                     ),
//                                     child: const Row(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         Icon(Icons.qr_code_scanner_rounded),
//                                         SizedBox(width: 10),
//                                         Text(
//                                           'Scan Another',
//                                           style: TextStyle(
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         }
//       ),
//     );
//   }

//   Widget _buildDetailItem({
//     required IconData icon,
//     required Color color,
//     required String title,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 46,
//             height: 46,
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               icon,
//               size: 24,
//               color: color,
//             ),
//           ),
//           const SizedBox(width: 20),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     color: Theme.of(context).brightness == Brightness.dark 
//                         ? Colors.grey[400] 
//                         : Colors.grey[600],
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   value,
//                   style: TextStyle(
//                     fontSize: 17,
//                     fontWeight: FontWeight.w600,
//                     color: Theme.of(context).brightness == Brightness.dark 
//                         ? Colors.white 
//                         : Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../models/user.dart';
// import '../utils/screenshot_prevention.dart';
// import 'dart:math' as math;

// class UserDetailsScreen extends StatefulWidget {
//   final User user;
  
//   const UserDetailsScreen({super.key, required this.user});

//   @override
//   State<UserDetailsScreen> createState() => _UserDetailsScreenState();
// }

// class _UserDetailsScreenState extends State<UserDetailsScreen> with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _slideAnimation;
  
//   static const Color primaryColor = Color(0xFFa21846);
  
//   @override
//   void initState() {
//     super.initState();
//     ScreenshotPrevention.disableScreenshots();
    
//     // Setup animations
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
    
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
//       ),
//     );
    
//     _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
//       ),
//     );
    
//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
  
//   // Helper function to get initials from name
//   String _getInitials(String name) {
//     final names = name.split(' ');
//     if (names.length >= 2) {
//       return '${names[0][0]}${names[1][0]}'.toUpperCase();
//     } else if (names.isNotEmpty) {
//       return names[0][0].toUpperCase();
//     }
//     return '';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final darkMode = Theme.of(context).brightness == Brightness.dark;
//     final backgroundColor = darkMode ? Colors.black : const Color(0xFFF5F5F5);
//     final textColor = darkMode ? Colors.white : Colors.black;
//     final subtleColor = darkMode ? Colors.white70 : Colors.black54;
    
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       body: AnimatedBuilder(
//         animation: _animationController,
//         builder: (context, child) {
//           return Stack(
//             children: [
//               // Angled background
//               Positioned(
//                 top: -82.96,
//                 left: -54,
//                 child: Opacity(
//                   opacity: _fadeAnimation.value,
//                   child: Transform.rotate(
//                     angle: 10.96 * math.pi / 180, // Convert degrees to radians
//                     child: Container(
//                       width: 451.5858972310805,
//                       height: 277.00896618636256,
//                       decoration: const BoxDecoration(
//                         color: primaryColor,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
              
//               // Main 45-degree angled background
//               Positioned(
//                 top: 0,
//                 left: 0,
//                 right: 0,
//                 height: 320,
//                 child: Opacity(
//                   opacity: _fadeAnimation.value,
//                   child: Transform.rotate(
//                     angle: 45 * math.pi / 180, // 45 degrees
//                     origin: const Offset(0, 0),
//                     child: Container(
//                       decoration: const BoxDecoration(
//                         color: primaryColor,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
              
//               SafeArea(
//                 child: Column(
//                   children: [
//                     // Header with back button
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                       child: Row(
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
//                             onPressed: () => Navigator.of(context).pop(),
//                           ),
//                         ],
//                       ),
//                     ),
                    
//                     // Profile section
//                     Expanded(
//                       child: SingleChildScrollView(
//                         physics: const BouncingScrollPhysics(),
//                         child: Column(
//                           children: [
//                             // Top profile section
//                             Transform.translate(
//                               offset: Offset(0, _slideAnimation.value),
//                               child: Opacity(
//                                 opacity: _fadeAnimation.value,
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                                   child: Column(
//                                     children: [
//                                       const SizedBox(height: 20),
//                                       // Avatar
//                                       Hero(
//                                         tag: 'avatar-${widget.user.roll}',
//                                         child: Container(
//                                           width: 100,
//                                           height: 100,
//                                           decoration: BoxDecoration(
//                                             shape: BoxShape.circle,
//                                             color: Colors.white,
//                                             boxShadow: [
//                                               BoxShadow(
//                                                 color: Colors.black.withOpacity(0.1),
//                                                 blurRadius: 10,
//                                                 spreadRadius: 2,
//                                               ),
//                                             ],
//                                           ),
//                                           child: const Icon(
//                                             Icons.person,
//                                             size: 50,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(height: 24),
//                                       // Name
//                                       Text(
//                                         widget.user.name,
//                                         style: const TextStyle(
//                                           fontSize: 24,
//                                           fontWeight: FontWeight.bold,
//                                           color: Colors.white,
//                                         ),
//                                         textAlign: TextAlign.center,
//                                       ),
//                                       const SizedBox(height: 8),
//                                       // Roll number
//                                       Text(
//                                         widget.user.roll,
//                                         style: const TextStyle(
//                                           fontSize: 16,
//                                           color: Colors.white70,
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                         textAlign: TextAlign.center,
//                                       ),
//                                       const SizedBox(height: 60),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
                            
//                             // Details card with colored left border
//                             Transform.translate(
//                               offset: Offset(0, _slideAnimation.value),
//                               child: Opacity(
//                                 opacity: _fadeAnimation.value,
//                                 child: Container(
//                                   margin: const EdgeInsets.symmetric(horizontal: 20),
//                                   decoration: BoxDecoration(
//                                     color: Colors.white,
//                                     borderRadius: BorderRadius.circular(12),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Colors.black.withOpacity(0.1),
//                                         blurRadius: 10,
//                                         spreadRadius: 1,
//                                         offset: const Offset(0, 2),
//                                       ),
//                                     ],
//                                   ),
//                                   child: IntrinsicHeight(
//                                     child: Row(
//                                       children: [
//                                         // Left colored border
//                                         Container(
//                                           width: 4,
//                                           decoration: const BoxDecoration(
//                                             color: primaryColor,
//                                             borderRadius: BorderRadius.only(
//                                               topLeft: Radius.circular(12),
//                                               bottomLeft: Radius.circular(12),
//                                             ),
//                                           ),
//                                         ),
//                                         // Content
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Padding(
//                                                 padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
//                                                 child: Text(
//                                                   'STUDENT DETAILS',
//                                                   style: TextStyle(
//                                                     fontSize: 13,
//                                                     fontWeight: FontWeight.bold,
//                                                     letterSpacing: 1.2,
//                                                     color: primaryColor,
//                                                   ),
//                                                 ),
//                                               ),
//                                               _buildDetailItem(
//                                                 icon: Icons.badge_rounded,
//                                                 title: 'Roll Number',
//                                                 value: widget.user.roll,
//                                               ),
//                                               const Divider(height: 1, indent: 20, endIndent: 20),
//                                               _buildDetailItem(
//                                                 icon: Icons.person_rounded,
//                                                 title: 'Full Name',
//                                                 value: widget.user.name,
//                                               ),
//                                               const Divider(height: 1, indent: 20, endIndent: 20),
//                                               _buildDetailItem(
//                                                 icon: Icons.group_rounded,
//                                                 title: 'Club',
//                                                 value: widget.user.club,
//                                               ),
//                                               const SizedBox(height: 20),
//                                             ],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
                            
//                             const SizedBox(height: 40),
                            
//                             // Scan New ID Button
//                             Transform.translate(
//                               offset: Offset(0, _slideAnimation.value),
//                               child: Opacity(
//                                 opacity: _fadeAnimation.value,
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 40),
//                                   child: SizedBox(
//                                     width: double.infinity,
//                                     child: ElevatedButton(
//                                       onPressed: () {
//                                         Navigator.of(context).pop();
//                                       },
//                                       style: ElevatedButton.styleFrom(
//                                         backgroundColor: primaryColor,
//                                         foregroundColor: Colors.white,
//                                         padding: const EdgeInsets.symmetric(vertical: 16),
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         elevation: 3,
//                                       ),
//                                       child: const Row(
//                                         mainAxisAlignment: MainAxisAlignment.center,
//                                         children: [
//                                           Icon(Icons.qr_code_scanner_rounded, size: 20),
//                                           SizedBox(width: 8),
//                                           Text(
//                                             'Scan New ID',
//                                             style: TextStyle(
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
                            
//                             const SizedBox(height: 40),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         }
//       ),
//     );
//   }

//   Widget _buildDetailItem({
//     required IconData icon,
//     required String title,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               icon,
//               size: 20,
//               color: Colors.grey[600],
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../models/user.dart';
// import '../utils/screenshot_prevention.dart';
// import 'dart:math' as math;

// class UserDetailsScreen extends StatefulWidget {
//   final User user;
  
//   const UserDetailsScreen({super.key, required this.user});

//   @override
//   State<UserDetailsScreen> createState() => _UserDetailsScreenState();
// }

// class _UserDetailsScreenState extends State<UserDetailsScreen> with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _slideAnimation;
  
//   static const Color primaryColor = Color(0xFFa21846);
  
//   @override
//   void initState() {
//     super.initState();
//     ScreenshotPrevention.disableScreenshots();
    
//     // Setup animations
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
    
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
//       ),
//     );
    
//     _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
//       ),
//     );
    
//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
  
//   // Helper function to get initials from name
//   String _getInitials(String name) {
//     final names = name.split(' ');
//     if (names.length >= 2) {
//       return '${names[0][0]}${names[1][0]}'.toUpperCase();
//     } else if (names.isNotEmpty) {
//       return names[0][0].toUpperCase();
//     }
//     return '';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final darkMode = Theme.of(context).brightness == Brightness.dark;
//     final backgroundColor = darkMode ? Colors.black : const Color(0xFFF5F5F5);
//     final textColor = darkMode ? Colors.white : Colors.black;
//     final subtleColor = darkMode ? Colors.white70 : Colors.black54;
    
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       body: AnimatedBuilder(
//         animation: _animationController,
//         builder: (context, child) {
//           return Stack(
//             children: [
//               // Slanted background using ClipPath
//               Positioned(
//                 top: 0,
//                 left: 0,
//                 right: 0,
//                 height: 420,
//                 child: Opacity(
//                   opacity: _fadeAnimation.value,
//                   child: ClipPath(
//                     clipper: SlantedClipper(),
//                     child: Container(
//                       decoration: const BoxDecoration(
//                         color: primaryColor,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
              
//               SafeArea(
//                 child: Column(
//                   children: [
//                     // Header with back button
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                       child: Row(
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
//                             onPressed: () => Navigator.of(context).pop(),
//                           ),
//                         ],
//                       ),
//                     ),
                    
//                     // Profile section
//                     Expanded(
//                       child: SingleChildScrollView(
//                         physics: const BouncingScrollPhysics(),
//                         child: Column(
//                           children: [
//                             // Top profile section
//                             Transform.translate(
//                               offset: Offset(0, _slideAnimation.value),
//                               child: Opacity(
//                                 opacity: _fadeAnimation.value,
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                                   child: Column(
//                                     children: [
//                                       const SizedBox(height: 20),
//                                       // Avatar
//                                       Hero(
//                                         tag: 'avatar-${widget.user.roll}',
//                                         child: Container(
//                                           width: 100,
//                                           height: 100,
//                                           decoration: BoxDecoration(
//                                             shape: BoxShape.circle,
//                                             color: Colors.white,
//                                             boxShadow: [
//                                               BoxShadow(
//                                                 color: Colors.black.withOpacity(0.1),
//                                                 blurRadius: 10,
//                                                 spreadRadius: 2,
//                                               ),
//                                             ],
//                                           ),
//                                           child: const Icon(
//                                             Icons.person,
//                                             size: 50,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(height: 24),
//                                       // Name
//                                       Text(
//                                         widget.user.name,
//                                         style: const TextStyle(
//                                           fontSize: 24,
//                                           fontWeight: FontWeight.bold,
//                                           color: Colors.white,
//                                         ),
//                                         textAlign: TextAlign.center,
//                                       ),
//                                       const SizedBox(height: 8),
//                                       // Roll number
//                                       Text(
//                                         widget.user.roll,
//                                         style: const TextStyle(
//                                           fontSize: 16,
//                                           color: Colors.white70,
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                         textAlign: TextAlign.center,
//                                       ),
//                                       const SizedBox(height: 60),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
                            
//                             // Details card with colored left border
//                             Transform.translate(
//                               offset: Offset(0, _slideAnimation.value),
//                               child: Opacity(
//                                 opacity: _fadeAnimation.value,
//                                 child: Container(
//                                   margin: const EdgeInsets.symmetric(horizontal: 20),
//                                   decoration: BoxDecoration(
//                                     color: Colors.white,
//                                     borderRadius: BorderRadius.circular(12),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Colors.black.withOpacity(0.1),
//                                         blurRadius: 10,
//                                         spreadRadius: 1,
//                                         offset: const Offset(0, 2),
//                                       ),
//                                     ],
//                                   ),
//                                   child: IntrinsicHeight(
//                                     child: Row(
//                                       children: [
//                                         // Left colored border
//                                         Container(
//                                           width: 4,
//                                           decoration: const BoxDecoration(
//                                             color: primaryColor,
//                                             borderRadius: BorderRadius.only(
//                                               topLeft: Radius.circular(12),
//                                               bottomLeft: Radius.circular(12),
//                                             ),
//                                           ),
//                                         ),
//                                         // Content
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Padding(
//                                                 padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
//                                                 child: Text(
//                                                   'STUDENT DETAILS',
//                                                   style: TextStyle(
//                                                     fontSize: 13,
//                                                     fontWeight: FontWeight.bold,
//                                                     letterSpacing: 1.2,
//                                                     color: primaryColor,
//                                                   ),
//                                                 ),
//                                               ),
//                                               _buildDetailItem(
//                                                 icon: Icons.badge_rounded,
//                                                 title: 'Roll Number',
//                                                 value: widget.user.roll,
//                                               ),
//                                               const Divider(height: 1, indent: 20, endIndent: 20),
//                                               _buildDetailItem(
//                                                 icon: Icons.person_rounded,
//                                                 title: 'Full Name',
//                                                 value: widget.user.name,
//                                               ),
//                                               const Divider(height: 1, indent: 20, endIndent: 20),
//                                               _buildDetailItem(
//                                                 icon: Icons.group_rounded,
//                                                 title: 'Club',
//                                                 value: widget.user.club,
//                                               ),
//                                               const SizedBox(height: 20),
//                                             ],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
                            
//                             const SizedBox(height: 40),
                            
//                             // Scan New ID Button
//                             Transform.translate(
//                               offset: Offset(0, _slideAnimation.value),
//                               child: Opacity(
//                                 opacity: _fadeAnimation.value,
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 40),
//                                   child: SizedBox(
//                                     width: double.infinity,
//                                     child: ElevatedButton(
//                                       onPressed: () {
//                                         Navigator.of(context).pop();
//                                       },
//                                       style: ElevatedButton.styleFrom(
//                                         backgroundColor: primaryColor,
//                                         foregroundColor: Colors.white,
//                                         padding: const EdgeInsets.symmetric(vertical: 16),
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         elevation: 3,
//                                       ),
//                                       child: const Row(
//                                         mainAxisAlignment: MainAxisAlignment.center,
//                                         children: [
//                                           Icon(Icons.qr_code_scanner_rounded, size: 20),
//                                           SizedBox(width: 8),
//                                           Text(
//                                             'Scan New ID',
//                                             style: TextStyle(
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
                            
//                             const SizedBox(height: 40),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         }
//       ),
//     );
//   }

//   Widget _buildDetailItem({
//     required IconData icon,
//     required String title,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               icon,
//               size: 20,
//               color: Colors.grey[600],
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';
import '../utils/screenshot_prevention.dart';
import 'dart:math' as math;

class UserDetailsScreen extends StatefulWidget {
  final User user;
  
  const UserDetailsScreen({super.key, required this.user});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  
  static const Color primaryColor = Color(0xFFa21846);
  
  @override
  void initState() {
    super.initState();
    ScreenshotPrevention.disableScreenshots();
    
    // Setup animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
    
    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  // Helper function to get initials from name
  String _getInitials(String name) {
    final names = name.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty) {
      return names[0][0].toUpperCase();
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = darkMode ? Colors.black : const Color(0xFFF5F5F5);
    final textColor = darkMode ? Colors.white : Colors.black;
    final subtleColor = darkMode ? Colors.white70 : Colors.black54;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Stack(
            children: [
              // Slanted background using ClipPath
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 420,
                child: Opacity(
                  opacity: _fadeAnimation.value,
                  child: ClipPath(
                    clipper: SlantedClipper(),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
              
              SafeArea(
                child: Column(
                  children: [
                    // Header with back button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0EFEF).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Profile section
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            // Top profile section
                            Transform.translate(
                              offset: Offset(0, _slideAnimation.value),
                              child: Opacity(
                                opacity: _fadeAnimation.value,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24),
                                  child: Column(
                                    children: [
                                      const SizedBox(height: 20),
                                      // Avatar
                                      Hero(
                                        tag: 'avatar-${widget.user.roll}',
                                        child: Container(
                                          width: 100,
                                          height: 100,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.1),
                                                blurRadius: 10,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.person,
                                            size: 50,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      // Name
                                      Text(
                                        widget.user.name,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      // Roll number
                                      Text(
                                        widget.user.roll,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 60),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            
                            // Details card with colored left border
                            Transform.translate(
                              offset: Offset(0, _slideAnimation.value),
                              child: Opacity(
                                opacity: _fadeAnimation.value,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: IntrinsicHeight(
                                    child: Row(
                                      children: [
                                        // Left colored border
                                        Container(
                                          width: 4,
                                          decoration: const BoxDecoration(
                                            color: primaryColor,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              bottomLeft: Radius.circular(12),
                                            ),
                                          ),
                                        ),
                                        // Content
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                                                child: Text(
                                                  'STUDENT DETAILS',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 1.2,
                                                    color: primaryColor,
                                                  ),
                                                ),
                                              ),
                                              _buildDetailItem(
                                                icon: Icons.badge_rounded,
                                                title: 'Roll Number',
                                                value: widget.user.roll,
                                              ),
                                              const Divider(height: 1, indent: 20, endIndent: 20),
                                              _buildDetailItem(
                                                icon: Icons.person_rounded,
                                                title: 'Full Name',
                                                value: widget.user.name,
                                              ),
                                              const Divider(height: 1, indent: 20, endIndent: 20),
                                              _buildDetailItem(
                                                icon: Icons.group_rounded,
                                                title: 'Club',
                                                value: widget.user.club,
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
                            ),
                            
                            const SizedBox(height: 40),
                            
                            // Scan New ID Button
                            Transform.translate(
                              offset: Offset(0, _slideAnimation.value),
                              child: Opacity(
                                opacity: _fadeAnimation.value,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 40),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryColor,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 3,
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.qr_code_scanner_rounded, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            'Scan New ID',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class SlantedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    
    // Start from top-left
    path.moveTo(0, 0);
    
    // Go to top-right
    path.lineTo(size.width, 0);
    
    // Go to bottom-right but with a slant (45 degrees)
    path.lineTo(size.width, size.height * 0.7);
    
    // Go to bottom-left with slant
    path.lineTo(0, size.height * 0.9);
    
    // Close the path
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
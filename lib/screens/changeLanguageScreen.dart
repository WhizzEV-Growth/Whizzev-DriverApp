import 'dart:ui'; // Required for ImageFilter

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChangeLanguage extends StatefulWidget {
  const ChangeLanguage({super.key});

  @override
  State<ChangeLanguage> createState() => _ChangeLanguageState();
}

class _ChangeLanguageState extends State<ChangeLanguage> {
  SharedPreferences? prefs;
  bool? language; // true = English, false = Hindi

  @override
  void initState() {
    super.initState();
    checkLanguage();
  }

  void checkLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      language = prefs.getBool('language') ?? true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF2F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Container(
            margin: const EdgeInsets.only(left: 10),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
            ),
            child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF172739), size: 20),
          ),
        ),
        title: Text(
          "Change Language".tr,
          style: const TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Stack(
        children: [
          // --- AMBIENT BACKGROUND ---
          Positioned(
            top: -100,
            left: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4B72FC).withOpacity(0.2),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -50,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                height: 200,
                width: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purple.withOpacity(0.15),
                ),
              ),
            ),
          ),

          // --- MAIN CONTENT ---
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Select your preferred language",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // LANGUAGE CARDS
                  Row(
                    children: [
                      // English Option
                      Expanded(
                        child: _buildLanguageCard(
                          title: 'English',
                          subTitle: 'English',
                          isSelected: language == true,
                          onTap: () async {
                            var locale = const Locale('en', 'US');
                            Get.updateLocale(locale);
                            SharedPreferences prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('language', true);
                            setState(() {
                              language = true;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 20),

                      // Hindi Option
                      Expanded(
                        child: _buildLanguageCard(
                          title: 'हिंदी',
                          subTitle: 'Hindi',
                          isSelected: language == false,
                          onTap: () async {
                            var locale = const Locale('hi', 'IN');
                            Get.updateLocale(locale);
                            SharedPreferences prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('language', false);
                            setState(() {
                              language = false;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageCard({
    required String title,
    required String subTitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 160,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4B72FC) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF4B72FC) : Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? const Color(0xFF4B72FC).withOpacity(0.4) : Colors.grey.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Check Icon Circle
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.white.withOpacity(0.2) : Colors.grey[100],
                ),
                child: Icon(
                  isSelected ? Icons.check_circle : Icons.radio_button_off,
                  color: isSelected ? Colors.white : Colors.grey[400],
                  size: 20,
                ),
              ),
            ),

            // Text Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF172739),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subTitle,
                    style: TextStyle(
                      color: isSelected ? Colors.white.withOpacity(0.8) : Colors.grey[500],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عن التطبيق', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.search_rounded, size: 42, color: Colors.white),
                ),
                const SizedBox(height: 18),
                const Text(
                  kAppName,
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'الإصدار 1.0.0',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),
                const Text(
                  'نظام للبحث عن المفقودات: انشر بلاغ عن حاجة ضاعت منك، '
                  'أو عن حاجة لقيتها، وتواصل مع صاحبها بسهولة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.9,
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w600,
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

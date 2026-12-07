import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppUtils {
  AppUtils._();

  static const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];



  static String arDigits(Object value) {
    return value.toString().replaceAllMapped(
          RegExp(r'[0-9]'),
          (m) => _arabicDigits[int.parse(m[0]!)],
        );
  }


  static String toWesternDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.write(rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.write(rune - 0x06F0);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  


  static String? normalizeEgyptPhone(String input) {
    var d = toWesternDigits(input).replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('0020')) {
      d = d.substring(4);
    } else if (d.startsWith('20') && d.length == 12) {
      d = d.substring(2);
    }
    if (d.startsWith('0')) d = d.substring(1);
    if (d.length == 10 && d.startsWith('1')) return d;
    return null;
  }

  static String phoneToEmail(String tenDigits) => '20$tenDigits@hatergaa.app';

  static String accountPhone(String tenDigits) => '+20$tenDigits';


  static String formatAccountPhone(String phone) {
    if (phone.length != 13 || !phone.startsWith('+20')) return phone;
    final d = phone.substring(3);
    return '+20 ${d.substring(0, 2)} ${d.substring(2, 6)} ${d.substring(6)}';
  }

  
  static String localPhone(String phone) {
    if (phone.length != 13 || !phone.startsWith('+20')) return phone;
    return '0${phone.substring(3)}';
  }


  static String formatLocalPhone(String phone) {
    if (phone.length != 11) return phone;
    return '${phone.substring(0, 3)} ${phone.substring(3, 7)} ${phone.substring(7)}';
  }

  // ------------------------------------------------------------------ نصوص

  static String initial(String name) {
    final t = name.trim();
    if (t.isEmpty) return '؟';
    return String.fromCharCode(t.runes.first);
  }

  static String shortName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) return name.trim();
    return '${parts[0]} ${String.fromCharCode(parts[1].runes.first)}.';
  }

  static String greeting() {
    final h = DateTime.now().hour;
    return h < 12 ? 'صباح الخير' : 'مساء الخير';
  }


  static String normalizeArabic(String s) {
    var r = toWesternDigits(s).toLowerCase();
    r = r.replaceAll(RegExp(r'[ً-ٰٟـ]'), '');
    r = r
        .replaceAll(RegExp(r'[إأآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    return r.trim();
  }

  // ------------------------------------------------------------------ وقت

  static String _count(int n, String one, String two, String few, String many) {
    if (n == 1) return one;
    if (n == 2) return two;
    final num = arDigits(n);
    return n <= 10 ? '$num $few' : '$num $many';
  }

  static String timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) {
      return 'منذ ${_count(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة')}';
    }
    if (diff.inHours < 24) {
      return 'منذ ${_count(diff.inHours, 'ساعة', 'ساعتين', 'ساعات', 'ساعة')}';
    }
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 30) {
      return 'منذ ${_count(diff.inDays, 'يوم', 'يومين', 'أيام', 'يومًا')}';
    }
    final months = diff.inDays ~/ 30;
    if (months < 12) {
      return 'منذ ${_count(months, 'شهر', 'شهرين', 'شهور', 'شهرًا')}';
    }
    final years = math.max(1, diff.inDays ~/ 365);
    return 'منذ ${_count(years, 'سنة', 'سنتين', 'سنوات', 'سنة')}';
  }

  static String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

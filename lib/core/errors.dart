import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// بيحوّل أي إيرور لرسالة عربي مفهومة للمستخدم.
String friendlyError(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'رقم الموبايل ده مسجّل قبل كده، جرّب تسجّل دخول';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'رقم الموبايل أو كلمة السر غلط';
      case 'weak-password':
        return 'كلمة السر ضعيفة، لازم 6 حروف أو أرقام على الأقل';
      case 'network-request-failed':
        return 'مفيش اتصال بالإنترنت، تأكد من النت وحاول تاني';
      case 'too-many-requests':
        return 'محاولات كتير، استنى شوية وحاول تاني';
      case 'user-disabled':
        return 'الحساب ده متوقف';
      case 'operation-not-allowed':
        return 'فعّل تسجيل الدخول بـ Email/Password من Firebase Authentication';
      default:
        return 'حصلت مشكلة في تسجيل الدخول (${e.code})';
    }
  }
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'مفيش صلاحية. تأكد إنك نسخت قواعد Firestore من ملف firestore.rules';
      case 'unavailable':
        return 'مفيش اتصال بالإنترنت، تأكد من النت وحاول تاني';
      default:
        return 'حصلت مشكلة في قاعدة البيانات (${e.code})';
    }
  }
  if (e is TimeoutException) {
    return 'الطلب أخد وقت طويل، تأكد من النت وحاول تاني';
  }
  return 'حصلت مشكلة غير متوقعة، حاول تاني';
}

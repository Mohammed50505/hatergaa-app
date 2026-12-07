import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/report.dart';
import '../providers/providers.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/primary_button.dart';
import '../widgets/report_widgets.dart';

void openReport(BuildContext context, Report report) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ReportDetailsScreen(report: report)),
  );
}

class ReportDetailsScreen extends ConsumerWidget {
  const ReportDetailsScreen({super.key, required this.report});

  final Report report;

  Future<void> _call(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: report.contactPhone);
    var ok = false;
    try {
      ok = await launchUrl(uri);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      showSnack(
          context, 'مقدرناش نفتح تطبيق الاتصال، الرقم: ${report.contactPhone}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider).valueOrNull?.uid;
    final isMine = uid != null && uid == report.ownerId;
    final lost = report.type == ReportType.lost;
    final tint = lost ? AppColors.lostBg : AppColors.foundBg;
    final accent = lost ? AppColors.lost : AppColors.found;
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tint,
      body: Stack(
        fit: StackFit.expand,
        children: [
     
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 250,
            child: report.imageBase64 != null
                ? Image.memory(
                    base64Decode(report.imageBase64!),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) =>
                        _IconHeader(report: report, accent: accent),
                  )
                : _IconHeader(report: report, accent: accent),
          ),
          Positioned(
            top: topPad + 10,
            right: 16,
            child: const BackSquare(),
          ),

          // المحتوى
          Positioned.fill(
            top: 215,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusChip.type(report.type),
                              const SizedBox(width: 10),
                              const Icon(Icons.schedule,
                                  size: 14, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                AppUtils.timeAgo(report.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (report.isClosed) ...[
                                const SizedBox(width: 10),
                                StatusChip.restored(),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            report.title,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${report.area}  ·  ${AppUtils.formatDate(report.createdAt)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSoft,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (report.description.isNotEmpty)
                            Text(
                              report.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.8,
                                color: AppColors.textSoft,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          const SizedBox(height: 20),
                          _OwnerCard(report: report),
                          const SizedBox(height: 14),
                          _ContactCard(phone: report.contactPhone),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      10,
                      20,
                      MediaQuery.of(context).padding.bottom + 16,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMine)
                          const Text(
                            'ده بلاغك إنت',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          )
                        else if (report.isClosed)
                          const Text(
                            'البلاغ ده اتقفل',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          )
                        else ...[
                          const Text(
                            'يفتح تطبيق الاتصال العادي على موبايلك',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 10),
                          PrimaryButton(
                            label: 'اتصل بصاحب البلاغ',
                            icon: Icons.phone_outlined,
                            onPressed: () => _call(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconHeader extends StatelessWidget {
  const _IconHeader({required this.report, required this.accent});

  final Report report;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      color:
          report.type == ReportType.lost ? AppColors.lostBg : AppColors.foundBg,
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(report.category.icon, size: 72, color: accent),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'صورة توضيحية',
              style: TextStyle(
                  color: accent, fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: kSoftShadow,
      ),
      child: Row(
        children: [
          Avatar(letter: AppUtils.initial(report.ownerName), size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppUtils.shortName(report.ownerName),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'عضو منذ ${report.ownerSince.year}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Text(
            'صاحب البلاغ',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: kSoftShadow,
      ),
      child: Column(
        children: [
          const Text(
            'رقم التواصل مع صاحب البلاغ',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              AppUtils.formatLocalPhone(phone),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'اتأكد إن الحاجة بتاعته قبل ما تسلّمها',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

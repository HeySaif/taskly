import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/session_controller.dart';
import 'common.dart';

/// Bell icon -> list of notifications from the backend.
Future<void> showNotificationsDialog(BuildContext context) async {
  final session = context.read<SessionController>();
  await showDialog<void>(
    context: context,
    builder: (ctx) {
      final list = ctx.watch<SessionController>().notifications;
      return AlertDialog(
        backgroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.peachSoft, borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.notifications_rounded, size: 20, color: AppColors.orange),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(ctx.tr('Notifications', 'اطلاعات'), style: ctx.ts(16, weight: FontWeight.w800)),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: list.isEmpty
              ? Text(
                  ctx.tr('No notifications yet.', 'ابھی کوئی اطلاع نہیں۔'),
                  style: ctx.ts(13, weight: FontWeight.w500, color: AppColors.muted),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (c, i) {
                    final n = list[i];
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: n.isRead ? AppColors.peachMid : AppColors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            c.loc(n.text),
                            style: c.ts(12.5, weight: n.isRead ? FontWeight.w500 : FontWeight.w700, height: 1.4),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
            child: Text(ctx.tr('Got it', 'ٹھیک ہے'), style: ctx.ts(13, weight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      );
    },
  );
  // Mark as read once the dialog is closed.
  session.markAllRead();
}

/// Avatar tap -> language + mode switch.
Future<void> showProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      final session = ctx.watch<SessionController>();
      final profile = session.profile;
      final name = (profile?.name?.trim().isNotEmpty ?? false)
          ? profile!.name!
          : ctx.tr('Guest', 'مہمان');
      final inCustomerMode = session.mode == UserRole.customer;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: ClipOval(
                      child: AppImage(url: profile?.photoUrl, fallbackIcon: Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(name, style: ctx.ts(17, weight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(ctx.tr('Language', 'زبان'), style: ctx.ts(12, weight: FontWeight.w800, color: AppColors.muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  PillChip(
                    label: 'English',
                    selected: !session.isUr,
                    onTap: () => session.setLanguage('en'),
                    fontSize: 13,
                  ),
                  PillChip(
                    label: 'اردو',
                    selected: session.isUr,
                    onTap: () => session.setLanguage('ur'),
                    fontSize: 13,
                  ),
                ],
              ),
              if (profile?.hasWorkerProfile ?? false) ...[
                const SizedBox(height: 20),
                GlossyButton(
                  teal: true,
                  leading: Icons.swap_horiz_rounded,
                  label: inCustomerMode
                      ? ctx.tr('Switch to Worker mode', 'ورکر موڈ پر جائیں')
                      : ctx.tr('Switch to Customer mode', 'کسٹمر موڈ پر جائیں'),
                  onPressed: () {
                    final goWorker = inCustomerMode;
                    session.setMode(goWorker ? UserRole.worker : UserRole.customer);
                    Navigator.pop(ctx);
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      goWorker ? AppRoutes.requests : AppRoutes.home,
                      (r) => false,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

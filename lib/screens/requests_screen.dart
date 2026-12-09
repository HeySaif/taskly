import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../models/models.dart';
import '../state/worker_controller.dart';
import '../widgets/bottom_navs.dart';
import '../widgets/common.dart';

/// SCREEN 09 - My Requests (worker)
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorkerController>().ensureAll();
    });
  }

  String _filterLabel(BuildContext context, RequestStatus? s) {
    if (s == null) return context.tr('All', 'سب');
    if (s == RequestStatus.pending) return context.tr('Pending', 'زیر التواء');
    if (s == RequestStatus.selected) return context.tr('Selected', 'منتخب');
    if (s == RequestStatus.declined) return context.tr('Not Selected', 'مسترد');
    return context.tr('Closed', 'بند');
  }

  void _readAloud(WorkerController w) {
    // TODO: real text-to-speech (package: flutter_tts)
    final msg = context.trNow(
      'You have ${w.requests.length} job requests: ${w.countRequests(RequestStatus.pending)} pending, '
          '${w.countRequests(RequestStatus.selected)} selected, and ${w.countRequests(RequestStatus.declined)} not selected.',
      'آپ کی ${w.requests.length} درخواستیں ہیں: ${w.countRequests(RequestStatus.pending)} زیر التواء، '
          '${w.countRequests(RequestStatus.selected)} منتخب، اور ${w.countRequests(RequestStatus.declined)} مسترد۔',
    );
    showToast(context, msg);
  }

  void _showDetails(JobRequest r) {
    // Strings are prepared here (button callback), styles are applied
    // inside a Builder (build time).
    final areaLabel = context.trNow('Area:', 'علاقہ:');
    final budgetLabel = context.trNow('Budget:', 'بجٹ:');
    final note = context.trNow(
      'Your saved worker profile was attached automatically.',
      'آپ کا پروفائل خودکار طور پر منسلک کر دیا گیا ہے۔',
    );
    final areaValue = _areaText(context, r, now: true);

    showInfoDialog(
      context,
      title: context.locNow(r.title),
      icon: Icons.description_rounded,
      closeLabel: context.trNow('Close', 'بند کریں'),
      content: Builder(
        builder: (ctx) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$areaLabel $areaValue', style: ctx.ts(13, weight: FontWeight.w600, color: AppColors.muted)),
            const SizedBox(height: 4),
            Text('$budgetLabel ${formatMoney(r.budget)}', style: ctx.ts(13, weight: FontWeight.w600, color: AppColors.muted)),
            const SizedBox(height: 8),
            Text(note, style: ctx.ts(11.5, weight: FontWeight.w500, color: AppColors.faint)),
          ],
        ),
      ),
    );
  }

  String _areaText(BuildContext context, JobRequest r, {bool now = false}) {
    final base = now ? context.locNow(r.area) : context.loc(r.area);
    if (r.distanceKm == null) return base;
    final km = r.distanceKm!.toStringAsFixed(1);
    final unit = now ? context.trNow('km', 'کلومیٹر') : context.tr('km', 'کلومیٹر');
    return '$base · $km $unit';
  }

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WorkerController>();
    final filters = <RequestStatus?>[null, ...RequestStatus.values];

    return TasklyScaffold(
      bottomBar: const WorkerBottomNav(active: WorkerTab.requests),
      body: Column(
        children: [
          AppHeader(
            title: context.tr('My Requests', 'میری درخواستیں'),
            actions: [
              CircleIconButton(
                icon: Icons.volume_up_rounded,
                color: AppColors.orange,
                size: 38,
                onTap: w.requests.isEmpty ? null : () => _readAloud(w),
              ),
            ],
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) => PillChip(
                label: _filterLabel(ctx, filters[i]),
                selected: w.requestFilter == filters[i],
                onTap: () => w.setRequestFilter(filters[i]),
              ),
            ),
          ),
          Expanded(
            child: StatusView(
              status: w.requestsStatus,
              onRetry: w.loadRequests,
              builder: (ctx) {
                final list = w.filteredRequests;
                return RefreshIndicator(
                  color: AppColors.orange,
                  onRefresh: w.loadRequests,
                  child: list.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            const SizedBox(height: 24),
                            EmptyStateCard(
                              icon: Icons.inbox_rounded,
                              title: ctx.tr('No requests here yet', 'یہاں ابھی کوئی درخواست نہیں'),
                              message: ctx.tr(
                                'Requests with this status will appear here.',
                                'اس حیثیت کی درخواستیں یہاں نظر آئیں گی۔',
                              ),
                              buttonLabel: w.requestFilter == null ? null : ctx.tr('Show All', 'سب دیکھیں'),
                              onPressed: w.requestFilter == null ? null : () => w.setRequestFilter(null),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: list.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (c, i) => _RequestCard(
                            request: list[i],
                            areaText: _areaText(c, list[i]),
                            onOpen: () => _showDetails(list[i]),
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.areaText, required this.onOpen});
  final JobRequest request;
  final String areaText;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final r = request;
    return SoftCard(
      padding: const EdgeInsets.all(12),
      onTap: onOpen,
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AppImage(url: r.imageUrl, categoryId: r.categoryId),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        context.loc(r.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.ts(13.5, weight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(formatMoney(r.budget), style: context.ts(12, weight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 12, color: AppColors.orange),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        areaText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.ts(11, weight: FontWeight.w500, color: AppColors.faint),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _badge(context, r.status),
                    GlossyCircle(size: 28, onTap: onOpen),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, RequestStatus s) {
    if (s == RequestStatus.pending) {
      return StatusBadge(
        label: context.tr('Pending', 'زیر التواء'),
        icon: Icons.schedule_rounded,
        background: AppColors.peachSoft,
        foreground: AppColors.orange,
      );
    }
    if (s == RequestStatus.selected) {
      return StatusBadge(
        label: context.tr('Selected', 'منتخب شدہ'),
        icon: Icons.check_circle_rounded,
        background: AppColors.successBg,
        foreground: AppColors.success,
      );
    }
    if (s == RequestStatus.declined) {
      return StatusBadge(
        label: context.tr('Not Selected', 'مسترد'),
        icon: Icons.cancel_rounded,
        background: AppColors.dangerBg,
        foreground: AppColors.danger,
      );
    }
    return StatusBadge(
      label: context.tr('Closed', 'بند'),
      icon: Icons.lock_outline_rounded,
      background: AppColors.stoneBg,
      foreground: AppColors.muted,
    );
  }
}

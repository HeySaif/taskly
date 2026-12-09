import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../models/models.dart';
import '../state/customer_controller.dart';
import '../state/session_controller.dart';
import '../widgets/bottom_navs.dart';
import '../widgets/common.dart';
import '../widgets/session_dialogs.dart';

/// SCREEN 13 - Customer Home
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CustomerController>().ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final c = context.watch<CustomerController>();
    final profile = session.profile;

    return TasklyScaffold(
      bottomBar: const CustomerBottomNav(),
      body: Column(
        children: [
          _TopBar(profile: profile, unread: session.unreadCount),
          Expanded(
            child: StatusView(
              status: c.status,
              onRetry: c.load,
              builder: (_) => RefreshIndicator(
                color: AppColors.orange,
                onRefresh: c.load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SearchRow(),
                      const SizedBox(height: 16),
                      _PostJobBanner(
                        city: profile == null ? '' : context.loc(profile.city),
                        imageUrl: c.bannerImageUrl,
                      ),
                      const SizedBox(height: 20),
                      _CategoriesHeader(),
                      const SizedBox(height: 10),
                      _CategoryPills(controller: c),
                      const SizedBox(height: 16),
                      _ServicesGrid(controller: c),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- top bar
class _TopBar extends StatelessWidget {
  const _TopBar({required this.profile, required this.unread});
  final UserProfile? profile;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final hasName = profile?.name?.trim().isNotEmpty ?? false;
    final name = hasName ? profile!.name! : context.tr('Guest', 'مہمان');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showProfileSheet(context),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: AppColors.peachSoft, shape: BoxShape.circle),
                    child: ClipOval(
                      child: AppImage(url: profile?.photoUrl, fallbackIcon: Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.ts(14.5, weight: FontWeight.w800),
                        ),
                        Text(
                          greetingFor(DateTime.now(), context.isUr),
                          style: context.ts(11.5, weight: FontWeight.w500, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          CircleIconButton(
            icon: Icons.notifications_none_rounded,
            showDot: unread > 0,
            onTap: () => showNotificationsDialog(context),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- search
class _SearchRow extends StatelessWidget {
  const _SearchRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: AppShadows.soft,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                // Tapping opens the category search (screen 14) with the keyboard ready.
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.categories,
                  arguments: const CategoryScreenArgs(autofocusSearch: true),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, size: 19, color: AppColors.faint),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr('Search services...', 'سروس تلاش کریں...'),
                          style: context.ts(12.5, weight: FontWeight.w500, color: AppColors.faint),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        CircleIconButton(
          icon: Icons.mic_none_rounded,
          color: AppColors.orange,
          onTap: () {
            // TODO: voice search (package: speech_to_text)
            showToast(
              context,
              context.trNow('Voice search is coming soon.', 'آواز سے تلاش جلد آ رہی ہے۔'),
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- banner
class _PostJobBanner extends StatelessWidget {
  const _PostJobBanner({required this.city, required this.imageUrl});
  final String city;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 138),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppGradients.promo,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x38DF741F), blurRadius: 26, spreadRadius: -10, offset: Offset(0, 12)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$city · ${context.tr('Same Day', 'آج ہی')}',
                  style: context.ts(10.5, weight: FontWeight.w700, color: const Color(0xFF9E4E12)),
                ),
                const SizedBox(height: 2),
                Text(context.tr('Post a Job', 'نیا کام پوسٹ'), style: context.ts(21, weight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  context.tr('Verified Pros in 10 mins', '10 منٹ میں تصدیق شدہ کاریگر'),
                  style: context.ts(11, weight: FontWeight.w500, color: const Color(0xFF44403C)),
                ),
                const SizedBox(height: 12),
                GlossyButton(
                  label: context.tr('Post Now', 'ابھی پوسٹ کریں'),
                  expand: false,
                  verticalPadding: 9,
                  fontSize: 11.5,
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.categories),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AppImage(url: imageUrl, fallbackIcon: Icons.engineering_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- categories
class _CategoriesHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(context.tr('Categories', 'اقسام'), style: context.ts(15, weight: FontWeight.w800)),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.categories),
          child: Text(
            context.tr('See all', 'سب دیکھیں'),
            style: context.ts(12, weight: FontWeight.w700, color: AppColors.orange),
          ),
        ),
      ],
    );
  }
}

class _CategoryPills extends StatelessWidget {
  const _CategoryPills({required this.controller});
  final CustomerController controller;

  @override
  Widget build(BuildContext context) {
    final cats = controller.categories;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: cats.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          if (i == 0) {
            return PillChip(
              label: ctx.tr('All', 'سب'),
              selected: controller.homeFilter == 'all',
              onTap: () => controller.setHomeFilter('all'),
            );
          }
          final cat = cats[i - 1];
          return PillChip(
            label: ctx.loc(cat.name),
            selected: controller.homeFilter == cat.id,
            onTap: () => controller.setHomeFilter(cat.id),
          );
        },
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid({required this.controller});
  final CustomerController controller;

  @override
  Widget build(BuildContext context) {
    final items = controller.homeCategories;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            context.tr('No services available yet.', 'ابھی کوئی سروس دستیاب نہیں۔'),
            style: context.ts(13, weight: FontWeight.w500, color: AppColors.muted),
          ),
        ),
      );
    }
    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 172,
      ),
      itemBuilder: (ctx, i) {
        final cat = items[i];
        return _ServiceCard(
          category: cat,
          onTap: () {
            // Pre-fill the Post Job form with this category.
            controller.selectCategory(cat.id);
            Navigator.pushNamed(ctx, AppRoutes.post);
          },
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.category, required this.onTap});
  final ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AppImage(url: category.imageUrl, categoryId: category.id),
                  ),
                ),
                if (category.badge.isNotEmpty)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.tealDeep,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.loc(category.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.ts(12.5, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatMoney(category.startingRate),
                      style: context.ts(11, weight: FontWeight.w700, color: AppColors.orange),
                    ),
                  ],
                ),
              ),
              GlossyCircle(onTap: onTap),
            ],
          ),
        ],
      ),
    );
  }
}

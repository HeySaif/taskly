import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../core/routes.dart';
import '../state/customer_controller.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/common.dart';

/// SCREEN 14 - Select Category
class SelectCategoryScreen extends StatefulWidget {
  const SelectCategoryScreen({super.key});

  @override
  State<SelectCategoryScreen> createState() => _SelectCategoryScreenState();
}

class _SelectCategoryScreenState extends State<SelectCategoryScreen> {
  String _query = ''; // only this screen cares about the search text
  CategoryScreenArgs _args = const CategoryScreenArgs();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CustomerController>().ensureLoaded();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final a = ModalRoute.of(context)?.settings.arguments;
    if (a is CategoryScreenArgs) _args = a;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomerController>();
    final list = c.searchCategories(_query);
    final hasSelection = c.draft.categoryId != null;

    return TasklyScaffold(
      bottomBar: BottomActionBar(
        child: GlossyButton(
          label: context.tr('Continue', 'آگے بڑھیں'),
          trailing: Icons.arrow_forward_rounded,
          // Disabled until a category is picked.
          onPressed: hasSelection
              ? () {
                  if (_args.popOnContinue) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.pushNamed(context, AppRoutes.post);
                  }
                }
              : null,
        ),
      ),
      body: Column(
        children: [
          AppHeader(title: context.tr('Select Category', 'سروس کا انتخاب')),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: AppShadows.soft,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, size: 19, color: AppColors.faint),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      autofocus: _args.autofocusSearch,
                      onChanged: (v) => setState(() => _query = v),
                      style: context.ts(12.5, weight: FontWeight.w500),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: context.tr('Search electrician, plumber...', 'کیٹیگری تلاش کریں...'),
                        hintStyle: context.ts(12.5, weight: FontWeight.w500, color: AppColors.faint),
                        contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: StatusView(
              status: c.status,
              onRetry: c.load,
              builder: (_) {
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      context.tr('No matching services.', 'کوئی سروس نہیں ملی۔'),
                      style: context.ts(13, weight: FontWeight.w500, color: AppColors.muted),
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 166,
                  ),
                  itemBuilder: (ctx, i) {
                    final cat = list[i];
                    final active = c.draft.categoryId == cat.id;
                    return SoftCard(
                      padding: const EdgeInsets.all(10),
                      borderColor: active ? AppColors.orange : Colors.transparent,
                      onTap: () => c.selectCategory(cat.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: AppImage(url: cat.imageUrl, categoryId: cat.id),
                                  ),
                                ),
                                if (active)
                                  PositionedDirectional(
                                    top: 6,
                                    end: 6,
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: const BoxDecoration(
                                        gradient: AppGradients.glossy,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(ctx.loc(cat.name), style: ctx.ts(12.5, weight: FontWeight.w800)),
                          Text(
                            ctx.loc(cat.subtitle),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ctx.ts(10.5, weight: FontWeight.w500, color: AppColors.muted),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

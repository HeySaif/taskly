import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/l10n.dart';
import '../state/load_status.dart';

/// Fallback icon when a category has no picture yet.
IconData iconForCategory(String? id) {
  switch (id) {
    case 'electrician':
      return Icons.electrical_services_rounded;
    case 'plumber':
      return Icons.plumbing_rounded;
    case 'ac':
      return Icons.ac_unit_rounded;
    case 'carpenter':
      return Icons.handyman_rounded;
    case 'painter':
      return Icons.format_paint_rounded;
    case 'cleaner':
      return Icons.cleaning_services_rounded;
    default:
      return Icons.build_rounded;
  }
}

// ---------------------------------------------------------------------------
// Page frame: cream gradient + safe area + optional bottom bar
// ---------------------------------------------------------------------------
class TasklyScaffold extends StatelessWidget {
  const TasklyScaffold({super.key, required this.body, this.bottomBar});
  final Widget body;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFCF8F3), AppColors.creamDeep],
          ),
        ),
        child: SafeArea(bottom: bottomBar == null, child: body),
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Top title row used by most screens. Back button shows only if there
/// is a screen to go back to.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.title, this.actions = const [], this.showBack});
  final String title;
  final List<Widget> actions;
  final bool? showBack;

  @override
  Widget build(BuildContext context) {
    final canBack = showBack ?? Navigator.of(context).canPop();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          if (canBack) ...[
            CircleIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(title, style: context.ts(17, weight: FontWeight.w800)),
          ),
          ...actions,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cards + buttons
// ---------------------------------------------------------------------------
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.onTap,
    this.borderColor,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: r,
        boxShadow: AppShadows.soft,
        border: borderColor == null ? null : Border.all(color: borderColor!, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// White round button with shadow (back arrow, bell, mic...).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 40,
    this.color = AppColors.ink,
    this.background = Colors.white,
    this.showDot = false,
    this.badgeText,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color background;
  final bool showDot;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            boxShadow: AppShadows.soft,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 19, color: color),
              if (showDot)
                PositionedDirectional(
                  top: size * 0.24,
                  end: size * 0.26,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The orange glossy pill button.
class GlossyButton extends StatelessWidget {
  const GlossyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.loading = false,
    this.teal = false,
    this.expand = true,
    this.verticalPadding = 14,
    this.fontSize = 14,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? leading;
  final IconData? trailing;
  final bool loading;
  final bool teal;
  final bool expand;
  final double verticalPadding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          gradient: teal ? AppGradients.teal : AppGradients.glossy,
          borderRadius: BorderRadius.circular(40),
          boxShadow: teal ? AppShadows.teal : AppShadows.glossy,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: verticalPadding, horizontal: 20),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  else ...[
                    if (leading != null) ...[
                      Icon(leading, size: 17, color: Colors.white),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: context.ts(fontSize, weight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 8),
                      Icon(trailing, size: 17, color: Colors.white),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small orange circle with an arrow.
class GlossyCircle extends StatelessWidget {
  const GlossyCircle({super.key, this.icon = Icons.arrow_forward_rounded, this.size = 28, this.onTap});
  final IconData icon;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            gradient: AppGradients.glossy,
            shape: BoxShape.circle,
            boxShadow: AppShadows.glossy,
          ),
          child: Icon(icon, size: size * 0.5, color: Colors.white),
        ),
      ),
    );
  }
}

/// Filter pill: orange gradient when selected, white when not.
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap, this.fontSize = 12});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: selected ? AppGradients.glossy : null,
        color: selected ? null : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: selected ? AppShadows.glossy : AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: context.ts(
                fontSize,
                weight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Option pill used on the Job Preview screen (peach when selected).
class SoftPill extends StatelessWidget {
  const SoftPill({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.peachSoft : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: selected ? null : AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              label,
              style: context.ts(
                11,
                weight: FontWeight.w700,
                color: selected ? AppColors.orange : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.icon, required this.background, required this.foreground});
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Text(label, style: context.ts(10.5, weight: FontWeight.w700, color: foreground)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Images: network URL, asset path, or icon fallback
// ---------------------------------------------------------------------------
class AppImage extends StatelessWidget {
  const AppImage({super.key, required this.url, this.categoryId, this.fallbackIcon, this.fit = BoxFit.cover});
  final String? url;
  final String? categoryId;
  final IconData? fallbackIcon;
  final BoxFit fit;

  Widget _fallback() => Container(
        color: AppColors.peachSoft,
        alignment: Alignment.center,
        child: Icon(fallbackIcon ?? iconForCategory(categoryId), color: AppColors.tealMid, size: 30),
      );

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return _fallback();
    if (u.startsWith('http')) {
      return Image.network(
        u,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (c, e, s) => _fallback(),
        loadingBuilder: (c, child, progress) =>
            progress == null ? child : Container(color: AppColors.peachSoft),
      );
    }
    return Image.asset(
      u,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (c, e, s) => _fallback(),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading / error / empty states
// ---------------------------------------------------------------------------
class StatusView extends StatelessWidget {
  const StatusView({super.key, required this.status, required this.onRetry, required this.builder});
  final LoadStatus status;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    if (status == LoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.faint),
              const SizedBox(height: 10),
              Text(
                context.tr('Could not load data.', 'ڈیٹا لوڈ نہیں ہو سکا۔'),
                style: context.ts(14, weight: FontWeight.w600, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              GlossyButton(
                label: context.tr('Retry', 'دوبارہ کوشش کریں'),
                onPressed: onRetry,
                expand: false,
                verticalPadding: 10,
                fontSize: 13,
              ),
            ],
          ),
        ),
      );
    }
    if (status == LoadStatus.idle || status == LoadStatus.loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.orange));
    }
    return builder(context);
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
    this.iconColor = AppColors.orange,
    this.iconBackground = AppColors.peachSoft,
  });
  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: iconBackground, borderRadius: BorderRadius.circular(18)),
              child: Icon(icon, size: 28, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: context.ts(14, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.ts(12, weight: FontWeight.w500, color: AppColors.muted, height: 1.4),
            ),
            if (buttonLabel != null && onPressed != null) ...[
              const SizedBox(height: 16),
              GlossyButton(
                label: buttonLabel!,
                onPressed: onPressed,
                expand: false,
                verticalPadding: 10,
                fontSize: 12,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dialogs + toast
// ---------------------------------------------------------------------------
class _DialogIcon extends StatelessWidget {
  const _DialogIcon(this.icon, {this.danger = false});
  final IconData icon;
  final bool danger;
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: danger ? AppColors.dangerBg : AppColors.peachSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 20, color: danger ? AppColors.danger : AppColors.orange),
      );
}

/// Returns true if the user pressed the confirm button.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required IconData icon,
  required String confirmLabel,
  required String cancelLabel,
  bool danger = false,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          _DialogIcon(icon, danger: danger),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: ctx.ts(16, weight: FontWeight.w800))),
        ],
      ),
      content: Text(
        message,
        style: ctx.ts(13.5, weight: FontWeight.w500, color: AppColors.muted, height: 1.45),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel, style: ctx.ts(13, weight: FontWeight.w700, color: AppColors.muted)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: danger ? AppColors.danger : AppColors.orange,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: Text(confirmLabel, style: ctx.ts(13, weight: FontWeight.w700, color: Colors.white)),
        ),
      ],
    ),
  );
}

/// A dialog with custom content and one close button.
Future<void> showInfoDialog(
  BuildContext context, {
  required String title,
  required IconData icon,
  required Widget content,
  required String closeLabel,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          _DialogIcon(icon),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: ctx.ts(16, weight: FontWeight.w800))),
        ],
      ),
      content: SingleChildScrollView(child: content),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: Text(closeLabel, style: ctx.ts(13, weight: FontWeight.w700, color: Colors.white)),
        ),
      ],
    ),
  );
}

void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
      backgroundColor: AppColors.ink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      duration: const Duration(milliseconds: 2400),
    ),
  );
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../features/habits/data/habit_repository_impl.dart';
import '../../../features/habits/domain/habit_model.dart';
import '../../../features/tracking/domain/completion_record.dart';
import '../../../providers/habit_providers.dart';
import '../../../providers/notification_providers.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/tracking_providers.dart';
import '../../../shared/icons/iconsax.dart';
import '../../../shared/widgets/app_snack_bar.dart';

// ── Top-level helpers ─────────────────────────────────────────────────────────

Future<void> _sendTestNotification(BuildContext context, WidgetRef ref) async {
  await ref.read(notificationServiceProvider).showTestNotification();
  if (!context.mounted) return;
  AppSnackBar.show(context, 'Test notification sent!');
}

Future<void> _exportCsv(BuildContext context) async {
  final habits = HabitRepositoryImpl().getAll();
  final completions =
      Hive.box<CompletionRecord>('completions').values.toList();
  final fmt = DateFormat('yyyy-MM-dd');

  final lines = <String>['habit_name,date,completed,streak_at_time'];
  for (final c in completions) {
    final habit = habits.where((h) => h.id == c.habitId).firstOrNull;
    final name = (habit?.name ?? 'Unknown').replaceAll(',', ';');
    lines.add('$name,${fmt.format(c.date)},true,');
  }

  final bytes = Uint8List.fromList(utf8.encode(lines.join('\n')));
  await Share.shareXFiles(
    [XFile.fromData(bytes, mimeType: 'text/csv', name: 'rootine_export.csv')],
    subject: 'Rootine habit data',
  );

  if (!context.mounted) return;
  AppSnackBar.show(context, 'Exported ${completions.length} records');
}

Future<void> _clearData(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Clear all data?'),
      content: const Text(
        'This will permanently delete all habits and completion history. '
        'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          child: const Text('Delete everything'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  await Hive.box<HabitModel>('habits').clear();
  await Hive.box<CompletionRecord>('completions').clear();
  await ref.read(notificationServiceProvider).cancelAll();

  ref.invalidate(habitsProvider);
  ref.invalidate(habitByIdProvider);
  ref.invalidate(todayCompletedIdsProvider);
  ref.invalidate(completionsForHabitProvider);
  ref.invalidate(currentStreakProvider);
  ref.invalidate(longestStreakProvider);
  ref.invalidate(isCompletedTodayProvider);
  ref.invalidate(weeklyStatsProvider);
  ref.invalidate(last30DaysProvider);
  ref.invalidate(bestCurrentStreakProvider);
  ref.invalidate(bestEverStreakProvider);
  ref.invalidate(last30DaysCompletionRateProvider);
  ref.invalidate(habitLast30DaysRateProvider);

  if (context.mounted) context.goNamed('today');
}

Future<void> _launchStore() async {
  final market = Uri.parse('market://details?id=com.rootine.app');
  final playStore = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.rootine.app');
  if (!await launchUrl(market)) {
    await launchUrl(playStore, mode: LaunchMode.externalApplication);
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22.sp),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        children: [
          // ── Appearance ──────────────────────────────────────────────────
          _SettingsSection(
            title: 'Appearance',
            tiles: [
              _SettingsTile(
                icon: themeMode == ThemeMode.dark
                    ? IconsaxBold.moon
                    : Iconsax.moon,
                title: 'Theme',
                trailing: const _ThemeSegmentedButton(),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // ── Notifications ────────────────────────────────────────────────
          _SettingsSection(
            title: 'Notifications',
            tiles: [
              _SettingsTile(
                icon: Iconsax.notification,
                title: 'Habit reminders',
                subtitle: "Manage per-habit in each habit's settings",
                trailing: Icon(Iconsax.arrow_right_3,
                    size: 18.r,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.35)),
                onTap: () => context.goNamed('habits'),
              ),
              _SettingsTile(
                icon: Iconsax.send_1,
                title: 'Send test notification',
                subtitle: 'Verify notifications are working',
                onTap: () => _sendTestNotification(context, ref),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // ── Data ─────────────────────────────────────────────────────────
          _SettingsSection(
            title: 'Data',
            tiles: [
              _SettingsTile(
                icon: Iconsax.document_download,
                title: 'Export data',
                subtitle: 'Download your habit history as CSV',
                onTap: () => _exportCsv(context),
              ),
              _SettingsTile(
                icon: Iconsax.trash,
                iconColor: Theme.of(context).colorScheme.error,
                title: 'Clear all data',
                titleColor: Theme.of(context).colorScheme.error,
                subtitle: 'Permanently delete all habits and history',
                onTap: () => _clearData(context, ref),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // ── About ─────────────────────────────────────────────────────────
          _SettingsSection(
            title: 'About',
            tiles: [
              _SettingsTile(
                icon: Iconsax.info_circle,
                title: 'Rootine',
                subtitle: 'Version 1.0.0',
                trailing: Text('🌿', style: TextStyle(fontSize: 20.sp)),
              ),
              _SettingsTile(
                icon: Iconsax.star,
                title: 'Rate Rootine',
                subtitle: 'Enjoy the app? Leave us a review',
                onTap: _launchStore,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Theme segmented button ────────────────────────────────────────────────────

class _ThemeSegmentedButton extends ConsumerWidget {
  const _ThemeSegmentedButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeProvider);
    return SegmentedButton<ThemeMode>(
      segments: [
        ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Iconsax.mobile, size: 16.r)),
        ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Iconsax.sun_1, size: 16.r)),
        ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Iconsax.moon, size: 16.r)),
      ],
      selected: {current},
      showSelectedIcon: false,
      style: ButtonStyle(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      onSelectionChanged: (newSel) {
        final mode = newSel.first;
        ref.read(themeProvider.notifier).state = mode;
        Hive.box('settings').put('theme_mode', mode.index);
      },
    );
  }
}

// ── Reusable section ──────────────────────────────────────────────────────────

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF9E9E9E),
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            children: [
              for (int i = 0; i < tiles.length; i++) ...[
                tiles[i],
                if (i < tiles.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 52.w,
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.5),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── Reusable tile ─────────────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22.r,
              color: iconColor ??
                  Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: 8.w),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

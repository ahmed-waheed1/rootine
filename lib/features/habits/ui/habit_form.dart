import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../features/habits/data/habit_repository_impl.dart';
import '../../../features/habits/domain/habit_model.dart';
import '../../../providers/habit_providers.dart';
import '../../../providers/notification_providers.dart';
import '../../../shared/icons/iconsax.dart';
import '../../../shared/widgets/app_snack_bar.dart';

// ─── Icon catalogue ────────────────────────────────────────────────────────────

const _kPickerIcons = [
  Iconsax.drop,      Iconsax.activity,  Iconsax.cup,       Iconsax.book,
  Iconsax.moon,      Iconsax.heart,     Iconsax.flash,     Iconsax.medal,
  Iconsax.music,     Iconsax.wallet,    Iconsax.weight,    Iconsax.people,
  Iconsax.sun_1,     Iconsax.clock,     Iconsax.setting_2, Iconsax.chart,
  Iconsax.brush,     Iconsax.game,      Iconsax.coffee,    Iconsax.car,
];

// ─── Preset colour palette ─────────────────────────────────────────────────────

const _kPresetColors = [
  Color(0xFF1D9E75), Color(0xFF534AB7), Color(0xFFD85A30), Color(0xFFBA7517),
  Color(0xFF378ADD), Color(0xFFE53935), Color(0xFF00ACC1), Color(0xFF43A047),
];

// ─── Day labels ────────────────────────────────────────────────────────────────

const _kDayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

// ─────────────────────────────────────────────────────────────────────────────
// HabitForm
// ─────────────────────────────────────────────────────────────────────────────

/// Full-screen form used by both AddHabitScreen and EditHabitScreen.
/// Pass [initial] to pre-fill for editing; leave null to create.
class HabitForm extends ConsumerStatefulWidget {
  const HabitForm({super.key, this.initial});

  final HabitModel? initial;

  @override
  ConsumerState<HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<HabitForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late int _iconCodePoint;
  late Color _color;
  late Set<int> _days;
  int? _reminderTime;
  bool _isSaving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final h = widget.initial;
    _nameCtrl = TextEditingController(text: h?.name ?? '');
    _iconCodePoint = h?.iconCodePoint ?? Iconsax.heart.codePoint;
    _color = h != null ? Color(h.colorValue) : _kPresetColors.first;
    _days = h != null ? Set<int>.from(h.targetDays) : {0, 1, 2, 3, 4, 5, 6};
    _reminderTime = h?.reminderTime;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  // ── Persistence ─────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_days.isEmpty) {
      _showError('Select at least one target day.');
      return;
    }
    setState(() => _isSaving = true);
    try {
      _isEdit ? await _update() : await _create();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _create() async {
    final id = const Uuid().v4();
    final habit = HabitModel(
      id: id,
      name: _nameCtrl.text.trim(),
      colorValue: _color.toARGB32(),
      iconCodePoint: _iconCodePoint,
      reminderTime: _reminderTime,
      targetDays: _days.toList()..sort(),
      createdAt: DateTime.now(),
    );
    await HabitRepositoryImpl().save(habit);
    if (_reminderTime != null) {
      await ref.read(notificationServiceProvider).scheduleReminder(
            id: habit.notificationId,
            habitName: habit.name,
            reminderTime: _reminderTime!,
          );
    }
    ref.invalidate(habitsProvider);
    if (mounted) context.pop();
  }

  Future<void> _update() async {
    final h = widget.initial!;
    h
      ..name = _nameCtrl.text.trim()
      ..colorValue = _color.toARGB32()
      ..iconCodePoint = _iconCodePoint
      ..reminderTime = _reminderTime
      ..targetDays = (_days.toList()..sort());
    await HabitRepositoryImpl().save(h);

    final svc = ref.read(notificationServiceProvider);
    await svc.cancelReminder(h.notificationId);
    if (_reminderTime != null) {
      await svc.scheduleReminder(
        id: h.notificationId,
        habitName: h.name,
        reminderTime: _reminderTime!,
      );
    }
    ref.invalidate(habitsProvider);
    if (mounted) context.pop();
  }

  // ── Pickers ──────────────────────────────────────────────────────────────────

  Future<void> _pickTime() async {
    final init = _reminderTime == null
        ? TimeOfDay.now()
        : TimeOfDay(hour: _reminderTime! ~/ 60, minute: _reminderTime! % 60);
    final picked = await showTimePicker(context: context, initialTime: init);
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _openColorPicker() async {
    Color picked = _color;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose color'),
        contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        content: StatefulBuilder(
          builder: (_, setS) => ColorPicker(
            color: picked,
            onColorChanged: (c) => setS(() => picked = c),
            enableOpacity: false,
            showColorCode: true,
            colorCodeHasColor: true,
            pickersEnabled: const {
              ColorPickerType.wheel: true,
              ColorPickerType.primary: false,
              ColorPickerType.accent: false,
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) setState(() => _color = picked);
  }

  void _showError(String msg) {
    AppSnackBar.show(context, msg, isError: true);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Iconsax.close_square),
          onPressed: () => context.pop(),
          tooltip: 'Close',
        ),
        title: Text(_isEdit ? 'Edit habit' : 'New habit'),
        actions: _isEdit
            ? [
                Hero(
                  tag: 'habit_icon_${widget.initial!.id}',
                  child: CircleAvatar(
                    radius: 18.r,
                    backgroundColor: _color.withValues(alpha: 0.15),
                    child: Icon(
                      // ignore: non_const_argument_for_const_parameter
                      IconData(_iconCodePoint,
                          fontFamily: 'IconsaxPlusLinear',
                          fontPackage: 'iconsax_plus'),
                      color: _color,
                      size: 18.r,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
              ]
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1 ── Name ────────────────────────────────────────────
                    _Label('Habit name'),
                    TextFormField(
                      controller: _nameCtrl,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'e.g. Drink 2L water',
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Habit name is required'
                          : null,
                    ),

                    SizedBox(height: 24.h),

                    // 2 ── Icon ────────────────────────────────────────────
                    _Label('Icon'),
                    _IconPicker(
                      selected: _iconCodePoint,
                      onChanged: (cp) =>
                          setState(() => _iconCodePoint = cp),
                    ),

                    SizedBox(height: 24.h),

                    // 3 ── Color ───────────────────────────────────────────
                    _Label('Color'),
                    _ColorRow(
                      selected: _color,
                      onPreset: (c) => setState(() => _color = c),
                      onCustom: _openColorPicker,
                    ),

                    SizedBox(height: 24.h),

                    // 4 ── Target days ─────────────────────────────────────
                    _Label('Target days'),
                    _DayPicker(
                      selected: _days,
                      onToggle: (i) => setState(() {
                        if (_days.contains(i) && _days.length > 1) {
                          _days.remove(i);
                        } else {
                          _days.add(i);
                        }
                      }),
                    ),

                    SizedBox(height: 24.h),

                    // 5 ── Reminder ────────────────────────────────────────
                    _Label('Reminder'),
                    _ReminderTile(
                      reminderTime: _reminderTime,
                      onTap: _pickTime,
                      onClear: () => setState(() => _reminderTime = null),
                    ),

                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            ),
          ),

          // ── Save button ─────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 52.h,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Update habit' : 'Save habit',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.6),
          ),
        ),
      );
}

// ── Icon picker ───────────────────────────────────────────────────────────────

class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _kPickerIcons.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
        mainAxisExtent: 72.w,
      ),
      itemBuilder: (ctx, i) {
        final icon = _kPickerIcons[i];
        final isSelected = icon.codePoint == selected;
        return GestureDetector(
          onTap: () => onChanged(icon.codePoint),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF1D9E75)
                  : const Color(0xFFE1F5EE),
              borderRadius: BorderRadius.circular(12.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF085041),
              size: 26.r,
            ),
          ),
        );
      },
    );
  }
}

// ── Color row ─────────────────────────────────────────────────────────────────

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.selected,
    required this.onPreset,
    required this.onCustom,
  });

  final Color selected;
  final ValueChanged<Color> onPreset;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ..._kPresetColors.map((c) {
            final isSelected = selected.toARGB32() == c.toARGB32();
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: GestureDetector(
                onTap: () => onPreset(c),
                child: _ColorCircle(color: c, isSelected: isSelected),
              ),
            );
          }),
          GestureDetector(
            onTap: onCustom,
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                  width: 1.5,
                ),
              ),
              child: Icon(
                Iconsax.add_circle,
                size: 20.r,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorCircle extends StatelessWidget {
  const _ColorCircle({required this.color, required this.isSelected});

  final Color color;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    if (!isSelected) {
      return Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
    }
    // Selected: colored border → white gap → colored fill
    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5.w),
      ),
      padding: EdgeInsets.all(3.w),
      child: Container(
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

// ── Day picker ────────────────────────────────────────────────────────────────

class _DayPicker extends StatelessWidget {
  const _DayPicker({required this.selected, required this.onToggle});

  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(7, (i) {
        final isOn = selected.contains(i);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 6 ? 6.w : 0),
            child: GestureDetector(
              onTap: () => onToggle(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 40.h,
                decoration: BoxDecoration(
                  color: isOn ? const Color(0xFF1D9E75) : Colors.transparent,
                  border: Border.all(
                    color: isOn
                        ? const Color(0xFF1D9E75)
                        : const Color(0xFFE1F5EE),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  _kDayLabels[i],
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: isOn ? Colors.white : const Color(0xFF085041),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── Reminder tile ─────────────────────────────────────────────────────────────

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.reminderTime,
    required this.onTap,
    required this.onClear,
  });

  final int? reminderTime;
  final VoidCallback onTap;
  final VoidCallback onClear;

  String _formatTime(BuildContext context) {
    final tod = TimeOfDay(
      hour: reminderTime! ~/ 60,
      minute: reminderTime! % 60,
    );
    return tod.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.35),
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        leading: Icon(
          Iconsax.notification,
          color: Theme.of(context).colorScheme.primary,
          size: 22.r,
        ),
        title: Text(
          reminderTime == null ? 'No reminder' : _formatTime(context),
          style: TextStyle(
            fontSize: 14.sp,
            color: reminderTime == null
                ? Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5)
                : null,
          ),
        ),
        trailing: reminderTime != null
            ? IconButton(
                icon: Icon(Iconsax.close_circle, size: 20.r),
                onPressed: onClear,
                tooltip: 'Clear reminder',
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

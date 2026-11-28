import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/reminder_models.dart';
import '../../../services/reminder_api_service.dart';

/// Modal bottom sheet to create or edit a reminder per Section 4.8 & 6
class AddReminderSheet extends StatefulWidget {
  final String? initialTitle;
  final DateTime? initialDate;
  final String? initialTithiMonth;
  final String? initialTithiPaksha;
  final String? initialTithiName;
  final RecurrenceType initialRecurrenceType;
  final ValueChanged<ReminderItem> onSave;

  const AddReminderSheet({
    super.key,
    this.initialTitle,
    this.initialDate,
    this.initialTithiMonth,
    this.initialTithiPaksha,
    this.initialTithiName,
    this.initialRecurrenceType = RecurrenceType.solarDate,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialTitle,
    DateTime? initialDate,
    String? initialTithiMonth,
    String? initialTithiPaksha,
    String? initialTithiName,
    RecurrenceType initialRecurrenceType = RecurrenceType.solarDate,
    required ValueChanged<ReminderItem> onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddReminderSheet(
        initialTitle: initialTitle,
        initialDate: initialDate,
        initialTithiMonth: initialTithiMonth,
        initialTithiPaksha: initialTithiPaksha,
        initialTithiName: initialTithiName,
        initialRecurrenceType: initialRecurrenceType,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  late final TextEditingController _titleController;
  late RecurrenceType _recurrenceType;
  late DateTime _selectedSolarDate;
  late String _selectedMonth;
  late String _selectedPaksha;
  late String _selectedTithi;
  late ReminderLeadTime _selectedLeadTime;
  late TimeOfDay _selectedTime;
  String _selectedCategory = 'custom';

  static const List<String> gujMonths = [
    'કારતક', 'માગશર', 'પોષ', 'મહા', 'ફાગણ', 'ચૈત્ર',
    'વૈશાખ', 'જેઠ', 'અષાઢ', 'શ્રાવણ', 'ભાદરવો', 'આસો'
  ];

  static const List<String> tithiNames = [
    'એકમ', 'બીજ', 'ત્રીજ', 'ચોથ', 'પાંચમ', 'છઠ્ઠ', 'સાતમ', 'આઠમ',
    'નોમ', 'દશમ', 'અગિયારસ', 'બારસ', 'તેરસ', 'ચૌદશ', 'પૂનમ', 'અમાસ'
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _recurrenceType = widget.initialRecurrenceType;
    _selectedSolarDate = widget.initialDate ?? DateTime.now().add(const Duration(days: 1));
    _selectedMonth = widget.initialTithiMonth ?? 'ભાદરવો';
    _selectedPaksha = widget.initialTithiPaksha ?? 'વદ';
    _selectedTithi = widget.initialTithiName ?? 'અમાસ';
    _selectedLeadTime = ReminderLeadTime.sameDay;
    _selectedTime = const TimeOfDay(hour: 8, minute: 0);

    if (widget.initialTitle != null && widget.initialTitle!.contains('શ્રાદ્ધ')) {
      _selectedCategory = 'shraddh';
      _recurrenceType = RecurrenceType.tithi;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickSolarDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedSolarDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.deepMaroon,
                  onPrimary: AppColors.parchmentIvory,
                  secondary: AppColors.marigoldSaffron,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedSolarDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.deepMaroon,
                  onPrimary: AppColors.parchmentIvory,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('કૃપા કરીને રીમાઇન્ડરનું નામ દાખલ કરો.'),
          backgroundColor: AppColors.deepMaroon,
        ),
      );
      return;
    }

    final formattedTime = _selectedTime.format(context);
    final now = DateTime.now();
    final id = 'rem-${now.millisecondsSinceEpoch}';

    final item = ReminderItem(
      id: id,
      title: title,
      eventCategory: _selectedCategory,
      recurrenceType: _recurrenceType,
      solarDate: _recurrenceType == RecurrenceType.solarDate
          ? DateFormat('yyyy-MM-dd').format(_selectedSolarDate)
          : null,
      tithiMonth: _recurrenceType == RecurrenceType.tithi ? _selectedMonth : null,
      tithiPaksha: _recurrenceType == RecurrenceType.tithi ? _selectedPaksha : null,
      tithiName: _recurrenceType == RecurrenceType.tithi ? _selectedTithi : null,
      leadTime: _selectedLeadTime,
      frequency: ReminderFrequency.yearly,
      timeStr: formattedTime,
      createdAt: now.toIso8601String(),
      nextOccurrenceDate: _recurrenceType == RecurrenceType.solarDate
          ? DateFormat('yyyy-MM-dd').format(_selectedSolarDate)
          : DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 14))),
      nextOccurrenceLabel: _recurrenceType == RecurrenceType.solarDate
          ? DateFormat('dd/MM/yyyy').format(_selectedSolarDate)
          : '$_selectedMonth $_selectedPaksha $_selectedTithi',
    );

    try {
      // Direct persistence
      await ReminderApiService().createReminder(item);
      widget.onSave(item);
    } catch (e) {
      debugPrint('Reminder creation error: $e');
      widget.onSave(item);
    } finally {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: bottomInset + 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(
          color: AppColors.antiqueGold.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.antiqueGold.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Sheet Title
            Text(
              '+ નવું રીમાઇન્ડર (New Reminder)',
              style: AppTypography.display18.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
              ),
            ),
            const SizedBox(height: 16),

            // 1. Title Input
            Text(
              'રીમાઇન્ડરનું નામ (Event Title)*',
              style: AppTypography.body12.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'દા.ત. દાદાજીનું શ્રાદ્ધ, પૂજા, જન્મદિવસ',
                hintStyle: AppTypography.body14.copyWith(
                  color: isDark
                      ? AppColors.parchmentIvory.withValues(alpha: 0.4)
                      : AppColors.charcoalInk.withValues(alpha: 0.4),
                ),
                filled: true,
                fillColor: isDark
                    ? AppColors.deepMaroon.withValues(alpha: 0.15)
                    : AppColors.antiqueGold.withValues(alpha: 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(
                    color: AppColors.antiqueGold.withValues(alpha: 0.4),
                  ),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.marigoldSaffron, width: 1.5),
                ),
              ),
              style: AppTypography.body14.copyWith(
                color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
              ),
            ),
            const SizedBox(height: 16),

            // 2. Recurrence Type Selector (Solar Date vs Tithi based)
            Text(
              'પુનરાવર્તન પદ્ધતિ (Recurrence Type)*',
              style: AppTypography.body12.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildRecurrenceChip(
                    label: '📅 તારીખ (Solar Date)',
                    selected: _recurrenceType == RecurrenceType.solarDate,
                    onTap: () => setState(() => _recurrenceType = RecurrenceType.solarDate),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRecurrenceChip(
                    label: '🌙 તિથિ (Tithi Based)',
                    selected: _recurrenceType == RecurrenceType.tithi,
                    onTap: () => setState(() => _recurrenceType = RecurrenceType.tithi),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Conditional Date or Tithi Configuration
            if (_recurrenceType == RecurrenceType.solarDate) ...[
              Text(
                'તારીખ પસંદ કરો (Select Date)',
                style: AppTypography.body12.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickSolarDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.deepMaroon.withValues(alpha: 0.15)
                        : AppColors.antiqueGold.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.antiqueGold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('d MMMM yyyy').format(_selectedSolarDate),
                        style: AppTypography.body14.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                        ),
                      ),
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 18,
                        color: AppColors.antiqueGold,
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              // Tithi Recurrence (Gujarati Month + Paksha + Tithi)
              Text(
                'તિથિ વિગત (Tithi Details — શ્રાદ્ધ/વ્રત માટે)',
                style: AppTypography.body12.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  // Month dropdown
                  Expanded(
                    flex: 4,
                    child: DropdownButtonFormField<String>(
                      value: _selectedMonth,
                      items: gujMonths.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (val) => setState(() => _selectedMonth = val!),
                      decoration: InputDecoration(
                        labelText: 'મહિનો',
                        filled: true,
                        fillColor: isDark
                            ? AppColors.deepMaroon.withValues(alpha: 0.15)
                            : AppColors.antiqueGold.withValues(alpha: 0.08),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Paksha toggle (Sud / Vad)
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _selectedPaksha,
                      items: const [
                        DropdownMenuItem(value: 'સુદ', child: Text('સુદ (Sud)')),
                        DropdownMenuItem(value: 'વદ', child: Text('વદ (Vad)')),
                      ],
                      onChanged: (val) => setState(() => _selectedPaksha = val!),
                      decoration: InputDecoration(
                        labelText: 'પક્ષ',
                        filled: true,
                        fillColor: isDark
                            ? AppColors.deepMaroon.withValues(alpha: 0.15)
                            : AppColors.antiqueGold.withValues(alpha: 0.08),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Tithi name dropdown
                  Expanded(
                    flex: 4,
                    child: DropdownButtonFormField<String>(
                      value: _selectedTithi,
                      items: tithiNames.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (val) => setState(() => _selectedTithi = val!),
                      decoration: InputDecoration(
                        labelText: 'તિથિ',
                        filled: true,
                        fillColor: isDark
                            ? AppColors.deepMaroon.withValues(alpha: 0.15)
                            : AppColors.antiqueGold.withValues(alpha: 0.08),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // 4. Lead Time & Time Selector Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'સૂચના સમય (Lead Time)',
                        style: AppTypography.body12.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<ReminderLeadTime>(
                        value: _selectedLeadTime,
                        items: const [
                          DropdownMenuItem(
                            value: ReminderLeadTime.sameDay,
                            child: Text('તે જ દિવસે'),
                          ),
                          DropdownMenuItem(
                            value: ReminderLeadTime.oneDayBefore,
                            child: Text('1 દિવસ અગાઉ'),
                          ),
                          DropdownMenuItem(
                            value: ReminderLeadTime.threeDaysBefore,
                            child: Text('3 દિવસ અગાઉ'),
                          ),
                        ],
                        onChanged: (val) => setState(() => _selectedLeadTime = val!),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: isDark
                              ? AppColors.deepMaroon.withValues(alpha: 0.15)
                              : AppColors.antiqueGold.withValues(alpha: 0.08),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'સમય (Time)',
                        style: AppTypography.body12.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: _pickTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.deepMaroon.withValues(alpha: 0.15)
                                : AppColors.antiqueGold.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: AppColors.antiqueGold.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedTime.format(context),
                                style: AppTypography.body14.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                                ),
                              ),
                              Icon(Icons.access_time, size: 16, color: AppColors.antiqueGold),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 5. Submit Action Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepMaroon,
                  foregroundColor: AppColors.parchmentIvory,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4), // 4px per Section 5
                  ),
                  elevation: 2,
                ),
                child: Text(
                  'રીમાઇન્ડર સાચવો (Save Reminder)',
                  style: AppTypography.body14.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.parchmentIvory,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurrenceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon)
              : (isDark ? AppColors.indigoNight : AppColors.parchmentIvory),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.antiqueGold.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.body12.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark ? AppColors.indigoNight : AppColors.parchmentIvory)
                : (isDark ? AppColors.parchmentIvory : AppColors.charcoalInk),
          ),
        ),
      ),
    );
  }
}

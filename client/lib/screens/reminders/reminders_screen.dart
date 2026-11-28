import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/reminder_models.dart';
import '../../services/reminder_api_service.dart';
import 'widgets/add_reminder_sheet.dart';

/// My Reminders screen per docs/design-spec.md Section 4.8 & docs/feature-spec.md Section 6
class RemindersScreen extends StatefulWidget {
  final ReminderApiService? apiService;

  const RemindersScreen({super.key, this.apiService});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late final ReminderApiService _apiService;
  bool _isLoading = false;

  List<ReminderItem> _upcoming = [];
  List<ReminderItem> _thisMonth = [];
  List<ReminderItem> _later = [];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ReminderApiService();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    setState(() => _isLoading = true);
    try {
      final grouped = await _apiService.getGroupedReminders();
      if (mounted) {
        setState(() {
          _upcoming = grouped.upcoming;
          _thisMonth = grouped.thisMonth;
          _later = grouped.later;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openAddSheet() {
    AddReminderSheet.show(
      context,
      onSave: (newItem) async {
        await _apiService.createReminder(newItem);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'રીમાઇન્ડર સાચવ્યું: ${newItem.title}',
                style: AppTypography.body14.copyWith(color: AppColors.parchmentIvory),
              ),
              backgroundColor: AppColors.deepMaroon,
            ),
          );
          _loadReminders();
        }
      },
    );
  }

  Future<void> _deleteReminder(ReminderItem item) async {
    final success = await _apiService.deleteReminder(item.id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${item.title} કાઢી નાખ્યું',
            style: AppTypography.body14.copyWith(color: AppColors.parchmentIvory),
          ),
          backgroundColor: AppColors.deepMaroon,
          action: SnackBarAction(
            label: 'પાછું લાવો (Undo)',
            textColor: AppColors.marigoldSaffron,
            onPressed: () async {
              await _apiService.createReminder(item);
              _loadReminders();
            },
          ),
        ),
      );
      _loadReminders();
    }
  }

  bool get _isEmpty => _upcoming.isEmpty && _thisMonth.isEmpty && _later.isEmpty;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'મારા રીમાઇન્ડર્સ (My Reminders)',
          style: AppTypography.display18.copyWith(
            color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh_rounded,
              color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
            ),
            tooltip: 'રિફ્રેશ',
            onPressed: _loadReminders,
          ),
          const SizedBox(width: 8),
        ],
        bottom: _isLoading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.antiqueGold,
                  backgroundColor: Colors.transparent,
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: _isLoading && _isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.antiqueGold),
              )
            : _isEmpty
                ? _buildEmptyState(isDark)
                : RefreshIndicator(
                    onRefresh: _loadReminders,
                    color: AppColors.deepMaroon,
                    backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      children: [
                        if (_upcoming.isNotEmpty) ...[
                          _buildSectionHeader('આગામી 7 દિવસમાં (Upcoming)', isDark),
                          const SizedBox(height: 8),
                          ..._upcoming.map((item) => _buildReminderCard(item, isDark)),
                          const SizedBox(height: 16),
                        ],
                        if (_thisMonth.isNotEmpty) ...[
                          _buildSectionHeader('આ મહિને (This Month)', isDark),
                          const SizedBox(height: 8),
                          ..._thisMonth.map((item) => _buildReminderCard(item, isDark)),
                          const SizedBox(height: 16),
                        ],
                        if (_later.isNotEmpty) ...[
                          _buildSectionHeader('પછીના દિવસોમાં (Later)', isDark),
                          const SizedBox(height: 8),
                          ..._later.map((item) => _buildReminderCard(item, isDark)),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 60), // FAB padding
                      ],
                    ),
                  ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.sunriseGradientH,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.sunriseOrange.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _openAddSheet,
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            '+ રીમાઇન્ડર (Add Reminder)',
            style: AppTypography.body14.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.marigoldSaffron,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTypography.body14.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard(ReminderItem item, bool isDark) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16.0),
        decoration: BoxDecoration(
          color: AppColors.deepMaroon,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.parchmentIvory,
        ),
      ),
      onDismissed: (_) => _deleteReminder(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkElevated : AppColors.softPeach,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Title + Recurrence Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: AppTypography.display18.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: item.badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: item.badgeColor, width: 1),
                  ),
                  child: Text(
                    item.recurrenceBadgeLabel,
                    style: AppTypography.body12.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.parchmentIvory : item.badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Row 2: Date & Time Info
            Row(
              children: [
                Icon(
                  Icons.event_outlined,
                  size: 14,
                  color: AppColors.antiqueGold,
                ),
                const SizedBox(width: 4),
                Text(
                  item.nextOccurrenceLabel ?? item.solarDate ?? 'નિયત સમય',
                  style: AppTypography.body12.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.parchmentIvory.withValues(alpha: 0.9)
                        : AppColors.charcoalInk.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(width: 14),
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: AppColors.antiqueGold,
                ),
                const SizedBox(width: 4),
                Text(
                  item.timeStr,
                  style: AppTypography.body12.copyWith(
                    color: isDark
                        ? AppColors.parchmentIvory.withValues(alpha: 0.75)
                        : AppColors.charcoalInk.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 56,
              color: AppColors.antiqueGold.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'કોઈ રીમાઇન્ડર નથી (No Reminders Yet)',
              textAlign: TextAlign.center,
              style: AppTypography.display18.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'જન્મદિવસ, વર્ષગાંઠ અથવા શ્રાદ્ધ/તિથિ આધારિત સૂચના મેળવવા નવું રીમાઇન્ડર ઉમેરો.',
              textAlign: TextAlign.center,
              style: AppTypography.body14.copyWith(
                color: isDark
                    ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                    : AppColors.charcoalInk.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _openAddSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepMaroon,
                foregroundColor: AppColors.parchmentIvory,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                '+ રીમાઇન્ડર ઉમેરો (Add Reminder)',
                style: AppTypography.body14.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

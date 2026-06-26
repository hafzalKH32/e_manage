import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

/// Wizard Step 3 — role, allocation %, dates, remote toggle.
class WizardConfigureStep extends StatelessWidget {
  final TextEditingController roleCtrl;
  final double percentage;
  final bool isRemote;
  final DateTime startDate;
  final DateTime endDate;
  final Function(double) onPercentage;
  final Function(bool) onRemote;
  final Function(DateTime) onStart;
  final Function(DateTime) onEnd;

  const WizardConfigureStep({
    super.key,
    required this.roleCtrl,
    required this.percentage,
    required this.isRemote,
    required this.startDate,
    required this.endDate,
    required this.onPercentage,
    required this.onRemote,
    required this.onStart,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Role input
          _label('Role / Position'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_outlined,
                    color: AppColors.textMuted, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: roleCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: GoogleFonts.outfit(
                        color: AppColors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'e.g. Lead Developer',
                      hintStyle: GoogleFonts.outfit(
                          color: AppColors.textMuted, fontSize: 14),
                      isDense: true,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                      filled: false,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _label('Allocation Percentage'),
          const SizedBox(height: 16),
          WizardPercentageSelector(
            value: percentage,
            onChanged: onPercentage,
          ),

          const SizedBox(height: 24),

          _label('Project Duration'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: WizardDateTile(
                  label: 'Start',
                  date: startDate,
                  onPick: onStart,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: WizardDateTile(
                  label: 'End',
                  date: endDate,
                  onPick: onEnd,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Remote toggle
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.wifi_tethering_rounded,
                    color: AppColors.textSecondary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Remote Work',
                          style: GoogleFonts.outfit(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                      Text('Work from home / anywhere',
                          style: GoogleFonts.outfit(
                              color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: isRemote,
                  onChanged: onRemote,
                  activeTrackColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: GoogleFonts.outfit(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─── Percentage selector ──────────────────────────────────────────────────────

/// Visual percentage picker: big circle display + quick-select tiles + slider.
class WizardPercentageSelector extends StatelessWidget {
  final double value;
  final Function(double) onChanged;

  const WizardPercentageSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const options = [10.0, 25.0, 50.0, 75.0, 100.0];

    return Column(
      children: [
        Center(
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${value.toInt()}',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
                Text(
                  '%',
                  style: GoogleFonts.outfit(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: options.map((opt) {
            final isSelected = value == opt;
            return GestureDetector(
              onTap: () => onChanged(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.primary : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  '${opt.toInt()}%',
                  style: GoogleFonts.outfit(
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.bgSurface,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withAlpha(20),
            trackHeight: 3,
            thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value,
            min: 10,
            max: 100,
            divisions: 9,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// ─── Date tile ────────────────────────────────────────────────────────────────

/// Tappable date tile that opens a [showDatePicker] dialog.
class WizardDateTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final Function(DateTime) onPick;

  const WizardDateTile({
    super.key,
    required this.label,
    required this.date,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.light(
                  primary: AppColors.primary,
                  surface: AppColors.bgWhite),
            ),
            child: child!,
          ),
        );
        if (picked != null) onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: GoogleFonts.outfit(
                    color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    color: AppColors.textSecondary, size: 14),
                const SizedBox(width: 6),
                Text(
                  DateFormat('MMM d, yy').format(date),
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

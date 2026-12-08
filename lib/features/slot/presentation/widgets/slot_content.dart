import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:noq/core/common/app_alert_dialog.dart';
import 'package:noq/core/common/app_button.dart';
import 'package:noq/core/common/app_snackbar.dart';
import 'package:noq/core/utils/app_colors.dart';
import 'package:noq/core/utils/date_time_utils.dart';
import 'package:noq/features/slot/bloc/slot_bloc.dart';
import 'package:noq/features/slot/bloc/slot_event.dart';
import 'package:noq/features/slot/bloc/slot_state.dart';
import 'package:noq/features/slot/data/slot_math.dart';
import 'package:noq/features/slot/data/slot_model.dart';

/// The loaded slot picker: dates, times, staff and the checkout footer.
class SlotContent extends StatelessWidget {
  final SlotLoaded state;
  final bool isReschedule;

  const SlotContent({
    super.key,
    required this.state,
    required this.isReschedule,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select your date', style: textTheme.titleMedium),
            SizedBox(height: 1.5.h),
            _DateStrip(state: state),
            SizedBox(height: 3.h),
            Text('Select Availability Time', style: textTheme.titleMedium),
            if (state.requiredSlots > 1) ...[
              SizedBox(height: 0.5.h),
              Text(
                'This visit needs ${state.requiredSlots} back-to-back slots',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: 1.5.h),
            _TimeSection(state: state),
            if (state.model.staffMembers.isNotEmpty) ...[
              SizedBox(height: 3.h),
              Text('Select your staff', style: textTheme.titleMedium),
              SizedBox(height: 1.5.h),
              _StaffStrip(state: state),
            ],
            if (_SlotNotes.hasNotes(state)) ...[
              SizedBox(height: 3.h),
              _SlotNotes(state: state),
            ],
            SizedBox(height: 3.h),
            Divider(height: 1, color: AppColors.borderLight),
            SizedBox(height: 2.h),
            _SlotFooter(state: state, isReschedule: isReschedule),
            SizedBox(height: 5.h),
          ],
        ),
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  final SlotLoaded state;

  const _DateStrip({required this.state});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dates = state.model.window.dates;

    return SizedBox(
      height: 10.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = date.date == state.selectedDate;

          final Color background;
          final Color borderColor;
          final Color labelColor;
          if (isSelected) {
            background = AppColors.primary;
            borderColor = AppColors.primary;
            labelColor = AppColors.background;
          } else if (date.isClosed) {
            background = AppColors.borderLight.withValues(alpha: 0.3);
            borderColor = AppColors.borderLight;
            labelColor = AppColors.textSecondary;
          } else {
            background = AppColors.background;
            borderColor = AppColors.borderLight;
            labelColor = AppColors.textSecondary;
          }

          return Padding(
            padding: EdgeInsets.only(right: 1.5.w),
            child: GestureDetector(
              onTap: () => context.read<SlotBloc>().add(SlotDateSelected(date)),
              child: Container(
                width: 12.w,
                decoration: BoxDecoration(
                  color: background,
                  border: Border.all(color: borderColor),
                  borderRadius: BorderRadius.circular(20.sp),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 5),
                    Text(
                      date.weekday,
                      style: textTheme.bodySmall!.copyWith(color: labelColor),
                    ),
                    SizedBox(height: 1.h),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? AppColors.background
                            : AppColors.borderLight.withValues(alpha: 0.5),
                      ),
                      child: Text(date.dayNumber, style: textTheme.bodySmall!),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TimeSection extends StatelessWidget {
  final SlotLoaded state;

  const _TimeSection({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.isDayClosed) {
      return const _TimeMessage(message: 'Business is closed on this day');
    }

    if (state.isTimesLoading) {
      return SizedBox(
        height: 20.h,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (state.timesError != null) {
      return _TimeMessage(
        message: state.timesError!,
        onRetry: () {
          final date = state.model.window.dates.firstWhere(
            (d) => d.date == state.selectedDate,
            orElse: () => SlotDate(
              date: state.selectedDate,
              weekday: '',
              isToday: false,
              isClosed: false,
            ),
          );
          context.read<SlotBloc>().add(SlotDateSelected(date));
        },
      );
    }

    if (state.model.times.isEmpty) {
      return const _TimeMessage(message: 'No slots available for this day');
    }

    return _TimeGrid(state: state);
  }
}

class _TimeMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _TimeMessage({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 10.h,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _TimeGrid extends StatelessWidget {
  final SlotLoaded state;

  const _TimeGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final times = state.model.times;
    final requiredSlots = state.requiredSlots;
    final blockMinutes = state.blockMinutes;
    final selectedIndexes = state.selectedIndexes;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.5,
        crossAxisSpacing: 2.w,
        mainAxisSpacing: 1.5.h,
      ),
      itemCount: times.length,
      itemBuilder: (context, index) {
        final slot = times[index];
        final isSelected = selectedIndexes.contains(index);
        // Chips are painted by their own availability only. Whether a full
        // run fits from here is checked on tap, so an open chip never looks
        // blocked just because the visit can't *start* on it.
        final isTappable = slot.isAvailable || isSelected;

        final Color background;
        final Color borderColor;
        final Color labelColor;
        if (isSelected) {
          background = AppColors.primary;
          borderColor = AppColors.primary;
          labelColor = AppColors.background;
        } else if (!isTappable) {
          // `full` / `past` chips.
          background = AppColors.borderLight;
          borderColor = AppColors.borderLight;
          labelColor = AppColors.textSecondary;
        } else {
          background = AppColors.background;
          borderColor = AppColors.borderLight;
          labelColor = AppColors.primary;
        }

        void onTap() {
          final bloc = context.read<SlotBloc>();
          if (isSelected) {
            bloc.add(const SlotSelectionCleared());
            return;
          }
          if (!canStartRunAt(times, index, requiredSlots, blockMinutes)) {
            final minutes = state.model.summary.totalDurationMinutes;
            AppSnackbar.warning(
              context,
              'This visit needs $minutes min ($requiredSlots back-to-back '
              'slots). ${DateTimeUtils.formatSlotTime(slot.start)} doesn\'t '
              'have enough free time after it - please pick another start time.',
            );
            return;
          }
          bloc.add(SlotRunSelected(slot.start));
        }

        return GestureDetector(
          onTap: isTappable ? onTap : null,
          child: Container(
            decoration: BoxDecoration(
              color: background,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(12.sp),
            ),
            child: Center(
              child: Text(
                DateTimeUtils.formatSlotTime(slot.start),
                style: textTheme.bodySmall!.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StaffStrip extends StatelessWidget {
  final SlotLoaded state;

  const _StaffStrip({required this.state});

  @override
  Widget build(BuildContext context) {
    final members = state.model.staffMembers;

    return SizedBox(
      height: 14.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        // Index 0 is the synthetic "Anyone" option; the API only returns
        // the concrete members.
        itemCount: members.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _StaffCard(
              name: 'Anyone',
              photoUrl: '',
              isSelected: state.selectedStaffId == null,
              onTap: () =>
                  context.read<SlotBloc>().add(const SlotStaffSelected(null)),
            );
          }

          final member = members[index - 1];
          return _StaffCard(
            name: member.name,
            photoUrl: member.photoUrl,
            isSelected: state.selectedStaffId == member.id,
            onTap: () =>
                context.read<SlotBloc>().add(SlotStaffSelected(member.id)),
          );
        },
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  final String name;
  final String photoUrl;
  final bool isSelected;
  final VoidCallback onTap;

  const _StaffCard({
    required this.name,
    required this.photoUrl,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(right: 2.w),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28.w,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            border: isSelected ? Border.all(color: AppColors.primary) : null,
            borderRadius: BorderRadius.circular(14.sp),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (photoUrl.isEmpty)
                _StaffPlaceholder()
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: Image.network(
                    photoUrl,
                    width: 15.w,
                    height: 15.w,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _StaffPlaceholder(),
                  ),
                ),
              SizedBox(height: 1.h),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaffPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 15.w,
      height: 15.w,
      child: Icon(
        Icons.person_outline_rounded,
        size: 24.sp,
        color: AppColors.textSecondary,
      ),
    );
  }
}

/// Fine print the customer should read before booking: staff choice is only a
/// preference, and every slot carries the shop's buffer time.
class _SlotNotes extends StatelessWidget {
  final SlotLoaded state;

  const _SlotNotes({required this.state});

  static bool _showStaffNote(SlotLoaded state) =>
      state.model.staffMembers.isNotEmpty;

  static int _bufferMinutes(SlotLoaded state) =>
      state.model.business.operations.bufferMinutes;

  static bool hasNotes(SlotLoaded state) =>
      _showStaffNote(state) || _bufferMinutes(state) > 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final buffer = _bufferMinutes(state);

    final notes = [
      if (_showStaffNote(state))
        'Staff selection is a request, not a guarantee. If your chosen staff '
            'member is available at your booked time, they will serve you; '
            'otherwise another available staff member will.',
      if (buffer > 0)
        'Each time slot includes a $buffer min buffer for preparation and '
            'clean-up between appointments.',
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 2.w),
              Text(
                'Please note',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          for (final note in notes) ...[
            SizedBox(height: 1.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•  ',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Expanded(
                  child: Text(
                    note,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SlotFooter extends StatelessWidget {
  final SlotLoaded state;
  final bool isReschedule;

  const _SlotFooter({required this.state, required this.isReschedule});

  /// Reschedule asks first: unlike checkout there is no payment step after
  /// this, so the tap itself moves the booking.
  Future<void> _confirmReschedule(BuildContext context) async {
    final confirmed = await AppAlertDialog.show(
      context,
      icon: Icons.event_repeat_outlined,
      title: 'Reschedule Booking?',
      message:
          'Move your booking to '
          '${DateTimeUtils.formatBookingDateTime(state.selectedStarts.first)}?',
      primaryLabel: 'Reschedule',
      secondaryLabel: 'Keep Current Time',
    );
    if (!confirmed || !context.mounted) return;
    context.read<SlotBloc>().add(const SlotBookingSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final summary = state.model.summary;
    final symbol = summary.currencyCode == 'INR'
        ? '₹'
        : '${summary.currencyCode} ';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$symbol${summary.totalPayable}',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 0.4.h),
            Text(
              '${summary.servicesCount} Services - ${summary.totalDurationMinutes} Min',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(
          width: 50.w,
          height: 5.h,
          child: AppButton(
            label: isReschedule ? 'Confirm New Slot' : 'Proceed to Checkout',
            // isLoading also nulls onPressed, so a second tap cannot book twice
            // while the create call is in flight.
            isLoading: state.isSubmitting,
            onPressed: state.selectedStarts.length == state.requiredSlots
                ? isReschedule
                      ? () => _confirmReschedule(context)
                      : () => context.read<SlotBloc>().add(
                          const SlotBookingSubmitted(),
                        )
                : null,
            style: ElevatedButton.styleFrom(
              textStyle: textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

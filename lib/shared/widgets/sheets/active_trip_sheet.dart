// lib/shared/widgets/sheets/active_trip_sheet.dart

import 'package:flutter/material.dart';
import '../../../core/design/tokens/app_colors.dart';
import '../../../core/design/tokens/app_tokens.dart';
import '../../services/haptic_service.dart';

enum TripStatus { driverEnRoute, arrived, inProgress, completed, cancelled }

extension TripStatusX on String {
  TripStatus get asTripStatus {
    switch (this) {
      case 'arrived':
        return TripStatus.arrived;
      case 'inProgress':
        return TripStatus.inProgress;
      case 'completed':
        return TripStatus.completed;
      case 'cancelled':
        return TripStatus.cancelled;
      default:
        return TripStatus.driverEnRoute;
    }
  }
}

class ActiveTripSheet extends StatefulWidget {
  final String driverName;
  final String? driverPhoto;
  final String vehicleModel;
  final String vehiclePlate;
  final double driverRating;
  final String destinationName;
  final double offeredPrice;
  final String status;
  final VoidCallback? onMarkArrived;
  final VoidCallback? onStartTrip;
  final VoidCallback? onCompleteTrip;
  final VoidCallback? onCancel;
  final VoidCallback? onCallDriver;

  const ActiveTripSheet({
    super.key,
    required this.driverName,
    this.driverPhoto,
    required this.vehicleModel,
    required this.vehiclePlate,
    required this.driverRating,
    required this.destinationName,
    required this.offeredPrice,
    required this.status,
    this.onMarkArrived,
    this.onStartTrip,
    this.onCompleteTrip,
    this.onCancel,
    this.onCallDriver,
  });

  @override
  State<ActiveTripSheet> createState() => _ActiveTripSheetState();
}

class _ActiveTripSheetState extends State<ActiveTripSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final ts = widget.status.asTripStatus;
    final statusInfo = _statusInfo(ts);

    return Container(
      decoration: BoxDecoration(
        color: dc.bgSecondary,
        borderRadius: AppRadius.topX2l,
        border: Border(
          top: BorderSide(color: dc.border, width: 1),
          left: BorderSide(color: dc.border, width: 1),
          right: BorderSide(color: dc.border, width: 1),
        ),
        boxShadow: AppShadow.strong(dc.bgPrimary),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: dc.border,
                  borderRadius: AppRadius.full_,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.base, 0, AppSpacing.base, AppSpacing.x2l),
            child: Column(
              children: [
                // Status banner
                _StatusBanner(
                    info: statusInfo, pulse: _pulse, ts: ts),
                const SizedBox(height: AppSpacing.base),

                // Driver row
                _DriverRow(widget: widget, dc: dc),
                const SizedBox(height: AppSpacing.base),

                // Trip details
                _TripDetails(
                    widget: widget, dc: dc, statusInfo: statusInfo),
                const SizedBox(height: AppSpacing.base),

                // Action button
                _ActionButton(
                  ts: ts,
                  onMarkArrived: widget.onMarkArrived,
                  onStartTrip: widget.onStartTrip,
                  onCompleteTrip: widget.onCompleteTrip,
                  offeredPrice: widget.offeredPrice,
                ),

                if (ts == TripStatus.driverEnRoute ||
                    ts == TripStatus.arrived) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _CancelButton(onCancel: widget.onCancel),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  _TripStatusInfo _statusInfo(TripStatus ts) {
    switch (ts) {
      case TripStatus.driverEnRoute:
        return const _TripStatusInfo(
          icon: Icons.directions_car_rounded,
          label: 'Driver is on the way',
          color: AppColors.modeRide,
        );
      case TripStatus.arrived:
        return const _TripStatusInfo(
          icon: Icons.location_on_rounded,
          label: 'Driver arrived at pickup',
          color: AppColors.warning,
        );
      case TripStatus.inProgress:
        return const _TripStatusInfo(
          icon: Icons.play_circle_rounded,
          label: 'Trip in progress',
          color: AppColors.success,
        );
      case TripStatus.completed:
        return const _TripStatusInfo(
          icon: Icons.check_circle_rounded,
          label: 'Trip completed',
          color: AppColors.success,
        );
      case TripStatus.cancelled:
        return const _TripStatusInfo(
          icon: Icons.cancel_rounded,
          label: 'Trip cancelled',
          color: AppColors.error,
        );
    }
  }
}

class _StatusBanner extends StatelessWidget {
  final _TripStatusInfo info;
  final Animation<double> pulse;
  final TripStatus ts;
  const _StatusBanner(
      {required this.info, required this.pulse, required this.ts});

  @override
  Widget build(BuildContext context) {
    final isActive = ts == TripStatus.driverEnRoute ||
        ts == TripStatus.arrived ||
        ts == TripStatus.inProgress;

    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base, vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: info.color
                .withOpacity(isActive ? 0.08 + pulse.value * 0.04 : 0.08),
            borderRadius: AppRadius.md_,
            border: Border.all(
              color: info.color.withOpacity(
                  isActive ? 0.25 + pulse.value * 0.15 : 0.25),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(info.icon, color: info.color, size: 16),
              const SizedBox(width: AppSpacing.sm),
              Text(info.label,
                  style: AppText.labelLg.copyWith(color: info.color)),
            ],
          ),
        );
      },
    );
  }
}

class _DriverRow extends StatelessWidget {
  final ActiveTripSheet widget;
  final DriftColors dc;
  const _DriverRow({required this.widget, required this.dc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dc.surface2,
            border: Border.all(
                color: AppColors.success.withOpacity(0.5), width: 2),
            boxShadow: AppShadow.glow(AppColors.success),
          ),
          child: ClipOval(
            child: widget.driverPhoto != null
                ? Image.network(widget.driverPhoto!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _DriverInitial(name: widget.driverName))
                : _DriverInitial(name: widget.driverName),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.driverName,
                  style: AppText.headingSm.copyWith(color: dc.textPrimary)),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.warning, size: 13),
                  const SizedBox(width: 3),
                  Text(
                    '${widget.driverRating.toStringAsFixed(1)} • ${widget.vehicleModel} • ${widget.vehiclePlate}',
                    style: AppText.bodySm.copyWith(color: dc.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Call button
        GestureDetector(
          onTap: () {
            HapticService.light();
            widget.onCallDriver?.call();
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.success.withOpacity(0.3)),
            ),
            child: const Icon(Icons.call_rounded,
                color: AppColors.success, size: 20),
          ),
        ),
      ],
    );
  }
}

class _DriverInitial extends StatelessWidget {
  final String name;
  const _DriverInitial({required this.name});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppText.headingMd.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _TripDetails extends StatelessWidget {
  final ActiveTripSheet widget;
  final DriftColors dc;
  final _TripStatusInfo statusInfo;
  const _TripDetails(
      {required this.widget, required this.dc, required this.statusInfo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: dc.surface1.withOpacity(0.04),
        borderRadius: AppRadius.md_,
        border: Border.all(color: dc.borderSoft),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_rounded,
              color: statusInfo.color, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              widget.destinationName,
              style: AppText.bodyMd.copyWith(
                  color: dc.textSecondary, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            'EGP ${widget.offeredPrice.toStringAsFixed(0)}',
            style: AppText.headingSm.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final TripStatus ts;
  final VoidCallback? onMarkArrived;
  final VoidCallback? onStartTrip;
  final VoidCallback? onCompleteTrip;
  final double offeredPrice;

  const _ActionButton({
    required this.ts,
    this.onMarkArrived,
    this.onStartTrip,
    this.onCompleteTrip,
    required this.offeredPrice,
  });

  @override
  Widget build(BuildContext context) {
    switch (ts) {
      case TripStatus.driverEnRoute:
        return _PrimaryAction(
          label: "I've Arrived",
          icon: Icons.location_on_rounded,
          color: AppColors.warning,
          onTap: onMarkArrived,
        );
      case TripStatus.arrived:
        return _PrimaryAction(
          label: 'Start Trip',
          icon: Icons.play_arrow_rounded,
          color: AppColors.success,
          onTap: onStartTrip,
        );
      case TripStatus.inProgress:
        return _PrimaryAction(
          label: 'Complete Trip  +EGP ${offeredPrice.toStringAsFixed(0)}',
          icon: Icons.flag_rounded,
          color: AppColors.primary,
          onTap: onCompleteTrip,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _PrimaryAction extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _PrimaryAction({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  State<_PrimaryAction> createState() => _PrimaryActionState();
}

class _PrimaryActionState extends State<_PrimaryAction>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppDuration.instant);
    _scale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      onTap: () {
        _ctrl.reverse();
        HapticService.success();
        widget.onTap?.call();
      },
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              widget.color,
              widget.color.withOpacity(0.8)
            ]),
            borderRadius: AppRadius.lg_,
            boxShadow: AppShadow.glow(widget.color),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: AppColors.white, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(widget.label,
                  style: AppText.labelLg.copyWith(
                    color: AppColors.white,
                    fontSize: 15,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  final VoidCallback? onCancel;
  const _CancelButton({this.onCancel});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticService.warning();
        onCancel?.call();
      },
      child: Container(
        width: double.infinity,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: AppRadius.lg_,
          border:
              Border.all(color: AppColors.error.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.close_rounded,
                color: AppColors.error, size: 16),
            const SizedBox(width: AppSpacing.xs),
            Text('Cancel Trip',
                style: AppText.labelLg.copyWith(color: AppColors.error)),
          ],
        ),
      ),
    );
  }
}

class _TripStatusInfo {
  final IconData icon;
  final String label;
  final Color color;
  const _TripStatusInfo(
      {required this.icon, required this.label, required this.color});
}

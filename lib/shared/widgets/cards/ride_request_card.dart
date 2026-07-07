// lib/shared/widgets/cards/ride_request_card.dart

import 'package:flutter/material.dart';
import '../../../core/design/tokens/app_colors.dart';
import '../../../core/design/tokens/app_tokens.dart';
import '../../../core/utils/extensions.dart';
import '../../services/haptic_service.dart';

const Map<String, _ModeStyle> _modeStyles = {
  'ride': _ModeStyle(
    icon: Icons.directions_car_rounded,
    label: 'Ride',
    color: AppColors.modeRide,
  ),
  'cityToCity': _ModeStyle(
    icon: Icons.route_rounded,
    label: 'City to City',
    color: AppColors.modeCity,
  ),
  'delivery': _ModeStyle(
    icon: Icons.delivery_dining_rounded,
    label: 'Delivery',
    color: AppColors.modeDelivery,
  ),
  'takeMeOut': _ModeStyle(
    icon: Icons.explore_rounded,
    label: 'Take Me Out',
    color: AppColors.modeTakeMeOut,
  ),
};

class RideRequestCard extends StatefulWidget {
  final String requestId;
  final String userName;
  final String? userPhoto;
  final String destinationName;
  final double distanceKm;
  final double durationMin;
  final double offeredPrice;
  final String tripMode;
  final DateTime createdAt;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final bool isAccepting;

  const RideRequestCard({
    super.key,
    required this.requestId,
    required this.userName,
    this.userPhoto,
    required this.destinationName,
    required this.distanceKm,
    required this.durationMin,
    required this.offeredPrice,
    required this.tripMode,
    required this.createdAt,
    required this.onAccept,
    required this.onDecline,
    this.isAccepting = false,
  });

  @override
  State<RideRequestCard> createState() => _RideRequestCardState();
}

class _RideRequestCardState extends State<RideRequestCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _enterAnim;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _enterAnim = CurvedAnimation(
        parent: _enterCtrl, curve: AppCurve.enter);
    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final mode = _modeStyles[widget.tripMode] ?? _modeStyles['ride']!;

    return FadeTransition(
      opacity: _enterAnim,
      child: SlideTransition(
        position:
            Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
                .animate(_enterAnim),
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: dc.surface1.withOpacity(0.06),
            borderRadius: AppRadius.xl_,
            border: Border.all(color: dc.border, width: 1),
            boxShadow: AppShadow.medium(dc.bgPrimary),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.xl_,
            child: Column(
              children: [
                // Mode accent strip
                Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [mode.color, mode.color.withOpacity(0.3)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  child: Column(
                    children: [
                      _Header(
                          widget: widget, mode: mode, dc: dc),
                      const SizedBox(height: AppSpacing.base),
                      _RouteBox(widget: widget, dc: dc),
                      const SizedBox(height: AppSpacing.md),
                      _StatsRow(widget: widget, mode: mode, dc: dc),
                      const SizedBox(height: AppSpacing.base),
                      _ActionRow(
                        isAccepting: widget.isAccepting,
                        onDecline: () {
                          HapticService.light();
                          widget.onDecline();
                        },
                        onAccept: () {
                          HapticService.success();
                          widget.onAccept();
                        },
                        mode: mode,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final RideRequestCard widget;
  final _ModeStyle mode;
  final DriftColors dc;

  const _Header(
      {required this.widget, required this.mode, required this.dc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Avatar(photoUrl: widget.userPhoto, name: widget.userName),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.userName, style: AppText.headingSm.copyWith(color: dc.textPrimary)),
              const SizedBox(height: 2),
              Text(
                widget.createdAt.timeAgo,
                style: AppText.bodySm.copyWith(color: dc.textMuted),
              ),
            ],
          ),
        ),
        // Mode badge
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
          decoration: BoxDecoration(
            color: mode.color.withOpacity(0.12),
            borderRadius: AppRadius.sm_,
            border: Border.all(color: mode.color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(mode.icon, color: mode.color, size: 12),
              const SizedBox(width: 4),
              Text(mode.label,
                  style: AppText.labelSm.copyWith(color: mode.color)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? photoUrl;
  final String name;

  const _Avatar({this.photoUrl, required this.name});

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dc.surface2,
        border: Border.all(color: dc.border),
      ),
      child: ClipOval(
        child: photoUrl != null
            ? Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _Initials(name: name, dc: dc),
              )
            : _Initials(name: name, dc: dc),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  final String name;
  final DriftColors dc;
  const _Initials({required this.name, required this.dc});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppText.headingSm.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _RouteBox extends StatelessWidget {
  final RideRequestCard widget;
  final DriftColors dc;
  const _RouteBox({required this.widget, required this.dc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: dc.surface2.withOpacity(0.4),
        borderRadius: AppRadius.md_,
        border: Border.all(color: dc.borderSoft),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.info,
                ),
              ),
              Container(
                width: 1.5,
                height: 22,
                color: dc.border,
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.error,
                  border: Border.all(color: dc.bgPrimary, width: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pickup location',
                    style: AppText.labelSm.copyWith(color: dc.textMuted)),
                Text(
                  '${widget.requestId.substring(0, 6).toUpperCase()} • Nearby',
                  style: AppText.bodyMd.copyWith(color: dc.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Drop off',
                    style: AppText.labelSm.copyWith(color: dc.textMuted)),
                Text(
                  widget.destinationName,
                  style: AppText.bodyMd.copyWith(
                      color: dc.textPrimary, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final RideRequestCard widget;
  final _ModeStyle mode;
  final DriftColors dc;
  const _StatsRow(
      {required this.widget, required this.mode, required this.dc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(
          icon: Icons.straighten_rounded,
          label: '${widget.distanceKm.toStringAsFixed(1)} km',
          dc: dc,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatChip(
          icon: Icons.schedule_rounded,
          label: '${widget.durationMin.toStringAsFixed(0)} min',
          dc: dc,
        ),
        const Spacer(),
        Text(
          'EGP ${widget.offeredPrice.toStringAsFixed(0)}',
          style: AppText.displaySm.copyWith(color: mode.color),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final DriftColors dc;
  const _StatChip(
      {required this.icon, required this.label, required this.dc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: 5),
      decoration: BoxDecoration(
        color: dc.surface2.withOpacity(0.5),
        borderRadius: AppRadius.sm_,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: dc.textMuted),
          const SizedBox(width: 4),
          Text(label,
              style: AppText.labelMd.copyWith(color: dc.textSecondary)),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final bool isAccepting;
  final VoidCallback onDecline;
  final VoidCallback onAccept;
  final _ModeStyle mode;
  const _ActionRow(
      {required this.isAccepting,
      required this.onDecline,
      required this.onAccept,
      required this.mode});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TapButton(
            onTap: isAccepting ? null : onDecline,
            color: AppColors.error,
            icon: Icons.close_rounded,
            label: 'Decline',
            isFilled: false,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 2,
          child: _TapButton(
            onTap: isAccepting ? null : onAccept,
            color: AppColors.success,
            icon: isAccepting ? null : Icons.check_rounded,
            label: isAccepting ? 'Accepting...' : 'Accept',
            isFilled: true,
            isLoading: isAccepting,
          ),
        ),
      ],
    );
  }
}

class _TapButton extends StatefulWidget {
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final String label;
  final bool isFilled;
  final bool isLoading;
  const _TapButton({
    required this.onTap,
    required this.color,
    this.icon,
    required this.label,
    required this.isFilled,
    this.isLoading = false,
  });

  @override
  State<_TapButton> createState() => _TapButtonState();
}

class _TapButtonState extends State<_TapButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppDuration.instant);
    _scale = Tween<double>(begin: 1.0, end: 0.95)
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
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            gradient: widget.isFilled
                ? LinearGradient(
                    colors: [
                      widget.color,
                      widget.color.withOpacity(0.8),
                    ],
                  )
                : null,
            color: widget.isFilled ? null : widget.color.withOpacity(0.10),
            borderRadius: AppRadius.md_,
            border: Border.all(
              color: widget.isFilled
                  ? Colors.transparent
                  : widget.color.withOpacity(0.35),
            ),
            boxShadow:
                widget.isFilled ? AppShadow.glow(widget.color) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.isFilled ? AppColors.white : widget.color,
                  ),
                )
              else ...[
                if (widget.icon != null)
                  Icon(
                    widget.icon,
                    size: 16,
                    color: widget.isFilled ? AppColors.white : widget.color,
                  ),
                if (widget.icon != null) const SizedBox(width: 6),
                Text(
                  widget.label,
                  style: AppText.labelLg.copyWith(
                    color: widget.isFilled ? AppColors.white : widget.color,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeStyle {
  final IconData icon;
  final String label;
  final Color color;
  const _ModeStyle(
      {required this.icon, required this.label, required this.color});
}

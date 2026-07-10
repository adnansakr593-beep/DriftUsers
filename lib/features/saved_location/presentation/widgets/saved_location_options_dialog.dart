import 'package:drift_app/features/saved_location/domain/entities/saved_location.dart';
import 'package:drift_app/features/saved_location/presentation/cubits/saved_locations_cubit.dart';
import 'package:drift_app/features/saved_location/presentation/pages/add_location_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../features/map/presentation/widgets/mini_card.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_container.dart';

String get _currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

void showSavedLocationOptionsDialog(
  BuildContext context,
  SavedLocation loc,
  SavedLocationsCubit cubit,
) {
  final colors = Theme.of(context).colorScheme;
  showDialog(
    context: context,
    builder: (dialogContext) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 280, horizontal: 25),
      child: GlassContainer(
        border: Border.all(color: colors.onSurface.withOpacity(0.3), width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 55.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(MiniCard.iconForLabel(loc.name),
                      color: colors.onSurface, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      loc.name,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              loc.address.isNotEmpty ? loc.address : 'No address info',
              style: TextStyle(
                  fontFamily: AppConfig.fontFamily, color: colors.onSurface),
            ),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Edit',
                    onTap: () {
                      Navigator.pop(context);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: AddLocationPage(
                            userId: _currentUserId,
                            editLocation: loc,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    text: 'Delete',
                    icon: const Icon(Icons.delete_rounded,
                        color: Colors.redAccent),
                    onTap: () async {
                      Navigator.pop(context);
                      await _confirmDelete(context, loc, cubit, colors);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _confirmDelete(
  BuildContext context,
  SavedLocation loc,
  SavedLocationsCubit cubit,
  ColorScheme colors,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 250, horizontal: 25),
      child: GlassContainer(
        border: Border.all(color: colors.onSurface.withOpacity(0.3), width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 35),
              child: Text(
                'Delete "${loc.name}"?',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            Text(
              'This saved place will be permanently removed.',
              style: TextStyle(
                  fontFamily: AppConfig.fontFamily, color: colors.onSurface),
            ),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Cancel',
                    onTap: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    text: 'Delete',
                    icon: const Icon(Icons.delete_rounded,
                        color: Colors.redAccent),
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  if (confirmed == true && context.mounted) {
    await cubit.delete(_currentUserId, loc.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Place deleted'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}

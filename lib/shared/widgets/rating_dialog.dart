import 'package:drift_app/core/const/const.dart';
import 'package:drift_app/shared/widgets/app_button.dart';
import 'package:drift_app/shared/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import '../services/rating_service.dart';

Future<void> showDriverRatingDialog(
  BuildContext context, {
  required String tripId,
  required String driverId,
  required String driverName,
}) async {
  double selected = 5;
  bool submitting = false;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 200, horizontal: 25),
            child: GlassContainer(
              border: Border.all(
                  color: colors.onSurface.withOpacity(0.3), width: 2),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Center(
                    child: Text(
                      'Rate $driverName',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        color: colors.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Text(
                    'How was this Driver?',
                    style: TextStyle(
                      color: colors.onSurface.withOpacity(0.6),
                      fontFamily: fontFamily,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final starValue = i + 1;
                      return IconButton(
                        onPressed: submitting
                            ? null
                            : () =>
                                setState(() => selected = starValue.toDouble()),
                        icon: Icon(
                          starValue <= selected
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFFFBE0B),
                          size: 34,
                        ),
                      );
                    }),
                  ),
                  if (submitting) ...[
                    const SizedBox(height: 12),
                    const CircularProgressIndicator(strokeWidth: 2),
                  ],
                  const SizedBox(
                    height: 2,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Skip',
                          onTap: submitting
                              ? null
                              : () => Navigator.pop(dialogContext),
                        ),
                      ),
                      const SizedBox(
                        width: 18,
                      ),
                      // Expanded(
                      //   child: AppButton(
                      //     text: 'Submit',
                      //     onTap: submitting
                      //         ? null
                      //         : () async {
                      //             setState(() => submitting = true);
                      //             try {
                      //               await RatingService.instance
                      //                   .submitDriverRating(
                      //                 tripId: tripId,
                      //                 driverId: driverId,
                      //                 rating: selected,
                      //               );
                      //             } catch (e) {
                      //               debugPrint(e.toString());

                      //               if (dialogContext.mounted) {
                      //                 ScaffoldMessenger.of(dialogContext)
                      //                     .showSnackBar(
                      //                   const SnackBar(
                      //                     content:
                      //                         Text('Failed to submit rating'),
                      //                   ),
                      //                 );
                      //               }
                      //             } finally {
                      //               if (dialogContext.mounted) {
                      //                 Navigator.pop(dialogContext);
                      //               }
                      //             }
                      //           },
                      //   ),
                      // ),

                      Expanded(
                        child: AppButton(
                          text: 'Submit',
                          onTap: submitting
                              ? null
                              : () async {
                                  setState(() => submitting = true);
                                  try {
                                    await RatingService.instance
                                        .submitDriverRating(
                                      tripId: tripId,
                                      driverId: driverId,
                                      rating: selected,
                                    );
                                    if (dialogContext.mounted) {
                                      Navigator.pop(dialogContext);
                                    }
                                  } catch (e) {
                                    debugPrint(
                                        'Driver rating submit failed: $e');
                                    if (dialogContext.mounted) {
                                      setState(() => submitting = false);
                                      ScaffoldMessenger.of(dialogContext)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Failed to submit rating. Please try again.',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

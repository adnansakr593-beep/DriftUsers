// lib/shared/widgets/skeletons/skeletons.dart

// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import '../../../core/design/tokens/app_tokens.dart';
import 'shimmer.dart';

class RideRequestCardSkeleton extends StatelessWidget {
  const RideRequestCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DriftShimmer(
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base, vertical: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppRadius.xl_,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                ShimmerBone(
                    width: 44, height: 44, borderRadius: AppRadius.full),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBone(width: 140, height: 14),
                      SizedBox(height: AppSpacing.sm),
                      ShimmerBone(width: 80, height: 10),
                    ],
                  ),
                ),
                ShimmerBone(width: 70, height: 28, borderRadius: AppRadius.sm),
              ],
            ),
            SizedBox(height: AppSpacing.base),
            ShimmerBone(width: double.infinity, height: 80, borderRadius: AppRadius.md),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                ShimmerBone(width: 72, height: 26, borderRadius: AppRadius.sm),
                SizedBox(width: AppSpacing.sm),
                ShimmerBone(width: 72, height: 26, borderRadius: AppRadius.sm),
                Spacer(),
                ShimmerBone(width: 80, height: 30, borderRadius: AppRadius.sm),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ShimmerBone(height: 46, borderRadius: AppRadius.md),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: ShimmerBone(height: 46, borderRadius: AppRadius.md),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriftShimmer(
      child: Column(
        children: [
          ShimmerBone(
              width: 100, height: 100, borderRadius: AppRadius.full),
          SizedBox(height: AppSpacing.base),
          ShimmerBone(width: 160, height: 20),
          SizedBox(height: AppSpacing.sm),
          ShimmerBone(width: 200, height: 14),
        ],
      ),
    );
  }
}

class MiniCardSkeleton extends StatelessWidget {
  const MiniCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DriftShimmer(
      child: Container(
        width: 100,
        height: 42,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppRadius.lg_,
        ),
      ),
    );
  }
}

class EarningsCardSkeleton extends StatelessWidget {
  const EarningsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DriftShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppRadius.xl_,
        ),
        child: const Row(
          children: [
            ShimmerBone(width: 44, height: 44, borderRadius: AppRadius.full),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBone(width: 120, height: 14),
                  SizedBox(height: AppSpacing.xs),
                  ShimmerBone(width: 180, height: 11),
                  SizedBox(height: AppSpacing.xs),
                  ShimmerBone(width: 90, height: 10),
                ],
              ),
            ),
            ShimmerBone(width: 60, height: 22, borderRadius: AppRadius.sm),
          ],
        ),
      ),
    );
  }
}

class SavedLocationListSkeleton extends StatelessWidget {
  final int count;
  const SavedLocationListSkeleton({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return DriftShimmer(
      child: SizedBox(
        height: 52,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: count,
          separatorBuilder: (_, __) =>
              const SizedBox(width: AppSpacing.sm),
          itemBuilder: (_, __) => const ShimmerBone(
              width: 100, height: 42, borderRadius: AppRadius.lg),
        ),
      ),
    );
  }
}

class TripHistoryCardSkeleton extends StatelessWidget {
  const TripHistoryCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DriftShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppRadius.lg_,
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ShimmerBone(width: 70, height: 18, borderRadius: AppRadius.sm),
                Spacer(),
                ShimmerBone(width: 60, height: 11),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            ShimmerBone(width: double.infinity, height: 12),
            SizedBox(height: AppSpacing.sm),
            ShimmerBone(width: 180, height: 12),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                ShimmerBone(width: 60, height: 20, borderRadius: AppRadius.sm),
                SizedBox(width: AppSpacing.sm),
                ShimmerBone(width: 60, height: 20, borderRadius: AppRadius.sm),
                Spacer(),
                ShimmerBone(width: 70, height: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TripHistoryListSkeleton extends StatelessWidget {
  final int count;
  const TripHistoryListSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: count,
      itemBuilder: (_, __) => const TripHistoryCardSkeleton(),
    );
  }
}

class DriverGlassSkeletonCard extends StatelessWidget {
  final double height;
  const DriverGlassSkeletonCard({super.key, this.height = 90});

  @override
  Widget build(BuildContext context) {
    return DriftShimmer(
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base, vertical: AppSpacing.sm),
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppRadius.xl_,
        ),
      ),
    );
  }
}
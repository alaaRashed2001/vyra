import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/design_system/theme_data/theme_extension.dart';
import 'package:vyra/core/extension/text_style_extension.dart';
import 'package:vyra/core/widgets/app_shimmer.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/presentation/cubit/user_cubit.dart';
import 'package:vyra/features/users/presentation/cubit/user_state.dart';

class UserDetailsPage extends StatelessWidget {
  const UserDetailsPage({super.key, required this.userId, this.preview});

  final int userId;
  final User? preview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundColor,
      appBar: AppBar(title: const Text('User')),
      body: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          final user = switch (state) {
            UserLoaded(:final user) => user,
            UserLoading(:final preview) => preview ?? this.preview,
            UserFailure(:final preview) => preview ?? this.preview,
            _ => preview,
          };

          if (user == null && state is UserFailure) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.failure.message),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<UserCubit>().retry(
                      userId,
                      preview: preview,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (user == null) {
            return const _UserDetailsSkeleton();
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: context.colors.iconBackgroundColor,
                child: Text(user.name.initials, style: context.font18Bold),
              ),
              const SizedBox(height: 16),
              Text(user.name.fullName, style: context.font22Bold),
              Text('@${user.username}', style: context.font16Regular),
              const SizedBox(height: 20),
              _Info('Email', user.email),
              _Info('Phone', user.phone),
              _Info(
                'Address',
                user.address.formatted.isEmpty
                    ? 'Not provided'
                    : user.address.formatted,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.font14Regular?.copyWith(
              color: context.colors.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: context.font16Bold?.copyWith(
              color: context.colors.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserDetailsSkeleton extends StatelessWidget {
  const _UserDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          AppShimmerBox(width: 72, height: 72, borderRadius: 36),
          SizedBox(height: 16),
          AppShimmerBox(height: 22, width: 180),
          SizedBox(height: 8),
          AppShimmerBox(height: 16, width: 120),
          SizedBox(height: 24),
          AppShimmerBox(height: 48),
          SizedBox(height: 12),
          AppShimmerBox(height: 48),
        ],
      ),
    );
  }
}

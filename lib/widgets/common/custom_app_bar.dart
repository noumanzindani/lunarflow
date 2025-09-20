import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/providers/app_providers.dart';

class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final bool showProfilePicture;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showProfilePicture = false,
    this.actions,
    this.centerTitle = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);

    return AppBar(
      backgroundColor: backgroundColor ?? PastelColors.cream,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      title: Text(
        title,
        style: AppTextStyles.headlineMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        if (showProfilePicture) ...[
          GestureDetector(
            onTap: () {
              // Navigate to profile screen
              Navigator.pushNamed(context, '/profile');
            },
            child: Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: AppConstants.spacingM),
              decoration: BoxDecoration(
                color: PastelColors.lavender,
                shape: BoxShape.circle,
                border: Border.all(
                  color: PastelColors.teal.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  _getInitials(userProfile?.name ?? 'U'),
                  style: AppTextStyles.titleMedium.copyWith(
                    color: PastelColors.charcoal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
        ...?actions,
      ],
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else {
      return words[0][0].toUpperCase();
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/widgets/common/custom_app_bar.dart';
import 'package:lunaflow/providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);
    final isOnboardingComplete = ref.watch(isOnboardingCompleteProvider);
    final userBMI = ref.watch(userBMIProvider);

    return Scaffold(
      backgroundColor: PastelColors.cream,
      appBar: const CustomAppBar(
        title: 'Profile',
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile header
            _buildProfileHeader(userProfile),
            const SizedBox(height: AppConstants.spacingL),
            
            // Profile completion
            if (!isOnboardingComplete) ...[
              _buildProfileCompletion(ref),
              const SizedBox(height: AppConstants.spacingL),
            ],
            
            // Health overview
            _buildHealthOverview(userProfile, userBMI),
            const SizedBox(height: AppConstants.spacingL),
            
            // Settings sections
            _buildSettingsSection(),
            const SizedBox(height: AppConstants.spacingL),
            
            // Account section
            _buildAccountSection(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(userProfile) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PastelColors.lavender.withValues(alpha: 0.1),
            PastelColors.pink.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(
          color: PastelColors.lavender.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Profile picture
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: PastelColors.teal,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 3,
              ),
            ),
            child: Center(
              child: Text(
                _getInitials(userProfile?.name ?? 'User'),
                style: AppTextStyles.headlineLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Text(
            userProfile?.name ?? 'Welcome!',
            style: AppTextStyles.headlineLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          
          if (userProfile?.age != null)
            Text(
              '${userProfile!.age} years old',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.grey[600],
              ),
            ),
          
          const SizedBox(height: AppConstants.spacingM),
          
          // Health goals
          if (userProfile?.healthGoals.isNotEmpty ?? false) ...[
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: userProfile!.healthGoals.take(3).map((goal) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingM,
                    vertical: AppConstants.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: PastelColors.teal.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  ),
                  child: Text(
                    goal,
                    style: AppTextStyles.caption.copyWith(
                      color: PastelColors.charcoal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ] else ...[
            TextButton(
              onPressed: () => _showGoalsDialog(),
              style: TextButton.styleFrom(
                foregroundColor: PastelColors.teal,
                backgroundColor: PastelColors.teal.withValues(alpha: 0.1),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingL,
                  vertical: AppConstants.spacingS,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
              child: const Text('Set Health Goals'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileCompletion(WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);
    final completeness = _calculateProfileCompleteness(userProfile);
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.assignment_outlined,
                size: AppConstants.iconM,
                color: PastelColors.teal,
              ),
              const SizedBox(width: AppConstants.spacingS),
              
              Expanded(
                child: Text(
                  'Complete Your Profile',
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              Text(
                '${(completeness * 100).round()}%',
                style: AppTextStyles.titleMedium.copyWith(
                  color: PastelColors.teal,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          LinearProgressIndicator(
            value: completeness,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(PastelColors.teal),
            minHeight: 8,
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          Text(
            'Complete your profile to get personalized recommendations',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _showProfileSetupDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: PastelColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacingM,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
              child: const Text('Complete Profile'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthOverview(userProfile, String bmiCategory) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Health Overview',
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          
          Row(
            children: [
              if (userProfile?.height != null && userProfile?.weight != null) ...[
                Expanded(
                  child: _buildHealthStat(
                    'Height',
                    '${userProfile!.height!.round()} cm',
                    Icons.height,
                    PastelColors.teal,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _buildHealthStat(
                    'Weight',
                    '${userProfile.weight!.round()} kg',
                    Icons.monitor_weight,
                    PastelColors.pink,
                  ),
                ),
              ] else ...[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.spacingL),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: Center(
                      child: Text(
                        'Add your measurements to see health stats',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          
          if (userProfile?.bmi != null) ...[
            const SizedBox(height: AppConstants.spacingM),
            _buildHealthStat(
              'BMI',
              '${userProfile!.bmi!.toStringAsFixed(1)} ($bmiCategory)',
              Icons.analytics,
              PastelColors.lavender,
              isFullWidth: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHealthStat(String title, String value, IconData icon, Color color, {bool isFullWidth = false}) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: AppConstants.iconM,
            color: color,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            title,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingsItem(
            'Cycle Settings',
            'Adjust cycle length and preferences',
            Icons.calendar_month,
            () => _showCycleSettingsDialog(),
          ),
          _buildDivider(),
          _buildSettingsItem(
            'Notifications',
            'Manage reminders and alerts',
            Icons.notifications,
            () => _showNotificationSettings(),
          ),
          _buildDivider(),
          _buildSettingsItem(
            'Health Goals',
            'Update your wellness objectives',
            Icons.flag,
            () => _showGoalsDialog(),
          ),
          _buildDivider(),
          _buildSettingsItem(
            'Data Export',
            'Export your data for healthcare',
            Icons.download,
            () => _showDataExportDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingsItem(
            'Privacy Policy',
            'Review our privacy terms',
            Icons.privacy_tip,
            () => _showPrivacyPolicy(),
          ),
          _buildDivider(),
          _buildSettingsItem(
            'Help & Support',
            'Get help with the app',
            Icons.help,
            () => _showHelpSupport(),
          ),
          _buildDivider(),
          _buildSettingsItem(
            'Clear All Data',
            'Remove all your data',
            Icons.delete_forever,
            () => _showClearDataDialog(ref),
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppConstants.spacingS),
        decoration: BoxDecoration(
          color: isDestructive 
              ? PastelColors.errorColor.withValues(alpha: 0.1)
              : PastelColors.teal.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusS),
        ),
        child: Icon(
          icon,
          size: AppConstants.iconS,
          color: isDestructive ? PastelColors.errorColor : PastelColors.teal,
        ),
      ),
      title: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          color: isDestructive ? PastelColors.errorColor : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(
          color: Colors.grey[600],
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey[200],
      indent: AppConstants.spacingXL,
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

  double _calculateProfileCompleteness(userProfile) {
    if (userProfile == null) return 0.0;
    int totalFields = 4;
    int filledFields = 0;
    if (userProfile.name != null && userProfile.name.isNotEmpty) filledFields++;
    if (userProfile.age != null) filledFields++;
    if (userProfile.height != null) filledFields++;
    if (userProfile.weight != null) filledFields++;
    return filledFields / totalFields;
  }

  // Dialog methods
  void _showProfileSetupDialog() {
    // TODO: Implement profile setup dialog
  }

  void _showGoalsDialog() {
    // TODO: Implement health goals dialog
  }

  void _showCycleSettingsDialog() {
    // TODO: Implement cycle settings dialog
  }

  void _showNotificationSettings() {
    // TODO: Implement notification settings
  }

  void _showDataExportDialog() {
    // TODO: Implement data export
  }

  void _showPrivacyPolicy() {
    // TODO: Show privacy policy
  }

  void _showHelpSupport() {
    // TODO: Show help and support
  }

  void _showClearDataDialog(WidgetRef ref) {
    // TODO: Implement clear data confirmation
  }
}
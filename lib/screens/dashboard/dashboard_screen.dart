import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../database/database_helper.dart';
import '../documents/documents_screen.dart';
import '../patient/patient_profile_screen.dart';
import '../medical_history/medical_history_screen.dart';
import '../medications/medications_screen.dart';
import '../investigations/investigations_screen.dart';
import '../handoff/handoff_builder_screen.dart';
import '../handoff/handoff_list_screen.dart';
import '../referrals/referrals_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> counts = {
    'medicalHistory': 0,
    'activeMedications': 0,
    'investigations': 0,
    'documents': 0,
    'upcomingReferrals': 0,
  };

  String userName = 'there';

  @override
  void initState() {
    super.initState();
    _loadDashboardCounts();
    _loadCurrentUser();
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  Future<void> _loadCurrentUser() async {
    final user = await DatabaseHelper.instance.getLoggedInUser();

    if (!mounted) return;

    final name = user?['name']?.toString().trim();

    setState(() {
      userName = (name == null || name.isEmpty) ? 'there' : name;
    });
  }

  Future<void> _loadDashboardCounts() async {
    final result = await DatabaseHelper.instance.getDashboardCounts();

    if (!mounted) return;

    setState(() {
      counts = result;
    });
  }

  Future<void> _navigate(BuildContext context, Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

    if (!mounted) return;

    await _loadDashboardCounts();
    await _loadCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: _BackgroundGlow(color: AppTheme.peach),
          ),
          Positioned(
            top: 200,
            left: -130,
            child: _BackgroundGlow(color: AppTheme.lavender),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar
                  Row(
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppTheme.primaryDark,
                              AppTheme.primaryColor,
                              AppTheme.coral,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Text(
                        'Aurel Health',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      _CircleAction(
                        icon: Icons.settings_outlined,
                        onTap: () => _navigate(context, const SettingsScreen()),
                      ),
                      const SizedBox(width: 9),
                      const _CircleAction(
                        icon: Icons.notifications_none_rounded,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Dynamic greeting
                  Text(
                    'Good ${_greeting()}, $userName',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppTheme.mutedText),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Your health, beautifully organized.',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),

                  const SizedBox(height: 24),

                  // Hero card
                  _HeroCard(
                    onComplete: () =>
                        _navigate(context, const PatientProfileScreen()),
                  ),

                  const SizedBox(height: 18),

                  // Patient profile
                  _ProfileCard(
                    onTap: () =>
                        _navigate(context, const PatientProfileScreen()),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Health management',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 16),

                  // Health management grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                    children: [
                      _FeatureCard(
                        title: 'Medical History',
                        count: '${counts["medicalHistory"]} entries',
                        icon: Icons.history_rounded,
                        color: AppTheme.lavender,
                        onTap: () =>
                            _navigate(context, const MedicalHistoryScreen()),
                      ),
                      _FeatureCard(
                        title: 'Medications',
                        count: '${counts["activeMedications"]} active',
                        icon: Icons.medication_outlined,
                        color: AppTheme.peach,
                        onTap: () =>
                            _navigate(context, const MedicationsScreen()),
                      ),
                      _FeatureCard(
                        title: 'Investigations',
                        count: '${counts["investigations"]} results',
                        icon: Icons.science_outlined,
                        color: AppTheme.mint,
                        onTap: () =>
                            _navigate(context, const InvestigationsScreen()),
                      ),
                      _FeatureCard(
                        title: 'Documents',
                        count: '${counts["documents"]} files',
                        icon: Icons.folder_outlined,
                        color: AppTheme.sky,
                        onTap: () =>
                            _navigate(context, const DocumentsScreen()),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  _FeatureCard(
                    title: 'Referrals & Follow-ups',
                    count: '${counts["upcomingReferrals"]} upcoming',
                    icon: Icons.assignment_outlined,
                    color: AppTheme.rose,
                    wide: true,
                    onTap: () => _navigate(context, const ReferralsScreen()),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Medical handoff',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 14),

                  _HandoffCard(
                    onTap: () =>
                        _navigate(context, const HandoffBuilderScreen()),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          _navigate(context, const HandoffListScreen()),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        side: const BorderSide(color: AppTheme.primaryColor),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text('View saved handoffs'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom navigation
      bottomNavigationBar: _BottomNavigation(
        onTap: (index) {
          switch (index) {
            case 1:
              _navigate(context, const MedicalHistoryScreen());
              break;
            case 2:
              _navigate(context, const HandoffListScreen());
              break;
            case 3:
              _navigate(context, const PatientProfileScreen());
              break;
          }
        },
      ),
    );
  }
}

// Background glow
class _BackgroundGlow extends StatelessWidget {
  final Color color;

  const _BackgroundGlow({required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
      child: Container(
        width: 230,
        height: 230,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.65),
        ),
      ),
    );
  }
}

// Circular top action button
class _CircleAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CircleAction({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: AppTheme.midnight, size: 21),
        ),
      ),
    );
  }
}

// Hero card
class _HeroCard extends StatelessWidget {
  final VoidCallback onComplete;

  const _HeroCard({required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.deepViolet,
            AppTheme.primaryColor,
            AppTheme.primaryLight,
          ],
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -45,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.coral.withValues(alpha: 0.22),
              ),
            ),
          ),
          Positioned(
            left: -35,
            bottom: -65,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.pink.withValues(alpha: 0.16),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.health_and_safety_outlined,
                color: Colors.white,
                size: 38,
              ),
              const SizedBox(height: 16),
              const Text(
                'Your health profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Keep your personal and medical information up to date in one place.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.deepViolet,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('View your profile'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Patient profile card
class _ProfileCard extends StatelessWidget {
  final VoidCallback onTap;

  const _ProfileCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: const BoxDecoration(
                  color: AppTheme.lavender,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppTheme.primaryColor,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.midnight,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'View and manage personal information',
                      style: TextStyle(fontSize: 12, color: AppTheme.mutedText),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.primaryColor,
                size: 27,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable health feature card
class _FeatureCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool wide;

  const _FeatureCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withValues(alpha: 0.45)),
            boxShadow: AppTheme.softShadow,
          ),
          child: wide
              ? Row(
                  children: [
                    _iconBox(),
                    const SizedBox(width: 15),
                    Expanded(child: _cardText()),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppTheme.primaryColor,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _iconBox(),
                        const Spacer(),
                        Icon(
                          Icons.arrow_outward_rounded,
                          color: AppTheme.mutedText.withValues(alpha: 0.7),
                          size: 19,
                        ),
                      ],
                    ),
                    _cardText(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _iconBox() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: AppTheme.primaryColor, size: 24),
    );
  }

  Widget _cardText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          softWrap: true,
          style: const TextStyle(
            color: AppTheme.midnight,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          count,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.mutedText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// Medical handoff card
class _HandoffCard extends StatelessWidget {
  final VoidCallback onTap;

  const _HandoffCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.midnight,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Medical Handoff',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Prepare your information for your doctor in a few taps.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 47,
                height: 47,
                decoration: const BoxDecoration(
                  color: AppTheme.coral,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppTheme.midnight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Floating bottom navigation
class _BottomNavigation extends StatelessWidget {
  final ValueChanged<int> onTap;

  const _BottomNavigation({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: true,
              onTap: () => onTap(0),
            ),
            _NavItem(icon: Icons.folder_outlined, onTap: () => onTap(1)),
            _NavItem(
              icon: Icons.medical_information_outlined,
              onTap: () => onTap(2),
            ),
            _NavItem(icon: Icons.person_outline_rounded, onTap: () => onTap(3)),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String? label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.onTap,
    this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.primaryColor : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 17 : 14,
            vertical: 11,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : AppTheme.mutedText,
                size: 22,
              ),
              if (selected && label != null) ...[
                const SizedBox(width: 7),
                Text(
                  label!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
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

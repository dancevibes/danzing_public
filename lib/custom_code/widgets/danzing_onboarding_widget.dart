// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import '/components/dz_design_system.dart';
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:flutter/services.dart';
import 'dart:ui' as ui;

// ─────────────────────────────────────────────────────────────────────────────
// FF WIDGET PARAMETERS — DanzingOnboardingWidget
//   displayName   : String
//   userRole      : String  (dancer | parent | teacher | admin | independent)
//   isAdmin       : Boolean
//   isIndependent : Boolean
//   userId        : String
//   width         : Double
//   height        : Double
//   initialStep   : Integer  → bind to currentUserDocument.onboardingStep
//   onComplete    : Action   → fires when user taps Done ✓
//   joinCode      : String   → OPTIONAL, defaults to ''. Only ever read or
//                    displayed when `isAdmin == true` — it is never
//                    referenced for any other role, and even inside the
//                    admin branch a user whose `role` string is 'admin' but
//                    whose `isAdmin` field is false will NOT see the join
//                    code UI (falls back to an "Open Season Files" action
//                    instead). Bind this to the studio's join/invite code
//                    field. NEEDS VERIFICATION: no existing join-code field
//                    was found in the attached source files, so this must be
//                    wired to whatever field/source actually holds the
//                    studio's join code (e.g. a field on the studio doc, or
//                    currentUserDocument). If left blank, the Copy join code
//                    button shows a friendly "not available yet" message
//                    instead of copying an empty string.
//
// FIRESTORE FIELDS ON users/{uid}
//   onboarding     : bool  (default false) ← field name matches HomePage conditional
//   onboardingStep : int   (default 0)     ← camelCase matches FF Firestore getter
//
// ONBOARDING FLOW (4 steps, same shape for every role)
//   Step 1 — Welcome              (informational, role-specific value line)
//   Step 2 — Season Files         (informational, role-accurate permissions)
//   Step 3 — Role-specific action (functional CTA, no forced completion)
//   Step 4 — Finish               (replaces old Settings screen)
//
// HOMEPAGE STACK SETUP
//   Child 1 — your normal page content
//   Child 2 — DanzingOnboardingWidget (100% w/h)
//             Conditional: onboarding == false
//                      AND AppState.onboardingVisible == true
//   Child 3 — OnboardingResumeChevron (44×44, top-left)
//             Conditional: onboarding == false
//                      AND AppState.onboardingVisible == false
// ─────────────────────────────────────────────────────────────────────────────

class DanzingOnboardingWidget extends StatefulWidget {
  const DanzingOnboardingWidget({
    Key? key,
    required this.displayName,
    required this.userRole,
    required this.isAdmin,
    required this.isIndependent,
    required this.userId,
    required this.width,
    required this.height,
    this.initialStep = 0,
    this.joinCode = '',
    this.onComplete,
  }) : super(key: key);

  final String displayName;
  final String userRole;
  final bool isAdmin;
  final bool isIndependent;
  final String userId;
  final double width;
  final double height;
  final int initialStep;
  final String joinCode;
  final Future Function()? onComplete;

  @override
  State<DanzingOnboardingWidget> createState() =>
      _DanzingOnboardingWidgetState();
}

class _DanzingOnboardingWidgetState extends State<DanzingOnboardingWidget>
    with TickerProviderStateMixin {
  // ── state ──────────────────────────────────────────────────────────────────
  late int _currentStep;
  bool _isVisible = true;
  bool _isCompleting = false;
  late List<Map<String, dynamic>> _steps;
  late Color _roleColor;
  late ValueNotifier<double> _progressNotifier;
  late AnimationController _cardController;
  late Animation<double> _cardAnimation;

  // ── role colour ─────────────────────────────────────────────────────────────
  // Inlined here so FF's isolated compiler can see it
  static Color _colorForRole(String role, bool isAdmin, bool isIndependent) {
    if (isAdmin || role == 'admin') return const Color(0xFF3B82F6);
    if (isIndependent || role == 'independent') return const Color(0xFFD03CF1);
    switch (role) {
      case 'parent':
        return const Color(0xFF10B981);
      case 'teacher':
        return const Color(0xFF60A5FA);
      case 'dancer':
        return const Color(0xFFD03CF1);
      default:
        return const Color(0xFFD03CF1);
    }
  }

  // ── step definitions ────────────────────────────────────────────────────────
  // Inlined as a private method — Map keys: title, body, label, route, icon,
  // actionType ('info' | 'navigate' | 'copy'), copyText (only for 'copy')
  //
  // Every role gets exactly 4 steps: Welcome → Season Files → role action → Finish.
  List<Map<String, dynamic>> _buildSteps() {
    final name = widget.displayName;
    final role = widget.userRole;
    final isAdmin = widget.isAdmin;
    final isIndependent = widget.isIndependent;

    if (isAdmin || role == 'admin') {
      // The joinCode parameter is scoped strictly to the `isAdmin` boolean
      // field — not the `role` string — so it can never surface for a
      // non-admin-flagged user. If this admin branch is ever reached by a
      // user whose `role` string is 'admin' but whose `isAdmin` field is
      // false (a data mismatch), the widget falls back to a safe,
      // non-join-code action step instead of referencing widget.joinCode.
      final Map<String, dynamic> adminActionStep = isAdmin
          ? {
              'title': 'Studio Join Code 🔑',
              'body':
                  'Share your join code with your dancers and teachers so they can join your studio on danZING.',
              'label': 'Copy join code',
              'route': null,
              'icon': Icons.copy_rounded,
              'actionType': 'copy',
              'copyText': widget.joinCode,
            }
          : {
              'title': 'Season Files 🗂️',
              'body':
                  'Head over to Season Files to manage what your studio shares.',
              'label': 'Open Season Files',
              'route': 'FileStoragePage',
              'icon': Icons.folder_rounded,
              'actionType': 'navigate',
            };

      return [
        {
          'title': 'Welcome, $name!',
          'body': "Let's organize your studio's season.",
          'label': null,
          'route': null,
          'icon': Icons.waving_hand_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Season Files 🗂️',
          'body':
              "Manage, upload, and organize all of your studio's shared music, videos, and files in one place.",
          'label': null,
          'route': null,
          'icon': Icons.folder_rounded,
          'actionType': 'info',
        },
        adminActionStep,
        {
          'title': "You're all set, $name! 🎉",
          'body':
              "If you face any app issues or bugs, don't hesitate to create a support ticket.\n\n— Prisha (DanceVibes & danZING founder)",
          'label': null,
          'route': null,
          'icon': Icons.favorite_rounded,
          'actionType': 'info',
        },
      ];
    }

    if (isIndependent || role == 'independent') {
      return [
        {
          'title': 'Welcome, $name!',
          'body': "Let's build your personal dance season.",
          'label': null,
          'route': null,
          'icon': Icons.waving_hand_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Season Files 🗂️',
          'body':
              'Upload and organize your own personal Season Files library — music, videos, and notes, all in one place.',
          'label': null,
          'route': null,
          'icon': Icons.folder_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Add Your Routines 💃',
          'body':
              'Add your routines and classes to start building out your personal season.',
          'label': 'Add a routine',
          'route': 'DanceRoutinesCorrectionsPage',
          'icon': Icons.add_circle_rounded,
          'actionType': 'navigate',
        },
        {
          'title': "You're all set, $name! 🎉",
          'body':
              "If you face any app issues or bugs, don't hesitate to create a support ticket.\n\n— Prisha (DanceVibes & danZING founder)",
          'label': null,
          'route': null,
          'icon': Icons.favorite_rounded,
          'actionType': 'info',
        },
      ];
    }

    if (role == 'teacher') {
      return [
        {
          'title': 'Welcome, $name!',
          'body': "Let's make sure you have everything you need to teach.",
          'label': null,
          'route': null,
          'icon': Icons.waving_hand_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Season Files 🗂️',
          'body':
              'View the Season Files your studio shares with you — music and videos ready whenever you need them.',
          'label': null,
          'route': null,
          'icon': Icons.folder_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Get Teaching 🎶',
          'body': 'Head over to Season Files to find what you need to teach.',
          'label': 'Open Season Files',
          'route': 'FileStoragePage',
          'icon': Icons.folder_rounded,
          'actionType': 'navigate',
        },
        {
          'title': "You're all set, $name! 🎉",
          'body':
              "If you face any app issues or bugs, don't hesitate to create a support ticket.\n\n— Prisha (DanceVibes & danZING founder)",
          'label': null,
          'route': null,
          'icon': Icons.favorite_rounded,
          'actionType': 'info',
        },
      ];
    }

    if (role == 'parent') {
      return [
        {
          'title': 'Welcome, $name!',
          'body': "Let's help you stay on top of your dancer's season.",
          'label': null,
          'route': null,
          'icon': Icons.waving_hand_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Season Files 🗂️',
          'body':
              'View the Season Files your studio shares that are relevant to your dancer.',
          'label': null,
          'route': null,
          'icon': Icons.folder_rounded,
          'actionType': 'info',
        },
        {
          'title': 'Routines & Corrections ✅',
          'body':
              "See your dancer's routines and follow along with their corrections as they progress.",
          'label': 'View routines',
          'route': 'DanceRoutinesCorrectionsPage',
          'icon': Icons.check_circle_rounded,
          'actionType': 'navigate',
        },
        {
          'title': "You're all set, $name! 🎉",
          'body':
              "If you face any app issues or bugs, don't hesitate to create a support ticket.\n\n— Prisha (DanceVibes & danZING founder)",
          'label': null,
          'route': null,
          'icon': Icons.favorite_rounded,
          'actionType': 'info',
        },
      ];
    }

    // dancer (default, studio-connected)
    return [
      {
        'title': 'Welcome, $name!',
        'body': "Let's keep your dance season all in one place.",
        'label': null,
        'route': null,
        'icon': Icons.waving_hand_rounded,
        'actionType': 'info',
      },
      {
        'title': 'Season Files 🗂️',
        'body': 'View the Season Files your studio makes available to you.',
        'label': null,
        'route': null,
        'icon': Icons.folder_rounded,
        'actionType': 'info',
      },
      {
        'title': 'Your Calendar 📅',
        'body':
            'Head to your calendar to see rehearsals and events, and build your own schedule.',
        'label': 'Update my calendar',
        'route': 'calendar',
        'icon': Icons.calendar_month_rounded,
        'actionType': 'navigate',
      },
      {
        'title': "You're all set, $name! 🎉",
        'body':
            "If you face any app issues or bugs, don't hesitate to create a support ticket.\n\n— Prisha (DanceVibes & danZING founder)",
        'label': null,
        'route': null,
        'icon': Icons.favorite_rounded,
        'actionType': 'info',
      },
    ];
  }

  // ── lifecycle ───────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _steps = _buildSteps();
    _roleColor = _colorForRole(
      widget.userRole,
      widget.isAdmin,
      widget.isIndependent,
    );
    _currentStep = widget.initialStep.clamp(0, _steps.length - 1);
    _progressNotifier = ValueNotifier<double>(
      (_currentStep + 1) / _steps.length,
    );
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _cardAnimation = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutCubic,
    );
    _cardController.forward();
  }

  @override
  void dispose() {
    _cardController.dispose();
    _progressNotifier.dispose();
    super.dispose();
  }

  // ── navigation ──────────────────────────────────────────────────────────────

  Future<void> _goToStep(int step) async {
    if (step < 0) return;
    if (step >= _steps.length) {
      await _completeOnboarding();
      return;
    }
    await _persistStep(step);
    _cardController.reset();
    setState(() {
      _currentStep = step;
      _progressNotifier.value = (step + 1) / _steps.length;
    });
    _cardController.forward();
  }

  Future<void> _persistStep(int step) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({'onboardingStep': step});
    } catch (_) {}
  }

  Future<void> _exitOnboarding() async {
    await _persistStep(_currentStep);
    if (mounted) setState(() => _isVisible = false);
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      // FIX 1: Use 'onboarding' (matches HomePage conditional) and
      // 'onboardingStep' (matches FF Firestore camelCase getter).
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({'onboarding': true, 'onboardingStep': _steps.length - 1});
      // FIX 2: Hide overlay immediately so the page visually clears
      // before the onComplete callback fires — prevents the "Done does nothing"
      // symptom caused by _isVisible never being set to false.
      if (mounted) setState(() => _isVisible = false);
      if (mounted && widget.onComplete != null) await widget.onComplete!();
    } catch (_) {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  // ── role action handling (navigate or copy) ──────────────────────────────────

  Future<void> _handleActionTap(
    String actionType,
    String? route,
    String? copyText,
  ) async {
    if (actionType == 'copy') {
      final text = (copyText ?? '').trim();
      if (text.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Join code not available yet.')),
          );
        }
        return;
      }
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Join code copied!')));
      }
      return;
    }

    if (route != null) {
      context.pushNamed(route);
    }
  }

  // ── build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();
    return Material(
      type: MaterialType.transparency,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(fit: StackFit.expand, children: [_buildFullOverlay()]),
      ),
    );
  }

  Widget _buildFullOverlay() {
    final step = _steps[_currentStep];
    final isLastStep = _currentStep == _steps.length - 1;

    return Stack(
      children: [
        // Backdrop — tap to exit without completing
        Positioned.fill(
          child: GestureDetector(
            onTap: _exitOnboarding,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(color: Colors.black.withOpacity(0.28)),
            ),
          ),
        ),

        // Progress bar
        Positioned(top: 0, left: 0, right: 0, child: _buildProgressBar()),

        // × exit button
        Positioned(
          top: 48,
          right: 20,
          child: GestureDetector(
            onTap: _exitOnboarding,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: Colors.white.withOpacity(0.20),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.close_rounded,
                color: Colors.white.withOpacity(0.65),
                size: 16,
              ),
            ),
          ),
        ),

        // Card — absorbs taps so backdrop exit doesn't fire through it
        Center(
          child: GestureDetector(
            onTap: () {},
            child: ScaleTransition(
              scale: _cardAnimation,
              child: FadeTransition(
                opacity: _cardAnimation,
                child: _buildCard(step, isLastStep),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return ValueListenableBuilder<double>(
      valueListenable: _progressNotifier,
      builder: (context, progress, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: progress),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          builder: (context, value, _) {
            return Container(
              height: 3,
              width: double.infinity,
              color: Colors.white.withOpacity(0.08),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_roleColor, _roleColor.withOpacity(0.6)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _roleColor.withOpacity(0.8),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCard(Map<String, dynamic> step, bool isLastStep) {
    final String title = step['title'] as String;
    final String body = step['body'] as String;
    final String? label = step['label'] as String?;
    final String? route = step['route'] as String?;
    final IconData icon = step['icon'] as IconData;
    final String actionType = (step['actionType'] as String?) ?? 'navigate';
    final String? copyText = step['copyText'] as String?;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _roleColor.withOpacity(0.5), width: 1.2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.20),
            Colors.white.withOpacity(0.10),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: _roleColor.withOpacity(0.20),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 32, sigmaY: 32),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back chevron (step 2+)
                if (_currentStep > 0) ...[
                  GestureDetector(
                    onTap: () => _goToStep(_currentStep - 1),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                          width: 1,
                        ),
                      ),
                      child: const DzPageNavigationIcon(size: 24),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Step icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _roleColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _roleColor.withOpacity(0.4),
                      width: 1,
                    ),
                  ),
                  child: Icon(icon, color: _roleColor, size: 26),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),

                // Body
                Text(
                  body,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.82),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 28),

                // Highlight pill → navigates to page OR performs copy action
                if (label != null) ...[
                  _buildHighlightedButton(
                    label,
                    route,
                    icon,
                    actionType: actionType,
                    copyText: copyText,
                  ),
                  const SizedBox(height: 16),
                ],

                // Footer: step counter + Next/Done
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_currentStep + 1} of ${_steps.length}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 13,
                      ),
                    ),
                    GestureDetector(
                      onTap: _isCompleting
                          ? null
                          : () => _goToStep(_currentStep + 1),
                      child: AnimatedOpacity(
                        opacity: _isCompleting ? 0.5 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _roleColor,
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: [
                              BoxShadow(
                                color: _roleColor.withOpacity(0.45),
                                blurRadius: 18,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            isLastStep ? 'Start danZING' : 'Next →',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedButton(
    String label,
    String? route,
    IconData icon, {
    String actionType = 'navigate',
    String? copyText,
  }) {
    return GestureDetector(
      onTap: () => _handleActionTap(actionType, route, copyText),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: _roleColor.withOpacity(0.18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.9), size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.95),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (actionType == 'copy') ...[
              const SizedBox(width: 6),
              Icon(
                Icons.content_copy_rounded,
                color: Colors.white.withOpacity(0.55),
                size: 11,
              ),
            ] else if (route != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white.withOpacity(0.55),
                size: 11,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// COMPANION WIDGET — OnboardingResumeChevron
//
// FF WIDGET PARAMETERS
//   userRole      : String
//   isAdmin       : Boolean
//   isIndependent : Boolean
//   width         : Double  (44 recommended)
//   height        : Double  (44 recommended)
//   onTap         : Action  → set AppState.onboardingVisible = true
//
// Place in top-left of HomePage Stack.
// Conditional: onboarding == false
//          AND AppState.onboardingVisible == false
// ═════════════════════════════════════════════════════════════════════════════

class OnboardingResumeChevron extends StatelessWidget {
  const OnboardingResumeChevron({
    Key? key,
    required this.userRole,
    required this.isAdmin,
    required this.isIndependent,
    required this.width,
    required this.height,
    this.onTap,
  }) : super(key: key);

  final String userRole;
  final bool isAdmin;
  final bool isIndependent;
  final double width;
  final double height;
  final Future Function()? onTap;

  // Inlined here too so FF's isolated compiler can see it
  static Color _colorForRole(String role, bool isAdmin, bool isIndependent) {
    if (isAdmin || role == 'admin') return const Color(0xFF3B82F6);
    if (isIndependent || role == 'independent') return const Color(0xFFD03CF1);
    switch (role) {
      case 'parent':
        return const Color(0xFF10B981);
      case 'teacher':
        return const Color(0xFF60A5FA);
      case 'dancer':
        return const Color(0xFFD03CF1);
      default:
        return const Color(0xFFD03CF1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForRole(userRole, isAdmin, isIndependent);
    return GestureDetector(
      onTap: onTap != null ? () => onTap!() : null,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.35), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.18),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Icon(
          Icons.chevron_right_rounded,
          color: color.withOpacity(0.85),
          size: 20,
        ),
      ),
    );
  }
}

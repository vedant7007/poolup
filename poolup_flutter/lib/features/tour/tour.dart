import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/metro.dart';
import '../../l10n/locale_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import 'tour_target.dart';

enum TourRole { rider, driver }

class TourStep {
  const TourStep(this.targetId, this.route, this.text);
  final String targetId;
  final String route;
  final String text;
}

// Route is only a hint: if the target is already mounted we stay put.
const tourSteps = <TourRole, List<TourStep>>{
  TourRole.rider: [
    TourStep('streak', '/home',
        'Your crew is a metro line. Every station is a crewmate, and all of you share ONE streak. Miss a day and the line breaks for everyone.'),
    TourStep('today_ride', '/home',
        "Today's ride. It only counts once you check in with the driver's 4-digit PIN."),
    TourStep('pin_checkin', '/ride/0',
        'Enter the PIN from the driver\'s station board. No PIN, no ride, no points, so nobody can fake a ride.'),
    TourStep('split', '/ride/0',
        'Your fuel share as a ticket: split to the rupee and paid by UPI QR. Cost-sharing, never a fare.'),
    TourStep('voice', '/home',
        'The night before, PoolUp calls you with a spoken reminder in Telugu, Hindi or English.'),
    TourStep('impact', '/home',
        'Live Hyderabad impact for SDG 11: rupees saved, CO₂ cut and cars off the road today.'),
  ],
  TourRole.driver: [
    TourStep('streak', '/home',
        'You run the line. Your pickup is the first station and each rider fills in as they confirm.'),
    TourStep('driver_ride', '/ride/0',
        "Today's ride and who you're picking up."),
    TourStep('driver_pin', '/ride/0',
        'Your PIN on a station board. Riders type it in at pickup, so every ride is verified.'),
    TourStep('ride_actions', '/ride/0',
        'Start the ride, then complete it at the drop.'),
    TourStep('fuel_split', '/ride/0',
        'Each rider pays you their exact fuel share by UPI. You never charge a fare.'),
    TourStep('reliability', '/home',
        'Your reliability grows with every on-time, PIN-verified ride.'),
    TourStep('leaderboard', '/leaderboard',
        'Climb your college and office leaderboard.'),
  ],
};

class TourState {
  const TourState({this.active = false, this.role, this.step = 0});
  final bool active;
  final TourRole? role;
  final int step;

  List<TourStep> get steps => role == null ? const [] : tourSteps[role]!;
}

final tourProvider = NotifierProvider<TourNotifier, TourState>(TourNotifier.new);

class TourNotifier extends Notifier<TourState> {
  OverlayEntry? _entry;
  VoidCallback? _routeListener;

  @override
  TourState build() => const TourState();

  void startTour(TourRole role) {
    state = TourState(active: true, role: role);
    if (_entry != null) return;
    // Root navigator overlay; all tour routes live inside the shell, so its
    // root page never changes and the entry stays on top.
    // ponytail: re-insert on top if tour steps ever cross root-level pages.
    final overlay =
        ref.read(routerProvider).routerDelegate.navigatorKey.currentState?.overlay;
    if (overlay == null) return;
    _entry = OverlayEntry(builder: (_) => const _TourOverlay());
    overlay.insert(_entry!);
    // If the user leaves the tour's screens (Ride now, Voice, Safety...),
    // end the tour instead of leaving its card over an unrelated screen.
    final delegate = ref.read(routerProvider).routerDelegate;
    _routeListener = () {
      if (!state.active) return;
      final path = delegate.currentConfiguration.uri.path;
      final ok = state.steps.any(
        (st) => st.route == path || path.startsWith('/ride/'),
      );
      if (!ok) end();
    };
    delegate.addListener(_routeListener!);
  }

  void next() {
    if (state.step + 1 >= state.steps.length) return end();
    state = TourState(active: true, role: state.role, step: state.step + 1);
  }

  void end() {
    state = TourState(role: state.role);
    _entry?.remove();
    _entry = null;
    if (_routeListener != null) {
      ref.read(routerProvider).routerDelegate.removeListener(_routeListener!);
      _routeListener = null;
    }
  }
}

/// Small "Replay tour" text button. Uses [role], else the last toured role.
class TourReplayButton extends ConsumerWidget {
  const TourReplayButton({super.key, this.role});
  final TourRole? role;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
        onPressed: () => ref
            .read(tourProvider.notifier)
            .startTour(role ?? ref.read(tourProvider).role ?? TourRole.rider),
        child: Text(ref.t('c_replay_tour')),
      );
}

class _TourOverlay extends ConsumerStatefulWidget {
  const _TourOverlay();

  @override
  ConsumerState<_TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends ConsumerState<_TourOverlay> {
  Rect? _rect; // target rect in this overlay's coordinates; null = centred card
  bool _ready = false;
  int _prepared = -1;
  int _seq = 0;
  Size? _lastSize;

  RenderBox? _targetBox(String id) {
    final ro = TourTarget.keys[id]?.currentContext?.findRenderObject();
    return ro is RenderBox && ro.attached && ro.hasSize ? ro : null;
  }

  Future<void> _prepare(TourState s) async {
    final seq = ++_seq;
    final step = s.steps[s.step];
    setState(() => _ready = false);

    if (_targetBox(step.targetId) == null) {
      final router = ref.read(routerProvider);
      if (router.routerDelegate.currentConfiguration.uri.path != step.route) {
        router.go(step.route);
      }
      // Poll up to ~6 s: screens load their data from the API first.
      for (var i = 0; i < 120 && _targetBox(step.targetId) == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (!mounted || seq != _seq) return;
      }
    }

    final ctx = TourTarget.keys[step.targetId]?.currentContext;
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(
        ctx,
        alignment: 0.3,
        duration: reduceMotion(context) ? Duration.zero : Motion.medium,
        curve: Motion.curve,
      );
      if (!mounted || seq != _seq) return;
    }
    setState(() {
      _rect = _measure(step.targetId);
      _ready = true;
    });
  }

  Rect? _measure(String id) {
    final target = _targetBox(id);
    final box = context.findRenderObject();
    if (target == null || box is! RenderBox) return null;
    return Rect.fromPoints(
      box.globalToLocal(target.localToGlobal(Offset.zero)),
      box.globalToLocal(target.localToGlobal(target.size.bottomRight(Offset.zero))),
    ).inflate(8);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(tourProvider);
    if (!s.active || s.steps.isEmpty) return const SizedBox.shrink();
    if (_prepared != s.step) {
      _prepared = s.step;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _prepare(s);
      });
    }
    final dur = reduceMotion(context) ? Duration.zero : Motion.medium;
    final step = s.steps[s.step];
    final last = s.step == s.steps.length - 1;

    return LayoutBuilder(builder: (context, c) {
      final size = c.biggest;
      if (_lastSize != null && _lastSize != size && _ready) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _rect = _measure(step.targetId));
        });
      }
      _lastSize = size;
      final hole = _rect ?? Rect.fromCenter(center: size.center(Offset.zero), width: 0, height: 0);
      final w = (size.width - 32).clamp(0.0, 320.0);

      Widget card = SizedBox(
        width: w,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ref.t('c_step_of', {'n': s.step + 1, 'm': s.steps.length}),
                  style: AppText.caption(context)),
              const SizedBox(height: Gap.s8),
              Text(ref.t('c_tour_${step.targetId}'), style: AppText.body(context)),
              const SizedBox(height: Gap.s12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: TextButton(
                      onPressed: ref.read(tourProvider.notifier).end,
                      child: Text(ref.t('skip'),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  Flexible(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(96, 44)),
                      onPressed: ref.read(tourProvider.notifier).next,
                      child: Text(ref.t(last ? 'c_finish' : 'next'),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      final Widget positioned;
      if (_rect == null) {
        positioned = Center(child: card);
      } else {
        final r = _rect!;
        final left = (r.center.dx - w / 2).clamp(16.0, size.width - w - 16);
        final below = size.height - r.bottom >= r.top;
        positioned = Stack(children: [
          Positioned(
            left: left,
            top: below ? r.bottom + 12 : null,
            bottom: below ? null : size.height - r.top + 12,
            child: card,
          ),
        ]);
      }

      return Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {}, // scrim taps do nothing
            child: TweenAnimationBuilder<Rect?>(
              tween: RectTween(end: hole),
              duration: dur,
              curve: Motion.curve,
              builder: (_, r, _) => CustomPaint(painter: _ScrimPainter(r)),
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: dur,
            switchInCurve: Motion.curve,
            child: _ready
                ? KeyedSubtree(key: ValueKey(s.step), child: positioned)
                : const SizedBox.shrink(),
          ),
        ),
      ]);
    });
  }
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter(this.hole);
  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (hole != null && !hole!.isEmpty) {
      path
        ..addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(16)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: 0.55));
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.hole != hole;
}

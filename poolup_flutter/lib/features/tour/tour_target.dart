import 'package:flutter/widgets.dart';

/// Marks a widget so the guided demo tour can highlight it by [id].
/// Ids: rider → streak (CrewLine), today_ride, pin_checkin, split
/// (TicketStub), voice (TonightCall), impact (ImpactStrip). Driver → streak,
/// driver_ride, driver_pin (StationBoard), ride_actions, fuel_split,
/// reliability, leaderboard.
class TourTarget extends StatefulWidget {
  const TourTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  static final Map<String, GlobalKey> keys = {};

  @override
  State<TourTarget> createState() => _TourTargetState();
}

class _TourTargetState extends State<TourTarget> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    TourTarget.keys[widget.id] = _key;
  }

  @override
  void dispose() {
    if (TourTarget.keys[widget.id] == _key) TourTarget.keys.remove(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: _key, child: widget.child);
}

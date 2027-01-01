// programs/widgetbook_workspace/lib/packages/ping_pong_arena/demo_ball.dart

import 'package:material_ui/material_ui.dart';
import 'package:ping_pong_arena/ping_pong_arena.dart'
    show ArenaSound, PingPongBall;

/// Builds ball number [id] for the `ping_pong_arena` use cases.
///
/// Its color follows from [id], unless [color] is given.
PingPongBall demoBall(
  int id, {
  double radius = 28,
  Color? color,
  int? collisionLimit,
  VoidCallback? onTap,
  ArenaSound? exitSound,
}) => PingPongBall(
  id: id,
  radius: radius,
  border: Colors.black54,
  color: color ?? Colors.primaries[id % Colors.primaries.length].shade200,
  collisionLimit: collisionLimit,
  onTap: onTap,
  exitSound: exitSound,
  child: Center(
    child: Text('$id', style: const TextStyle(color: Colors.black)),
  ),
);

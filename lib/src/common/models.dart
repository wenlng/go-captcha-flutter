/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

/// Stores a clicked point together with its display order.
class ClickDot {
  final int key;
  final int index;
  final double x;
  final double y;

  const ClickDot({
    required this.key,
    required this.index,
    required this.x,
    required this.y,
  });

  /// Converts the dot into a JSON-friendly map.
  Map<String, dynamic> toJson() => {
        'key': key,
        'index': index,
        'x': x,
        'y': y,
      };
}

/// Represents a two-dimensional position.
class Position {
  final double x;
  final double y;

  const Position({required this.x, required this.y});

  /// Converts the position into a JSON-friendly map.
  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
      };
}

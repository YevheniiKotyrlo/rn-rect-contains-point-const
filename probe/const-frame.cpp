#include <react/renderer/graphics/Rect.h>

auto holds(const facebook::react::Rect &frame, facebook::react::Point point) -> bool {
  return frame.containsPoint(point);
}

/// Pure domain interval-lane layout for positioning concurrent calendar blocks
/// side-by-side without overlapping.
class CalendarTimeRange {
  const CalendarTimeRange({
    required this.id,
    required this.startMinute,
    required this.endMinute,
  });

  final String id;
  final int startMinute;
  final int endMinute;
}

class CalendarLanePlacement {
  const CalendarLanePlacement({
    required this.laneIndex,
    required this.laneCount,
  });

  final int laneIndex;
  final int laneCount;
}

abstract final class CalendarLaneLayout {
  /// Assigns each item in [ranges] a horizontal `(laneIndex, laneCount)` within
  /// its overlapping time cluster so concurrent items share available width.
  static Map<String, CalendarLanePlacement> computeLanes(
    List<CalendarTimeRange> ranges,
  ) {
    if (ranges.isEmpty) return const {};

    final sorted = List<CalendarTimeRange>.from(ranges)
      ..sort((a, b) {
        final startCmp = a.startMinute.compareTo(b.startMinute);
        if (startCmp != 0) return startCmp;
        final durA = a.endMinute - a.startMinute;
        final durB = b.endMinute - b.startMinute;
        final durCmp = durB.compareTo(durA);
        if (durCmp != 0) return durCmp;
        return a.id.compareTo(b.id);
      });

    final result = <String, CalendarLanePlacement>{};
    var cluster = <CalendarTimeRange>[];
    var clusterEnd = -1;

    void flushCluster() {
      if (cluster.isEmpty) return;
      final laneEndTimes = <int>[];
      final assigned = <String, int>{};

      for (final item in cluster) {
        var chosenLane = -1;
        for (var i = 0; i < laneEndTimes.length; i++) {
          if (laneEndTimes[i] <= item.startMinute) {
            chosenLane = i;
            break;
          }
        }
        if (chosenLane == -1) {
          chosenLane = laneEndTimes.length;
          laneEndTimes.add(item.endMinute);
        } else {
          laneEndTimes[chosenLane] = item.endMinute;
        }
        assigned[item.id] = chosenLane;
      }

      final totalLanes = laneEndTimes.length;
      for (final entry in assigned.entries) {
        result[entry.key] = CalendarLanePlacement(
          laneIndex: entry.value,
          laneCount: totalLanes,
        );
      }
      cluster = <CalendarTimeRange>[];
      clusterEnd = -1;
    }

    for (final item in sorted) {
      final safeEnd = item.endMinute <= item.startMinute
          ? item.startMinute + 15
          : item.endMinute;
      final normalized = CalendarTimeRange(
        id: item.id,
        startMinute: item.startMinute,
        endMinute: safeEnd,
      );
      if (cluster.isEmpty) {
        cluster.add(normalized);
        clusterEnd = safeEnd;
      } else if (normalized.startMinute < clusterEnd) {
        cluster.add(normalized);
        if (safeEnd > clusterEnd) clusterEnd = safeEnd;
      } else {
        flushCluster();
        cluster.add(normalized);
        clusterEnd = safeEnd;
      }
    }
    flushCluster();

    return result;
  }
}

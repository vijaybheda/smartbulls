enum PracTestSegment { fno, equity, crypto }

enum PracTestListMode { upcoming, mine }

class PracTestContest {
  const PracTestContest({
    required this.id,
    required this.title,
    required this.segment,
    required this.startsAtLabel,
    required this.prizePoolLabel,
    required this.joined,
  });

  final String id;
  final String title;
  final PracTestSegment segment;
  final String startsAtLabel;
  final String prizePoolLabel;
  final bool joined;
}

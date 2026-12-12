import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/practests/domain/entities/practest_entities.dart';

abstract final class PracTestSeed {
  static const upcomingContests = <PracTestContest>[
    PracTestContest(
      id: 'pt-fno-1',
      title: 'Nifty Weekly Options Sprint',
      segment: PracTestSegment.fno,
      startsAtLabel: 'Today · 4:00 PM',
      prizePoolLabel: '10,000 SB',
      joined: false,
    ),
    PracTestContest(
      id: 'pt-eq-1',
      title: 'Midcap Momentum Challenge',
      segment: PracTestSegment.equity,
      startsAtLabel: 'Tomorrow · 9:30 AM',
      prizePoolLabel: '7,500 SB',
      joined: false,
    ),
    PracTestContest(
      id: 'pt-cr-1',
      title: 'Bitcoin Hourly Blitz',
      segment: PracTestSegment.crypto,
      startsAtLabel: 'Sat · 8:00 PM',
      prizePoolLabel: '5,000 SB',
      joined: false,
    ),
  ];

  static const myContests = <PracTestContest>[
    PracTestContest(
      id: 'pt-eq-past',
      title: 'Bank Nifty Practice Cup',
      segment: PracTestSegment.equity,
      startsAtLabel: 'Ended · Mon',
      prizePoolLabel: AppStrings.leaderboard,
      joined: true,
    ),
  ];
}

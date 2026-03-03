// mission_of_the_day.dart

import 'package:flutter/material.dart';

import '../../calendar.dart';

class MissionOfTheDay extends StatelessWidget {
  const MissionOfTheDay({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: EventWidget(),
        )

    );
}

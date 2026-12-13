import 'package:flutter/material.dart';
import 'package:my_app/global/global.dart';
import 'package:my_app/StatisticsPage/statistics_component.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      appBar: const StatisticsPageAppBar(),
      drawer: const PageDrawer(),
      body: const StatisticsPageBody(),
    );
  }
}

// AppBar Widget
class StatisticsPageAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const StatisticsPageAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return statisticsPageAppBar(context);
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// Body Widget
class StatisticsPageBody extends StatelessWidget {
  const StatisticsPageBody({super.key});

  @override
  Widget build(BuildContext context) {
    return statisticsPageBody(context);
  }
}
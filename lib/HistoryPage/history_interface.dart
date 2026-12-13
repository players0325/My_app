import 'package:flutter/material.dart';

import 'package:my_app/global/global.dart';
import 'package:my_app/HistoryPage/history_component.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      appBar: HistoryPageAppBar(),
      drawer: const PageDrawer(),
      body: HistoryPageBody(),
    );
  }
}

//AppBar
class HistoryPageAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const HistoryPageAppBar({super.key});
  @override
  Widget build(BuildContext context) {
    return historyPageAppBar(context);
  }
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

//Body
class HistoryPageBody extends StatefulWidget {
  const HistoryPageBody({super.key});
  @override
  State<HistoryPageBody> createState() => _HistoryPageBodyState();
}

class _HistoryPageBodyState extends State<HistoryPageBody> {
  @override
  Widget build(BuildContext context) {
    return historyPageBody(context);
  }
}

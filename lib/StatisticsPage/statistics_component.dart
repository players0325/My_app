import 'package:fl_chart/fl_chart.dart';

import 'package:flutter/material.dart';
import 'package:my_app/global/global.dart';

//------------------------------------------AppBar------------------------------------------
Widget statisticsPageAppBar(BuildContext context) => AppBar(
  title: statisticsPageTitle,
  backgroundColor: Colors.teal,
  centerTitle: true,
  actions: [titleBarSetting(context)],
);

Widget statisticsPageTitle = const Text(
  '我的統計',
  style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 20,
    color: Colors.white,
  ),
);

//------------------------------------------Body------------------------------------------
Widget statisticsPageBody(BuildContext context) {
  return ListenableBuilder(
    listenable: accountData,
    builder: (context, _) {
      final stats = accountData.getCategoryStats();
      final totalExpense = accountData.filteredExpense;
      return Column(
        children: [
          pieChartCardPart(stats),

          Expanded(child: categoryRankList(stats, totalExpense)),
        ],
      );
    },
  );
}

//pie chart part
Widget pieChartCardPart(Map<String, Map<String, dynamic>> stats) {
  return Container(
    margin: commonMargin,
    padding: commonPadding,
    decoration: BoxDecoration(
      color: const Color.fromARGB(255, 233, 236, 125),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: const StatisticsTimeSelector(),
                ),
              ),
            ),

            const Expanded(
              child: Center(
                child: Text(
                  '支出圓餅圖',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: StatisticsFilterDropdown(
                  currentMode: accountData.filterMode,
                  onFilterChanged: (mode) {
                    if (mode != null) {
                      accountData.setFilterMode(mode);
                    }
                  },
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),
        const CategoryPieChart(),
        const SizedBox(height: 5),
        StatisticsChartLegend(stats: stats),
      ],
    ),
  );
}

// category rank list part
Widget categoryRankList(
  Map<String, Map<String, dynamic>> stats,
  int totalExpense,
) {
  final List<Color> chartColors = const [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.orangeAccent,
    Colors.green,
    Colors.purpleAccent,
    Colors.teal,
    Colors.amber,
    Colors.indigo,
  ];

  final sortedEntries = stats.entries.toList()
    ..sort(
      (a, b) => (b.value['amount'] as int).compareTo(a.value['amount'] as int),
    );

  return Container(
    margin: commonMargin + const EdgeInsets.only(bottom: 5),
    padding: commonPadding,
    decoration: BoxDecoration(
      color: const Color.fromARGB(255, 233, 236, 125),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Icon(Icons.format_list_numbered, size: 25, color: Colors.teal),
              SizedBox(width: 8),
              Text(
                '分類排行榜 (${stats.length} 種分類)',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '總支出：',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                '\$ ${formatNumber(totalExpense)}', // 👈 顯示篩選範圍內的總支出金額
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[700],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: sortedEntries.isEmpty
              ? const Center(
                  child: Text(
                    '無支出資料 ٩(๑•̀ω•́๑)۶',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  itemCount: sortedEntries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = sortedEntries[index];
                    final String typeName = entry.key;
                    final int amount = entry.value['amount'];
                    final int count = entry.value['count'];
                    final double percentage = totalExpense > 0
                        ? (amount / totalExpense) * 100
                        : 0;
                    final int originalIndex = stats.keys.toList().indexOf(
                      typeName,
                    );
                    final Color color =
                        chartColors[originalIndex % chartColors.length];

                    return ListTile(
                      dense: true, // 💡 1. 啟用緊湊模式（縮小預設字體與整體高度）
                      visualDensity: const VisualDensity(
                        vertical: -3,
                      ), // 💡 2. 強制壓縮上下留白空間
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 0, // 💡 3. 將上下 padding 歸零
                      ),
                      leading: Icon(
                        Icons.square,
                        color: color,
                        size: 25,
                      ), // 💡 4. 縮小圖示高度
                      title: Text(
                        typeName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        '$count 筆紀錄  •  占 ${percentage.toStringAsFixed(1)}%',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        '\$ ${formatNumber(amount)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[700],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

//------------------------------------------Functions Item------------------------------------------
// -------------- 統計頁面獨立時間選擇器 --------------
class StatisticsTimeSelector extends StatelessWidget {
  const StatisticsTimeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accountData,
      builder: (context, _) {
        final mode = accountData.filterMode;
        final now = DateTime.now();

        // 1. 全部紀錄
        if (mode == HistoryFilterMode.all) {
          final items = accountData.filteredItems;
          if (items.isEmpty) {
            return const Text(
              '尚無紀錄',
              style: TextStyle(
                fontSize: 18,
                color: Colors.teal,
                fontWeight: FontWeight.bold,
              ),
            );
          }
          final dates = items.map((e) => e.date).toList()..sort();
          String fmt(DateTime d) =>
              '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
          return Text(
            '${fmt(dates.first)}\n~${fmt(dates.last)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          );
        }

        // 2. 指定月份
        if (mode == HistoryFilterMode.specificMonth) {
          final maxMonth = (accountData.filterYear == now.year)
              ? now.month
              : 12;

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                value: accountData.filterYear,
                underline: const SizedBox(),
                dropdownColor: Colors.white,
                items:
                    List.generate(now.year - 2026 + 1, (index) => 2026 + index)
                        .map(
                          (y) => DropdownMenuItem(
                            value: y,
                            child: Text(
                              '$y年',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (year) {
                  if (year != null) {
                    int validMonth = accountData.filterMonth;
                    if (year == now.year && validMonth > now.month) {
                      validMonth = now.month;
                    }
                    accountData.setFilterDate(year, validMonth);
                  }
                },
              ),
              const SizedBox(width: 4),
              DropdownButton<int>(
                value: accountData.filterMonth > maxMonth
                    ? maxMonth
                    : accountData.filterMonth,
                underline: const SizedBox(),
                dropdownColor: Colors.white,
                items: List.generate(maxMonth, (index) => index + 1)
                    .map(
                      (m) => DropdownMenuItem(
                        value: m,
                        child: Text(
                          '$m月',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (month) {
                  if (month != null) {
                    accountData.setFilterDate(accountData.filterYear, month);
                  }
                },
              ),
            ],
          );
        }

        // 3. 指定年份
        if (mode == HistoryFilterMode.specificYear) {
          return DropdownButton<int>(
            value: accountData.filterYear,
            underline: const SizedBox(),
            dropdownColor: Colors.white,
            items: List.generate(now.year - 2026 + 1, (index) => 2026 + index)
                .map(
                  (y) => DropdownMenuItem(
                    value: y,
                    child: Text(
                      '$y年',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: (year) {
              if (year != null) {
                accountData.setFilterDate(year, accountData.filterMonth);
              }
            },
          );
        }

        //4.今天
        if (mode == HistoryFilterMode.today) {
          return Text(
            '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

// -------------- 統計頁面獨立下拉選單 --------------
class StatisticsFilterDropdown extends StatelessWidget {
  final HistoryFilterMode currentMode;
  final ValueChanged<HistoryFilterMode?> onFilterChanged;

  const StatisticsFilterDropdown({
    super.key,
    required this.currentMode,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<HistoryFilterMode>(
      value: currentMode,
      underline: const SizedBox(),
      dropdownColor: Colors.white,
      items: const [
        DropdownMenuItem(
          value: HistoryFilterMode.all,
          child: Text('全部紀錄', style: TextStyle(fontSize: 16)),
        ),
        DropdownMenuItem(
          value: HistoryFilterMode.specificMonth,
          child: Text('指定月份', style: TextStyle(fontSize: 16)),
        ),
        DropdownMenuItem(
          value: HistoryFilterMode.specificYear,
          child: Text('指定年份', style: TextStyle(fontSize: 16)),
        ),
        DropdownMenuItem(
          value: HistoryFilterMode.today,
          child: Text('今天', style: TextStyle(fontSize: 16)),
        ),
      ],
      onChanged: onFilterChanged,
    );
  }
}

//-------------- 圓餅圖純 Widget--------------
class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key});

  List<Color> get _chartColors => const [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.orangeAccent,
    Colors.green,
    Colors.purpleAccent,
    Colors.teal,
    Colors.amber,
    Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accountData,
      builder: (context, _) {
        final stats = accountData.getCategoryStats();
        final totalExpense = accountData.filteredExpense;

        if (stats.isEmpty || totalExpense == 0) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: Text(
                '目前篩選範圍內沒有支出紀錄喔！ dOVOb',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ),
          );
        }

        int colorIndex = 0;
        final List<PieChartSectionData> sections = [];

        stats.forEach((typeName, data) {
          final int amount = data['amount'];
          final double percentage = (amount / totalExpense) * 100;
          final Color color = _chartColors[colorIndex % _chartColors.length];
          colorIndex++;
          final double dynamicFontSize = (11.0 + (percentage * 0.2)).clamp(
            12.0,
            22.0,
          );

          // 💡 確保 statement 包含在大括號區塊內部
          sections.add(
            PieChartSectionData(
              color: color,
              value: amount.toDouble(),
              radius: 75,
              showTitle: percentage >= 5, // 佔比 >= 5% 才顯示
              title: '${percentage.toStringAsFixed(1)}%',
              titleStyle: TextStyle(
                fontSize: dynamicFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: const [Shadow(color: Colors.black38, blurRadius: 2)],
              ),
            ),
          );
        }); // 👈 這裡要閉合 forEach 的大括號與圓括號

        return SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: stats.length == 1 ? 0 : 2,
              centerSpaceRadius: 35,
              sections: sections,
            ),
          ),
        );
      },
    );
  }
}

// -------------- 圓餅圖圖例網格元件 --------------
class StatisticsChartLegend extends StatelessWidget {
  final Map<String, Map<String, dynamic>> stats;

  const StatisticsChartLegend({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    final List<Color> chartColors = const [
      Colors.redAccent,
      Colors.blueAccent,
      Colors.orangeAccent,
      Colors.green,
      Colors.purpleAccent,
      Colors.teal,
      Colors.amber,
      Colors.indigo,
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero, // 💡 關鍵 1：清空 GridView 預設的上下邊距
      itemCount: stats.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 26, // 💡 關鍵 2：將 32 縮小至 26，減少行高留白
        crossAxisSpacing: 8,
        mainAxisSpacing: 4, // 💡 關鍵 3：微調列與列之間的間距 (原 6 改 4)
      ),
      itemBuilder: (context, index) {
        final entry = stats.entries.elementAt(index);
        final String typeName = entry.key;
        final Color color = chartColors[index % chartColors.length];

        return Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.square, color: color, size: 18), // 💡 微微縮小圖示，視覺更精緻
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  typeName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16, // 💡 字體微調至 16，比例更好看
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

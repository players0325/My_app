import 'package:flutter/material.dart';

import 'package:my_app/global/global.dart';

//------------------------------------------AppBar------------------------------------------
Widget historyPageAppBar(BuildContext context) => AppBar(
  title: historyPageTitle,
  backgroundColor: Colors.teal,
  centerTitle: true,
  actions: [titleBarSetting(context)],
);

//Bookkeeping Page App Bar
Widget historyPageTitle = Text(
  '我的紀錄',
  style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 20,
    color: Colors.white,
  ),
);

//------------------------------------------Body------------------------------------------
Widget historyPageBody(BuildContext context) => Column(
  children: [
    showToatalPart(context),
    Expanded(child: historyList(context)),
  ],
);

// show total part
Widget showToatalPart(BuildContext context) => Container(
  padding: commonPadding,
  margin: commonMargin,
  decoration: BoxDecoration(
    color: const Color.fromARGB(255, 233, 236, 125),
    borderRadius: BorderRadius.circular(20),
  ),
  child: ListenableBuilder(
    listenable: accountData,
    builder: (context, child) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // 1. 左邊：固定標題 (不被壓縮)
              const Text(
                '查詢範圍：',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              // 2. 中間：動態時間選擇器
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal, // 增加防破圖保險
                    child: const HistoryTimeSelector(), // 💡 直接呼叫獨立元件
                  ),
                ),
              ),

              HistoryFilterDropdown(
                currentMode: accountData.filterMode,
                onFilterChanged: (mode) {
                  if (mode != null) accountData.setFilterMode(mode);
                },
              ),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                '支出：${formatCompactNumber(accountData.filteredExpense)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              Text(
                '收入：${formatCompactNumber(accountData.filteredIncome)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                '結餘：${formatCompactNumber(accountData.filteredBalance)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ],
      );
    },
  ),
);

// total history list part
Widget historyList(BuildContext context) => Container(
  margin: commonMargin + const EdgeInsets.only(bottom: 5),
  padding: commonPadding,
  decoration: BoxDecoration(
    color: const Color.fromARGB(255, 233, 236, 125),
    borderRadius: BorderRadius.circular(20),
  ),
  // 💡 將 ListenableBuilder 包在 Column 外面（或包住整個內容區塊）
  child: ListenableBuilder(
    listenable: accountData,
    builder: (context, child) {
      final list = accountData.filteredItems;

      return Column(
        children: [
          Center(
            child: Text(
              '記帳紀錄 (${list.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),

          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      '空空如也 ٩(๑•̀ω•́๑)۶',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 0,
                      indent: 0.5, // 左邊縮排：改為 0 會緊貼最左邊
                      endIndent: 0.5, // 右邊縮排：改為 0 會緊貼最右邊
                    ),
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return ListTile(
                        dense: true,
                        title: Text(
                          '${item.type} ${item.name.isNotEmpty ? "\n(${item.name})" : ""}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          '${item.date.year}/${item.date.month.toString().padLeft(2, '0')}/${item.date.day.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${item.isIncome ? "+" : "-"} \$${formatNumber(item.amount)}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: item.isIncome
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showEditHistoryDialog(context, item),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showDeleteHistoryDialog(context, item),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  ),
);

//------------------------------------------Functions Item------------------------------------------
// -------------- 歷史紀錄查詢範圍下拉選單元件 --------------
class HistoryFilterDropdown extends StatelessWidget {
  final HistoryFilterMode currentMode;
  final ValueChanged<HistoryFilterMode?> onFilterChanged;

  const HistoryFilterDropdown({
    super.key,
    required this.currentMode,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<HistoryFilterMode>(
      value: currentMode,
      underline: const SizedBox(),
      items: const [
        DropdownMenuItem(value: HistoryFilterMode.all, child: Text('全部紀錄')),
        DropdownMenuItem(
          value: HistoryFilterMode.specificYear,
          child: Text('指定年份'),
        ),
        DropdownMenuItem(
          value: HistoryFilterMode.specificMonth,
          child: Text('指定月份'),
        ),
        DropdownMenuItem(value: HistoryFilterMode.today, child: Text('今天')),
      ],
      onChanged: onFilterChanged,
    );
  }
}

// -------------- 歷史紀錄時間選擇器元件 --------------
class HistoryTimeSelector extends StatelessWidget {
  const HistoryTimeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    // 💡 包裹 ListenableBuilder 讓 accountData 改變時自動刷新介面
    return ListenableBuilder(
      listenable: accountData,
      builder: (context, child) {
        final mode = accountData.filterMode;
        final now = DateTime.now();

        // 1. 全部紀錄：顯示最早紀錄 ~ 最新紀錄的日期範圍
        if (mode == HistoryFilterMode.all) {
          final items = accountData.filteredItems;
          if (items.isEmpty) {
            return const Text(
              '尚無紀錄',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            );
          }

          final dates = items.map((e) => e.date).toList()..sort();
          final firstDate = dates.first;
          final lastDate = dates.last;

          String formatDate(DateTime d) =>
              '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

          return Text(
            '${formatDate(firstDate)} ~ ${formatDate(lastDate)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          );
        }

        // 2. 今天：顯示今天的完整日期
        if (mode == HistoryFilterMode.today) {
          final todayStr =
              '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
          return Text(
            todayStr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          );
        }

        // 3. 指定月份：顯示「年份」與「月份」下拉選單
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
                              '$y 年',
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
                    int validMonth = accountData.filterMonth;
                    if (year == now.year && validMonth > now.month) {
                      validMonth = now.month;
                    }
                    accountData.setFilterDate(year, validMonth);
                  }
                },
              ),
              const SizedBox(width: 8),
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
                          '$m 月',
                          style: const TextStyle(
                            fontSize: 18,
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

        // 4. 指定年份：只顯示「年份」選單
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
                      '$y 年',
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

        return const SizedBox.shrink();
      },
    );
  }
}

// 🗑️ 刪除紀錄確認對話框 (改成接受 TransactionItem)
void _showDeleteHistoryDialog(BuildContext context, TransactionItem item) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('⚠️ 確定要刪除？'),
      content: Text('確定要刪除「${item.displayName}」嗎？刪除後將無法恢復。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('取消', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            Navigator.pop(dialogContext);
            // 💡 呼叫新的刪除 logic
            await accountData.deleteItemByObject(item);
            if (context.mounted) {
              showCustomSnackBar(context, message: '🧹 已刪除紀錄！');
            }
          },
          child: const Text('確定刪除'),
        ),
      ],
    ),
  );
}

// ✏️ 編輯紀錄對話框
void _showEditHistoryDialog(BuildContext context, TransactionItem item) {
  final nameController = TextEditingController(text: item.name);
  final amountController = TextEditingController(text: item.amount.toString());
  String selectedType = item.type;
  DateTime selectedDate = item.date;

  // 💡 直接定義標準類別清單（若原本資料有自訂舊類別不在裡面，自動補入避免報錯）
  final List<String> categoryOptions = [
    '🍔 飲食',
    '🚗 交通',
    '🏠 居住',
    '🛒 購物',
    '🎬 娛樂',
    '🏥 醫療',
    '💡 其它',
    '💰 收入',
  ];
  if (!categoryOptions.contains(selectedType)) {
    categoryOptions.add(selectedType);
  }

  showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) {
        final dateStr =
            '${selectedDate.year}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.day.toString().padLeft(2, '0')}';

        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 233, 236, 125),
          title: const Text(
            '✏️ 編輯紀錄',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. 類別下拉選單（改用 initialValue 消除棄用警告）
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  dropdownColor: Colors.white,
                  decoration: const InputDecoration(
                    labelText: '類別',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  items: categoryOptions.map((type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        selectedType = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),

                // 2. 日期選擇按鈕
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2025, 1, 1),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedDate = picked;
                      });
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: '日期',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today, size: 20, color: Colors.teal),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    child: Text(
                      dateStr,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 3. 名稱輸入框
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '名稱',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // 4. 金額輸入框
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '金額',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('取消', style: TextStyle(color: Colors.black54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final newAmount =
                    int.tryParse(amountController.text) ?? item.amount;
                final newName = nameController.text;

                Navigator.pop(dialogContext);

                await accountData.updateItem(
                  oldItem: item,
                  newType: selectedType,
                  newName: newName,
                  newAmount: newAmount,
                  newDate: selectedDate,
                );

                if (context.mounted) {
                  showCustomSnackBar(context, message: '✅ 已成功修改紀錄！');
                }
              },
              child: const Text('儲存'),
            ),
          ],
        );
      },
    ),
  );
}

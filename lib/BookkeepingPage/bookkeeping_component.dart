import 'package:flutter/material.dart';

import 'package:my_app/global/global.dart';

//------------------------------------------AppBar------------------------------------------
Widget bookkeepingPageAppBar(BuildContext context) => AppBar(
  title: bookkeepingPageTitle,
  backgroundColor: Colors.teal,
  centerTitle: true,
  actions: [titleBarSetting(context)],
);

//Bookkeeping Page App Bar
Widget bookkeepingPageTitle = Text(
  '我的記帳',
  style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 20,
    color: Colors.white,
  ),
);

//------------------------------------------Body------------------------------------------
Widget bookkeepingPageBody(
  BuildContext context,
  dynamic formatter,

  // 一般記帳 (6 個)
  Function(String?) onCategorySelected,
  ValueChanged<String> onNameChanged,
  ValueChanged<String> onAmountChanged,
  ValueChanged<DateTime> onDateSelected,
  VoidCallback onAddPressed,
  int formKeyCounter,

  // 固定記帳 (8 個)
  Function(String?) onFixedCategorySelected,
  ValueChanged<String> onFixedNameChanged,
  ValueChanged<String> onFixedAmountChanged,
  ValueChanged<DateTime> onFixedStartDateSelected,
  Function(String?) onFixedIntervalSelected,
  ValueChanged<int?> onFixedTimesChanged,
  VoidCallback onAddFixedPressed,
  int fixedKeyCounter,

  //固定下拉選擇
  String fixedInterval,
  List<int> fixedSelectedValues,
  ValueChanged<List<int>> onFixedValuesChanged,
) => Column(
  children: [
    showThisMonthPart(context, formatter),
    newAccountingEntriesPart(
      onCategorySelected,
      onNameChanged,
      onAmountChanged,
      onDateSelected,
      onAddPressed,
      formKeyCounter,
    ),
    fixedAccountingPart(
      onCategorySelected: onFixedCategorySelected,
      onNameChanged: onFixedNameChanged,
      onAmountChanged: onFixedAmountChanged,
      onStartDateSelected: onFixedStartDateSelected,
      onIntervalSelected: onFixedIntervalSelected,
      onTimesChanged: onFixedTimesChanged,
      onAddFixedPressed: onAddFixedPressed,
      fixedKeyCounter: fixedKeyCounter,
      fixedInterval: fixedInterval,
      fixedSelectedValues: fixedSelectedValues,
      onFixedValuesChanged: onFixedValuesChanged,
    ),
    Expanded(child: fixedAccountingList(context)),
  ],
);

// show bookkeeping overview part
Widget showThisMonthPart(BuildContext context, formatter) => Container(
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
          Center(child: BookkeepingFilterDropdown()),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                '支出：${formatCompactNumber(accountData.bookkeepingExpense)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              Text(
                '收入：${formatCompactNumber(accountData.bookkeepingIncome)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                '結餘：${formatCompactNumber(accountData.bookkeepingBalance)}',
                style: const TextStyle(
                  fontSize: 18,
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

// new accounting entries part
Widget newAccountingEntriesPart(
  Function(String?) onCategorySelected,
  ValueChanged<String> onNameChanged,
  ValueChanged<String> onAmountChanged,
  ValueChanged<DateTime> onDateSelected,
  VoidCallback onAddPressed,
  int formKeyCounter,
) => Container(
  key: ValueKey('normal_$formKeyCounter'),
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
          const Text(
            '一般記帳',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          Spacer(),
          DatePickerButton(onDateSelected: onDateSelected),
        ],
      ),
      const SizedBox(height: 12),

      Row(
        children: [
          Expanded(
            flex: 1,
            child: CategoryDropdown(onCategorySelected: onCategorySelected),
          ),
          const SizedBox(width: 8),

          Expanded(
            flex: 1,
            child: TextField(
              decoration: const InputDecoration(
                labelText: '名稱',
                hintText: '例：麥當勞',
                border: OutlineInputBorder(),
              ),
              onChanged: onNameChanged,
            ),
          ),
          const SizedBox(width: 8),

          Expanded(
            flex: 1,
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '金額',
                hintText: '0',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
              onChanged: onAmountChanged,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      Row(
        //新增記帳按鈕
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onAddPressed,
              icon: const Icon(Icons.add),
              label: const Text('新增記帳'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
);

// fixed accounting part
Widget fixedAccountingPart({
  required ValueChanged<DateTime> onStartDateSelected,
  required Function(String?) onIntervalSelected,
  required Function(String?) onCategorySelected,
  required ValueChanged<String> onNameChanged,
  required ValueChanged<String> onAmountChanged,
  required ValueChanged<int?> onTimesChanged,
  required VoidCallback onAddFixedPressed,
  required int fixedKeyCounter,
  required String fixedInterval,
  required List<int> fixedSelectedValues,
  required ValueChanged<List<int>> onFixedValuesChanged,
}) => Container(
  key: ValueKey('fixed_$fixedKeyCounter'),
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
          const Text(
            '固定記帳',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          Spacer(),
          FixedDatePickerButton(onDateSelected: onStartDateSelected),
        ],
      ),
      const SizedBox(height: 10),

      // 第一排： 1. 時隔 + 2. 重複次數
      Row(
        children: [
          Expanded(
            flex: 1,
            child: IntervalDropdown(onIntervalSelected: onIntervalSelected),
          ),
          const SizedBox(width: 8),

          Expanded(
            flex: 1,
            child: FixedDetailSelection(
              selectedFrequency: fixedInterval,
              selectedValues: fixedSelectedValues,
              onChanged: onFixedValuesChanged,
              selectedColor: const Color.fromARGB(255, 233, 236, 125),
            ),
          ),
          const SizedBox(width: 8),

          Expanded(
            flex: 1,
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '重複次數',
                hintText: "預設無限",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) =>
                  onTimesChanged(int.tryParse(val)), // 將數字傳回 state
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),

      // 第二排：3. 類別 + 4. 名稱 + 5. 金額
      Row(
        children: [
          Expanded(
            flex: 1,
            child: CategoryDropdown(onCategorySelected: onCategorySelected),
          ),
          const SizedBox(width: 8),

          Expanded(
            flex: 1,
            child: TextField(
              decoration: const InputDecoration(
                labelText: '名稱',
                hintText: '例：月薪',
                border: OutlineInputBorder(),
              ),
              onChanged: onNameChanged,
            ),
          ),
          const SizedBox(width: 8),

          Expanded(
            flex: 1,
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '金額',
                hintText: '0',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
              onChanged: onAmountChanged,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),

      // 第三排：新增按鈕
      Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onAddFixedPressed,
              icon: const Icon(Icons.autorenew),
              label: const Text('新增固定記帳'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
);

//------fixed accounting list part--------
Widget fixedAccountingList(BuildContext context) {
  return Container(
    margin: commonMargin + const EdgeInsets.only(bottom: 5),
    padding: commonPadding,
    decoration: BoxDecoration(
      color: const Color.fromARGB(255, 233, 236, 125),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.center, // 讓內部元件預設垂直居中
          children: [
            const Center(
              child: Text(
                '固定記帳清單',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            Positioned(
              right: 0,
              child: TextButton.icon(
                onPressed: () => _showAllFixedItemsDialog(context),
                label: const Text(
                  '查看全部',
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),

        Expanded(
          child: ListenableBuilder(
            listenable: accountData,
            builder: (context, child) {
              if (accountData.fixedItems.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      '空空如也 ٩(๑•̀ω•́๑)۶',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              // 1. 依日期排序
              final sortedItems = List.from(accountData.fixedItems)
                ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

              // 💡 2. 使用 LayoutBuilder 自動計算可容納的筆數
              return LayoutBuilder(
                builder: (context, constraints) {
                  const double tileHeight = 48.0; // 單筆 ListTile 的平均預估高度

                  // 計算最多能完整塞下幾筆（向下取整，確保不破圖）
                  int maxFitCount = (constraints.maxHeight / tileHeight)
                      .floor();
                  if (maxFitCount < 1) maxFitCount = 1; // 至少顯示 1 筆

                  // 只取「剛好塞得下」的筆數
                  final previewItems = sortedItems.take(maxFitCount).toList();

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(), // 關閉滑條
                    itemCount: previewItems.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = previewItems[index];
                      return ListTile(
                        visualDensity: const VisualDensity(vertical: -4.0),
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${item.type} ${item.name.isNotEmpty ? "(${item.name})" : ""}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.interval} '
                          '${item.remainingTimes != null ? " / 剩餘：${item.remainingTimes} 次" : ""}'
                          ' / 下次執行：${item.nextDueDate.year}/${item.nextDueDate.month.toString().padLeft(2, '0')}/${item.nextDueDate.day.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${item.isIncome ? "+" : "-"} \$${formatCompactNumber(item.amount)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: item.isIncome
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showEditFixedDialog(context, item),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showDeleteFixedDialog(context, item.id),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}

//------------------------------------------Funstion Item------------------------------------------
// -------------- 記帳頁專用獨立篩選下拉選單 --------------
class BookkeepingFilterDropdown extends StatelessWidget {
  const BookkeepingFilterDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accountData,
      builder: (context, child) {
        return DropdownButton<HistoryFilterMode>(
          value: accountData.bookkeepingFilterMode,
          underline: const SizedBox(),
          dropdownColor: Colors.white,
          items: const [
            DropdownMenuItem(
              value: HistoryFilterMode.today,
              child: Text(
                '今日',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            DropdownMenuItem(
              value: HistoryFilterMode.specificMonth,
              child: Text(
                '本月',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            DropdownMenuItem(
              value: HistoryFilterMode.specificYear,
              child: Text(
                '今年',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            DropdownMenuItem(
              value: HistoryFilterMode.all,
              child: Text(
                '全部',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
          onChanged: (mode) {
            if (mode != null) {
              accountData.setBookkeepingFilterMode(mode);
            }
          },
        );
      },
    );
  }
}

// --------------記帳類別下拉選單元件--------------
class CategoryDropdown extends StatefulWidget {
  final ValueChanged<String?> onCategorySelected;
  const CategoryDropdown({super.key, required this.onCategorySelected});
  @override
  State<CategoryDropdown> createState() => _CategoryDropdownState();
}

class _CategoryDropdownState extends State<CategoryDropdown> {
  final List<String> categories = [
    '🍔 飲食',
    '🚗 交通',
    '🛒 購物',
    '🎬 娛樂',
    '🏠 居住',
    '💡 其它',
    '💰 收入',
  ];
  String? selectedCategory;
  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      requestFocusOnTap: false,
      expandedInsets: EdgeInsets.zero,
      label: const Text('類別'),
      dropdownMenuEntries: categories.map((String cat) {
        return DropdownMenuEntry<String>(value: cat, label: cat);
      }).toList(),
      onSelected: (String? val) {
        setState(() {
          selectedCategory = val;
        });
        widget.onCategorySelected(val);
      },
    );
  }
}

// --------------月曆選擇按鈕元件--------------
class DatePickerButton extends StatefulWidget {
  final ValueChanged<DateTime> onDateSelected;
  const DatePickerButton({super.key, required this.onDateSelected});
  @override
  State<DatePickerButton> createState() => _DatePickerButtonState();
}

class _DatePickerButtonState extends State<DatePickerButton> {
  DateTime selectedDate = DateTime.now();
  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now(); // 💡 取得當下的時間
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.isAfter(now)
          ? now
          : selectedDate, // 💡 防止初始日期超過今天
      firstDate: DateTime(2026, 1, 1),
      lastDate: now, // 💡 最晚鎖定在「現在 / 今天」！
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      widget.onDateSelected(picked); // 將選中的日期傳回外部
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _selectDate(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '新增日期',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(width: 10),

            Text(
              '${selectedDate.year}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.day.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------新增記帳按鈕功能--------------
Future<void> addANewAccount({
  required String type,
  required int amount,
  DateTime? customDate,
  String name = '', // 💡 新增名稱參數
}) async {
  await accountData.addItem(
    type,
    amount,
    date: customDate ?? DateTime.now(),
    name: name,
  );
}

// -------------時隔選單元件 -------------
class IntervalDropdown extends StatefulWidget {
  final ValueChanged<String?> onIntervalSelected;
  const IntervalDropdown({super.key, required this.onIntervalSelected});

  @override
  State<IntervalDropdown> createState() => _IntervalDropdownState();
}

class _IntervalDropdownState extends State<IntervalDropdown> {
  final List<String> intervals = ['每天', '每週', '每月', '每年'];
  String? selectedInterval;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      requestFocusOnTap: false,
      expandedInsets: EdgeInsets.zero,
      //initialSelection: '每月',
      label: const Text('時隔'),
      dropdownMenuEntries: intervals.map((String val) {
        return DropdownMenuEntry<String>(value: val, label: val);
      }).toList(),
      onSelected: (String? val) {
        if (val != null) {
          setState(() => selectedInterval = val);
          widget.onIntervalSelected(val);
        }
      },
    );
  }
}

// --------------  固定記帳月曆按鈕  --------------
class FixedDatePickerButton extends StatefulWidget {
  final ValueChanged<DateTime> onDateSelected;
  const FixedDatePickerButton({super.key, required this.onDateSelected});

  @override
  State<FixedDatePickerButton> createState() => _FixedDatePickerButtonState();
}

class _FixedDatePickerButtonState extends State<FixedDatePickerButton> {
  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(now.year + 5), // 💡 允許選擇未來 5 年內的日期
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      widget.onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _selectDate(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '開始日期',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),

            Text(
              '${selectedDate.year}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.day.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------  固定記帳詳細選擇元件 (與周圍輸入框統一視覺版)  --------------
class FixedDetailSelection extends StatelessWidget {
  final String selectedFrequency; // 已選擇的時隔 ('每天', '每週', 'Monthly', '每年')
  final List<int> selectedValues; // 已選擇的數值列表 (例如 [1, 5, 20])
  final ValueChanged<List<int>> onChanged; // 選項變更時的回調
  final Color selectedColor; // 選中時的顏色

  const FixedDetailSelection({
    super.key,
    required this.selectedFrequency,
    required this.selectedValues,
    required this.onChanged,
    required this.selectedColor,
  });

  // 取得按鈕上要顯示的內文
  String _getDisplayText() {
    if (selectedFrequency.isEmpty) {
      return '細項選擇';
    }
    if (selectedFrequency == '每天') {
      return '每天執行';
    }
    if (selectedValues.isEmpty) {
      return ''; // 沒選時留空，依靠 InputBorder 的 label 顯示預設全部
    }
    if (selectedFrequency == '每週') {
      final weekDays = ['一', '二', '三', '四', '五', '六', '日'];
      return selectedValues.map((v) => '週${weekDays[v - 1]}').join(', ');
    } else if (selectedFrequency == '每月') {
      return selectedValues.map((v) => '$v 號').join(', ');
    } else {
      return selectedValues.map((v) => '$v 月').join(', ');
    }
  }

  // 跳出多選對話框
  void _showMultiSelectDialog(BuildContext context) {
    if (selectedFrequency.isEmpty || selectedFrequency == '每天') {
      return;
    }

    List<int> tempSelected = List<int>.from(selectedValues);

    late List<int> items;
    late String dialogTitle;

    if (selectedFrequency == '每週') {
      dialogTitle = '選擇每週重複日（可多選）';
      items = List.generate(7, (i) => i + 1);
    } else if (selectedFrequency == '每月') {
      dialogTitle = '選擇每月重複日期（可多選）';
      items = List.generate(31, (i) => i + 1);
    } else {
      dialogTitle = '選擇每年重複月份（可多選）';
      items = List.generate(12, (i) => i + 1);
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                dialogTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    // 💡 每排固定 7 個（如果是每週/每月，用 7 欄排列最像日曆、非常整齊！）
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8.0,
                          crossAxisSpacing: 6.0,
                          childAspectRatio: 1.1, // 控制按鈕長寬比
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSelected = tempSelected.contains(item);

                      return ChoiceChip(
                        showCheckmark: false,
                        labelPadding: EdgeInsets.zero,
                        padding: EdgeInsets.zero,
                        // 💡 如果是每週/每月，標籤文字可以簡化更乾淨（例如每月的「1號」簡化顯示「1」或「1號」）
                        label: Center(
                          child: Text(
                            selectedFrequency == '每週'
                                ? ['一', '二', '三', '四', '五', '六', '日'][item - 1]
                                : '$item',
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Colors.teal,
                        onSelected: (bool checked) {
                          setDialogState(() {
                            if (checked) {
                              tempSelected.add(item);
                            } else {
                              tempSelected.remove(item);
                            }
                            tempSelected.sort();
                          });
                        },
                      );
                    },
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('取消', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    onChanged(tempSelected);
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('確定'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDaily = selectedFrequency == '每天';
    final String text = _getDisplayText();

    return InkWell(
      onTap: () => _showMultiSelectDialog(context),
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        // 使用 InputDecorator 完全對齊周圍 TextField / Dropdown 的視覺框型
        decoration: InputDecoration(
          //labelText: '細項選擇',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          filled: true,
          fillColor: selectedColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: Colors.black),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: Colors.black45),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                isDaily ? '每天執行' : (text.isEmpty ? '預設全部' : text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ),
            if (!isDaily && selectedFrequency.isNotEmpty)
              const Icon(
                Icons.arrow_drop_down,
                color: Colors.black54,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

// --------------新增固定記帳按鈕功能--------------
Future<void> addAFixedAccount({
  required DateTime startDate,
  required String interval,
  List<int> selectedDetails = const [],
  required String type,
  required int amount,
  String name = '',
  int? remainingTimes,
}) async {
  await accountData.addFixedItem(
    startDate: startDate,
    interval: interval,
    selectedDetails: selectedDetails,
    type: type,
    name: name,
    amount: amount,
    remainingTimes: remainingTimes,
  );
}

// 🗑️ 刪除確認對話框
void _showDeleteFixedDialog(BuildContext context, String id) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('⚠️ 確定要刪除？'),
      content: const Text('刪除後將不再自動觸發此筆固定記帳。'),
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
            await accountData.deleteFixedItem(id);
            if (context.mounted) {
              showCustomSnackBar(context, message: '🧹 已刪除該筆固定記帳！');
            }
          },
          child: const Text('確定刪除'),
        ),
      ],
    ),
  );
}

// ✏️ 編輯對話框
void _showEditFixedDialog(BuildContext context, FixedTransactionItem item) {
  final nameController = TextEditingController(text: item.name);
  final amountController = TextEditingController(text: item.amount.toString());
  final timesController = TextEditingController(
    text: item.remainingTimes?.toString() ?? '',
  );

  String editCategory = item.type;
  String editInterval = item.interval;
  DateTime editStartDate = item.nextDueDate;
  List<int> editSelectedDetails = List<int>.from(item.selectedDetails);

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('✏️ 編輯固定記帳：${item.displayName}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. 類別選單
                  CategoryDropdown(
                    onCategorySelected: (cat) {
                      if (cat != null) setDialogState(() => editCategory = cat);
                    },
                  ),
                  const SizedBox(height: 12),

                  // 2. 名稱輸入
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: '名稱',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. 金額輸入
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '金額',
                      border: OutlineInputBorder(),
                      prefixText: '\$ ',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. 時隔選單
                  DropdownButtonFormField<String>(
                    initialValue:
                        ['每天', '每週', '每月', '每年'].contains(editInterval)
                        ? editInterval
                        : '每月',
                    decoration: const InputDecoration(
                      labelText: '時隔',
                      border: OutlineInputBorder(),
                    ),
                    items: ['每天', '每週', '每月', '每年'].map((val) {
                      return DropdownMenuItem(value: val, child: Text(val));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          editInterval = val;
                          editSelectedDetails.clear(); // 切換時隔清空細項
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // 5. 多選細項按鈕
                  FixedDetailSelection(
                    selectedFrequency: editInterval,
                    selectedValues: editSelectedDetails,
                    onChanged: (newVals) {
                      setDialogState(() => editSelectedDetails = newVals);
                    },
                    selectedColor: const Color.fromARGB(0, 255, 255, 255),
                  ),
                  const SizedBox(height: 12),

                  // 6. 重複次數
                  TextField(
                    controller: timesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '重複次數',
                      hintText: '預設無限',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 7. 開始/下次執行日期選擇
                  InkWell(
                    onTap: () async {
                      final DateTime now = DateTime.now();
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: editStartDate,
                        firstDate: DateTime(2026, 1, 1),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (picked != null) {
                        setDialogState(() => editStartDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '下次執行日期',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        '${editStartDate.year}/${editStartDate.month.toString().padLeft(2, '0')}/${editStartDate.day.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('取消', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
                onPressed: () async {
                  final newAmount =
                      int.tryParse(amountController.text) ?? item.amount;
                  final newName = nameController.text;
                  final newTimes = int.tryParse(timesController.text);

                  Navigator.pop(dialogContext);

                  // 刪除舊資料並寫入修改後的新資料
                  await accountData.deleteFixedItem(item.id);
                  await accountData.addFixedItem(
                    startDate: editStartDate,
                    interval: editInterval,
                    selectedDetails: editSelectedDetails,
                    type: editCategory,
                    name: newName,
                    amount: newAmount,
                    remainingTimes: newTimes,
                  );

                  if (context.mounted) {
                    showCustomSnackBar(context, message: '✅ 已成功更新固定記帳！');
                  }
                },
                child: const Text('儲存'),
              ),
            ],
          );
        },
      );
    },
  );
}

// 💡 點擊「查看全部」跳出的懸空彈窗
void _showAllFixedItemsDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // 讓高度自由延伸
    backgroundColor: Colors.transparent,
    builder: (modalContext) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.80,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📋 所有固定記帳項目',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(modalContext),
                ),
              ],
            ),

            Expanded(
              child: ListenableBuilder(
                listenable: accountData,
                builder: (context, child) {
                  if (accountData.fixedItems.isEmpty) {
                    return const Center(child: Text('目前沒有任何固定記帳紀錄 dOVOb'));
                  }

                  // 依日期排序
                  final allItems = List.from(accountData.fixedItems)
                    ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

                  return ListView.separated(
                    itemCount: allItems.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE0E0E0),
                    ),
                    itemBuilder: (context, index) {
                      final item = allItems[index];

                      // 保持你原本熟悉的 ListTile 樣式
                      return ListTile(
                        visualDensity: const VisualDensity(
                          vertical: -4.0,
                        ), // 保持相同的緊湊樣式
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${item.type} ${item.name.isNotEmpty ? "(${item.name})" : ""}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.interval} '
                          '${item.remainingTimes != null ? " / 剩餘：${item.remainingTimes} 次" : " / 無限次"}'
                          ' / 下次執行：${item.nextDueDate.year}/${item.nextDueDate.month.toString().padLeft(2, '0')}/${item.nextDueDate.day.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${item.isIncome ? "+" : "-"} \$${formatCompactNumber(item.amount)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: item.isIncome
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showEditFixedDialog(context, item),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showDeleteFixedDialog(context, item.id),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

enum HistoryFilterMode { today, specificMonth, specificYear, all }

// ==========================================
// 1. 單筆紀錄模型
// ==========================================
class TransactionItem {
  final String type;
  final int amount;
  final bool isIncome;
  final DateTime date;
  final String name;

  TransactionItem({
    required this.type,
    required this.amount,
    this.isIncome = false,
    required this.date,
    this.name = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'title': type,
      'amount': amount,
      'isIncome': isIncome,
      'date': date.toIso8601String(),
      'name': name,
    };
  }

  factory TransactionItem.fromMap(Map<dynamic, dynamic> map) {
    return TransactionItem(
      type: map['title'] ?? '',
      amount: map['amount'] ?? 0,
      isIncome: map['isIncome'] ?? false,
      date: DateTime.parse(map['date']),
      name: map['name'] ?? '',
    );
  }

  String get displayName => name.trim().isNotEmpty ? name : type;
}

// ==========================================
// 2. 固定記帳模型
// ==========================================
class FixedTransactionItem {
  final String id;
  DateTime nextDueDate;
  final String interval;
  final List<int> selectedDetails;
  final String type;
  final String name;
  final int amount;
  final bool isIncome;
  int? remainingTimes; // 💡 新增：剩餘次數 (null 代表無限次)

  FixedTransactionItem({
    required this.id,
    required this.nextDueDate,
    required this.interval,
    this.selectedDetails = const [],
    required this.type,
    required this.name,
    required this.amount,
    this.isIncome = false,
    this.remainingTimes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nextDueDate': nextDueDate.toIso8601String(),
      'interval': interval,
      'selectedDetails': selectedDetails,
      'title': type,
      'name': name,
      'amount': amount,
      'isIncome': isIncome,
      'remainingTimes': remainingTimes, // 👈
    };
  }

  factory FixedTransactionItem.fromMap(Map<dynamic, dynamic> map) {
    return FixedTransactionItem(
      id: map['id'] ?? '',
      nextDueDate: DateTime.parse(map['nextDueDate']),
      interval: map['interval'] ?? '每月',
      selectedDetails: map['selectedDetails'] != null? List<int>.from(map['selectedDetails']): [],
      type: map['title'] ?? '',
      name: map['name'] ?? '',
      amount: map['amount'] ?? 0,
      isIncome: map['isIncome'] ?? false,
      remainingTimes: map['remainingTimes'],
    );
  }
  String get displayName => name.trim().isNotEmpty ? name : type;
}

// ==========================================
// 3. 資料管家 (AccountData)
// ==========================================
class AccountData extends ChangeNotifier {
  Box? _box;
  Box? _fixedBox;

  List<TransactionItem> _items = [];
  final List<FixedTransactionItem> _fixedItems = [];

  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  List<TransactionItem> get items => _items;
  List<FixedTransactionItem> get fixedItems => _fixedItems;

  HistoryFilterMode filterMode = HistoryFilterMode.specificMonth;
  int filterYear = DateTime.now().year;
  int filterMonth = DateTime.now().month;

  HistoryFilterMode bookkeepingFilterMode = HistoryFilterMode.today;

  void setBookkeepingFilterMode(HistoryFilterMode mode) {
    bookkeepingFilterMode = mode;
    notifyListeners();
  }

  // 💡 3. 記帳頁面專用的 filtered 列表 (名稱統一為 bookkeepingFilteredItems)
  List<TransactionItem> get bookkeepingFilteredItems {
    if (_box == null || !_box!.isOpen) return [];
    final allList = _box!.values
        .map((e) => TransactionItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    final now = DateTime.now();

    switch (bookkeepingFilterMode) {
      case HistoryFilterMode.today:
        return allList
            .where(
              (i) =>
                  i.date.year == now.year &&
                  i.date.month == now.month &&
                  i.date.day == now.day,
            )
            .toList();
      case HistoryFilterMode.specificMonth:
        return allList
            .where((i) => i.date.year == now.year && i.date.month == now.month)
            .toList();
      case HistoryFilterMode.specificYear:
        return allList.where((i) => i.date.year == now.year).toList();
      case HistoryFilterMode.all:
        return allList;
    }
  }

  // 💡 4. 記帳頁面看板專用數字 (對齊 UI 的名稱)
  int get bookkeepingExpense => bookkeepingFilteredItems
      .where((i) => !i.isIncome)
      .fold(0, (sum, i) => sum + i.amount);

  int get bookkeepingIncome => bookkeepingFilteredItems
      .where((i) => i.isIncome)
      .fold(0, (sum, i) => sum + i.amount);

  int get bookkeepingBalance => bookkeepingIncome - bookkeepingExpense;

  List<TransactionItem> get filteredItems {
    if (_box == null || !_box!.isOpen) return [];
    final allList = _box!.values
        .map((e) => TransactionItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    final now = DateTime.now();
    List<TransactionItem> result;

    switch (filterMode) {
      case HistoryFilterMode.today:
        result = allList
            .where(
              (i) =>
                  i.date.year == now.year &&
                  i.date.month == now.month &&
                  i.date.day == now.day,
            )
            .toList();
        break;
      case HistoryFilterMode.specificMonth:
        result = allList
            .where(
              (i) => i.date.year == filterYear && i.date.month == filterMonth,
            )
            .toList();
        break;
      case HistoryFilterMode.specificYear:
        result = allList.where((i) => i.date.year == filterYear).toList();
        break;
      case HistoryFilterMode.all:
        result = allList;
        break;
    }
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  int get filteredExpense => filteredItems
      .where((i) => !i.isIncome)
      .fold(0, (sum, i) => sum + i.amount);
  int get filteredIncome => filteredItems
      .where((i) => i.isIncome)
      .fold(0, (sum, i) => sum + i.amount);
  int get filteredBalance => filteredIncome - filteredExpense;

  void setFilterMode(HistoryFilterMode mode) {
    filterMode = mode;
    notifyListeners();
  }

  // 💡 切換月份
  void changeMonth(int delta) {
    int nowYear = DateTime.now().year;
    DateTime updated = DateTime(filterYear, filterMonth + delta);

    // 限制年份不能小於 2026，也不能超過今年
    if (updated.year >= 2026 && updated.year <= nowYear) {
      filterYear = updated.year;
      filterMonth = updated.month;
      notifyListeners();
    }
  }

  // 💡 切換年份
  void changeYear(int delta) {
    int nowYear = DateTime.now().year;
    int targetYear = filterYear + delta;
    if (targetYear >= 2026 && targetYear <= nowYear) {
      filterYear = targetYear;
      notifyListeners();
    }
  }

  // 💡 設定篩選年月
  void setFilterDate(int year, int month) {
    final now = DateTime.now();
    int targetYear = year;
    int targetMonth = month;

    // 1. 年份邊界限制 (2026 ~ 今年)
    if (targetYear < 2026) targetYear = 2026;
    if (targetYear > now.year) targetYear = now.year;

    // 2. 換算成「總月數」來判斷是否超過當前年月
    int targetTotalMonths = targetYear * 12 + targetMonth;
    int nowTotalMonths = now.year * 12 + now.month;

    // 如果選的時間超過今天，自動退回當前月份
    if (targetTotalMonths > nowTotalMonths) {
      targetYear = now.year;
      targetMonth = now.month;
    }

    filterYear = targetYear;
    filterMonth = targetMonth;
    notifyListeners();
  }

  // 💡 開啟 Hive 資料庫並初始化
  Future<void> initHive() async {
    if (!Hive.isBoxOpen('transactions_box')) {
      _box = await Hive.openBox('transactions_box');
    } else {
      _box = Hive.box('transactions_box');
    }

    if (!Hive.isBoxOpen('fixed_transactions_box')) {
      _fixedBox = await Hive.openBox('fixed_transactions_box');
    } else {
      _fixedBox = Hive.box('fixed_transactions_box');
    }

    // 初始化時檢查今天是否更新過
    await checkAndExecuteFixedTransactions();
    await fetchMonthData(selectedYear, selectedMonth);
  }

  // 📂 撈出指定年月的資料
  Future<void> fetchMonthData(int year, int month) async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox('transactions_box');
    }

    selectedYear = year;
    selectedMonth = month;

    final rawList = _box!.values.toList();

    _items = rawList
        .map((e) => TransactionItem.fromMap(Map<String, dynamic>.from(e)))
        .where((item) => item.date.year == year && item.date.month == month)
        .toList();

    _items.sort((a, b) => b.date.compareTo(a.date));

    notifyListeners();
  }

  // 計算下一次日期
  DateTime _getNextDueDate(
    DateTime currentDate,
    String interval,
    List<int> selectedDetails,
  ) {
    if (selectedDetails.isEmpty || interval == '每天') {
      switch (interval) {
        case '每天':
          return currentDate.add(const Duration(days: 1));
        case '每週':
          return currentDate.add(const Duration(days: 7));
        case '每年':
          return DateTime(currentDate.year + 1, currentDate.month, currentDate.day);
        case '每月':
        default:
          return DateTime(currentDate.year, currentDate.month + 1, currentDate.day);
      }
    }

    if (interval == '每週') {
      for (int i = 1; i <= 7; i++) {
        DateTime next = currentDate.add(Duration(days: i));
        if (selectedDetails.contains(next.weekday)) {
          return next;
        }
      }
    } else if (interval == '每月') {
      DateTime candidate = currentDate.add(const Duration(days: 1));
      while (true) {
        if (selectedDetails.contains(candidate.day)) {
          return candidate;
        }
        candidate = candidate.add(const Duration(days: 1));
      }
    } else if (interval == '每年') {
      DateTime candidate = DateTime(currentDate.year, currentDate.month + 1, currentDate.day);
      while (true) {
        if (selectedDetails.contains(candidate.month)) {
          return candidate;
        }
        candidate = DateTime(candidate.year, candidate.month + 1, candidate.day);
      }
    }

    return currentDate.add(const Duration(days: 1));
  }

  // 🔄 檢查並執行固定記帳（判定最後更新時間）
  Future<void> checkAndExecuteFixedTransactions() async {
    if (_fixedBox == null || !_fixedBox!.isOpen) {
      _fixedBox = await Hive.openBox('fixed_transactions_box');
    }

    _loadFixedItemsList(); // 這會填滿 _fixedItems，頁面列表就能顯示了！

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day); // 今天 00:00:00

    final String? lastUpdatedStr = _fixedBox!.get('last_updated_at');
    DateTime? lastUpdatedAt;

    if (lastUpdatedStr != null) {
      lastUpdatedAt = DateTime.tryParse(lastUpdatedStr);
    }
    if (lastUpdatedAt != null && !lastUpdatedAt.isBefore(todayStart)) {
      notifyListeners();
      return;
    }

    final rawKeys = _fixedBox!.keys.toList();

    for (var key in rawKeys) {
      if (key == 'last_updated_at') continue;

      final rawData = _fixedBox!.get(key);
      if (rawData == null) continue;

      var fixed = FixedTransactionItem.fromMap(
        Map<String, dynamic>.from(rawData),
      );

      int loopCount = 0;
      while (!fixed.nextDueDate.isAfter(now) && loopCount < 365) {
        if (fixed.remainingTimes != null && fixed.remainingTimes! <= 0) {
          deleteFixedItem(fixed.id);
          break;
        }

        loopCount++;

        await addItem(
          fixed.type,
          fixed.amount,
          date: fixed.nextDueDate,
          name: fixed.name,
        );

        if (fixed.remainingTimes != null) {
          fixed.remainingTimes = fixed.remainingTimes! - 1;
        }

        fixed.nextDueDate = _getNextDueDate(fixed.nextDueDate, fixed.interval, fixed.selectedDetails);
      }

      if (fixed.remainingTimes != null && fixed.remainingTimes! <= 0) {
        await deleteFixedItem(fixed.id);
      } else {
        await _fixedBox!.put(fixed.id, fixed.toMap());
      }
    }

    await _fixedBox!.put('last_updated_at', now.toIso8601String());
    await _fixedBox!.flush();

    _loadFixedItemsList();
    notifyListeners();
  }

  // 讀取固定記帳清單至記憶體
  void _loadFixedItemsList() {
    final rawKeys = _fixedBox!.keys.toList();
    _fixedItems.clear();
    for (var key in rawKeys) {
      if (key == 'last_updated_at') continue;
      final rawData = _fixedBox!.get(key);
      if (rawData != null) {
        _fixedItems.add(
          FixedTransactionItem.fromMap(Map<String, dynamic>.from(rawData)),
        );
      }
    }
  }

  // 📌 新增固定記帳設定
  Future<void> addFixedItem({
    required DateTime startDate,
    required String interval,
    List<int> selectedDetails = const [],
    required String type,
    required String name,
    required int amount,
    int? remainingTimes,
  }) async {
    if (_fixedBox == null || !_fixedBox!.isOpen) {
      _fixedBox = await Hive.openBox('fixed_transactions_box');
    }

    final String id = DateTime.now().millisecondsSinceEpoch.toString();

    final newFixedItem = FixedTransactionItem(
      id: id,
      nextDueDate: startDate,
      interval: interval.isEmpty ? '每月' : interval,
      selectedDetails: selectedDetails,
      type: type,
      name: name,
      amount: amount,
      remainingTimes: remainingTimes,
    );

    await _fixedBox!.put(id, newFixedItem.toMap());
    await _fixedBox!.flush();

    await _fixedBox!.delete('last_updated_at');
    await checkAndExecuteFixedTransactions();

    notifyListeners();
  }

  // 🗑️ 1. 刪除單筆一般帳目
  Future<void> deleteItemByObject(TransactionItem targetItem) async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox('transactions_box');
    }

    final rawKeys = _box!.keys.toList();

    for (var key in rawKeys) {
      final map = _box!.get(key);
      if (map != null &&
          map['date'] == targetItem.date.toIso8601String() &&
          map['amount'] == targetItem.amount &&
          map['name'] == targetItem.name) {
        await _box!.delete(key);
        break;
      }
    }

    await _box!.flush();
    // 重新整理當前篩選條件下的資料
    notifyListeners();
  }

  // ✏️ 2. 更新單筆一般帳目
  Future<void> updateItem({
    required TransactionItem oldItem,
    required String newType,
    required String newName,
    required int newAmount,
    required DateTime newDate,
  }) async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox('transactions_box');
    }

    final bool isIncome = newType.contains('收入');
    final updatedItem = TransactionItem(
      type: newType,
      amount: newAmount,
      isIncome: isIncome,
      date: newDate,
      name: newName,
    );

    final rawKeys = _box!.keys.toList();
    for (var key in rawKeys) {
      final map = _box!.get(key);
      if (map != null &&
          map['date'] == oldItem.date.toIso8601String() &&
          map['amount'] == oldItem.amount &&
          map['name'] == oldItem.name) {
        await _box!.put(key, updatedItem.toMap());
        break;
      }
    }

    await _box!.flush();
    notifyListeners();
  }

  // 🗑️ 刪除固定記帳
  Future<void> deleteFixedItem(String id) async {
    if (_fixedBox == null || !_fixedBox!.isOpen) {
      _fixedBox = await Hive.openBox('fixed_transactions_box');
    }
    await _fixedBox!.delete(id);
    _fixedItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  // 💾 新增一筆一般帳
  Future<void> addItem(
    String type,
    int amount, {
    DateTime? date,
    String name = '',
  }) async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox('transactions_box');
    }

    final targetDate = date ?? DateTime.now();

    // 💡 在內部自動判斷類別是否包含「收入」
    final bool isIncome = type.contains('收入');

    final newItem = TransactionItem(
      type: type,
      amount: amount,
      isIncome: isIncome,
      date: targetDate,
      name: name,
    );

    await _box!.add(newItem.toMap());
    await _box!.flush();
    notifyListeners();
  }

  // 🧹 清除功能
  Future<void> clearAllData() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox('transactions_box');
    }
    if (_fixedBox == null || !_fixedBox!.isOpen) {
      _fixedBox = await Hive.openBox('fixed_transactions_box');
    }

    await _box!.clear();
    await _box!.flush();
    await _fixedBox!.clear();
    await _fixedBox!.flush();

    _items.clear();
    _fixedItems.clear();
    notifyListeners();
  }

  // 📊 計算當前篩選條件下的類別統計數據 (支出)
  Map<String, Map<String, dynamic>> getCategoryStats() {
    Map<String, Map<String, dynamic>> stats = {};

    // 1. 只過濾出支出項目
    final expenses = filteredItems.where((i) => !i.isIncome);

    // 2. 依照類別 (type) 進行加總與計數
    for (var item in expenses) {
      if (!stats.containsKey(item.type)) {
        stats[item.type] = {'amount': 0, 'count': 0};
      }
      stats[item.type]!['amount'] =
          (stats[item.type]!['amount'] as int) + item.amount;
      stats[item.type]!['count'] = (stats[item.type]!['count'] as int) + 1;
    }

    return stats;
  }
}

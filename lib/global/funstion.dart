import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'global.dart';

// 在主檔案全域建立一個管家實例
final accountData = AccountData();
final startRecordingYears = 2025;

//--------------functions--------------

//呼叫提示視窗函式
void showCustomSnackBar(
  BuildContext context, {
  required String message,
  Color backgroundColor = Colors.teal, // 預設背景色
  Duration duration = const Duration(seconds: 1), // 預設顯示 1 秒
  double bottomMargin = 80.0, // 離底部的距離
}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars() // 👈 1. 點擊多次時，立刻清除前一個，不卡佇列
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: backgroundColor,
        duration: duration, // 👈 2. 快進快出，時間可自訂
        behavior: SnackBarBehavior.floating, // 👈 3. 改為懸浮模式
        margin: EdgeInsets.only(
          bottom: bottomMargin, // 👈 4. 調整懸浮高度，避免遮擋按鈕
          left: 30,
          right: 30,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // 圓角質感
        ),
      ),
    );
}

// 💡 將大數字轉為 k / m 的顯示函式
String formatCompactNumber(num amount) {
  num absAmount = amount.abs(); // 取絕對值來判斷大小

  if (absAmount >= 1000000) {
    // 超過 100 萬顯示 m
    return '${(amount / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
  } else if (absAmount >= 1000) {
  // 💡 先乘 10 截斷小數點後再除以 10，達到無條件捨去的效果
  double truncated = ((amount / 1000) * 10).truncateToDouble() / 10;
  return '${truncated.toStringAsFixed(1).replaceAll('.0', '')}K';
}

  // 1000 以下保持原樣（加千分位）
  return amount.toString();
}

// 千分位符號
String formatNumber(num number) {
  return number.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]},',
  );
}

// 呼叫設定 onTap: () => CallSettingSheet.openSetting(context),
class CallSettingSheet {
  static void openSetting(BuildContext parentContext) {
    // 💡 1. 在跳出 Modal 之前，先用 parentContext 拿到 Provider 的 accountData
    final accountData = Provider.of<AccountData>(parentContext, listen: false);

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        // 💡 2. 將 accountData 傳遞給 component.dart 中的 settingSheet
        return settingSheet(bottomSheetContext, accountData);
      },
    );
  }
}

// 切換畫面 onTap: () => context.goTo(const ChartPage()),
extension NavigationExtension on BuildContext {
  void goTo(Widget page) {
    Navigator.pop(this); // 1. 先關閉 Drawer
    Navigator.push(
      this,
      MaterialPageRoute(builder: (_) => page), // 2. 跳轉到完整新頁面
    );
  }
}

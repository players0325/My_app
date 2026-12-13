import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:my_app/global/global.dart';
import 'package:my_app/BookkeepingPage/bookkeeping_component.dart';

class BookkeepingPage extends StatelessWidget {
  const BookkeepingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      appBar: const BookkeepingPageAppBar(),
      drawer: const PageDrawer(),
      body: const BookkeepingPageBody(),
    );
  }
}

//AppBar
class BookkeepingPageAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const BookkeepingPageAppBar({super.key});
  @override
  Widget build(BuildContext context) {
    return bookkeepingPageAppBar(context);
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

//body
class BookkeepingPageBody extends StatefulWidget {
  const BookkeepingPageBody({super.key});
  @override
  State<BookkeepingPageBody> createState() => _BookkeepingPageBodyState();
}

//body state
class _BookkeepingPageBodyState extends State<BookkeepingPageBody> {
  // 一般記帳變數
  String bookkeepingType = "";
  String bookkeepingName = "";
  int bookkeepingAmount = 0;
  DateTime bookkeepingDate = DateTime.now();
  int formKeyCounter = 0;

  // 固定記帳變數
  String fixedType = "";
  String fixedName = "";
  int fixedAmount = 0;
  DateTime fixedStartDate = DateTime.now();
  String fixedInterval = "";
  int? fixedTimes;
  int fixedKeyCounter = 0;

  List<int> fixedSelectedValues = [];

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###');

    return bookkeepingPageBody(
      context,
      formatter,
      // ----------------- 一般記帳 callbacks (6個) -----------------
      (selectedCat) => setState(() => bookkeepingType = selectedCat ?? ""),
      (nameStr) => setState(() => bookkeepingName = nameStr),
      (amountStr) =>
          setState(() => bookkeepingAmount = int.tryParse(amountStr) ?? 0),
      (selectedDate) => setState(() => bookkeepingDate = selectedDate),
      () async {
        if (bookkeepingType.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('⚠️ 請選擇類別！')));
          return;
        }
        if (bookkeepingAmount <= 0) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('⚠️ 請輸入正確的金額！')));
          return;
        }

        await addANewAccount(
          type: bookkeepingType,
          amount: bookkeepingAmount,
          customDate: bookkeepingDate,
          name: bookkeepingName,
        );

        setState(() {
          bookkeepingType = "";
          bookkeepingName = "";
          bookkeepingAmount = 0;
          bookkeepingDate = DateTime.now();
          formKeyCounter++;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('✅ 成功新增一筆紀錄！')));
        }
      },
      formKeyCounter,

      // ----------------- 固定記帳 callbacks -----------------
      (selectedCat) => setState(() => fixedType = selectedCat ?? ""), // 1. 類別
      (nameStr) => setState(() => fixedName = nameStr), // 2. 名稱
      (amountStr) =>
          setState(() => fixedAmount = int.tryParse(amountStr) ?? 0), // 3. 金額
      (selectedDate) => setState(() => fixedStartDate = selectedDate), // 4. 日期
      (intervalStr) => setState(() {
        fixedInterval = intervalStr ?? "每月";
        fixedSelectedValues.clear();
      }), // 5. 時隔
      (times) => setState(() => fixedTimes = times), // 6. 重複次數
      () async {
        // 7. 新增按鈕邏輯
        if (fixedType.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('⚠️ 請選擇固定記帳類別！')));
          return;
        }
        if (fixedAmount <= 0) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('⚠️ 請輸入正確的金額！')));
          return;
        }

        // 🔍【修正後的防呆檢查】同時比對「類別」、「名稱」與「金額」
        final isDuplicate = accountData.fixedItems.any(
          (item) =>
              item.type == fixedType &&
              item.name == fixedName &&
              item.amount == fixedAmount &&
              item.interval == fixedInterval,
        );

        if (isDuplicate) {
          // 顯示名稱或類別，讓提示訊息更清楚
          final displayName = fixedName.isNotEmpty ? fixedName : fixedType;

          final bool? shouldAdd = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('⚠️ 發現重複項目'),
              content: Text(
                '目前已經有「$displayName」(\$$fixedAmount) 的固定記帳設定，確定要重複新增嗎？',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('取消', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('仍要新增'),
                ),
              ],
            ),
          );

          if (shouldAdd != true) {
            return;
          }
        }

        // 真正寫入資料
        await addAFixedAccount(
          startDate: fixedStartDate,
          interval: fixedInterval,
          selectedDetails: fixedSelectedValues,
          type: fixedType,
          amount: fixedAmount,
          name: fixedName,
          remainingTimes: fixedTimes,
        );

        // 清空輸入欄位與重置狀態
        setState(() {
          fixedType = "";
          fixedName = "";
          fixedAmount = 0;
          fixedStartDate = DateTime.now();
          fixedInterval = "";
          fixedSelectedValues = [];
          fixedTimes = null;
          fixedKeyCounter++;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('✅ 成功新增固定記帳設定！')));
        }
      },
      fixedKeyCounter, // 8. Key// 7. Key
      fixedInterval,
      fixedSelectedValues,
      (newValues) => setState(() => fixedSelectedValues = newValues),
    );
  }
}

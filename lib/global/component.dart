import 'package:flutter/material.dart';

import 'global.dart';
import 'pages.dart';
import 'package:my_app/global/output/output.dart';

const commonPadding = EdgeInsets.all(10);
const commonMargin = EdgeInsets.symmetric(vertical: 5, horizontal: 10);
String selectedFormat = 'excel';

//title bar setting icon
Widget titleBarSetting(BuildContext context) => IconButton(
  icon: const Icon(Icons.settings),
  onPressed: () => CallSettingSheet.openSetting(context),
);

//=========================================================================setting sheet=========================================================================
// 💡 請確保 settingSheet 有加上 AccountData accountData 參數
Widget settingSheet(BuildContext context, AccountData accountData) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
    settingSheetTitle(context),
    const Divider(),
    settingSheetBody(context, accountData), // 傳遞給 body
  ],
);

//setting sheet title
Widget settingSheetTitle(BuildContext context) => Row(
  children: [
    const SizedBox(width: 8),
    const Align(
      child: Text(
        '⚙️ 設定',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    ),
    const Spacer(),
    IconButton(
      icon: const Icon(Icons.close),
      onPressed: () => Navigator.pop(context),
    ),
  ],
);

//setting sheet body
Widget settingSheetBody(
  BuildContext context,
  AccountData accountData,
) => ListView(
  shrinkWrap: true, // 根據裡面內容自動決定高度
  physics: const NeverScrollableScrollPhysics(), // 避免跟 Modal 拖拽手勢衝突
  children: [
    const ListTile(
      leading: Icon(Icons.palette_outlined),
      title: Text('主題顏色 (開發中...)'),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
    ),
    
    const ListTile(
      leading: Icon(Icons.notifications_none),
      title: Text('通知提醒 (開發中...)'),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
    ),
    /*
    const ListTile(
      leading: Icon(Icons.info_outline),
      title: Text('關於我們 (開發中...)'),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
    ),
    const Divider(),
    */
    StatefulBuilder(
      builder: (context, setState) {

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // 1. 左側圖示
              const Icon(Icons.download),
              const SizedBox(width: 12),

              // 2. 標題文字
              const Text('下載記帳', style: TextStyle(fontSize: 16)),

              const Spacer(), // 自動將後面的選單與按鈕推到最右邊

              const Text('格式：', style: TextStyle(fontSize: 16)),

              // 3. 格式選單
              DropdownButton<String>(
                value: selectedFormat,
                underline: const SizedBox(), // 隱藏底線
                items: const [
                  DropdownMenuItem(
                    value: 'excel',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.table_chart, color: Colors.green, size: 18),
                        SizedBox(width: 4),
                        Text('Excel'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'pdf',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.picture_as_pdf, color: Colors.red, size: 18),
                        SizedBox(width: 4),
                        Text('PDF'),
                      ],
                    ),
                  ),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedFormat = newValue;
                    });
                  }
                },
              ),

              const SizedBox(width: 8),

              // 4. 匯出按鈕
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onPressed: () async {
                  if (selectedFormat == 'excel') {
                    Navigator.pop(context); // 關閉 Setting Sheet
                    await ExportService.exportToExcel(accountData.items);
                  } else if (selectedFormat == 'pdf') {
                    Navigator.pop(context); // 關閉 Setting Sheet
                    await PdfExportService.exportToPdf(accountData.items);
                  }
                },
                child: const Text('匯出'),
              ),
            ],
          ),
        );
      },
    ),

    const SizedBox(height: 30),

    ElevatedButton(
      onPressed: () {
        // 💡 1. 點擊按鈕後，跳出二次確認對話框
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('⚠️ 確定要一鍵歸零？'),
            content: const Text('所有記帳紀錄將會被永久刪除，且無法復原喔！'),
            actions: [
              // 取消按鈕
              TextButton(
                onPressed: () => Navigator.pop(dialogContext), // 關閉對話框
                child: const Text('取消', style: TextStyle(color: Colors.grey)),
              ),
              // 確定歸零按鈕
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  // 關閉確認對話框
                  Navigator.pop(dialogContext);

                  // 執行歸零
                  await accountData.clearAllData();

                  if (context.mounted) {
                    // 關閉設定選單
                    Navigator.pop(context);

                    // 跳出提示訊息
                    showCustomSnackBar(context, message: '🧹 所有資料已成功歸零！');
                  }
                },
                child: const Text('確定刪除'),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      child: const Text('一鍵歸零'),
    ),

    const SizedBox(height: 10),
  ],
);

//=========================================================================page drawer=========================================================================
Widget pageDrawer(BuildContext context) => Drawer(
  width: MediaQuery.of(context).size.width * 0.60,
  child: Column(
    children: [
      pageDrawerTopContent(context), //上半部
      const Divider(), // 底部的質感分隔線
      pageDrawerBottomContent(context),
      const SizedBox(height: 25), // 留一點底邊距，避免貼太緊
    ],
  ),
);

//top
Widget pageDrawerTopContent(BuildContext context) => Expanded(
  child: ListView(
    padding: EdgeInsets.zero,
    children: [
      const DrawerHeader(
        decoration: BoxDecoration(color: Colors.blue),
        child: Center(
          child: Text(
            '歡迎使用',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ),

      /*
      ListTile(
        leading: const Icon(Icons.home),
        title: const Text('首頁 (開發中...)'),
        onTap: () {},
      ),
      
      Divider(),
      */
      const Padding(
        padding: EdgeInsets.only(left: 16, top: 12, bottom: 4),
        child: Row(
          children: [
            Icon(Icons.list_alt, color: Colors.grey, size: 20),
            SizedBox(width: 8),
            Text(
              '帳務管理',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
      ListTile(
        leading: const Icon(Icons.edit),
        title: const Text('記帳'),
        onTap: () => context.goTo(const BookkeepingPage()),
      ),
      ListTile(
        leading: const Icon(Icons.history),
        title: const Text('紀錄'),
        onTap: () => context.goTo(const HistoryPage()),
      ),
      ListTile(
        leading: const Icon(Icons.bar_chart),
        title: const Text('統計'),
        onTap: () => context.goTo(const StatisticsPage()),
      ),

      /*
      Divider(
        indent: 10, // 👈 左邊留白 40px
        endIndent: 10, // 👈 右邊留白 40px
        thickness: 1,
      ),

      const Padding(
        padding: EdgeInsets.only(left: 16, top: 8, bottom: 4),
        child: Row(
          children:[
            Icon(Icons.calendar_today, color: Colors.grey, size: 20),
            SizedBox(width: 8),
            Text(
              '生活工具',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
      ListTile(
        leading: const Icon(Icons.calendar_month),
        title: const Text('行事曆 (開發中...)'),
        onTap: () => {},
      ),
      */
    ],
  ),
);

//bottom
Widget pageDrawerBottomContent(BuildContext context) => ListTile(
  leading: const Icon(Icons.settings),
  title: const Text('設定'),
  onTap: () => CallSettingSheet.openSetting(context),
);

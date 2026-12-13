import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // 💡 判斷是否為網頁版
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  /// 匯出 Excel (.xlsx) 並開啟分享/下載視窗
  static Future<void> exportToExcel(List<dynamic> items) async {
    // 1. 建立 Excel 物件與工作表
    var excel = Excel.createExcel();
    const String sheetName = '記帳紀錄';
    Sheet sheetObject = excel[sheetName];
    excel.setDefaultSheet(sheetName);
    excel.delete('Sheet1'); // 💡 刪除預設的多餘空白工作表

    // 2. 建立標題列：精簡為 4 個欄位
    sheetObject.appendRow([
      TextCellValue('日期'),
      TextCellValue('類別'),
      TextCellValue('名稱'),
      TextCellValue('金額'),
    ]);

    // 清除 Emoji 圖示的輔助函式（若想在 Excel 保留 Emoji 可直接回傳 text）
    String cleanText(String text) {
      return text
          .replaceAll(RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s\-\_\(\)\/\.]+'), '')
          .trim();
    }

    // 3. 填入每筆記帳資料（✅ 已修正為正確的 item 屬性名稱）
    for (var item in items) {
      String dateStr =
          "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}";

      // ✅ 直接使用你原本模型的 item.isIncome、item.type、item.displayName
      int amountValue = item.amount.toInt();
      int finalAmount = item.isIncome ? amountValue : -amountValue;

      sheetObject.appendRow([
        TextCellValue(dateStr),
        TextCellValue(cleanText(item.type.toString())),
        TextCellValue(cleanText(item.displayName.toString())),
        IntCellValue(finalAmount), // 支出顯示負數（例如 -120），收入顯示正數
      ]);
    }

    final fileName = "記帳明細_${DateTime.now().millisecondsSinceEpoch}.xlsx";

    // 4. 依執行平台儲存與分享
    if (kIsWeb) {
      // 🌐 Web 網頁版：傳入 fileName 會自動觸發瀏覽器下載
      excel.save(fileName: fileName);
    } else {
      // 📱 手機 / 💻 桌面版：寫入暫存目錄並呼叫系統分享
      final fileBytes = excel.save();
      if (fileBytes != null) {
        final directory = await getTemporaryDirectory();
        final filePath = "${directory.path}/$fileName";
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);

        await Share.shareXFiles([XFile(filePath)], text: '這是您的記帳 Excel 檔案');
      }
    }
  }
}
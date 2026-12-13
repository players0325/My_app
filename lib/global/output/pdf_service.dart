import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

// 引用你的 TransactionItem 模型
import 'package:my_app/global/global.dart';

class PdfExportService {
  static Future<void> exportToPdf(List<TransactionItem> items) async {
    final pdf = pw.Document();

    // 💡 載入 Google 思源黑體中文字型（避免中文顯示成亂碼）
    final font = await PdfGoogleFonts.notoSansTCRegular();
    final boldFont = await PdfGoogleFonts.notoSansTCBold();

    final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
    final NumberFormat currencyFormatter = NumberFormat('#,##0');

    // 計算總收入、總支出與結餘
    final totalIncome = items
        .where((item) => item.isIncome)
        .fold<int>(0, (sum, item) => sum + item.amount);
    final totalExpense = items
        .where((item) => !item.isIncome)
        .fold<int>(0, (sum, item) => sum + item.amount);
    final netBalance = totalIncome - totalExpense;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // 標題區塊
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '個人記帳明細報表',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 22,
                      color: PdfColors.blue900,
                    ),
                  ),
                  pw.Text(
                    '匯出日期：${dateFormatter.format(DateTime.now())}',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // 統計卡片
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                _buildSummaryCard(
                  '總收入',
                  '+\$${currencyFormatter.format(totalIncome)}',
                  PdfColors.green700,
                  font,
                  boldFont,
                ),
                _buildSummaryCard(
                  '總支出',
                  '-\$${currencyFormatter.format(totalExpense)}',
                  PdfColors.red700,
                  font,
                  boldFont,
                ),
                _buildSummaryCard(
                  '結餘',
                  '${netBalance >= 0 ? '+' : ''}\$${currencyFormatter.format(netBalance)}',
                  netBalance >= 0 ? PdfColors.blue700 : PdfColors.red700,
                  font,
                  boldFont,
                ),
              ],
            ),
            pw.SizedBox(height: 20),

            // 明細表格
            pw.TableHelper.fromTextArray(
              context: context,
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(
                font: boldFont,
                fontSize: 10,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blueGrey800,
              ),
              cellStyle: pw.TextStyle(font: font, fontSize: 9),
              headers: ['日期', '類別', '名稱 / 備註', '金額'],
              data: items.map((item) {
                final amountPrefix = item.isIncome ? '+' : '-';

                // 💡 清除字串裡非中英文、數字、標點符號的 Emoji 圖示，並去掉多餘空白
                String cleanText(String text) {
                  return text
                      .replaceAll(
                        RegExp(r'[^\u4e00-\u9fa5a-zA-Z0-9\s\-\_\(\)\/\.]+'),
                        '',
                      )
                      .trim();
                }

                return [
                  dateFormatter.format(item.date),
                  cleanText(item.type), // 👈 原本是 item.type，改用 cleanText 濾掉圖示
                  cleanText(
                    item.displayName,
                  ), // 👈 原本是 item.displayName，一併濾掉（若名稱沒填會帶入類別）
                  '$amountPrefix\$${currencyFormatter.format(item.amount)}',
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    // 💡 呼叫 Printing 分享面板
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: '記帳明細_${dateFormatter.format(DateTime.now())}.pdf',
    );
  }

  static pw.Widget _buildSummaryCard(
    String title,
    String value,
    PdfColor valueColor,
    pw.Font font,
    pw.Font boldFont,
  ) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        color: PdfColors.grey50,
      ),
      child: pw.Column(
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              font: font,
              fontSize: 10,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

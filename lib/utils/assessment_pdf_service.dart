import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Xuất kết quả của MỘT bài đánh giá hướng nghiệp ra file PDF.
/// Dùng font Noto Sans (có đủ dấu tiếng Việt) tải qua gói `printing`.
class AssessmentPdfService {
  static Future<void> exportAssessmentResult({
    required String userName,
    required String title,
    required String dateLabel,
    required Map<String, dynamic> result,
  }) async {
    final regular = await PdfGoogleFonts.notoSansRegular();
    final bold = await PdfGoogleFonts.notoSansBold();

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    final majors = result['recommendedMajors'] is List
        ? result['recommendedMajors'] as List
        : <dynamic>[];
    final strengths = _strList(result['strengths']);
    final improvements = _strList(result['improvementAreas']);

    final personality = result['personalityScores'] is Map
        ? Map<String, dynamic>.from(result['personalityScores'] as Map)
        : <String, dynamic>{};
    final holland = result['hollandScores'] is Map
        ? Map<String, dynamic>.from(result['hollandScores'] as Map)
        : <String, dynamic>{};
    final normalizedHolland = holland['normalizedScores'] is Map
        ? Map<String, dynamic>.from(holland['normalizedScores'] as Map)
        : <String, dynamic>{};

    final pillars = <List<String>>[
      if (personality['mbtiType'] != null)
        ['Tính cách', personality['mbtiType'].toString()],
      if (holland['topCode'] != null)
        ['Mã Holland', holland['topCode'].toString()],
      if (result['languageScore'] != null)
        ['Ngoại ngữ', '${_fmt(result['languageScore'])}/100'],
      if (result['profileScore'] != null)
        ['Học tập', '${_fmt(result['profileScore'])}/100'],
      if (result['careerScore'] != null)
        ['Cơ hội nghề nghiệp', '${_fmt(result['careerScore'])}/100'],
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Trang ${ctx.pageNumber}/${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (ctx) => [
          pw.Text(
            'KẾT QUẢ ĐÁNH GIÁ HƯỚNG NGHIỆP',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 4),
          pw.Text(
            'Người làm bài: $userName'
            '${dateLabel.isNotEmpty ? '   |   Thời gian: $dateLabel' : ''}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.Divider(color: PdfColors.grey400),

          if (result['fitScore'] != null) ...[
            pw.SizedBox(height: 6),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                children: [
                  pw.Text(
                    '${_fmt(result['fitScore'])}%',
                    style: pw.TextStyle(
                      fontSize: 30,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green800,
                    ),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Mức độ phù hợp tổng thể',
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if (result['fitLevel'] != null)
                          pw.Text(
                            result['fitLevel'].toString(),
                            style: const pw.TextStyle(fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (pillars.isNotEmpty) ...[
            _heading('Kết quả theo từng trụ cột'),
            pw.Wrap(
              spacing: 8,
              runSpacing: 6,
              children: pillars
                  .map(
                    (p) => pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey400),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Text(
                        '${p[0]}: ${p[1]}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],

          if (normalizedHolland.isNotEmpty) ...[
            _heading('Điểm sở thích Holland'),
            ...normalizedHolland.entries.map((e) {
              final v = double.tryParse(e.value.toString());
              if (v == null) return pw.SizedBox();
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: 24,
                      child: pw.Text(
                        e.key,
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Row(
                        children: [
                          if (v.round().clamp(0, 100).toInt() > 0)
                            pw.Expanded(
                              flex: v.round().clamp(0, 100).toInt(),
                              child: pw.Container(
                                height: 8,
                                color: PdfColors.amber700,
                              ),
                            ),
                          if (v.round().clamp(0, 100).toInt() < 100)
                            pw.Expanded(
                              flex: 100 - v.round().clamp(0, 100).toInt(),
                              child: pw.Container(
                                height: 8,
                                color: PdfColors.grey200,
                              ),
                            ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.SizedBox(
                      width: 34,
                      child: pw.Text(
                        '${v.round()}%',
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          if (majors.isNotEmpty) ...[
            _heading('Ngành học được gợi ý'),
            ...majors.map((m) => m is Map ? _majorBlock(m) : pw.SizedBox()),
          ],

          if (strengths.isNotEmpty) ...[
            _heading('Điểm mạnh'),
            ...strengths.map(_bullet),
          ],
          if (improvements.isNotEmpty) ...[
            _heading('Có thể phát triển'),
            ...improvements.map(_bullet),
          ],
          if (result['actionRecommendation'] != null) ...[
            _heading('Định hướng tiếp theo'),
            pw.Text(
              result['actionRecommendation'].toString(),
              style: const pw.TextStyle(fontSize: 11, lineSpacing: 3),
            ),
          ],

          pw.SizedBox(height: 18),
          pw.Text(
            'Lưu ý: kết quả là gợi ý dựa trên câu trả lời tại thời điểm làm bài, '
            'mang tính tham khảo và không phải kết luận về khả năng của bạn.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: _fileName(dateLabel));
  }

  // ---------- thành phần giao diện PDF ----------

  static pw.Widget _heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.blueGrey800,
      ),
    ),
  );

  static pw.Widget _bullet(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('•  ', style: const pw.TextStyle(fontSize: 11)),
        pw.Expanded(
          child: pw.Text(text, style: const pw.TextStyle(fontSize: 11)),
        ),
      ],
    ),
  );

  static pw.Widget _majorBlock(Map major) {
    final name =
        major['majorName']?.toString() ??
        major['name']?.toString() ??
        'Ngành học';
    final schools = major['suggestedSchools'] is List
        ? (major['suggestedSchools'] as List)
              .map((s) => s is Map ? s['universityName']?.toString() : null)
              .whereType<String>()
              .take(3)
              .toList()
        : <String>[];
    final careerPaths = _strList(major['careerPaths']);
    final related = _strList(major['relatedMajors']);
    final components = major['componentScores'] is Map
        ? Map<String, dynamic>.from(major['componentScores'] as Map)
        : <String, dynamic>{};

    final detailStyle = const pw.TextStyle(
      fontSize: 10,
      color: PdfColors.grey800,
    );

    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  name,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              if (major['fitScore'] != null)
                pw.Text(
                  '${_fmt(major['fitScore'])}%',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green800,
                  ),
                ),
            ],
          ),
          if (major['category'] != null)
            pw.Text('Lĩnh vực: ${major['category']}', style: detailStyle),
          if (components.isNotEmpty)
            pw.Text(
              components.entries
                  .where((e) => e.value != null)
                  .map((e) => '${e.key}: ${_fmt(e.value)}/100')
                  .join('   '),
              style: detailStyle,
            ),
          if (schools.isNotEmpty)
            pw.Text('Trường gợi ý: ${schools.join(', ')}', style: detailStyle),
          if (careerPaths.isNotEmpty)
            pw.Text(
              'Vị trí nghề nghiệp: ${careerPaths.join(', ')}',
              style: detailStyle,
            ),
          if (related.isNotEmpty)
            pw.Text(
              'Ngành liên quan: ${related.join(', ')}',
              style: detailStyle,
            ),
        ],
      ),
    );
  }

  // ---------- tiện ích ----------

  static List<String> _strList(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : <String>[];

  static String _fmt(dynamic v) {
    if (v is num) {
      return v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
    }
    return v.toString();
  }

  static String _fileName(String dateLabel) {
    final safe = dateLabel.replaceAll(RegExp(r'[^0-9]'), '');
    return safe.isEmpty ? 'ket-qua-danh-gia.pdf' : 'ket-qua-danh-gia-$safe.pdf';
  }
}

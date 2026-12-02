import 'package:flutter_test/flutter_test.dart';
import 'package:shared_utils/shared_utils.dart';

import 'card_samples.dart';

/// يختبر نوع البطاقة وفورماتها معاً على أرقام الاختبار المنشورة، ثمّ أطراف
/// المديات، ثمّ سلوك الحقل: الكتابة والحذف من الوسط واللصق وتغيّر النوع.
void main() {
  /// نوع الرقم كما يسمّيه الكشف، و«» إن لم يُعرف. يفشل إن طابق نوعين.
  String typeOf(String number) {
    final List<CreditCardType> types = detectCCType(number);
    expect(types.length, lessThanOrEqualTo(1), reason: '$number ← $types');
    return types.isEmpty ? '' : types.single.type;
  }

  bool luhn(String number) {
    int sum = 0;
    for (int i = 0; i < number.length; i++) {
      int digit = int.parse(number[number.length - 1 - i]);
      if (i.isOdd) digit = digit > 4 ? digit * 2 - 9 : digit * 2;
      sum += digit;
    }
    return sum % 10 == 0;
  }

  TextEditingValue edit(TextEditingValue from, String text, int cursor) =>
      CardNumberFormatter().formatEditUpdate(
        from,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: cursor),
        ),
      );

  /// لصقٌ في حقلٍ فارغ: المؤشّر آخر النصّ الملصوق.
  TextEditingValue paste(String text) =>
      edit(TextEditingValue.empty, text, text.length);

  /// كتابة [char] عند المؤشّر الحاليّ.
  TextEditingValue typeChar(TextEditingValue value, String char) {
    final int at = value.selection.baseOffset < 0
        ? value.text.length
        : value.selection.baseOffset;
    return edit(
      value,
      value.text.replaceRange(at, at, char),
      at + char.length,
    );
  }

  /// النصّ والمؤشّر «|» في موضعه.
  String shown(TextEditingValue v) =>
      v.text.replaceRange(v.selection.baseOffset, v.selection.baseOffset, '|');

  /// قيمةٌ من نصٍّ فيه «|» موضعَ المؤشّر.
  TextEditingValue at(String marked) => TextEditingValue(
    text: marked.replaceAll('|', ''),
    selection: TextSelection.collapsed(offset: marked.indexOf('|')),
  );

  /// مفتاح الحذف عند المؤشّر «|».
  String backspace(String marked) {
    final TextEditingValue v = at(marked);
    final int i = v.selection.baseOffset;
    return shown(edit(v, v.text.replaceRange(i - 1, i, ''), i - 1));
  }

  String insert(String marked, String text) =>
      shown(typeChar(at(marked), text));

  group('أرقام الاختبار المنشورة', () {
    test('الجدول كبير وغير مكرَّر، وفيه كلُّ نوعٍ وكلُّ مصدر', () {
      expect(cardSamples.length, greaterThanOrEqualTo(350));
      expect(
        cardSamples.map((CardSample s) => s.$2).toSet().length,
        cardSamples.length,
      );
      expect(cardSamples.map((CardSample s) => s.$3).toSet(), <String>{
        '',
        'visa',
        'mastercard',
        'american_express',
        'diners_club',
        'discover',
        'jcb',
      });
      expect(
        cardSamples.map((CardSample s) => s.$1).toSet(),
        hasLength(8),
      );
    });

    for (final (String source, String number, String type, String formatted)
        in cardSamples) {
      test('$source $number ← ${type.isEmpty ? 'بلا نوع' : type}', () {
        expect(luhn(number), isTrue, reason: 'Luhn');
        expect(typeOf(number), type);
        expect(formatCardNumber(number), formatted);

        // لصقاً: كما هو، وبشرطات، وبمسافاتٍ غير فاصلة، وبالأرقام الهندية العربية.
        final String fours = number.replaceAllMapped(
          RegExp('.{4}(?=.)'),
          (Match m) => '${m[0]}-',
        );
        final String arabic = String.fromCharCodes(
          number.codeUnits.map((int c) => c - 0x30 + 0x0660),
        );
        for (final String raw in <String>[
          number,
          fours,
          fours.replaceAll('-', ' '),
          fours.replaceAll('-', ' '),
          ' ‎$number‎ ',
          arabic,
        ]) {
          final TextEditingValue pasted = paste(raw);
          expect(pasted.text, formatted, reason: raw);
          expect(pasted.selection.baseOffset, formatted.length, reason: raw);
        }

        // كتابةً خانةً خانة: المؤشّر دائماً في الآخر، والنتيجة نفسها.
        TextEditingValue typed = TextEditingValue.empty;
        for (final String digit in number.split('')) {
          typed = typeChar(typed, digit);
          expect(typed.selection.baseOffset, typed.text.length);
        }
        expect(typed.text, formatted);

        // ثمّ حذفاً إلى الفراغ: كلُّ ضغطةٍ تحذف خانةً واحدة.
        for (int left = number.length - 1; left >= 0; left--) {
          typed = edit(
            typed,
            typed.text.substring(0, typed.text.length - 1),
            typed.text.length - 1,
          );
          expect(typed.text, formatCardNumber(number.substring(0, left)));
          expect(typed.selection.baseOffset, typed.text.length);
        }
        // ما يُرسَل من الحقل المنسَّق يعطي النوع نفسه.
        expect(typeOf(formatted), type);
      });
    }
  });

  group('أطراف المديات: ما قبل الأول، والأول، والأخير، وما بعده', () {
    // (ما قبل الأول ونوعه، الأول، الأخير، ما بعد الأخير ونوعه، نوع المدى).
    const List<(String, String, String, String, String, String, String)>
    edges = <(String, String, String, String, String, String, String)>[
      ('3999', 'diners_club', '4000', '4999', '5000', '', 'visa'),
      ('5099', '', '5100', '5599', '5600', '', 'mastercard'),
      ('2220', '', '2221', '2720', '2721', '', 'mastercard'),
      ('3399', '', '3400', '3499', '3500', '', 'american_express'),
      (
        '3699',
        'diners_club',
        '3700',
        '3799',
        '3800',
        'diners_club',
        'american_express',
      ),
      ('2999', '', '3000', '3059', '3060', '', 'diners_club'),
      ('3094', 'jcb', '3095', '3095', '3096', 'jcb', 'diners_club'),
      ('3599', '', '3600', '3699', '3700', 'american_express', 'diners_club'),
      ('3799', 'american_express', '3800', '3999', '4000', 'visa', 'diners_club'),
      ('6010', '', '6011', '6011', '6012', '', 'discover'),
      ('6439', '', '6440', '6589', '6590', '', 'discover'),
      ('3087', '', '3088', '3094', '3095', 'diners_club', 'jcb'),
      ('3095', 'diners_club', '3096', '3102', '3103', '', 'jcb'),
      ('3111', '', '3112', '3120', '3121', '', 'jcb'),
      ('3157', '', '3158', '3159', '3160', '', 'jcb'),
      ('3336', '', '3337', '3349', '3350', '', 'jcb'),
      ('3527', '', '3528', '3589', '3590', '', 'jcb'),
    ];

    for (final (
          String before,
          String beforeType,
          String first,
          String last,
          String after,
          String afterType,
          String type,
        )
        in edges) {
      test('$type: $first–$last', () {
        for (final String fill in <String>['0', '9']) {
          String full(String prefix) => prefix.padRight(16, fill);
          expect(typeOf(full(before)), beforeType, reason: 'قبل $first');
          expect(typeOf(full(first)), type, reason: first);
          expect(typeOf(full(last)), type, reason: last);
          expect(typeOf(full(after)), afterType, reason: 'بعد $last');
          // والبادئة الرباعيّة وحدها تكفي للحسم.
          expect(typeOf(first), type);
          expect(typeOf(last), type);
        }
      });
    }

    test('كلُّ بادئةٍ رباعيّة: الفورمات يتبع نوعها عند 14 و15 و16 و19 خانة', () {
      for (int i = 0; i < 10000; i++) {
        final String prefix = i.toString().padLeft(4, '0');
        final String type = typeOf(prefix);
        for (final int length in <int>[14, 15, 16, 19]) {
          final List<int> expected = switch ((type, length)) {
            ('american_express', 14) => <int>[4, 6, 4],
            ('american_express', 15) => <int>[4, 6, 5],
            ('american_express', 16) => <int>[4, 6, 5, 1],
            ('american_express', _) => <int>[4, 6, 5, 4],
            ('diners_club', 14) => <int>[4, 6, 4],
            (_, 14) => <int>[4, 4, 4, 2],
            (_, 15) => <int>[4, 4, 4, 3],
            (_, 16) => <int>[4, 4, 4, 4],
            _ => <int>[4, 4, 4, 4, 3],
          };
          expect(
            formatCardNumber(
              prefix.padRight(length, '0'),
            ).split('  ').map((String g) => g.length).toList(),
            expected,
            reason: '$prefix ×$length',
          );
        }
      }
    });
  });

  group('البادئات القصيرة', () {
    test('تُجمَّع أربعاً حتى يُحسم النوع، ولا فاصل في الآخر', () {
      expect(formatCardNumber(''), '');
      expect(formatCardNumber('3'), '3');
      expect(formatCardNumber('37'), '37');
      expect(formatCardNumber('3782'), '3782');
      expect(formatCardNumber('37828'), '3782  8');
      expect(formatCardNumber('3782822463'), '3782  822463');
      expect(formatCardNumber('37828224631'), '3782  822463  1');
      expect(formatCardNumber('3622720627'), '3622  720627');
      expect(formatCardNumber('36227206271'), '3622  720627  1');
      expect(formatCardNumber('41111'), '4111  1');
      expect(formatCardNumber('4111111111'), '4111  1111  11');
    });

    test('3 و30 و35 و6 و22 لا تحسم نوعاً', () {
      for (final String p in <String>['3', '30', '35', '6', '60', '64', '22', '5']) {
        expect(typeOf(p), '', reason: p);
      }
      for (final (String p, String type) in <(String, String)>[
        ('4', 'visa'),
        ('51', 'mastercard'),
        ('23', 'mastercard'),
        ('34', 'american_express'),
        ('37', 'american_express'),
        ('300', 'diners_club'),
        ('36', 'diners_club'),
        ('38', 'diners_club'),
        ('644', 'discover'),
        ('6011', 'discover'),
        ('3528', 'jcb'),
        ('353', 'jcb'),
      ]) {
        expect(typeOf(p), type, reason: p);
      }
    });
  });

  group('الحقل: المؤشّر', () {
    test('داينرز 14 ← 15 يعيد التجميع والمؤشّر في الآخر، والحذف يرجعه', () {
      expect(insert('3056  930902  5904|', '1'), '3056  9309  0259  041|');
      expect(backspace('3056  9309  0259  041|'), '3056  930902  5904|');
    });

    test('داينرز: إدراجٌ في الوسط يعيد التجميع والمؤشّر بعد الخانة نفسها', () {
      expect(insert('3056  930|902  5904', '7'), '3056  9307|  9025  904');
      expect(backspace('3056  9307|  9025  904'), '3056  930|902  5904');
    });

    test('الحذف من الوسط: أمريكان إكسبريس وفيزا', () {
      expect(backspace('3782  8224|63  10005'), '3782  822|631  0005');
      expect(backspace('3782  822463|  10005'), '3782  82246|1  0005');
      expect(backspace('4111  11|11  1111  1111'), '4111  1|111  1111  111');
      expect(backspace('4|111  1111  1111  1111'), '|1111  1111  1111  111');
    });

    test('حذف مسافةٍ من الفاصل لا يحذف خانة، والمؤشّر ينتقل قبل الفاصل', () {
      expect(backspace('3782  |822463  10005'), '3782|  822463  10005');
      expect(backspace('3782  822463  |10005'), '3782  822463|  10005');
      expect(backspace('3782  822463|  10005'), '3782  82246|1  0005');
    });

    test('تغيّر النوع بتعديل البادئة: التجميع يتبعه والمؤشّر لا يقفز', () {
      // 47… فيزا ← 37… أمريكان إكسبريس، ثمّ رجوعاً.
      expect(insert('|7828  2246  3100  05', '3'), '3|782  822463  10005');
      expect(backspace('3|782  822463  10005'), '|7828  2246  3100  05');
      expect(insert('|7828  2246  3100  05', '4'), '4|782  8224  6310  005');
    });

    test('استبدال رقمٍ كاملٍ بآخر من نوعٍ مختلف', () {
      final TextEditingValue amex = paste('378282246310005');
      final TextEditingValue visa = edit(amex, '4111111111111111', 16);
      expect(shown(visa), '4111  1111  1111  1111|');
      expect(shown(edit(visa, '36227206271667', 14)), '3622  720627  1667|');
    });

    test('لصقٌ في الوسط: المؤشّر بعد آخر خانةٍ ملصوقة', () {
      expect(insert('3782|05', '822463100'), '3782  822463  100|05');
      expect(insert('41|11', '11-11 11'), '4111  1111|  11');
    });

    test('الإدراج في أوّل كلِّ مجموعةٍ وآخرها، في كلِّ نوع', () {
      for (final String number in <String>[
        '378282246310005',
        '36227206271667',
        '3056930009020004',
        '4242424242424242',
        '6011201559638046790',
      ]) {
        for (int i = 0; i <= number.length; i++) {
          // رقمٌ بلا الخانة i، ثمّ تُكتب في موضعها.
          if (i == number.length) continue;
          final String without = number.replaceRange(i, i + 1, '');
          final TextEditingValue from = edit(
            TextEditingValue.empty,
            without,
            i,
          );
          final TextEditingValue typed = typeChar(from, number[i]);
          expect(typed.text, formatCardNumber(number), reason: '$number@$i');
          expect(
            typed.text
                .substring(0, typed.selection.baseOffset)
                .replaceAll(' ', ''),
            number.substring(0, i + 1),
            reason: '$number@$i',
          );
          expect(
            typed.text[typed.selection.baseOffset - 1],
            number[i],
            reason: 'المؤشّر لاصقٌ بالخانة لا بعد الفاصل',
          );
        }
      }
    });

    test('الأرقام الهندية العربية والفارسية كتابةً، والمؤشّر صحيح', () {
      expect(insert('3782|', '٨'), '3782  8|');
      expect(insert('37|22', '۸'), '378|2  2');
      expect(paste('٣٧٨٢٨٢٢٤٦٣١٠٠٠٥').text, '3782  822463  10005');
      expect(paste('۳۷۸۲۸۲۲۴۶۳۱۰۰۰۵').text, '3782  822463  10005');
    });

    test('الفواصل اللاتينية تُحذف ولا تقدّم المؤشّر', () {
      final TextEditingValue v = edit(
        TextEditingValue.empty,
        '4111,1111,11111111',
        10, // بعد ثماني خانات وفاصلتين
      );
      expect(shown(v), '4111  1111|  1111  1111');
    });

    test('حدودٌ لا ترمي: بلا تحديد، وبلا أرقام، وتأليفٌ باقٍ', () {
      expect(
        CardNumberFormatter()
            .formatEditUpdate(
              TextEditingValue.empty,
              const TextEditingValue(text: '378282246310005'),
            )
            .selection
            .baseOffset,
        '3782  822463  10005'.length,
      );
      expect(shown(paste('abc - ')), '|');
      final TextEditingValue composing = CardNumberFormatter().formatEditUpdate(
        const TextEditingValue(text: '4'),
        const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
          composing: TextRange(start: 0, end: 0),
        ),
      );
      expect(composing.text, '');
      expect(composing.composing, TextRange.empty);
    });
  });

  group('formatCardNumber للمعاينة', () {
    test('يملأ الناقص بالنقاط بحسب النوع', () {
      String preview(String digits, int length) =>
          formatCardNumber(digits, length: length, separator: ' ');
      expect(preview('', 16), '•••• •••• •••• ••••');
      expect(preview('3782', 15), '3782 •••••• •••••');
      expect(preview('36', 14), '36•• •••••• ••••');
      expect(preview('305693000902000', 15), '3056 9300 0902 000');
      expect(preview('4111', 16), '4111 •••• •••• ••••');
      expect(preview('6011201559638046790', 19), '6011 2015 5963 8046 790');
      expect(preview('4111111111111111', 4), '4111');
      expect(formatCardNumber('', length: 0), '');
      expect(
        formatCardNumber('', length: 16, separator: ' ', placeholder: '#'),
        '#### #### #### ####',
      );
    });

    test('أطول بطاقةٍ (19 خانة) تسعها 27 محرفاً في كلِّ نوع', () {
      for (final String prefix in <String>['4', '51', '37', '36', '6011', '3528', '']) {
        expect(
          formatCardNumber(prefix, length: 19).length,
          lessThanOrEqualTo(27),
          reason: prefix,
        );
      }
    });
  });
}

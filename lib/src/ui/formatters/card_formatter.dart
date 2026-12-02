import 'package:flutter/services.dart';

import '../../utils/credit_card_type.dart';
import 'number_formatter.dart';

/// رقم البطاقة مجمَّعاً **بحسب نوعها** — الدالة الوحيدة للتجميع: يستعملها
/// [CardNumberFormatter] في الحقل، وتستعملها معاينة البطاقة في التطبيقات.
///
/// * أمريكان إكسبريس: 4-6-5.
/// * داينرز كلوب حتى 14 خانة: 4-6-4، وما زاد 4-4-4-4-3.
/// * غيرهما، وما لم يُعرف نوعه (ومنه مدى): 4-4-4-4-3.
///
/// النوع من [detectCCType]، وكلُّ بادئاته تُحسم عند الخانة الرابعة، فلا يتغيّر
/// التجميع بعدها بسبب النوع. وما زاد على طول النوع **لا يُقصّ** بل يُكمَل
/// بمجموعاتٍ من أربع: القصّ الصامت يُخفي عن المستخدم أنّ رقمه خطأ.
///
/// [length] عدد الخانات المعروضة للمعاينة: الناقص منها يُملأ بـ[placeholder]
/// والزائد يُترك. وبلا [length] تُعرض الخانات المكتوبة وحدها. و[cardNumber]
/// يُقبل بأيّ فواصل وبالأرقام الهندية العربية، ولا يرمي أبداً.
///
/// ```dart
/// formatCardNumber('378282246310005'); // 3782  822463  10005
/// formatCardNumber('3782', length: 15, separator: ' '); // 3782 •••••• •••••
/// ```
String formatCardNumber(
  String cardNumber, {
  String separator = '  ',
  int? length,
  String placeholder = '•',
}) {
  final String digits = convertArabicToEnglishNumbers(
    cardNumber,
  ).replaceAll(_nonDigits, '');
  final int total = length ?? digits.length;
  final List<int> groups = _cardGroups(digits, total);

  final StringBuffer buffer = StringBuffer();
  int group = 0;
  int groupEnd = groups.first;
  for (int i = 0; i < total; i++) {
    if (i == groupEnd) {
      buffer.write(separator);
      group++;
      groupEnd += group < groups.length ? groups[group] : 4;
    }
    buffer.write(i < digits.length ? digits[i] : placeholder);
  }
  return buffer.toString();
}

/// أطوال المجموعات الأولى لرقمٍ من [total] خانة، وما بعدها أربعٌ أربع.
List<int> _cardGroups(String digits, int total) {
  final List<CreditCardType> types = detectCCType(digits);
  if (types.contains(CreditCardType.americanExpress())) {
    return const <int>[4, 6, 5];
  }
  if (types.contains(CreditCardType.dinersClub()) && total <= 14) {
    return const <int>[4, 6, 4];
  }
  return const <int>[4];
}

final RegExp _nonDigits = RegExp(r'\D');

/// منسّق لأرقام البطاقات، يجمّعها بحسب نوعها بـ[formatCardNumber] وبمسافتين
/// فاصلاً.
class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // الحارس الوحيد هو خلوّ النصّ من الأرقام. الحارس القديم (`baseOffset == 0`)
    // كان يُعيد `newValue` خاماً فيُهمل التحويل والتجميع معاً: يبقى
    // رقمٌ هنديّ-عربيّ بلا تحويل ثم يسقط لاحقاً في تصفية `\D`، وتبقى
    // المسافات في غير مواضعها بعد الحذف من أوّل الحقل.
    final String formatted = formatCardNumber(newValue.text);
    if (formatted.isEmpty) {
      // قيمة جديدة لا `newValue`: تُولد بـ composing فارغ، فلا يبقى مدى
      // تأليفٍ يشير إلى نصٍّ لم يعد موجوداً.
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // موضع المؤشّر يُحسب بعدد الأرقام التي تسبقه لا بطول النصّ المنسّق:
    // تثبيته عند النهاية كان يقذفه إلى آخر البطاقة بعد كلّ ضغطة، فيتعذّر
    // تصحيح خانةٍ في المنتصف (كلّ backspace يأكل آخر رقمٍ لا المقصود).
    final int baseOffset = newValue.selection.baseOffset;
    final int offset = baseOffset < 0
        ? formatted.length
        : _offsetAfterDigits(
            formatted,
            _countDigits(newValue.text, baseOffset),
          );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  /// عدد الأرقام الواقعة قبل الإزاحة [end] في النصّ **الخام** [text]. الجزء
  /// يُحوَّل وحده لأنّ التحويل يحذف فواصل الآلاف: عدُّه على النصّ المحوَّل
  /// بإزاحة النصّ الخام كان يقدّم المؤشّر خانةً لكلّ فاصلةٍ قبله.
  int _countDigits(String text, int end) => convertArabicToEnglishNumbers(
    text.substring(0, end > text.length ? text.length : end),
  ).replaceAll(_nonDigits, '').length;

  /// الإزاحة في النصّ المنسّق مباشرةً بعد الرقم رقم [digitCount].
  /// نقف قبل فاصل المسافتين لا بعده، كي يحذف backspace رقماً لا مسافة.
  int _offsetAfterDigits(String formatted, int digitCount) {
    if (digitCount <= 0) return 0;
    int seen = 0;
    for (int i = 0; i < formatted.length; i++) {
      if (_isDigit(formatted.codeUnitAt(i))) {
        seen++;
        if (seen == digitCount) return i + 1;
      }
    }
    return formatted.length;
  }

  bool _isDigit(int codeUnit) => codeUnit >= 0x30 && codeUnit <= 0x39;
}

/// منسق لتاريخ انتهاء البطاقة (MM/YY)
class CardExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final converted = convertArabicToEnglishNumbers(newValue.text);

    // اتجاه التعديل: التنسيق وحده لا يميّز الإدراج من الحذف، فيُعيد بناء
    // '/' بعد رقمَي الشهر حتى حين يحذفها المستخدم.
    final isDeleting = newValue.text.length < oldValue.text.length;

    // إزالة أي محارف غير رقمية
    final digitsOnly = converted.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      // قيمة جديدة لا `copyWith`: الأخير يحتفظ بـ composing القديم، فيبقى
      // مدى التأليف مشيراً إلى نصٍّ صار فارغاً ويفشل تأكيد فلاتر
      // ('has an invalid non-empty composing range') مع لوحات IME.
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    String processed = digitsOnly;

    // معالجة الشهر
    if (digitsOnly.length == 1) {
      final firstDigit = int.parse(digitsOnly);
      if (firstDigit >= 2 && firstDigit <= 9) {
        processed = '0$digitsOnly';
      }
    } else if (digitsOnly.length >= 2) {
      final month = int.parse(digitsOnly.substring(0, 2));
      if (month > 12 || month == 0) {
        return oldValue;
      }
    }

    // حد أقصى 4 أرقام (MM/YY)
    if (processed.length > 4) {
      processed = processed.substring(0, 4);
    }

    final formatted = _formatExpiry(processed, isDeleting: isDeleting);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatExpiry(String digits, {bool isDeleting = false}) {
    if (digits.length < 2) return digits;

    // عند الحذف لا نُعيد إلحاق '/' برقمَي الشهر وحدهما، وإلّا عاد النصّ
    // كما كان ('12/' ← backspace ← '12' ← '12/') فعلِق المستخدم بلا
    // طريقةٍ لتصحيح شهرٍ أدخله خطأً.
    if (digits.length == 2 && isDeleting) return digits;

    final month = digits.substring(0, 2);
    final year = digits.substring(2);

    return '$month/$year';
  }
}

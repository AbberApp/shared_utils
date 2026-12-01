// التطبيقات تكتب `CreditCardType.visa()` بلا const، وعلى ذلك يُختبر هنا. ولا
// يُكتب `const CreditCardType.visa()` أصلاً: المُنشئان factory لا const، كي لا
// تُطلق عليهما `prefer_const_constructors` المفعّلة في التطبيقات.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_utils/shared_utils.dart';

/// اختبار `detectCCType` و`CreditCardType` — البديل المحلّيّ لحزمة
/// `credit_card_type_detector`.
///
/// يحرس ثلاثة أمور: **تطابقَ التواقيع** مع الحزمة كي لا يُمسّ سطرٌ في
/// `payment_helper.dart`، و**صحّةَ `contains`** بمساواة القيمة، و**المديين
/// بأطرافهما** — فخطأٌ بخانةٍ يوجّه بطاقةً إلى بوّابةٍ لا تقبلها فتُرفض.
void main() {
  final CreditCardType visa = CreditCardType.visa();
  final CreditCardType mastercard = CreditCardType.mastercard();

  /// ما تفعله التطبيقات بعد فحص مدى، حرفياً من `payment_helper.dart`.
  String brandOf(String cardNumber) {
    final String sanitizedNumber = cardNumber.replaceAll(RegExp(r'\s+|-'), '');
    final List<CreditCardType> types = detectCCType(sanitizedNumber);
    if (types.contains(CreditCardType.visa())) return 'VISA';
    if (types.contains(CreditCardType.mastercard())) return 'MASTER';
    if (types.contains(CreditCardType.americanExpress())) return 'AMEX';
    if (types.contains(CreditCardType.dinersClub())) return 'DINERS';
    if (types.contains(CreditCardType.discover())) return 'DISCOVER';
    if (types.contains(CreditCardType.jcb())) return 'JCB';
    return '';
  }

  group('تواقيع الحزمة — لا يجوز أن تنحرف', () {
    test('detectCCType دالّةٌ عليا تأخذ String وتُرجع List<CreditCardType>', () {
      // إسنادٌ إلى نوعٍ صريح: لو تغيّر التوقيع لما صُرّف هذا الملفّ.
      final List<CreditCardType> Function(String) detect = detectCCType;
      expect(detect('4111111111111111'), <CreditCardType>[visa]);
    });

    test('كلُّ مُنشئٍ يعيد نسخةً واحدة، و type بقيمة الحزمة نفسها', () {
      expect(identical(CreditCardType.visa(), visa), isTrue);
      expect(identical(CreditCardType.mastercard(), mastercard), isTrue);
      expect(visa.type, 'visa');
      expect(mastercard.type, 'mastercard');
      expect(visa.toString(), 'CreditCardType.visa()');
      expect(mastercard.toString(), 'CreditCardType.mastercard()');
    });
  });

  group('المساواة بالقيمة — عليها يقوم contains', () {
    test('استدعاءان مستقلّان متساويان، وفي Set عنصرٌ واحد', () {
      final CreditCardType a = CreditCardType.visa();
      final CreditCardType b = CreditCardType.visa();
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(<CreditCardType>{a, b, visa}, hasLength(1));
    });

    test('فيزا لا تساوي ماستركارد', () {
      expect(visa == mastercard, isFalse);
      expect(mastercard == visa, isFalse);
    });

    test('types.contains(CreditCardType.visa()) كما تكتبه التطبيقات', () {
      final List<CreditCardType> types = detectCCType('4242424242424242');
      expect(types.contains(CreditCardType.visa()), isTrue);
      expect(types.contains(CreditCardType.mastercard()), isFalse);
    });
  });

  group('أرقام الاختبار المنشورة', () {
    test('فيزا', () {
      for (final String n in <String>[
        '4242424242424242',
        '4111111111111111',
        '4012888888881881',
        '4000056655665556',
        '4222222222222', // ثلاث عشرة خانة
      ]) {
        expect(detectCCType(n), <CreditCardType>[visa], reason: n);
      }
    });

    test('ماستركارد — السلسلة 5 والسلسلة 2', () {
      for (final String n in <String>[
        '5555555555554444',
        '5200828282828210',
        '5105105105105100',
        '5454545454545454',
        '2223003122003222',
      ]) {
        expect(detectCCType(n), <CreditCardType>[mastercard], reason: n);
      }
    });

    test('أمريكان إكسبريس: 34 و37 وحدهما', () {
      final CreditCardType amex = CreditCardType.americanExpress();
      expect(identical(CreditCardType.americanExpress(), amex), isTrue);
      expect(amex.type, 'american_express');
      for (final String n in <String>[
        '378282246310005',
        '371449635398431',
        '376253059827197',
        '340000000000009',
      ]) {
        expect(detectCCType(n), <CreditCardType>[amex], reason: n);
        expect(brandOf(n), 'AMEX', reason: n);
      }
      for (final String n in <String>['35000000', '33000000', '37000000']) {
        expect(detectCCType(n), isNot(contains(CreditCardType.dinersClub())), reason: n);
      }
      expect(detectCCType('35000000'), isEmpty);
    });

    test('داينرز كلوب: 300–305 و3095 و36 و38–39', () {
      final CreditCardType diners = CreditCardType.dinersClub();
      expect(identical(CreditCardType.dinersClub(), diners), isTrue);
      expect(diners.type, 'diners_club');
      expect(diners.toString(), 'CreditCardType.diners_club()');
      for (final String n in <String>[
        '30000633943679', // نتورك: بطاقة الاختبار مع 3DS (14 خانة)
        '36744639013680', // نتورك: بلا 3DS (14 خانة)
        '3056930009020004', // 16 خانة
        '36227206271667',
        '30500000000000002', // 305 بـ17 خانة
        '3095000000000000',
        '3800000000000006',
        '3999999999999999994', // 19 خانة
      ]) {
        expect(detectCCType(n), <CreditCardType>[diners], reason: n);
        expect(brandOf(n), 'DINERS', reason: n);
      }
    });

    test('جيران داينرز من JCB وأطراف مدياتها ليست داينرز', () {
      for (final String n in <String>[
        '3060000000000000', // 306: خارج 300–305
        '3088000000000000', // JCB
        '3094000000000000', // JCB
        '3096000000000000', // JCB
        '3102000000000000', // JCB
        '3700000000000000', // أمريكان إكسبريس
        '3500000000000000',
      ]) {
        expect(
          detectCCType(n),
          isNot(contains(CreditCardType.dinersClub())),
          reason: n,
        );
        expect(brandOf(n), isNot('DINERS'), reason: n);
      }
    });

    test('ديسكفر: 6011 و644–658، من 16 إلى 19 خانة', () {
      final CreditCardType discover = CreditCardType.discover();
      expect(identical(CreditCardType.discover(), discover), isTrue);
      expect(discover.type, 'discover');
      expect(discover.toString(), 'CreditCardType.discover()');
      for (final String n in <String>[
        '6011431633657912', // نتورك: بطاقة الاختبار بلا 3DS (16 خانة)
        '6011111111111117',
        '6011000990139424',
        '6445644564456445',
        '6500000000000002',
        '6589000000000006', // آخر مدى الجدول الرسمي
        '65800000000000005', // 17 خانة
        '6011000000000000001', // 19 خانة
      ]) {
        expect(detectCCType(n), <CreditCardType>[discover], reason: n);
        expect(brandOf(n), 'DISCOVER', reason: n);
      }
    });

    test('أطراف مديات ديسكفر وبطاقة نتورك 6018 ليست ديسكفر', () {
      for (final String n in <String>[
        '6018533132741635', // نتورك: بطاقة الاختبار مع 3DS، خارج المديات الرسمية
        '6590000000000000', // 659: في الحزمة الأصلية، لا في الجدول الرسمي
        '6599999999999999',
        '6010999999999999',
        '6012000000000000',
        '6439999999999999',
        '6200000000000005', // UnionPay
      ]) {
        expect(detectCCType(n), isEmpty, reason: n);
        expect(brandOf(n), '', reason: n);
      }
    });

    test('جي سي بي: المديات الستّة بطرفيها، من 16 إلى 19 خانة', () {
      final CreditCardType jcb = CreditCardType.jcb();
      expect(identical(CreditCardType.jcb(), jcb), isTrue);
      expect(jcb.type, 'jcb');
      expect(jcb.toString(), 'CreditCardType.jcb()');
      for (final String n in <String>[
        '3528249999991755', // نتورك: بطاقة الاختبار (16 خانة)
        '3530111333300000',
        '3088000000000000',
        '3094999999999999',
        '3096000000000000',
        '3102999999999999',
        '3112000000000000',
        '3120999999999999',
        '3158000000000000',
        '3159999999999999',
        '3337000000000000',
        '3349999999999999',
        '3528000000000000',
        '3589999999999999', // آخر مدى الجدول الرسمي
        '35280000000000000', // 17 خانة
        '308800000000000000', // 18 خانة
        '3589000000000000001', // 19 خانة
      ]) {
        expect(detectCCType(n), <CreditCardType>[jcb], reason: n);
        expect(brandOf(n), 'JCB', reason: n);
      }
    });

    test('جيران مديات جي سي بي ومدياها القديمان ليست جي سي بي', () {
      for (final String n in <String>[
        '3087999999999999',
        '3103000000000000',
        '3111999999999999',
        '3121000000000000',
        '3157999999999999',
        '3160000000000000',
        '3336999999999999',
        '3350000000000000',
        '3527999999999999',
        '3590000000000000',
        '213100000000000', // 2131: في الحزمة الأصلية (15 خانة)، لا في الجدول الرسمي
        '180000000000000', // 1800: كذلك
      ]) {
        expect(detectCCType(n), isEmpty, reason: n);
        expect(brandOf(n), '', reason: n);
      }
      // 3095 بين المديين الأوّلين لداينرز.
      expect(detectCCType('3095000000000000'), <CreditCardType>[
        CreditCardType.dinersClub(),
      ]);
    });

    test('العلامات الأخرى ← قائمةٌ فارغة، فتُرجع التطبيقات «»', () {
      for (final String n in <String>[
        '6200000000000005', // UnionPay
      ]) {
        expect(detectCCType(n), isEmpty, reason: n);
        expect(brandOf(n), '', reason: n);
      }
    });
  });

  group('أطراف مدى ماستركارد: 51–55 و2221–2720', () {
    test('السلسلة 2: 2220 لا، 2221 نعم، 2720 نعم، 2721 لا', () {
      expect(detectCCType('2220999999999999'), isEmpty);
      expect(detectCCType('2221000000000000'), <CreditCardType>[mastercard]);
      expect(detectCCType('2720999999999999'), <CreditCardType>[mastercard]);
      expect(detectCCType('2721000000000000'), isEmpty);
    });

    test('السلسلة 5: 50 لا، 51 نعم، 55 نعم، 56 لا', () {
      expect(detectCCType('5099999999999999'), isEmpty);
      expect(detectCCType('5100000000000000'), <CreditCardType>[mastercard]);
      expect(detectCCType('5599999999999999'), <CreditCardType>[mastercard]);
      expect(detectCCType('5600000000000000'), isEmpty);
    });

    test('كلُّ بادئةٍ رباعيّة: فيزا تبدأ بـ4، وماستركارد في مدييه، ولا علامتان', () {
      for (int i = 0; i < 10000; i++) {
        final String prefix = i.toString().padLeft(4, '0');
        final int two = i ~/ 100;
        final bool isVisa = prefix.startsWith('4');
        final bool isMastercard =
            (two >= 51 && two <= 55) || (i >= 2221 && i <= 2720);
        final bool isAmex = two == 34 || two == 37;
        final int three = i ~/ 10;
        final bool isDiners =
            (three >= 300 && three <= 305) ||
            i == 3095 ||
            two == 36 ||
            two == 38 ||
            two == 39;
        final bool isDiscover = i == 6011 || (three >= 644 && three <= 658);
        final bool isJcb =
            (i >= 3088 && i <= 3094) ||
            (i >= 3096 && i <= 3102) ||
            (i >= 3112 && i <= 3120) ||
            (i >= 3158 && i <= 3159) ||
            (i >= 3337 && i <= 3349) ||
            (i >= 3528 && i <= 3589);
        expect(
          detectCCType(prefix),
          <CreditCardType>[
            if (isVisa) visa,
            if (isMastercard) mastercard,
            if (isAmex) CreditCardType.americanExpress(),
            if (isDiners) CreditCardType.dinersClub(),
            if (isDiscover) CreditCardType.discover(),
            if (isJcb) CreditCardType.jcb(),
          ],
          reason: prefix,
        );
      }
    });

    test('البادئة القصيرة تُطابق إن حسمت العلامة أيّاً كان ما يليها — كالحزمة', () {
      expect(detectCCType('4'), <CreditCardType>[visa]);
      expect(detectCCType('23'), <CreditCardType>[mastercard]); // 2300–2399
      expect(detectCCType('223'), <CreditCardType>[mastercard]);
      expect(detectCCType('271'), <CreditCardType>[mastercard]);
      expect(detectCCType('5'), isEmpty); // 50 و56 خارجه
      expect(detectCCType('22'), isEmpty); // 2220 خارجه
      expect(detectCCType('222'), isEmpty);
      expect(detectCCType('27'), isEmpty); // 2721 خارجه
      expect(detectCCType('272'), isEmpty);
      // داينرز: «36» تحسمها، و«30» و«309» لا (306–309 خارج 300–305، و3090 خارج 3095).
      expect(detectCCType('36'), <CreditCardType>[CreditCardType.dinersClub()]);
      expect(detectCCType('305'), <CreditCardType>[CreditCardType.dinersClub()]);
      expect(detectCCType('3'), isEmpty);
      expect(detectCCType('30'), isEmpty);
      expect(detectCCType('309'), isEmpty);
      // ديسكفر: «6011» و«645» و«658» تحسمها، و«6» و«60» و«601» و«64» و«65» لا
      // (6010 خارج 6011، و640–643 خارج 644، و659 خارج 658).
      expect(detectCCType('6011'), <CreditCardType>[CreditCardType.discover()]);
      expect(detectCCType('645'), <CreditCardType>[CreditCardType.discover()]);
      expect(detectCCType('658'), <CreditCardType>[CreditCardType.discover()]);
      expect(detectCCType('6'), isEmpty);
      expect(detectCCType('60'), isEmpty);
      expect(detectCCType('601'), isEmpty);
      expect(detectCCType('64'), isEmpty);
      expect(detectCCType('65'), isEmpty);
      expect(detectCCType('659'), isEmpty);
      // جي سي بي: «3528» و«353» و«358» و«3088» و«334» و«3158» تحسمها، و«35» لا
      // (3500–3527 ليست جي سي بي)، ولا «352» ولا «359» ولا «31» ولا «333» ولا «315».
      expect(detectCCType('3528'), <CreditCardType>[CreditCardType.jcb()]);
      expect(detectCCType('353'), <CreditCardType>[CreditCardType.jcb()]);
      expect(detectCCType('358'), <CreditCardType>[CreditCardType.jcb()]);
      expect(detectCCType('3088'), <CreditCardType>[CreditCardType.jcb()]);
      expect(detectCCType('334'), <CreditCardType>[CreditCardType.jcb()]);
      expect(detectCCType('3158'), <CreditCardType>[CreditCardType.jcb()]);
      expect(detectCCType('35'), isEmpty);
      expect(detectCCType('352'), isEmpty);
      expect(detectCCType('359'), isEmpty);
      expect(detectCCType('31'), isEmpty);
      expect(detectCCType('333'), isEmpty);
      expect(detectCCType('315'), isEmpty);
    });
  });

  group('تطبيع الرقم', () {
    test('المسافات والشرطات تُحذف أينما وقعت', () {
      for (final String n in <String>[
        '4111 1111 1111 1111',
        '4111-1111-1111-1111',
        '4111 - 1111 - 1111 - 1111',
        '  4111111111111111  ', // مسافتان في الآخر: كانت الحزمة تُفلت الثانية
        '4111\t1111\n1111 1111', // جدولة وسطرٌ ومسافةٌ غير فاصلة
      ]) {
        expect(detectCCType(n), <CreditCardType>[visa], reason: '«$n»');
      }
      expect(detectCCType('5555 5555-5555 4444'), <CreditCardType>[mastercard]);
    });

    test('النصّ الفارغ — أو ما ليس فيه إلّا فواصل — قائمةٌ فارغة بلا رمي', () {
      // كانت الحزمة تُرجع العلامات كلّها هنا، فيُصنَّف الحقل الفارغ فيزا.
      for (final String n in <String>['', ' ', '   ', '-', '- -']) {
        expect(detectCCType(n), isEmpty, reason: '«$n»');
        expect(brandOf(n), '', reason: '«$n»');
      }
    });

    test('غير الرقميّ قائمةٌ فارغة بلا رمي', () {
      for (final String n in <String>[
        'abcd',
        '4111a111',
        'a4111111',
        '+4111111111111111',
        '4111.1111',
        '4111_1111',
        '٤١١١١١١١١١١١١١١١', // خاناتٌ عربيّة — كالحزمة
        '411111١١',
      ]) {
        expect(detectCCType(n), isEmpty, reason: '«$n»');
      }
    });

    test('رقمٌ طويلٌ جدّاً لا يرمي: المقارنة نصّيّة لا int.parse', () {
      expect(detectCCType('4${'0' * 500}'), <CreditCardType>[visa]);
      expect(detectCCType('2720${'9' * 500}'), <CreditCardType>[mastercard]);
    });
  });

  group('مسار التطبيقات كما هو', () {
    test('ستّ إلى ثماني خانات من حقلٍ منسَّق بالمسافات', () {
      // الحقل لا يستدعي الكشف قبل ستّ خانات، ويقصّ ما بعد الثامنة.
      expect(brandOf('424242'), 'VISA');
      expect(brandOf('4242 4242'), 'VISA');
      expect(brandOf('555555'), 'MASTER');
      expect(brandOf('2223 0031'), 'MASTER');
      expect(brandOf('222099'), '');
      expect(brandOf('272100'), '');
      expect(brandOf('378282'), 'AMEX');
      expect(brandOf('3782 8224'), 'AMEX');
      expect(brandOf('300006'), 'DINERS');
      expect(brandOf('3674 4639'), 'DINERS');
      expect(brandOf('3095 0000'), 'DINERS');
      expect(brandOf('3088 0000'), 'JCB');
      expect(brandOf('352824'), 'JCB');
      expect(brandOf('3528 2499'), 'JCB');
      expect(brandOf('3349 9999'), 'JCB');
      expect(brandOf('3527 9999'), '');
      expect(brandOf('3590 0000'), '');
      expect(brandOf('601143'), 'DISCOVER');
      expect(brandOf('6011 4316'), 'DISCOVER');
      expect(brandOf('6445 6445'), 'DISCOVER');
      expect(brandOf('6018 5331'), '');
      expect(brandOf('6590 0000'), '');
    });
  });
}

## 4.8.3

* feat(cards): `detectCCType` يعرف **داينرز كلوب** (`CreditCardType.dinersClub()`، المعرّف `diners_club`): المديات
  300–305 و36 و38–39 كما في الحزمة الأصلية، ومعها **3095** من جدول Discover الرسمي (2026). وجيرانها من JCB
  (3088–3094 و3096–3102) خارجها. التطبيقات تقبلها على نتورك.
* fix(cards): اسم أمريكان إكسبريس صار **`CreditCardType.americanExpress()`** كما في الحزمة الأصلية؛ `amex()` في
  4.8.2 كان خطأً (لا اسم بها في الحزمة). **كسرٌ:** يُحدَّث سطره في `payment_helper.dart` في منام وعبر بفرعيه،
  وهما المستهلكان الوحيدان.

## 4.8.2

* feat(cards): `detectCCType` يعرف **أمريكان إكسبريس** (`CreditCardType.amex()`، البادئتان 34 و37) بجانب فيزا
  وماستركارد — التطبيقات تقبلها على نتورك. الاسم والمعرّف كما في الحزمة الأصلية (`american_express`).

## 4.8.1

* chore(sdk): قيد Dart صار `^3.14.0` (من `^3.13.0`) بـ`dart migrate --target-sdk=3.14.0` — بلا تعديل في الكود؛
  التطبيقات كلّها على Flutter 3.50.1 / Dart 3.14.0.

## 4.8.0

* chore(deps): **كلّ التبعيات المباشرة على أحدث إصدار** (Flutter 3.50.1 / Dart 3.14.0).
* fix(deps): `connectivity_plus` عاد إلى ^7.3.1 كما ينصّ تعليقه — رفعُه إلى ^7.3.2 في
  «تحديث الإصدارات» (800155f) كان رجوعاً يُفشل حلّ تبعيات كلّ تطبيق فيه `geolocator`
  (مسكني): `geolocator_linux` 0.2.6 و`geoclue` 0.1.1 يثبّتان dbus ^0.7.3 (البلاغ
  Baseflow/flutter-geolocator#1824 مفتوح). و^7.3.1 لا يمنع 7.3.2 حيث يسعها المحلِّل.
  - `image_cropper` ^13.0.0 ← **^14.0.0** (كبير): لا تغيير في الواجهة — كسرُه الوحيد رفعُ
    حدّ Dart إلى ^3.11، ومعه في iOS تبعية `FlutterFramework` لـ SPM التي يطلبها فلاتر
    3.41+. `ImagePickerManager.cropImage` كما هي.
  - حدودٌ دنيا رُفعت إلى المحلول: `sentry_flutter` ^10.6.0، `bloc` ^9.2.2،
    `file_picker` ^13.4.1، `fluttertoast` ^10.0.3، `flutter_svg` ^2.5.0،
    `hive_ce_flutter` ^2.6.0، `flutter_dotenv` ^6.0.2، `material_ui` ^1.11.1.
  - `hive_ce_flutter` 2.6.0 يحسب مجاميع التحقّق بـ zlib عبر خطّاف بناء (native assets):
    على iOS وأندرويد يربط `zlib` النظام ديناميكياً، فلا كود C يُترجَم ولا يُضاف إلى
    التطبيقات (يُترجَم على ويندوز وحده).
  - ⚠️ باقٍ دون الأحدث لأنّ غيرنا يقيّده: `cross_file` 0.3.5+5 (0.4.0 —
    `file_picker` 13.4.1 و`share_plus` 13.3.1 و`image_picker`/`file_selector` على
    ^0.3.x)، و`xml` 7.0.1 (7.1.0 — `vector_graphics_compiler` 1.3.7 يثبّت `<=7.0.1`)،
    و`material_color_utilities` 0.13.0 و`test_api` 0.7.14 (يثبّتهما SDK فلاتر).

## 4.7.0

* fix(sentry): **توقّفات iOS الكاذبة لم تعد تملأ اللوحة.** قيس على `flutter-abber`
  و`flutter-manam` و`wisal` في 2026-11-22: لا توقّفَ واحداً فيه إطارٌ من كودنا إلّا
  واحد؛ والباقي صنفان:
  - **طوال المكالمة (٣٠٩–٥٦٧ ث):** تبدأ بعد ثوانٍ من فتح شاشة المكالمة، والخيط
    الرئيسيّ خاملٌ في `mach_msg`. مستشعر القرب يُطفئ الشاشة عند الأذن فتتوقّف
    الإطارات، وSentry يعدّها «Fully Blocked». الجديد `SentryBootstrap.pauseAppHangTracking()`
    و`resumeAppHangTracking()` — ينادي التطبيقُ الأولى عند بدء المكالمة والثانية عند
    نهايتها. متساويتا الأثر، صامتتان عند الفشل، ولا أثر لهما على أندرويد.
  - **قصيرة (٣–٤ ث) داخل النظام:** انتظار لوحة المفاتيح، ونداء الحافظة المتزامن،
    وتفعيل جلسة الصوت من CallKit. فالعتبة `appHangTimeout` صارت **٥ ثوانٍ** لا ٢.
  - ⚠️ العتبة تصل كلّ تطبيقٍ بمجرّد رفعه `shared_utils` في قفله؛ والإيقاف لا أثر له
    حتّى ينادي التطبيقُ الدالّتين.

## 4.6.0

* refactor(deps): **إسقاط `ip_country_lookup`** — `IpCountryLookup` محلّيّ في
  `lib/src/network/ip_country_lookup.dart` بالأسماء التي تقرؤها التطبيقات:
  `IpCountryLookup().getIpLocationData()` و`countryCode` ومعه `country_code` المهجور،
  فلا يُمسّ سطرٌ فيها. الحزمة 453 سطراً، ولم يُستعمل منها إلّا رمز الدولة في حقل الهاتف.
  وطابقها على الشبكة الحقيقية (`SA` من الاثنين).

* fix(phone): **تعذّرُ البحث لم يعد يُحوّل دولة المستخدم إلى السعودية.** كانت الحزمة
  تُرجع عند الفشل (بلا إنترنت، أو تأخّرت الخدمات) الرمز `'N/A'`، فيمرّره حقل الهاتف إلى
  `IntlPhoneUtils.getCountryByCode` فتُرجع السعودية، ثمّ يحفظها في التخزين. والآن الفشل
  `null`، والتطبيقات تتحقّق منه أصلاً.

* perf: طلبٌ واحد بدل اثنين — `ipwho.is` تعرف عنوان المتّصل بنفسها، وكانت الحزمة تسأل
  خدمةً أخرى عنه أوّلاً (262ms مقابل 1034ms في القياس). والخدمات هي خدمات الحزمة نفسها
  ولا طرف خارجيّ جديد، والطلبات بعميل `Dio` مستقلّ لا يحمل ترويسات التطبيق.

* ⚠️ سقط ما لم يُستعمل: `getUserIpAddress`، وسائر حقول `IpCountryData` (الاسم والعنوان
  ومزوّد الخدمة ورمز الاستجابة). التطبيقات التسعة لا تستعمل شيئاً منها (مقيس).

## 4.5.0

* refactor(deps): **أربع حزمٍ أُسقطت — وثلاثٌ منها بدائلُ محلّية بالأسماء نفسها**،
  فلا يُمسّ سطرٌ في التطبيقات:
  - `basic_utils` 5.8.2 ← `CryptoUtils.rsaPublicKeyFromPem` في
    `lib/src/utils/crypto_utils.dart`: ستّةٌ وعشرون ألف سطر لدالّةٍ واحدة. والبديل
    قارئ DER صارمٌ صغير، طابق الحزمة على أربعة عشر مفتاحاً (1024–4096 بت، أُسّ 3
    و17 و65537، بصيغتَي SubjectPublicKeyInfo وPKCS#1).
  - `credit_card_type_detector` 3.0.0 (قيد `sdk: <3.0.0`، آخر إصدار 2023-03) ←
    `detectCCType` و`CreditCardType.visa()`/`.mastercard()` في
    `lib/src/utils/credit_card_type.dart`، مقتصرةً على العلامتين المستعملتين.
    طابقت الحزمة فيما يراه التطبيق على كلّ بادئةٍ من ستّ خانات (مليون رقم).
  - `custom_timer` 0.2.3 (قيد `sdk: <3.0.0`، آخر إصدار 2023-01) ← `CustomTimer`
    و`CustomTimerController` وأنواعهما في `lib/src/ui/widgets/custom_timer.dart`.
  - `animate_do` بلا بديل: لم تستعملها إلّا شاشة الدخول بالبصمة في عبر ومنام،
    وأُعيد بناؤها بحركات فلاتر نفسها.

* fix(timer): **مؤقّت إعادة إرسال الرمز لا يُختصر حين تُطفأ الحركات.** كانت الحزمة
  تبني على `AnimationController`، وهو يقصّر مدّته عشرين ضعفاً متى طلب الجهاز إطفاء
  الحركات، فينتهي مؤقّت الخمس والثلاثين ثانية في أقلّ من ثانيتين ويُفتح زرّ إعادة
  الإرسال. البديل يعدّ بـ`Ticker` بالزمن الحقيقيّ. ومعه: `begin == end` ينتهي فوراً
  بدل أن يبقى «يعدّ» إلى الأبد (بطاقة بثٍّ فات موعده)، و`dispose` يُغلق كلّ ما فتحه.

* fix(crypto): مفتاحٌ عامّ معطوب من الخادم يرمي `FormatException` لا `ArgumentError`
  أو `TypeError` أو `RangeError` — فيصير `Failure` تعرضه شاشة الدفع بدل أن تسقط.

* test: حارسٌ في `shared_utils_test.dart` يُفشل الاختبار إن عادت أيٌّ من الحزم
  الستّ المُسقطة (`dartz` و`jwt_decoder` والأربع أعلاه) إلى `pubspec.yaml` أو البرميل.

* ⚠️ **إزالةٌ من الواجهة:** `animate_do` لم تعد تُصدَّر، والبدائل لا تحمل إلّا ما
  تستعمله التطبيقات — لا علامات بطاقاتٍ غير فيزا وماستركارد، ولا `pause` و`finish`
  و`jumpTo` في المؤقّت. التطبيقات التسعة لا تستعمل شيئاً منها (مقيس)، ومن احتاجها
  لاحقاً يضيفها إلى البديل لا يُعيد الحزمة.

## 4.4.4

* refactor(jwt): **إسقاط حزمة `jwt_decoder`** — `JwtDecoder` محلّيّ في
  `lib/src/utils/jwt_decoder.dart` بالتواقيع الستّ نفسها، فلا يُمسّ سطرٌ في
  التطبيقات. الحزمة 86 سطراً بلا تبعية، لم تُحدَّث منذ خمس سنوات، وقيدها
  `sdk: <3.0.0` يستثني Dart 3 على الورق؛ ولم يُستعمل منها إلّا `isExpired`.

* fix(jwt): **`isExpired` لا ترمي أبداً.** كانت ترمي على رمزٍ معطوب
  (`FormatException`) أو بلا `exp` (`NoSuchMethodError` — `Error` لا يلتقطه
  `on Exception`)، وتُستدعى في `onRequest` للمعترِض على كلّ طلب وفي إقلاع
  `Abber-App` و`Manam` و`abber_admin` — فرمزٌ تالفٌ في التخزين كان يُسقط كلّ طلبٍ
  شبكيّ أو يُعلّق شاشة الإقلاع. الآن: المعطوب ← `true` (يُسجَّل الخروج)،
  وبلا `exp` ← `false` (الحقل اختياريّ في RFC 7519). وسائر الدوالّ ترمي
  `FormatException` وحدها بدل `NoSuchMethodError` و`TypeError`.

## 4.4.2

* fix(a11y): `showToast` ينطق رسالته للقارئ الصوتي (VoiceOver وTalkBack): كانت رسائل
  الخطأ والنجاح لا تصل إليه، فيبدو الزرّ كأنه لا يعمل.

## 4.4.1

* fix(phone): البحث عن الدول يوحّد أشكال الألف العربية ويتجاهل التشكيل والتطويل؛
  «الامارات» و«الإمارات» و«امارات» تطابق دولة الإمارات.

## 4.4.0

* feat(currency): إضافة رمز الدرهم الإماراتي الرسمي `U+20C3`، وواجهات
  `toDirham` و`toDirhamNoDecimals`، واختيار رمز العملة تلقائياً من رقم الهاتف
  عبر `toCurrencyByPhone` و`toCurrencyNoDecimalsByPhone`؛ الرقم الإماراتي يعرض
  الدرهم، وغيره يعرض الريال السعودي، من دون تحويل قيمة المبلغ.

## 4.3.0

* feat(payment): `StripeSDK().submitSavedCardPayment` — بطاقة سترايب محفوظة تُدفع
  بإعادة كتابة الـCVV فقط، كبطاقات هايبرباي المحفوظة. الخادم يُنشئ النيّة على
  `payment_method` البطاقة مع `require_cvc_recollection`، ويردّ `stripe.payment_method`؛
  والـCVV يذهب إلى سترايب مباشرةً (`PaymentMethodParams.cardFromMethodId`) لا إلى الخادم.

## 4.2.0

* feat(payment): **`StripeSDK` — سترايب بواجهتنا لا بواجهته**، على نمط `HyperPaySDK` في
  التطبيقات: `StripeConfig` (من ردّ الخادم، بلا مفتاح سرّيّ) · `StripeSDK().initialize` ·
  `submitCardPayment` (بطاقة من نموذج التطبيق نفسه، و3DS أصليّ من SDK سترايب) ·
  `submitGooglePay` / `submitApplePay` · `StripeTransactionResult` بحالات
  `succeeded / processing / error / canceled` · `StripeErrorMessages` بالعربية.
  المكوّن لا يعرف خادم أيّ تطبيق: يأخذ `clientSecret` ويُرجع النتيجة، والحكم للخادم.

  **ثمنه على كلّ مستهلك (قرار المالك: في المكتبة لكلّ التطبيقات):**
  - أندرويد: قواعد R8 في `android/app/proguard-rules.pro` قبل الترقية إلى 4.2.0:
    ```proguard
    # flutter_stripe (README، الخطوة 7)
    -dontwarn com.stripe.android.pushProvisioning.**
    -dontwarn com.google.android.gms.tapandpay.**
    -dontwarn kotlinx.parcelize.Parceler$DefaultImpls
    -dontwarn kotlinx.parcelize.Parceler
    -dontwarn kotlinx.parcelize.Parcelize
    -keep class com.stripe.** { *; }
    ```
  - أندرويد: إيقاف `lintVital` لوحدة `stripe_android` في `android/build.gradle.kts` (قبل
    `allprojects`)، وإلّا فشل `assembleRelease` بـ«Could not find
    com.google.android.gms:play-services-tapandpay:18.8.0» — حزمةٌ لا تنشرها جوجل:
    ```kotlin
    subprojects {
        if (name == "stripe_android") {
            tasks.matching { it.name.startsWith("lintVital") }.configureEach { enabled = false }
        }
    }
    ```
    ثبت ببناء إصدار فعليّ (المدوّنة، `FlutterActivity`): فشل بدونه ونجح به وأصناف سترايب داخل الحزمة.
  - iOS: `NSCameraUsageDescription` في `Info.plist` (ماسح البطاقات في `StripePaymentSheet`).
  - من يدفع بسترايب: `FlutterFragmentActivity` وسمة `AppCompat`/`MaterialComponents` للنشاط.
    ومن لا يدفع لا يلزمه شيء غير ما سبق: الإضافة مع `FlutterActivity` تسجّل خطأً ولا تنهار.
  - `flutter_stripe` **لا تُصدَّر كاملةً** (فيها `Card` و`Address`)، أنواعنا وحدها.

## 4.1.1

* chore(deps): كلّ تبعيات المكتبة على أحدث إصدار — `sentry_flutter ^10.2.0`
  و`file_picker ^13.3.0` و`solar_community_icons ^1.2.0`، ومعها 11 حزمةً غير مباشرة
  (`flutter pub upgrade`).

  وما بقي دون الأحدث محجوبٌ لا يُبلَغ اليوم: `material_color_utilities` و`test_api`
  يثبّتهما Flutter 3.47.8 نفسه (آخر مستقرّ)، و`cross_file` و`xml` تحجبهما قيود
  حزمٍ أخرى.

## 4.1.0

* feat(exports): **`material_ui` تُصدَّر من البرميل كاملةً** — ومعها `flutter/widgets`
  التي تُعيد تصديرها. فصار `import 'package:shared_utils/shared_utils.dart';` وحده
  يكفي أيّ شاشة.

  كانت الاستثناء الوحيد من «المكتبة مصدر التبعيات»: تعلنها المكتبة وكلّ تطبيقٍ من
  التسعة معاً (`^1.8.0`)، ويستوردها نحو ألفي ملفٍّ مباشرةً. صار إصدارها يُرقّى من
  هنا وحده، ولا يعلنها تطبيق.

  ولا تعارض أسماءٍ مع ما يصدّره البرميل غيرها — المحلّل يرفض البرميل لو صدّر اسمين
  مختلفين بالاسم نفسه، فمرورُه نظيفاً هو الإثبات. واختبارٌ يحرس اكتمال التصدير.

## 4.0.0

* **الانتقال إلى `material_ui`** — مكتبة التصميم الرسميّة التي فصلها فريق فلاتر عن
  `package:flutter/material.dart` (المجمّدة عملياً منذ 2026-05). رُحّلت ملفّات المكتبة بالأداة الرسمية
  `dart fix --apply --code=migrate_design_widgets`، وثلاثةٌ لا تحتاج Material صارت
  على `flutter/widgets.dart`.

  **كسرٌ سلوكيّ — التطبيق يجب أن يكون على material_ui أيضاً.** صنفا `Material` و`Theme`
  و`MaterialLocalizations` في المكتبتين مختلفان: تطبيقٌ على flutter/material يحلّ 4.0.0
  يجد `Theme.of` في SkeletonizerWidget وLoadMoreWidget وPaginatedListView يرجع إلى الثيم
  الاحتياطيّ، و`RefreshIndicator` يطلب MaterialLocalizations الجديدة. فلا تُرقَّى المكتبة
  في تطبيقٍ إلّا في كوميت ترحيله، ومعه في `app.dart`:
  `...GlobalMaterialLocalizations.delegates` من material_ui (والمندوبات القديمة من
  flutter_localizations ببادئة، حاجزاً لحزمٍ ما زالت على flutter/material).

  **لماذا الآن.** `pinput` 7 مبنيّة على material_ui: داخل تطبيقٍ على flutter/material
  ترمي في debug «No Material widget found» (فشلت شاشة الرمز في المحاكي)، وشريط اللصق
  مهدّد في release.

* `showToast` بسياق: الخطّ يُمرَّر صراحةً من سياق المستدعي، فـfluttertoast (ما زالت على
  flutter/material) لم تعد تفرض خطّ الثيم الاحتياطيّ.
* **لا Cupertino في المكتبة:** مؤشّر `LoadMoreWidget` صار `CircularProgressIndicator`
  (قطر 20 داخل الدائرة نفسها 44) بدل `CupertinoActivityIndicator`، ولا اعتماد على
  `cupertino_ui`.
* `Either.map` بتوقيع `dartz` — سقطت في 3.8.0، فتوقّف تجميع إدارة وصال
  (`fetch_flow_tree_use_case.dart`) منذها.
* `material_ui: ^1.8.0`، والحدّان `sdk: ^3.13.0` و`flutter: >=3.47.0`.

## 3.9.0

* **أسماء الملفّات المرفوعة لا تتجاوز ٩٠ حرفاً** — في كلّ رفعٍ يمرّ عبر
  `DioConsumer` (`post` و`put` و`patch` و`upload`)، فيصل الإصلاح إلى كلّ تطبيقٍ
  بترقية المكتبة وحدها دون لمس كوده.

  **لماذا.** حقول الملفّات في الخادم (Django `FileField`) ترفض اسماً يتجاوز ١٠٠
  حرف («تأكد أن طول اسم الملف لا يتجاوز 100 حرف»). وفيديو الحالة من معرض iOS
  يُسمّى بعد الضغط `image_picker_<GUID><الاسم><UUID>.mp4` فيبلغ ١٢٠–١٥٣ حرفاً،
  فكان رفعه يفشل دائماً تقريباً. وملفّات `file_picker` تحمل اسم المستخدم الأصليّ
  بلا حدّ.

  **الاسم القصير لا يُمسّ.** والأطول يصير `<بصمة>_<بداية الاسم>.<الامتداد>`:
  الامتداد محفوظ، والبصمة ١٦ حرفاً ثابتة من الاسم الأصليّ في **أوّل** الاسم (إن
  قصّ الخادم ذيل المسار بقي ما يميّز الملفّين فلا يكتب أحدهما فوق الآخر)، والقصّ
  بالحروف فلا يُشطر إيموجي. وتُستبدل `"` ومحارف التحكّم.

  **جديد في السطح العام:** `safeUploadFileName` و`kMaxUploadFileNameLength`
  و`MultipartFile.withSafeFileName()` و`safeUploadFormData` و`containsUploadFile` —
  لمن يبني رفعه خارج `DioConsumer`.

* **جسمٌ فيه ملفّ يُرسَل multipart ولو نُسي `formDataIsEnabled`** — كان يُرمَّز
  JSON فيرمي ولا يُرسَل شيء (رفع صورة الإعلان في تطبيق الإدارة). الجسم بلا ملفّات
  يبقى JSON كما كان.

## 3.8.0

* **إسقاط `dartz`** — واستبدالها بـ`Either` محلّيّ في `lib/src/data/either.dart`.
  **لا تغيير في السطح العام**: `Either` و`Left` و`Right` و`Unit` و`unit` بأسمائها
  وتواقيعها نفسها، فلا يُمسّ سطرٌ في المشاريع المستهلِكة — و2756 موضعاً فيها
  تستعملها.

  **لماذا.** `dartz` سبعة آلاف سطرٍ في 52 ملفاً و~170 صنفاً، ولم تستعمل
  التطبيقات منها إلّا `fold` و`getOrElse` و`isLeft` و`isRight` — أي 253 سطراً
  (3.4٪). و37٪ منها `tuple.dart` وحده (`Tuple2`…`Tuple20`) بلا موضع استعمالٍ
  واحد. وآخر إصدارٍ لها `0.10.1` نُشر في **2021-12-03**.

  **وكُتب لا نُسخ** (رغم أنّ ترخيصها MIT يسمح): `Either` هناك يُنفّذ
  `TraversableMonadOps` فيجرّ `Monad` و`Applicative` و`Functor` و`Traversable`
  و`Foldable` وعملياتها، ومعها `map2`…`map20` التي تجرّ `Tuple`.

  **التواقيع مطابقةٌ حرفياً** — وفيها ثلاثٌ تكسر الكود لو انحرفت:
  `isLeft()` و`isRight()` **دالّتان لا getters**، و`getOrElse` تأخذ **دالّةً لا
  قيمة**، والمُنشئان **`const`** لأنّ `const Right(unit)` مكتوبةٌ في 15 موضعاً.
  ومعها `operator |` و`value` و`==`/`hashCode` على القيمة بلا نظرٍ إلى وسيطَي
  النوع — كما في `dartz`، وتغييرُه يكسر أيّ `expect(result, Left(failure))`.

  **والمكسب:** `sealed` يجعل المحلّل يتحقّق من شمول `switch`:

  ```dart
  final String message = switch (result) {
    Left(value: final f) => f.displayMessage,
    Right(value: final data) => 'نجح: $data',
  };
  ```

  وقد حُلّلت المشاريع الثمانية كلّها بالبديل قبل النشر: **صفر أخطاء** في كلٍّ.
  و18 اختباراً جديداً تحرس التواقيع، لأنّ انحرافَ واحدٍ منها يكسر آلاف المواضع
  بلا أن يُنبّه المحلّلُ على المكتبة نفسها.

## 3.7.2

* feat(currency): `toRiyal` و`toRiyalNoDecimals` على `double` و`int` — تُلحقان
  بالمبلغ رمزَ الريال السعودي الرسميّ `U+20C1`، مع ثابتٍ عامّ `riyalSign` للرمز
  وحده (عناوين الأعمدة ونحوها). إضافةٌ محضة: لا توقيعَ تغيّر ولا سلوكاً قائماً.

  ```dart
  1234.5.toRiyal           // '1,234.50 ⃁'
  1234.5.toRiyalNoDecimals // '1,235 ⃁'
  1234.toRiyal             // '1,234 ⃁'
  ```

  اللاحقة مسافةٌ **غير فاصلة** (`U+00A0`) ثمّ الرمز، لا مسافةٌ عادية: العادية
  تسمح بانقسام المبلغ عن رمزه على سطرين فيظهر الرمز وحده في بداية السطر التالي.

  والرمز يُكتب في المصدر بصيغة الـ escape `'\u{20C1}'` لا بالمحرف حرفياً —
  أُضيف في Unicode 17.0 فتعرضه محرّرات وطرفيّات كثيرة مربّعاً فارغاً أو تُفسده
  عند النسخ، وشكلُه يجاور رموزاً أخرى في بلوك العملات فلا يُميَّز بالعين.
  ولذلك تبني الاختبارات توقّعاتها من `riyalSign` لا من نصٍّ مكتوبٍ بيد، وفيها
  اختبارٌ يُثبت أنّ الرمز هو `U+20C1` بعينه لا ما يشبهه.

  و`toRiyal` تُبنى على `toCurrency` لا تُعيد التنسيق، فترث منها محوَ الصفر
  السالب («-0.00 ⃁» رصيدٌ لا معنى له) وتوسيعَ ما فوق حدّ `int64`.

## 3.7.1

* chore(deps): `sentry_flutter ^10.0.0` — الإصدار النهائي بدل `10.0.0-rc.2`، على كلّ
  التطبيقات.

  لا كسرَ جديداً: تغييرات العاشرة الكاسرة كلّها في سجلّ rc.2 نفسه (Android
  `minSdk 26`، والتتبّع المتدفّق افتراضاً — فـ`startTransaction` بلا أثر —
  وإلغاء CocoaPods)، والتطبيقات عليها منذ 3.4.1. ولا يستعمل أيٌّ منها
  `startTransaction` ولا ما أُزيل من الخيارات؛ والمكتبة تضبط `tracesSampleRate`
  وحدها. وعلى iOS ينتقل `sentry-cocoa` من 8.x إلى 9.x مع أوّل بناءٍ في Xcode
  (يتغيّر `Package.resolved`).

## 3.7.0

* feat(deps): اثنتان وعشرون حزمةً كانت التطبيقات تعلنها كلٌّ بنفسه صارت تُعلَن
  هنا وحدها وتُصدَّر من البرميل، على أحدث إصدار:
  `flutter_bloc` و`bloc_concurrency` و`get_it` و`dartz`؛ `solar_community_icons`
  و`flutter_svg` و`lottie` و`photo_view` و`grouped_list` و`custom_timer`
  و`confetti` و`animate_do` و`showcaseview` و`pinput`؛ `hive_ce_flutter`
  و`flutter_dotenv`؛ `pointycastle` و`basic_utils` و`credit_card_type_detector`
  و`jwt_decoder` و`uuid` و`ip_country_lookup`.

  شرط الدخول: ألّا تُدخل الحزمة كوداً أصلياً جديداً على أيّ تطبيق — حُسب من
  شجرة تبعيات كلٍّ منها. فما لا يستعمله تطبيقٌ منها يحذفه البناء بلا ثمن.
  وبقيت في التطبيقات — بقيدٍ واحد على أحدث إصدار في الجميع — الإضافاتُ الأصلية
  (firebase وcamera وrecord وlocal_auth وflutter_local_notifications…)، لأنّها
  كانت ستحمل كودها وأذوناتها إلى تطبيقاتٍ لا تستعملها، وأبل ترفض تطبيقاً يربط
  الكاميرا أو الميكروفون بلا وصف استخدام؛ و`cached_network_image` (تجرّ
  sqflite)، و`flutter_widget_from_html` (تجرّ مشغّلَي الصوت والفيديو وwebview)،
  و`path` (تُستورد ببادئة `as p`).

* `dartz` و`pointycastle` و`basic_utils` بـ`show` لا كاملةً: الأولى تُعرّف
  `State` والثانية `Padding` والثالثة `DateUtils` — أسماء Flutter نفسها، وتصديرها
  كاملاً يكسر كلّ ودجتٍ ذي حالة وكلّ `Padding` في ملفٍّ يستورد المكتبة. واختبارٌ
  يمنع فتحها.

* `pinput ^6.0.2` لا 7.0.0 — استثناءٌ مقصود من «أحدث إصدار». السابعة انتقلت إلى
  `material_ui`، ومؤلّفها ينصّ على بقاء التطبيقات التي على
  `package:flutter/material.dart` على 6.x، وكلّ تطبيقاتنا عليها. وجُرّبت: `Pinput`
  7 داخل `Scaffold` من flutter/material يرمي «No Material widget found». فكانت
  شاشة رمز التحقّق في «عبر» و«منام» — على 7 منذ 2026-10-06 — تنكسر في نسخة
  التطوير؛ وعادتا إلى 6.0.2.

* `connectivity_plus` باقٍ على `^7.3.1`: انتقل العائق. `flutter_local_notifications`
  صار يقبل dbus 0.8 (23.0.0-dev، وصارت التطبيقات كلّها عليه)، لكنّ
  `geolocator_linux` 0.2.6 — أحدث إصدار، في «عزبة» — يثبّت `dbus ^0.7.3`.

## 3.6.0

* feat(deps): `equatable ^3.0.0` — أحدث إصدار، يُعلَن في المكتبة وحدها ويُصدَّر
  من البرميل.

  كانت تسعة تطبيقات تعلنها بنفسها، و«مدوّنة عبر» وحدها على `^2.1.0`. صار
  إصدارها واحداً على الجميع ويُرقّى من هنا، و`package:equatable/…` لا يُستورد
  في تطبيق.

  ما كسرته 3.0.0: حذف `EquatableMixin` (لا يستعمله أيّ تطبيق)، وكفّ مقارنة
  `runtimeType` في القيم المتداخلة داخل `props` (فـ`1` و`1.0` صارتا متساويتين
  هناك). أمّا المساواة العليا فما زالت تقارن النوع، فحالتا bloc بلا خصائص من
  صنفين مختلفين لا تتساويان — واختبارٌ في `shared_utils_test.dart` يثبّت ذلك.

## 3.5.0

المكتبة صارت مصدر التبعيات المشتركة: كلّ حزمةٍ تعتمدها لا يُعيد التطبيق
إعلانها في `pubspec`، ولا يستوردها مباشرةً — تصله من
`package:shared_utils/shared_utils.dart`. وكان في سبعة تطبيقات ٣٤ إعلاناً
مكرّراً لاثنتي عشرة حزمة، بقيودٍ متخلّفة عن قيود المكتبة (`dio ^5.9.2` مقابل
`^5.11.1`).

* feat(exports): تصدير ما تستعمله التطبيقات من `intl` و`sentry_flutter`
  و`audio_session` و`file_picker` — بـ`show` لا كاملةً.

  `DateFormat` و`NumberFormat`؛ `Sentry` و`SentryNavigatorObserver`؛ أنواع
  `AVAudioSession` الأربعة التي تحتاجها خدمة السمّاعة في المكالمات؛
  `FilePicker` و`FileType` و`PlatformFile`.

  والتقييد مقصود: `intl` تُعرّف `TextDirection` باسم صنف `dart:ui` نفسه —
  وتطبيقاتنا تكتب `TextDirection.rtl` في عشرات الملفّات — و`sentry_flutter`
  تُعرّف `User` و`Device` و`App`. تصديرهما كاملاً يكسر المستهلك عند أوّل
  استعمالٍ للاسم، لا عند الاستيراد. واختبارٌ في `shared_utils_test.dart` يمنع
  فتحهما.

* feat(ImagePickerManager.pickVideo): اختيار فيديو من المعرض أو الكاميرا.

  شاشة الكاميرا في القصص («عبر» ولوحة إدارتها و«منام») كانت تنادي
  `ImagePicker().pickVideo` بيدها — والصورة في الشاشة نفسها تمرّ عبر
  `pickImage`. صار المساران من المكتبة، بالتقاط الخطأ ورسالته نفسيهما.

## 3.4.2

* fix(deps): إعادة `connectivity_plus` إلى `^7.3.1` — القيد السابق كان يُفشل
  حلّ التبعيات عند كلّ مستهلك.

  رفعته 3.4.1 إلى `^7.3.2`، وهي نسخةٌ ترفع `nm` إلى `^0.6.0` الذي يطلب
  `dbus ^0.8.0`. و`flutter_local_notifications` 22.x — في «عزبة» ولوحة
  إدارتها — يثبّت `dbus ^0.7.8` عبر `flutter_local_notifications_linux 8.0.1`.
  فلا يجتمع 0.8 و0.7، و`pub get` يسقط عند المستهلك لا عند المكتبة. ولا نسخة
  مستقرّة من `flutter_local_notifications` تقبل `dbus 0.8` حتى الآن (ما يقبله
  هو 23.0.0-dev وحده).

  و`^7.3.1` لا يمنع 7.3.2: يسمح للمُحلِّل أن ينزل إليها حين يَسَعه ذلك.

* feat(exports): تصدير `path_provider` — فيستغني عنه المستهلك.

  المكتبة تعتمده أصلاً في `ShareService` و`FileOpenService`، وكان كلّ مشروعٍ
  يُعيد إعلانه ليُنادي `getTemporaryDirectory`. صار يأتي مع
  `package:shared_utils/shared_utils.dart` كما يأتي `url_launcher` و`dio`.

## 3.4.1

* chore(deps): رفع إصدارات التبعيات — `sentry_flutter` إلى `^10.0.0-rc.2`،
  و`intl` و`meta` و`image_picker` و`share_plus` و`url_launcher` و`fluttertoast`
  و`device_info_plus` و`package_info_plus` و`phone_numbers_parser`.

  ورُفع قيدا `intl` و`meta` المثبَّتان: كانا مشروطين بـ flutter_localizations
  في Flutter 3.44.x، وقد صار الجهاز على 3.47.4 فلم يَعُد الحدّ الثابت لازماً.

## 3.4.0

* feat(FileOpenService + FileOpenOutcome): فتح الملفّات بتطبيق النظام في
  المكتبة، ومعه نوع MIME وحصيلةٌ لها رسالة.

  كان كلّ مشروعٍ ينادي `OpenFile.open(...)` بيده **ويُهمل نتيجتها**: الدالّة
  تعيد `OpenResult` ولا ترمي، فمن لفّها بـ`try/catch` — وهو ما فعلته لوحة
  الإدارة على بطاقة جهة الاتصال — كتب حارساً لا يُلتقط به شيء، والضغطة تذهب
  بلا فتحٍ ولا رسالة. والسبب الشائع أنّ الجهاز بلا تطبيقٍ يفتح هذا النوع.

  `FileOpenService`: `open` و`openBytes` (يكتب البايتات في المجلّد المؤقّت
  بالاسم كما هو، فلا يضيع الامتداد الذي يُستنتج منه النوع) و`openText`
  لبطاقة vCard أو CSV. وكلّها تعيد `FileOpenOutcome`.

  `mimeTypeOf`: نوع MIME من الامتداد — أندرويد يحتاجه ليختار التطبيق، ومن
  تركه رأى «لا يوجد تطبيق» على ملفٍّ يفتحه جهازه فعلاً. الجدول مقصورٌ على ما
  يُفتح في تطبيقاتنا (الفواتير والكشوف والبطاقات والمرفقات)، و`null` لما لا
  يعرفه فيتصرّف النظام باستنتاجه.

  `FileOpenOutcome`: خمس حصائل، كلٌّ منها تحمل `message` عربيّةً تصلح
  لـ`showToast` كما هي، و`isOpened` للنجاح وحده.

  `test/file_open_service_test.dart` يثبّت الجزأين الحسابيّين — استنتاج
  النوع وترجمة النتيجة — وهما موضع الخطأ؛ أمّا `open` فينادي قناةً أصليّة
  فلا يُختبر بلا جهاز.

## 3.3.0

* feat(ShareService + ShareOrigin): ورقة المشاركة والحافظة في المكتبة، ومعها
  مصدر الورقة على iPad.

  كان كلّ مشروعٍ يكتب `SharePlus.instance.share(...)` بيده، ويعيد معها سطرَي
  `findRenderObject()` و`localToGlobal(Offset.zero) & box.size` — تسعة مواضع في
  «عبر» و«منام» ولوحة الإدارة و«وصال». ومن نسي `sharePositionOrigin` رأى ورقة
  المشاركة تخرج من زاوية الشاشة على iPad، لأنّها هناك popover يطلب مستطيلاً
  يخرج منه.

  `ShareService`: `copy` و`shareText` و`shareBytes` (يكتب البايتات في المجلّد
  المؤقّت ويحفظ الاسم بـ`fileNameOverrides`) و`shareFiles`. وكلّها تقبل
  `origin`.

  `ShareOrigin`: إضافةٌ على `BuildContext` تعطي `context.shareOrigin` —
  مستطيل العنصر المضغوط بإحداثيات الشاشة، و`null` حين لا حجم له بعد. تُقرأ من
  سياق العنصر لا من سياق الصفحة، وإلّا خرجت الورقة من مكانٍ لا علاقة له بالزرّ.

## 3.2.0

* feat(DioConsumer): `allowBadCertificates` — مفتاحٌ على تحقّق شهادات TLS.

  كان العميل يقبل كلّ شهادةٍ بلا تحقّق في كلّ البيئات، بلا سبيلٍ إلى غير ذلك:
  كلّ مشروعٍ يبني `DioConsumer` يرث تعطيلَ حمايةِ MITM. ومشروعٌ يحمل رموزَ
  دخولٍ أو وثائقَ خاصّة يحتاج التحقّق، فمن يتحكّم بالشبكة يستطيع دونه أن
  يقدّم شهادةً من صنعه فيقرأ ما يمرّ ويعدّله.

  الافتراض `true` — سلوك المشاريع القائمة لا يتغيّر حرفاً، وقرارُ إبقائه
  للمالك. ومن مرّر `false` لم يُمَسّ محوِّله أصلاً، فيبقى تحقّق dart:io
  الافتراضيّ: تُرفَض الشهادة المزوّرة أو المنتهية أو التي لاسمِ نطاقٍ آخر.
  وفائدةٌ ثانيةٌ لمن اختار `false`: التحويل إلى `IOHttpClientAdapter` — وهو
  يرمي على الويب — لم يعد يقع عليه.

  `test/dio_consumer_tls_test.dart` يثبّت الحالتين، فلا ينقلب الافتراض سهواً.

## 3.1.0

* fix(SentryBootstrap): مهلةٌ على التهيئة، فلا تحجز إقلاع التطبيق.

  `SentryFlutter.init` يُشغّل تكاملاته كلّها **قبل** `appRunner`، ومنها ما
  ينادي الطبقة الأصليّة. والحارس القائم كان ضدّ الرمي وحده: نداءٌ أصليّ لا
  يردّ يوقف الدالّة فلا يصل السطر الذي يُشغّل التطبيق — ولأنّ
  `FlutterNativeSplash.preserve` يحجز أوّل إطار، تبقى شاشة الإقلاع ساكنةً
  إلى الأبد بلا انهيارٍ ولا بلاغ (Sentry نفسه لم يُهيَّأ بعد).

  صار `await SentryFlutter.init(...)` محدوداً بعشر ثوانٍ؛ و`TimeoutException`
  من `Exception` فيلتقطها الحارس القائم ويُقلع التطبيق بلا مراقبة — وهو
  أهون من ألّا يُقلع. و`guardedRunner` صار idempotent وسطرُ الاحتياط يمرّ
  عبره، وإلّا لو اكتملت التهيئة بعد انقضاء المهلة لشُغّل التطبيق مرّتين.

## 3.0.0

مراجعةٌ شاملة للمكتبة: جردٌ بتدقيقٍ خصوميّ ثلاثيّ العدسات أنتج 334 ادعاءً، نجا منها
219 وسقط 115. نُفِّذ منها 224 إصلاحاً، وكُتب 1011 اختباراً جديداً (961 ← 2042 اختباراً،
بلا موقوفٍ واحد).

### ⚠️ BREAKING

خمسة تغييراتٍ في السطح العام. قِيست مواضع النداء فعليّاً في المشاريع الثمانية
المستهلِكة قبل تنفيذ كلٍّ منها، فكانت **صفراً** في الثلاثة الأولى — الكسر على الورق
وحده، والترحيل لا يكلّف المشاريع سطراً.

| قديم | جديد |
|---|---|
| `DeviceInfoModel` | `SharedDeviceInfo` |
| `AppInfo` | `SharedAppInfo` |
| `DeviceDetails` | `SharedDeviceDetails` |
| `SystemInfo` | `SharedSystemInfo` |
| `ScreenInfo` | `SharedScreenInfo` |
| `DeviceDetails.androidId` | `SharedDeviceDetails.buildId` |
| مفتاح `android_id` في `toJson()` | `build_id` |
| `ApiConsumer.get(..., useToken:)` | حُذف الوسيط |
| `ResponseCode.unknown = 301` | `= -19` |

* **`ResponseCode.unknown` ← ‎-19.** كانت 301 وهو كود HTTP قائم (Moved Permanently)،
  فـ`Failure(code: 301)` لا يُميَّز أهو خطؤنا أم إعادة توجيهٍ من الخادم. وسائر الأكواد
  المخصّصة خارج مجال HTTP (‎≤ 0) فصار النمط متّسقاً. من يقارن `failure.code` بالرقم
  حرفيّاً يحتاج مواءمة؛ ومن يقارنه بـ`ResponseCode.unknown` لا يتغيّر عنده شيء.

* **تسمية نماذج الجهاز ببادئة `Shared`.** الأسماء الخمسة كانت عامّةً جدّاً وتُصدَّر بلا
  نطاق، فوقع الاصطدام فعلاً: `abber_admin` يعرّف `class DeviceInfoModel` خاصّاً به
  فحجب صنف المكتبة **صامتاً بلا خطأ ترجمة**. ولم تُستعمل `show`/`hide` في البرميل —
  تلك تُخفي الأسماء عن كلّ مستورد وهي الكاسر حقّاً — ولا أُبقي `typedef` بالاسم
  القديم، لأنّ الاسم القديم نفسه هو مصدر الاصطدام. الوصول في المشاريع كلّه
  بالاستدلال (`DeviceInfoManager.instance.info.persistentId`) فلا موضع ترحيل.

* **`androidId` ← `buildId`.** القيمة `Build.ID` — رقم بناء النظام، يتكرّر على كلّ
  جهازٍ يعمل بالبناء نفسه — والاسم القديم يوحي بـ SSAID أو معرّف جهاز: فخٌّ حيّ لأوّل
  من يكتب `device.androidId` ظانّاً أنّه يميّز جهازاً. لتمييز جهازٍ بعينه: `id`
  (المعرّف الثابت). `toFlatMap()` لم يكن يُصدِّر الحقل أصلاً فلم تتأثّر؛ أمّا `toJson()`
  فمفتاحه تغيّر — وهذا يحتاج مواءمة الخادم إن كان يقرأ `device.android_id`.

* **حذف الوسيط `useToken` من `ApiConsumer.get` و`DioConsumer.get`.** كان كذبةً صامتة:
  من يكتب `useToken: false` يظنّ أنّه منع ترويسة المصادقة، والطلب يُرسَل بالتوكن.
  348 استدعاءً لـ `.get(` في المشاريع الثمانية ولا واحدٌ يمرّره. ترويسة المصادقة شأن
  `appInterceptors` وحده.

### إصلاحات — انهيارات

* **`SentryBootstrap.run`** — نداء إضافات المنصّة كان أوّل سطرٍ في `optionsConfiguration`
  وبلا حارس. فشلُ قناةٍ أصليّة يجعل Sentry يبتلع الخطأ ثمّ يرمي `ArgumentError('DSN is
  required.')` لأنّ `options.dsn` لم يُسنَد بعد — فلا يُستدعى `runApp` قطّ: **شاشةٌ
  بيضاء دائمة بلا أيّ بلاغ، لأنّ Sentry نفسه لم يُهيَّأ**. صارت الإعدادات المضمونة
  أوّلاً، والنداء الهشّ داخل `try/catch` بإصدارٍ احتياطيّ، والتهيئة كلّها ملفوفة مع علم
  `appStarted` يضمن إقلاع التطبيق ويمنع تشغيله مرّتين.

* **`IbanUtils.isValid`** — `int.parse` داخل MOD‑97 بلا حماية. الدالّة تفحص رمز الدولة
  والطول فقط، فأيّ نصٍّ بطولٍ معياريّ فيه واصلة أو رقمٌ عربيّ‑هنديّ يصل إلى `int.parse`
  فيرمي `FormatException`. وهي تُستعمل داخل `TextFormField.validator`، فالاستثناء يصعد
  عبر `FormState.validate()` بلا التقاط ← شاشةٌ حمراء فور ضغط «حفظ». المسار الواقعيّ:
  لصق IBAN من كشف حسابٍ بنكيّ. صار حارس طقم محارف + `int.tryParse`.

### إصلاحات — العربية تحديداً

* **`SseManager`** — `utf8.decode` لكلّ chunk كان يرمي `FormatException` على تتابع
  البايتات المقسّم بين chunkين، وهو ما يحدث مع الحروف العربية. صار `utf8.decoder.bind`
  وهو مفكّكٌ ذو حالة.
* **`IbanFormatter`** — وحده بين منسّقات المكتبة لا يوحّد الأرقام العربية‑الهندية، فكان
  يُرجع `oldValue` صامتاً على «SA٤٤» ويُجمّد الحقل.
* **`TextFormatter`** — `composing` قديم بعد تقصير النصّ؛ والحقل هو تحديداً المعرَّض
  للوحة مفاتيح عربية.

### إصلاحات — تغييرات سلوكية مرئية

* **`DateTime` extensions** — `_localDateTime` كان يضيف الإزاحة إلى تاريخٍ محلّيّ أصلاً
  فيُزيحه مرّتين: `DateTime.now()` في الرياض تُعرض ‎+3 ساعات. و`inHours` يبتر الأنصاف
  فتخطئ الهند ‎+5:30 وإيران ‎+3:30. صار `isUtc ? toLocal() : this`. **يؤثّر في 15 موضع
  تنسيق.**
* **`BaseEntity.canLoadMore`** — كان `hasNext && count > 0` فيبقى `true` بعد نفاد
  العناصر: عاصفة طلباتٍ في نهاية كلّ قائمة. صار `count > length`.
* **`CardFormatter` و`IbanFormatter`** — المؤشّر كان يُقذف إلى نهاية النصّ بعد كلّ ضغطة،
  فالتصحيح من المنتصف مستحيل. وحذف شهر انتهاء البطاقة كان يعيد بناء `/` بلا نهاية.

### جديد

* **`handleJsonResponse(Response)`** — رفيقةٌ صارمة لـ`handleResponse` تُعيد
  `Map<String, dynamic>` وترمي `DioException` واضحة على غير ذلك. `handleResponse` لم
  يتغيّر فيها حرف — عقدُها (إعادة النصّ الخام عند فشل الفكّ) معتمَدٌ في 794 موضعاً
  لنقاط نهايةٍ تردّ نصّاً عادياً. استعمل الجديدة حيث تُمرَّر النتيجة إلى `Model.fromJson`
  لتحصل على خطأٍ مفهوم بدل `TypeError: String is not a subtype of Map` عند المستهلك.

### تغييرات سلوكية إضافية (بلا تغيير تواقيع)

* **`convertArabicToEnglishNumbers`** — كانت تستبدل الفاصلة `,` بنقطةٍ عشرية، فـ«1,234»
  تصير «1.234»: **خطأ بمعامل ألف في مبلغٍ ماليّ**. صارت `,` و`٬` (U+066C) تُحذفان
  بوصفهما فاصلتَي آلاف، و`٫` (U+066B) وحدها تصير نقطةً عشرية. المبرَّر من مخرجات
  المكتبة نفسها: `toCurrency` تستعمل `NumberFormat('#,##0.00','en_US')` فالفاصلة
  اللاتينية فيها فاصلة آلافٍ لا غير.
* **`ResponseCode.isBadHtmlResponse`** — كانت تطابق قالباً حرفيّاً واحداً، فمسافةٌ واحدة
  أو غياب DOCTYPE يكسر الكشف بكامله: صفحة nginx 502 بكود 200 كانت تعبر إلى
  `Model.fromJson` فتنفجر هناك بـ«String is not a subtype of Map» بلا دلالةٍ على
  السبب. صارت تقبل بادئتَي `<!doctype html` و`<html` بعد التشذيب وبلا حساسيةٍ لحالة
  الأحرف.
* **أقاليم رمز الاتصال «1»** — كندا وبورتوريكو والدومينيكان كانت تُنسب كلّها إلى `US`.
  صار الحسم برمز المنطقة (NPA) عبر libphonenumber، مع السقوط إلى `US` عند تعذّر
  التحليل. ودوالّ الاستخراج صارت تطبّع المُدخل: مسافةٌ بادئة من لصق جهات الاتصال،
  وأرقامٌ عربية‑هندية، وبادئة الخروج الدوليّ `00`.
* **`parseToMap`** — `None` في قاموس Python كانت تصير نصّ «None» (قيمةٌ غير‑null تنجو
  من كلّ فحوص `??`)، والمفاتيح العربية غير المقتبسة كانت تُسقط الحمولة كلّها إلى `{}`.
* **`toCurrency`** — الإشارة لم تكن تُمحى بعد التقريب إلى صفر فيُعرض «‎-0.00»؛ والأعداد
  فوق حدّ int64 كانت تُقصّ صامتاً (‎1e19 تخرج «9,223,372,036,854,775,807.00»).
* **`isValidEmail`** كانت تقبل نطاقاً يبدأ أو ينتهي بشرطة؛ و**`withoutBrackets`** كانت
  تقصّ محرفين من أيّ نصّ ولو لم يكونا قوسين متقابلين؛ و**`DelayHandler.run`** بعد
  `dispose()` صارت عمليةً لاغية بدل جدولة مؤقّتٍ جديد.

### إضافات

* `int.toCurrencyNoDecimals` — كانت على `double` وحدها.
* `String.toLatinDigits` — الاتجاه العكسي لـ`toArabicDigits`، كان مفقوداً.

### اختبارات

961 ← **2042 اختباراً، وصفر موقوف.** كُتب 1011 اختباراً جديداً وثّقت 68 عيباً بـ`skip`
بدل أن تباركها، ثمّ أُصلحت العيوب كلّها ورُفع الإيقاف. وأربعةٌ منها تبيّن أنّ **الاختبار**
هو المخطئ لا الكود — منها واحدٌ كان سبب إيقافه باطلاً من أصله — فصُحّحت الاختبارات. تغطيةٌ جديدة
لـ`handleResponse` و`ErrorHandler` و`Failure` و`parseToMap` و`BaseEntity` و`SafeBloc`
و`DelayHandler` و`FieldErrors` وخوارزمية IBAN MOD‑97، وأوّل `testWidgets` في المستودع.
و`mocktail` أُضيفت إلى `dev_dependencies`.

### تبعيات وتوثيق

* `sentry_flutter` ← ‎9.30.1. وكلّ التبعيات المباشرة على أحدث إصدارٍ منشور.
* 18 تصحيحاً في `README.md` و`CLAUDE.md`: أمثلةٌ لا تُصرَّف (`previous` المحذوف،
  `merge(key:)`، `saveAndGetFile` يعيد `File` لا `String?`)، و`ref: main` وهو فرعٌ لا
  وجود له، و`updateRequired` وهو رمزٌ غير موجود. وأُضيف `ignoreContainers: true` إلى
  مثال `SkeletonizerWidget` — بدونه كان `containersColor` يُهمَل صامتاً.
* حُذفت ثلاثة براميل داخلية ميّتة لا يستوردها أحد: `network.dart` و`services.dart`
  و`utils.dart`.

### ملاحظة على TLS

`DioConsumer` يقبل كلّ شهادات TLS بلا تحقّق، في كلّ البيئات بما فيها الإنتاج. أُبقي
بقرارٍ صريحٍ من مالك المكتبة ووُثّق في موضعه بتعليقٍ يمنع إعادة فتحه مراجعةً بعد مراجعة.

## 2.18.1

* chore(deps): ترقية الاعتماديات — `sentry_flutter` ‎9.30، `dio` ‎5.11.1،
  `file_picker` ‎13، `skeletonizer` ‎3، `phone_numbers_parser` ‎9.0.26.
  لا تغيير في واجهة المكتبة.

## 2.18.0

* feat: تصدير سبع حزمٍ للمنصّة من `shared_utils.dart` — `dio` · `connectivity_plus`
  · `skeletonizer` · `json_annotation` · `url_launcher` · `share_plus` ·
  `open_file`. الغرض توحيد الإصدار: ترقيةٌ واحدة هنا تسري على المشاريع الثمانية
  بدل ثمانية `pubspec` يتخلّف بعضها عن بعض — كان `share_plus` موزّعًا على
  13.0.0 و13.1.0 و13.3.0 في وقتٍ واحد. و`open_file` لا `open_filex`: الثانية بلا
  `Package.swift` فتُبقي CocoaPods حيّةً وتمنع الانتقال إلى SPM.

## 2.17.0

* feat(forms): `FieldErrors.apply` / `FieldErrors.clear` — تربط أخطاء الحقول
  القادمة من الخادم (`Failure.fields`) بحقول `Form` مباشرةً. الأوّليّات كانت
  موجودة (`hasFields` و`fieldError`) والربط متروكاً لكلّ تطبيق، فكُتب في كلٍّ
  منها بيدٍ مختلفة أو لم يُكتب: فيُعرض خطأ الحقل حواراً عامّاً والمستخدم لا
  يعرف أيّ حقلٍ يصلح.

## 2.16.0

* feat(SentryBootstrap): `identify` — هويّة المستخدم بخريطة حرّة، و`forget()`
  لمسحها عند الخروج. كان كل تطبيق يكتب `setUserDataToSentry` بنفسه: منطقٌ واحد
  يختلف في حقوله وحدها. والخريطة حرّة عمداً — لكل تطبيق حقوله (مشترٍ/معبّر،
  تاجر، مسؤول…) والمكتبة لا تعرف نماذجه. و`forget()` كانت ناقصة في التطبيقات
  كلّها فتبقى هويّة المستخدم السابق على أحداث من بعده. وكلتاهما تفشل صامتةً:
  هويّة في التتبّع لا تستحقّ إسقاط تسجيل الدخول.

## 2.15.0

* feat(SentryBootstrap): تهيئة موحّدة لتتبّع الأخطاء. كان كل تطبيق يكتب إعداده
  بنفسه فتتفرّق القرارات: أحدهم بلا مرشّح ضجيج، وآخر بعيّنة تتبّع ١٠٠٪ — وغرقت
  لوحة «عبر» بـ٦٥٪ ضجيجَ شبكة أخفى أعطاباً حقيقية شهوراً. المعيار الآن في
  المكتبة والتطبيق يمرّر ما يخصّه وحده: المفتاح واسم المشروع، والإصدار يُبنى
  تلقائياً من نسخة التطبيق ورقم بنائه فيطابق ما في المتجر.
* feat(SentryNoiseFilter): انتقل مع التهيئة — يُسقط ما لا نملك إصلاحه (انقطاع
  الشبكة، أخطاء خوادم الأطراف الثالثة، محتوىً ذهب) بقائمةٍ صريحة لا مرشّح عامّ
  يبتلع. وكل خطأ في كودنا يمرّ كما هو.

## 2.14.0

* feat(FileCacheManager): `FileNoLongerAvailableException` — تمييز الملفّ المفقود
  عن عطب الشبكة. مُخزّن الوسائط يردّ 403 على ملفٍّ غير موجود لا 404: S3 يُخفي
  وجود المفاتيح، فمن لا يملك `s3:ListBucket` يرى AccessDenied بدل NoSuchKey.
  الأثر عملياً: مرفقات ما قبل ترحيل التخزين فُقدت مع الخوادم فتفشل مشاركتها
  باستثناءٍ غامض يصل تتبّع الأخطاء — ٢٩١ حدثاً لدى ٤٢ مستخدماً في «عبر». النوع
  الجديد لا يُصلَح بإعادة المحاولة، فيعرض المستدعي «لم يعد متاحاً» ولا يُرسله
  إلى Sentry.

## 2.13.0

* feat(AudioSessionConfig): ضبط جلسة الصوت. التطبيقات كانت تتّكل على افتراض
  `just_audio` (فئة playback بوصولٍ حصريّ)، ومتى أمسك الصوتَ طرفٌ آخر — بثّ،
  تسجيل، مكالمة — رفض النظام التفعيل بالخطأ 560557684 فتفشل رسالة صوتية بلا
  سبب ظاهر (٢٦٨ حدثاً لدى ٦٥ مستخدماً في «عبر»). الآن `mixWithOthers` على iOS
  و`gainTransientMayDuck` على أندرويد: صوتٌ قصير لا يطلب إسكات غيره فلا يُرفض.
  ميزة تكميلية تفشل صامتةً ولا تُعطّل الإقلاع.

## 2.12.1

* revert: `previous` خارج معيار `BaseEntity`. أُضيف في نسخةٍ حملت الرقم 2.13.0
  ثمّ سُحب فوراً وعاد الرقم إلى 2.12.1 — و2.13.0 أُعيد استعماله لاحقاً
  لـ`AudioSessionConfig`. المكتبة تضع المعيار والمشاريع تلتزم به لا العكس:
  الحقل أُضيف لأجل تطبيقٍ واحد يحمله في نماذجه، والصحيح أن يُزال من التطبيق لا
  أن يُوسَّع به المعيار المشترك. **من أضافه إلى نماذجه فليُزله** — `BaseEntity`
  لا يعرّفه.

## 2.12.0

* feat(state): `SafeBloc` و`SafeCubit` — حرّاس دورة حياة البلوك. نمطٌ واحد ينهار
  في كل تطبيقات المجموعة: طلبٌ شبكيّ يبدأ، يغادر المستخدم الشاشة، ثمّ يُستدعى
  `emit` على بلوكٍ أُغلق ← Bad state. رصده Sentry في «عبر» بآلاف الأحداث، ومسحُ
  التطبيقات الثمانية أظهر ١٤٤ صنفاً معرَّضاً له. حراسة كل كتلة على حدة تعالج
  الماضي وتترك المستقبل، فالحارس في الأساس يرثه الصنف بكلمة واحدة. مزيجان لا
  واحد لحدٍّ لغويّ: `emit` في `BlocBase` تراها الكيوبتات والبلوكات، و`add` في
  `Bloc` وحده. التبعيّة `bloc` وحدها (النواة) لا `flutter_bloc`.

## 2.11.0

* fix(FilePickerManager): مواءمة `file_picker` 12 — غيّرت الحزمة واجهتها
  (`pickFiles` صار يُعيد `List<PlatformFile>` بلا `.files`، و`PlatformFile` فقد
  `extension`)، فتوقّفت المكتبة عن التصريف كلّياً وما عاد أيّ تطبيق يستوردها
  يُبنى. أُعيدت كتابته على `pickFile` المفردة والامتداد يُشتقّ من الاسم.
* chore(deps): ترقية الاعتماديات، وخروج `file_picker` من قيد beta، وإعلان `meta`
  الذي كان مستورداً بلا إعلان.
* refactor: كل `catch` مجرّد (23) صار صريحاً — `on Exception` حيث المتوقّع
  استثناء، و`on Object` حيث يمكن أن يُرمى `Error`؛ فالمجرّد كان يبتلع `Error`
  ويُخفي أخطاءً برمجية حقيقية.

## 2.10.0

* **BREAKING** refactor(AppUpdateChecker): `onUpdateAvailable` تحمل تفاصيل
  الإصدار، و`onReleaseInfo` حُذفت. الاستجابة نفسها التي نقارن بها الإصدار هي
  التي تحمل `releaseNotes`، فالبيانات كانت في اليد لحظة إطلاق `onUpdateAvailable`
  وردٌّ ثانٍ لها تزيّد. التوقيع الآن:

  ```dart
  onUpdateAvailable: (bool isMandatory, [AppReleaseInfo? info])
  ```

  الوسيط الثاني اختياريّ موضعيّ، و`info` تكون `null` إن فشل جلبها من المتجر.
  المستهلكون الذين يمرّرون دالّة بوسيطٍ واحد يجب أن يقبلوا الوسيط الثاني —
  ودالّةٌ بلا وسائط لا تُسنَد أصلاً لأنّ `isMandatory` موضعيّ إلزاميّ.

## 2.9.1

* fix(AppReleaseInfo): `noteLines` تأخذ الأسطر المعلَّمة برمز نقطة فقط. نصّ
  المتجر ليس نقاطاً خالصة: يفتح بعنوانٍ ترويجيّ ويغلق بدعوةٍ للتحديث، وكلاهما
  ليس ميزة — فصارت بطاقة الثلاث نقاط ثماني صفوف. وترجع إلى كل الأسطر غير
  الفارغة حين يخلو النصّ من الرموز، بسقفٍ ستّ نقاط كي لا يُدفع زرّ التحديث
  خارج الشاشة.

## 2.9.0

* feat(AppUpdateChecker): `AppReleaseInfo` و`fetchReleaseInfo(appStoreId)` —
  ملاحظات «ما الجديد» من المتجر. كانت شاشة التحديث تقرأها من إعداد الخادم وهو
  مصفوفة فارغة في الإنتاج، فلا تظهر البطاقة أبداً رغم أنّ المتجر يحمل النصّ
  كاملاً. المصدر iTunes Lookup: طلبة `GET` واحدة بلا مصادقة — وPlay بلا مكافئ
  عامّ (يتطلّب Play Developer API بحساب خدمة موقَّع أو كشطاً)، فنقرأها من آبل
  ونعرضها على المنصّتين إذ النصّ واحد عملياً. تفشل صامتةً ولا تُعطّل التحديث.

## 2.8.21

* feat(phone): `validatePhone` now uses `phone_numbers_parser` (Google
  libphonenumber patterns, not length alone), so it parses the full +E164 and
  NANP dial-code-folded regions (JM = 1876) validate correctly; it falls back to
  length when metadata is missing.
* feat(phone): add `isPlausiblePhone` (length-only, lenient) as the UI's
  fail-open gate — a valid number is always plausible, so no valid user is ever
  blocked and the OTP send stays the final arbiter. 949 per-country tests pass.
* chore(deps): `fluttertoast` 10 + `in_app_update` 5 (moves to the Kotlin bundled
  with Flutter); `persistent_device_id` 2.0.

## 2.8.20

* fix(phone): build `kPhonePossibleLengths` from libphonenumber MOBILE metadata
  only. The `general_desc` lengths (SA = [9, 10]) inflated `getExactLength` to
  10, so the app's completion check (`length == maxLength`) never fired for
  9-digit Saudi mobiles. SA is now [9]; multi-length countries (DE 10/11) still
  accept every valid length.

## 2.8.19

* fix(phone): replace the hand-maintained min/max table with the generated
  `kPhonePossibleLengths` (Google libphonenumber, model-adjusted for NANP dial
  codes) and validate by length membership, including non-contiguous sets
  (BJ = [8, 10]).
* fix(phone): `validatePhone` / `getExactLength` take an optional country, so
  they honor the picker's choice and disambiguate shared dial codes (44 → GB,
  not Guernsey), with a `kMainRegionForDialCode` fallback.
* fix(phone): correct corrupt rows — IT dial code 41 → 39 (it was Switzerland),
  KY 345 → 1345, PR 1939 → 1, VA 379 → 39; drop the duplicate Bahrain row.
* chore(phone): add the reproducible generator `tool/gen_phone_lengths.py` plus
  an exhaustive test over all 236 countries using real libphonenumber example
  numbers (488 tests pass).

## 2.8.18

* fix(SocketManager): reset the reconnect-attempt counter on app resume before
  rescheduling. Without it, once the 10 attempts were exhausted during a long
  foreground outage the counter stayed full, so `resumed` → `_scheduleReconnect`
  gave up permanently and the socket never recovered for the rest of the session
  (presence sockets connect once at a root screen). Now every foreground return
  gets a fresh reconnect budget — self-healing as intended.

## 2.8.2

* chore(SocketManager): remove the temporary `query keys: ...` diagnostic log
  added in 2.8.1 (was only needed to confirm the auth-query work; auth is now
  header-only).

## 2.8.1

* chore(SocketManager): log the resolved query-parameter keys (keys only,
  no values — never leaks the token) on each connect, to confirm the auth
  query is attached in the running build.

## 2.8.0

* **BREAKING** refactor(SocketManager): drop the static `queryParameters`
  field — query parameters are now provided exclusively through the
  `queryBuilder` callback (built fresh on every (re)connect, like
  `headersBuilder`). Callers that passed static `queryParameters` should
  move those entries into `queryBuilder`. This keeps the auth token (and
  any other query) always fresh and avoids a stale snapshot captured at
  construction time. Aligns with `SseManager`'s `queryParametersBuilder`.

## 2.7.0

* feat(SocketManager): add optional `queryBuilder` callback — builds fresh
  query parameters on every (re)connect (mirrors `headersBuilder`). Lets a
  caller pass the auth token inside the WS URL itself as a reliable fallback
  to the `Authorization` header, which `dart:io` does not consistently send
  on reconnect. Eliminates the repeated 4001 reject/reconnect flapping seen
  on mobile after backgrounding. `headersBuilder` is untouched; the static
  `queryParameters` still works and is merged under the dynamic builder.

## 2.6.0

* deps: bump `file_picker` to `^12.0.0-beta.2` to drop the legacy
  `DKImagePickerController` chain (resolves SPM conflict with
  `image_cropper`'s `TOCropViewController 3.x`)
* deps: bump `package_info_plus` to `^10.1.0` and `device_info_plus`
  to `^13.1.0` to satisfy `win32 ^6.x` required by the new `file_picker`

## 0.0.1

* TODO: Describe initial release.

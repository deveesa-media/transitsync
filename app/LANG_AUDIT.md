# جرد اللغات والترجمة — تقرير تاريخي غير صالح للاستخدام

> **تنبيه:** هذه لقطة قديمة مبنية على ملفات وبيانات سابقة، وليست جردًا للحالة الحالية. الأعداد ومسارات المصدر أدناه لا تعكس مصدر التطبيق الحالي، فلا تعتمد عليها لاتخاذ قرارات أو نشر بيانات. مصدر النقل الحالي هو `assets/data/egypt_transit_FINAL.json`؛ يجب إعادة إنشاء هذا الجرد من المصدر الحالي قبل استخدام نتائجه.

التاريخ المذكور في النسخة السابقة: 2026-12-02 (غير متحقق).

## الخلاصة

- اللغات المفعّلة في التطبيق: العربية `ar`، الإنجليزية `en`، الإسبانية `es`، الفرنسية `fr`، الألمانية `de`، والإيطالية `it`.
- ملفات المصدر هي ستة ملفات ARB في `lib/l10n/`، ويقابلها ستة ملفات مولّدة في `lib/l10n/generated/`.
- يحتوي ملف الإنجليزية المرجعي على 743 نصًا. كل الملفات الستة فيها المفاتيح الـ743، ولا توجد مفاتيح أو قيم نصية فارغة في أي لغة.
- الجدول يقيس الاختلاف الحرفي عن قيمة الإنجليزية، وليس جودة الترجمة أو صحتها لغويًا. «مطابق للإنجليزية» يعني أن القيمة في الملف مساوية حرفيًا لقيمة `app_en.arb`.

| اللغة | نصوص تختلف عن الإنجليزية | مطابقة للإنجليزية | ناقصة من الملف | نصوص عربية فقط في ملف غير عربي |
|---|---:|---:|---:|---:|
| العربية | 740 | 3 | 0 | — |
| الإنجليزية (المرجع) | — | 743 | 0 | — |
| الألمانية | 715 | 28 | 0 | 0 |
| الإسبانية | 721 | 22 | 0 | 0 |
| الفرنسية | 710 | 33 | 0 | 0 |
| الإيطالية | 715 | 28 | 0 | 0 |

في الملف العربي، 597 قيمة مكتوبة بالعربية وحدها، وهذا متوقع للغة الهدف وليس نقصًا. وفي ملفات الإسبانية والفرنسية والألمانية والإيطالية، لم يظهر نص عربي خالص. الأعداد لا تحكم على الأسماء العلم أو الاختصارات أو ملاءمة النص للسياق.

## النصوص الموجودة لكن قيمتها ما زالت مطابقة للإنجليزية

هذه ليست مفاتيح غائبة؛ النص الإنجليزي موجود كما هو. القوائم أدناه تعرض المفتاح والقيمة الأصلية، دون اختراع ترجمة.

- **العربية (3):** `appName` — `TransitSync`؛ `perfTransitSync` — `TransitSync`؛ `aiForecastWape` — `WAPE: {value}`.
- **الألمانية (28):** `transportBus` — `Bus`؛ `homeLineSharaElKheimaToElAteeb` — `Shara El Kheima - El Ateeb`؛ `homeStationMaghagheh` — `Maghagheh`؛ `homeStationIshninHalt` — `Ishnin Halt`؛ `homeStationAbaAlWaqf` — `Aba al Waqf`؛ `homeStationAlFant` — `Al Fant`؛ `homeStationBeniMazar` — `Beni Mazar`؛ `homeStationMinya` — `Minya`؛ `mapFilterMetro` — `Metro`؛ `mapFilterBrt` — `BRT`؛ `mapFilterTram` — `Tram`؛ `appName` — `TransitSync`؛ `statusLive` — `Live`؛ `modeMetro` — `Metro`؛ `modeBus` — `Bus`؛ `perfTransitSync` — `TransitSync`؛ `mapDistanceKilometers` — `{distance} km`؛ `mapDistanceMeters` — `{distance} m`؛ `mapSourceGoogleMaps` — `Google Maps`؛ `walkDistance` — `{meters, plural, other{{meters} m}}`؛ `aiTestPeriod` — `Test`؛ `aiForecastWape` — `WAPE: {value}`؛ `myImpactCo2Amount` — `{amount} kg CO2`؛ `safetyWalkingDistance` — `{meters} m`؛ `feedbackMenuTitle` — `Feedback`؛ `feedbackFilterRegion` — `Region`؛ `trustedContactsName` — `Name`؛ `savedExampleLineRoute` — `Dahlaou - New Market`.
- **الإسبانية (22):** `homeLineSharaElKheimaToElAteeb` — `Shara El Kheima - El Ateeb`؛ `homeStationMaghagheh` — `Maghagheh`؛ `homeStationIshninHalt` — `Ishnin Halt`؛ `homeStationAbaAlWaqf` — `Aba al Waqf`؛ `homeStationAlFant` — `Al Fant`؛ `homeStationBeniMazar` — `Beni Mazar`؛ `homeStationMinya` — `Minya`؛ `mapFilterMetro` — `Metro`؛ `mapFilterBrt` — `BRT`؛ `appName` — `TransitSync`؛ `minUnit` — `min`؛ `durationShort` — `{minutes} min`؛ `modeMetro` — `Metro`؛ `perfTransitSync` — `TransitSync`؛ `mapDistanceKilometers` — `{distance} km`؛ `mapDistanceMeters` — `{distance} m`؛ `mapSourceGoogleMaps` — `Google Maps`؛ `walkDistance` — `{meters, plural, other{{meters} m}}`؛ `aiForecastWape` — `WAPE: {value}`؛ `safetyWalkingDistance` — `{meters} m`؛ `feedbackDriverNo` — `No`؛ `savedExampleLineRoute` — `Dahlaou - New Market`.
- **الفرنسية (33):** `transportTrain` — `Train`؛ `transportBus` — `Bus`؛ `homeLineSharaElKheimaToElAteeb` — `Shara El Kheima - El Ateeb`؛ `homeStationMaghagheh` — `Maghagheh`؛ `homeStationIshninHalt` — `Ishnin Halt`؛ `homeStationAbaAlWaqf` — `Aba al Waqf`؛ `homeStationAlFant` — `Al Fant`؛ `homeStationBeniMazar` — `Beni Mazar`؛ `homeStationMinya` — `Minya`؛ `mapFilterTrain` — `Train`؛ `mapFilterMonorail` — `Monorail`؛ `mapFilterBrt` — `BRT`؛ `appName` — `TransitSync`؛ `minUnit` — `min`؛ `durationShort` — `{minutes} min`؛ `modeBus` — `Bus`؛ `perfTransitSync` — `TransitSync`؛ `modeTrain` — `Train`؛ `mapStationCount` — `{count} stations`؛ `mapDistanceKilometers` — `{distance} km`؛ `mapDistanceMeters` — `{distance} m`؛ `mapSourceGoogleMaps` — `Google Maps`؛ `modeFerry` — `Ferry`؛ `walkDistance` — `{meters, plural, other{{meters} m}}`؛ `aiTestPeriod` — `Test`؛ `aiValidationPeriod` — `Validation`؛ `sourceAttribution` — `Attribution`؛ `safetyWalkingDistance` — `{meters} m`؛ `adminStationsLabel` — `Stations`؛ `adminStationCount` — `{count} stations`؛ `aiChatStationsOnLeg` — `{count} stations`؛ `notificationReminderMinutes` — `{minutes} minutes`؛ `savedExampleLineRoute` — `Dahlaou - New Market`.
- **الإيطالية (28):** `homeLineSharaElKheimaToElAteeb` — `Shara El Kheima - El Ateeb`؛ `homeStationMaghagheh` — `Maghagheh`؛ `homeStationIshninHalt` — `Ishnin Halt`؛ `homeStationAbaAlWaqf` — `Aba al Waqf`؛ `homeStationAlFant` — `Al Fant`؛ `homeStationBeniMazar` — `Beni Mazar`؛ `homeStationMinya` — `Minya`؛ `mapFilterMetro` — `Metro`؛ `mapFilterBrt` — `BRT`؛ `mapFilterTram` — `Tram`؛ `appName` — `TransitSync`؛ `navigationHome` — `Home`؛ `minUnit` — `min`؛ `durationShort` — `{minutes} min`؛ `modeTransit` — `Transit`؛ `password` — `Password`؛ `perfTransitSync` — `TransitSync`؛ `mapDistanceKilometers` — `{distance} km`؛ `mapDistanceMeters` — `{distance} m`؛ `mapSourceGoogleMaps` — `Google Maps`؛ `modeTram` — `Tram`؛ `walkDistance` — `{meters, plural, other{{meters} m}}`؛ `aiTestPeriod` — `Test`؛ `aiForecastWape` — `WAPE: {value}`؛ `safetyWalkingDistance` — `{meters} m`؛ `feedbackMenuTitle` — `Feedback`؛ `feedbackDriverNo` — `No`؛ `savedExampleLineRoute` — `Dahlaou - New Market`.

## المناطق والمحافظات وتخطيط الرحلة

- مفاتيح الواجهة التي تطابق أسماء المحافظات/المناطق في ARB: 6؛ لا يوجد منها مفتاح ناقص في أي لغة.
- قائمة المحافظات الـ27 في `lib/core/data/egypt_governorates.dart` تحتوي أسماء مباشرة بالعربية والإنجليزية والإسبانية والفرنسية. الأسماء الألمانية والإيطالية **مش موجود** في هذه القائمة؛ والسلوك الاحتياطي يعرض قيمة من لغة أخرى بدل ترجمة ألمانية أو إيطالية.
- يوجد مصدر منفصل لمناطق تخطيط الرحلة السبع في `lib/core/data/plan_trip_regions.dart`، وفيه قيم لكل اللغات الست.
- مفاتيح تخطيط الرحلة المطابقة لمجموعة أسماء `trip/route/plan`: 79؛ لا يوجد منها مفتاح ناقص. `savedExampleLineRoute` ما زال مطابقًا للإنجليزية في الألمانية والإسبانية والفرنسية والإيطالية.
- في المستودع المعتمد على بيانات JSON، أسماء المحافظات تُبنى بالإنجليزية والعربية فقط، وتُملأ قيم الفرنسية والإسبانية بنص الإنجليزية نفسه؛ لا تعتبر هذه ترجمة فرنسية/إسبانية فعلية.

## أسماء المحطات

فُحصت سجلات `assets/data/transit_data.json` الـ817 دون تعديلها:

- `name_ar`: موجود في **817/817**.
- `name_en`: حقل غير فارغ في **817/817**، لكن **172/817** من قيمه مكتوبة بالعربية فقط؛ و645 قيمة تحتوي حروفًا لاتينية فقط. لذلك لا يصح اعتبار كل سجل اسمًا عربيًا وإنجليزيًا فعليًا رغم امتلاء الحقلين.
- حقول أسماء مباشرة للإسبانية والفرنسية والألمانية والإيطالية: **مش موجود** في السجلات الـ817.
- عند تغيير لغة التطبيق، أسماء المحطات ليست ثابتة على نص واحد: العربية تختار `name_ar`، واللغات غير العربية تستخدم `name_en` إن كان صالحًا للكتابة اللاتينية، وإلا يقع التطبيق على الاسم المتاح/التحويل الكتابي. هذا لا يوفر ترجمة محطة إسبانية أو فرنسية أو ألمانية أو إيطالية؛ إنها قيمة إنجليزية أو كتابة لاتينية للاسم العربي.
- نتيجة مهمة: لا يُفترض أن `name_en` يحتوي الإنجليزية فعلًا لمجرد اسم الحقل؛ السجلات الـ172 أعلاه ما زالت عربية في ذلك الحقل. لا توجد ترجمة جديدة مقترحة هنا.

## الخريطة والأسعار والمواعيد

- **الخريطة:** 93 مفتاح واجهة مطابقًا لمجموعة `map`؛ لا توجد مفاتيح ناقصة. القيم المطابقة للإنجليزية: الألمانية 6، الإسبانية 5، الفرنسية 7، الإيطالية 6، العربية 0. التفاصيل موجودة كاملة في قائمة النصوص المطابقة أعلاه.
- **الأسعار:** 7 مفاتيح واجهة متعلقة بالسعر/الأجرة؛ لا توجد مفاتيح ناقصة. تشمل تسميات الأجرة، و«السعر غير متاح»، وإدخال أجرة التذكرة، وإدخال أجرة مقارنة السيارة/التاكسي. هذا لا يعني وجود أسعار فعلية في بيانات النقل؛ لا توجد سجلات أجرة في البيانات الأساسية.
- **المواعيد/الوقت:** 43 مفتاح واجهة مطابقًا للمجموعة؛ لا توجد مفاتيح ناقصة. `durationShort` (`{minutes} min`) مطابق للإنجليزية في الإسبانية والفرنسية والإيطالية.
- بيانات الرحلات المرجعية تحتوي **0 مسار مكتمل** في `transit_data.json`؛ لذلك لا توجد جداول رحلات كاملة مرتبطة بمسارات ومحطات في ذلك الملف. ملف `assets/data/schedules.json` منفصل ويحتوي أوقات تشغيل جزئية، وليس جدول رحلات كاملًا.

## الملفات وطريقة العد

تمت مقارنة `lib/l10n/app_{ar,en,es,fr,de,it}.arb` على مفاتيح النصوص الـ743 في `app_en.arb`، مع استبعاد مفاتيح البيانات الوصفية التي تبدأ بـ`@`. «ناقص» يعني أن المفتاح غير موجود أو أن قيمته فارغة. «مطابق للإنجليزية» يعني تطابق القيمة حرفيًا، حتى لو كان النص اسم علم أو اختصارًا أو وحدة قياس. لم تُخترع أو تُضف أي ترجمة أو بيانات محطة.

المصادر المتعلقة بأسماء البيانات وسلوك اللغة: `lib/core/models/transit_data.dart`، `lib/core/models/localized_text.dart`، `lib/core/data/json_transit_repository.dart`، `lib/core/data/egypt_governorates.dart`، `lib/core/data/plan_trip_regions.dart`، و`assets/data/transit_data.json`.

## خانات الاسم الإنجليزي في ملفات الإدخال اليدوي

في سجلات المحافظات ذات أنواع النقل المشمولة، لا توجد قيمة `name_en` فارغة حرفيًا، لكن 172 سجلًا تحتوي في هذا الحقل اسمًا عربيًا بلا حروف لاتينية. أُدرجت هذه السجلات في قسم «الترجمة الناقصة» بملف المحافظة المناسب باستخدام المعرّف والاسم العربي الموجودين، مع ترك خانة الاسم الإنجليزي فارغة لإدخال لاحق موثق. لم تُنشأ أي ترجمة، ولم يتغير أي ملف ترجمة أو سجل محطة.

# TransitSync

نظام ذكاء اصطناعي لتحسين كفاءة المواصلات العامة: توقع الطلب، توزيع المركبات، اقتراح المسارات، لوحة تحكم، ومحاكاة.
(AI system for public-transport optimisation. Student science project.)

## أجزاء المشروع

| # | الجزء | الحالة |
|---|---|---|
| 1 | AI & Data Analysis | نموذج تاريخي لطلب الركاب + مؤشر ضغط تشغيلي مشتق من الجداول |
| 2 | Smart Route Planning | لم يبدأ |
| 3 | Fleet Optimization & Scheduling | لم يبدأ |
| 4 | Web App & Dashboard | لم يبدأ |
| 5 | Backend, Database & Simulation | لم يبدأ |

## تشغيل سريع

```
python -m venv .venv
.venv\Scripts\activate          # Windows   (Mac/Linux: source .venv/bin/activate)
pip install -r requirements.txt
python -m src.train_operational_pressure # يبني operational_pressure_model.pkl دون استبدال الموديل القديم
python -m pytest src/test_api.py
python -m uvicorn src.api:app --host 0.0.0.0 --port 8001
```

لتشغيل الأوامر من جذر المستودع، أضف `ai` إلى المسار: `cd ai`.
واجهة التنبؤ متاحة على المنفذ `8001`، وتحمّل `models/operational_pressure_model.pkl`.

## مساعد الركاب: AI تجريبي - Simulated

المساعد الظاهر للركاب **Rule-Based** وليس LSTM: يقرأ بلاغات الوصول الفعلية التي
يرسلها المستخدمون، ويحسِب متوسط التأخير للمسار خلال آخر 7 أيام. هذا هو معنى
«يتعلم من التقارير» هنا؛ لم يُضف تدريب LSTM ولا تُولّد أوقات أو أسعار أو أسماء
محطات. لا يعرض المساعد توقعًا إلا عند وجود جدول موثق بمصدر ورابط، ومعه بلاغات
حديثة مرتبطة بالمسار. خلاف ذلك تكون النتيجة غير متاحة.

تظهر هوية الميزة في التطبيق والكود بالنص `[AI تجريبي - Simulated]`. تنفيذها
الموثق موجود في `../backend/api.py` و`app/lib/services/ai_service.dart`.
مخرجات التجارب الاصطناعية في هذا المجلد أبحاث منفصلة وليست بيانات حية ولا تُعرض
في واجهة الركاب.

## مؤشر الضغط التشغيلي (الموديل الحالي للـ API)

- **مترو القاهرة، الخطان 1 و2:** التنبؤ من ترددات GTFS المجدولة الفعلية للـ feed
  الصالح من `2024-10-28` إلى `2025-10-27`، ويُعاد معه
  `data_source="gtfs_real"`.
- **ENR وBRT والمونوريل:** لا تتوفر لها GTFS صالح ضمن بيانات المشروع؛ تُستخدم قواعد
  المحطات التقديرية ويُعاد `data_source="rule_estimated"`. لا تُستخدم جداول ENR
  المنشورة أو headway المقدر لـ BRT/المونوريل على أنها GTFS أو سجلات فعلية.
- `frequencies.txt` يصف ترددات مجدولة؛ الأعداد المحسوبة منه ليست سجلات قطارات فعلية
  منفذة. كما أن صفوف `stop_times.txt` تحمل `timepoint=0`، أي أن هذه الأوقات ليست
  نقاط توقيت فعلية مؤكدة.
- لا توجد في المشروع سجلات ركاب أو إشغال فعلية. `operational_pressure` مؤشر مشتق من
  الجداول أو القواعد الجغرافية، وليس قياسًا لزحمة ركاب.
- مدخلات مواعيد الخدمة في مسار المترو **100% مأخوذة من جداول GTFS الحقيقية المنشورة**
  المستخدمة، لكنه لا يقيس تنفيذ الرحلات ميدانيًا ولا يقيس ركابًا. فئة هدف المترو
  قاعدة تشغيلية محددة في `src/train_operational_pressure.py`.
- `data/egypt_holidays.csv` يحتوي تواريخ مرشحة لعطلات 2024 و2025 وروابط SIS.
  كل صف معلّم `needs_verification=true`: بعض الروابط أرشيف عام، وتعذر التحقق من
  الإعلانات الرسمية المحددة بسبب فشل اتصال TLS. يجب مراجعة التواريخ وأيام الإجازة
  البديلة مع المصدر الرسمي قبل اعتبار التقويم نهائيًا. الـ API يشتق علم العطلة من
  هذه القائمة المرشحة، ويقبل أيضًا `day_of_week` و`is_holiday` اختياريًا للتحقق.
- يتم توليد `data/operational_pressure_stations.csv` من ملفات المحطات الأربعة: 108
  معرفات GTFS للمترو (بعضها منصات للمحطة نفسها)، و23 محطة ENR، و30 BRT، و35 مونوريل.
  يحتوي الملف المحافظة والمدينة والمصدر ونوع المحطة والتحويلات.
- **حدود التغطية الجغرافية:** هذه الملفات نفسها تغطي 17 محافظة و22 قيمة مدينة فقط،
  وليس كل 27 محافظة و37 مدينة. لا توجد سجلات محطات في المصادر المحددة لعشر محافظات:
  مطروح، الفيوم، المنوفية، كفر الشيخ، دمياط، بورسعيد، شمال سيناء، جنوب سيناء،
  البحر الأحمر، والوادي الجديد. لم نختلق محطات أو ندّع تغطيتها؛ يلزم توفير سجلات
  محطات لهذه المناطق قبل التنبؤ بمحطة غير موجودة في الكتالوج. التقسيم الجغرافي لـ
  BRT والمونوريل والمترو غير متوفر كحقل في ملفات المصدر ومعلّم للتحقق في الكتالوج.
- قواعد المحطات غير التابعة للـ GTFS: نقطة للمحطة الرئيسية/الطرفية أو التحويل،
  نقطة للمدينة الكبيرة/العاصمة، نقطة لساعات الذروة `07–09` و`16–19`، وخصم نقطة
  للعطلة. النتيجة `high` عند مجموع 2 فأكثر، `medium` عند 1، وإلا `low`. لا تُنتج
  القواعد عدد رحلات؛ لذلك `scheduled_trips_per_hour` يكون `null` لهذه المحطات.

الطلب إلى `POST /predict` يتطلب `station_id` من كتالوج المحطات، وتاريخًا، و`hour`
بين 5 و23. محطة GTFS تتطلب تاريخًا ضمن صلاحية الـ feed. يمكن إرسال `day_of_week`
و`is_holiday` اختياريًا للتحقق؛ وإلا يحسبهما الخادم من التاريخ والتقويم المرشح.
الاستجابة تتضمن `scheduled_trips_per_hour`, `operational_pressure`
(`low` / `medium` / `high`), `confidence`, و`data_source`
(`gtfs_real` / `rule_estimated`).

### الموديل التاريخي المحفوظ

`models/transitsync_model.pkl` لم يُستبدل. يظل `src.predict.load_model()` قادرًا على
تحميله و`python -m src.train` يعيد تدريب المسار التاريخي القديم. هذا الموديل يعتمد على
بياناته القديمة، ولا تستخدمه خدمة API الحالية ولا تخلطه مع مؤشر الضغط التشغيلي الجديد.

## Phase 3 (AI/ML فقط)

القسم التالي يوثق التجربة التاريخية المنفصلة فقط:

- المقارنة تشمل Random Forest وHistGradientBoosting وXGBoost (بما فيه هدف الخطأ المطلق)
  على تقسيم زمني
  70/15/15، مع خطي أساس. اختيار النموذج يتم بأقل WAPE على مجموعة التحقق، ولا تدخل
  مجموعة الاختبار في الاختيار.
- مجموعة الميزات تشمل الساعة ويوم الأسبوع والعطلات ورمضان، مع جيوب التواريخ السنوية
  واتجاه السنة. كما يُدرّب نموذج calendar-only يمكن تشغيله دون سجل ركاب.
- `src.predict.predict_crowding_level(route_id, hour, day, ...)` يستقبل تاريخًا كاملاً
  بصيغة `YYYY-MM-DD` والساعة 5–23 ويعيد مستوى الزحام بالعربية. تُحمّل النماذج من
  `models/transitsync_model.pkl` بعد التدريب.
- على مجموعة الاختبار الاصطناعية: WAPE لأفضل نموذج يعتمد على السجل 7.8084%،
  ولأفضل نموذج calendar-only 9.1825%، مقابل 12.8708% للخط الأساسي الموسمي.
  الميزات الموسمية والعطلات متاحة في نموذج calendar-only؛ إضافتها لم تحسّن نموذج
  السجل على هذا التقسيم، لذلك اختير Random Forest بالميزات الأصلية وفق WAPE التحقق.
  إعداد XGBoost ذي هدف الخطأ المطلق سجل 8.649% WAPE على الاختبار ولم يتفوق.
  هذه نتيجة تجربة وليست ضمانًا على بيانات فعلية.
- النتائج والمقاييس المحفوظة في `results/`؛ النموذج المصدّر مستبعد من Git ويُعاد توليده
  محليًا بالتدريب.

## هيكل المجلدات

- `data/` : البيانات + ملف الـ metadata
- `src/` : الكود النهائي (توليد الداتا، التدريب، التوقع)
- `notebooks/` : التحليل والتجارب
- `models/` : النماذج المدرّبة (ملفات `.pkl` مش بتترفع على Git)
- `results/` : الرسومات والجداول والمقاييس
- `docs/` : التوثيق (ابدأ بـ `HANDOFF.md` و`DATA_CARD.md`)

## تنبيه علمي مهم

البيانات الاصطناعية التاريخية تخص الموديل القديم فقط؛ لا تدخل في تدريب
`operational_pressure_model.pkl` أو خدمة API الحالية.

## Versioned line forecast export

The separate demand model is trained and exported in Python. Its versioned
contract is `models/forecasts/v1/forecast_export.schema.json`, and an export is
written to `models/forecasts/v1/latest.json`. The Backend stores and serves
these predictions; it does not load or train the model. The exporter requires
Hamza's `crosswalk_routes.csv` (`model_route_id,line_id`) and will not invent
line IDs. Set `TRANSITSYNC_CROSSWALK_ROUTES` when the file is outside
`Smart_Route_Planning_New/data/`. Crowd levels are relative demand estimates,
not capacity measurements.

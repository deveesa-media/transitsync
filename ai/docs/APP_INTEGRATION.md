# التكامل مع التطبيق (AI API)

## المساعد الظاهر للركاب

هوية المساعد في التطبيق `[AI تجريبي - Simulated]`، ومنهجه Rule-Based وليس LSTM:
يحسب متوسط التأخير من بلاغات الوصول الفعلية للمستخدمين خلال آخر 7 أيام، ولا
يطبقه إلا على رحلة مستقبلية لها جدول موثق ومصدر. لا توجد نتيجة عند غياب الجدول
أو التقارير. واجهة هذا المنطق هي `/api/ai/prediction` في `../backend/api.py`.

البيانات الاصطناعية ومؤشر الضغط التشغيلي الموثقين أدناه تجارب منفصلة؛ لا يمثلان
زحمة ركاب مقاسة ولا يمدّان مساعد الركاب بمواعيد أو أسعار أو أسماء محطات.

الـ API الحالي يعيد **مؤشر ضغط تشغيلي** مستنتجًا من ترددات جدول المترو، لا قياسًا
لزحمة ركاب. بيانات التدريب من GTFS للخطين 1 و2، الصالح من `2024-10-28` إلى
`2025-10-27`. لا توجد سجلات ركاب أو إشغال فعلية بالمشروع؛ `frequencies.txt` يصف
ترددات مجدولة، وليس قطارات منفذة.

الناتج من API الـ AI على المنفذ `8001`:

```json
{
  "scheduled_trips_per_hour": 17,
  "operational_pressure": "high",
  "confidence": 1.0
}
```

الطلب إلى `POST /predict`:

```json
{
  "station_id": "ahead.loads.pixel",
  "date": "2025-03-20",
  "hour": 8,
  "day_of_week": 3,
  "is_holiday": false
}
```

استخدم `station_id` كما يظهر في `stops.txt`. التاريخ لازم يكون ضمن صلاحية GTFS، والساعة
بين 5 و23. `day_of_week` يستخدم ترقيم Python: الاثنين `0` إلى الأحد `6`، ويجب أن
يطابق التاريخ. `is_holiday` لازم يطابق `data/egypt_holidays.csv`. مستويات
`operational_pressure`: `low` و`medium` و`high`. `confidence` درجة النموذج لمطابقة
الفئة المشتقة، وليست احتمالًا لقياس زحمة ركاب. افحص الجاهزية عبر `GET /health`.

لربط تطبيق Flutter في `app`، شغّل خدمة AI من مجلد `ai` على المنفذ `8001`، ثم أرسل
الحقول أعلاه إلى `http://<عنوان-الخادم>:8001/predict` عبر HTTP POST واقرأ مفاتيح
الاستجابة الثلاثة. في محاكي Android استبدل عنوان الخادم بعنوان المضيف الذي يستخدمه
المحاكي (غالبًا `10.0.2.2`)، ولا تستخدم `localhost` داخل المحاكي للإشارة إلى جهاز التطوير.
تأكد أن الجهازين على الشبكة نفسها عند الاختبار من هاتف فعلي.

جداول BRT والمونوريل تتضمن headway موسومًا `is_estimated=true`، لذلك لا تدخل
تردداتهما التقديرية في النموذج. أوقات ENR منشورة لكن فترة صلاحيتها غير موثقة، ولذلك
لا تدخل في التدريب الزمني. الموديل القديم `models/transitsync_model.pkl` محفوظ كما هو
للاستخدام التاريخي؛ الـ API الحالي يحمّل `models/operational_pressure_model.pkl`.

## مقارنة Phase 3

القسم التالي يشرح واجهات الموديل التاريخي فقط؛ لا يستخدمه الـ API الحالي:

يُقارن التدريب Random Forest وHistGradientBoosting وXGBoost (بما فيه هدف الخطأ المطلق)
مع ميزات السجل الزمني
ومع نسخة calendar-only. الاختيار يتم حسب أقل WAPE على التحقق الزمني؛ تُعرض نتيجة
الاختبار النهائي في `results/model_comparison.csv` و`results/metrics.json`.
الموديل والـ feature schemas وتقويم البيانات الاصطناعية تُحفظ في
`models/transitsync_model.pkl` باستخدام joblib.
في هذا التشغيل كانت نتيجة الاختبار WAPE = 7.8084% للنموذج المعتمد على السجل و
9.1825% للنموذج calendar-only؛ الأخيرة هي واجهة الإدخال القصيرة التي لا تتطلب
history. الميزات الموسمية والعطلات متاحة في النموذج المستقل؛ أما في النموذج ذي
السجل فلم تقلل الميزات الجديدة الخطأ مقارنةً بميزات المرحلة السابقة.

## حدود لازم تتحترم في التطبيق

1. **التغطية:** الخطوط اللي النموذج اتدرّب عليها بس (M1 وM2 وM3). أي خط تاني (أتوبيس B18 أو B30 أو قطر) الدالة بترفع `ValueError` عن قصد. زحمتها في التطبيق دلوقتي **محاكاة**، ولازم تفضل مكتوب إنها كده.
2. **المستوى نسبي مش إشغال فعلي:** مفيش بيانات سعة مركبات. المستوى بيحدد مكان الطلب المتوقع بين نسب الطلب التاريخي للخط نفسه (الـ 50 والـ 85 percentile في فترة التدريب). النسب دي **افتراض** وبتتغيّر من `CROWDING_PERCENTILES` في `src/crowding.py`.
3. **الداتا اصطناعية** لحد ما تتبدل ببيانات حقيقية، فمتتعرضش كحقيقة.
4. التوقع **للساعة الجاية بس**. الرحلات اللي بعد كذا ساعة محتاجة توقع تكراري، ولسه ما اتعملش.
5. الميزات الموسمية والعطلات مبنية على التقويم المتاح للبيانات الاصطناعية. تواريخ العطلات
   تقريبية؛ التقويم المستقبلي والأحداث الخاصة يحتاجان مصدرًا موثوقًا وتمرير الإشارات الصحيحة.

## فكرة مهمة: استخدام ردود الركاب كبيانات حقيقية

التطبيق فيه سؤال "كانت الرحلة عاملة إزاي؟" بنفس الدرجات التلاتة ورسالة "شكرًا، ده بيساعد باقي الركاب".
**لو الردود دي اتخزّنت** (خط، وقت، مستوى الزحمة، بدون بيانات شخصية)، هتبقى أول **بيانات حقيقية** عن الزحمة في المشروع، وتقدر:

- تقيس دقة المستويات اللي النموذج بيطلّعها (نسبة التطابق مع ردود الركاب).
- تعايِر النسب (50 و85) بدل ما تفضل افتراض.

اقتراح حقول الـ feedback: `route_id`, `trip_timestamp`, `reported_level`, `app_language` (اختياري). محتاج Endpoint وجدول في الـ Database (Part 5) وموافقة واضحة للمستخدم على تخزين الردود.

## Versioned line forecast export

The separate demand-forecast pipeline trains and exports in Python; the routing
Backend only validates, stores, and serves the exported predictions.

- The export contract is version `1.0`, defined in
  `models/forecasts/v1/forecast_export.schema.json`. Python writes
  `models/forecasts/v1/latest.json` with run/model metadata, training and
  generation timestamps, MAE/RMSE/WAPE, and per-prediction provenance flags.
- Run `python -m src.train` and then `python generate_forecast_batch.py` from
  `ai/`. The exporter requires Hamza's `crosswalk_routes.csv` with
  `model_route_id,line_id` columns. It copies `line_id` values from that file;
  it does not define fallback IDs. Set `TRANSITSYNC_CROSSWALK_ROUTES` if the
  file is stored outside `Smart_Route_Planning_New/data/`.
- `crowd_level` uses the model route's training-period demand percentiles. It
  is a relative estimate, not vehicle capacity or measured occupancy.
  `source_id` identifies the synthetic training dataset, and generated rows
  carry `is_synthetic=true` and `is_estimated=true`.
- Submit the JSON to `POST /api/ai/forecast/batch`. The Backend stores it in
  SQLite and serves the latest run for a crosswalk line through
  `GET /api/ai/forecast?line_id=...`. Training dependencies and model files are
  not used by the Backend.

The crosswalk file is not currently present in this repository. Export and API
lookups deliberately fail with an explicit error until Hamza's crosswalk is
installed/configured; the pipeline does not substitute sample line IDs.

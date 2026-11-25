# TransitSync

نظام ذكاء اصطناعي لتحسين كفاءة المواصلات العامة: توقع الطلب، توزيع المركبات، اقتراح المسارات، لوحة تحكم، ومحاكاة.
(AI system for public-transport optimisation. Student science project.)

## أجزاء المشروع

| # | الجزء | الحالة |
|---|---|---|
| 1 | AI & Data Analysis (توقع الطلب) | **Phase 3 AI/ML**: مقارنة نماذج وميزات تقويمية واستدلال مستقل على داتا اصطناعية |
| 2 | Smart Route Planning | لم يبدأ |
| 3 | Fleet Optimization & Scheduling | لم يبدأ |
| 4 | Web App & Dashboard | لم يبدأ |
| 5 | Backend, Database & Simulation | لم يبدأ |

## تشغيل سريع

```
python -m venv .venv
.venv\Scripts\activate          # Windows   (Mac/Linux: source .venv/bin/activate)
pip install -r requirements.txt
python -m src.train             # مقارنة النماذج وتصدير أفضلها إلى models/transitsync_model.pkl
python tests/test_pipeline.py   # اختبارات ميزات الزمن والاستدلال
# أو افتح notebooks/TransitSync_Part1_AI.ipynb وشغّله من الأول (Run All)
```

لتشغيل الأوامر من جذر المستودع، أضف `ai` إلى المسار: `cd ai`.

## Phase 3 (AI/ML فقط)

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

**الداتا الحالية اصطناعية (synthetic)** ومش قياسات حقيقية. اقرأ `docs/DATA_CARD.md` قبل ما تستخدمها أو تكتب عنها.

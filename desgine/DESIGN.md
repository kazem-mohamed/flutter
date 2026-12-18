# DESIGN.md — Cue Design System

> المرجع الوحيد لشكل التطبيق. أي قيمة (لون، مسافة، خط، radius) لازم تتاخد من الـ tokens المكتوبة هنا بالاسم، مش تتكتب رقم مباشر في الشاشة.
> النسخة المرئية: `docs/design-system.html` | اللوجو: `assets/logo/*.svg`
> الاسم الحالي للتطبيق: **Cue** (لو اتغير، يتغير في اللوجو والصفحة وهنا).

---

## 1. الهوية (Brand)

### الشخصية
هادي، مباشر، فيه لمسة مسرحية خفيفة. الفخامة جاية من التباين والتركيب مش من الزخرفة.

### المبادئ البصرية
1. **الظلام هو المسرح:** خلفيات سودا دافية، والبوسترات هي اللي بتجيب الألوان.
2. **لون واحد بيتكلم:** الأحمر (Cinema Red) هو نقطة التركيز في الشاشة، عنصر واحد أحمر مميز في كل شاشة.
3. **العمق بالسطوح مش بالظل:** الخلفية الأفتح = أقرب للمستخدم. الظل للعناصر العائمة بس.
4. **الحالة بالشكل مش باللون وحده:** كل حالة (مختار، محجوز، خطأ) ليها علامة أو شكل.
5. **عربي وإنجليزي من البداية:** كل شاشة تتصمم وتتجرب LTR و RTL.

### نبرة الكتابة
- فعل واضح: "تأكيد الحجز" مش "إرسال". نفس الفعل في الزرار والرسالة اللي بعده (زرار "إلغاء الحجز" ← رسالة "تم إلغاء الحجز").
- الخطأ يقول المشكلة والحل: "اكتب إيميل كامل، مثل name@example.com".
- الحالات الفاضية دعوة لفعل: "لسه مفيش تذاكر. تصفّح الأفلام".
- النص العربي يتكتب عربي، مش يتترجم حرفيًا.

---

## 2. اللوجو

**الفكرة:** حلقة مفتوحة جواها نقطة. النقطة هي علامة الـ *cue* في غرفة العرض: الوميض اللي بيقول للمشغّل يبدّل البكرة، يعني المشهد الجاي على وشك يبدأ. الحلقة بتقرأ كحرف C وكعدسة.

| الملف | الاستخدام |
|---|---|
| `cue-logo-dark.svg` | اللوجو الكامل على الخلفيات الغامقة (الأساسي) |
| `cue-logo-light.svg` | اللوجو الكامل على الخلفيات الفاتحة |
| `cue-mark-dark.svg` / `cue-mark-light.svg` | الرمز بس (Navigation bar، Avatar، favicon) |
| `cue-logo-mono-light.svg` / `cue-logo-mono-dark.svg` | لون واحد (طباعة، watermark) |
| `cue-mark-mono.svg` | رمز بلون واحد |
| `cue-app-icon.svg` | أيقونة التطبيق (1024×1024، خلفية Cinema Red) |

### القواعد
- **Clear space:** نص ارتفاع الرمز من كل ناحية.
- **أقل حجم:** اللوجو الكامل 88px عرض، الرمز 16px.
- لون النقطة: Cinema Red دايمًا، وفي النسخ الأحادية بتاخد لون الحلقة.
- ممنوع: تمديد، تدوير، ظل، تغيير نسبة الحلقة للنقطة، أو وضعه على صورة مزدحمة من غير خلفية صلبة.

### أماكن الاستخدام
Splash (الرمز كبير 96–120px) · Onboarding · Login/Register (اللوجو الكامل أعلى الشاشة) · Bottom nav لا (أيقونات الوظائف بس) · Profile (الرمز في الـ About) · App icon.

---

## 3. الألوان (Colors)

### Tokens

| Token (`AppColors.`) | HEX | الدور |
|---|---|---|
| `ink` | `#0B0809` | خلفية التطبيق |
| `charcoal` | `#151012` | الحقول، اللوحات، الـ bottom nav |
| `surface` | `#1C1517` | الكروت، الـ disabled background |
| `elevated` | `#261C1F` | Dialogs، Sheets، التذكرة |
| `border` | `#3A2A2E` | الحدود والفواصل |
| `wine` | `#5A0F1E` | خلفية accent عميقة، بانر Offline |
| `burgundy` | `#7A1428` | الضغط (pressed) على الأحمر |
| `red` | `#C8102E` | الإجراء الأساسي، الاختيار (Cinema Red) |
| `redText` | `#E0334F` | نص أحمر صغير وروابط على الغامق |
| `bone` | `#F2EBE3` | النص الأساسي، أيقونات |
| `sand` | `#B9ADA2` | النص الثانوي |
| `ash` | `#8A7E76` | Metadata، placeholder |
| `brass` | `#C9A66B` | VIP، النجمة في التقييم |
| `success` | `#3FA37A` | نجاح |
| `warning` | `#D9A441` | تنبيه |
| `error` | `#E5484D` | خطأ |
| `info` | `#5B8DB8` | معلومة |
| `disabled` | `#5E544F` | محتوى معطّل |

### قواعد الاستخدام
- `red` للـ **fill** بنص أبيض (contrast ≈ 5.9:1). **ممنوع** نص أحمر صغير على الأسود بـ `red`، استخدم `redText` (≈ 4.5:1).
- النص الأساسي `bone` على `ink` تباين عالي جدًا، الثانوي `sand` على `ink` أعلى من 7:1، و`ash` للـ metadata فقط (≈ 5:1).
- حالات `success/warning/error/info` دايمًا معاها أيقونة ونص، مش لون لوحده.
- الـ overlay فوق الصور: `ink` بشفافية 0 → 0.95 من فوق لتحت، في مكان النص بس.
- **ممنوع:** gradients زخرفية، glow، glassmorphism، ألوان نيون، ألوان خارج القايمة دي.
- الـ gradient الوحيد المسموح: overlay الصور، وskeleton shimmer.

---

## 4. الخطوط (Typography)

### العائلات
| الدور | Latin | Arabic |
|---|---|---|
| Display / عناوين الأفلام | Cormorant Garamond | Amiri |
| الواجهة كلها | IBM Plex Sans Arabic (بتدعم الاتنين) | |

الأرقام (أسعار، تقييم، كراسي) بـ **tabular figures**: `FontFeature.tabularFigures()`.

### السلّم

| Style (`AppTypography.`) | حجم / line-height | وزن | Letter spacing | الاستخدام |
|---|---|---|---|---|
| `displayLarge` | 44 / 48 | 600 | -0.5 | Splash، Onboarding |
| `displayMedium` | 36 / 40 | 600 | -0.3 | عنوان الفيلم في التفاصيل |
| `headlineLarge` | 28 / 34 | 600 | 0 | عناوين الأقسام |
| `headlineMedium` | 24 / 30 | 600 | 0 | عناوين الشاشات |
| `titleLarge` | 20 / 26 | 600 | 0 | عناوين الكروت والـ dialogs |
| `titleMedium` | 16 / 22 | 600 | 0.1 | عناوين عناصر القوائم |
| `bodyLarge` | 16 / 24 | 400 | 0 | القصة (synopsis) |
| `bodyMedium` | 14 / 20 | 400 | 0 | النص الافتراضي |
| `bodySmall` | 12 / 16 | 400 | 0.1 | Metadata |
| `labelLarge` | 14 / 20 | 600 | 0.3 | الأزرار |
| `labelMedium` | 12 / 16 | 600 | 0.4 | Chips، عناوين الحقول |
| `labelSmall` | 11 / 14 | 600 | 0.5 | Badges، labels التنقل |
| `caption` | 11 / 14 | 400 | 0.2 | نصوص صغيرة |
| `numericPrice` | 22 / 24 | 600 | 0 | الإجمالي، الأسعار |
| `numericRating` | 14 / 16 | 700 | 0 | التقييم، أرقام الكراسي |

### قواعد
- الـ display و headline بخط Cormorant/Amiri، وباقي الواجهة Plex.
- النص العربي يزود line-height حوالي 10% عن اللاتيني لو ظهر قص.
- مفيش نص أقل من 11px. طول السطر مش أكتر من حوالي 75 حرف.
- الـ layouts لازم تتحمل text scale 200% من غير overflow.

---

## 5. المسافات والتخطيط

### Spacing (`AppSpacing.`، أساس 4px)
`xxs 4` · `xs 8` · `sm 12` · `md 16` · `lg 20` · `xl 24` · `xxl 32` · `xxxl 40` · `huge 56`

### Radius (`AppRadius.`)
| Token | القيمة | الاستخدام |
|---|---|---|
| `xs` | 4 | Badges |
| `sm` | 8 | الكراسي، tags |
| `md` | 12 | أزرار، حقول، كروت، بوسترات |
| `lg` | 20 | Dialogs، Bottom sheets (الحواف العلوية) |
| `full` | 999 | Chips، avatar، search pill |

> مش كل حاجة بنفس الاستدارة. الأزرار والكروت 12، والعناصر الكبيرة 20.

### Elevation (`AppShadows.`)
| Token | القيمة | الاستخدام |
|---|---|---|
| `e0` | بدون ظل + حد 1px `border` | الكروت العادية |
| `e1` | `0 1 2 rgba(0,0,0,.40)` | كروت مرفوعة |
| `e2` | `0 6 16 rgba(0,0,0,.45)` | Toast، قوائم منسدلة |
| `e3` | `0 16 40 rgba(0,0,0,.55)` | Dialogs |

### التخطيط
| البند | القيمة |
|---|---|
| هامش الشاشة | 20 (16 لو العرض < 360) |
| مسافة بين الأقسام | 32 |
| Padding الكرت | 16 |
| فجوة بين المكونات | 8 / 12 |
| عرض المحتوى | Fluid على الموبايل، 560 كحد أقصى على التابلت |
| Poster grid | عمودين < 400، ثلاثة من 400 |
| Safe area | دايمًا جوه `SafeArea`، والـ bottom nav بيضيف الـ inset |

### Breakpoints
Compact `< 360` · Standard `360–399` · Large `≥ 400` · Tablet/Web `≥ 600`.
التصميم يتجرب على 320×640 و360×800 و412×915 على الأقل.

---

## 6. المكونات

كل مكون ليه حالات: **Default · Pressed · Focused · Disabled** (+ Loading/Error/Success حسب النوع).

### 6.1 الأزرار

| النوع | الشكل | الاستخدام |
|---|---|---|
| Primary | fill `red`، نص أبيض | إجراء واحد رئيسي في الشاشة |
| Secondary | fill `elevated` + حد `border` | إجراء ثانوي |
| Outlined | حد `sand` | بديل خفيف |
| Text | نص `redText` | إجراءات ثالثية (إلغاء، رجوع) |
| Destructive | fill `#B3262B`، نص أبيض + أيقونة | إلغاء حجز، حذف |
| Icon | دايرة 48×48 | إعجاب، إشعارات |
| FAB | Pill ارتفاع 56 | "احجز الآن" |

**المقاسات:** ارتفاع 48 · أقل عرض 96 · padding أفقي 20 · radius 12 · خط `labelLarge` · المسافة بين الأيقونة والنص 8.

| الحالة | السلوك |
|---|---|
| Pressed | `scale 0.98` في 90ms، الخلفية تغمق (primary → `burgundy`) |
| Focused | حلقة 2px `bone` بإزاحة 2px |
| Disabled | خلفية `surface`، نص `disabled`، من غير ظل |
| Loading | spinner 16px قبل النص، **العرض ثابت** والضغط متعطل |

### 6.2 الحقول (Inputs)

**المقاسات:** ارتفاع 52 · padding 16 · حد 1.5 · radius 12 · خلفية `charcoal` · النص `bodyLarge`.
عنوان الحقل (`labelMedium`، لون `sand`) فوق الحقل، ظاهر دايمًا. النص المساعد تحت (`bodySmall`، `ash`).

| الحالة | الشكل |
|---|---|
| Default | حد `border` |
| Focused | حد `redText` + حلقة 3px أحمر شفاف 25%، انتقال 160ms |
| Filled | زي Default والنص `bone` |
| Error | حد `error` + أيقونة ⚠ + جملة توضح الحل |
| Success | حد `success` + ✓، بعد التحقق مش أثناء الكتابة |
| Disabled | خلفية `surface`، نص `disabled` |
| Read-only | حد متقطع، خلفية شفافة |
| Empty | placeholder بلون `ash` |

الـ cursor `redText`، والـ selection أحمر شفاف 45%.

**الأنواع:**
- Email / Password (إظهار/إخفاء) / Phone (بادئة +20، اتجاه LTR دايمًا للأرقام).
- Search: شكل pill، أيقونة بحث، زرار مسح.
- OTP: 6 خانات 44×52، الانتقال للخانة التالية تلقائيًا، اتجاه LTR.
- Text area: 3 سطور على الأقل، نفس الحاوية.
- Dropdown / Select / Date picker: نفس الحاوية + chevron، ويفتحوا Bottom sheet على الموبايل.
- Checkbox 24×24 (radius 6) · Radio 24 دايرة · Switch 52×32، كلهم بعلامة داخلية (✓ / نقطة / موضع الـ thumb) مش بلون بس.

**التحقق (Validation):** يظهر عند فقدان الـ focus أو الإرسال، والرسالة تختفي أول ما المستخدم يعدّل. حركة الخطأ: تغيّر لون الحد في 160ms، من غير اهتزاز.

### 6.3 الكروت

| الكرت | المواصفات |
|---|---|
| **Movie poster** | نسبة **2:3**، radius 12، badge التقييم أعلى الجنب الأول، العنوان `titleMedium` تحت، metadata `bodySmall` |
| **Featured** | نسبة 16:9، overlay من تحت بس، العنوان `headlineLarge` Cormorant |
| **Trending / Coming soon** | نفس Poster مع badge "قريبًا" أو ترتيب |
| **Cinema / Showtime** | سطح `charcoal`، حد `border`، padding 16 |
| **Ticket** | سطح `elevated`، حد منقط فاصل بين البيانات والكود، كود الحجز + QR |
| **Review / Cast / Profile** | نفس وصفة الكروت: 12 radius + حد 1px + padding 16 |

الكرت عند الضغط: scale 0.98 + overlay `bone` 8%. (الـ hover على الويب: رفع للسطح درجة واحدة.)

### 6.4 Badges و Chips
- **Rating:** خلفية `ink` 82% + حد `border`، نجمة `brass` + رقم `numericRating`.
- **Age (PG-13):** حد `bone`، نص `labelSmall`، radius 4.
- **VIP:** حد وخط `brass`.
- **Genre chip:** pill بارتفاع 36؛ المختار = خلفية `bone` + نص `ink` + علامة ✓.

### 6.5 التنقل
| العنصر | القاعدة |
|---|---|
| Bottom nav | ارتفاع 64 + inset، 4 تبويبات. المختار: أيقونة معبّية + label `bone` + شريط أحمر 3px أعلى. غير المختار: `ash` |
| Top app bar | ارتفاع 56، العنوان `titleLarge`، يتقلص لـ 48 عند التمرير |
| Back | زرار 48×48، **ينعكس في RTL** |
| Segmented | حاوية 44، العنصر 36؛ المختار سطح `elevated` + حد |
| Transitions | Push: fade + slide 16px في 300ms · تبديل التبويب: fade 160ms |

### 6.6 Feedback
| المكون | المواصفات |
|---|---|
| **Dialog** | radius 20، سطح `elevated`، ظل `e3`، عرض أقصى 340. زرار destructive مش لازم يكون الزرار الوحيد |
| **Bottom sheet** | حواف علوية 20، مقبض 36×4، يتقفل بالسحب أو الضغط على الـ scrim |
| **Toast / Snackbar** | سطح `bone`، نص `ink`، 4 ثواني، فوق الـ bottom nav |
| **Tooltip** | ويب/ديسكتوب فقط، بعد 500ms، نص 12px |
| **Loading** | Spinner للإجراءات، Skeleton shimmer (1400ms) للقوائم والكروت |
| **Empty** | أيقونة + عنوان + سطر + زرار إجراء |
| **Error** | أيقونة ⚠ + "مقدرناش نحمّل الأفلام" + زرار "حاول تاني" |
| **Offline** | بانر `wine` دايم لحد رجوع الاتصال: "أنت أوفلاين. بنعرض الأفلام المحفوظة" |

### 6.7 كراسي السينما (الأهم)

**الحالات (كل حالة بشكل + لون):**

| الحالة | الشكل |
|---|---|
| Available | حد `sand`، يظهر رقم الكرسي |
| Selected | fill `red`، علامة ✓، scale 1.06 |
| Occupied | نمط خطوط مائلة + علامة ✕، حد `border`، غير قابل للضغط |
| VIP | حد `brass` + رقم `brass` |
| Unavailable / صيانة | زي Occupied مع `Semantics` مختلف |
| Couple (اختياري) | كرسي بعرض مزدوج، يتحسب كمقعدين |

**الأبعاد:** الكرسي مربع (aspect 1)، radius علوي 8 وسفلي 3 (شكل ضهر كرسي). الشبكة 8 صفوف (A–H) × 10 أعمدة، ممر 14px في النص، المسافة 5px بين الكراسي و6px بين الصفوف. الكرسي لا يقل عن 32px على شاشة 360px (الشبكة بتتمدد مع العرض، وفي أصغر من كده تتمرر أفقيًا بدل ما تصغر الكراسي).

**العناصر:** مؤشر الشاشة (قوس علوي `bone` 4px) + كلمة "الشاشة" · حروف الصفوف على الجانبين · مفتاح الألوان (Legend) · شريط الملخص: الكراسي المختارة + الإجمالي بـ `numericPrice` + زرار متابعة.

**السلوك:**
- ضغط: `scale 0.94`؛ اختيار: `scale 1.06` في 140ms.
- الحد الأقصى 6 كراسي، وعند السابع رسالة "حتى 6 كراسي في الحجز".
- الزرار معطل لحد اختيار كرسي واحد على الأقل.
- `Semantics` لكل كرسي: "كرسي A4، VIP، 140 ج.م، متاح/مختار/محجوز".
- الشبكة دايمًا LTR حتى في RTL (الصفوف حروف وأرقام).

### 6.8 مكونات الحجز
- **Date selector:** chips أفقية (7 أيام)، sticky تحت الـ app bar.
- **Showtime selector:** chips، الأوقات الممتلية معطّلة مع نص "ممتلئ".
- **Cinema selector:** كروت أو Bottom sheet بقايمة السينمات.
- **Quantity stepper:** − / رقم / +، أزرار 44×44، من 1 لـ 6.
- **Price breakdown:** سطور (نوع × عدد، رسوم، خصم) + سطر الإجمالي `numericPrice` بخط فاصل فوقه.
- **Payment method card:** حد `bone` للمختار، أيقونة الكارت + آخر 4 أرقام + الانتهاء.
- **Confirmation:** أيقونة نجاح + كود الحجز + أزرار "عرض التذكرة" (primary) و"الرجوع للرئيسية" (text).
- **Digital ticket:** كرت التذكرة + QR على خلفية بيضا (ضروري للقراءة)، وزيادة سطوع الشاشة اختياري.

---

## 7. الحركة (Motion)

| التفاعل | المدة | Curve | الغرض |
|---|---|---|---|
| ضغط زرار/كرت | 90ms | `easeOut` | تأكيد اللمس |
| Focus على حقل | 160ms | `easeOutCubic` | إظهار مكان الكتابة |
| اختيار كرسي | 140ms | `easeOut` | تأكيد الاختيار |
| Favorite | 220ms | `easeOutCubic` | تعبية + scale 1 → 1.15 → 1 |
| Dialog دخول / خروج | 220 / 160ms | `easeOutCubic` / `easeIn` | fade + scale 0.96 → 1 |
| Bottom sheet | 280ms | `easeOutQuart` | تنزلق من الحافة اللي جت منها |
| Page push | 300ms | `easeInOut` | fade + slide 16px |
| Skeleton | 1400ms loop | linear | المحتوى جاي |
| Image load | 200ms | `easeOut` | fade-in بعد التحميل |

**القواعد:** الحركة ترد على فعل المستخدم، ممنوع حركة دخول زخرفية للأقسام. مفيش bounce زيادة. لو الجهاز عامل "تقليل الحركة" (`MediaQuery.disableAnimations`) نستبدل الحركات بـ fade بسيط أو نلغيها.

---

## 8. التمرير (Scrolling)

- **رأسي:** Physics الافتراضية للمنصة (clamping أندرويد، bouncing iOS).
- **Carousels الأفقية:** padding أول 20، فجوة 12، snap للكرت، من غير انجراف رأسي.
- **Nested scroll:** استخدام `CustomScrollView` + Slivers بدل ListView جوه ListView، و`NeverScrollableScrollPhysics` فقط عند الضرورة.
- **App bar:** يتقلص عند التمرير، والـ bottom nav يفضل ظاهر.
- **Sticky:** Date وShowtime selectors تحت الـ app bar.
- **Pull-to-refresh:** في Home و My Tickets، المؤشر أحمر.
- **Scroll restoration:** كل تبويب يحافظ على موضعه (`IndexedStack` + `PageStorageKey`).
- **Scrollbar:** ظاهر على الويب/الديسكتوب فقط.

### Hover (ويب/ديسكتوب فقط)
زرار: تفتيح الخلفية درجة · كرت: سطح أعلى درجة · بوستر: scale 1.02 · أيقونة: خلفية `bone` 8% · تنقل: لون `bone`. على الموبايل المقابل هو feedback الضغط (الـ ripple/scale)، ومفيش hover وهمي.

---

## 9. الصور (Image Art Direction)

| النوع | النسبة | مصدر TMDB | ملاحظات |
|---|---|---|---|
| Poster (قوائم) | 2:3 | `w342` | `BoxFit.cover` داخل صندوق 2:3، radius 12 |
| Poster (تفاصيل) | 2:3 | `w500` | |
| Backdrop / Featured | 16:9 | `w780` | overlay من تحت بس لمكان النص |
| Cast portrait | 1:1 أو 2:3 | `w185` | دايرة في القوايم الصغيرة |
| Cinema / Promo | 16:9 | محلي | صور حقيقية بس |

**القواعد:**
- استخدم بوسترات TMDB الحقيقية فقط، وممنوع صور مولّدة بدلها.
- ممنوع تمدد أو تشويه النسبة، وممنوع قص البوستر لمربع.
- الـ overlay (gradient `ink` 0 → 0.95) بس فوق الصور اللي عليها نص.
- **Loading:** skeleton بنفس النسبة. **Error / null path:** سطح `surface` + رمز Cue بلون `disabled` في النص (شكل Fallback في الصفحة).
- التخزين المؤقت بـ `cached_network_image` + `fadeInDuration` 200ms + `errorWidget` دايمًا.
- الواجهة لازم تفضل قوية بصريًا حتى لو كل الصور فشلت.

---

## 10. إمكانية الوصول (Accessibility)

- التباين: النص العادي 4.5:1 على الأقل، والنص الأساسي 7:1.
- أقل مساحة لمس **48×48** (`MaterialTapTargetSize.padded` أو `SizedBox` يضمنها).
- `Semantics` لكل عنصر تفاعلي: الكراسي، الأزرار الأيقونية، التقييم ("تقييم 8.1 من 10")، الـ favorite ("أضف للمفضلة" / "شيل من المفضلة").
- الحالة مش باللون وحده: ✓ / ✕ / أيقونة ⚠ / نص.
- Focus ring واضح (2px `bone`) وترتيب Tab منطقي على الويب؛ الـ keyboard: Enter/Space للتفعيل، الأسهم للكراسي (اختياري).
- رسائل الأخطاء تتقرا بـ `liveRegion`.
- الـ layouts تتحمل text scale حتى 200%.

---

## 11. RTL والعربي

- كل الـ padding والـ alignment بـ `EdgeInsetsDirectional` و`AlignmentDirectional`، ممنوع `left/right` الثابتة.
- الأيقونات الاتجاهية (رجوع، chevron، أسهم) تنعكس. **ما تنعكسش:** الساعة، التذكرة، اللوجو، علامات ✓/✕، أيقونة البحث.
- الأرقام (أسعار، تليفون، OTP، كود الحجز، خريطة الكراسي) تتعرض LTR داخل النص العربي.
- العملة بعد الرقم: `280 ج.م`. التواريخ بـ `intl` حسب الـ locale.
- الخطوط: Amiri للعناوين الكبيرة العربية، وPlex Arabic للواجهة.
- كل شاشة تتجرب في اللغتين قبل ما تتقفل.

---

## 12. التنفيذ في Flutter

### الهيكل المقترح (يتكيّف مع المشروع الحالي)
```
lib/core/
├─ theme/
│  ├─ app_colors.dart        # AppColors.*
│  ├─ app_typography.dart    # AppTypography.* (TextTheme)
│  ├─ app_spacing.dart       # AppSpacing.*
│  ├─ app_radius.dart        # AppRadius.*
│  ├─ app_shadows.dart       # AppShadows.*
│  └─ app_theme.dart         # ThemeData (dark أساسي)
└─ design_system/
   ├─ buttons/               # AppButton (variant, loading, icon)
   ├─ inputs/                # AppTextField (+ OTP, Search)
   ├─ cards/                 # PosterCard, FeaturedCard, TicketCard
   ├─ navigation/            # AppBottomNav, AppSegmented
   ├─ feedback/              # AppDialog, AppSheet, AppToast, EmptyState, ErrorState
   ├─ cinema/                # SeatMap, SeatItem, SeatLegend
   └─ booking/               # DateChips, ShowtimeChips, PriceBreakdown, Stepper
assets/
├─ logo/                     # ملفات SVG
└─ fonts/                    # Cormorant, Amiri, IBM Plex Sans Arabic
```

### ربط الـ tokens بـ `ThemeData`
| Flutter | يتاخد من |
|---|---|
| `colorScheme.surface` | `AppColors.charcoal` |
| `scaffoldBackgroundColor` | `AppColors.ink` |
| `colorScheme.primary` / `onPrimary` | `red` / `Colors.white` |
| `colorScheme.secondary` | `brass` |
| `colorScheme.error` | `error` |
| `colorScheme.onSurface` | `bone` |
| `dividerColor` | `border` |
| `textTheme` | `AppTypography` (displayLarge … labelSmall) |
| `filledButtonTheme` / `outlinedButtonTheme` / `textButtonTheme` | مقاسات 6.1 |
| `inputDecorationTheme` | مقاسات 6.2 (حدود الحالات الأربعة) |
| `bottomNavigationBarTheme` | 6.5 |
| `dialogTheme` / `bottomSheetTheme` | radius `lg`، سطح `elevated` |
| `snackBarTheme` | 6.6 |

### الخطوط
- الأفضل **تضمين ملفات الخطوط في `assets/fonts`** عشان التطبيق يشتغل أوفلاين. مكتبة `google_fonts` بتحمّل من الإنترنت وقت التشغيل، فاستخدمها في التطوير بس.
- `AppTypography` يختار الخط الصح حسب `Locale` (Amiri للعناوين العربي، Cormorant للاتيني).

### قواعد الكود
1. ممنوع `Color(0x...)` أو `EdgeInsets.all(13)` أو `BorderRadius.circular(10)` في الشاشات. اقرأ من الـ tokens.
2. أي شكل بيتكرر أكتر من مرة يتحول لـ widget في `design_system/`.
3. المكونات تاخد `variant` و`isLoading` و`semanticLabel` وتتعامل مع الاتجاه تلقائيًا.
4. `const` constructors حيثما أمكن.
5. كل مكون جديد يتضاف أولًا في `design-system.html` ثم في الكود (أو العكس)، والاتنين لازم يفضلوا متطابقين.

---

## 13. Do / Don't

| ✅ Do | ❌ Don't |
|---|---|
| استخدم الـ tokens بالاسم | اكتب ألوان أو مسافات خام |
| عنصر أحمر مميز واحد في الشاشة | ألوان حمرا في كل مكان |
| سيب البوستر يجيب اللون | تحط overlay أو فلتر على البوستر |
| Fallback لكل صورة | تسيب مربع فاضي لو الصورة فشلت |
| وضّح الحالة بشكل وعلامة | تعتمد على اللون وحده |
| جرّب RTL و LTR | تصمم لاتجاه واحد |
| حركة قصيرة ردًا على فعل | حركات دخول زخرفية |
| استدارة مختلفة حسب الحجم | نفس الـ radius على كل حاجة |
| كرت مختلف حسب المحتوى | نفس الكرت المستدير في كل شاشة |

---

## 14. قائمة المراجعة قبل التسليم

- [ ] كل الألوان والمسافات والـ radius من الـ tokens (بحث في الكود عن `Color(0x` و`EdgeInsets.all(` برقم خام).
- [ ] الشاشة اتجربت على 320 و360 و412 عرض، من غير overflow.
- [ ] LTR و RTL متجربين، والأيقونات الاتجاهية بتنعكس.
- [ ] كل حقل: Default وFocused وError وDisabled شغالين.
- [ ] الكراسي: 5 حالات واضحة، الحد 6 شغال، الـ Semantics موجودة.
- [ ] كل صورة ليها loading وfallback، والبوستر بنسبة 2:3.
- [ ] مناطق اللمس 48×48 على الأقل.
- [ ] الحركات بالمدد المكتوبة، وبتتعطل مع "تقليل الحركة".
- [ ] `flutter analyze` نظيف.
- [ ] الصفحة `design-system.html` متطابقة مع الكود.

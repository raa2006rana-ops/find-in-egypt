# Find In Egypt 🇪🇬 — الأساس (Foundation)

تطبيق Flutter (لغة Dart) + Firebase لتطبيق المفقودات. الخطوة دي فيها 4 شاشات من 17:
**Splash، Login، Sign Up، Home** + التنقل + ربط Firebase.

## أولاً: التطبيق شغال إزاي (الصورة الكبيرة)
1. `main.dart` بيشغل Firebase وبعدين يفتح `AuthGate`.
2. `AuthGate` بيعرض Splash ثانيتين، وبعدها بيسأل Firebase: "في مستخدم مسجل دخول؟"
   - أيوه ← `MainShell` (الشاشة الرئيسية + الشريط اللي تحت).
   - لأ ← `LoginScreen`.
3. لما المستخدم يسجل دخول أو يخرج، Firebase بيبلّغ التطبيق لوحده (Stream) والشاشة بتتبدل أوتوماتيك. مفيش حاجة بنعملها يدوي.

## ثانياً: شرح كل ملف (للمناقشة مع الدكتور)
| الملف | وظيفته بالبساطة |
|---|---|
| `lib/main.dart` | نقطة البداية. بيشغل Firebase، وفيه `AuthGate` اللي بيقرر نعرض Login ولا Home. |
| `lib/firebase_options.dart` | مفاتيح مشروع Firebase. دلوقتي placeholder، وأمر `flutterfire configure` بيكتبه بمفاتيحك. |
| `lib/theme.dart` | الألوان والستايل (أزرق غامق، أحمر للمفقود، أخضر للموجود) في مكان واحد. |
| `lib/services/auth_service.dart` | كل كلام Firebase Auth: دخول، إنشاء حساب، جوجل، نسيت الباسورد، خروج. وبيحفظ بيانات المستخدم في Firestore. وفيه رسايل الأخطاء بالعربي. |
| `lib/widgets/common.dart` | عناصر بنكررها: اللوجو، العنوان، حقل الإدخال، زرار جوجل. |
| `lib/screens/splash_screen.dart` | شاشة 1: البداية. |
| `lib/screens/login_screen.dart` | شاشة 2: الدخول. فيه Form بيتحقق من الإيميل والباسورد قبل ما يبعت لـ Firebase. |
| `lib/screens/signup_screen.dart` | شاشة 3: إنشاء حساب. بيتأكد إن الباسورد وتأكيده متطابقين. |
| `lib/screens/main_shell.dart` | الشريط السفلي (Home / Search / My Reports / Profile). Profile فيه Log Out مؤقتاً. |
| `lib/screens/home_screen.dart` | شاشة 4: الرئيسية. فيها زرارين Lost/Found وآخر 5 بلاغات من Firestore لحظياً. |
| `firestore.rules` | قواعد الأمان: كل واحد يشوف بياناته بس، ويعدل بلاغاته هو بس. |

## ثالثاً: مصطلحات ممكن الدكتور يسألك عنها
- **Widget**: أي حاجة على الشاشة (زرار، نص، صفحة). التطبيق كله widgets جوه widgets.
- **StatelessWidget / StatefulWidget**: الأول ثابت (Splash)، التاني بيتغير (Login لأن فيه loading وإظهار الباسورد).
- **Stream / StreamBuilder**: قناة بيجيلها بيانات على طول. بنستخدمها في حالة الدخول وفي البلاغات، فالشاشة بتتحدث لوحدها.
- **Navigator.push / pop**: الانتقال لشاشة جديدة والرجوع منها.
- **Firebase Auth**: خدمة جاهزة من جوجل للتسجيل والدخول، فمش محتاجين نبني سيرفر ونخزن الباسوردات.
- **Cloud Firestore**: قاعدة بيانات NoSQL على السحابة. البيانات في Collections (زي `users`, `reports`) وكل واحد فيها Documents.
- **Wireless**: التطبيق موبايل بيتصل بالإنترنت (Wi-Fi/4G) بسيرفرات Firebase. الـ GPS والخرائط (للأمانات) هتيجي في الخطوة الجاية.

## رابعاً: خطوات Firebase (لازم انتي اللي تعمليها، مرة واحدة)
1. ادخلي https://console.firebase.google.com بحساب جوجل بتاعك ← **Add project** ← اسمه `find-in-egypt` ← كملي (Analytics اختياري).
2. من القائمة **Build ← Authentication ← Get started**، وفعّلي **Email/Password** و **Google** (Google: اختاري إيميل الدعم واحفظي).
3. **Build ← Firestore Database ← Create database** ← اختاري **Production mode** ← أقرب منطقة (مثلاً `eur3`).
4. في Firestore ← تبويب **Rules** ← الصقي محتوى ملف `firestore.rules` ← **Publish**.
5. على جهازك، ثبتي Firebase CLI و FlutterFire:
   ```
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
6. جوه فولدر المشروع:
   ```
   flutterfire configure
   ```
   اختاري مشروع `find-in-egypt` والمنصات (android, ios, web). ده بيستبدل `firebase_options.dart` بالمفاتيح الحقيقية.
7. للدخول بجوجل على أندرويد: ضيفي SHA-1 في إعدادات المشروع (Project settings ← Your apps ← Android). الأمر: `cd android && ./gradlew signingReport`.

## خامساً: التشغيل
```
flutter pub get
flutter run            # على موبايل أو محاكي
flutter run -d chrome  # على المتصفح (أسهل للتجربة)
```
لازم Flutter محدّث (Dart 3.14 أو أحدث): `flutter upgrade`.

## اللي جاي (الخطوات الجاية)
نموذج بلاغ مفقود/موجود، البحث والفلاتر، تفاصيل البلاغ، My Reports، Profile، الإشعارات، الإعدادات، ومراكز الأمانات بالخرائط والـ GPS.

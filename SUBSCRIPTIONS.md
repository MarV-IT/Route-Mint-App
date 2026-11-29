# Підписка MarV Route Pro

Продажі **увімкнені в коді на обох платформах** у версії 1.0.4+15. Публічні ключі RevenueCat стоять у `lib/core/subscription/subscription_config.dart`: `goog_…` для Android (вписано 2026-11-24) і `appl_…` для iPhone (вписано 2026-11-26). У збірці з ключем Pro дає лише підписка магазину.

- **Android.** Збірку 1.0.4 (15) спершу перевіряють у внутрішньому тестуванні Google Play покупкою акаунта зі списку тестувальників ліцензій. До цього її не можна давати відкритому тестуванню чи в продакшн. Опублікована у відкритому тестуванні збірка 1.0.3 (14) ключа не має, там Pro безкоштовний.
- **iPhone.** Збірку з ключем `appl_…` власник уперше запустив з Xcode на своєму iPhone 2026-11-29. За його словами, екран Pro показав тарифи з цінами, а покупка зупинилася на вікні входу Apple і не завершилася (блок Г, крок 4 розділу нижче). Комп'ютер з Windows, де готували код, iOS не збирає. Непідписана збірка iOS у GitHub Actions пройшла для комітів `8bbb02d` (переглянуто 2026-11-28) і `d005551` (запуск 46285170655, переглянуто 2026-11-29). Покупка через StoreKit, перевірка права на пробний період, вікно кодів і посилання на керування підпискою написані, але не перевірені. Доказом буде перша тестова покупка в Sandbox. Кроки є в розділі [Перевірка підписки на iPhone](#перевірка-підписки-на-iphone).
- **Справжні продажі на iPhone** почнуться лише після схвалення Apple: підписки ще не подано на розгляд. В App Store зараз версія 1.0.0 (збірка 8), завантажена 2026-09-20. Збірка для iPhone з цього коду замикає Pro-функції за підпискою, тож її не можна випускати в App Store, доки підписки не схвалені: купити їх там було б неможливо.
- **Вхід на iPhone.** Кнопка «Продовжити з Apple» (Sign in with Apple) є в коді, лише для iPhone та iPad. Її **ще жодного разу не запускали на iPhone чи Mac**. Apple у Firebase Authentication і можливість Sign in with Apple для App ID `com.marvroute.app` увімкнено (переглянуто 2026-11-28). На кнопці стоїть файл логотипа Apple, а кнопки Apple й Google на iPhone та iPad стоять над формою e-mail (зміна від 2026-11-28; ліцензійну угоду Apple на файли логотипа власник прийняв того самого дня, див. крок 9). Що лишилося власникові, є в розділі [Вхід через Apple: що зробити власнику](#вхід-через-apple-що-зробити-власнику). На Android цієї кнопки немає.

Для перевірки без магазину лишається RevenueCat Test Store проєкту **MarV Route** (`d227f0f3`).

## Тестовий APK із RevenueCat Test Store (перевірка без магазину)

- Наявний entitlement: **`marv_route_pro`**. Обидва продукти `monthly` та `yearly` прив’язані до нього; offering `default` містить пакети `$rc_monthly` та `$rc_annual`. Налаштування перевірено у RevenueCat 2026-11-14; наявні продукти не змінювалися.
- Публічний ключ Test Store передається лише під час збірки через `REVENUECAT_API_KEY`. Банківська картка не потрібна; екран Pro пояснює тестовий режим. Ціни завантажуються з RevenueCat.
- **Для Test Store потрібна debug-збірка.** RevenueCat навмисно завершує release-збірку з тестовим ключем. Не публікувати цей APK у Google Play. Див. [документацію Test Store](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store).
- Для оновлення попереднього підписаного APK без видалення даних debug-збірку можна підписати наявним ключем із `android/key.properties`:

  ```powershell
  flutter build apk --debug --android-project-arg=signDebugWithReleaseKey=true --dart-define=REVENUECAT_API_KEY=test_...
  ```

- На Android: встановити APK поверх попередньої версії, увійти, відкрити Профіль → Pro й обрати тариф. У тестовому вікні перевірити успіх, помилку та скасування; далі перезапуск, відновлення покупки й перехід A → B → A. Тестові підписки поновлюються та закінчуються прискорено.
- **Тестова підписка сама закінчується, і застосунок повертається на Free. Це поведінка Test Store, а не помилка.** Місячна поновлюється кожні 5 хвилин і зникає приблизно за пів години, річна поновлюється щогодини і зникає приблизно за 5 годин (перевірено в історії покупця в RevenueCat 2026-11-18). У справжніх магазинах підписка поновлюється щомісяця чи щороку, доки користувач її не скасує. Для тривалої перевірки Pro без повторних покупок: RevenueCat → Customers → потрібний акаунт → Entitlements → Grant.
- На iOS той самий ключ працює через `flutter run --debug --dart-define=REVENUECAT_API_KEY=test_...` на Mac із Xcode. TestFlight потребує справжнього ключа App Store (він уже в коді) та sandbox-продуктів.

## Запуск за реальні гроші

Рішення від 2026-11-14:

- **Тарифи:** місячний 4,99 USD, річний 44,99 USD.
- **Пробний період:** перші 7 днів безкоштовно на обох тарифах, далі списання.
- **Промокоди:** офіційні коди магазинів (Google Play promo codes, App Store offer codes).
- **Платформи:** Android та iOS.

### Стан на 2026-11-26

Перевірено в консолях через браузер власника. Google Play і RevenueCat: востаннє 2026-11-23 і 24. App Store Connect: 2026-11-26 (версія в продажу, TestFlight, статус і дані обох підписок, назва групи, тестові покупці, App Privacy, угода, сповіщення сервера). Угоду Paid Apps, вступні пропозиції, рівні в групі, пропозицію для кодів і ключ In-App Purchase востаннє дивилися 2026-11-23. У RevenueCat 2026-11-26 дивилися лише рядок про сповіщення Apple. Ціни в інших валютах магазини перерахували самі.

| Крок | Стан |
| --- | --- |
| Google Play: обліковий запис продавця | є, сторінка «Підписки» відкрита |
| Google Play: підписка `marvroute_pro` («MarV Route Pro») | створена |
| Google Play: базовий план `monthly` | активний, 4,99 USD, 175 країн, позначений «зі зворотною сумісністю» (на нього лягають промокоди) |
| Google Play: базовий план `annual` | активний, 44,99 USD, 175 країн |
| Google Play: пропозиції `monthly-trial-7d` та `annual-trial-7d` | активні: 7 днів безкоштовно для тих, хто ніколи не мав цієї підписки |
| Google Play: промокоди | акція «Pro 30 days free - launch» (`131843767`): 100 одноразових кодів, 30 днів безкоштовно, діє з 2026-11-25 до 2027-11-23. Файл із кодами власник завантажує сам на сторінці акції |
| Google Play: тестувальники ліцензій | позначено список `test user` (16 акаунтів): їхні покупки тестові, без списання |
| App Store Connect: угода Paid Apps, банк, податки | активні (угода до 2027-08-17) |
| App Store Connect: `marvroute_pro_monthly` (`6835054601`) | 175 країн, 4,99 USD, вступна пропозиція «1 тиждень безкоштовно»; назва й опис English (U.S.) є; знімка екрана й нотаток для перевірки немає; статус Prepare for Submission |
| App Store Connect: `marvroute_pro_annual` (`6835054859`) | 175 країн, 44,99 USD (1 Year Upfront), вступна пропозиція «1 тиждень безкоштовно»; назва й опис English (U.S.) є; знімка екрана й нотаток для перевірки немає; статус Prepare for Submission |
| App Store Connect: рівні в групі `22581431` | обидва тарифи на рівні 1 (збережено й перевірено після перезавантаження сторінки) |
| App Store Connect: назва групи для показу | English (U.S.): «MarV Route Pro» (перевірено 2026-11-26) |
| App Store Connect: коди пропозицій | пропозиція «Promo 1 month free 2026-11» на місячній підписці створена (1 місяць безкоштовно, нові, чинні й колишні підписники, без вступної пропозиції, далі автопоновлення). **Самі коди Apple дозволяє створити лише після схвалення підписки** і коли застосунок у стані Ready for Distribution |
| App Store Connect: знімок екрана й нотатки для перевірки, подання | не зроблено; сторінка підписки каже, що першу підписку подають разом із новою версією застосунку |
| App Store: версія в продажу | 1.0.0 (8), завантажена 2026-09-20. Вона ж єдина збірка в TestFlight. Груп тестувальників у TestFlight немає |
| App Store Connect: тестові покупці (Sandbox) | ще не створено |
| App Store Connect: App Privacy | заявлено Precise Location, Email Address, User ID, Other User Content. Purchases не заявлено |
| App Store Connect: угода й політика | стандартна угода Apple (Standard License Agreement); поле Privacy Policy URL веде на сторінку конфіденційності сайту |
| App Store Connect: ключ In-App Purchase | створений власником і завантажений у RevenueCat |
| RevenueCat: застосунок Google Play (`appd99e1f0754`) | файл доступу Google завантажено, статус **Valid credentials** (читає підписки й базові плани, може перевіряти покупки); продукти мають статус Published |
| Google Play: сповіщення в реальному часі | увімкнено: тема `projects/marv-512617/topics/Play-Store-Notifications`, RevenueCat отримав тестове сповіщення 2026-11-24 05:41 UTC. Для цього в проєкті Google Cloud `marv-512617` увімкнено Cloud Pub/Sub API, а акаунту `google-play-developer-notifications@system.gserviceaccount.com` надано роль Pub/Sub Publisher на темі |
| RevenueCat: застосунок App Store (`app74848cff58`) | створений власником, ключ In-App Purchase має статус **Valid credentials**. Ключа App Store Connect API немає, тому статус продуктів «Could not check» (це не заважає покупкам) |
| App Store: сповіщення сервера | підключено власником 2026-11-26: у App Store Connect → App Information → App Store Server Notifications поля Production Server URL і Sandbox Server URL мають однакову адресу RevenueCat. RevenueCat поки показує «No notifications received». Це очікувано до першої покупки, тож доставку ще не доведено |
| RevenueCat: продукти | Google Play: `marvroute_pro:monthly`, `marvroute_pro:annual`; App Store: `marvroute_pro_monthly`, `marvroute_pro_annual` (усі створені вручну) |
| RevenueCat: entitlement `marv_route_pro` | прив'язані тестові `monthly`, `yearly`, обидва продукти Google Play і обидва продукти App Store |
| RevenueCat: offering `default` (поточний) | `$rc_monthly`: тестовий + `marvroute_pro:monthly` + `marvroute_pro_monthly`; `$rc_annual`: тестовий + `marvroute_pro:annual` + `marvroute_pro_annual` |
| Ключі в коді | `goog_…` вписано 2026-11-24 (версія 1.0.4+15), ключ перевірено запитом до RevenueCat: відповідає й бачить обидва тарифи. `appl_…` вписано 2026-11-26 і того ж дня перевірено таким самим запитом: RevenueCat відповідає й бачить `marvroute_pro_monthly` та `marvroute_pro_annual`, обидва прив'язані до `marv_route_pro`. Запит перевіряє лише ключ і налаштування RevenueCat. Збірку для iPhone з цим ключем на пристрої ще не запускали |

### Що може зробити лише власник акаунтів

Зроблено власником 2026-11-23: файл доступу Google і ключ Apple In-App Purchase завантажені в RevenueCat, список тестувальників ліцензій позначено.

Зроблено власником 2026-11-26: сповіщення сервера Apple підключено для Production і Sandbox. У вікні App Store Connect є лише поле адреси, версію сповіщень вибирати не треба.

Лишилося:

1. **Файл із промокодами Google Play:** Монетизація → Промокоди → «Pro 30 days free - launch» → «Завантажити коди».
2. **Тестова покупка** акаунтом зі списку тестувальників у збірці з ключем `goog_…` у внутрішньому тестуванні (після підготовки збірки).
3. **RevenueCat:** підтвердити email акаунта, якщо нагадування ще висить.
4. **iPhone:** тестова покупка в Sandbox, TestFlight для інших людей і підготовка до розгляду Apple. Усі кроки є в розділі [Перевірка підписки на iPhone](#перевірка-підписки-на-iphone). Після першої тестової покупки перевірити в RevenueCat, що напис «No notifications received» зник.
5. **Вхід через Apple на iPhone:** налаштування відкликання доступу в Apple Developer і Firebase (кроки 5–7), перша перевірка на пристрої і прочитати повний текст ліцензійної угоди Apple на файли логотипа (крок 9). Кроки є в розділі [Вхід через Apple: що зробити власнику](#вхід-через-apple-що-зробити-власнику).

### Промокоди

- **Google Play:** Монетизація → Промокоди. Код дає безкоштовний період від 3 до 90 днів; спосіб оплати потрібен, після періоду підписка стає платною (місячний план, 4,99 USD).
  - Створено 100 одноразових кодів на 30 днів (акція `131843767`). Кількість і тип кодів після створення не змінюються; акцію можна призупинити.
  - Одноразові коди активуються в Play Store або за посиланням `https://play.google.com/redeem?code=КОД`. Консоль показує ліміт 10 000 кодів на квартал для підписки.
  - Власний код на багато активацій (від 2 000 до 99 999) вводиться лише на екрані оплати Google Play у застосунку.
  - **Не роздавати коди, доки не вийшла збірка з увімкненими платежами:** у збірці 14 Pro безкоштовний і застосунок магазин не питає, а Google після 30 днів почне списувати гроші.
- **App Store:** пропозиція для кодів створена на `marvroute_pro_monthly`. Одноразові коди (кількість і строк дії до 6 місяців задаються під час створення) стануть доступні після схвалення підписки. За [довідкою Apple](https://developer.apple.com/help/app-store-connect/manage-subscriptions/set-up-subscription-offer-codes) одна партія містить від 500 до 25 000 кодів, а нові коди можуть запрацювати лише за годину. Посилання для активації: `https://apps.apple.com/redeem?ctx=offercodes&id=6803331782&code=КОД`.
  - Для перевірки в Apple є окремі тестові коди (Sandbox Codes). Чи дасть Apple створити їх до схвалення підписки, не підтверджено. Як їх створити й активувати, написано в розділі [Перевірка підписки на iPhone](#перевірка-підписки-на-iphone).
- **У застосунку:** кнопка «Маю промокод» на екрані Pro. На Android вона передає код у Google Play. На iPhone вона відкриває системне вікно App Store для кодів.
  - Справжніх кодів App Store ще немає, тож на iPhone у цьому вікні поки нічого активувати.
  - RevenueCat [попереджає](https://www.revenuecat.com/docs/subscription-guidance/subscription-offers/ios-subscription-offers), що це вікно Apple нестабільне, особливо в Sandbox і TestFlight, і може не з'явитися, якщо на пристрої ще не відкривали App Store. Застосунок не дізнається, чи вікно показалося. Запасний шлях: посилання для активації вище, а після повернення в застосунок кнопка «Відновити покупку».
- **Безкоштовний Pro без картки й без строку** для окремих людей: RevenueCat → Customers → Grant entitlement. Коду для цього немає.

## Перевірка підписки на iPhone

Розділ написано для власника, який не є розробником. Назви меню подано англійською, як у документації Apple та в App Store Connect. На iPhone з українським інтерфейсом ті самі пункти перекладені.

Головне:

- **Тестувати можна вже зараз.** Перевірка в Sandbox не потребує подання підписок на розгляд Apple ([Apple TN3186](https://developer.apple.com/documentation/technotes/tn3186-troubleshooting-in-app-purchases-availability-in-the-sandbox)). TestFlight використовує той самий Sandbox ([Apple: TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testing-subscriptions-and-in-app-purchases-in-testflight)), і в тестових середовищах Apple гроші не списуються ([Apple: тестові середовища](https://developer.apple.com/documentation/storekit/testing-at-all-stages-of-development-with-xcode-and-the-sandbox)).
- **Справжня платна підписка можлива лише після схвалення Apple.** Першу підписку подають разом із новою версією застосунку і з її групою ([Apple: подання](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-in-app-purchase)). Доти версія з App Store нічого не продасть.
- **На пристрої бачили лише початок.** 2026-11-29 власник запустив збірку з Xcode на своєму iPhone: екран Pro показав тарифи з цінами, а покупка зупинилася на вікні входу Apple (блок Г, крок 4). Решту зібрано з документації Apple, RevenueCat і Flutter та з читання коду. Перша завершена тестова покупка з частини 1 покаже, чи все налаштовано правильно. Де документація не дає відповіді, так і написано: «не підтверджено».

Що треба мати:

- MacBook з Xcode 26 або новішим: збірки, зібрані старішим Xcode, App Store Connect не приймає ([Apple](https://developer.apple.com/news/upcoming-requirements/)).
- Flutter 3.47.2, як на комп'ютері з Windows і в CI. Якщо `flutter --version` показує іншу версію, спершу встановити 3.47.2 і лише потім продовжувати. Зі старішим Flutter і Xcode 27 збірка може зупинитися на бібліотеках RevenueCat ([RevenueCat](https://www.revenuecat.com/docs/known-store-issues/xcode-27/cocoapods-deployment-target-error)).
- CocoaPods, встановлений на MacBook: команда `pod --version` показує номер.
- iPhone з iOS 16 або новішим і кабель. Про iOS 15 див. пункт про Shared Secret у частині 3.
- Доступ до App Store Connect з роллю Account Holder, Admin, App Manager або Developer.

### Частина 1. Свій iPhone через MacBook

**А. Перевірити App Store Connect (один раз)**

1. Відкрити **Business**. Угода **Paid Apps**, банківський рахунок і податкові форми мають бути **Active**. Без цього тарифи не завантажаться ([Apple TN3186](https://developer.apple.com/documentation/technotes/tn3186-troubleshooting-in-app-purchases-availability-in-the-sandbox)).
2. Відкрити **Apps** → MarV Route → **Monetization** → **Subscriptions** → групу підписок. Станом на 2026-11-26 група має назву для показу (Subscription Group Display Name) мовою English (U.S.): `MarV Route Pro`. Для подання така назва потрібна ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/submitting-ios-subscription-app)). Перевіряти ще раз треба лише після змін.
3. Станом на 2026-11-26 кожна з двох підписок має ціну, усі країни й локалізацію English (U.S.) з назвою (Display Name) та описом (Description). Для тестів у Sandbox Apple називає такий мінімум: reference name, product ID, локалізована назва й ціна ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)). Перевіряти ще раз треба лише після змін.
4. Статус **Prepare for Submission** до подання нормальний; станом на 2026-11-26 його мають обидві підписки. Він не показує, чи всі дані заповнені ([Apple: статуси](https://developer.apple.com/help/app-store-connect/reference/in-app-purchases-and-subscriptions/in-app-purchase-statuses)), тому дані з пунктів 2 і 3 дивилися окремо.
5. Знімок екрана й нотатки для перевірки (Review Information) потрібні для подання. Станом на 2026-11-26 їх немає на жодній підписці. Apple описує їх як дані лише для перевірки. Чи може їх відсутність завадити завантаженню тарифів у Sandbox, не підтверджено. Якщо тарифи не з'являться, додати їх і спробувати знову.
6. Після будь-якої зміни зачекати до години: стільки зміни можуть іти до Sandbox ([Apple](https://developer.apple.com/help/app-store-connect/manage-in-app-purchases/view-and-edit-in-app-purchase-information)).

**Б. Створити тестового покупця**

1. App Store Connect → **Users and Access** → **Sandbox** → **Test Accounts** → **Add Test Account**. Станом на 2026-11-26 тестових покупців ще немає. Довідка Apple називає цю кнопку «+» або Create Test Accounts ([Apple](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/create-a-sandbox-apple-account)). Заповнити ім'я, прізвище, e-mail, пароль і країну.
2. E-mail має бути таким, що ніколи не був Apple Account і ним нічого не купували в App Store. Підійде адреса з плюсом на наявній скриньці, якщо пошта таке підтримує: до свого імені перед знаком @ дописати `+sandbox1`.
3. Пароль записати одразу. Ім'я, e-mail і пароль потім змінити не можна.
4. Цього покупця не вводити в основні налаштування Apple Account чи iCloud на iPhone. Він потрібен лише у вікні покупки й у меню Developer.
5. **Увійти ним заздалегідь, до покупки.** На iPhone: **Settings** → **Developer** → унизу екрана **Sandbox Apple Account** → **Sign In**. Задокументовано: Apple пише, що для збірки, запущеної з Xcode, тестовий покупець з'являється в **Settings** → **Developer** після першої спроби покупки на цьому пристрої, і що виходити зі звичайного Apple Account не треба ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)). Спроба покупки на iPhone власника вже була 2026-11-29, тож пункт має бути на місці. Слова «унизу екрана» й кнопку **Sign In** Apple наводить на тій самій сторінці в кроках для TestFlight; де саме цей пункт стоїть для збірки з Xcode, вона не пише. RevenueCat називає той самий шлях для iOS 18 і новішого, а для старіших, починаючи з iOS 13, **Settings** → **App Store** → **Sandbox Account** ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/sandbox/apple-app-store)). Меню **Developer** видно, коли ввімкнено Developer Mode (блок В, крок 2).
6. Якщо там уже показано інший акаунт, спершу вийти з нього там само, а потім увійти тестовим покупцем. Це порада розробника: Apple такого кроку для збірки з Xcode не описує.

**В. Підготувати MacBook і iPhone**

1. На MacBook відкрити Термінал у теці проєкту й виконати по черзі:

   ```sh
   git status
   git pull
   flutter --version
   flutter pub get
   flutter build ios --debug --config-only --no-codesign
   open ios/Runner.xcworkspace
   ```

   Перша команда показує незбережені зміни на MacBook. Якщо вона називає файли в теці `ios/`, далі не йти: `git pull` може зупинитися, бо нова версія теж змінює `ios/Runner.xcodeproj/project.pbxproj`. Нічого не видаляти й написати розробнику.

   `flutter --version` має показати 3.47.2. П'ята команда нічого не збирає: Flutter дописує у проєкт Xcode пакети Swift для бібліотек і сам запускає `pod install` для решти, тому на MacBook має бути встановлений CocoaPods. Першого разу вона може тривати кілька хвилин. Вона друкує попередження про вимкнений підпис коду. Це очікувано: підпис налаштовується в кроці 3. Без цієї команди збірка з Xcode, імовірно, зупиниться на помилці «Module … not found». Це висновок із коду Flutter 3.47.2, на Mac не перевірено.
2. Коли Xcode відкрито, під'єднати iPhone до MacBook кабелем, розблокувати його й підтвердити довіру до комп'ютера, якщо iPhone запитає. Після цього на iPhone має з'явитися **Settings** → **Privacy & Security** → **Developer Mode**: увімкнути, перезавантажити, після перезавантаження підтвердити й ввести код-пароль. Apple пише, що цей перемикач видно лише тоді, коли пристрій почали спаровувати з Mac або вже спаровували раніше ([Apple](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)). Якщо перемикача немає, відкрити в Xcode вікно пристроїв і вибрати там iPhone. Довідка Apple зве це вікно Device Hub; де воно у вашій версії Xcode, тут не перевіряли (раніше це було **Window** → **Devices and Simulators**).
3. У Xcode зліва вибрати **Runner**, далі ціль **Runner** → вкладка **Signing & Capabilities**. Позначити **Automatically manage signing** і вибрати свою команду в полі **Team**. Якщо у списку Team немає команди, вибрати там **Add Account…** і увійти у свій Apple Account ([Flutter](https://docs.flutter.dev/deployment/ios)). **Bundle Identifier** має бути `com.marvroute.app`. У репозиторії команди немає, тому без цього кроку збірка зупиниться на підписі.
4. Там само натиснути **+ Capability** і додати **In-App Purchase** ([RevenueCat](https://www.revenuecat.com/docs/getting-started/installation/ios)). За словами Apple, для явного App ID покупки ввімкнені й так. Чи зламається покупка без цього кроку, не підтверджено, тому краще додати.

   У тому самому списку має бути **Sign in with Apple**: файл `ios/Runner/Runner.entitlements` уже містить це право, і проєкт на нього посилається. Якщо рядка немає, натиснути **+ Capability** → **Sign in with Apple**. Якщо Xcode показує помилку підпису, де згадано Sign in with Apple або `com.apple.developer.applesignin`, перевірити, що можливість для App ID досі ввімкнена (крок 1 розділу [Вхід через Apple: що зробити власнику](#вхід-через-apple-що-зробити-власнику); 2026-11-28 вона була ввімкнена), і спробувати знову. Чи додасть Xcode можливість до App ID сам, не перевірено. Цю частину файла проєкту правили вручну на Windows і в Xcode на MacBook ще не відкривали. Збірка в GitHub Actions з нею пройшла, але вона без підпису (`--no-codesign`); чи перевіряє така збірка право Sign in with Apple, не підтверджено.
5. Після кроків 1–4 `git status`, імовірно, покаже змінені файли в теці `ios/`: Flutter дописує пакети Swift у `project.pbxproj` і `Runner.xcscheme` (і може доповнити `.gitignore`), Xcode записує команду, а CocoaPods свої налаштування. Це очікувано й не означає поломку. Їх варто закомітити з MacBook, щоб не повторювати налаштування. Ідентифікатор команди не є секретом, але репозиторій публічний, тож це рішення власника.
6. Угорі вікна Xcode вибрати свій iPhone і натиснути **Run** (кнопка ▶). Унизу Xcode видно журнал. Рядки RevenueCat починаються з `[Purchases]` ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/debugging)). Ключ `appl_…` уже в коді, додаткових параметрів не треба. Якщо після зупинки в Xcode застосунок не відкривається з домашнього екрана, запустити його знову кнопкою **Run**.
7. Інший спосіб запуску: `flutter run` у Терміналі. Apple прямо пише про Sandbox лише для збірок, запущених з Xcode ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)). Для `flutter run` це ймовірно так само, але не підтверджено.

**Г. Купити**

1. У застосунку увійти у свій акаунт застосунку. Відкрити **Профіль** → **Підписка** і натиснути рядок плану. Мають з'явитися два тарифи з цінами App Store. Якщо їх немає, див. «Якщо тарифи не завантажились» нижче.
2. Вибрати тариф і натиснути кнопку покупки. Коли iOS попросить Apple Account, увійти тестовим покупцем. Вікно може з'явитися й після входу з кроку 5 блоку Б ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/sandbox/apple-app-store)). У вікні має бути напис **[Environment: Sandbox]**. Якщо напису немає, покупку скасувати: без нього це справжній магазин ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)).
3. Гроші не списуються ([Apple](https://developer.apple.com/documentation/storekit/testing-at-all-stages-of-development-with-xcode-and-the-sandbox)). Покупка в Sandbox може тривати 15 секунд і довше, а ціни там часто не такі, як виставлено в App Store Connect ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/sandbox/apple-app-store)).
4. **Якщо після вікна входу нічого не сталося.** Так було 2026-11-29: після кнопки покупки iOS показала вікно «Sign in to Apple Account», після **OK** воно закрилося, і застосунок нічого не показав. Який акаунт тоді ввели, не записано. Пояснення нижче зібрано з джерел; на цьому iPhone його ще не перевірено.
   - Вікно чекає саме тестового покупця з App Store Connect. Задокументовано ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)). Що буде, якщо ввести звичайний Apple Account, Apple не описує.
   - Коли вхід у цьому вікні не вдається, застосунок отримує від магазину «покупку скасовано», хоча покупець нічого не скасовував. Це лише повідомлення розробника на форумі Apple, без відповіді Apple ([гілка 837358](https://developer.apple.com/forums/thread/837358)). Автор вводив саме тестового покупця, і вхід відхилила Apple; про звичайний Apple Account у гілці не йдеться.
   - На скасовану покупку застосунок навмисно нічого не показує: так само він мовчить, коли покупець сам закриває вікно оплати. Тому екран і лишився без повідомлення.

   Що робити: увійти тестовим покупцем за кроком 5 блоку Б і натиснути кнопку покупки ще раз. Якщо знову нічого, див. [Якщо покупка зупинилась на вікні входу Apple](#якщо-покупка-зупинилась-на-вікні-входу-apple).

**Ґ. Що перевірити**

- [ ] Pro вмикається одразу. У Профілі видно тариф і дату.
- [ ] RevenueCat: увімкнути перемикач **Sandbox data**, відкрити **Customers**, знайти свій акаунт. Там є покупка й entitlement `marv_route_pro`.
- [ ] Пробний тиждень. До першої покупки екран Pro обіцяє безкоштовний тиждень. Після покупки екран показує чинну підписку, а не тарифи. Коли тестова підписка закінчиться (місячна приблизно за годину), тарифи з'являться знову, і безкоштовного тижня не має бути на жодному: обидва тарифи в одній групі.
- [ ] Кнопку «Відновити покупку» видно лише без Pro: перевірити її до покупки або після закінчення підписки. «Умови використання» й «Політика конфіденційності» є завжди й відкривають сторінки сайту.
- [ ] Сповіщення сервера Apple. Після першої покупки напис «No notifications received» у RevenueCat (налаштування застосунку App Store) має зникнути.
- [ ] «?» на екрані Pro не згадує Google Play.
- [ ] Перевстановлення. Видалити застосунок, встановити знову, увійти в той самий акаунт: Pro є.
- [ ] Інший акаунт застосунку на тому самому iPhone: «Відновити покупку» переносить Pro до нього, а в першого Pro зникає. Так працює налаштування Transfer у RevenueCat.
- [ ] Гість. Спершу дочекатися, поки попередня тестова підписка закінчиться, або взяти іншого тестового покупця: що буде, коли гість купує тим самим покупцем під час чинної підписки, не підтверджено. Купити без входу, потім увійти в акаунт, у який уже колись входили. Очікувано Pro вимкнеться, а вгорі екрана Pro з'явиться підказка з кнопкою «Відновити покупку». Закрити застосунок і відкрити знову: підказка має лишитися. Після натискання кнопки Pro повертається. Якщо Pro після входу лишився, магазин сам приєднав покупку, і це теж правильно.
- [ ] Той самий акаунт на Android показує Pro. Для цього входити через e-mail або Google: акаунт, у якого є лише вхід через Apple, на Android відкрити не можна.
- [ ] Вхід через Apple і видалення такого акаунта (блок Ж нижче).
- [ ] Видалення акаунта з чинною тестовою підпискою: вікно попереджає, що підписку треба скасувати окремо, і дає кнопку керування.
- [ ] Скасування, поновлення й закінчення (нижче).

**Д. Що в Sandbox нормально**

- Місячна підписка поновлюється кожні 5 хвилин, річна щогодини. Після 12 поновлень автопоновлення вимикається. Тому місячна тестова підписка сама закінчується приблизно за годину, а річна приблизно за 13 годин ([Apple](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/manage-sandbox-apple-account-settings)). Застосунок тоді повертається на Free. Це не помилка.
- Безкоштовний тиждень, імовірно, триває кілька хвилин: у таблиці Apple тиждень дорівнює 3 хвилинам, але про пробний період там прямо не сказано.
- Тестова покупка дає справжній Pro акаунту застосунку на всіх пристроях, доки тестова підписка діє ([RevenueCat](https://www.revenuecat.com/docs/projects/sandbox-access)).
- Сповіщення сервера Apple підключено 2026-11-26. RevenueCat ще показує «No notifications received». Після першої тестової покупки перевірити, що цей напис зник. Якщо ні, покупкам це не заважає, але поновлення й скасування доходитимуть до RevenueCat із затримкою, доки застосунок не відкриють знову ([RevenueCat](https://www.revenuecat.com/docs/platform-resources/server-notifications/apple-server-notifications)).

**Е. Скасувати й повторити**

- **Скасувати.** На iPhone: **Settings** → **Developer** → **Sandbox Apple Account** (унизу) → **Manage** → **Subscriptions** → підписка → **Cancel Subscription** ([Apple](https://developer.apple.com/documentation/storekit/testing-disabling-auto-renew)). Тестовий покупець з'являється в меню Developer після першої спроби покупки. Так на iOS 18 і новішому. На iOS 16 і 17, за RevenueCat, той самий пункт стоїть у **Settings** → **App Store** → **Sandbox Account** ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/sandbox/apple-app-store)); довідка Apple описує лише новий шлях.
- Кнопка «Керувати підпискою» в застосунку відкриває сторінку App Store. Чи видно там тестову підписку, не підтверджено. Порожня сторінка там не означає помилку застосунку.
- **Повторити пробний тиждень.** Там само: **Manage** → **Clear Purchase History**, потім вийти з тестового покупця й увійти знову. Або в App Store Connect: **Users and Access** → **Sandbox** → вибрати покупця → **Clear Purchase History**. Скасувати це не можна ([Apple](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/manage-sandbox-apple-account-settings)), а з великою кількістю покупок воно може тривати довше ніж кілька хвилин ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)).
- Запис покупця в RevenueCat окремий: очищення історії в Apple його не стирає. Для чистого старту видалити тестового покупця в RevenueCat або створити нового в Sandbox.
- **Швидкість поновлення** міняється для кожного тестового покупця в App Store Connect або в його налаштуваннях на iPhone ([Apple](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/manage-sandbox-apple-account-settings)).
- **Збій оплати** (grace period і billing retry з чекліста). На iOS 16 або новішому в налаштуваннях тестового покупця вимкнути **Allow Purchases & Renewals**: поновлення почнуть падати. Увімкнути назад, щоб оплата відновилася. Billing Grace Period для Sandbox вмикається лише в App Store Connect ([Apple](https://developer.apple.com/documentation/storekit/testing-failing-subscription-renewals-and-in-app-purchases)).
- **Перервана покупка** (необов'язково). App Store Connect → **Users and Access** → **Sandbox** → покупець → **Interrupt Purchases for This Tester**. Покупка спершу не вдається, система показує умови, а після згоди покупка приходить як нова ([Apple](https://developer.apple.com/documentation/storekit/testing-an-interrupted-purchase)).
- **Ask to Buy** (необов'язково). Лише на iOS 27.2 або новішому: **Settings** → **Developer** → **Sandbox Apple Account** → **Manage** → **Ask to Buy** ([Apple](https://developer.apple.com/documentation/storekit/testing-ask-to-buy-in-the-sandbox-environment)).

**Є. Промокод (необов'язково)**

1. App Store Connect → підписка `marvroute_pro_monthly` → **Offers** → пропозиція «Promo 1 month free 2026-11» → **Sandbox Codes** → **Create Sandbox Codes**. Це одноразові тестові коди, від 10 до 10 000, чинні до шести місяців ([Apple](https://developer.apple.com/help/app-store-connect/manage-subscriptions/set-up-subscription-offer-codes)). Чи дозволить Apple створити їх до схвалення підписки, не підтверджено: це видно з того, чи спрацює кнопка.
2. Активувати на iPhone з iOS 16.3 або новішим. За відповіддю працівника Apple на [форумі розробників](https://developer.apple.com/forums/thread/818519): увійти тестовим покупцем, відкрити сторінку його налаштувань, **Initiate Transaction** → **Offer Codes**, ввести код.
3. Відкрити застосунок. Pro має ввімкнутися сам. Якщо ні, натиснути «Відновити покупку».
4. Кнопку «Маю промокод» у застосунку теж варто натиснути. Вона відкриває системне вікно Apple, яке в Sandbox і TestFlight поводиться нестабільно ([RevenueCat](https://www.revenuecat.com/docs/subscription-guidance/subscription-offers/ios-subscription-offers)). Якщо вікно не з'являється, записати це й передати розробнику: кнопку на iPhone можна сховати до запуску.

**Ж. Вхід через Apple**

Це перший запуск цього коду на пристрої. Кроки 1 і 2 з розділу [Вхід через Apple: що зробити власнику](#вхід-через-apple-що-зробити-власнику) уже зроблено. Спершу зробити крок 3. На iPhone має бути ввімкнений Apple Account. Якщо щось пішло не так, записати текст на екрані й рядки журналу Xcode, що починаються з `[Auth]`, і передати розробнику.

- [ ] Екран входу показує «Продовжити з Apple», під нею «Продовжити з Google», і обидві стоять над формою e-mail, одразу після посилань на Умови й Політику. Кнопка Apple чорна на світлій темі й біла на темній. Логотип Apple стоїть перед назвою, він чіткий, і навколо нього не видно прямокутника іншого відтінку; окремо глянути на нижній край кнопки під логотипом. Записати, чи видно обидві кнопки без прокручування. Якщо ні, записати модель iPhone, мову, розмір тексту в налаштуваннях і чи тримали телефон боком.
- [ ] Після натискання кнопки Apple або Google під ними з'являється тонка смужка поступу, а кнопки бліднуть. Якщо вхід не вдався, помилка показується під цими кнопками, а помилка форми e-mail біля форми. Якщо місце під кнопками було нижче краю екрана, екран сам прокручується до смужки чи помилки.
- [ ] Після натискання з'являється системне вікно Apple. Якщо вікна немає або застосунок закривається, далі не йти й написати розробнику: бібліотека Firebase шукає вікно застосунку способом, який у новіших її версіях замінено, і на пристрої це не перевіряли.
- [ ] Перший вхід, у вікні Apple вибрати **Hide My Email**: застосунок відкривається, у Профілі видно адресу, що закінчується на `@privaterelay.appleid.com`. Це новий порожній акаунт без Pro, навіть якщо акаунт із вашою поштою вже є. У Firebase Console → Authentication → Users з'явився акаунт із провайдером Apple.
- [ ] Вийти й увійти через Apple знову: той самий акаунт і ті самі дані.
- [ ] Натиснути «Продовжити з Apple» і закрити вікно Apple: помилки на екрані немає, кнопки працюють.
- [ ] Видалити цей акаунт у Профілі: з'являється вікно Apple, після підтвердження акаунт видаляється. Якщо кроки 5–7 того самого розділу зроблено, у журналі Xcode немає рядка `[Auth] Apple access was not withdrawn`; без них цей рядок очікуваний. Чи зник MarV Route зі списку **Settings** → [ваше ім'я] → **Sign in with Apple** ([Apple](https://support.apple.com/en-us/102571)), записати: Apple цього не описує.
- [ ] Увійти через Apple ще раз. Якщо відкликання спрацювало, Apple знову показує перше вікно з вибором e-mail. Цього разу вибрати **Share My Email**: у Профілі видно вашу справжню адресу. Якщо ця адреса вже має акаунт MarV Route з паролем, читати про це в обмеженнях того самого розділу.
- [ ] Перерване видалення. Почати видалення акаунта Apple і закрити вікно Apple: акаунт лишається, застосунок пише, що видалити не вдалося. Потім вийти з акаунта й натиснути «Продовжити з Apple». За читанням коду бібліотеки Firebase перша така спроба лишається без відповіді. Застосунок це обходить: до 20 секунд показує тонку смужку поступу під кнопками Apple й Google, потім там само пише «Помилка автентифікації. Спробуйте ще раз.», і друга спроба проходить. Якщо вхід проходить одразу, це теж правильно. На пристрої це не перевіряли. Якщо екран входу завис надовго, записати це й передати розробнику.
- [ ] За змоги повторити вхід на iPad. Якщо до iPad під'єднано клавіатуру: клавіша Tab доходить до кнопки Apple, і навколо кнопки з'являється тонка лінія.
- [ ] Android: на екрані входу кнопки Apple немає. Акаунт, у якого є лише вхід через Apple, там відкрити не можна. Це очікувано.

### Частина 2. Інші люди через TestFlight

1. **Номер збірки.** Кожне завантаження потребує номера, якого в App Store Connect ще не було ([Flutter](https://docs.flutter.dev/deployment/ios)). У `pubspec.yaml` зараз `1.0.4+15`. Станом на 2026-11-26 в App Store Connect є лише збірка 1.0.0 (8), тож номер 15 вільний. Для кожного наступного завантаження номер треба збільшити. Його можна задати під час збирання, не змінюючи файл: `flutter build ipa --build-number=16`.
2. **Зібрати.** На MacBook у теці проєкту, після кроків В.1, В.3 і В.4 з частини 1:

   ```sh
   flutter build ipa
   ```

   Наприкінці Flutter сам пише, де лежить файл `.ipa`.
3. **Завантажити.** Перетягнути файл `.ipa` у застосунок **Transporter** від Apple ([Flutter](https://docs.flutter.dev/deployment/ios)). Інший шлях: відкрити архів у Xcode, **Validate App**, далі **Distribute App** → **TestFlight & App Store** або **TestFlight Internal Only** ([Apple: Xcode](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases)). Збірку з другого варіанта можна дати лише внутрішнім групам: зовнішнім тестувальникам і покупцям вона не піде ([Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers)).
4. **Дочекатися листа** від Apple про те, що збірку оброблено. Flutter пише про пів години; Apple строку не називає ([Apple](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds)). Якщо в листі є зауваження до збірки, переслати його розробнику.
5. **Питання про шифрування.** App Store Connect → застосунок → **TestFlight**. Якщо біля збірки написано **Missing Compliance**, натиснути **Manage** і відповісти ([Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/provide-export-compliance-information-for-beta-builds/)). Питання буде після кожного завантаження, бо в `ios/Runner/Info.plist` немає ключа `ITSAppUsesNonExemptEncryption` ([Apple](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption)). Відповідь є декларацією власника. Apple пише, що шифрування самої системи, як-от HTTPS, зазвичай належить до винятків ([Apple](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations)). Якщо власник підтвердить, що іншого шифрування в застосунку немає, розробник додасть цей ключ зі значенням NO, і питання зникне.
6. **Свої люди (Internal Testing).** Станом на 2026-11-26 груп тестувальників у TestFlight ще немає, першу треба створити. До 100 осіб. Кожен спершу має бути користувачем вашого App Store Connect (**Users and Access**) з роллю Account Holder, Admin, App Manager, Developer або Marketing ([Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers)). У **TestFlight** створити внутрішню групу, додати збірку й людей. Перевірку TestFlight App Review Apple описує лише для зовнішніх груп ([Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers)); для внутрішніх довідка її не згадує.
7. **Сторонні люди (External Testing).** До 10 000 осіб, запрошення листом або публічним посиланням. Спершу має існувати внутрішня група. Заповнити **Test Information**: опис бета-версії, e-mail для відгуків, дані для перевірки. Створити зовнішню групу й додати збірку. Перша збірка йде на перевірку TestFlight App Review, тестування починається після схвалення ([Apple](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers)). Строку цієї перевірки Apple не називає. Чи дивиться вона на вхід через Google і на Умови сайту, не підтверджено.
8. Збірка в TestFlight працює до 90 днів від дня завантаження ([Apple](https://testflight.apple.com/)).

Що робить тестувальник:

1. Встановлює безкоштовний застосунок TestFlight і приймає запрошення.
2. Встановлює MarV Route, входить у свій акаунт застосунку, відкриває **Профіль** → **Підписка**.
3. Купує Pro своїм звичайним Apple Account: покупки в застосунку з TestFlight записуються на нього, доки на пристрої не ввімкнено тестового покупця ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)). Developer Mode для TestFlight не потрібен ([Apple](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)). Гроші не списуються ([Apple](https://testflight.apple.com/)).

Що сказати тестувальникам:

- Покупка в TestFlight безкоштовна й не переходить у версію з App Store ([Apple](https://testflight.apple.com/)).
- Будь-яка підписка там поновлюється раз на добу, до 6 разів за тиждень ([Apple: TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testing-subscriptions-and-in-app-purchases-in-testflight)). Потім автопоновлення вимикається і Pro зникає. Це нормально.
- Поки тестова підписка діє, їхній акаунт застосунку має Pro і на Android.
- Промокоди через TestFlight не перевіряти: чи працюють вони там зі звичайним Apple Account, не підтверджено.

У RevenueCat лишити **Project settings** → **General** → **Sandbox Testing Access** на **Anybody**. Інакше тестова покупка буде записана, але Pro не відкриє ([RevenueCat](https://www.revenuecat.com/docs/projects/sandbox-access)). Перевіряльники Apple теж купують у Sandbox, тож, за нашим висновком, це налаштування не варто міняти й до схвалення.

### Частина 3. Що ще потрібно до справжніх продажів на iPhone

Позначки: **готово** (є в коді або в консолях), **крок власника**, **робота в коді** (для розробника). «Готово» в коді означає перевірку читанням коду й тестами, а не запуском на iPhone.

| Пункт | Стан |
| --- | --- |
| Ключ `appl_…` у коді, продукти й offering у RevenueCat | готово |
| Екран Pro: назва й тривалість плану, найбільшим шрифтом повна ціна з періодом, умови поновлення, пробний період із ціною після нього, «Відновити покупку», «Умови використання», «Політика конфіденційності» | готово, на iPhone не бачили |
| Покупка без акаунта; видалення акаунта попереджає про чинну підписку | готово, на iPhone не бачили |
| Тестова покупка в Sandbox на тій самій збірці | **крок власника** (частина 1) |
| Локалізації обох підписок | готово: станом на 2026-11-26 кожна має назву й опис English (U.S.), ціну й усі країни |
| Назва групи підписок для показу | готово: станом на 2026-11-26 є English (U.S.) «MarV Route Pro» |
| Знімок екрана й нотатки на кожній підписці | **крок власника**; станом на 2026-11-26 їх немає |
| Вхід: правило 4.8 (Sign in with Apple) | є в коді, на iPhone не запускали; непідписана збірка iOS у GitHub Actions для коміту `8bbb02d` пройшла (переглянуто 2026-11-28); на кнопці файл логотипа Apple, кнопки Apple й Google стоять над формою e-mail (зміна від 2026-11-28, коміт `d005551`; у GitHub Actions для нього пройшли всі три завдання, запуск 46285170655, переглянуто 2026-11-29); **крок власника**: кроки 5–7 (Apple Developer і Firebase), перевірка на iPhone і прочитати ліцензійну угоду Apple на файли логотипа (крок 9) ([список](#вхід-через-apple-що-зробити-власнику)) |
| Сайт: Умови й Політика конфіденційності | **крок власника**: опублікувати підготовлені правки й дописати вхід через Apple (ще не підготовлено) |
| Посилання на Умови й Політику в описі App Store | **крок власника** |
| App Privacy: Purchases | **крок власника**; станом на 2026-11-26 не заявлено |
| Демо-акаунт і нотатки до версії | **крок власника** |
| Нова версія iOS і подання одним пакетом | **крок власника** разом із розробником |
| Напис «Тестова збірка» у Профілі, позначки Pro в текстах | **робота в коді** |
| App-Specific Shared Secret або мінімальна iOS 16 | **крок власника** або **робота в коді** |
| Сповіщення сервера Apple | готово (2026-11-26); доставку перевірити після першої покупки |

Подробиці до кожного пункту:

1. **Спершу Sandbox.** Apple перевіряє покупки в тому самому Sandbox, і для цього підписки не мають бути схвалені заздалегідь ([Apple](https://developer.apple.com/help/app-review/before-submitting-for-review/configure-in-app-purchases)). Якщо тестова покупка працює у власника на цій збірці, вона має працювати й у перевіряльника.
2. **Знімок екрана й нотатки на підписках.** Під час тесту зробити знімок екрана Pro з обома тарифами й цінами. В App Store Connect відкрити кожну підписку → **Review Information**, завантажити знімок і написати англійською коротку нотатку. Наприклад:

   ```text
   Paywall: Profile tab > Subscription. Auto-renewable subscription that unlocks
   MarV Route Pro (PDF/CSV export, cloud backup, automatic trip detection).
   1-week free trial for new subscribers.
   ```

   Apple описує знімок як дані для перевірки, які в App Store не показуються ([Apple](https://developer.apple.com/help/app-store-connect/reference/in-app-purchases-and-subscriptions/in-app-purchase-information/)). RevenueCat пише, що без знімка підписку не вдасться подати ([RevenueCat](https://www.revenuecat.com/docs/getting-started/entitlements/ios-products)).
3. **Вхід (правило 4.8).** Екран входу на iPhone показує «Продовжити з Google». Apple вимагає поруч із таким входом рівноцінний спосіб, який обмежує дані іменем та e-mail, дає сховати e-mail і не збирає дані для реклами без згоди ([App Review Guidelines, 4.8](https://developer.apple.com/app-store/review/guidelines/)). Чи рахується власний вхід за e-mail і паролем, текст Apple не каже. На форумі Apple є відмова застосунку з подібним набором (власна реєстрація, Google і Facebook), де Apple називає Sign in with Apple способом, що відповідає вимогам ([приклад](https://developer.apple.com/forums/thread/765145)). Версію 1.0.0 (8), яка зараз в App Store, завантажено 2026-09-20, а вхід через Google з'явився в коді 2026-11-04, тож її схвалення тут нічого не доводить. Тому без такого способу це ймовірна причина відмови, і відмова версії зупиняє підписки.

   Для цього в код додано Sign in with Apple: кнопка «Продовжити з Apple» лише на iPhone та iPad. Там вона стоїть над кнопкою Google, і обидві стоять над формою e-mail. Від Apple застосунок просить тільки e-mail, імені не просить. Перед видаленням акаунта, який має вхід через Apple, застосунок просить підтвердити акаунт Apple і відкликає доступ у Apple. **На iPhone чи Mac це ще не запускали**: перевірено аналізатором і тестами на Windows; у GitHub Actions аналізатор, тести й непідписана збірка iOS пройшли для коміту `8bbb02d` (переглянуто 2026-11-28) і для наступного коміту `d005551`, з новим порядком кнопок і файлом логотипа (запуск 46285170655, переглянуто 2026-11-29). Підписаної збірки й запуску на пристрої ще не було, а файл проєкту Xcode правили вручну. Що лишилося зробити власникові, написано в розділі [Вхід через Apple: що зробити власнику](#вхід-через-apple-що-зробити-власнику).

   Запасний шлях, якщо налаштувати не вдасться до подання: сховати кнопку Google на iPhone (робота в коді). Тоді ті, хто входив через Google на iPhone, увійти не зможуть.
4. **Сайт.** Опубліковані Умови кажуть, що підписки ще не продаються і що Pro буде лише річним. Опублікована Політика не згадує RevenueCat і покупки (перевірено 2026-11-26). Опублікувати підготовлені правки трьома мовами, потім відкрити обидві сторінки з iPhone кнопками на екрані Pro.
5. **Опис в App Store.** Apple вимагає посилання на Умови й Політику і в застосунку, і в даних App Store ([Apple](https://developer.apple.com/app-store/subscriptions/)). Зі стандартною угодою Apple посилання на умови в картці застосунку немає ([Apple](https://developer.apple.com/help/app-store-connect/manage-app-information/provide-a-custom-license-agreement/)). За повідомленнями розробників на [форумі Apple](https://developer.apple.com/forums/thread/786790), перевіряльники тоді просять посилання в описі. У кожній мові опису додати два рядки: `Terms of Use: https://marvroute.com/terms/` і `Privacy Policy: https://marvroute.com/privacy/`. В описі також сказати, які функції потребують MarV Route Pro і що підписка поновлюється автоматично (правило 2.3.2). Станом на 2026-11-26 угода стандартна (Standard License Agreement), а поле Privacy Policy URL в **App Information** уже веде на сторінку конфіденційності сайту.
6. **App Privacy.** App Store Connect → застосунок → **App Privacy** → **Edit**. Станом на 2026-11-26 у формі заявлено Precise Location, Email Address, User ID та Other User Content. Purchases не заявлено. Додати **Purchases** → **Purchase History**: мета Analytics і App Functionality, пов'язано з користувачем: так, відстеження: ні ([RevenueCat](https://www.revenuecat.com/docs/platform-resources/apple-platform-resources/apple-app-privacy)). **User ID** уже є; перевірити, що для нього теж позначено App Functionality і зв'язок із користувачем.
7. **Демо-акаунт і нотатки до версії.** На сторінці версії, блок **App Review Information**: ім'я, e-mail і телефон у форматі з «+» і кодом країни. Позначити **Sign-in required** і дати e-mail та пароль акаунта, створеного в застосунку спеціально для перевірки, без Pro. Apple просить для підписок демо-акаунт із закінченою підпискою ([Apple](https://developer.apple.com/help/app-review/before-submitting-for-review/complete-review)); акаунт, який ніколи не купував, є нашим тлумаченням цієї вимоги. У полі **Notes** англійською написати:
   - що нового: Pro тепер продається як підписка з автопоновленням, місячна й річна, з безкоштовним тижнем для нових підписників; раніше Pro-функції були відкриті всім, бо оплати ще не було;
   - де екран покупки: вкладка Profile → Subscription, або будь-яка Pro-функція, наприклад експорт PDF;
   - що застосунок працює й без акаунта (кнопка Continue without account);
   - що Restore purchase, Terms of Service і Privacy Policy стоять унизу екрана Pro;
   - що кнопка I have a promo code відкриває вікно Apple, а кодів ще немає, бо Apple дає створити їх лише після схвалення;
   - що акаунт видаляється в Profile → Privacy & Data → Delete account і вікно попереджає про підписку;
   - що покупки йдуть через Apple In-App Purchase і RevenueCat SDK, а вхід через Firebase Authentication: Sign in with Apple, Google або e-mail з паролем;
   - що акаунт, створений через Sign in with Apple, перед видаленням просить підтвердити акаунт Apple, і застосунок відкликає доступ Apple. Писати це лише після того, як перевірка з блоку Ж частини 1 це підтвердила;
   - навіщо застосунку геолокація у фоні: запис поїздки триває із заблокованим екраном;
   - на якому iPhone і з якою версією iOS перевірено.
8. **Нова версія й подання.** Зібрати й завантажити збірку, як у частині 2 (варіант **TestFlight & App Store**). Створити нову версію iOS (зараз в App Store 1.0.0, нова буде 1.0.4), вибрати збірку, написати «What's New», вибрати **Manually release this version**. Далі покласти все в одне подання ([Apple](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-in-app-purchase)):
   1. **Monetization** → **Subscriptions** → місячна підписка → **Add for Review** → **Create New Submission** → вибрати iOS і нову версію. Коли запитає, додати й групу підписок.
   2. Річна підписка → **Add for Review** → те саме чернеткове подання.
   3. Якщо версії в чернетці немає: сторінка версії → **Add for Review** → та сама чернетка.
   4. Відкрити чернетку й перевірити, що в ній чотири позиції: версія, група, місячна й річна підписки. Натиснути **Submit for Review**.

   Так подають від 2026-07-15 ([примітки до випусків App Store Connect](https://developer.apple.com/help/app-store-connect/release-notes/)); старіші інструкції описують інше місце й старі назви статусів. Одночасно на розгляді може бути лише одне подання з версією iOS ([Apple](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/overview-of-submitting-for-review)). Подавати може Account Holder, Admin або App Manager.
9. **Розгляд.** Apple пише, що половину подань розглядає швидше ніж за 24 години і 90% швидше ніж за 48 годин ([Apple](https://developer.apple.com/distribute/app-review/)). Якщо статус став **Unresolved Issues**, прочитати повідомлення в **App Review** і передати розробнику. Якщо перевіряльник бачить порожній екран Pro, а в Sandbox усе працює, RevenueCat радить перевірити склад подання й подати ту саму збірку ще раз ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/app-store-rejections)).
10. **Після схвалення.** Версія має статус **Pending Developer Release**, підписки **Approved**. Випустити версію. Покупки можуть запрацювати не в усіх країнах одразу ([Apple TN3188](https://developer.apple.com/documentation/technotes/tn3188-troubleshooting-in-app-purchases-availability-in-the-app-store)); RevenueCat радить зачекати близько доби, перш ніж оголошувати ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/launch-checklist)). Зробити одну справжню покупку й перевірити, що Pro ввімкнувся. Після цього створити коди пропозицій.
11. **Дрібниці в застосунку (робота в коді).** Знайдено читанням коду, однакові на Android та iPhone. Перед поданням варто виправити:
    - коли Pro вмикається чи вимикається, головний екран будується заново, і відкрита вкладка губить незбережений вибір. Наприклад, після покупки зі Звітів період «Власний» повертається на «Цього місяця». До виправлення перевіряти період перед експортом;
    - «Профіль → Про додаток» у кожній збірці пише «Тестова збірка». За правилом 2.2 бета-версіям не місце в App Store; чи відхилять через цей напис, не підтверджено;
    - вступний путівник, «Допомога» й чекліст на Головній описують Pro-функції без позначки Pro, а чекліст без Pro неможливо завершити;
    - кнопка промокоду на iPhone: залишити, сховати або додати посилання для активації, залежно від тесту в частині 1.
12. **iOS 15.** Застосунок підтримує iOS 15, а там RevenueCat користується старим StoreKit 1 і потребує App-Specific Shared Secret ([RevenueCat](https://www.revenuecat.com/docs/service-credentials/itunesconnect-app-specific-shared-secret)). У записах є лише ключ In-App Purchase. Чи досить його для iOS 15, документація не каже. Або власник додає Shared Secret у RevenueCat, або розробник піднімає мінімальну iOS до 16.
13. **iPad.** Застосунок зібраний і для iPad. Імовірно, Apple перевірятиме його й там, а картці в App Store потрібні знімки з iPad. Екран Pro на iPad не дивилися.
14. **Сповіщення сервера Apple.** Підключено 2026-11-26. Після першої покупки перевірити в RevenueCat, що сповіщення надходять. З ними поновлення, повернення коштів і активація кодів доходять до RevenueCat без затримки.

### Вхід через Apple: що зробити власнику

Кнопка «Продовжити з Apple» (Sign in with Apple) є в коді для iPhone та iPad. **На iPhone чи Mac її ще не запускали.** Перевірено аналізатором і тестами на Windows та в GitHub Actions; непідписана збірка iOS у GitHub Actions для коміту `8bbb02d` пройшла (переглянуто 2026-11-28). Підписаної збірки й запуску на пристрої ще не було, а файл проєкту Xcode правили вручну. Зміна від 2026-11-28 (файл логотипа Apple на кнопці, кнопки Apple й Google над формою e-mail) іде наступним комітом, `d005551`. У GitHub Actions для нього пройшли всі три завдання: «Analyze & test», «Build Android release» і «Build iOS release (unsigned)» (запуск 46285170655, переглянуто 2026-11-29). Серед них пройшов крок збірки iOS, який перевіряє, що всі шість файлів логотипа потрапили в застосунок, і крок збірки Android, який перевіряє, що в APK їх немає. Стан консолей на 2026-11-28: провайдер Apple у Firebase увімкнений, його поля Services ID і OAuth code flow configuration порожні; можливість Sign in with Apple для App ID увімкнена. Де документація не дає відповіді, написано «не підтверджено».

Потрібно для самого входу:

1. **Apple Developer: можливість для App ID.** **Зроблено 2026-11-28:** для `com.marvroute.app` позначено **Sign in with Apple** як primary App ID, і після перезавантаження сторінки позначка стоїть. Де це: Certificates, Identifiers & Profiles → **Identifiers** → `com.marvroute.app` ([Apple](https://developer.apple.com/help/account/identifiers/enable-app-capabilities), [про primary App ID](https://developer.apple.com/help/account/capabilities/about-sign-in-with-apple)). Міняти це може роль Account Holder або Admin. Apple попередив, що профілі підпису з цим App ID стали недійсними. З автоматичним підписом Xcode, імовірно, створить нові сам; це не підтверджено.
2. **Firebase: провайдер Apple.** **Увімкнений** (переглянуто 2026-11-28): Firebase Console → **Authentication** (у новому меню **Security** → **Authentication**) → вкладка **Sign-in method** → **Apple** має стан Enabled ([Firebase](https://firebase.google.com/docs/auth/ios/apple)). Якщо його вимкнути, Firebase відхиляє вхід після вікна Apple; за описом бібліотеки Firebase застосунок тоді пише «Цей спосіб входу зараз недоступний.». Поля Services ID і OAuth code flow configuration порожні. Firebase просить заповнити їх у цьому ж кроці (кроки 5–7) і не каже, чи потрібні вони для входу на iPhone: не підтверджено. Якщо вхід на iPhone не працює, зробити кроки 5–7.
3. **Xcode: можливість у проєкті.** Під час підпису на MacBook у **Signing & Capabilities** має бути **Sign in with Apple** (крок В.4 частини 1). Цього вимагає й довідка Firebase для Flutter ([Firebase](https://firebase.google.com/docs/auth/flutter/federated-auth)).
4. **Перевірити на iPhone** за блоком Ж частини 1.

Потрібно для відкликання доступу Apple під час видалення акаунта (чи потрібно це й для самого входу, не підтверджено, див. крок 2):

Apple пише, що застосунки з Sign in with Apple мають відкликати токени користувача, коли він видаляє акаунт; у тексті Apple це «should», а не «must» ([Apple](https://developer.apple.com/support/offering-account-deletion-in-your-app/)). Firebase для цього вимагає Services ID і блок OAuth code flow configuration ([Firebase, розділ Token revocation](https://firebase.google.com/docs/auth/ios/apple)). Без кроків 5–7 акаунт і дані все одно видаляються, але дозвіл Apple для MarV Route лишається чинним, і наступний вхід не показує перше вікно з вибором e-mail ([Apple TN3194](https://developer.apple.com/documentation/technotes/tn3194-handling-account-deletions-and-revoking-tokens-for-sign-in-with-apple)). Чи зникає після відкликання MarV Route зі списку Settings → [ім'я] → Sign in with Apple, сторінки Apple не кажуть: не підтверджено. Застосунок цієї помилки не показує. У збірці, запущеній з Xcode, її видно в журналі: рядок починається з `[Auth] Apple access was not withdrawn`.

5. **Apple Developer: ключ Sign in with Apple.** Certificates, Identifiers & Profiles → **Keys** → «+» → назва ключа → позначити **Sign in with Apple** і вибрати для ключа primary App ID `com.marvroute.app` → **Continue** → **Confirm** → **Download** ([Apple: створення ключа](https://developer.apple.com/help/account/keys/create-a-private-key), [Apple: ключ Sign in with Apple](https://developer.apple.com/help/account/capabilities/create-a-sign-in-with-apple-private-key)). Файл `.p8` завантажується лише один раз. Зберігати його в надійному місці, **не класти в репозиторій** і нікому не надсилати. Записати Key ID і Apple Team ID. Потрібна роль Account Holder або Admin. Цей крок робить лише власник.
6. **Apple Developer: Services ID.** Firebase просить створити Services ID і зареєструвати для нього Return URL `https://<ID проєкту Firebase>.firebaseapp.com/__/auth/handler` ([Firebase](https://firebase.google.com/docs/auth/ios/apple)). ID проєкту показує Firebase Console → Project settings. Чи обов'язковий Services ID, коли вхід є лише на iPhone, документація не каже: не підтверджено. Firebase просить його без умов, тому краще створити.
7. **Firebase: заповнити провайдера Apple.** Там само, де крок 2: вписати Services ID, а в блоці **OAuth code flow configuration** Apple Team ID, Key ID і вміст файла `.p8`, потім зберегти ([Firebase](https://firebase.google.com/docs/auth/ios/apple)). Приватний ключ вставляє лише власник.
8. **Перевірити відкликання.** Видалити тестовий акаунт Apple у збірці, запущеній з Xcode. У журналі не має бути рядка `[Auth] Apple access was not withdrawn`. Потім увійти через Apple ще раз: якщо відкликання спрацювало, Apple знову показує перше вікно з вибором e-mail. Якщо рядок у журналі є або перше вікно не з'явилося, перевірити кроки 5–7. Список **Settings** → [ваше ім'я] → **Sign in with Apple** ([Apple](https://support.apple.com/en-us/102571)) можна глянути додатково: чи зникає з нього застосунок, Apple не описує (не підтверджено).

Ще до подання в Apple:

9. **Логотип Apple для кнопки.** Apple дозволяє на власній кнопці лише логотип, завантажений з Apple Design Resources, і пише, що App Review оцінює всі власні кнопки ([Apple](https://developer.apple.com/design/human-interface-guidelines/sign-in-with-apple)). 2026-11-28 за дорученням власника розробник завантажив набір логотипів Sign in with Apple з [Apple Design Resources](https://developer.apple.com/design/resources/) і поставив на кнопку файли PNG з нього без жодних змін: варіант Left-aligned, розмір Medium, білий логотип на чорному тлі для чорної кнопки й чорний на білому для білої, у трьох щільностях (`assets/sign_in_with_apple/siwa_logo_white.png`, `assets/sign_in_with_apple/siwa_logo_black.png` і такі самі файли в теках `2.0x` та `3.0x` поруч). Файли в проєкті байт у байт збігаються з файлами з набору (звірено за SHA-256). Значка з набору Material Icons на кнопці більше немає.

   **Ліцензія Apple: рішення власника від 2026-11-28, підтверджене 2026-11-29.** У завантаженому наборі лежить ліцензійна угода Apple Design Resources (файл `Apple Design Resources License.rtf`, у кінці позначки LM1006 і 1/20/2021). Розробник коротко переказав власникові суть: загальний текст угоди забороняє поширювати ці файли, репозиторій публічний, а настанови Apple кажуть брати для власної кнопки саме їх. Власник відповів, що приймає угоду й дозволяє покласти файли в застосунок і в публічний репозиторій. Рішення ухвалено за цим переказом, повного тексту угоди власник не бачив. У переказі було названо лише заборону поширювати файли; про те, що загальний текст дозволяє тільки макети й забороняє вбудовувати матеріали в програми (розділи 2A і 2B), там не було. Розробник також сказав, що так роблять майже всі застосунки з власною кнопкою Apple і що ризик зауважень від Apple щодо репозиторію малий. Це припущення розробника, джерела для нього немає. 2026-11-29, ще до коміту, розробник переказав власникові повніше: загальний текст дозволяє файли лише для макетів, забороняє вбудовувати їх у програми, після порушення права припиняються і копії треба знищити; настанови Apple при цьому кажуть ставити на власну кнопку саме ці файли, і жоден текст Apple цього не узгоджує; оцінка «ризик малий» належить розробникові; з історії публічного репозиторію файли потім не прибрати. Розробник назвав і інші шляхи: тримати файли поза репозиторієм, лишити значок зі стандартного набору або показувати системну кнопку Apple. Власник відповів надсилати з файлами. Повного тексту угоди власник не бачив і цього разу; він є в наборі на сторінці Apple Design Resources, і власникові варто його прочитати. Що в угоді написано, коротко й без юридичної оцінки:

   - Користування матеріалами вже означає згоду з угодою. Той, хто отримує їх в електронному вигляді, підтверджує згоду кнопкою «Agree». Набір розпакували на Windows, де такого вікна не було; згоду власник висловив розробникові.
   - Матеріали дозволено використовувати лише для макетів інтерфейсу програм, що працюють тільки на системах Apple, або так, як Apple прямо дозволить письмово (розділ 2A). Їх не можна вбудовувати в програми чи інші продукти; у цьому реченні угоди винятків не названо. Їх не можна недозволеним способом поширювати далі, а також робити доступними через мережу, де ними можуть одночасно користуватися кілька комп'ютерів, якщо цього не дозволяє сама угода чи окрема ліцензія Apple (усе це розділ 2B). Графіку з набору дозволено брати лише для таких макетів; інакше її не можна використовувати, витягати, копіювати, змінювати, поширювати чи перепаковувати як окремі матеріали або в будь-який інший спосіб (розділ 2C). Частини набору не можна відокремлювати й поширювати окремо (розділ 3).
   - Матеріали та їхні частини не можна копіювати, крім випадків, які прямо дозволяє угода, і не можна змінювати (розділ 2D). Якщо порушено будь-яку умову, права за угодою припиняються самі, без повідомлення від Apple; після цього треба припинити користуватися матеріалами й знищити всі їхні копії, повні й часткові (розділ 4).
   - Водночас сторінка Apple про кнопку каже брати логотип для власної кнопки саме з цього набору. Ні угода, ні ця сторінка не кажуть, як узгодити два тексти і чи є сторінка тим письмовим дозволом. Слова «репозиторій» немає в жодному з двох текстів; чи стосується публічного репозиторію речення про мережу з розділу 2B, не підтверджено. Відповісти може лише Apple.

   Файли лежать у публічному репозиторії разом із кодом. У застосунок вони потрапляють лише на iPhone та iPad: теку `assets/sign_in_with_apple/` записано в `pubspec.yaml` з `platforms: [ios]`, тож у збірці для Android цих файлів немає. Перевірено на Windows: у наборі файлів, який Flutter зібрав для Android, їх немає, а інструмент Flutter на запит для iOS назвав усі шість файлів. Сам застосунок для iPhone на Windows зібрати не можна, тому в GitHub Actions є крок, який шукає шість файлів у зібраному застосунку для iPhone, і крок, який перевіряє, що в APK їх немає. Для коміту `d005551` обидва кроки пройшли (запуск 46285170655, переглянуто 2026-11-29).

   Якщо власник передумає: з наступних комітів файли прибрати можна, але в історії публічного репозиторію вони лишаться. Інші шляхи, жоден із яких не написаний і не перевірений: тримати файли поза репозиторієм і додавати їх під час збірки; показувати системну кнопку Apple через нативний код, бо їй файли логотипа не потрібні; запитати в підтримки розробників Apple, чи є сторінка про кнопку письмовим дозволом.

   Тести перевіряють: назва є «Continue with Apple» або її переклад мовою застосунку; кнопка чорна на світлій темі й біла на темній, назва відповідно біла й чорна, і ці кольори не міняються, коли кнопка вимкнена; висота 44; розмір шрифту назви 43% висоти й не залежить від розміру тексту в системі; на світлій темі показано файл з білим логотипом, на темній з чорним; файл показано цілим, 31×44, на всю висоту кнопки, без відступів згори й знизу і без перефарбування; назва йде одразу за файлом логотипа, і разом вони стоять по центру; після назви лишається щонайменше 8% ширини кнопки; задовга назва зменшується, а не обрізається; над і під кнопкою є вільне місце щонайменше 1/10 її висоти; кнопка не менша за інші кнопки входу при звичайному розмірі тексту; шість файлів логотипа мають ті самі розміри в пікселях, кількість байтів і контрольну суму, що й файли Apple; коли на кнопці фокус клавіатури, навколо неї є лінія; теку з файлами логотипа записано в `pubspec.yaml` лише для iOS, і в спільній теці `assets/icons` їхніх копій немає.

   Не перевірено: як логотип виглядає на справжньому екрані і чи приймає Apple саме ці переклади назви. Сторінка Apple називає три англійські назви, а в розділі про власну кнопку з логотипом і текстом радить зважати на те, що довжина назви залежить від мови; готових перекладів для власної кнопки вона не дає, тож чи збігаються переклади застосунку з написами системної кнопки, не підтверджено. На картинках із тестів (шрифт-замінник, не пристрій) прямокутника навколо логотипа не видно. У 4 картинках із 72 кнопка стояла на дробовому рядку пікселів, і там найнижчий рядок пікселів під логотипом мав інший відтінок, ніж решта краю кнопки. Чи видно це на iPhone, не підтверджено; це є в перевірці блоку Ж. Сторінка Apple також не описує, як має виглядати власна кнопка під час натискання, очікування й фокуса клавіатури. У застосунку так: під час натискання кнопка не змінюється, бо звичайна підсвітка показала б краї файла логотипа; поки триває вхід, уся кнопка напівпрозора; фокус клавіатури позначено тонкою лінією навколо кнопки (обвести край кнопки сторінка Apple дозволяє). На вказівник миші чи трекпада на iPad кнопка теж не реагує. Чи додати кнопці помітну реакцію на натискання, вирішує власник. Мовою дарі застосунок розкладає цей екран, як і всі інші, зліва направо: логотип стоїть ліворуч від назви.
10. **Сайт: Політика конфіденційності.** Локальна копія сайту називає серед способів входу лише Google (переглянуто 2026-11-28; опублікований сайт цього дня не дивилися). Дописати трьома мовами вхід через Apple: Apple передає Firebase Authentication адресу e-mail або приховану адресу, якщо користувач її сховав; імені застосунок не просить. У переліку сервісів назвати Sign in with Apple поруч із Google Sign-In.
11. **Нотатки для App Review.** У пункті 7 цієї частини серед способів входу вже названо Sign in with Apple. Перенести це в поле Notes.
12. **Листи на приховані адреси (необов'язково).** Якщо користувач сховав e-mail, лист Firebase, наприклад для скидання пароля, дійде лише тоді, коли відправника зареєстровано в Apple: Certificates, Identifiers & Profiles → **Services** → **Sign in with Apple for Email Communication** → **Configure** → додати `noreply@<ID проєкту Firebase>.firebaseapp.com` ([Firebase](https://firebase.google.com/docs/auth/ios/apple), [Apple](https://developer.apple.com/help/account/capabilities/configure-private-email-relay-service)).

Обмеження, про які власник має знати:

- **Android.** Кнопки Apple на Android немає. Акаунт, у якого є лише вхід через Apple, відкривається тільки на iPhone та iPad: його хмарна копія й Pro на Android недоступні. Щоб це змінити, треба додати вхід через Apple на Android. Це окрема робота в коді, і їй потрібен Services ID з кроку 6. Якщо лишити як є, варто дописати це в Умови й на сторінку підтримки сайту: там сказано, що підписка з однієї платформи діє на іншій у тому самому акаунті.
- **Адреса, що вже має акаунт із паролем.** За документацією Firebase Apple є довіреним способом входу, а e-mail з паролем без підтвердження адреси ні, і довірений спосіб заміщає недовірений ([Firebase](https://firebase.google.com/docs/auth/users)). Застосунок адресу не підтверджує. Тож людина з акаунтом e-mail і пароль, яка увійде через Apple з тією самою адресою, потрапить у той самий акаунт із тими самими даними, але старий пароль перестане працювати. Застосунок на це, імовірно, відповість лише «Неправильний пароль.». На Android їй лишається «Забули пароль?». Чи повертає скидання пароль у той самий акаунт, не підтверджено. З прихованою адресою натомість створюється новий порожній акаунт без Pro. На пристрої це не перевіряли. Те саме вже стосується входу через Google з адресами `@gmail.com`.
- **Видалення акаунта з Android.** Акаунт, у якого крім Apple є пароль або Google, з Android видаляється через пароль або Google. Доступ Apple з Android відкликати неможливо. Користувач може прибрати застосунок сам на iPhone: Settings → [ім'я] → Sign in with Apple.
- **Видалення на iPhone.** Акаунт, у якого є Apple, на iPhone завжди підтверджується вікном Apple, навіть коли в нього є ще Google чи пароль. Якщо на цьому iPhone інший Apple Account, ніж той, яким входили, видалення не має пройти: Firebase не приймає підтвердження іншим акаунтом. Тоді видаляти з пристрою зі своїм Apple Account або з Android. На пристрої це не перевіряли.
- **Місце кнопки.** Apple радить не змушувати людей прокручувати екран до кнопки ([Apple](https://developer.apple.com/design/human-interface-guidelines/sign-in-with-apple)). 2026-11-28 за рішенням власника кнопки Apple й Google на iPhone та iPad піднято над форму e-mail. Порядок там тепер такий: назва застосунку, рядок про Умови й Політику з двома посиланнями, кнопка Apple, кнопка Google, слово «або», форма e-mail, «Продовжити без акаунта». Смужка поступу й помилка від кнопок Apple і Google показуються одразу під ними; якщо це місце нижче краю екрана, екран сам прокручується до них, а якщо його й так видно, екран не рухається. Помилки форми лишилися біля форми. На Android порядок не змінився: спершу форма e-mail.

  Виміряно в тестах зі шрифтами-замінниками (Roboto, а для літер дарі, яких у Roboto немає, Segoe UI), з урахуванням рядка стану й нижнього поля екранів без кнопки Home, не на пристрої. Телефон вертикально, шість мов, екрани 320×568, 375×667, 375×812 і 390×844: при звичайному розмірі тексту й при найбільшому розмірі без Larger Accessibility Sizes (масштаб 1,35) обидві кнопки повністю видно без прокручування. Найменший запас: 320×568, російська, масштаб 1,35, кнопка Google за 6,6 пункта від краю екрана. Телефон боком при звичайному розмірі тексту: на 667×375 кнопку Apple повністю видно всіма мовами, а кнопку Google лише мовою дарі; на 844×390 кнопка Apple російською обрізана на 1 пункт, а кнопку Google повністю видно лише мовою дарі; на 568×320 кнопку Apple повністю видно лише мовою дарі. У постійному наборі тестів закріплено лише екран 375×667 зі звичайним текстом. Про більший текст див. наступний пункт. Чи лишити екран входу на iPhone лише вертикальним, вирішує власник.
- **Великий текст.** Логотип і назва на кнопці Apple мають сталий розмір, як того вимагають пропорції Apple, тож із більшим текстом кнопка Apple не росте. Кнопка «Увійти» на iPhone має ту саму сталу висоту 44. Кнопка Google росте разом із текстом: у вимірах її висота була 40 при звичайному тексті, 66 при масштабі 1,65 на екрані 320×568 і 124 при масштабі 3,12 на екрані 375×667. Тоді вона вища за кнопку Apple, а Apple просить, щоб кнопка Apple була не меншою за інші кнопки входу. Тексти над кнопками теж ростуть і зсувають кнопки вниз. У тестах зі шрифтами-замінниками, телефон вертикально: з першим розміром із Larger Accessibility Sizes (масштаб 1,65) на екрані 320×568 кнопку Apple повністю видно трьома мовами з шести, а кнопку Google однією; з масштабом 1,94 на 320×568 обидві кнопки нижче краю екрана всіма мовами, на 375×667 кнопку Apple видно всіма мовами, а кнопку Google чотирма, на 375×812 і 390×844 обидві видно всіма мовами; з найбільшим розміром (масштаб 3,12) обидві кнопки нижче краю на всіх чотирьох екранах. Який розмір тексту iPhone дає який масштаб, узято з коду Flutter. На пристрої не міряли.

### Якщо тарифи не завантажились

Екран Pro тоді пише «Не вдалося завантажити тарифи підписки» або «Підписка зараз недоступна» і дає кнопку повтору. Pro-функції при цьому замкнені. Причини, які називають Apple ([TN3186](https://developer.apple.com/documentation/technotes/tn3186-troubleshooting-in-app-purchases-availability-in-the-sandbox)) і RevenueCat ([довідка](https://www.revenuecat.com/docs/offerings/troubleshooting-offerings)):

1. Угода Paid Apps, банк або податки не Active. Нова угода чи банківські дані можуть набирати чинності до 24 годин.
2. У підписки немає ціни або локалізації, або дані неповні. RevenueCat зараховує до потрібних даних і знімок екрана з нотатками. Станом на 2026-11-26 ціна, країни й англійська локалізація є в обох підписок; знімка екрана й нотаток немає; назва групи для показу є. Після правок чекати до години.
3. Bundle ID не збігається. У Xcode, App Store Connect і RevenueCat має бути точно `com.marvroute.app`, з тими самими малими літерами.
4. Підпис: не вибрано команду, недійсний сертифікат чи профіль, для App ID вимкнено In-App Purchase, або членство в Apple Developer Program не чинне.
5. Запуск у симуляторі, а не на iPhone, або покупку пробують без тестового покупця.
6. Збірку зібрано з чужим ключем через `--dart-define=REVENUECAT_API_KEY=…` (ключ Test Store або Android).
7. У RevenueCat продукти не входять в offering `default` або зник ключ In-App Purchase. За записами від 2026-11-23 тут усе гаразд.
8. iPhone на iOS 15 без Shared Secret (пункт 12 частини 3).

Як відрізнити причини. Запустити застосунок з Xcode і знайти в журналі рядки `[Purchases]`:

- текст про те, що жоден продукт із RevenueCat не вдалося отримати з App Store Connect, з посиланням `rev.cat/why-are-offerings-empty`: причина на боці App Store, пункти 1–5;
- текст про те, що для цього ключа в offerings немає продуктів: причина в RevenueCat, пункти 6–7;
- видно один тариф замість двох: не завантажився один продукт, дивитися його дані в App Store Connect;
- «Підписка зараз недоступна» без помилки в журналі: у RevenueCat немає поточного offering або в ньому немає місячного чи річного пакета.

Статус продуктів «Could not check» у панелі RevenueCat покупкам не заважає: він лише означає, що не підключено ключ App Store Connect API.

### Якщо покупка зупинилась на вікні входу Apple

Ознака: після кнопки покупки iOS питає Apple Account, вікно закривається, а застосунок нічого не показує й лишає екран тарифів. У Sandbox гроші не списуються, тож пробувати ще раз безпечно. Так було 2026-11-29 (блок Г, крок 4).

Позначки: **задокументовано** (є в довідці Apple чи RevenueCat або у відповіді працівника Apple), **лише повідомлення** (пишуть розробники, Apple цього не підтвердила), **порада розробника** (наш висновок, джерела немає).

1. **Увійти тестовим покупцем заздалегідь** (блок Б, кроки 5 і 6), потім купувати. Де цей пункт у налаштуваннях iPhone, задокументовано ([Apple: Sandbox](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox)).
2. **У вікні покупки вводити лише тестового покупця.** Що буде зі звичайним Apple Account, Apple не описує. Лише повідомлення: коли вхід у цьому вікні не вдається, застосунок отримує «покупку скасовано» без жодної помилки ([форум Apple, гілка 837358](https://developer.apple.com/forums/thread/837358)). На скасування застосунок нічого не показує.
3. **Екран «Apple Account Security» просить номер телефону.** Натиснути **Other options** → **Do not upgrade**: тестовий покупець увійде без номера. Задокументовано відповіддю працівника Apple (App Store Commerce Engineer) на [форумі Apple, гілка 839525](https://developer.apple.com/forums/thread/839525). Якщо це не допомогло, він просить надіслати запис екрана й журнал через Feedback Assistant.
4. **Не виходити із застосунку, поки вікно відкрите.** Чи закінчує вихід із застосунку покупку саме під час вікна входу, не підтверджено: джерела немає. Лише повідомлення про схожий випадок у справжньому магазині: покупець перейшов у банківський застосунок підтвердити оплату, і покупка повернулася як скасована. Працівник Apple (DTS Engineer) назвав таку покупку перерваною, а це очікуваною поведінкою, і радить після повернення натиснути кнопку покупки ще раз ([форум Apple, гілка 829335](https://developer.apple.com/forums/thread/829335)). Порада розробника: пароль тестового покупця мати під рукою ще до кнопки покупки, а якщо із застосунку довелося вийти, після повернення натиснути кнопку знову.
5. **Збій на боці Apple.** Лише повідомлення: у липні 2026 вхід тестовим покупцем не працював одразу в кількох розробників, з налаштувань iPhone теж. В автора гілки ті самі дії спрацювали наступного дня після того, як він звернувся до підтримки Apple ([форум Apple, гілка 837358](https://developer.apple.com/forums/thread/837358)). Тож спробувати пізніше. Порада розробника: якщо й тоді не виходить, створити нового тестового покупця (блок Б) і ввійти ним.

Що шукати в журналі Xcode під час спроби (журнал видно внизу вікна Xcode, блок В, крок 6):

- Рядки, що починаються з `[Purchases]`. Їх пише RevenueCat; задокументовано ([RevenueCat](https://www.revenuecat.com/docs/test-and-launch/debugging)). Докладний рівень журналу RevenueCat застосунок не вмикає, тож таких рядків може бути небагато.
- Рядок, що містить `[GoPro] purchase failed`. Його пише сам застосунок, і лише в налагоджувальній збірці; запуск з Xcode кнопкою **Run** зазвичай саме такий. Після помилки магазину в ньому після слова `store:` стоять назва, код і текст помилки Apple. Після скасованої покупки в ньому є `PURCHASE_CANCELLED`, а причини немає: для скасування RevenueCat її застосункові не передає. Обидва вигляди рядка виведено з коду застосунку й RevenueCat; на пристрої їх ще не бачили.
- Рядки самої iOS з `AMSErrorDomain Code=100` і словами «Authentication Failed». Лише повідомлення: такі рядки були в журналі автора [гілки 837358](https://developer.apple.com/forums/thread/837358), коли Apple відхилила вхід тестовим покупцем.

Знайдені рядки скопіювати й передати розробнику. Перед цим глянути, чи немає в них e-mail тестового покупця: рядки iOS застосунок не контролює.

## Як це влаштовано

- Решта застосунку питає лише одне: `EntitlementService(preferences).isPro`. Який це магазин і який продукт, знає тільки `lib/core/subscription/`.
- `SubscriptionController` тримає стан підписки. Він питає магазин під час запуску і щоразу, коли застосунок повертається на екран. Перемикання покупця, покупка й відновлення виконуються послідовно; запізнілий результат не записується в інший акаунт.
- Останню підтверджену відповідь магазину збережено на пристрої окремо для кожного акаунта. Тому Pro не «блимає» на старті й працює без інтернету:
  - оплачений період діє до кінця;
  - якщо підписка мала поновитися, а зв'язку немає, Pro тримається ще 3 дні;
  - скасована підписка закінчується рівно у свою дату;
  - відповідь магазину «не активна» вимикає Pro одразу.
- Статус не зберігається в резервних копіях, тож копія не може перенести Pro на інший пристрій.
- Покупець у RevenueCat: акаунт застосунку (Firebase UID). Куплене на iPhone працює на Android у тому самому акаунті. Виняток: акаунт, у якого є лише вхід через Apple, відкривається тільки на iPhone та iPad, бо на Android кнопки Apple немає. Гість є анонімним покупцем.
- Покупку гостя RevenueCat сам приєднує до акаунта лише тоді, коли акаунт новий або до нього ще ніколи не приєднували гостя ([правила RevenueCat](https://www.revenuecat.com/docs/customers/identifying-customers)). В інших випадках покупка лишається в акаунті магазину (Apple чи Google), і після входу Pro вимикається. Її повертає «Відновити покупку»: відновлення приєднує покупку до поточного акаунта ([Restore Behavior](https://www.revenuecat.com/docs/projects/restore-behavior)).
- Що відбувається, коли Pro зникає або з'являється (зміни від 2026-11-24, лише для збірок із ключем магазину):
  - **Автовиявлення поїздок.** Без Pro воно зупиняється, але налаштування користувача не стирається. Коли Pro повертається (наприклад, магазин відповів на кілька секунд пізніше за збережену відповідь), виявлення вмикається само з тими самими перевірками, що й після перезапуску. Зупинене вручну не вмикається.
  - **Оплата без підтвердження.** Якщо магазин міг узяти оплату, а RevenueCat її не підтвердив, екран Pro показує окреме повідомлення (не «спробуйте ще раз»). Застосунок сам перепитує сервер RevenueCat: одразу, а далі через 10, 30 і 90 секунд, доки Pro не ввімкнеться.
  - **Оновлення від магазину** під час іншого звернення більше не губиться: після нього виконується одна додаткова перевірка. Невдала перевірка стану повторюється через 10, 30 і 90 секунд.
  - **Промокод на Android.** Після повернення з Google Play застосунок сам один раз відновлює покупки, але лише якщо сторінка Google Play справді відкрилася і застосунок побував у фоні. У вікні є підказка натиснути «Відновити покупку», якщо Pro не ввімкнувся.
  - **Видалення акаунта.** Якщо є чинна підписка з магазину, вікно попереджає, що видалення її не скасовує, і дає кнопку керування підпискою.
  - **Екран Pro.** Коли є пробний період, під кнопкою стоїть пряме речення: скільки днів безкоштовно, яка ціна потім і що вона списується автоматично.
- Зміни від 2026-11-26 і 27, разом із ключем iPhone (перевірено тестами, на пристрої не запускали):
  - **Гість купив Pro і потім увійшов.** Якщо магазин не приєднав покупку до акаунта, екран Pro показує вгорі підказку з кнопкою «Відновити покупку». Підказка зникає, коли Pro ввімкнувся, після відновлення (навіть якщо воно нічого не знайшло) або після зміни акаунта. Позначку про неї збережено на пристрої для акаунта, окремо від налаштувань, тож у резервну копію вона не потрапляє. Після перезапуску застосунку підказка повертається, щойно магазин відповість, що Pro в акаунта немає. Звичайна кнопка «Відновити покупку» внизу екрана Pro є завжди, доки Pro вимкнений.
  - **Збережена відповідь магазину для гостя** стирається під час входу й після виходу з акаунта. RevenueCat після кожного виходу створює нового анонімного покупця, і стара відповідь йому не належить.
  - **Екран Pro після закінчення Pro.** Якщо Pro закінчився, поки екран відкритий, тарифи завантажуються заново. Так екран не обіцяє пробний період, який магазин цьому покупцеві вже не дасть.
  - **Пояснення «?» на екрані Pro** називає лише магазин цього пристрою: App Store на iPhone, Google Play на Android.
  - **Імовірна причина пропуску GPS** на екрані поїздки більше не називає Android: текст однаковий на iPhone та Android.
- Tester Pro видалено в усіх збірках. Старий статус `testerPro` у налаштуваннях або резервній копії читається як Free; чинна підписка RevenueCat повертає Pro через звичайну перевірку магазину. Поїздки й інші дані при цьому не видаляються.

| Файл | Що робить |
| --- | --- |
| `lib/core/subscription/subscription_config.dart` | Ключі RevenueCat і назва entitlement |
| `lib/core/subscription/subscription_controller.dart` | Стан підписки для всього застосунку |
| `lib/core/subscription/subscription_models.dart` | Стан, тарифи, правило офлайн-доступу |
| `lib/core/subscription/revenuecat_gateway.dart` | Єдине місце, де викликається RevenueCat |
| `lib/features/subscription/go_pro_screen.dart` | Paywall і екран керування підпискою |

## Межа Free / Pro

Безкоштовно: запис поїздок, ручне додавання, пальне й витрати, діаграми, базові звіти на екрані.

Pro: експорт PDF і CSV, хмарна копія, автовизначення поїздок, підсумки пального, чекліст закриття місяця, нагадування про обслуговування.

Дані, внесені на безкоштовному плані, завжди лишаються доступними.

## Що зробити, щоб увімкнути продажі

### 1. App Store Connect

1. Підписати угоду Paid Apps, заповнити банківські й податкові дані.
2. Створити групу підписок, наприклад «MarV Route Pro».
3. У групі створити два продукти:
   - `marvroute_pro_monthly` — 1 місяць, 4,99 USD;
   - `marvroute_pro_annual` — 1 рік, 44,99 USD.
4. Для кожного: локалізована назва й опис. Групі теж потрібна назва для показу хоча б однією мовою. Ціни для інших країн Apple перерахує від ціни в USD.
5. Пробний період: вступна пропозиція «Free», 1 тиждень, для нових підписників, на обох продуктах.
6. Бажано ввімкнути Billing Grace Period.

### 2. Google Play Console

1. Створити підписку `marvroute_pro`.
2. Додати два базові плани з автопоновленням: `monthly` (1 місяць, 4,99 USD) і `annual` (1 рік, 44,99 USD). План `monthly` позначити як backwards compatible.
3. Ціни для інших країн Google перерахує від ціни в USD.
4. Пробний період: на кожному плані пропозиція (offer) з безкоштовною фазою 7 днів для нових підписників.
5. Додати свій акаунт у License testers.

Якщо назви будуть інші, у них мають лишитися слова `month` і `annual` або `year`: за ними Профіль підписує тариф.

### 3. RevenueCat

1. Створити проєкт і додати два застосунки: App Store (`com.marvroute.app`) і Google Play (`com.marvroute.app`). Майстер налаштування попросить ключ In-App Purchase від Apple і JSON сервісного акаунта від Google.
2. Використати наявний entitlement **`marv_route_pro`** і прив'язати до нього реальні продукти обох магазинів. У Google Play це `marvroute_pro:monthly` і `marvroute_pro:annual`; після завантаження файлу доступу їх додає кнопка Import.
3. В offering `default` додати пакети **Monthly** і **Annual**.
4. Restore behavior залишити «Transfer to new App User ID». Із «Keep with original App User ID» покупка чи відновлення з іншого акаунта застосунку закінчуються помилкою ([RevenueCat](https://www.revenuecat.com/docs/projects/restore-behavior)). Окремого тексту для неї в застосунку немає: він покаже загальне «Покупка не пройшла» або «Підписка зараз недоступна».
5. Підключити сповіщення сервера від Apple і Google: поновлення й повернення коштів тоді приходять без затримки. Обидва підключено: Google 2026-11-24, Apple 2026-11-26.

### 4. Ключі в застосунку

Публічні SDK-ключі вписані в `lib/core/subscription/subscription_config.dart`:

```dart
static const androidApiKey = 'goog_...'; // вписано 2026-11-24
static const iosApiKey = 'appl_...'; // вписано 2026-11-26
```

Це публічні ключі, їх можна тримати в репозиторії. Порожній ключ вимикає магазин на своїй платформі: там Pro відкритий усім, а екран Pro каже «Pro зараз безкоштовний».

Тести не залежать від того, які ключі вписані: кожен тест сам каже, для якої збірки він (`subscriptionWithoutStore()` або `subscriptionWithStore()` у `test/subscription/fakes.dart`). Єдиний файл, що дивиться на справжні ключі, це `test/subscription/subscription_config_test.dart`. Він перевіряє, що обидва ключі є й мають правильний вигляд і що на обох платформах Pro дає лише магазин. Якщо ключ прибрати, цей тест треба змінити разом із ним.

Для запуску з Test Store ключ, як і раніше, передається через `--dart-define=REVENUECAT_API_KEY=test_...`; для релізних збірок цей параметр не використовувати. Параметр замінює ключ на всіх платформах.

### 5. Документи й декларації

Стан на 2026-11-24: правки сайту підготовлені **локально й не опубліковані** у локальній копії репозиторію сайту на комп'ютері власника (репозиторій `MarV-IT/web-site.MarVRoute`, поверх опублікованого `eb1b371`, без коміту): Умови, Політика конфіденційності, сторінки підтримки й видалення акаунта англійською, українською і французькою, а також головна сторінка англійською й українською. Публікує власник після перегляду; дату набрання чинності (зараз 24 листопада 2026) треба виставити на день публікації. Копії патчів лежать лише на комп'ютері власника й у репозиторій не входять.

Опублікований сайт перевірено 2026-11-26. Англійські Умови (чинні з 10 листопада 2026) досі кажуть, що підписки ще не продаються і що Pro буде річною підпискою; місячного тарифу й RevenueCat там немає. Англійська Політика конфіденційності (та сама дата) не згадує RevenueCat, покупки чи підписки. Екран Pro веде саме на ці сторінки, тому правки треба опублікувати до випуску збірки з платежами і до подання в Apple.

Що мало змінитися (і змінено в локальній копії):

- **Умови на сайті.** Зараз там написано, що Pro продається лише як річна підписка. Треба дописати місячну, 7 днів пробного періоду, автопоновлення і де скасувати.
- **Політика конфіденційності.** Додати RevenueCat як обробника: він отримує ідентифікатор акаунта й історію покупок. Рекламні ідентифікатори в застосунку вимкнені.
- **Play Console → Data safety.** Додати «Purchase history».
- **Вхід через Apple в Політиці конфіденційності.** Ще не підготовлено: локальна копія сайту називає серед способів входу лише Google (переглянуто 2026-11-28). Що дописати, є в розділі [Вхід через Apple: що зробити власнику](#вхід-через-apple-що-зробити-власнику), крок 10. Нових типів даних для App Privacy це не додає: від Apple застосунок просить лише e-mail, а Email Address і User ID уже заявлено.
- **App Store → App Privacy.** Додати Purchases → Purchase History (станом на 2026-11-26 не заявлено). Що саме відповісти, написано в частині 3 розділу [Перевірка підписки на iPhone](#перевірка-підписки-на-iphone).

### 6. Випуск

Версію піднято до 1.0.4+15, текст «Що нового» оновлено, ключі Android та iPhone в коді.

**Android.** Зібрати підписаний пакет, покласти його у внутрішнє тестування Google Play, зробити тестову покупку (чекліст нижче) і лише після цього просувати у відкрите тестування та продакшн. Наступне завантаження в Google Play після цього потребує versionCode 16 або вище.

**iPhone.** Порядок такий, подробиці в розділі [Перевірка підписки на iPhone](#перевірка-підписки-на-iphone):

1. Тестова покупка в Sandbox на власному iPhone зі збірки, запущеної з MacBook. Це перший справжній запуск коду покупки для iOS.
2. За потреби: збірка в TestFlight для інших тестувальників. Кожне завантаження в App Store Connect потребує номера збірки, якого там ще не було. Станом на 2026-11-26 там є лише 1.0.0 (8), тож 15 вільний.
3. Підготовка до розгляду: сайт, вхід (правило 4.8: кроки власника для Sign in with Apple і перевірка на iPhone), знімок екрана й нотатки, App Privacy.
4. Подання одним пакетом: нова версія застосунку, група підписок і обидві підписки. Окремо від версії першу підписку Apple не розглядає.
5. Після схвалення: випуск версії, одна справжня покупка для перевірки, далі коди пропозицій.

Номер версії спільний для обох платформ (`pubspec.yaml`). Вікно «Що нового» показується один раз на версію. iPhone, на якому вже відкривали збірку 1.0.4 без ключа, бачив там «Pro зараз безкоштовний» і текст про платну підписку вже не побачить, доки версія не зміниться. В App Store і TestFlight є лише 1.0.0 (8), тож це можуть бути тільки пристрої, на які 1.0.4 ставили з MacBook.

## Перевірка перед випуском

Усі чотири сценарії на обох платформах:

- [ ] **Покупка.** Pro вмикається одразу, у Профілі видно тариф і дату.
- [ ] **Скасування** в магазині. Після повернення в застосунок у Профілі «Скасовано. Pro діє до …», Pro працює до кінця періоду.
- [ ] **Поновлення.** Дата в Профілі змінюється, Pro не переривається.
- [ ] **Відновлення на чистому пристрої.** Після перевстановлення «Відновити покупку» повертає Pro.

Додатково:

- [ ] Без підписки Pro-функції недоступні, а безкоштовні працюють однаково з підпискою і без неї.
- [ ] Режим «у літаку» з активною підпискою: Pro не зникає.
- [ ] iOS: окремий прохід для grace period і billing retry.
- [ ] Android: пауза підписки в Play.
- [ ] Покупка на одній платформі відкриває Pro на іншій у тому самому акаунті (вхід через e-mail або Google; акаунт, у якого є лише вхід через Apple, на Android не відкривається).
- [ ] Paywall містить ціну, період, умови поновлення, «Відновити покупку», «Умови використання», «Політика конфіденційності».

Як тестувати:

- **iOS:** Sandbox-акаунт на власному iPhone або TestFlight. Покрокова інструкція є в розділі [Перевірка підписки на iPhone](#перевірка-підписки-на-iphone).
  - У Sandbox місячна підписка поновлюється кожні 5 хвилин, річна щогодини, не більше 12 разів. У TestFlight будь-яка підписка поновлюється раз на добу, до 6 разів за тиждень.
  - Тестову підписку скасовують у налаштуваннях iPhone (Settings → Developer → Sandbox Apple Account; на iOS 16 і 17, за RevenueCat, Settings → App Store → Sandbox Account), а не кнопкою «Керувати підпискою» в застосунку.
  - StoreKit Testing у Xcode з локальним файлом `.storekit` не налаштовано: такого файлу в репозиторії немає. Цей спосіб слабший за Sandbox: покупки підписує сам Xcode, а справжні продукти з App Store Connect, угоди й сервери Apple не перевіряються ([Apple](https://developer.apple.com/documentation/xcode/setting-up-storekit-testing-in-xcode)).
- **Android:** збірка у внутрішньому тестуванні Play і акаунт із License testers. Періоди теж прискорені.
- **Без магазинів:** RevenueCat Test Store. Запуск із тестовим ключем:

  ```sh
  flutter run --dart-define=REVENUECAT_API_KEY=test_...
  ```

Безкоштовний Pro для себе чи тестувальників у релізній збірці видається в панелі RevenueCat (Customers → Grant entitlement), а не перемикачем у застосунку.

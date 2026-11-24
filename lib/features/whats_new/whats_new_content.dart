import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../core/localization/app_strings.dart';
import '../../core/subscription/subscription_controller.dart';

/// The version these notes describe. Must match the version name in
/// pubspec.yaml (a test checks it): when it changes, everyone who updates
/// sees the new notes once.
const whatsNewVersion = '1.0.4';

class WhatsNewItem {
  const WhatsNewItem({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

const _icons = [
  Icons.workspace_premium_outlined,
  Icons.calendar_month_outlined,
  Icons.route_outlined,
];

/// What changed in [whatsNewVersion], in [language].
///
/// [storeEnabled] says whether Pro is on sale in this build; it defaults
/// to the app's own state. This version's notes are about the paid
/// subscription and are only true where Pro is sold. A build without a
/// store says what its Pro screen says: every Pro feature is open.
List<WhatsNewItem> whatsNewItems(AppLanguage language, {bool? storeEnabled}) {
  if (!(storeEnabled ?? appSubscription.storeEnabled)) {
    final s = AppStrings(language);
    return [
      WhatsNewItem(
        icon: Icons.lock_open_outlined,
        title: s.proFreeNowTitle,
        body: s.proFreeNowBody,
      ),
    ];
  }
  final texts = _texts[language] ?? _texts[AppLanguage.english]!;
  return [
    for (var i = 0; i < texts.length; i++)
      WhatsNewItem(icon: _icons[i], title: texts[i].$1, body: texts[i].$2),
  ];
}

const Map<AppLanguage, List<(String, String)>> _texts = {
  AppLanguage.english: [
    (
      'MarV Route Pro subscription',
      'PDF and CSV export, cloud backup, automatic trip detection, fuel summaries, the monthly close checklist and maintenance reminders now need Pro. New subscribers get 7 days free.',
    ),
    (
      'Monthly or yearly',
      'Choose a plan in Profile, under Subscription. Cancel any time in your store subscriptions. If you have a promo code, enter it on the Pro screen.',
    ),
    (
      'Free features stay free',
      'Recording trips, adding them by hand, fuel and expenses, charts and on-screen reports work without a subscription. Your records always stay available.',
    ),
  ],
  AppLanguage.spanish: [
    (
      'Suscripción MarV Route Pro',
      'La exportación en PDF y CSV, la copia en la nube, la detección automática de viajes, los resúmenes de combustible, la lista de cierre mensual y los recordatorios de mantenimiento ahora requieren Pro. Los nuevos suscriptores tienen 7 días de prueba gratuita.',
    ),
    (
      'Mensual o anual',
      'Elige un plan en Perfil, en la sección Suscripción. Puedes cancelar cuando quieras en las suscripciones de tu tienda. Si tienes un código promocional, introdúcelo en la pantalla Pro.',
    ),
    (
      'Las funciones gratuitas siguen siendo gratis',
      'Grabar viajes, añadirlos manualmente, el combustible y los gastos, los gráficos y los informes en pantalla funcionan sin suscripción. Tus registros siempre siguen disponibles.',
    ),
  ],
  AppLanguage.french: [
    (
      'Abonnement MarV Route Pro',
      'L’export en PDF et CSV, la sauvegarde cloud, la détection automatique des trajets, les résumés carburant, la liste de clôture mensuelle et les rappels d’entretien nécessitent désormais Pro. Les nouveaux abonnés ont 7 jours d’essai gratuit.',
    ),
    (
      'Mensuel ou annuel',
      'Choisissez une offre dans Profil, section Abonnement. Vous pouvez annuler à tout moment dans les abonnements de votre boutique d’applications. Si vous avez un code promo, saisissez-le sur l’écran Pro.',
    ),
    (
      'Les fonctions gratuites restent gratuites',
      'L’enregistrement des trajets, leur ajout manuel, le carburant et les dépenses, les graphiques et les rapports à l’écran fonctionnent sans abonnement. Vos données restent toujours accessibles.',
    ),
  ],
  AppLanguage.russian: [
    (
      'Подписка MarV Route Pro',
      'Экспорт в PDF и CSV, облачная резервная копия, авто-обнаружение поездок, сводки по топливу, чек-лист закрытия месяца и напоминания об обслуживании теперь доступны только с Pro. У новых подписчиков бесплатный период 7 дней.',
    ),
    (
      'Месячная или годовая',
      'Выберите тариф в Профиле, в разделе «Подписка». Отменить можно в любой момент в подписках вашего магазина приложений. Если у вас есть промокод, введите его на экране Pro.',
    ),
    (
      'Бесплатное остаётся бесплатным',
      'Запись поездок, добавление вручную, топливо и расходы, диаграммы и отчёты на экране работают без подписки. Ваши записи всегда остаются доступными.',
    ),
  ],
  AppLanguage.ukrainian: [
    (
      'Підписка MarV Route Pro',
      'Експорт у PDF і CSV, хмарна резервна копія, авто-виявлення поїздок, підсумки пального, чекліст закриття місяця та нагадування про обслуговування тепер доступні лише з Pro. Для нових підписників безкоштовний період 7 днів.',
    ),
    (
      'Місячна або річна',
      'Оберіть тариф у Профілі, у розділі «Підписка». Скасувати можна будь-коли в підписках вашого магазину додатків. Якщо маєте промокод, введіть його на екрані Pro.',
    ),
    (
      'Безкоштовне лишається безкоштовним',
      'Запис поїздок, додавання вручну, пальне й витрати, діаграми та звіти на екрані працюють без підписки. Ваші записи завжди лишаються доступними.',
    ),
  ],
  AppLanguage.dari: [
    (
      'اشتراک MarV Route Pro',
      'خروجی PDF و CSV، پشتیبان ابری، شناسایی خودکار سفر، خلاصه سوخت، فهرست بستن ماهانه و یادآوری‌های نگهداری اکنون به Pro نیاز دارند. مشترکان جدید 7 روز دوره رایگان دارند.',
    ),
    (
      'ماهانه یا سالانه',
      'یک طرح را در پروفایل، در بخش «اشتراک» انتخاب کنید. هر زمان می‌توانید در بخش اشتراک‌های فروشگاه خود لغو کنید. اگر کد تبلیغاتی دارید، آن را در صفحه Pro وارد کنید.',
    ),
    (
      'امکانات رایگان، رایگان می‌مانند',
      'ثبت سفر، افزودن دستی سفر، سوخت و هزینه‌ها، نمودارها و گزارش‌های روی صفحه بدون اشتراک کار می‌کنند. سوابق شما همیشه در دسترس می‌ماند.',
    ),
  ],
};

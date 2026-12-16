import '../../app/app.dart';

class AppStrings {
  final AppLanguage currentLanguage;

  const AppStrings(this.currentLanguage);

  String get testPaymentsNotice => _value(
    en: 'Test payment — no money is charged. Choose a result in the test window. Test subscriptions renew and expire faster.',
    es: 'Pago de prueba: no se cobra dinero. Elige un resultado en la ventana de prueba. Las suscripciones de prueba se renuevan y caducan más rápido.',
    fr: 'Paiement de test : aucun débit. Choisissez un résultat dans la fenêtre de test. Les abonnements de test se renouvellent et expirent plus vite.',
    ru: 'Тестовая оплата — деньги не списываются. Выберите результат в тестовом окне. Тестовые подписки продлеваются и истекают быстрее.',
    uk: 'Тестова оплата — кошти не списуються. Виберіть результат у тестовому вікні. Тестові підписки поновлюються та завершуються швидше.',
    fa: 'پرداخت آزمایشی است و پولی کسر نمی‌شود. نتیجه را در پنجرهٔ آزمایش انتخاب کنید. اشتراک‌های آزمایشی زودتر تمدید و منقضی می‌شوند.',
  );

  String get rateApp => _value(
    en: 'Rate MarV Route',
    es: 'Valorar MarV Route',
    fr: 'Noter MarV Route',
    ru: 'Оценить MarV Route',
    uk: 'Оцінити MarV Route',
    fa: 'امتیاز دادن به MarV Route',
  );
  String get rateAppSubtitle => _value(
    en: 'Open the app store to leave a review.',
    es: 'Abre la tienda para dejar una reseña.',
    fr: 'Ouvrir la boutique pour laisser un avis.',
    ru: 'Открыть магазин приложений и оставить отзыв.',
    uk: 'Відкрити магазин додатків і залишити відгук.',
    fa: 'برای نوشتن نظر، فروشگاه برنامه را باز کنید.',
  );
  String get automaticReviewRequests => _value(
    en: 'Ask me to rate the app',
    es: 'Pedir que valore la aplicación',
    fr: 'Me proposer de noter l’application',
    ru: 'Предлагать оценить приложение',
    uk: 'Пропонувати оцінити додаток',
    fa: 'درخواست امتیاز دادن به برنامه',
  );
  String get automaticReviewRequestsSubtitle => _value(
    en: 'Occasional requests after using the app. Turn off to stop asking.',
    es: 'Solicitudes ocasionales después de usar la aplicación. Desactiva para no recibirlas.',
    fr: 'Demandes occasionnelles après utilisation. Désactivez pour ne plus en recevoir.',
    ru: 'Редкие запросы после использования. Отключите, чтобы больше не спрашивать.',
    uk: 'Зрідка після використання. Вимкніть, щоб більше не запитувати.',
    fa: 'گاهی پس از استفاده درخواست می‌شود. برای توقف، خاموش کنید.',
  );
  String get reviewRequestsStopped => _value(
    en: 'Automatic requests are off because you opened the store to review the app.',
    es: 'Las solicitudes están desactivadas porque abriste la tienda para valorar la aplicación.',
    fr: 'Les demandes sont désactivées car vous avez ouvert la boutique pour donner un avis.',
    ru: 'Запросы отключены после перехода в магазин для оценки приложения.',
    uk: 'Запити вимкнено після переходу до магазину для оцінювання додатку.',
    fa: 'پس از باز کردن فروشگاه برای نوشتن نظر، درخواست‌ها خاموش شده‌اند.',
  );
  String get reviewActionFailed => _value(
    en: 'Could not complete this action. Please try again.',
    es: 'No se pudo completar la acción. Inténtalo de nuevo.',
    fr: 'Impossible de terminer cette action. Réessayez.',
    ru: 'Не удалось выполнить действие. Попробуйте ещё раз.',
    uk: 'Не вдалося виконати дію. Спробуйте ще раз.',
    fa: 'این کار انجام نشد. لطفاً دوباره تلاش کنید.',
  );

  // ─── Navigation ───────────────────────────────────────────────────────────

  String get today => _value(
    en: 'Today',
    es: 'Hoy',
    fr: "Aujourd'hui",
    ru: 'Сегодня',
    uk: 'Сьогодні',
    fa: 'امروز',
  );

  String get home => _value(
    en: 'Home',
    es: 'Inicio',
    fr: 'Accueil',
    ru: 'Главная',
    uk: 'Головна',
    fa: 'خانه',
  );

  String get trips => _value(
    en: 'Trips',
    es: 'Viajes',
    fr: 'Trajets',
    ru: 'Поездки',
    uk: 'Поїздки',
    fa: 'سفرها',
  );

  String get add => _value(
    en: 'Add',
    es: 'Añadir',
    fr: 'Ajouter',
    ru: 'Добавить',
    uk: 'Додати',
    fa: 'افزودن',
  );

  String get reports => _value(
    en: 'Reports',
    es: 'Informes',
    fr: 'Rapports',
    ru: 'Отчёты',
    uk: 'Звіти',
    fa: 'گزارش‌ها',
  );

  String get profile => _value(
    en: 'Profile',
    es: 'Perfil',
    fr: 'Profil',
    ru: 'Профиль',
    uk: 'Профіль',
    fa: 'پروفایل',
  );

  // ─── Today screen ─────────────────────────────────────────────────────────

  String get todayDistance => _value(
    en: 'Today distance',
    es: 'Distancia de hoy',
    fr: 'Distance du jour',
    ru: 'Дистанция за сегодня',
    uk: 'Дистанція за сьогодні',
    fa: 'مسافت امروز',
  );

  String get tripsRecorded => _value(
    en: 'Trips recorded',
    es: 'Viajes registrados',
    fr: 'Trajets enregistrés',
    ru: 'Поездок записано',
    uk: 'Поїздок записано',
    fa: 'سفرهای ثبت شده',
  );

  String get businessTrips => _value(
    en: 'Business trips',
    es: 'Viajes de trabajo',
    fr: 'Trajets professionnels',
    ru: 'Рабочие поездки',
    uk: 'Робочі поїздки',
    fa: 'سفرهای کاری',
  );

  String get tripsNeedReview => _value(
    en: '2 trips need review',
    es: '2 viajes necesitan revisión',
    fr: '2 trajets à vérifier',
    ru: '2 поездки требуют проверки',
    uk: '2 поїздки треба перевірити',
    fa: '۲ سفر نیاز به بررسی دارند',
  );

  String get quickActions => _value(
    en: 'Quick actions',
    es: 'Acciones rápidas',
    fr: 'Actions rapides',
    ru: 'Быстрые действия',
    uk: 'Швидкі дії',
    fa: 'اقدام‌های سریع',
  );

  String get startTrip => _value(
    en: 'Start trip',
    es: 'Iniciar viaje',
    fr: 'Démarrer',
    ru: 'Начать поездку',
    uk: 'Почати поїздку',
    fa: 'شروع سفر',
  );

  String get addManually => _value(
    en: 'Add manually',
    es: 'Añadir manualmente',
    fr: 'Ajouter manuellement',
    ru: 'Добавить вручную',
    uk: 'Додати вручну',
    fa: 'افزودن دستی',
  );

  String get addExpense => _value(
    en: 'Add expense',
    es: 'Añadir gasto',
    fr: 'Ajouter une dépense',
    ru: 'Добавить расход',
    uk: 'Додати витрату',
    fa: 'افزودن هزینه',
  );

  String get expenseType => _value(
    en: 'Expense type',
    es: 'Tipo de gasto',
    fr: 'Type de dépense',
    ru: 'Тип расхода',
    uk: 'Тип витрати',
    fa: 'نوع هزینه',
  );

  String get amount => _value(
    en: 'Amount',
    es: 'Importe',
    fr: 'Montant',
    ru: 'Сумма',
    uk: 'Сума',
    fa: 'مبلغ',
  );

  String get vendor => _value(
    en: 'Vendor',
    es: 'Proveedor',
    fr: 'Fournisseur',
    ru: 'Продавец',
    uk: 'Продавець',
    fa: 'فروشنده',
  );

  String get repair => _value(
    en: 'Repair',
    es: 'Reparación',
    fr: 'Réparation',
    ru: 'Ремонт',
    uk: 'Ремонт',
    fa: 'تعمیر',
  );

  String get serviceExpense => _value(
    en: 'Service',
    es: 'Servicio',
    fr: 'Service',
    ru: 'Сервис',
    uk: 'Сервіс',
    fa: 'سرویس',
  );

  String get saveExpense => _value(
    en: 'Save expense',
    es: 'Guardar gasto',
    fr: 'Enregistrer la dépense',
    ru: 'Сохранить расход',
    uk: 'Зберегти витрату',
    fa: 'ذخیره هزینه',
  );

  String get expenseSaved => _value(
    en: 'Expense saved',
    es: 'Gasto guardado',
    fr: 'Dépense enregistrée',
    ru: 'Расход сохранён',
    uk: 'Витрату збережено',
    fa: 'هزینه ذخیره شد',
  );

  String get recentExpenses => _value(
    en: 'Recent expenses',
    es: 'Gastos recientes',
    fr: 'Dépenses récentes',
    ru: 'Недавние расходы',
    uk: 'Останні витрати',
    fa: 'هزینه‌های اخیر',
  );

  String get noExpenses => _value(
    en: 'No expenses yet',
    es: 'Aún no hay gastos',
    fr: 'Aucune dépense pour le moment',
    ru: 'Расходов пока нет',
    uk: 'Витрат ще немає',
    fa: 'هنوز هزینه‌ای وجود ندارد',
  );

  String get expenseAmountMustBePositive => _value(
    en: 'Expense amount must be greater than 0',
    es: 'El importe debe ser mayor que 0',
    fr: 'Le montant doit être supérieur à 0',
    ru: 'Сумма расхода должна быть больше 0',
    uk: 'Сума витрати має бути більшою за 0',
    fa: 'مبلغ هزینه باید بیشتر از ۰ باشد',
  );

  // ─── Add trip screen ──────────────────────────────────────────────────────

  String get addTrip => _value(
    en: 'Add Trip',
    es: 'Añadir viaje',
    fr: 'Ajouter un trajet',
    ru: 'Добавить поездку',
    uk: 'Додати поїздку',
    fa: 'افزودن سفر',
  );

  String get from => _value(
    en: 'From',
    es: 'Desde',
    fr: 'De',
    ru: 'Откуда',
    uk: 'Звідки',
    fa: 'از',
  );

  String get to => _value(
    en: 'To',
    es: 'Hasta',
    fr: 'Vers',
    ru: 'Куда',
    uk: 'Куди',
    fa: 'به',
  );

  String get distance => _value(
    en: 'Distance',
    es: 'Distancia',
    fr: 'Distance',
    ru: 'Дистанция',
    uk: 'Дистанція',
    fa: 'مسافت',
  );

  String get category => _value(
    en: 'Category',
    es: 'Categoría',
    fr: 'Catégorie',
    ru: 'Категория',
    uk: 'Категорія',
    fa: 'دسته‌بندی',
  );

  String get business => _value(
    en: 'Business',
    es: 'Trabajo',
    fr: 'Professionnel',
    ru: 'Рабочая',
    uk: 'Робоча',
    fa: 'کاری',
  );

  String get personal => _value(
    en: 'Personal',
    es: 'Personal',
    fr: 'Personnel',
    ru: 'Личная',
    uk: 'Особиста',
    fa: 'شخصی',
  );

  String get saveTripButton => _value(
    en: 'Save Trip',
    es: 'Guardar viaje',
    fr: 'Enregistrer le trajet',
    ru: 'Сохранить поездку',
    uk: 'Зберегти поїздку',
    fa: 'ذخیره سفر',
  );

  String get tripSaved => _value(
    en: 'Trip saved',
    es: 'Viaje guardado',
    fr: 'Trajet enregistré',
    ru: 'Поездка сохранена',
    uk: 'Поїздку збережено',
    fa: 'سفر ذخیره شد',
  );

  String get saveTrip => tripSaved;

  String get editTrip => _value(
    en: 'Edit Trip',
    es: 'Editar viaje',
    fr: 'Modifier le trajet',
    ru: 'Изменить поездку',
    uk: 'Редагувати поїздку',
    fa: 'ویرایش سفر',
  );

  String get updateTrip => _value(
    en: 'Update Trip',
    es: 'Actualizar viaje',
    fr: 'Mettre à jour le trajet',
    ru: 'Обновить поездку',
    uk: 'Оновити поїздку',
    fa: 'بروزرسانی سفر',
  );

  String get tripUpdated => _value(
    en: 'Trip updated',
    es: 'Viaje actualizado',
    fr: 'Trajet mis à jour',
    ru: 'Поездка обновлена',
    uk: 'Поїздку оновлено',
    fa: 'سفر بروز شد',
  );

  String get deleteTrip => _value(
    en: 'Delete trip',
    es: 'Eliminar viaje',
    fr: 'Supprimer le trajet',
    ru: 'Удалить поездку',
    uk: 'Видалити поїздку',
    fa: 'حذف سفر',
  );

  String get confirmDelete => _value(
    en: 'Delete this trip?',
    es: '¿Eliminar este viaje?',
    fr: 'Supprimer ce trajet?',
    ru: 'Удалить эту поездку?',
    uk: 'Видалити цю поїздку?',
    fa: 'این سفر حذف شود؟',
  );

  String get deleteConfirmMessage => _value(
    en: 'This trip will be permanently deleted.',
    es: 'Este viaje será eliminado permanentemente.',
    fr: 'Ce trajet sera supprimé définitivement.',
    ru: 'Эта поездка будет удалена безвозвратно.',
    uk: 'Цю поїздку буде видалено назавжди.',
    fa: 'این سفر به طور دائمی حذف خواهد شد.',
  );

  String get businessPurpose => _value(
    en: 'Business purpose',
    es: 'Propósito de negocio',
    fr: 'Objet professionnel',
    ru: 'Цель поездки',
    uk: 'Мета поїздки',
    fa: 'هدف تجاری',
  );

  String get notes => _value(
    en: 'Notes',
    es: 'Notas',
    fr: 'Notes',
    ru: 'Заметки',
    uk: 'Нотатки',
    fa: 'یادداشت‌ها',
  );

  // ─── Reports screen ───────────────────────────────────────────────────────

  String get thisMonth => _value(
    en: 'This month',
    es: 'Este mes',
    fr: 'Ce mois-ci',
    ru: 'Этот месяц',
    uk: 'Цього місяця',
    fa: 'این ماه',
  );

  String get thisWeek => _value(
    en: 'This week',
    es: 'Esta semana',
    fr: 'Cette semaine',
    ru: 'Эта неделя',
    uk: 'Цього тижня',
    fa: 'این هفته',
  );

  String get thisYear => _value(
    en: 'This year',
    es: 'Este año',
    fr: 'Cette année',
    ru: 'Этот год',
    uk: 'Цього року',
    fa: 'این سال',
  );

  String get lastMonth => _value(
    en: 'Last month',
    es: 'Mes pasado',
    fr: 'Mois dernier',
    ru: 'Прошлый месяц',
    uk: 'Минулий місяць',
    fa: 'ماه گذشته',
  );

  String get customRange => _value(
    en: 'Custom',
    es: 'Personalizado',
    fr: 'Personnalisé',
    ru: 'Свой период',
    uk: 'Власний',
    fa: 'سفارشی',
  );

  String get reportPeriod => _value(
    en: 'Report period',
    es: 'Período del informe',
    fr: 'Période du rapport',
    ru: 'Период отчёта',
    uk: 'Період звіту',
    fa: 'دوره گزارش',
  );

  String get selectDateRange => _value(
    en: 'Select date range',
    es: 'Seleccionar período',
    fr: 'Sélectionner la période',
    ru: 'Выбрать период',
    uk: 'Вибрати діапазон дат',
    fa: 'انتخاب بازه تاریخ',
  );

  String get periodLabel => _value(
    en: 'Period',
    es: 'Período',
    fr: 'Période',
    ru: 'Период',
    uk: 'Період',
    fa: 'دوره',
  );

  String get fromDate => _value(
    en: 'From',
    es: 'Desde',
    fr: 'Du',
    ru: 'С',
    uk: 'З',
    fa: 'از تاریخ',
  );

  String get toDate => _value(
    en: 'To',
    es: 'Hasta',
    fr: 'Au',
    ru: 'По',
    uk: 'По',
    fa: 'تا تاریخ',
  );

  String get expenses => _value(
    en: 'Expenses',
    es: 'Gastos',
    fr: 'Dépenses',
    ru: 'Расходы',
    uk: 'Витрати',
    fa: 'هزینه‌ها',
  );

  String get fuelParkingTolls => _value(
    en: 'Fuel, parking, tolls',
    es: 'Combustible, parking, peajes',
    fr: 'Carburant, parking, péages',
    ru: 'Топливо, парковка, платные дороги',
    uk: 'Пальне, паркування, платні дороги',
    fa: 'سوخت، پارکینگ، عوارض',
  );

  String get exportReport => _value(
    en: 'Export Report',
    es: 'Exportar informe',
    fr: 'Exporter le rapport',
    ru: 'Экспорт отчёта',
    uk: 'Експорт звіту',
    fa: 'خروجی گزارش',
  );

  String get exportSimplePdf => _value(
    en: 'Export Simple PDF',
    es: 'Exportar PDF simple',
    fr: 'Exporter PDF simple',
    ru: 'Экспорт простого PDF',
    uk: 'Експорт простого PDF',
    fa: 'خروجی PDF ساده',
  );

  String get exportDetailedPdf => _value(
    en: 'Export Detailed PDF',
    es: 'Exportar PDF detallado',
    fr: 'Exporter PDF détaillé',
    ru: 'Экспорт подробного PDF',
    uk: 'Експорт детального PDF',
    fa: 'خروجی PDF مفصل',
  );

  String get accountantFriendlyReport => _value(
    en: 'Accountant-friendly mileage and expense report.',
    es: 'Informe de kilometraje y gastos para contadores.',
    fr: 'Rapport de kilométrage et de dépenses pour comptables.',
    ru: 'Отчёт о пробеге и расходах для бухгалтера.',
    uk: 'Звіт про пробіг і витрати для бухгалтера.',
    fa: 'گزارش کیلومتراژ و هزینه برای حسابدار.',
  );

  String get exporting => _value(
    en: 'Exporting…',
    es: 'Exportando…',
    fr: 'Exportation…',
    ru: 'Экспорт…',
    uk: 'Експортування…',
    fa: 'در حال خروجی…',
  );

  String get exportFailed => _value(
    en: 'Export failed',
    es: 'Error al exportar',
    fr: "Échec de l'export",
    ru: 'Ошибка экспорта',
    uk: 'Помилка експорту',
    fa: 'خروجی ناموفق',
  );

  String get exportCsv => _value(
    en: 'Export CSV',
    es: 'Exportar CSV',
    fr: 'Exporter CSV',
    ru: 'Экспорт CSV',
    uk: 'Експорт CSV',
    fa: 'خروجی CSV',
  );

  String get csvExportFailed => _value(
    en: 'CSV export failed',
    es: 'Error al exportar CSV',
    fr: "Échec de l'export CSV",
    ru: 'Ошибка экспорта CSV',
    uk: 'Помилка експорту CSV',
    fa: 'خروجی CSV ناموفق',
  );

  // ─── Backup / restore ─────────────────────────────────────────────────────

  String get dataBackup => _value(
    en: 'Data & Backup',
    es: 'Datos y copia de seguridad',
    fr: 'Données et sauvegarde',
    ru: 'Данные и резервная копия',
    uk: 'Дані та резервна копія',
    fa: 'داده‌ها و پشتیبان',
  );

  String get exportBackup => _value(
    en: 'Export Backup',
    es: 'Exportar copia de seguridad',
    fr: 'Exporter la sauvegarde',
    ru: 'Экспорт резервной копии',
    uk: 'Експорт резервної копії',
    fa: 'خروجی پشتیبان',
  );

  String get importBackup => _value(
    en: 'Import Backup',
    es: 'Importar copia de seguridad',
    fr: 'Importer la sauvegarde',
    ru: 'Импорт резервной копии',
    uk: 'Імпорт резервної копії',
    fa: 'وارد کردن پشتیبان',
  );

  String get backupExported => _value(
    en: 'Backup ready to share',
    es: 'Copia lista para compartir',
    fr: 'Sauvegarde prête à partager',
    ru: 'Резервная копия готова',
    uk: 'Резервна копія готова до надсилання',
    fa: 'پشتیبان آماده اشتراک',
  );

  String get backupExportFailed => _value(
    en: 'Backup export failed',
    es: 'Error al exportar copia',
    fr: 'Échec de l\'export sauvegarde',
    ru: 'Ошибка экспорта копии',
    uk: 'Помилка експорту копії',
    fa: 'خروجی پشتیبان ناموفق',
  );

  String get backupImportConfirmTitle => _value(
    en: 'Import backup?',
    es: '¿Importar copia de seguridad?',
    fr: 'Importer la sauvegarde?',
    ru: 'Импортировать резервную копию?',
    uk: 'Імпортувати резервну копію?',
    fa: 'وارد کردن پشتیبان؟',
  );

  String get backupImportConfirmMessage => _value(
    en: 'Importing a backup will replace all your current trips, preferences, and work mode settings.',
    es: 'Importar una copia reemplazará todos tus viajes, preferencias y configuración de modo trabajo.',
    fr: 'Importer une sauvegarde remplacera tous vos trajets, préférences et paramètres de travail.',
    ru: 'Импорт резервной копии заменит все поездки, настройки и параметры рабочего режима.',
    uk: 'Імпорт резервної копії замінить усі поїздки, налаштування та параметри робочого режиму.',
    fa: 'وارد کردن پشتیبان، تمام سفرها، تنظیمات و حالت کاری فعلی شما را جایگزین می‌کند.',
  );

  String get backupImported => _value(
    en: 'Backup restored successfully',
    es: 'Copia restaurada correctamente',
    fr: 'Sauvegarde restaurée',
    ru: 'Резервная копия восстановлена',
    uk: 'Резервну копію відновлено',
    fa: 'پشتیبان با موفقیت بازیابی شد',
  );

  String get backupImportFailed => _value(
    en: 'Backup import failed',
    es: 'Error al importar copia',
    fr: 'Échec de l\'import sauvegarde',
    ru: 'Ошибка импорта копии',
    uk: 'Помилка імпорту копії',
    fa: 'وارد کردن پشتیبان ناموفق',
  );

  // ─── Profile screen ───────────────────────────────────────────────────────

  String get driverName => _value(
    en: 'Driver name',
    es: 'Nombre del conductor',
    fr: 'Nom du conducteur',
    ru: 'Имя водителя',
    uk: "Ім'я водія",
    fa: 'نام راننده',
  );

  String get businessName => _value(
    en: 'Business name',
    es: 'Nombre del negocio',
    fr: "Nom de l'entreprise",
    ru: 'Название компании',
    uk: 'Назва компанії',
    fa: 'نام کسب‌وکار',
  );

  String get vehicle => _value(
    en: 'Vehicle',
    es: 'Vehículo',
    fr: 'Véhicule',
    ru: 'Автомобиль',
    uk: 'Авто',
    fa: 'وسیله نقلیه',
  );

  String get editProfileInfo => _value(
    en: 'Report identity',
    es: 'Identidad del informe',
    fr: 'Identité du rapport',
    ru: 'Данные отчёта',
    uk: 'Дані звіту',
    fa: 'هویت گزارش',
  );

  String get save => _value(
    en: 'Save',
    es: 'Guardar',
    fr: 'Enregistrer',
    ru: 'Сохранить',
    uk: 'Зберегти',
    fa: 'ذخیره',
  );

  String get profileSaved => _value(
    en: 'Profile saved',
    es: 'Perfil guardado',
    fr: 'Profil enregistré',
    ru: 'Профиль сохранён',
    uk: 'Профіль збережено',
    fa: 'پروفایل ذخیره شد',
  );

  String get about => _value(
    en: 'About',
    es: 'Acerca de',
    fr: 'À propos',
    ru: 'О приложении',
    uk: 'Про додаток',
    fa: 'درباره',
  );

  String get appVersion => _value(
    en: 'Version',
    es: 'Versión',
    fr: 'Version',
    ru: 'Версия',
    uk: 'Версія',
    fa: 'نسخه',
  );

  String get buildNumber => _value(
    en: 'Build number',
    es: 'Número de compilación',
    fr: 'Numéro de build',
    ru: 'Номер сборки',
    uk: 'Номер збірки',
    fa: 'شماره ساخت',
  );

  String get testerBuild => _value(
    en: 'Tester build',
    es: 'Versión de prueba',
    fr: 'Version de test',
    ru: 'Тестовая сборка',
    uk: 'Тестова збірка',
    fa: 'نسخه آزمایشی',
  );

  String get subscription => _value(
    en: 'Subscription',
    es: 'Suscripción',
    fr: 'Abonnement',
    ru: 'Подписка',
    uk: 'Підписка',
    fa: 'اشتراک',
  );

  String get pro =>
      _value(en: 'PRO', es: 'PRO', fr: 'PRO', ru: 'PRO', uk: 'PRO', fa: 'PRO');

  String get goPro => _value(
    en: 'Go Pro',
    es: 'Pasar a Pro',
    fr: 'Passer Pro',
    ru: 'Перейти на Pro',
    uk: 'Перейти на Pro',
    fa: 'ارتقا به Pro',
  );

  String get freePlan => _value(
    en: 'Free plan',
    es: 'Plan gratis',
    fr: 'Formule gratuite',
    ru: 'Бесплатный план',
    uk: 'Безкоштовний план',
    fa: 'طرح رایگان',
  );

  String get proActive => _value(
    en: 'Pro active',
    es: 'Pro activo',
    fr: 'Pro actif',
    ru: 'Pro активен',
    uk: 'Pro активний',
    fa: 'Pro فعال است',
  );

  String get unlockProTitle => _value(
    en: 'Unlock MarV Route Pro',
    es: 'Desbloquea MarV Route Pro',
    fr: 'Débloquer MarV Route Pro',
    ru: 'Откройте MarV Route Pro',
    uk: 'Розблокуйте MarV Route Pro',
    fa: 'MarV Route Pro را فعال کنید',
  );

  String get unlockProBody => _value(
    en: 'Prepare cleaner mileage reports, protect your data, and track driving costs with Pro tools.',
    es: 'Prepara informes de millaje más limpios, protege tus datos y controla costos con herramientas Pro.',
    fr: 'Préparez de meilleurs rapports, protégez vos données et suivez vos coûts avec les outils Pro.',
    ru: 'Готовьте более чистые отчёты, защищайте данные и отслеживайте расходы с Pro-инструментами.',
    uk: 'Готуйте чистіші звіти, захищайте дані та відстежуйте витрати з Pro-інструментами.',
    fa: 'با ابزارهای Pro گزارش‌های بهتر بسازید، داده‌ها را محافظت کنید و هزینه‌ها را پیگیری کنید.',
  );

  String get proReportExport => _value(
    en: 'PDF and CSV report export',
    es: 'Exportación de informes en PDF y CSV',
    fr: 'Export des rapports en PDF et CSV',
    ru: 'Экспорт отчётов в PDF и CSV',
    uk: 'Експорт звітів у PDF і CSV',
    fa: 'خروجی گزارش‌ها به PDF و CSV',
  );

  String get proCloudBackup => _value(
    en: 'Cloud backup',
    es: 'Copia en la nube',
    fr: 'Sauvegarde cloud',
    ru: 'Облачная резервная копия',
    uk: 'Хмарна резервна копія',
    fa: 'پشتیبان ابری',
  );

  String get proFuelSummaries => _value(
    en: 'Fuel summaries in reports',
    es: 'Resumen de combustible en informes',
    fr: 'Résumé carburant dans les rapports',
    ru: 'Сводки топлива в отчётах',
    uk: 'Підсумки пального у звітах',
    fa: 'خلاصه سوخت در گزارش‌ها',
  );

  String get proMonthlyCloseChecklist => _value(
    en: 'Monthly close checklist',
    es: 'Lista de cierre mensual',
    fr: 'Liste de clôture mensuelle',
    ru: 'Чек-лист закрытия месяца',
    uk: 'Чекліст закриття місяця',
    fa: 'فهرست بستن ماهانه',
  );

  String get proAutoDetection => _value(
    en: 'Auto trip detection',
    es: 'Detección automática de viajes',
    fr: 'Détection automatique des trajets',
    ru: 'Авто-обнаружение поездок',
    uk: 'Авто-виявлення поїздок',
    fa: 'شناسایی خودکار سفر',
  );

  String get proMaintenanceReminders => _value(
    en: 'Maintenance reminders',
    es: 'Recordatorios de mantenimiento',
    fr: 'Rappels d’entretien',
    ru: 'Напоминания об обслуживании',
    uk: 'Нагадування про обслуговування',
    fa: 'یادآوری‌های نگهداری',
  );

  // ─── Subscription ─────────────────────────────────────────────────────────

  String get whatProIncludes => _value(
    en: 'What Pro includes',
    es: 'Qué incluye Pro',
    fr: 'Ce que Pro inclut',
    ru: 'Что входит в Pro',
    uk: 'Що входить у Pro',
    fa: 'Pro شامل چیست',
  );

  String get planAnnual => _value(
    en: 'Annual',
    es: 'Anual',
    fr: 'Annuel',
    ru: 'Годовая',
    uk: 'Річна',
    fa: 'سالانه',
  );

  String get planMonthly => _value(
    en: 'Monthly',
    es: 'Mensual',
    fr: 'Mensuel',
    ru: 'Месячная',
    uk: 'Місячна',
    fa: 'ماهانه',
  );

  String get proPlanAnnual => _value(
    en: 'Annual plan',
    es: 'Plan anual',
    fr: 'Offre annuelle',
    ru: 'Годовой план',
    uk: 'Річний план',
    fa: 'طرح سالانه',
  );

  String get proPlanMonthly => _value(
    en: 'Monthly plan',
    es: 'Plan mensual',
    fr: 'Offre mensuelle',
    ru: 'Месячный план',
    uk: 'Місячний план',
    fa: 'طرح ماهانه',
  );

  String pricePerYear(String price) => _value(
    en: '$price / year',
    es: '$price / año',
    fr: '$price / an',
    ru: '$price / год',
    uk: '$price / рік',
    fa: '$price / سال',
  );

  String pricePerMonth(String price) => _value(
    en: '$price / month',
    es: '$price / mes',
    fr: '$price / mois',
    ru: '$price / месяц',
    uk: '$price / місяць',
    fa: '$price / ماه',
  );

  String planMonthlyEquivalent(String price) => _value(
    en: '$price per month',
    es: '$price al mes',
    fr: '$price par mois',
    ru: '$price в месяц',
    uk: '$price на місяць',
    fa: '$price در ماه',
  );

  String planSavings(int percent) => _value(
    en: 'Save $percent%',
    es: 'Ahorra $percent %',
    fr: 'Économisez $percent %',
    ru: 'Экономия $percent%',
    uk: 'Економія $percent%',
    fa: '$percent% صرفه‌جویی',
  );

  /// A length of time such as "7 days" or "1 month", for a free trial.
  String trialDays(int count) => _value(
    en: count == 1 ? '1 day' : '$count days',
    es: count == 1 ? '1 día' : '$count días',
    fr: count == 1 ? '1 jour' : '$count jours',
    ru: '$count ${_slavicPlural(count, 'день', 'дня', 'дней')}',
    uk: '$count ${_slavicPlural(count, 'день', 'дні', 'днів')}',
    fa: '$count روز',
  );

  String trialWeeks(int count) => _value(
    en: count == 1 ? '1 week' : '$count weeks',
    es: count == 1 ? '1 semana' : '$count semanas',
    fr: count == 1 ? '1 semaine' : '$count semaines',
    ru: '$count ${_slavicPlural(count, 'неделя', 'недели', 'недель')}',
    uk: '$count ${_slavicPlural(count, 'тиждень', 'тижні', 'тижнів')}',
    fa: '$count هفته',
  );

  String trialMonths(int count) => _value(
    en: count == 1 ? '1 month' : '$count months',
    es: count == 1 ? '1 mes' : '$count meses',
    fr: '$count mois',
    ru: '$count ${_slavicPlural(count, 'месяц', 'месяца', 'месяцев')}',
    uk: '$count ${_slavicPlural(count, 'місяць', 'місяці', 'місяців')}',
    fa: '$count ماه',
  );

  String trialYears(int count) => _value(
    en: count == 1 ? '1 year' : '$count years',
    es: count == 1 ? '1 año' : '$count años',
    fr: count == 1 ? '1 an' : '$count ans',
    ru: '$count ${_slavicPlural(count, 'год', 'года', 'лет')}',
    uk: '$count ${_slavicPlural(count, 'рік', 'роки', 'років')}',
    fa: '$count سال',
  );

  String freeTrialLabel(String length) => _value(
    en: 'Free trial: $length',
    es: 'Prueba gratuita: $length',
    fr: 'Essai gratuit : $length',
    ru: 'Бесплатный период: $length',
    uk: 'Безкоштовний період: $length',
    fa: 'دوره رایگان: $length',
  );

  String get startFreeTrial => _value(
    en: 'Start free trial',
    es: 'Empezar prueba gratuita',
    fr: "Commencer l'essai gratuit",
    ru: 'Начать бесплатный период',
    uk: 'Почати безкоштовний період',
    fa: 'شروع دوره رایگان',
  );

  String get subscribeNow => _value(
    en: 'Subscribe',
    es: 'Suscribirme',
    fr: "S'abonner",
    ru: 'Подписаться',
    uk: 'Підписатися',
    fa: 'خرید اشتراک',
  );

  String subscriptionRenewsYearly(String price) => _value(
    en: 'The subscription costs $price per year and renews automatically until you cancel.',
    es: 'La suscripción cuesta $price al año y se renueva automáticamente hasta que la canceles.',
    fr: "L'abonnement coûte $price par an et se renouvelle automatiquement jusqu'à ce que vous l'annuliez.",
    ru: 'Подписка стоит $price в год и продлевается автоматически, пока вы её не отмените.',
    uk: 'Підписка коштує $price на рік і поновлюється автоматично, доки ви її не скасуєте.',
    fa: 'اشتراک سالانه $price است و تا زمانی که لغو نکنید خودکار تمدید می‌شود.',
  );

  String subscriptionRenewsMonthly(String price) => _value(
    en: 'The subscription costs $price per month and renews automatically until you cancel.',
    es: 'La suscripción cuesta $price al mes y se renueva automáticamente hasta que la canceles.',
    fr: "L'abonnement coûte $price par mois et se renouvelle automatiquement jusqu'à ce que vous l'annuliez.",
    ru: 'Подписка стоит $price в месяц и продлевается автоматически, пока вы её не отмените.',
    uk: 'Підписка коштує $price на місяць і поновлюється автоматично, доки ви її не скасуєте.',
    fa: 'اشتراک ماهانه $price است و تا زمانی که لغو نکنید خودکار تمدید می‌شود.',
  );

  /// For a plan with a free trial: what is free and what is charged after
  /// it. [length] is a length of time such as [trialDays] gives.
  String trialThenYearly(String length, String price) => _value(
    en: '$length free, then $price per year, charged automatically unless you cancel before the trial ends.',
    es: '$length gratis y después $price al año, con cobro automático si no cancelas antes de que termine la prueba.',
    fr: "$length d'essai gratuit, puis $price par an, facturés automatiquement sauf si vous annulez avant la fin de l'essai.",
    ru: '$length бесплатно, затем $price в год: оплата списывается автоматически, если не отменить до конца бесплатного периода.',
    uk: '$length безкоштовно, потім $price на рік: оплата списується автоматично, якщо не скасувати до кінця безкоштовного періоду.',
    fa: '$length رایگان، سپس $price در سال؛ اگر پیش از پایان دوره رایگان لغو نکنید، هزینه خودکار کسر می‌شود.',
  );

  String trialThenMonthly(String length, String price) => _value(
    en: '$length free, then $price per month, charged automatically unless you cancel before the trial ends.',
    es: '$length gratis y después $price al mes, con cobro automático si no cancelas antes de que termine la prueba.',
    fr: "$length d'essai gratuit, puis $price par mois, facturés automatiquement sauf si vous annulez avant la fin de l'essai.",
    ru: '$length бесплатно, затем $price в месяц: оплата списывается автоматически, если не отменить до конца бесплатного периода.',
    uk: '$length безкоштовно, потім $price на місяць: оплата списується автоматично, якщо не скасувати до кінця безкоштовного періоду.',
    fa: '$length رایگان، سپس $price در ماه؛ اگر پیش از پایان دوره رایگان لغو نکنید، هزینه خودکار کسر می‌شود.',
  );

  /// Follows [trialThenYearly], which has already named the price.
  String get subscriptionRenewsEveryYear => _value(
    en: 'The subscription renews automatically every year until you cancel.',
    es: 'La suscripción se renueva automáticamente cada año hasta que la canceles.',
    fr: "L'abonnement se renouvelle automatiquement chaque année jusqu'à ce que vous l'annuliez.",
    ru: 'Подписка продлевается автоматически каждый год, пока вы её не отмените.',
    uk: 'Підписка поновлюється автоматично щороку, доки ви її не скасуєте.',
    fa: 'اشتراک تا زمانی که لغو نکنید هر سال خودکار تمدید می‌شود.',
  );

  String get subscriptionRenewsEveryMonth => _value(
    en: 'The subscription renews automatically every month until you cancel.',
    es: 'La suscripción se renueva automáticamente cada mes hasta que la canceles.',
    fr: "L'abonnement se renouvelle automatiquement chaque mois jusqu'à ce que vous l'annuliez.",
    ru: 'Подписка продлевается автоматически каждый месяц, пока вы её не отмените.',
    uk: 'Підписка поновлюється автоматично щомісяця, доки ви її не скасуєте.',
    fa: 'اشتراک تا زمانی که لغو نکنید هر ماه خودکار تمدید می‌شود.',
  );

  String cancelAnytimeIn(String store) => _value(
    en: 'Cancel any time in your $store subscriptions, at least 24 hours before the current period ends.',
    es: 'Puedes cancelar cuando quieras en las suscripciones de $store, al menos 24 horas antes de que termine el periodo actual.',
    fr: 'Vous pouvez annuler à tout moment dans les abonnements $store, au moins 24 heures avant la fin de la période en cours.',
    ru: 'Отменить можно в любой момент в подписках $store, не позднее чем за 24 часа до конца текущего периода.',
    uk: 'Скасувати можна будь-коли в підписках $store, не пізніше ніж за 24 години до кінця поточного періоду.',
    fa: 'هر زمان می‌توانید در بخش اشتراک‌های $store لغو کنید، دست‌کم 24 ساعت پیش از پایان دوره جاری.',
  );

  String get havePromoCode => _value(
    en: 'I have a promo code',
    es: 'Tengo un código promocional',
    fr: "J'ai un code promo",
    ru: 'У меня есть промокод',
    uk: 'Маю промокод',
    fa: 'کد تبلیغاتی دارم',
  );

  String get promoCodeTitle => _value(
    en: 'Promo code',
    es: 'Código promocional',
    fr: 'Code promo',
    ru: 'Промокод',
    uk: 'Промокод',
    fa: 'کد تبلیغاتی',
  );

  String get promoCodeBody => _value(
    en: 'Enter your code and Google Play will apply it to the subscription. A payment method is still required, and after the free period the subscription becomes paid unless you cancel.',
    es: 'Introduce tu código y Google Play lo aplicará a la suscripción. Se necesita igualmente un método de pago y, tras el periodo gratuito, la suscripción pasa a ser de pago si no la cancelas.',
    fr: "Saisissez votre code et Google Play l'appliquera à l'abonnement. Un moyen de paiement reste nécessaire et, après la période gratuite, l'abonnement devient payant si vous ne l'annulez pas.",
    ru: 'Введите код, и Google Play применит его к подписке. Способ оплаты всё равно нужен, а после бесплатного периода подписка становится платной, если её не отменить.',
    uk: 'Введіть код, і Google Play застосує його до підписки. Спосіб оплати все одно потрібен, а після безкоштовного періоду підписка стає платною, якщо її не скасувати.',
    fa: 'کد خود را وارد کنید تا Google Play آن را روی اشتراک اعمال کند. روش پرداخت همچنان لازم است و پس از دوره رایگان، اگر لغو نکنید اشتراک پولی می‌شود.',
  );

  String get promoCodeFieldLabel => _value(
    en: 'Code',
    es: 'Código',
    fr: 'Code',
    ru: 'Код',
    uk: 'Код',
    fa: 'کد',
  );

  String get redeemInGooglePlay => _value(
    en: 'Redeem in Google Play',
    es: 'Canjear en Google Play',
    fr: 'Utiliser dans Google Play',
    ru: 'Активировать в Google Play',
    uk: 'Активувати в Google Play',
    fa: 'استفاده در Google Play',
  );

  String get promoCodeAlternative => _value(
    en: 'If the code is not accepted there, choose a plan, tap the subscribe button, then open the payment method on the Google Play screen and tap Redeem code.',
    es: 'Si allí no se acepta el código, elige un plan, toca el botón de suscripción y, en la pantalla de Google Play, abre el método de pago y toca «Canjear código».',
    fr: "Si le code n'y est pas accepté, choisissez une offre, touchez le bouton d'abonnement puis, sur l'écran Google Play, ouvrez le moyen de paiement et touchez « Utiliser un code ».",
    ru: 'Если код там не принимается, выберите тариф, нажмите кнопку подписки, а на экране Google Play откройте способ оплаты и нажмите «Активировать код».',
    uk: 'Якщо код там не приймається, оберіть тариф, натисніть кнопку підписки, а на екрані Google Play відкрийте спосіб оплати й натисніть «Активувати код».',
    fa: 'اگر کد در آنجا پذیرفته نشد، یک طرح را انتخاب کنید، روی دکمه اشتراک بزنید و در صفحه Google Play روش پرداخت را باز کرده و «استفاده از کد» را انتخاب کنید.',
  );

  String get promoCodeAfterRedeem => _value(
    en: 'After redeeming the code, come back to the app. If Pro is not on, tap Restore purchase.',
    es: 'Después de canjear el código, vuelve a la aplicación. Si Pro no está activo, toca Restaurar compra.',
    fr: "Après avoir utilisé le code, revenez dans l'application. Si Pro n'est pas activé, touchez Restaurer l'achat.",
    ru: 'После активации кода вернитесь в приложение. Если Pro не включился, нажмите «Восстановить покупку».',
    uk: 'Після активації коду поверніться в додаток. Якщо Pro не ввімкнувся, натисніть «Відновити покупку».',
    fa: 'پس از استفاده از کد، به برنامه برگردید. اگر Pro فعال نشد، روی «بازیابی خرید» بزنید.',
  );

  String get restorePurchase => _value(
    en: 'Restore purchase',
    es: 'Restaurar compra',
    fr: "Restaurer l'achat",
    ru: 'Восстановить покупку',
    uk: 'Відновити покупку',
    fa: 'بازیابی خرید',
  );

  String get plansLoadFailed => _value(
    en: 'Could not load the subscription plans.',
    es: 'No se pudieron cargar los planes de suscripción.',
    fr: "Impossible de charger les offres d'abonnement.",
    ru: 'Не удалось загрузить тарифы подписки.',
    uk: 'Не вдалося завантажити тарифи підписки.',
    fa: 'بارگیری طرح‌های اشتراک ممکن نشد.',
  );

  String get plansUnavailable => _value(
    en: 'Subscriptions are not available right now. Try again later.',
    es: 'Las suscripciones no están disponibles ahora. Inténtalo más tarde.',
    fr: 'Les abonnements ne sont pas disponibles pour le moment. Réessayez plus tard.',
    ru: 'Подписка сейчас недоступна. Попробуйте позже.',
    uk: 'Підписка зараз недоступна. Спробуйте пізніше.',
    fa: 'اشتراک اکنون در دسترس نیست. بعداً دوباره تلاش کنید.',
  );

  String get proActivated => _value(
    en: 'Pro is on. Thank you!',
    es: 'Pro está activo. ¡Gracias!',
    fr: 'Pro est activé. Merci !',
    ru: 'Pro включён. Спасибо!',
    uk: 'Pro увімкнено. Дякуємо!',
    fa: 'Pro فعال شد. سپاسگزاریم!',
  );

  String get purchasePending => _value(
    en: 'The purchase is waiting for approval or payment. Pro turns on by itself once it goes through.',
    es: 'La compra está pendiente de aprobación o de pago. Pro se activará solo cuando se complete.',
    fr: "L'achat attend une approbation ou un paiement. Pro s'activera tout seul une fois l'achat finalisé.",
    ru: 'Покупка ожидает подтверждения или оплаты. Pro включится сам, когда она пройдёт.',
    uk: 'Покупка очікує підтвердження або оплати. Pro увімкнеться сам, щойно вона пройде.',
    fa: 'خرید در انتظار تأیید یا پرداخت است. پس از تکمیل، Pro خودکار فعال می‌شود.',
  );

  /// The store may have the payment: this must never invite a second try.
  String get purchaseUnconfirmed => _value(
    en: 'The payment may have been received. Pro will turn on shortly. If it does not, tap Restore purchase.',
    es: 'Es posible que el pago se haya recibido. Pro se activará en breve. Si no se activa, toca Restaurar compra.',
    fr: "Le paiement a peut-être été reçu. Pro s'activera sous peu. Sinon, touchez Restaurer l'achat.",
    ru: 'Возможно, оплата получена. Pro скоро включится. Если этого не произойдёт, нажмите «Восстановить покупку».',
    uk: 'Можливо, оплату отримано. Pro скоро увімкнеться. Якщо цього не станеться, натисніть «Відновити покупку».',
    fa: 'ممکن است پرداخت دریافت شده باشد. Pro به‌زودی فعال می‌شود. اگر نشد، روی «بازیابی خرید» بزنید.',
  );

  /// For a restore the store could not check. Nothing was just paid, so
  /// it promises nothing and only asks to try again.
  String get restoreUnconfirmed => _value(
    en: 'Your purchases could not be checked right now. Tap Restore purchase again later.',
    es: 'No se pudieron comprobar tus compras en este momento. Toca Restaurar compra de nuevo más tarde.',
    fr: "Vos achats n'ont pas pu être vérifiés pour le moment. Touchez de nouveau Restaurer l'achat plus tard.",
    ru: 'Сейчас не удалось проверить ваши покупки. Нажмите «Восстановить покупку» ещё раз позже.',
    uk: 'Зараз не вдалося перевірити ваші покупки. Натисніть «Відновити покупку» ще раз пізніше.',
    fa: 'اکنون بررسی خریدهای شما ممکن نشد. بعداً دوباره روی «بازیابی خرید» بزنید.',
  );

  String get purchaseNotAllowed => _value(
    en: 'Purchases are not allowed on this device or account.',
    es: 'Las compras no están permitidas en este dispositivo o cuenta.',
    fr: 'Les achats ne sont pas autorisés sur cet appareil ou ce compte.',
    ru: 'Покупки запрещены на этом устройстве или в этом аккаунте.',
    uk: 'Покупки заборонені на цьому пристрої або в цьому акаунті.',
    fa: 'خرید در این دستگاه یا حساب مجاز نیست.',
  );

  String get purchaseFailed => _value(
    en: 'The purchase did not go through. Try again.',
    es: 'La compra no se completó. Inténtalo de nuevo.',
    fr: "L'achat n'a pas abouti. Réessayez.",
    ru: 'Покупка не прошла. Попробуйте ещё раз.',
    uk: 'Покупка не пройшла. Спробуйте ще раз.',
    fa: 'خرید انجام نشد. دوباره تلاش کنید.',
  );

  String get purchaseAlreadyOwned => _value(
    en: 'This store account already has the subscription. Tap Restore purchase.',
    es: 'Esta cuenta de la tienda ya tiene la suscripción. Toca Restaurar compra.',
    fr: "Ce compte possède déjà l'abonnement. Touchez Restaurer l'achat.",
    ru: 'В этом аккаунте магазина подписка уже есть. Нажмите «Восстановить покупку».',
    uk: 'У цьому акаунті магазину підписка вже є. Натисніть «Відновити покупку».',
    fa: 'این حساب فروشگاه از قبل اشتراک دارد. روی «بازیابی خرید» بزنید.',
  );

  String get proBoughtBeforeSignIn => _value(
    en: 'Pro bought before you signed in is still with your store account. Tap Restore purchase to bring it to this account.',
    es: 'El Pro comprado antes de iniciar sesión sigue en tu cuenta de la tienda. Toca Restaurar compra para traerlo a esta cuenta.',
    fr: "Le Pro acheté avant la connexion est resté sur votre compte de la boutique. Touchez Restaurer l'achat pour l'associer à ce compte.",
    ru: 'Pro, купленный до входа, остался в аккаунте магазина. Нажмите «Восстановить покупку», чтобы перенести его в этот аккаунт.',
    uk: 'Pro, куплений до входу, лишився в акаунті магазину. Натисніть «Відновити покупку», щоб перенести його в цей акаунт.',
    fa: 'Pro که پیش از ورود خریده‌اید هنوز در حساب فروشگاه شماست. برای آوردن آن به این حساب روی «بازیابی خرید» بزنید.',
  );

  String get purchaseRestored => _value(
    en: 'Purchase restored. Pro is on.',
    es: 'Compra restaurada. Pro está activo.',
    fr: 'Achat restauré. Pro est activé.',
    ru: 'Покупка восстановлена. Pro включён.',
    uk: 'Покупку відновлено. Pro увімкнено.',
    fa: 'خرید بازیابی شد. Pro فعال است.',
  );

  String get nothingToRestore => _value(
    en: 'No active subscription was found for this store account.',
    es: 'No se encontró ninguna suscripción activa en esta cuenta de la tienda.',
    fr: "Aucun abonnement actif n'a été trouvé pour ce compte.",
    ru: 'Для этого аккаунта магазина активная подписка не найдена.',
    uk: 'Для цього акаунта магазину активну підписку не знайдено.',
    fa: 'اشتراک فعالی برای این حساب فروشگاه پیدا نشد.',
  );

  String proRenewsOn(String date) => _value(
    en: 'Renews on $date',
    es: 'Se renueva el $date',
    fr: 'Renouvellement le $date',
    ru: 'Продлится $date',
    uk: 'Поновиться $date',
    fa: 'تمدید در $date',
  );

  String proEndsOn(String date) => _value(
    en: 'Cancelled. Pro stays on until $date',
    es: 'Cancelada. Pro sigue activo hasta el $date',
    fr: "Annulé. Pro reste actif jusqu'au $date",
    ru: 'Отменена. Pro действует до $date',
    uk: 'Скасовано. Pro діє до $date',
    fa: 'لغو شده. Pro تا $date فعال می‌ماند',
  );

  String proTrialUntil(String date) => _value(
    en: 'Free trial until $date',
    es: 'Prueba gratuita hasta el $date',
    fr: "Essai gratuit jusqu'au $date",
    ru: 'Бесплатный период до $date',
    uk: 'Безкоштовний період до $date',
    fa: 'دوره رایگان تا $date',
  );

  String get proBillingIssue => _value(
    en: 'The store could not take your payment. Update your payment method there to keep Pro.',
    es: 'La tienda no pudo cobrar el pago. Actualiza allí tu método de pago para conservar Pro.',
    fr: "La boutique n'a pas pu prélever le paiement. Mettez-y à jour votre moyen de paiement pour conserver Pro.",
    ru: 'Магазин не смог списать оплату. Обновите там способ оплаты, чтобы сохранить Pro.',
    uk: 'Магазин не зміг списати оплату. Оновіть там спосіб оплати, щоб зберегти Pro.',
    fa: 'فروشگاه نتوانست پرداخت را دریافت کند. برای حفظ Pro، روش پرداخت را در آنجا به‌روز کنید.',
  );

  String get manageSubscription => _value(
    en: 'Manage subscription',
    es: 'Gestionar suscripción',
    fr: "Gérer l'abonnement",
    ru: 'Управлять подпиской',
    uk: 'Керувати підпискою',
    fa: 'مدیریت اشتراک',
  );

  String boughtInStore(String store) => _value(
    en: 'Bought in $store. Manage or cancel it there.',
    es: 'Comprada en $store. Gestiónala o cancélala allí.',
    fr: 'Acheté sur $store. Gérez-le ou annulez-le là-bas.',
    ru: 'Куплено в $store. Управлять и отменять нужно там.',
    uk: 'Куплено в $store. Керувати й скасовувати треба там.',
    fa: 'از $store خریداری شده است. مدیریت یا لغو آن در همان‌جا انجام می‌شود.',
  );

  String get proFreeNowTitle => _value(
    en: 'Pro is free for now',
    es: 'Pro es gratis por ahora',
    fr: 'Pro est gratuit pour le moment',
    ru: 'Pro сейчас бесплатный',
    uk: 'Pro зараз безкоштовний',
    fa: 'Pro فعلاً رایگان است',
  );

  String get proFreeNowBody => _value(
    en: 'Every Pro feature is open to everyone while payments are not available. A paid subscription will arrive in a later update.',
    es: 'Todas las funciones Pro están abiertas para todos mientras los pagos no estén disponibles. La suscripción de pago llegará en una actualización posterior.',
    fr: "Toutes les fonctions Pro sont ouvertes à tous tant que le paiement n'est pas disponible. L'abonnement payant arrivera dans une prochaine mise à jour.",
    ru: 'Все Pro-функции открыты для всех, пока оплата недоступна. Платная подписка появится в одном из следующих обновлений.',
    uk: "Усі Pro-функції відкриті для всіх, поки оплата недоступна. Платна підписка з'явиться в одному з наступних оновлень.",
    fa: 'تا زمانی که پرداخت در دسترس نیست، همه امکانات Pro برای همه باز است. اشتراک پولی در یکی از به‌روزرسانی‌های بعدی می‌آید.',
  );

  String get proFreeNowSummary => _value(
    en: 'All Pro features are free for now',
    es: 'Todas las funciones Pro son gratis por ahora',
    fr: 'Toutes les fonctions Pro sont gratuites pour le moment',
    ru: 'Все Pro-функции сейчас бесплатны',
    uk: 'Усі Pro-функції зараз безкоштовні',
    fa: 'همه امکانات Pro فعلاً رایگان است',
  );

  String get help => _value(
    en: 'Help',
    es: 'Ayuda',
    fr: 'Aide',
    ru: 'Помощь',
    uk: 'Допомога',
    fa: 'راهنما',
  );

  String get howItWorks => _value(
    en: 'Help / How it works',
    es: 'Ayuda / Cómo funciona',
    fr: 'Aide / Fonctionnement',
    ru: 'Помощь / Как это работает',
    uk: 'Допомога / Як це працює',
    fa: 'راهنما / چگونه کار می‌کند',
  );

  String get helpTrackTripsTitle => _value(
    en: 'Track trips',
    es: 'Registrar viajes',
    fr: 'Suivre les trajets',
    ru: 'Отслеживание поездок',
    uk: 'Відстеження поїздок',
    fa: 'ثبت سفرها',
  );

  String get helpTrackTripsBody => _value(
    en: 'Add trips manually or use auto detection to record mileage.',
    es: 'Añade viajes manualmente o usa la detección automática para registrar millaje.',
    fr: 'Ajoutez des trajets manuellement ou utilisez la détection automatique pour enregistrer le kilométrage.',
    ru: 'Добавляйте поездки вручную или используйте авто-обнаружение для записи пробега.',
    uk: 'Додавайте поїздки вручну або використовуйте авто-виявлення для запису пробігу.',
    fa: 'سفرها را دستی اضافه کنید یا از شناسایی خودکار برای ثبت مسافت استفاده کنید.',
  );

  String get helpAutoDetectionTitle => _value(
    en: 'Auto detection',
    es: 'Detección automática',
    fr: 'Détection automatique',
    ru: 'Авто-обнаружение',
    uk: 'Авто-виявлення',
    fa: 'شناسایی خودکار',
  );

  String get helpAutoDetectionBody => _value(
    en: 'Auto detection watches for movement and saves detected trips for review.',
    es: 'La detección automática observa el movimiento y guarda los viajes detectados para revisión.',
    fr: 'La détection automatique surveille les mouvements et enregistre les trajets détectés pour vérification.',
    ru: 'Авто-обнаружение отслеживает движение и сохраняет найденные поездки для проверки.',
    uk: 'Авто-виявлення стежить за рухом і зберігає виявлені поїздки для перевірки.',
    fa: 'شناسایی خودکار حرکت را دنبال می‌کند و سفرهای شناسایی‌شده را برای بررسی ذخیره می‌کند.',
  );

  String get helpReviewTripsTitle => _value(
    en: 'Review detected trips',
    es: 'Revisar viajes detectados',
    fr: 'Vérifier les trajets détectés',
    ru: 'Проверка найденных поездок',
    uk: 'Перевірка виявлених поїздок',
    fa: 'بررسی سفرهای شناسایی‌شده',
  );

  String get helpReviewTripsBody => _value(
    en: 'Detected trips are marked Needs review. Confirm category, platform, purpose, and expenses before exporting reports.',
    es: 'Los viajes detectados se marcan como Necesitan revisión. Confirma categoría, plataforma, propósito y gastos antes de exportar informes.',
    fr: 'Les trajets détectés sont marqués À vérifier. Confirmez la catégorie, la plateforme, l’objectif et les dépenses avant d’exporter.',
    ru: 'Обнаруженные поездки помечаются как Требуют проверки. Подтвердите категорию, платформу, цель и расходы перед экспортом.',
    uk: 'Виявлені поїздки позначаються як Потребують перевірки. Підтвердьте категорію, платформу, мету та витрати перед експортом.',
    fa: 'سفرهای شناسایی‌شده با نیاز به بررسی علامت می‌خورند. پیش از صدور گزارش، دسته، پلتفرم، هدف و هزینه‌ها را تأیید کنید.',
  );

  String get helpExpensesFuelTitle => _value(
    en: 'Add expenses and fuel',
    es: 'Añadir gastos y combustible',
    fr: 'Ajouter dépenses et carburant',
    ru: 'Добавление расходов и топлива',
    uk: 'Додавання витрат і пального',
    fa: 'افزودن هزینه‌ها و سوخت',
  );

  String get helpExpensesFuelBody => _value(
    en: 'Record parking, tolls, and fuel purchases to understand your driving costs.',
    es: 'Registra parking, peajes y compras de combustible para entender tus costos de conducción.',
    fr: 'Enregistrez le stationnement, les péages et les achats de carburant pour comprendre vos coûts.',
    ru: 'Записывайте парковку, платные дороги и покупки топлива, чтобы понимать расходы на вождение.',
    uk: 'Записуйте паркування, платні дороги та покупки пального, щоб розуміти витрати на поїздки.',
    fa: 'پارکینگ، عوارض و خرید سوخت را ثبت کنید تا هزینه‌های رانندگی خود را بهتر بفهمید.',
  );

  String get helpExportReportsTitle => _value(
    en: 'Export reports',
    es: 'Exportar informes',
    fr: 'Exporter les rapports',
    ru: 'Экспорт отчётов',
    uk: 'Експорт звітів',
    fa: 'صدور گزارش‌ها',
  );

  String get helpExportReportsBody => _value(
    en: 'Export Simple PDF, Detailed PDF, or CSV for your records or accountant.',
    es: 'Exporta PDF simple, PDF detallado o CSV para tus registros o contador.',
    fr: 'Exportez un PDF simple, un PDF détaillé ou un CSV pour vos dossiers ou votre comptable.',
    ru: 'Экспортируйте Simple PDF, Detailed PDF или CSV для себя или бухгалтера.',
    uk: 'Експортуйте Simple PDF, Detailed PDF або CSV для себе чи бухгалтера.',
    fa: 'برای سوابق خود یا حسابدار، PDF ساده، PDF کامل یا CSV صادر کنید.',
  );

  String get helpBackupAccountTitle => _value(
    en: 'Backup and account',
    es: 'Copia y cuenta',
    fr: 'Sauvegarde et compte',
    ru: 'Резервная копия и аккаунт',
    uk: 'Резервна копія та акаунт',
    fa: 'پشتیبان و حساب',
  );

  String get helpBackupAccountBody => _value(
    en: 'Use local backup or sign in to save a cloud backup to your account.',
    es: 'Usa copia local o inicia sesión para guardar una copia en la nube en tu cuenta.',
    fr: 'Utilisez une sauvegarde locale ou connectez-vous pour enregistrer une sauvegarde cloud.',
    ru: 'Используйте локальную копию или войдите, чтобы сохранить облачную копию в аккаунте.',
    uk: 'Використовуйте локальну копію або увійдіть, щоб зберегти cloud backup в акаунті.',
    fa: 'از پشتیبان محلی استفاده کنید یا وارد شوید تا پشتیبان ابری در حساب شما ذخیره شود.',
  );

  String get helpVehicleMaintenanceTitle => _value(
    en: 'Vehicle maintenance',
    es: 'Mantenimiento del vehículo',
    fr: 'Entretien du véhicule',
    ru: 'Обслуживание автомобиля',
    uk: 'Технічне обслуговування авто',
    fa: 'نگهداری خودرو',
  );

  String get helpVehicleMaintenanceBody => _value(
    en: 'Track odometer and oil change reminders.',
    es: 'Controla el odómetro y recordatorios de cambio de aceite.',
    fr: 'Suivez le compteur et les rappels de vidange.',
    ru: 'Отслеживайте одометр и напоминания о замене масла.',
    uk: 'Відстежуйте одометр і нагадування про заміну масла.',
    fa: 'کیلومترشمار و یادآوری تعویض روغن را پیگیری کنید.',
  );

  String get units => _value(
    en: 'Units',
    es: 'Unidades',
    fr: 'Unités',
    ru: 'Единицы',
    uk: 'Одиниці',
    fa: 'واحدها',
  );

  String get kilometers => _value(
    en: 'Kilometers',
    es: 'Kilómetros',
    fr: 'Kilomètres',
    ru: 'Километры',
    uk: 'Кілометри',
    fa: 'کیلومتر',
  );

  String get miles => _value(
    en: 'Miles',
    es: 'Millas',
    fr: 'Miles',
    ru: 'Мили',
    uk: 'Милі',
    fa: 'مایل',
  );

  String get languageLabel => _value(
    en: 'Language',
    es: 'Idioma',
    fr: 'Langue',
    ru: 'Язык',
    uk: 'Мова',
    fa: 'زبان',
  );

  String get appearance => _value(
    en: 'Appearance',
    es: 'Apariencia',
    fr: 'Apparence',
    ru: 'Внешний вид',
    uk: 'Зовнішній вигляд',
    fa: 'ظاهر',
  );

  String get systemTheme => _value(
    en: 'System',
    es: 'Sistema',
    fr: 'Système',
    ru: 'Системная',
    uk: 'Системна',
    fa: 'سیستم',
  );

  String get lightTheme => _value(
    en: 'Light',
    es: 'Claro',
    fr: 'Clair',
    ru: 'Светлая',
    uk: 'Світла',
    fa: 'روشن',
  );

  String get darkTheme => _value(
    en: 'Dark',
    es: 'Oscuro',
    fr: 'Sombre',
    ru: 'Тёмная',
    uk: 'Темна',
    fa: 'تاریک',
  );

  String get accountant => _value(
    en: 'Accountant',
    es: 'Contador',
    fr: 'Comptable',
    ru: 'Бухгалтер',
    uk: 'Бухгалтер',
    fa: 'حسابدار',
  );

  String get accountantName => _value(
    en: 'Accountant name',
    es: 'Nombre del contador',
    fr: 'Nom du comptable',
    ru: 'Имя бухгалтера',
    uk: "Ім'я бухгалтера",
    fa: 'نام حسابدار',
  );

  String get accountantPhone => _value(
    en: 'Phone number',
    es: 'Número de teléfono',
    fr: 'Numéro de téléphone',
    ru: 'Номер телефона',
    uk: 'Номер телефону',
    fa: 'شماره تلفن',
  );

  String get accountantAddress => _value(
    en: 'Address',
    es: 'Dirección',
    fr: 'Adresse',
    ru: 'Адрес',
    uk: 'Адреса',
    fa: 'آدرس',
  );

  String get saveAccountantInfo => _value(
    en: 'Save Accountant Info',
    es: 'Guardar info del contador',
    fr: 'Enregistrer info comptable',
    ru: 'Сохранить данные бухгалтера',
    uk: 'Зберегти дані бухгалтера',
    fa: 'ذخیره اطلاعات حسابدار',
  );

  String get insurance => _value(
    en: 'Insurance',
    es: 'Seguro',
    fr: 'Assurance',
    ru: 'Страховка',
    uk: 'Страхування',
    fa: 'بیمه',
  );

  String get insuranceCompanyName => _value(
    en: 'Insurance company',
    es: 'Compañía de seguros',
    fr: 'Compagnie d\'assurance',
    ru: 'Страховая компания',
    uk: 'Страхова компанія',
    fa: 'شرکت بیمه',
  );

  String get insurancePolicyNumber => _value(
    en: 'Policy number',
    es: 'Número de póliza',
    fr: 'Numéro de police',
    ru: 'Номер полиса',
    uk: 'Номер поліса',
    fa: 'شماره بیمه‌نامه',
  );

  String get insuranceCompanyContact => _value(
    en: 'Company contacts',
    es: 'Contactos de la compañía',
    fr: 'Contacts de la compagnie',
    ru: 'Контакты компании',
    uk: 'Контакти компанії',
    fa: 'اطلاعات تماس شرکت',
  );

  String get vehicleSection => _value(
    en: 'Vehicle',
    es: 'Vehículo',
    fr: 'Véhicule',
    ru: 'Автомобиль',
    uk: 'Автомобіль',
    fa: 'خودرو',
  );

  String get vehicleDetails => _value(
    en: 'Vehicle details',
    es: 'Datos del vehículo',
    fr: 'Détails du véhicule',
    ru: 'Данные автомобиля',
    uk: 'Дані автомобіля',
    fa: 'مشخصات خودرو',
  );

  String get vehicleMake => _value(
    en: 'Make',
    es: 'Marca',
    fr: 'Marque',
    ru: 'Марка',
    uk: 'Марка',
    fa: 'سازنده',
  );

  String get vehicleModel => _value(
    en: 'Model',
    es: 'Modelo',
    fr: 'Modèle',
    ru: 'Модель',
    uk: 'Модель',
    fa: 'مدل',
  );

  String get vehicleYear => _value(
    en: 'Year',
    es: 'Año',
    fr: 'Année',
    ru: 'Год выпуска',
    uk: 'Рік випуску',
    fa: 'سال ساخت',
  );

  String get licensePlate => _value(
    en: 'License plate',
    es: 'Placa',
    fr: "Plaque d'immatriculation",
    ru: 'Номерной знак',
    uk: 'Номерний знак',
    fa: 'شماره پلاک',
  );

  String get insurancePolicyName => _value(
    en: 'Policy name',
    es: 'Nombre de la póliza',
    fr: 'Nom de la police',
    ru: 'Название полиса',
    uk: 'Назва поліса',
    fa: 'نام بیمه‌نامه',
  );

  String vehicleYearInvalid(int min, int max) => _value(
    en: 'Enter a year from $min to $max',
    es: 'Introduce un año entre $min y $max',
    fr: 'Saisissez une année entre $min et $max',
    ru: 'Введите год от $min до $max',
    uk: 'Введіть рік від $min до $max',
    fa: 'سالی بین $min و $max وارد کنید',
  );

  String vehicleLegacyName(String name) => _value(
    en: 'Reports now show “$name”. Fill in the fields below to replace it.',
    es: 'Los informes muestran ahora «$name». Rellena los campos de abajo para sustituirlo.',
    fr: 'Les rapports affichent « $name ». Remplissez les champs ci-dessous pour le remplacer.',
    ru: 'Сейчас в отчётах: «$name». Заполните поля ниже, чтобы заменить.',
    uk: 'Зараз у звітах: «$name». Заповніть поля нижче, щоб замінити.',
    fa: 'گزارش‌ها اکنون «$name» را نشان می‌دهند. برای جایگزینی، فیلدهای زیر را پر کنید.',
  );

  String get saveVehicleInfo => _value(
    en: 'Save vehicle info',
    es: 'Guardar datos del vehículo',
    fr: 'Enregistrer le véhicule',
    ru: 'Сохранить данные автомобиля',
    uk: 'Зберегти дані автомобіля',
    fa: 'ذخیره اطلاعات خودرو',
  );

  String get saveInsuranceInfo => _value(
    en: 'Save Insurance Info',
    es: 'Guardar seguro',
    fr: 'Enregistrer assurance',
    ru: 'Сохранить данные страховки',
    uk: 'Зберегти дані страхування',
    fa: 'ذخیره اطلاعات بیمه',
  );

  String get reimbursementRate => _value(
    en: 'Reimbursement rate',
    es: 'Tarifa de reembolso',
    fr: 'Taux de remboursement',
    ru: 'Ставка компенсации',
    uk: 'Ставка компенсації',
    fa: 'نرخ بازپرداخت',
  );

  String get currencyLabel => _value(
    en: 'Currency',
    es: 'Moneda',
    fr: 'Devise',
    ru: 'Валюта',
    uk: 'Валюта',
    fa: 'ارز',
  );

  String get autoClassifyTrips => _value(
    en: 'Auto-classify trips by shift',
    es: 'Clasificar viajes automáticamente',
    fr: 'Classer les trajets automatiquement',
    ru: 'Авто-классификация поездок по смене',
    uk: 'Авто-класифікація поїздок за зміною',
    fa: 'طبقه‌بندی خودکار سفرها بر اساس شیفت',
  );

  // ─── Vehicle Maintenance ──────────────────────────────────────────────────

  String get vehicleMaintenance => _value(
    en: 'Vehicle Maintenance',
    es: 'Mantenimiento del vehículo',
    fr: 'Entretien du véhicule',
    ru: 'Обслуживание автомобиля',
    uk: 'Технічне обслуговування',
    fa: 'نگهداری خودرو',
  );

  String get currentOdometer => _value(
    en: 'Current odometer',
    es: 'Odómetro actual',
    fr: 'Kilométrage actuel',
    ru: 'Текущий одометр',
    uk: 'Поточний одометр',
    fa: 'کیلومتراژ فعلی',
  );

  String get lastOilChangeOdometer => _value(
    en: 'Last oil change odometer',
    es: 'Odómetro del último cambio',
    fr: 'Km du dernier vidange',
    ru: 'Одометр при последней замене',
    uk: 'Одометр останньої заміни',
    fa: 'کیلومتراژ آخرین تعویض روغن',
  );

  String get oilChangeInterval => _value(
    en: 'Oil change interval',
    es: 'Intervalo de cambio de aceite',
    fr: 'Intervalle de vidange',
    ru: 'Интервал замены масла',
    uk: 'Інтервал заміни масла',
    fa: 'فاصله تعویض روغن',
  );

  String get oilChangeReminderThreshold => _value(
    en: 'Reminder before due',
    es: 'Recordatorio antes del vencimiento',
    fr: 'Rappel avant échéance',
    ru: 'Напомнить за',
    uk: 'Нагадати до строку',
    fa: 'یادآوری قبل از موعد',
  );

  String get saveMaintenanceInfo => _value(
    en: 'Save Maintenance Info',
    es: 'Guardar mantenimiento',
    fr: 'Enregistrer l\'entretien',
    ru: 'Сохранить данные обслуживания',
    uk: 'Зберегти дані обслуговування',
    fa: 'ذخیره اطلاعات نگهداری',
  );

  String get oilChange => _value(
    en: 'Oil change',
    es: 'Cambio de aceite',
    fr: 'Vidange',
    ru: 'Замена масла',
    uk: 'Заміна масла',
    fa: 'تعویض روغن',
  );

  String get oilChangeDue => _value(
    en: 'Oil change due',
    es: 'Cambio de aceite vencido',
    fr: 'Vidange à faire',
    ru: 'Замена масла просрочена',
    uk: 'Заміна масла прострочена',
    fa: 'تعویض روغن سررسید شده',
  );

  String get oilChangeDueNow => _value(
    en: 'Your oil change is due now.',
    es: 'Tu cambio de aceite está vencido.',
    fr: 'Votre vidange est à faire.',
    ru: 'Замена масла просрочена.',
    uk: 'Заміна масла прострочена.',
    fa: 'زمان تعویض روغن فرا رسیده است.',
  );

  String get oilChangeSoon => _value(
    en: 'Oil change soon',
    es: 'Cambio de aceite próximo',
    fr: 'Vidange bientôt',
    ru: 'Скоро замена масла',
    uk: 'Незабаром заміна масла',
    fa: 'تعویض روغن نزدیک است',
  );

  String get oilChangeDueIn => _value(
    en: 'Due in',
    es: 'Vence en',
    fr: 'Dans',
    ru: 'Через',
    uk: 'Через',
    fa: 'سررسید در',
  );

  String get lastBrakePadChangeOdometer => _value(
    en: 'Last brake pad change odometer',
    es: 'Odómetro del último cambio de pastillas',
    fr: 'Km du dernier changement de plaquettes',
    ru: 'Одометр при последней замене колодок',
    uk: 'Одометр останньої заміни колодок',
    fa: 'کیلومتر آخرین تعویض لنت ترمز',
  );

  String get brakePadChangeInterval => _value(
    en: 'Brake pad change interval',
    es: 'Intervalo de cambio de pastillas',
    fr: 'Intervalle de changement des plaquettes',
    ru: 'Интервал замены колодок',
    uk: 'Інтервал заміни гальмівних колодок',
    fa: 'فاصله تعویض لنت ترمز',
  );

  String get brakePadReminderThreshold => _value(
    en: 'Brake pad reminder before due',
    es: 'Recordatorio de pastillas antes del vencimiento',
    fr: 'Rappel plaquettes avant échéance',
    ru: 'Напомнить о колодках за',
    uk: 'Нагадати про колодки до строку',
    fa: 'یادآوری لنت ترمز قبل از موعد',
  );

  String get brakePadChange => _value(
    en: 'Brake pads',
    es: 'Pastillas de freno',
    fr: 'Plaquettes de frein',
    ru: 'Тормозные колодки',
    uk: 'Гальмівні колодки',
    fa: 'لنت ترمز',
  );

  String get brakePadChangeDue => _value(
    en: 'Brake pads due',
    es: 'Pastillas vencidas',
    fr: 'Plaquettes à remplacer',
    ru: 'Пора менять колодки',
    uk: 'Пора замінити колодки',
    fa: 'زمان تعویض لنت ترمز',
  );

  String get brakePadChangeDueNow => _value(
    en: 'Your brake pads are due now.',
    es: 'Tus pastillas de freno deben cambiarse.',
    fr: 'Vos plaquettes de frein sont à remplacer.',
    ru: 'Пора заменить тормозные колодки.',
    uk: 'Пора замінити гальмівні колодки.',
    fa: 'زمان تعویض لنت ترمز فرا رسیده است.',
  );

  String get brakePadChangeSoon => _value(
    en: 'Brake pads soon',
    es: 'Pastillas pronto',
    fr: 'Plaquettes bientôt',
    ru: 'Скоро замена колодок',
    uk: 'Незабаром заміна колодок',
    fa: 'تعویض لنت ترمز نزدیک است',
  );

  String get odometerCannotBeNegative => _value(
    en: 'Odometer cannot be negative',
    es: 'El odómetro no puede ser negativo',
    fr: 'Le kilométrage ne peut pas être négatif',
    ru: 'Одометр не может быть отрицательным',
    uk: 'Одометр не може бути від\'ємним',
    fa: 'کیلومتراژ نمی‌تواند منفی باشد',
  );

  String get intervalMustBePositive => _value(
    en: 'Interval must be greater than 0',
    es: 'El intervalo debe ser mayor que 0',
    fr: 'L\'intervalle doit être supérieur à 0',
    ru: 'Интервал должен быть больше 0',
    uk: 'Інтервал має бути більше 0',
    fa: 'فاصله باید بیشتر از ۰ باشد',
  );

  String get lastOilChangeCannotExceedCurrent => _value(
    en: 'Last oil change cannot exceed current odometer',
    es: 'El último cambio no puede superar el odómetro actual',
    fr: 'Le dernier vidange ne peut pas dépasser le kilométrage actuel',
    ru: 'Последняя замена не может превышать текущий одометр',
    uk: 'Остання заміна не може перевищувати поточний одометр',
    fa: 'آخرین تعویض روغن نمی‌تواند از کیلومتراژ فعلی بیشتر باشد',
  );

  // ─── Work Mode screen ─────────────────────────────────────────────────────

  String get workMode => _value(
    en: 'Work Mode',
    es: 'Modo trabajo',
    fr: 'Mode travail',
    ru: 'Рабочий режим',
    uk: 'Робочий режим',
    fa: 'حالت کاری',
  );

  String get enableWorkMode => _value(
    en: 'Enable Work Mode',
    es: 'Activar modo trabajo',
    fr: 'Activer mode travail',
    ru: 'Включить рабочий режим',
    uk: 'Увімкнути робочий режим',
    fa: 'فعال کردن حالت کاری',
  );

  String get tripsDuringShiftsAutoClassified => _value(
    en: 'Trips during shifts are auto-classified',
    es: 'Los viajes durante los turnos se clasifican automáticamente',
    fr: 'Les trajets pendant les quarts sont classés automatiquement',
    ru: 'Поездки во время смен классифицируются автоматически',
    uk: 'Поїздки під час змін класифікуються автоматично',
    fa: 'سفرها در طول شیفت به صورت خودکار طبقه‌بندی می‌شوند',
  );

  String get allTripsClassifiedManually => _value(
    en: 'All trips will be classified manually',
    es: 'Todos los viajes se clasificarán manualmente',
    fr: 'Tous les trajets seront classés manuellement',
    ru: 'Все поездки будут классифицированы вручную',
    uk: 'Усі поїздки будуть класифіковані вручну',
    fa: 'همه سفرها به صورت دستی طبقه‌بندی می‌شوند',
  );

  String get workShifts => _value(
    en: 'Work Shifts',
    es: 'Turnos de trabajo',
    fr: 'Quarts de travail',
    ru: 'Рабочие смены',
    uk: 'Робочі зміни',
    fa: 'شیفت‌های کاری',
  );

  /// Used in the counter label: "3 configured"
  String get configured => _value(
    en: 'configured',
    es: 'configurados',
    fr: 'configurés',
    ru: 'настроено',
    uk: 'налаштовано',
    fa: 'پیکربندی شده',
  );

  String get noShiftsConfigured => _value(
    en: 'No shifts configured',
    es: 'No hay turnos configurados',
    fr: 'Aucun quart configuré',
    ru: 'Нет настроенных смен',
    uk: 'Немає налаштованих змін',
    fa: 'هیچ شیفتی پیکربندی نشده',
  );

  String get addShiftToEnableAutoClassification => _value(
    en: 'Add a shift to enable auto-classification',
    es: 'Añade un turno para activar la clasificación automática',
    fr: 'Ajoutez un quart pour activer la classification automatique',
    ru: 'Добавьте смену для включения авто-классификации',
    uk: 'Додайте зміну для увімкнення авто-класифікації',
    fa: 'یک شیفت اضافه کنید تا طبقه‌بندی خودکار فعال شود',
  );

  String get removeShift => _value(
    en: 'Remove shift',
    es: 'Eliminar turno',
    fr: 'Supprimer le quart',
    ru: 'Удалить смену',
    uk: 'Видалити зміну',
    fa: 'حذف شیفت',
  );

  String get addShift => _value(
    en: 'Add Shift',
    es: 'Añadir turno',
    fr: 'Ajouter un quart',
    ru: 'Добавить смену',
    uk: 'Додати зміну',
    fa: 'افزودن شیفت',
  );

  String get addWorkShift => _value(
    en: 'Add Work Shift',
    es: 'Añadir turno de trabajo',
    fr: 'Ajouter un quart de travail',
    ru: 'Добавить рабочую смену',
    uk: 'Додати робочу зміну',
    fa: 'افزودن شیفت کاری',
  );

  String get platform => _value(
    en: 'Platform',
    es: 'Plataforma',
    fr: 'Plateforme',
    ru: 'Платформа',
    uk: 'Платформа',
    fa: 'پلتفرم',
  );

  String get chooseFromPresets => _value(
    en: '← Choose from presets',
    es: '← Elegir de opciones',
    fr: '← Choisir parmi les options',
    ru: '← Выбрать из вариантов',
    uk: '← Обрати з варіантів',
    fa: '← انتخاب از پیش‌تنظیمات',
  );

  String get customPlatform => _value(
    en: '+ Custom platform',
    es: '+ Plataforma personalizada',
    fr: '+ Plateforme personnalisée',
    ru: '+ Своя платформа',
    uk: '+ Власна платформа',
    fa: '+ پلتفرم سفارشی',
  );

  String get shiftHours => _value(
    en: 'Shift hours',
    es: 'Horas de turno',
    fr: 'Heures de quart',
    ru: 'Часы смены',
    uk: 'Години зміни',
    fa: 'ساعات شیفت',
  );

  String get start => _value(
    en: 'Start',
    es: 'Inicio',
    fr: 'Début',
    ru: 'Начало',
    uk: 'Початок',
    fa: 'شروع',
  );

  String get end => _value(
    en: 'End',
    es: 'Fin',
    fr: 'Fin',
    ru: 'Конец',
    uk: 'Кінець',
    fa: 'پایان',
  );

  String get expensesOptional => _value(
    en: 'Expenses (optional)',
    es: 'Gastos (opcional)',
    fr: 'Dépenses (facultatif)',
    ru: 'Расходы (необязательно)',
    uk: 'Витрати (необов\'язково)',
    fa: 'هزینه‌ها (اختیاری)',
  );

  String get saveShift => _value(
    en: 'Save Shift',
    es: 'Guardar turno',
    fr: 'Enregistrer le quart',
    ru: 'Сохранить смену',
    uk: 'Зберегти зміну',
    fa: 'ذخیره شیفت',
  );

  String get workModeActiveTripBusiness => _value(
    en: 'Work Mode is active. This trip will be saved as Business.',
    es: 'Modo trabajo activo. Este viaje se guardará como Trabajo.',
    fr: 'Mode travail actif. Ce trajet sera enregistré comme Professionnel.',
    ru: 'Рабочий режим активен. Поездка будет сохранена как Рабочая.',
    uk: 'Робочий режим активний. Поїздка буде збережена як Робоча.',
    fa: 'حالت کاری فعال است. این سفر به عنوان کاری ذخیره خواهد شد.',
  );

  // ─── Automation / Auto Trip Detection ────────────────────────────────────

  String get automation => _value(
    en: 'Automation',
    es: 'Automatización',
    fr: 'Automatisation',
    ru: 'Автоматизация',
    uk: 'Автоматизація',
    fa: 'اتوماسیون',
  );

  String get autoTripDetection => _value(
    en: 'Auto Trip Detection',
    es: 'Detección automática de viajes',
    fr: 'Détection automatique',
    ru: 'Авто-определение поездок',
    uk: 'Авто-виявлення поїздок',
    fa: 'تشخیص خودکار سفر',
  );

  String get liveTripMap => _value(
    en: 'Live trip map',
    es: 'Mapa del viaje en vivo',
    fr: 'Carte du trajet en direct',
    ru: 'Карта поездки',
    uk: 'Карта поїздки наживо',
    fa: 'نقشه زنده سفر',
  );

  String get followTrip => _value(
    en: 'Follow trip',
    es: 'Seguir el viaje',
    fr: 'Suivre le trajet',
    ru: 'Следить за поездкой',
    uk: 'Стежити за поїздкою',
    fa: 'دنبال کردن سفر',
  );

  String get autoTripDetectionDescription => _value(
    en: 'MarV Route can detect potential trips and ask you to review them.',
    es: 'MarV Route puede detectar viajes potenciales y pedirte que los revises.',
    fr: 'MarV Route peut détecter des trajets potentiels et vous demander de les examiner.',
    ru: 'MarV Route может обнаруживать возможные поездки и предлагать вам их проверить.',
    uk: 'MarV Route може виявляти можливі поїздки та пропонувати вам їх перевірити.',
    fa: 'MarV Route می‌تواند سفرهای احتمالی را شناسایی کرده و از شما بخواهد آن‌ها را بررسی کنید.',
  );

  String get needsReview => _value(
    en: 'Needs review',
    es: 'Requiere revisión',
    fr: 'À vérifier',
    ru: 'Требует проверки',
    uk: 'Потребує перевірки',
    fa: 'نیاز به بررسی',
  );

  String get reviewed => _value(
    en: 'Reviewed',
    es: 'Revisado',
    fr: 'Vérifié',
    ru: 'Проверено',
    uk: 'Перевірено',
    fa: 'بررسی شده',
  );

  String get detectionMode => _value(
    en: 'Detection mode',
    es: 'Modo de detección',
    fr: 'Mode de détection',
    ru: 'Режим определения',
    uk: 'Режим виявлення',
    fa: 'حالت تشخیص',
  );

  String get manual => _value(
    en: 'Manual',
    es: 'Manual',
    fr: 'Manuel',
    ru: 'Вручную',
    uk: 'Вручну',
    fa: 'دستی',
  );

  String get automatic => _value(
    en: 'Automatic',
    es: 'Automático',
    fr: 'Automatique',
    ru: 'Автоматически',
    uk: 'Автоматично',
    fa: 'خودکار',
  );

  // ─── Foreground Auto Tracking ─────────────────────────────────────────────

  String get foregroundTracking => _value(
    en: 'Foreground Auto Tracking',
    es: 'Seguimiento automático',
    fr: 'Suivi automatique',
    ru: 'Авто-отслеживание',
    uk: 'Авто-відстеження',
    fa: 'ردیابی خودکار',
  );

  String get startTracking => _value(
    en: 'Start Tracking',
    es: 'Iniciar seguimiento',
    fr: 'Démarrer le suivi',
    ru: 'Начать отслеживание',
    uk: 'Почати відстеження',
    fa: 'شروع ردیابی',
  );

  String get stopTracking => _value(
    en: 'Stop Tracking',
    es: 'Detener seguimiento',
    fr: 'Arrêter le suivi',
    ru: 'Остановить',
    uk: 'Зупинити',
    fa: 'توقف ردیابی',
  );

  String get trackingKeepAppOpen => _value(
    en: 'Tracking… keep the app open',
    es: 'Rastreando… mantén la app abierta',
    fr: "Suivi… gardez l'app ouverte",
    ru: 'Отслеживание… держите приложение открытым',
    uk: 'Відстеження… тримайте додаток відкритим',
    fa: 'در حال ردیابی… برنامه را باز نگه دارید',
  );

  String get notTracking => _value(
    en: 'Not tracking',
    es: 'Sin rastreo',
    fr: 'Pas de suivi',
    ru: 'Не отслеживается',
    uk: 'Не відстежується',
    fa: 'بدون ردیابی',
  );

  String get trackingActiveTitle => _value(
    en: 'Tracking is active',
    es: 'Rastreo activo',
    fr: 'Suivi actif',
    ru: 'Отслеживание активно',
    uk: 'Відстеження активне',
    fa: 'ردیابی فعال است',
  );

  String get trackingActiveMessage => _value(
    en: 'Stop tracking when your trip ends. Tracking continues while screen is off.',
    es: 'Detén el rastreo cuando tu viaje termine. El rastreo continúa con la pantalla apagada.',
    fr: "Arrêtez le suivi quand votre trajet se termine. Le suivi continue écran éteint.",
    ru: 'Остановите отслеживание, когда поездка закончится. Отслеживание продолжается при выключенном экране.',
    uk: 'Зупиніть відстеження, коли поїздка закінчиться. Відстеження триває при вимкненому екрані.',
    fa: 'وقتی سفر تمام شد، ردیابی را متوقف کنید. ردیابی با خاموشی صفحه ادامه می‌یابد.',
  );

  String get trackingContinuesScreenOff => _value(
    en: 'Tracking continues while your screen is off. A notification will be shown.',
    es: 'El rastreo continúa con la pantalla apagada. Se mostrará una notificación.',
    fr: "Le suivi continue écran éteint. Une notification sera affichée.",
    ru: 'Отслеживание продолжается при выключенном экране. Будет показано уведомление.',
    uk: 'Відстеження триває при вимкненому екрані. Буде показано сповіщення.',
    fa: 'ردیابی با خاموشی صفحه ادامه می‌یابد. یک اعلان نمایش داده خواهد شد.',
  );

  String get trackingNotificationTitle => _value(
    en: 'MarV Route is tracking your trip',
    es: 'MarV Route está rastreando tu viaje',
    fr: 'MarV Route suit votre trajet',
    ru: 'MarV Route отслеживает вашу поездку',
    uk: 'MarV Route відстежує вашу поїздку',
    fa: 'MarV Route در حال ردیابی سفر شما است',
  );

  String get trackingNotificationText => _value(
    en: 'Tracking continues while your screen is off.',
    es: 'El rastreo continúa con la pantalla apagada.',
    fr: 'Le suivi continue écran éteint.',
    ru: 'Отслеживание продолжается при выключенном экране.',
    uk: 'Відстеження триває при вимкненому екрані.',
    fa: 'ردیابی با خاموشی صفحه ادامه می‌یابد.',
  );

  String get foregroundOnlyTracking => _value(
    en: 'Foreground only — tracking stops when the app is closed.',
    es: 'Solo en primer plano — el rastreo se detiene al cerrar la app.',
    fr: "Premier plan uniquement — le suivi s'arrête à la fermeture de l'app.",
    ru: 'Только на переднем плане — отслеживание останавливается при закрытии приложения.',
    uk: 'Лише на передньому плані — відстеження зупиняється при закритті додатку.',
    fa: 'فقط در پیش‌زمینه — ردیابی با بستن برنامه متوقف می‌شود.',
  );

  String get locationPermissionRequired => _value(
    en: 'Location permission required',
    es: 'Se requiere permiso de ubicación',
    fr: 'Permission de localisation requise',
    ru: 'Требуется разрешение на геолокацию',
    uk: 'Потрібен дозвіл на геолокацію',
    fa: 'مجوز موقعیت مکانی لازم است',
  );

  String get turnOnLocation => _value(
    en: 'Turn on location',
    es: 'Activar ubicación',
    fr: 'Activer la localisation',
    ru: 'Включить геолокацию',
    uk: 'Увімкнути геолокацію',
    fa: 'روشن کردن موقعیت مکانی',
  );

  String get locationServicesDisabled => _value(
    en: 'Location services disabled',
    es: 'Servicios de ubicación desactivados',
    fr: 'Services de localisation désactivés',
    ru: 'Службы геолокации отключены',
    uk: 'Служби геолокації вимкнено',
    fa: 'سرویس‌های موقعیت‌یابی غیرفعال است',
  );

  String get notEnoughMovementDetected => _value(
    en: 'Not enough movement detected',
    es: 'Movimiento insuficiente detectado',
    fr: 'Mouvement insuffisant détecté',
    ru: 'Недостаточно движения',
    uk: 'Недостатньо руху',
    fa: 'حرکت کافی شناسایی نشد',
  );

  String get noGpsPointsRecorded => _value(
    en: 'No GPS points recorded. Check that Location Services are enabled.',
    es: 'No se grabaron puntos GPS. Comprueba que los Servicios de ubicación estén habilitados.',
    fr: 'Aucun point GPS enregistré. Vérifiez que les Services de localisation sont activés.',
    ru: 'GPS-точки не записаны. Проверьте, что службы геолокации включены.',
    uk: 'Точки GPS не записано. Перевірте, чи увімкнено служби геолокації.',
    fa: 'هیچ نقطه GPS ثبت نشد. بررسی کنید که خدمات موقعیت‌یابی فعال باشند.',
  );

  String get gpsAccuracyTooLow => _value(
    en: 'GPS accuracy was too low. Try tracking outdoors for a better signal.',
    es: 'La precisión del GPS fue demasiado baja. Intenta rastrear al aire libre para mejor señal.',
    fr: 'La précision GPS était trop faible. Essayez de suivre en extérieur pour un meilleur signal.',
    ru: 'Точность GPS слишком низкая. Попробуйте отслеживать на открытом воздухе.',
    uk: 'Точність GPS занадто низька. Спробуйте відстежувати на вулиці для кращого сигналу.',
    fa: 'دقت GPS خیلی پایین بود. برای سیگنال بهتر در فضای باز ردیابی کنید.',
  );

  String get detectedTripSavedForReview => _value(
    en: 'Detected trip saved for review',
    es: 'Viaje detectado guardado para revisión',
    fr: 'Trajet détecté enregistré pour vérification',
    ru: 'Обнаруженная поездка сохранена для проверки',
    uk: 'Виявлену поїздку збережено для перевірки',
    fa: 'سفر شناسایی شده برای بررسی ذخیره شد',
  );

  String get trackingError => _value(
    en: 'Tracking error. Please try again.',
    es: 'Error de rastreo. Por favor, inténtalo de nuevo.',
    fr: 'Erreur de suivi. Veuillez réessayer.',
    ru: 'Ошибка отслеживания. Повторите попытку.',
    uk: 'Помилка відстеження. Спробуйте ще раз.',
    fa: 'خطا در ردیابی. لطفاً دوباره امتحان کنید.',
  );

  // ─── Auto detection notifications ─────────────────────────────────────────

  String get autoDetectionStartedTitle => _value(
    en: 'Auto trip detection on',
    es: 'Detección automática activada',
    fr: 'Détection automatique activée',
    ru: 'Автоопределение поездок включено',
    uk: 'Авто-виявлення поїздок увімкнено',
    fa: 'تشخیص خودکار سفر روشن است',
  );

  String get autoDetectionStartedBody => _value(
    en: 'Watching for trips. You will be notified when one is saved.',
    es: 'Buscando viajes. Te avisaremos cuando se guarde uno.',
    fr: 'Surveillance des trajets. Vous serez averti dès qu’un trajet est enregistré.',
    ru: 'Идёт отслеживание поездок. Вы получите уведомление, когда поездка сохранится.',
    uk: 'Стежимо за поїздками. Ви отримаєте сповіщення, коли поїздку буде збережено.',
    fa: 'در حال پایش سفرها. هنگام ذخیره شدن سفر به شما اطلاع داده می‌شود.',
  );

  String get autoDetectionStoppedTitle => _value(
    en: 'Auto trip detection off',
    es: 'Detección automática desactivada',
    fr: 'Détection automatique désactivée',
    ru: 'Автоопределение поездок выключено',
    uk: 'Авто-виявлення поїздок вимкнено',
    fa: 'تشخیص خودکار سفر خاموش است',
  );

  String get autoDetectionStoppedBody => _value(
    en: 'Trips are no longer detected automatically.',
    es: 'Los viajes ya no se detectan automáticamente.',
    fr: 'Les trajets ne sont plus détectés automatiquement.',
    ru: 'Поездки больше не определяются автоматически.',
    uk: 'Поїздки більше не визначаються автоматично.',
    fa: 'سفرها دیگر به‌طور خودکار تشخیص داده نمی‌شوند.',
  );

  String get autoDetectionOff => _value(
    en: 'Off — tap to start watching for trips',
    es: 'Apagado — toca para empezar a detectar viajes',
    fr: 'Désactivé — appuyez pour surveiller les trajets',
    ru: 'Выключено — нажмите, чтобы начать отслеживание',
    uk: 'Вимкнено — натисніть, щоб почати стеження',
    fa: 'خاموش — برای شروع نظارت بر سفرها ضربه بزنید',
  );

  String get watchingForMovement => _value(
    en: 'Watching for movement…',
    es: 'Vigilando el movimiento…',
    fr: 'Surveillance des mouvements…',
    ru: 'Ожидание движения…',
    uk: 'Стеження за рухом…',
    fa: 'در انتظار حرکت…',
  );

  String get tripDetectedTracking => _value(
    en: 'Trip detected — tracking',
    es: 'Viaje detectado — rastreando',
    fr: 'Trajet détecté — suivi en cours',
    ru: 'Поездка обнаружена — отслеживание',
    uk: 'Поїздку виявлено — відстеження',
    fa: 'سفر شناسایی شد — در حال ردیابی',
  );

  String get startAutoDetection => _value(
    en: 'Start Auto Detection',
    es: 'Iniciar detección automática',
    fr: 'Démarrer la détection auto',
    ru: 'Запустить авто-определение',
    uk: 'Запустити авто-виявлення',
    fa: 'شروع تشخیص خودکار',
  );

  String get stopAutoDetection => _value(
    en: 'Stop Auto Detection',
    es: 'Detener detección automática',
    fr: 'Arrêter la détection auto',
    ru: 'Остановить авто-определение',
    uk: 'Зупинити авто-виявлення',
    fa: 'توقف تشخیص خودکار',
  );

  String get autoDetectionActive => _value(
    en: 'Auto detection is active',
    es: 'La detección automática está activa',
    fr: 'La détection automatique est active',
    ru: 'Авто-определение активно',
    uk: 'Авто-виявлення активне',
    fa: 'تشخیص خودکار فعال است',
  );

  String get marvRouteWatchingForTrips => _value(
    en: 'MarV Route is watching for trips',
    es: 'MarV Route está vigilando tus viajes',
    fr: 'MarV Route surveille vos trajets',
    ru: 'MarV Route ожидает поездок',
    uk: 'MarV Route стежить за поїздками',
    fa: 'MarV Route در انتظار سفرهای شما است',
  );

  String get tripDetectionNotificationText => _value(
    en: 'Trip detection is active. A notification is shown while monitoring.',
    es: 'La detección de viajes está activa. Se muestra una notificación.',
    fr: 'Détection de trajet active. Une notification est affichée.',
    ru: 'Обнаружение поездок активно. Отображается уведомление.',
    uk: 'Виявлення поїздок активне. Відображається сповіщення.',
    fa: 'تشخیص سفر فعال است. یک اعلان در حین نظارت نمایش داده می‌شود.',
  );

  String get resolvingAddresses => _value(
    en: 'Resolving addresses…',
    es: 'Resolviendo direcciones…',
    fr: 'Résolution des adresses…',
    ru: 'Определение адресов…',
    uk: 'Визначення адрес…',
    fa: 'در حال یافتن آدرس‌ها…',
  );

  String get detectedStart => _value(
    en: 'Detected start',
    es: 'Inicio detectado',
    fr: 'Départ détecté',
    ru: 'Определённое начало',
    uk: 'Виявлений старт',
    fa: 'شروع شناسایی شده',
  );

  String get detectedEnd => _value(
    en: 'Detected end',
    es: 'Fin detectado',
    fr: 'Arrivée détectée',
    ru: 'Определённый конец',
    uk: 'Виявлений кінець',
    fa: 'پایان شناسایی شده',
  );

  String get detectedRoute => _value(
    en: 'Detected route',
    es: 'Ruta detectada',
    fr: 'Trajet détecté',
    ru: 'Обнаруженный маршрут',
    uk: 'Виявлений маршрут',
    fa: 'مسیر شناسایی شده',
  );

  String get detectedTripNeedsReview => _value(
    en: 'This detected trip needs review',
    es: 'Este viaje detectado requiere revisión',
    fr: 'Ce trajet détecté nécessite une vérification',
    ru: 'Эта обнаруженная поездка требует проверки',
    uk: 'Ця виявлена поїздка потребує перевірки',
    fa: 'این سفر شناسایی شده نیاز به بررسی دارد',
  );

  String get confirmDetailsAndMarkReviewed => _value(
    en: 'Confirm the details and mark it reviewed.',
    es: 'Confirma los detalles y márcalo como revisado.',
    fr: 'Confirmez les détails et marquez-le comme vérifié.',
    ru: 'Проверьте данные и пометьте как проверено.',
    uk: 'Підтвердьте деталі та позначте як перевірено.',
    fa: 'جزئیات را تأیید کرده و آن را بررسی شده علامت بزنید.',
  );

  String get saveAndMarkReviewed => _value(
    en: 'Save & Mark Reviewed',
    es: 'Guardar y marcar revisado',
    fr: 'Enregistrer et marquer vérifié',
    ru: 'Сохранить и отметить проверенным',
    uk: 'Зберегти та позначити перевіреним',
    fa: 'ذخیره و علامت‌گذاری بررسی شده',
  );

  String get tapToReview => _value(
    en: 'Tap to review',
    es: 'Toca para revisar',
    fr: 'Appuyez pour vérifier',
    ru: 'Нажмите для проверки',
    uk: 'Натисніть для перевірки',
    fa: 'برای بررسی ضربه بزنید',
  );

  String tripsNeedReviewCount(int count) {
    final label = _value(
      en: 'trips need review',
      es: 'viajes requieren revisión',
      fr: 'trajets à vérifier',
      ru: 'поездок требуют проверки',
      uk: 'поїздок потребують перевірки',
      fa: 'سفر نیاز به بررسی دارند',
    );
    return '$count $label';
  }

  String get reviewDetectedTripsBeforeExport => _value(
    en: 'Review detected trips before exporting reports.',
    es: 'Revisa los viajes detectados antes de exportar informes.',
    fr: 'Vérifiez les trajets détectés avant d\'exporter les rapports.',
    ru: 'Проверьте обнаруженные поездки перед экспортом отчётов.',
    uk: 'Перегляньте виявлені поїздки перед експортом звітів.',
    fa: 'قبل از صدور گزارش‌ها، سفرهای شناسایی شده را بررسی کنید.',
  );

  String get monthlyCloseChecklist => _value(
    en: 'Monthly close checklist',
    es: 'Lista de cierre mensual',
    fr: 'Liste de clôture mensuelle',
    ru: 'Чек-лист закрытия месяца',
    uk: 'Чекліст закриття місяця',
    fa: 'فهرست بستن ماهانه',
  );

  String get reviewDetectedTrips => _value(
    en: 'Review detected trips',
    es: 'Revisar viajes detectados',
    fr: 'Vérifier les trajets détectés',
    ru: 'Проверить обнаруженные поездки',
    uk: 'Переглянути виявлені поїздки',
    fa: 'بررسی سفرهای شناسایی‌شده',
  );

  String get checkCategories => _value(
    en: 'Check business/personal categories',
    es: 'Revisar categorías de negocio/personales',
    fr: 'Vérifier les catégories pro/personnelles',
    ru: 'Проверить категории бизнес/личные',
    uk: 'Перевірити категорії бізнес/особисті',
    fa: 'بررسی دسته‌های کاری/شخصی',
  );

  String get checkFuelEntries => _value(
    en: 'Check fuel entries',
    es: 'Revisar registros de combustible',
    fr: 'Vérifier les entrées carburant',
    ru: 'Проверить записи топлива',
    uk: 'Перевірити записи пального',
    fa: 'بررسی ثبت‌های سوخت',
  );

  String get checkParkingAndTolls => _value(
    en: 'Check parking and tolls',
    es: 'Revisar parking y peajes',
    fr: 'Vérifier parking et péages',
    ru: 'Проверить парковку и платные дороги',
    uk: 'Перевірити паркування та платні дороги',
    fa: 'بررسی پارکینگ و عوارض',
  );

  String get backUpYourData => _value(
    en: 'Back up your data',
    es: 'Haz copia de seguridad',
    fr: 'Sauvegarder vos données',
    ru: 'Создать резервную копию',
    uk: 'Створити резервну копію',
    fa: 'پشتیبان‌گیری از داده‌ها',
  );

  String get exportPdfCsv => _value(
    en: 'Export PDF/CSV',
    es: 'Exportar PDF/CSV',
    fr: 'Exporter PDF/CSV',
    ru: 'Экспорт PDF/CSV',
    uk: 'Експорт PDF/CSV',
    fa: 'صدور PDF/CSV',
  );

  String get lastBackup => _value(
    en: 'Last backup',
    es: 'Última copia',
    fr: 'Dernière sauvegarde',
    ru: 'Последняя копия',
    uk: 'Остання копія',
    fa: 'آخرین پشتیبان',
  );

  String get checklistGuidance => _value(
    en: 'Use this as a quick pre-export review. It does not block export.',
    es: 'Úsala como revisión rápida antes de exportar. No bloquea la exportación.',
    fr: 'Utilisez-la comme contrôle rapide avant export. Elle ne bloque pas l’export.',
    ru: 'Используйте как быструю проверку перед экспортом. Экспорт не блокируется.',
    uk: 'Використовуйте як швидку перевірку перед експортом. Експорт не блокується.',
    fa: 'از این برای بررسی سریع پیش از صدور استفاده کنید. صدور را مسدود نمی‌کند.',
  );

  String get reviewTrips => _value(
    en: 'Review trips',
    es: 'Revisar viajes',
    fr: 'Vérifier les trajets',
    ru: 'Проверить поездки',
    uk: 'Переглянути поїздки',
    fa: 'بررسی سفرها',
  );

  String get workModeOverridesCategory => _value(
    en: 'Work Mode overrides your category selection.',
    es: 'El modo trabajo reemplaza tu selección de categoría.',
    fr: 'Le mode travail remplace votre sélection de catégorie.',
    ru: 'Рабочий режим заменяет выбранную категорию.',
    uk: 'Робочий режим замінює обрану категорію.',
    fa: 'حالت کاری انتخاب دسته‌بندی شما را نادیده می‌گیرد.',
  );

  // ─── Shared / common ──────────────────────────────────────────────────────

  String get fuel => _value(
    en: 'Fuel',
    es: 'Combustible',
    fr: 'Carburant',
    ru: 'Топливо',
    uk: 'Пальне',
    fa: 'سوخت',
  );

  String get parking => _value(
    en: 'Parking',
    es: 'Estacionamiento',
    fr: 'Stationnement',
    ru: 'Парковка',
    uk: 'Паркування',
    fa: 'پارکینگ',
  );

  String get tolls => _value(
    en: 'Tolls',
    es: 'Peajes',
    fr: 'Péages',
    ru: 'Платные дороги',
    uk: 'Платні дороги',
    fa: 'عوارض',
  );

  String get totalExpenses => _value(
    en: 'Total expenses',
    es: 'Gastos totales',
    fr: 'Dépenses totales',
    ru: 'Итого расходов',
    uk: 'Загальні витрати',
    fa: 'مجموع هزینه‌ها',
  );

  String get optional => _value(
    en: 'optional',
    es: 'opcional',
    fr: 'facultatif',
    ru: 'необязательно',
    uk: "необов'язково",
    fa: 'اختیاری',
  );

  String get fillRequiredFields => _value(
    en: 'Please fill in all required fields',
    es: 'Por favor completa todos los campos requeridos',
    fr: 'Veuillez remplir tous les champs obligatoires',
    ru: 'Пожалуйста, заполните все обязательные поля',
    uk: "Будь ласка, заповніть усі обов'язкові поля",
    fa: 'لطفاً تمام فیلدهای الزامی را پر کنید',
  );

  String get distanceMustBePositive => _value(
    en: 'Distance must be greater than 0',
    es: 'La distancia debe ser mayor que 0',
    fr: 'La distance doit être supérieure à 0',
    ru: 'Расстояние должно быть больше 0',
    uk: 'Відстань має бути більше 0',
    fa: 'مسافت باید بیشتر از ۰ باشد',
  );

  String get cancel => _value(
    en: 'Cancel',
    es: 'Cancelar',
    fr: 'Annuler',
    ru: 'Отмена',
    uk: 'Скасувати',
    fa: 'لغو',
  );

  String get delete => _value(
    en: 'Delete',
    es: 'Eliminar',
    fr: 'Supprimer',
    ru: 'Удалить',
    uk: 'Видалити',
    fa: 'حذف',
  );

  String get all => _value(
    en: 'All',
    es: 'Todos',
    fr: 'Tout',
    ru: 'Все',
    uk: 'Усі',
    fa: 'همه',
  );

  String get edit => _value(
    en: 'Edit',
    es: 'Editar',
    fr: 'Modifier',
    ru: 'Изменить',
    uk: 'Редагувати',
    fa: 'ویرایش',
  );

  String get noTripsFound => _value(
    en: 'No trips found',
    es: 'No se encontraron viajes',
    fr: 'Aucun trajet trouvé',
    ru: 'Поездок не найдено',
    uk: 'Поїздок не знайдено',
    fa: 'سفری یافت نشد',
  );

  String get tryChangingFilters => _value(
    en: 'Try changing the filters',
    es: 'Intenta cambiar los filtros',
    fr: 'Essayez de modifier les filtres',
    ru: 'Попробуйте изменить фильтры',
    uk: 'Спробуйте змінити фільтри',
    fa: 'فیلترها را تغییر دهید',
  );

  // ─── Onboarding ───────────────────────────────────────────────────────────

  String get welcomeToRouteMint => _value(
    en: 'Welcome to MarV Route',
    es: 'Bienvenido a MarV Route',
    fr: 'Bienvenue sur MarV Route',
    ru: 'Добро пожаловать в MarV Route',
    uk: 'Ласкаво просимо до MarV Route',
    fa: 'به MarV Route خوش آمدید',
  );

  String get chooseYourLanguage => _value(
    en: 'Choose your language',
    es: 'Elige tu idioma',
    fr: 'Choisissez votre langue',
    ru: 'Выберите язык',
    uk: 'Оберіть мову',
    fa: 'زبان خود را انتخاب کنید',
  );

  String get chooseYourCountry => _value(
    en: 'Choose your country',
    es: 'Elige tu país',
    fr: 'Choisissez votre pays',
    ru: 'Выберите страну',
    uk: 'Оберіть країну',
    fa: 'کشور خود را انتخاب کنید',
  );

  String get unitedStates => _value(
    en: 'United States',
    es: 'Estados Unidos',
    fr: 'États-Unis',
    ru: 'США',
    uk: 'США',
    fa: 'ایالات متحده',
  );

  String get canada => _value(
    en: 'Canada',
    es: 'Canadá',
    fr: 'Canada',
    ru: 'Канада',
    uk: 'Канада',
    fa: 'کانادا',
  );

  String get chooseDistanceUnit => _value(
    en: 'Choose distance unit',
    es: 'Elige la unidad de distancia',
    fr: "Choisissez l'unité de distance",
    ru: 'Выберите единицу расстояния',
    uk: 'Оберіть одиницю відстані',
    fa: 'واحد مسافت را انتخاب کنید',
  );

  String get addYourFirstShift => _value(
    en: 'Add your first shift',
    es: 'Añade tu primer turno',
    fr: 'Ajoutez votre premier quart',
    ru: 'Добавьте первую смену',
    uk: 'Додайте першу зміну',
    fa: 'اولین شیفت خود را اضافه کنید',
  );

  String get addShiftDescription => _value(
    en: 'Set up your work schedule to auto-classify trips.',
    es: 'Configura tu horario de trabajo para clasificar viajes automáticamente.',
    fr: 'Configurez votre horaire pour classer les trajets automatiquement.',
    ru: 'Настройте расписание для автоматической классификации поездок.',
    uk: 'Налаштуйте розклад для автоматичної класифікації поїздок.',
    fa: 'برنامه کاری خود را تنظیم کنید تا سفرها به‌طور خودکار طبقه‌بندی شوند.',
  );

  String get skipForNow => _value(
    en: 'Skip for now',
    es: 'Omitir por ahora',
    fr: "Ignorer pour l'instant",
    ru: 'Пропустить',
    uk: 'Пропустити',
    fa: 'فعلاً رد کنید',
  );

  String get next => _value(
    en: 'Next',
    es: 'Siguiente',
    fr: 'Suivant',
    ru: 'Далее',
    uk: 'Далі',
    fa: 'بعدی',
  );

  String whatsNewTitle(String version) => _value(
    en: "What's new in $version",
    es: 'Novedades de la versión $version',
    fr: 'Nouveautés de la version $version',
    ru: 'Что нового в версии $version',
    uk: 'Що нового у версії $version',
    fa: 'تازه‌های نسخه $version',
  );

  String get whatsNew => _value(
    en: "What's new",
    es: 'Novedades',
    fr: 'Nouveautés',
    ru: 'Что нового',
    uk: 'Що нового',
    fa: 'تازه‌ها',
  );

  String get skipGuide => _value(
    en: 'Skip',
    es: 'Omitir',
    fr: 'Passer',
    ru: 'Пропустить',
    uk: 'Пропустити',
    fa: 'رد کردن',
  );

  String guideStep(int step, int total) => _value(
    en: 'Step $step of $total',
    es: 'Paso $step de $total',
    fr: 'Étape $step sur $total',
    ru: 'Шаг $step из $total',
    uk: 'Крок $step з $total',
    fa: 'مرحله $step از $total',
  );

  String get featureGuide => _value(
    en: 'App tour',
    es: 'Recorrido por la app',
    fr: "Visite de l'app",
    ru: 'Обзор функций',
    uk: 'Гайд по функціях',
    fa: 'آشنایی با برنامه',
  );

  String get featureGuideSubtitle => _value(
    en: 'The main features in six short steps',
    es: 'Las funciones principales en seis pasos',
    fr: 'Les fonctions principales en six étapes',
    ru: 'Главные функции за шесть коротких шагов',
    uk: 'Головні функції за шість коротких кроків',
    fa: 'امکانات اصلی در شش گام کوتاه',
  );

  String get getStarted => _value(
    en: 'Get Started',
    es: 'Comenzar',
    fr: 'Commencer',
    ru: 'Начать',
    uk: 'Розпочати',
    fa: 'شروع کنید',
  );

  String get countryLabel => _value(
    en: 'Country',
    es: 'País',
    fr: 'Pays',
    ru: 'Страна',
    uk: 'Країна',
    fa: 'کشور',
  );

  String get usdCurrency => _value(
    en: 'USD – US Dollar',
    es: 'USD – Dólar estadounidense',
    fr: 'USD – Dollar américain',
    ru: 'USD – Доллар США',
    uk: 'USD – Долар США',
    fa: 'USD – دلار آمریکا',
  );

  String get recommendedByCountry => _value(
    en: 'Recommended based on your country. You can change this anytime.',
    es: 'Recomendado según tu país. Puedes cambiarlo en cualquier momento.',
    fr: 'Recommandé selon votre pays. Vous pouvez le modifier à tout moment.',
    ru: 'Рекомендуется для вашей страны. Вы можете изменить это в любое время.',
    uk: 'Рекомендовано для вашої країни. Ви можете змінити це будь-коли.',
    fa: 'بر اساس کشور شما توصیه می‌شود. می‌توانید آن را هر زمان تغییر دهید.',
  );

  String get cadCurrency => _value(
    en: 'CAD – Canadian Dollar',
    es: 'CAD – Dólar canadiense',
    fr: 'CAD – Dollar canadien',
    ru: 'CAD – Канадский доллар',
    uk: 'CAD – Канадський долар',
    fa: 'CAD – دلار کانادا',
  );

  String get usaRate => _value(
    en: 'USA rate',
    es: 'Tasa EE.UU.',
    fr: 'Taux USA',
    ru: 'Ставка США',
    uk: 'Ставка США',
    fa: 'نرخ آمریکا',
  );

  String get canadaRate => _value(
    en: 'Canada rate',
    es: 'Tasa Canadá',
    fr: 'Taux Canada',
    ru: 'Ставка Канады',
    uk: 'Ставка Канади',
    fa: 'نرخ کانادا',
  );

  String get tripsLabel => _value(
    en: 'trips',
    es: 'viajes',
    fr: 'trajets',
    ru: 'поездок',
    uk: 'поїздок',
    fa: 'سفر',
  );

  // Shown for the United States only, together with
  // [deductionEstimateNote]. "Estimated" is part of the label on purpose:
  // the figure is a deduction at the IRS standard rate, not money saved.
  String get estimatedDeductionToday => _value(
    en: 'Estimated deduction today',
    es: 'Deducción estimada hoy',
    fr: "Déduction estimée aujourd'hui",
    ru: 'Оценка вычета за сегодня',
    uk: 'Орієнтовне відрахування сьогодні',
    fa: 'کسر مالیاتی تخمینی امروز',
  );

  String get todayPeriod => _value(
    en: 'Today',
    es: 'Hoy',
    fr: "Aujourd'hui",
    ru: 'Сегодня',
    uk: 'Сьогодні',
    fa: 'امروز',
  );

  String get mileageToday => _value(
    en: 'Mileage today',
    es: 'Distancia hoy',
    fr: "Distance aujourd'hui",
    ru: 'Пробег сегодня',
    uk: 'Пробіг сьогодні',
    fa: 'مسافت امروز',
  );

  String get mileageThisWeek => _value(
    en: 'Mileage this week',
    es: 'Distancia esta semana',
    fr: 'Distance cette semaine',
    ru: 'Пробег за неделю',
    uk: 'Пробіг цього тижня',
    fa: 'مسافت این هفته',
  );

  String get mileageThisMonth => _value(
    en: 'Mileage this month',
    es: 'Distancia este mes',
    fr: 'Distance ce mois',
    ru: 'Пробег за месяц',
    uk: 'Пробіг цього місяця',
    fa: 'مسافت این ماه',
  );

  String get mileageThisYear => _value(
    en: 'Mileage this year',
    es: 'Distancia este año',
    fr: 'Distance cette année',
    ru: 'Пробег за год',
    uk: 'Пробіг цього року',
    fa: 'مسافت این سال',
  );

  String get estimatedDeductionThisWeek => _value(
    en: 'Estimated deduction this week',
    es: 'Deducción estimada esta semana',
    fr: 'Déduction estimée cette semaine',
    ru: 'Оценка вычета за неделю',
    uk: 'Орієнтовне відрахування цього тижня',
    fa: 'کسر مالیاتی تخمینی این هفته',
  );

  String get estimatedDeductionThisMonth => _value(
    en: 'Estimated deduction this month',
    es: 'Deducción estimada este mes',
    fr: 'Déduction estimée ce mois',
    ru: 'Оценка вычета за месяц',
    uk: 'Орієнтовне відрахування цього місяця',
    fa: 'کسر مالیاتی تخمینی این ماه',
  );

  String get estimatedDeductionThisYear => _value(
    en: 'Estimated deduction this year',
    es: 'Deducción estimada este año',
    fr: 'Déduction estimée cette année',
    ru: 'Оценка вычета за год',
    uk: 'Орієнтовне відрахування цього року',
    fa: 'کسر مالیاتی تخمینی این سال',
  );

  String get deductionEstimateNote => _value(
    en: 'IRS standard mileage rate. An estimate, not tax advice.',
    es: 'Tarifa estándar por milla del IRS. Es una estimación, no asesoría fiscal.',
    fr: "Taux standard par mille de l'IRS. Une estimation, pas un conseil fiscal.",
    ru: 'Стандартная ставка IRS за милю. Это оценка, а не налоговая консультация.',
    uk: 'Стандартна ставка IRS за милю. Це оцінка, а не податкова консультація.',
    fa: 'نرخ استاندارد IRS برای هر مایل. این یک تخمین است، نه مشاوره مالیاتی.',
  );

  // Canada: the card that replaces the deduction amount. Self-employed
  // drivers there claim actual expenses, so no amount is shown.
  String get kilometerLogTitle => _value(
    en: 'Kilometer log',
    es: 'Registro de kilómetros',
    fr: 'Registre des kilomètres',
    ru: 'Журнал километров',
    uk: 'Журнал кілометрів',
    fa: 'ثبت کیلومترها',
  );

  String get kilometerLogBody => _value(
    en: 'For Canada, MarV Route keeps your business kilometers and does not calculate a deduction amount: self-employed drivers claim their actual vehicle expenses by business-use share. Not tax advice.',
    es: 'Para Canadá, MarV Route registra tus kilómetros de trabajo y no calcula un importe de deducción: los conductores autónomos deducen sus gastos reales del vehículo según la proporción de uso laboral. No es asesoría fiscal.',
    fr: "Pour le Canada, MarV Route tient le registre de vos kilomètres professionnels et ne calcule aucun montant de déduction : les travailleurs indépendants déduisent leurs frais de véhicule réels selon la part d'utilisation professionnelle. Ce n'est pas un conseil fiscal.",
    ru: 'Для Канады MarV Route ведёт учёт рабочих километров и не рассчитывает сумму вычета: самозанятые водители заявляют фактические расходы на автомобиль пропорционально доле рабочих поездок. Это не налоговая консультация.',
    uk: 'Для Канади MarV Route веде облік робочих кілометрів і не рахує суму відрахування: самозайняті водії заявляють фактичні витрати на авто відповідно до частки робочих поїздок. Це не податкова консультація.',
    fa: 'برای کانادا، MarV Route کیلومترهای کاری شما را ثبت می‌کند و مبلغ کسر مالیاتی را محاسبه نمی‌کند: رانندگان خویش‌فرما هزینه‌های واقعی خودرو را به نسبت استفاده کاری ادعا می‌کنند. این مشاوره مالیاتی نیست.',
  );

  String get errorLoadingTrips => _value(
    en: 'Error loading trips',
    es: 'Error al cargar viajes',
    fr: 'Erreur de chargement',
    ru: 'Ошибка загрузки поездок',
    uk: 'Помилка завантаження поїздок',
    fa: 'خطا در بارگذاری سفرها',
  );

  String get noTripsYet => _value(
    en: 'No trips yet',
    es: 'Sin viajes aún',
    fr: "Aucun trajet pour l'instant",
    ru: 'Поездок пока нет',
    uk: 'Поїздок ще немає',
    fa: 'هنوز سفری وجود ندارد',
  );

  // ─── Address search ───────────────────────────────────────────────────────

  String get searchingAddress => _value(
    en: 'Searching…',
    es: 'Buscando…',
    fr: 'Recherche…',
    ru: 'Поиск…',
    uk: 'Пошук…',
    fa: 'در حال جستجو…',
  );

  String get noAddressSuggestions => _value(
    en: 'No suggestions found',
    es: 'No se encontraron sugerencias',
    fr: 'Aucune suggestion trouvée',
    ru: 'Нет подсказок',
    uk: 'Підказок не знайдено',
    fa: 'هیچ پیشنهادی یافت نشد',
  );

  String get addressSearchUnavailable => _value(
    en: 'Address search unavailable',
    es: 'Búsqueda de dirección no disponible',
    fr: 'Recherche d\'adresse indisponible',
    ru: 'Поиск адреса недоступен',
    uk: 'Пошук адреси недоступний',
    fa: 'جستجوی آدرس در دسترس نیست',
  );

  String get selectPlatform => _value(
    en: 'Select platform',
    es: 'Seleccionar plataforma',
    fr: 'Choisir une plateforme',
    ru: 'Выбрать платформу',
    uk: 'Обрати платформу',
    fa: 'انتخاب پلتفرم',
  );

  String get otherPlatform => _value(
    en: 'Other',
    es: 'Otro',
    fr: 'Autre',
    ru: 'Другое',
    uk: 'Інше',
    fa: 'سایر',
  );

  String get customPlatformName => _value(
    en: 'Platform name',
    es: 'Nombre de plataforma',
    fr: 'Nom de la plateforme',
    ru: 'Название платформы',
    uk: 'Назва платформи',
    fa: 'نام پلتفرم',
  );

  // ─── Auth ─────────────────────────────────────────────────────────────────

  String get account => _value(
    en: 'Account',
    es: 'Cuenta',
    fr: 'Compte',
    ru: 'Аккаунт',
    uk: 'Акаунт',
    fa: 'حساب',
  );

  String get continueWithGoogle => _value(
    en: 'Continue with Google',
    es: 'Continuar con Google',
    fr: 'Continuer avec Google',
    ru: 'Продолжить с Google',
    uk: 'Продовжити з Google',
    fa: 'ادامه با Google',
  );

  String get continueWithApple => _value(
    en: 'Continue with Apple',
    es: 'Continuar con Apple',
    fr: 'Continuer avec Apple',
    ru: 'Продолжить с Apple',
    uk: 'Продовжити з Apple',
    fa: 'ادامه با Apple',
  );

  String get orDivider =>
      _value(en: 'or', es: 'o', fr: 'ou', ru: 'или', uk: 'або', fa: 'یا');

  String get authUseExistingSignIn => _value(
    en: 'This email already has an account. Sign in with your original method.',
    es: 'Este correo ya tiene una cuenta. Inicia sesión con tu método original.',
    fr: 'Ce courriel possède déjà un compte. Connectez-vous avec votre méthode habituelle.',
    ru: 'Аккаунт с этим адресом уже существует. Войдите прежним способом.',
    uk: 'Акаунт із цією адресою вже існує. Увійдіть попереднім способом.',
    fa: 'برای این ایمیل حسابی وجود دارد. با روش قبلی خود وارد شوید.',
  );

  String get signIn => _value(
    en: 'Sign In',
    es: 'Iniciar sesión',
    fr: 'Se connecter',
    ru: 'Войти',
    uk: 'Увійти',
    fa: 'ورود',
  );

  String get signUp => _value(
    en: 'Sign Up',
    es: 'Registrarse',
    fr: "S'inscrire",
    ru: 'Регистрация',
    uk: 'Реєстрація',
    fa: 'ثبت‌نام',
  );

  String get signOut => _value(
    en: 'Sign Out',
    es: 'Cerrar sesión',
    fr: 'Se déconnecter',
    ru: 'Выйти',
    uk: 'Вийти',
    fa: 'خروج',
  );

  String get email => _value(
    en: 'Email',
    es: 'Correo electrónico',
    fr: 'E-mail',
    ru: 'Эл. почта',
    uk: 'Ел. пошта',
    fa: 'ایمیل',
  );

  String get password => _value(
    en: 'Password',
    es: 'Contraseña',
    fr: 'Mot de passe',
    ru: 'Пароль',
    uk: 'Пароль',
    fa: 'رمز عبور',
  );

  String get confirmPassword => _value(
    en: 'Confirm password',
    es: 'Confirmar contraseña',
    fr: 'Confirmer le mot de passe',
    ru: 'Подтвердите пароль',
    uk: 'Підтвердьте пароль',
    fa: 'تأیید رمز عبور',
  );

  String get forgotPassword => _value(
    en: 'Forgot password?',
    es: '¿Olvidaste tu contraseña?',
    fr: 'Mot de passe oublié?',
    ru: 'Забыли пароль?',
    uk: 'Забули пароль?',
    fa: 'رمز عبور را فراموش کردید؟',
  );

  String get continueWithoutAccount => _value(
    en: 'Continue without account',
    es: 'Continuar sin cuenta',
    fr: 'Continuer sans compte',
    ru: 'Продолжить без аккаунта',
    uk: 'Продовжити без акаунту',
    fa: 'ادامه بدون حساب',
  );

  String get guestMode => _value(
    en: 'Guest mode',
    es: 'Modo invitado',
    fr: 'Mode invité',
    ru: 'Гостевой режим',
    uk: 'Гостьовий режим',
    fa: 'حالت مهمان',
  );

  String get createAccount => _value(
    en: 'Create account',
    es: 'Crear cuenta',
    fr: 'Créer un compte',
    ru: 'Создать аккаунт',
    uk: 'Створити акаунт',
    fa: 'ایجاد حساب',
  );

  String get alreadyHaveAccount => _value(
    en: 'Already have an account?',
    es: '¿Ya tienes una cuenta?',
    fr: 'Vous avez déjà un compte?',
    ru: 'Уже есть аккаунт?',
    uk: 'Вже маєте акаунт?',
    fa: 'قبلاً حساب دارید؟',
  );

  String get dontHaveAccount => _value(
    en: "Don't have an account?",
    es: '¿No tienes una cuenta?',
    fr: 'Pas encore de compte?',
    ru: 'Нет аккаунта?',
    uk: 'Немає акаунту?',
    fa: 'حساب ندارید؟',
  );

  String get passwordResetSent => _value(
    en: 'Password reset email sent',
    es: 'Correo de restablecimiento enviado',
    fr: 'E-mail de réinitialisation envoyé',
    ru: 'Письмо для сброса пароля отправлено',
    uk: 'Лист для скидання пароля надіслано',
    fa: 'ایمیل بازنشانی رمز ارسال شد',
  );

  String get passwordsDoNotMatch => _value(
    en: 'Passwords do not match',
    es: 'Las contraseñas no coinciden',
    fr: 'Les mots de passe ne correspondent pas',
    ru: 'Пароли не совпадают',
    uk: 'Паролі не збігаються',
    fa: 'رمزهای عبور مطابقت ندارند',
  );

  String get passwordTooShort => _value(
    en: 'Password must be at least 6 characters',
    es: 'La contraseña debe tener al menos 6 caracteres',
    fr: 'Le mot de passe doit contenir au moins 6 caractères',
    ru: 'Пароль должен содержать не менее 6 символов',
    uk: 'Пароль має містити щонайменше 6 символів',
    fa: 'رمز عبور باید حداقل ۶ کاراکتر باشد',
  );

  String get authFailed => _value(
    en: 'Sign in failed. Please try again.',
    es: 'Error al iniciar sesión. Inténtalo de nuevo.',
    fr: 'Échec de la connexion. Veuillez réessayer.',
    ru: 'Ошибка входа. Попробуйте снова.',
    uk: 'Помилка входу. Спробуйте ще раз.',
    fa: 'ورود ناموفق بود. دوباره تلاش کنید.',
  );

  String get retry => _value(
    en: 'Try again',
    es: 'Reintentar',
    fr: 'Réessayer',
    ru: 'Повторить',
    uk: 'Спробувати знову',
    fa: 'دوباره تلاش کنید',
  );

  String get signedOut => _value(
    en: 'Signed out',
    es: 'Sesión cerrada',
    fr: 'Déconnecté',
    ru: 'Выход выполнен',
    uk: 'Вийшли з системи',
    fa: 'از سیستم خارج شدید',
  );

  // ─── Account deletion ─────────────────────────────────────────────────────

  String get deleteAccount => _value(
    en: 'Delete account',
    es: 'Eliminar cuenta',
    fr: 'Supprimer le compte',
    ru: 'Удалить аккаунт',
    uk: 'Видалити акаунт',
    fa: 'حذف حساب کاربری',
  );

  String get deleteAccountSubtitle => _value(
    en: 'Removes your account, cloud backup and data on this device',
    es: 'Elimina tu cuenta, la copia en la nube y los datos de este dispositivo',
    fr: "Supprime votre compte, la sauvegarde cloud et les données de cet appareil",
    ru: 'Удаляет аккаунт, копию в облаке и данные на этом устройстве',
    uk: 'Видаляє акаунт, копію в хмарі та дані на цьому пристрої',
    fa: 'حساب کاربری، نسخه پشتیبان ابری و داده‌های این دستگاه را حذف می‌کند',
  );

  String get deleteAccountConfirmTitle => _value(
    en: 'Delete account permanently?',
    es: '¿Eliminar la cuenta definitivamente?',
    fr: 'Supprimer définitivement le compte ?',
    ru: 'Удалить аккаунт навсегда?',
    uk: 'Видалити акаунт назавжди?',
    fa: 'حساب کاربری برای همیشه حذف شود؟',
  );

  String get deleteAccountConfirmBody => _value(
    en: 'This deletes your account, the cloud backup, and every trip, expense and fuel record on this device. This cannot be undone.',
    es: 'Se eliminarán tu cuenta, la copia de seguridad en la nube y todos los viajes, gastos y registros de combustible de este dispositivo. Esta acción no se puede deshacer.',
    fr: "Cela supprimera votre compte, la sauvegarde cloud et tous les trajets, dépenses et pleins enregistrés sur cet appareil. Cette action est irréversible.",
    ru: 'Будут удалены ваш аккаунт, резервная копия в облаке и все поездки, расходы и записи о топливе на этом устройстве. Действие нельзя отменить.',
    uk: 'Буде видалено ваш акаунт, резервну копію в хмарі та всі поїздки, витрати й записи про пальне на цьому пристрої. Дію неможливо скасувати.',
    fa: 'با این کار حساب شما، نسخه پشتیبان ابری و همه سفرها، هزینه‌ها و سوخت ذخیره‌شده روی این دستگاه حذف می‌شود. این عمل قابل بازگشت نیست.',
  );

  /// Added to [deleteAccountConfirmBody] while [store] is set to charge
  /// this account again. Also shown during a free trial, before the first
  /// charge, so it must not say that charging "continues".
  String deleteAccountKeepsSubscription(String store) => _value(
    en: 'Deleting the account does not cancel your subscription. $store will still charge you until you cancel it there.',
    es: 'Eliminar la cuenta no cancela tu suscripción. $store la cobrará igualmente hasta que la canceles allí.',
    fr: "Supprimer le compte n'annule pas votre abonnement. $store le facturera quand même jusqu'à ce que vous l'annuliez là-bas.",
    ru: 'Удаление аккаунта не отменяет подписку. $store всё равно будет списывать оплату, пока вы не отмените её там.',
    uk: 'Видалення акаунта не скасовує підписку. $store все одно списуватиме оплату, доки ви не скасуєте її там.',
    fa: 'حذف حساب کاربری، اشتراک شما را لغو نمی‌کند. تا زمانی که اشتراک را در $store لغو نکنید، هزینه آن دریافت خواهد شد.',
  );

  String get deleteAccountCta => _value(
    en: 'Delete permanently',
    es: 'Eliminar definitivamente',
    fr: 'Supprimer définitivement',
    ru: 'Удалить навсегда',
    uk: 'Видалити назавжди',
    fa: 'حذف برای همیشه',
  );

  String get accountDeleted => _value(
    en: 'Account and data deleted',
    es: 'Cuenta y datos eliminados',
    fr: 'Compte et données supprimés',
    ru: 'Аккаунт и данные удалены',
    uk: 'Акаунт і дані видалено',
    fa: 'حساب کاربری و داده‌ها حذف شدند',
  );

  String get deleteAccountFailed => _value(
    en: 'Could not delete the account. Sign in again, then retry.',
    es: 'No se pudo eliminar la cuenta. Vuelve a iniciar sesión e inténtalo de nuevo.',
    fr: 'Impossible de supprimer le compte. Reconnectez-vous puis réessayez.',
    ru: 'Не удалось удалить аккаунт. Войдите снова и повторите попытку.',
    uk: 'Не вдалося видалити акаунт. Увійдіть знову та повторіть спробу.',
    fa: 'حذف حساب انجام نشد. دوباره وارد شوید و تلاش کنید.',
  );

  // ─── Cloud backup ─────────────────────────────────────────────────────────

  String get cloudBackup => _value(
    en: 'Cloud Backup',
    es: 'Copia en la nube',
    fr: 'Sauvegarde cloud',
    ru: 'Облачная копия',
    uk: 'Хмарна резервна копія',
    fa: 'پشتیبان ابری',
  );

  String get backupToCloud => _value(
    en: 'Back up to cloud',
    es: 'Hacer copia en la nube',
    fr: 'Sauvegarder dans le cloud',
    ru: 'Создать облачную копию',
    uk: 'Зберегти в хмарі',
    fa: 'پشتیبان‌گیری در ابر',
  );

  String get restoreFromCloud => _value(
    en: 'Restore from cloud',
    es: 'Restaurar desde la nube',
    fr: 'Restaurer depuis le cloud',
    ru: 'Восстановить из облака',
    uk: 'Відновити з хмари',
    fa: 'بازیابی از ابر',
  );

  String get lastCloudBackup => _value(
    en: 'Last cloud backup',
    es: 'Última copia en la nube',
    fr: 'Dernière sauvegarde cloud',
    ru: 'Последняя облачная копия',
    uk: 'Остання хмарна копія',
    fa: 'آخرین پشتیبان ابری',
  );

  String get signInToUseCloudBackup => _value(
    en: 'Sign in to use cloud backup',
    es: 'Inicia sesión para usar la copia en la nube',
    fr: 'Connectez-vous pour utiliser la sauvegarde cloud',
    ru: 'Войдите для использования облачного резервного копирования',
    uk: 'Увійдіть, щоб використовувати хмарну резервну копію',
    fa: 'برای استفاده از پشتیبان ابری وارد شوید',
  );

  String get cloudBackupUploaded => _value(
    en: 'Backed up to cloud',
    es: 'Copia guardada en la nube',
    fr: 'Sauvegardé dans le cloud',
    ru: 'Резервная копия сохранена в облаке',
    uk: 'Резервну копію збережено в хмарі',
    fa: 'پشتیبان در ابر ذخیره شد',
  );

  String get cloudBackupExplanation => _value(
    en: 'Cloud backup saves your trips and settings to your account.',
    es: 'La copia en la nube guarda tus viajes y ajustes en tu cuenta.',
    fr: 'La sauvegarde cloud enregistre vos trajets et réglages sur votre compte.',
    ru: 'Облачная копия сохраняет ваши поездки и настройки в аккаунте.',
    uk: 'Хмарна копія зберігає ваші поїздки та налаштування в акаунті.',
    fa: 'پشتیبان ابری سفرها و تنظیمات شما را در حساب‌تان ذخیره می‌کند.',
  );

  String get cloudRestoreExplanation => _value(
    en: 'Restore replaces local data on this device.',
    es: 'Restaurar reemplaza los datos locales en este dispositivo.',
    fr: 'La restauration remplace les données locales sur cet appareil.',
    ru: 'Восстановление заменяет локальные данные на этом устройстве.',
    uk: 'Відновлення замінює локальні дані на цьому пристрої.',
    fa: 'بازیابی داده‌های محلی این دستگاه را جایگزین می‌کند.',
  );

  String get cloudBackupRestored => _value(
    en: 'Cloud backup restored',
    es: 'Copia en la nube restaurada',
    fr: 'Sauvegarde cloud restaurée',
    ru: 'Облачная резервная копия восстановлена',
    uk: 'Хмарну резервну копію відновлено',
    fa: 'پشتیبان ابری بازیابی شد',
  );

  String get cloudBackupFailed => _value(
    en: 'Cloud backup failed',
    es: 'Error al hacer copia en la nube',
    fr: 'Échec de la sauvegarde cloud',
    ru: 'Ошибка облачного резервного копирования',
    uk: 'Помилка хмарного резервного копіювання',
    fa: 'پشتیبان‌گیری ابری ناموفق بود',
  );

  String get cloudRestoreFailed => _value(
    en: 'Cloud restore failed',
    es: 'Error al restaurar desde la nube',
    fr: 'Échec de la restauration cloud',
    ru: 'Ошибка восстановления из облака',
    uk: 'Помилка відновлення з хмари',
    fa: 'بازیابی از ابر ناموفق بود',
  );

  String get cloudRestoreConfirmTitle => _value(
    en: 'Restore from cloud?',
    es: '¿Restaurar desde la nube?',
    fr: 'Restaurer depuis le cloud?',
    ru: 'Восстановить из облака?',
    uk: 'Відновити з хмари?',
    fa: 'از ابر بازیابی شود؟',
  );

  String get cloudRestoreConfirmMessage => _value(
    en: 'Restoring from cloud will replace all your current trips, preferences, and work mode settings.',
    es: 'Restaurar desde la nube reemplazará todos tus viajes, preferencias y configuración de modo trabajo.',
    fr: 'La restauration depuis le cloud remplacera tous vos trajets, préférences et paramètres de travail.',
    ru: 'Восстановление из облака заменит все поездки, настройки и параметры рабочего режима.',
    uk: 'Відновлення з хмари замінить усі поїздки, налаштування та параметри робочого режиму.',
    fa: 'بازیابی از ابر، تمام سفرها، تنظیمات و حالت کاری فعلی شما را جایگزین می‌کند.',
  );

  String get noCloudBackupFound => _value(
    en: 'No cloud backup found',
    es: 'No se encontró copia en la nube',
    fr: 'Aucune sauvegarde cloud trouvée',
    ru: 'Облачная резервная копия не найдена',
    uk: 'Хмарна резервна копія не знайдена',
    fa: 'پشتیبان ابری یافت نشد',
  );

  // ─── Privacy & Data ───────────────────────────────────────────────────────

  String get privacyAndData => _value(
    en: 'Privacy & Data',
    es: 'Privacidad y datos',
    fr: 'Confidentialité et données',
    ru: 'Конфиденциальность и данные',
    uk: 'Конфіденційність і дані',
    fa: 'حریم خصوصی و داده‌ها',
  );

  String get tripsStoredLocally => _value(
    en: 'Trips are stored locally on this device.',
    es: 'Los viajes se almacenan localmente en este dispositivo.',
    fr: 'Les trajets sont stockés localement sur cet appareil.',
    ru: 'Поездки хранятся локально на этом устройстве.',
    uk: 'Поїздки зберігаються локально на цьому пристрої.',
    fa: 'سفرها به صورت محلی در این دستگاه ذخیره می‌شوند.',
  );

  String get cloudBackupWhenSignedIn => _value(
    en: 'Signed-in Pro users get an automatic daily backup attempt while the app is running or when they return to it. An internet connection is required; a backup is not guaranteed every day.',
    es: 'Con la sesión iniciada y Pro activo, se intenta una copia diaria automática mientras la app está funcionando o al volver a ella. Se necesita internet; no se garantiza una copia cada día.',
    fr: "Avec Pro et une session ouverte, une sauvegarde quotidienne est tentée automatiquement pendant que l'application fonctionne ou à votre retour. Internet est nécessaire ; une sauvegarde chaque jour n'est pas garantie.",
    ru: 'Для вошедших пользователей Pro приложение пытается создать ежедневную копию во время работы или при возвращении в него. Нужен интернет; резервная копия каждый день не гарантируется.',
    uk: 'Для користувачів Pro, які ввійшли в акаунт, додаток намагається створити щоденну копію під час роботи або при поверненні до нього. Потрібен інтернет; копія щодня не гарантується.',
    fa: 'برای کاربران Pro که وارد حساب شده‌اند، هنگام اجرای برنامه یا بازگشت به آن، پشتیبان روزانه به‌صورت خودکار تلاش می‌شود. اتصال اینترنت لازم است؛ پشتیبان در هر روز تضمین نمی‌شود.',
  );

  String get locationUsageExplanation => _value(
    en: 'Location is used only for trip tracking and address suggestions.',
    es: 'La ubicación se usa solo para el seguimiento de viajes y sugerencias de dirección.',
    fr: "La localisation est utilisée uniquement pour le suivi des trajets et les suggestions d'adresse.",
    ru: 'Геолокация используется только для отслеживания поездок и подсказок адресов.',
    uk: 'Геолокація використовується лише для відстеження поїздок та підказок адрес.',
    fa: 'موقعیت مکانی فقط برای ردیابی سفر و پیشنهاد آدرس استفاده می‌شود.',
  );

  String get foregroundTrackingExplanation => _value(
    en: 'Tracking can continue while the screen is off. Depending on your device and permissions, the system may show a notification or location indicator.',
    es: 'El seguimiento puede continuar con la pantalla apagada. Según el dispositivo y los permisos, el sistema puede mostrar una notificación o un indicador de ubicación.',
    fr: "Le suivi peut continuer écran éteint. Selon votre appareil et les autorisations, le système peut afficher une notification ou un indicateur de localisation.",
    ru: 'Отслеживание может продолжаться при выключенном экране. В зависимости от устройства и разрешений система может показывать уведомление или индикатор геолокации.',
    uk: 'Відстеження може тривати з вимкненим екраном. Залежно від пристрою й дозволів система може показувати сповіщення або індикатор геолокації.',
    fa: 'ردیابی می‌تواند با صفحه خاموش ادامه یابد. بسته به دستگاه و مجوزها، سیستم ممکن است اعلان یا نشانگر موقعیت مکانی نمایش دهد.',
  );

  // ─── Legal ────────────────────────────────────────────────────────────────

  String get privacyPolicy => _value(
    en: 'Privacy Policy',
    es: 'Política de privacidad',
    fr: 'Politique de confidentialité',
    ru: 'Политика конфиденциальности',
    uk: 'Політика конфіденційності',
    fa: 'سیاست حریم خصوصی',
  );

  String get termsOfService => _value(
    en: 'Terms of Service',
    es: 'Términos del servicio',
    fr: "Conditions d'utilisation",
    ru: 'Условия использования',
    uk: 'Умови використання',
    fa: 'شرایط استفاده',
  );

  String get legalConsentNotice => _value(
    en: 'By signing in, creating an account or continuing without one, you agree to the Terms of Service and confirm that you have read the Privacy Policy.',
    es: 'Al iniciar sesión, crear una cuenta o continuar sin cuenta, aceptas los Términos del servicio y confirmas que has leído la Política de privacidad.',
    fr: "En vous connectant, en créant un compte ou en continuant sans compte, vous acceptez les Conditions d'utilisation et confirmez avoir lu la Politique de confidentialité.",
    ru: 'Входя в аккаунт, создавая его или продолжая без аккаунта, вы принимаете Условия использования и подтверждаете, что ознакомились с Политикой конфиденциальности.',
    uk: 'Входячи в акаунт, створюючи його або продовжуючи без акаунту, ви приймаєте Умови використання й підтверджуєте, що ознайомилися з Політикою конфіденційності.',
    fa: 'با ورود، ساختن حساب یا ادامه بدون حساب، شرایط استفاده را می‌پذیرید و تأیید می‌کنید که سیاست حریم خصوصی را خوانده‌اید.',
  );

  String get openSourceLicenses => _value(
    en: 'Open-source licenses',
    es: 'Licencias de código abierto',
    fr: 'Licences open source',
    ru: 'Лицензии открытого ПО',
    uk: 'Ліцензії відкритого ПЗ',
    fa: 'مجوزهای متن‌باز',
  );

  String get couldNotOpenLink => _value(
    en: 'Could not open the link. Address:',
    es: 'No se pudo abrir el enlace. Dirección:',
    fr: "Impossible d'ouvrir le lien. Adresse :",
    ru: 'Не удалось открыть ссылку. Адрес:',
    uk: 'Не вдалося відкрити посилання. Адреса:',
    fa: 'پیوند باز نشد. نشانی:',
  );

  // Shown before the system location prompt. Explain background collection
  // without promising continued tracking after the OS terminates the app.
  String get locationDisclosureTitle => _value(
    en: 'How MarV Route uses location',
    es: 'Cómo usa MarV Route la ubicación',
    fr: 'Comment MarV Route utilise la localisation',
    ru: 'Как MarV Route использует геолокацию',
    uk: 'Як MarV Route використовує геолокацію',
    fa: 'MarV Route چگونه از موقعیت مکانی استفاده می‌کند',
  );

  String get locationDisclosureBody => _value(
    en: 'MarV Route collects location data to record your trips and measure their distance while trip tracking or automatic trip detection is on, including in the background or with the screen locked. Depending on your device and permissions, the system may show a notification or location indicator. Detailed GPS routes are stored on this device; cloud backups include trip start and end locations. Location data is never used for advertising.',
    es: 'MarV Route recopila datos de ubicación para registrar tus viajes y medir su distancia mientras el seguimiento o la detección automática estén activados, incluso en segundo plano o con la pantalla bloqueada. Según el dispositivo y los permisos, el sistema puede mostrar una notificación o un indicador de ubicación. Las rutas GPS detalladas se guardan en este dispositivo; las copias en la nube incluyen los lugares de inicio y fin. La ubicación nunca se usa para publicidad.',
    fr: "MarV Route recueille des données de localisation pour enregistrer vos trajets et mesurer leur distance lorsque le suivi ou la détection automatique est activé, y compris en arrière-plan ou écran verrouillé. Selon votre appareil et les autorisations, le système peut afficher une notification ou un indicateur de localisation. Les itinéraires GPS détaillés sont stockés sur cet appareil ; les sauvegardes cloud incluent les lieux de départ et d'arrivée. La localisation ne sert jamais à la publicité.",
    ru: 'MarV Route собирает данные геолокации для записи поездок и измерения расстояния, пока включено отслеживание или автоопределение, в том числе в фоне и с заблокированным экраном. В зависимости от устройства и разрешений система может показывать уведомление или индикатор геолокации. Подробные GPS-маршруты хранятся на этом устройстве; облачные копии включают места начала и конца поездок. Геолокация не используется для рекламы.',
    uk: 'MarV Route збирає дані геолокації для запису поїздок і вимірювання відстані, поки ввімкнено відстеження або автоматичне виявлення, зокрема у фоні чи із заблокованим екраном. Залежно від пристрою й дозволів система може показувати сповіщення або індикатор геолокації. Детальні GPS-маршрути зберігаються на цьому пристрої; хмарні копії містять місця початку й завершення поїздок. Геолокація не використовується для реклами.',
    fa: 'MarV Route هنگام روشن بودن ردیابی یا تشخیص خودکار، داده‌های موقعیت را برای ثبت سفر و اندازه‌گیری مسافت جمع‌آوری می‌کند، از جمله در پس‌زمینه یا با صفحه قفل‌شده. بسته به دستگاه و مجوزها، سیستم ممکن است اعلان یا نشانگر موقعیت نمایش دهد. مسیرهای دقیق GPS روی این دستگاه ذخیره می‌شوند؛ پشتیبان ابری شامل محل آغاز و پایان سفرها است. موقعیت مکانی برای تبلیغات استفاده نمی‌شود.',
  );

  String get notNow => _value(
    en: 'Not now',
    es: 'Ahora no',
    fr: 'Plus tard',
    ru: 'Не сейчас',
    uk: 'Не зараз',
    fa: 'حالا نه',
  );

  String get continueAction => _value(
    en: 'Continue',
    es: 'Continuar',
    fr: 'Continuer',
    ru: 'Продолжить',
    uk: 'Продовжити',
    fa: 'ادامه',
  );

  // ─── Internal ─────────────────────────────────────────────────────────────

  // ─── Tracking Diagnostics ────────────────────────────────────────────────

  String get trackingDiagnostics => _value(
    en: 'Permission check',
    es: 'Revisión de permisos',
    fr: 'Vérification des autorisations',
    ru: 'Проверка разрешений',
    uk: 'Перевірка дозволів',
    fa: 'بررسی اجازه‌ها',
  );

  String get trackingDiagnosticsSubtitle => _value(
    en: 'GPS, notifications, and battery checks',
    es: 'GPS, notificaciones y batería',
    fr: 'GPS, notifications et batterie',
    ru: 'GPS, уведомления и батарея',
    uk: 'GPS, сповіщення та батарея',
    fa: 'GPS، اعلان‌ها و باتری',
  );

  String get phoneReadiness => _value(
    en: 'Phone readiness',
    es: 'Estado del teléfono',
    fr: 'État du téléphone',
    ru: 'Готовность телефона',
    uk: 'Готовність телефону',
    fa: 'آمادگی تلفن',
  );

  String get locationServices => _value(
    en: 'Location services',
    es: 'Servicios de ubicación',
    fr: 'Services de localisation',
    ru: 'Службы геолокации',
    uk: 'Служби геолокації',
    fa: 'خدمات مکان‌یابی',
  );

  String get locationPermission => _value(
    en: 'Location permission',
    es: 'Permiso de ubicación',
    fr: 'Autorisation de localisation',
    ru: 'Разрешение геолокации',
    uk: 'Дозвіл геолокації',
    fa: 'اجازه مکان‌یابی',
  );

  String get tripSavedNotifications => _value(
    en: 'Trip saved notifications',
    es: 'Notificaciones de viaje guardado',
    fr: 'Notifications de trajet enregistré',
    ru: 'Уведомления о сохранении поездки',
    uk: 'Сповіщення про збережену поїздку',
    fa: 'اعلان‌های ذخیره سفر',
  );

  String get batteryOptimization => _value(
    en: 'Battery optimization',
    es: 'Optimización de batería',
    fr: 'Optimisation de la batterie',
    ru: 'Оптимизация батареи',
    uk: 'Оптимізація батареї',
    fa: 'بهینه‌سازی باتری',
  );

  String get liveTrackingState => _value(
    en: 'Live tracking state',
    es: 'Estado de seguimiento',
    fr: 'État du suivi en direct',
    ru: 'Состояние отслеживания',
    uk: 'Стан відстеження',
    fa: 'وضعیت ردیابی زنده',
  );

  String get manualTracking => _value(
    en: 'Manual tracking',
    es: 'Seguimiento manual',
    fr: 'Suivi manuel',
    ru: 'Ручное отслеживание',
    uk: 'Ручне відстеження',
    fa: 'ردیابی دستی',
  );

  String get lastGpsFix => _value(
    en: 'Last GPS fix',
    es: 'Última señal GPS',
    fr: 'Dernier point GPS',
    ru: 'Последняя точка GPS',
    uk: 'Остання точка GPS',
    fa: 'آخرین موقعیت GPS',
  );

  String get refreshDiagnostics => _value(
    en: 'Refresh checks',
    es: 'Actualizar revisión',
    fr: 'Actualiser les vérifications',
    ru: 'Обновить проверку',
    uk: 'Оновити перевірку',
    fa: 'به‌روزرسانی بررسی‌ها',
  );

  String get allow => _value(
    en: 'Allow',
    es: 'Permitir',
    fr: 'Autoriser',
    ru: 'Разрешить',
    uk: 'Дозволити',
    fa: 'اجازه دادن',
  );

  String get sendTestNotification => _value(
    en: 'Send test notification',
    es: 'Enviar notificación de prueba',
    fr: 'Envoyer une notification test',
    ru: 'Отправить тестовое уведомление',
    uk: 'Надіслати тестове сповіщення',
    fa: 'ارسال اعلان آزمایشی',
  );

  String get testNotificationBody => _value(
    en: 'Notifications are working.',
    es: 'Las notificaciones funcionan.',
    fr: 'Les notifications fonctionnent.',
    ru: 'Уведомления работают.',
    uk: 'Сповіщення працюють.',
    fa: 'اعلان‌ها کار می‌کنند.',
  );

  String get testNotificationSent => _value(
    en: 'Test notification sent.',
    es: 'Notificación de prueba enviada.',
    fr: 'Notification test envoyée.',
    ru: 'Тестовое уведомление отправлено.',
    uk: 'Тестове сповіщення надіслано.',
    fa: 'اعلان آزمایشی ارسال شد.',
  );

  String get notificationTestHint => _value(
    en: 'If nothing appears, enable notifications for MarV Route in your device settings.',
    es: 'Si no aparece nada, activa las notificaciones de MarV Route en los ajustes del dispositivo.',
    fr: "Si rien n'apparaît, activez les notifications de MarV Route dans les réglages de l'appareil.",
    ru: 'Если ничего не появилось, включите уведомления MarV Route в настройках устройства.',
    uk: 'Якщо нічого не зʼявилося, увімкніть сповіщення MarV Route в налаштуваннях пристрою.',
    fa: 'اگر چیزی نمایش داده نشد، اعلان‌های MarV Route را در تنظیمات دستگاه فعال کنید.',
  );

  String get trackingSetupWarningTitle => _value(
    en: 'Tracking setup needs attention',
    es: 'Revisa la configuración de seguimiento',
    fr: 'Le suivi demande une vérification',
    ru: 'Нужно проверить настройки отслеживания',
    uk: 'Потрібно перевірити налаштування відстеження',
    fa: 'تنظیمات ردیابی نیاز به توجه دارد',
  );

  String get trackingSetupWarningBody => _value(
    en: 'Notifications or battery settings may limit trip alerts and background tracking.',
    es: 'Las notificaciones o la batería pueden limitar las alertas y el seguimiento en segundo plano.',
    fr: 'Les notifications ou la batterie peuvent limiter les alertes et le suivi en arrière-plan.',
    ru: 'Уведомления или батарея могут ограничивать оповещения и фоновое отслеживание.',
    uk: 'Сповіщення або налаштування батареї можуть обмежувати попередження та фонове відстеження.',
    fa: 'اعلان‌ها یا تنظیمات باتری ممکن است هشدارهای سفر و ردیابی پس‌زمینه را محدود کند.',
  );

  String get checkPermissions => _value(
    en: 'Check permissions',
    es: 'Revisar permisos',
    fr: 'Vérifier les autorisations',
    ru: 'Проверить разрешения',
    uk: 'Перевірити дозволи',
    fa: 'بررسی اجازه‌ها',
  );

  String get open => _value(
    en: 'Open',
    es: 'Abrir',
    fr: 'Ouvrir',
    ru: 'Открыть',
    uk: 'Відкрити',
    fa: 'باز کردن',
  );

  String get ok =>
      _value(en: 'OK', es: 'OK', fr: 'OK', ru: 'OK', uk: 'OK', fa: 'تأیید');

  String get needsAttention => _value(
    en: 'Needs attention',
    es: 'Requiere atención',
    fr: 'À vérifier',
    ru: 'Требует внимания',
    uk: 'Потребує уваги',
    fa: 'نیاز به توجه دارد',
  );

  String get unknown => _value(
    en: 'Unknown',
    es: 'Desconocido',
    fr: 'Inconnu',
    ru: 'Неизвестно',
    uk: 'Невідомо',
    fa: 'نامشخص',
  );

  String get unrestricted => _value(
    en: 'Unrestricted',
    es: 'Sin restricciones',
    fr: 'Sans restriction',
    ru: 'Без ограничений',
    uk: 'Без обмежень',
    fa: 'بدون محدودیت',
  );

  String get noPointYet => _value(
    en: 'No point yet',
    es: 'Aún no hay punto',
    fr: 'Aucun point pour le moment',
    ru: 'Точки пока нет',
    uk: 'Точки ще немає',
    fa: 'هنوز نقطه‌ای نیست',
  );

  String get tracking => _value(
    en: 'tracking',
    es: 'rastreando',
    fr: 'suivi actif',
    ru: 'отслеживается',
    uk: 'відстежується',
    fa: 'در حال ردیابی',
  );

  String get notTrackingStatus => _value(
    en: 'not tracking',
    es: 'sin seguimiento',
    fr: 'pas de suivi',
    ru: 'не отслеживается',
    uk: 'не відстежується',
    fa: 'ردیابی نمی‌شود',
  );

  String get alwaysPermission => _value(
    en: 'Always',
    es: 'Siempre',
    fr: 'Toujours',
    ru: 'Всегда',
    uk: 'Завжди',
    fa: 'همیشه',
  );

  String get whileInUsePermission => _value(
    en: 'While in use',
    es: 'Mientras se usa',
    fr: 'Pendant l’utilisation',
    ru: 'При использовании',
    uk: 'Під час використання',
    fa: 'هنگام استفاده',
  );

  String get denied => _value(
    en: 'Denied',
    es: 'Denegado',
    fr: 'Refusé',
    ru: 'Запрещено',
    uk: 'Заборонено',
    fa: 'رد شده',
  );

  String get deniedForever => _value(
    en: 'Denied forever',
    es: 'Denegado permanentemente',
    fr: 'Refusé définitivement',
    ru: 'Запрещено навсегда',
    uk: 'Заборонено назавжди',
    fa: 'برای همیشه رد شده',
  );

  String gpsError(Object error) => _value(
    en: 'GPS error: $error',
    es: 'Error de GPS: $error',
    fr: 'Erreur GPS : $error',
    ru: 'Ошибка GPS: $error',
    uk: 'Помилка GPS: $error',
    fa: 'خطای GPS: $error',
  );

  // ─── Trip Purpose Templates ──────────────────────────────────────────────

  String get purposeDelivery => _value(
    en: 'Delivery',
    es: 'Entrega',
    fr: 'Livraison',
    ru: 'Доставка',
    uk: 'Доставка',
    fa: 'تحویل',
  );

  String get purposeClientVisit => _value(
    en: 'Client visit',
    es: 'Visita a cliente',
    fr: 'Visite client',
    ru: 'Визит к клиенту',
    uk: 'Візит до клієнта',
    fa: 'دیدار با مشتری',
  );

  String get purposeSupplies => _value(
    en: 'Supplies',
    es: 'Suministros',
    fr: 'Fournitures',
    ru: 'Закупки',
    uk: 'Закупівлі',
    fa: 'تدارکات',
  );

  String get purposeAirport => _value(
    en: 'Airport',
    es: 'Aeropuerto',
    fr: 'Aéroport',
    ru: 'Аэропорт',
    uk: 'Аеропорт',
    fa: 'فرودگاه',
  );

  String get purposeMaintenance => _value(
    en: 'Maintenance',
    es: 'Mantenimiento',
    fr: 'Entretien',
    ru: 'Обслуживание',
    uk: 'Обслуговування',
    fa: 'نگهداری',
  );

  String get purposeOther => _value(
    en: 'Other',
    es: 'Otro',
    fr: 'Autre',
    ru: 'Другое',
    uk: 'Інше',
    fa: 'سایر',
  );

  String get businessTrip => _value(
    en: 'Business trip',
    es: 'Viaje de trabajo',
    fr: 'Trajet professionnel',
    ru: 'Рабочая поездка',
    uk: 'Робоча поїздка',
    fa: 'سفر کاری',
  );

  String platformBusinessTrip(String platform) => _value(
    en: '$platform business trip',
    es: 'Viaje de trabajo de $platform',
    fr: 'Trajet professionnel $platform',
    ru: 'Рабочая поездка $platform',
    uk: 'Робоча поїздка $platform',
    fa: 'سفر کاری $platform',
  );

  // ─── Trip Tracking Quality ───────────────────────────────────────────────

  String get trackingQuality => _value(
    en: 'Tracking quality',
    es: 'Calidad del seguimiento',
    fr: 'Qualité du suivi',
    ru: 'Качество отслеживания',
    uk: 'Якість відстеження',
    fa: 'کیفیت ردیابی',
  );

  String get trackingQualityGood => _value(
    en: 'Good GPS quality',
    es: 'Buena calidad de GPS',
    fr: 'Bonne qualité GPS',
    ru: 'Хорошее качество GPS',
    uk: 'Хороша якість GPS',
    fa: 'کیفیت GPS خوب است',
  );

  String get trackingQualityFair => _value(
    en: 'Fair GPS quality',
    es: 'Calidad de GPS aceptable',
    fr: 'Qualité GPS moyenne',
    ru: 'Среднее качество GPS',
    uk: 'Середня якість GPS',
    fa: 'کیفیت GPS متوسط است',
  );

  String get trackingQualityPoor => _value(
    en: 'GPS needs attention',
    es: 'El GPS requiere atención',
    fr: 'Le GPS nécessite une vérification',
    ru: 'GPS требует внимания',
    uk: 'GPS потребує уваги',
    fa: 'GPS نیاز به توجه دارد',
  );

  String get trackingQualityGap => _value(
    en: 'GPS gaps detected',
    es: 'Se detectaron pausas de GPS',
    fr: 'Écarts GPS détectés',
    ru: 'Обнаружены разрывы GPS',
    uk: 'Виявлено розриви GPS',
    fa: 'فاصله‌های GPS شناسایی شد',
  );

  String get rawGpsPoints => _value(
    en: 'Raw GPS points',
    es: 'Puntos GPS sin procesar',
    fr: 'Points GPS bruts',
    ru: 'Сырые GPS-точки',
    uk: 'Сирі GPS-точки',
    fa: 'نقاط خام GPS',
  );

  String get acceptedGpsPoints => _value(
    en: 'Accepted points',
    es: 'Puntos aceptados',
    fr: 'Points acceptés',
    ru: 'Принятые точки',
    uk: 'Прийняті точки',
    fa: 'نقاط پذیرفته‌شده',
  );

  String get droppedGpsPoints => _value(
    en: 'Dropped points',
    es: 'Puntos descartados',
    fr: 'Points rejetés',
    ru: 'Отклонённые точки',
    uk: 'Відхилені точки',
    fa: 'نقاط حذف‌شده',
  );

  String get averageGpsAccuracy => _value(
    en: 'Average accuracy',
    es: 'Precisión promedio',
    fr: 'Précision moyenne',
    ru: 'Средняя точность',
    uk: 'Середня точність',
    fa: 'دقت میانگین',
  );

  String get maxGpsGap => _value(
    en: 'Largest GPS gap',
    es: 'Mayor pausa de GPS',
    fr: 'Plus grand écart GPS',
    ru: 'Самый большой разрыв GPS',
    uk: 'Найбільша пауза GPS',
    fa: 'بزرگ‌ترین فاصله GPS',
  );

  String get trackingDuration => _value(
    en: 'Tracking duration',
    es: 'Duración del seguimiento',
    fr: 'Durée du suivi',
    ru: 'Длительность отслеживания',
    uk: 'Тривалість відстеження',
    fa: 'مدت ردیابی',
  );

  String get tripSavedAutomatically => _value(
    en: 'Saved automatically from movement detection.',
    es: 'Guardado automáticamente por detección de movimiento.',
    fr: 'Enregistré automatiquement par détection de mouvement.',
    ru: 'Сохранено автоматически по движению.',
    uk: 'Збережено автоматично за рухом.',
    fa: 'با تشخیص حرکت به‌صورت خودکار ذخیره شد.',
  );

  String get stoppedAfterIdle => _value(
    en: 'Auto detection stops a trip after 3 minutes without movement.',
    es: 'La detección automática detiene el viaje tras 3 minutos sin movimiento.',
    fr: 'La détection automatique arrête le trajet après 3 minutes sans mouvement.',
    ru: 'Автообнаружение завершает поездку после 3 минут без движения.',
    uk: 'Автовиявлення завершує поїздку після 3 хвилин без руху.',
    fa: 'تشخیص خودکار پس از ۳ دقیقه بدون حرکت سفر را متوقف می‌کند.',
  );

  String get routeMayBeShortHint => _value(
    en: 'Large GPS gaps can make the map draw straight lines and undercount distance.',
    es: 'Las pausas grandes de GPS pueden dibujar líneas rectas y reducir la distancia.',
    fr: 'De grands écarts GPS peuvent tracer des lignes droites et sous-estimer la distance.',
    ru: 'Большие разрывы GPS могут рисовать прямые линии и занижать пробег.',
    uk: 'Великі паузи GPS можуть малювати прямі лінії та занижувати пробіг.',
    fa: 'فاصله‌های بزرگ GPS می‌تواند مسیر را خط مستقیم نشان دهد و مسافت را کمتر حساب کند.',
  );

  String get distanceCalculationHint => _value(
    en: 'Small parked drift is ignored when calculating distance.',
    es: 'El pequeño movimiento del GPS al estar estacionado no se cuenta.',
    fr: 'Les petites dérives GPS à l’arrêt ne sont pas comptées.',
    ru: 'Небольшой GPS-дрейф на стоянке не учитывается.',
    uk: 'Малий GPS-дрейф під час стоянки не рахується.',
    fa: 'لرزش کوچک GPS هنگام توقف در مسافت حساب نمی‌شود.',
  );

  String get backgroundTrackingChecklist => _value(
    en: 'For best background tracking, keep location allowed and battery unrestricted.',
    es: 'Para mejor seguimiento en segundo plano, permite ubicación y quita restricciones de batería.',
    fr: 'Pour un meilleur suivi en arrière-plan, autorisez la localisation et retirez les restrictions batterie.',
    ru: 'Для фонового отслеживания разрешите геолокацию и снимите ограничения батареи.',
    uk: 'Для кращого фонового відстеження дозвольте геолокацію та зніміть обмеження батареї.',
    fa: 'برای ردیابی بهتر در پس‌زمینه، مکان‌یابی را فعال و محدودیت باتری را بردارید.',
  );

  String get ready => _value(
    en: 'Ready',
    es: 'Listo',
    fr: 'Prêt',
    ru: 'Готово',
    uk: 'Готово',
    fa: 'آماده',
  );

  String get fixNow => _value(
    en: 'Fix now',
    es: 'Corregir ahora',
    fr: 'Corriger',
    ru: 'Исправить',
    uk: 'Виправити',
    fa: 'اکنون اصلاح کنید',
  );

  String get actionNeeded => _value(
    en: 'Action needed',
    es: 'Requiere acción',
    fr: 'Action requise',
    ru: 'Требуется действие',
    uk: 'Потрібна дія',
    fa: 'اقدام لازم است',
  );

  String get trackingReliabilityMode => _value(
    en: 'Tracking Reliability Mode',
    es: 'Modo de seguimiento fiable',
    fr: 'Mode de suivi fiable',
    ru: 'Режим надёжного отслеживания',
    uk: 'Режим надійного відстеження',
    fa: 'حالت ردیابی قابل اعتماد',
  );

  String get readyForScreenOffTracking => _value(
    en: 'Ready for screen-off tracking',
    es: 'Listo para rastrear con la pantalla apagada',
    fr: 'Prêt pour le suivi écran éteint',
    ru: 'Готово к отслеживанию с выключенным экраном',
    uk: 'Готово до відстеження з вимкненим екраном',
    fa: 'آماده برای ردیابی با صفحه خاموش',
  );

  String get screenOffTrackingRisk => _value(
    en: 'Screen-off tracking may have gaps',
    es: 'El seguimiento con pantalla apagada puede tener pausas',
    fr: 'Le suivi écran éteint peut avoir des écarts',
    ru: 'При выключенном экране возможны разрывы',
    uk: 'При вимкненому екрані можливі розриви',
    fa: 'ردیابی با صفحه خاموش ممکن است فاصله داشته باشد',
  );

  String get reliabilityModeExplanation => _value(
    en: 'This checks the settings that most often cause missing GPS points while the screen is off.',
    es: 'Esto revisa los ajustes que más suelen causar pérdida de puntos GPS con la pantalla apagada.',
    fr: 'Cela vérifie les réglages qui causent le plus souvent des points GPS manquants écran éteint.',
    ru: 'Здесь проверяются настройки, которые чаще всего вызывают пропуски GPS при выключенном экране.',
    uk: 'Тут перевіряються налаштування, які найчастіше спричиняють пропуски GPS при вимкненому екрані.',
    fa: 'این بخش تنظیماتی را بررسی می‌کند که بیشتر باعث حذف نقاط GPS هنگام خاموش بودن صفحه می‌شوند.',
  );

  String get reliabilityChecklist => _value(
    en: 'Reliability checklist',
    es: 'Lista de fiabilidad',
    fr: 'Liste de fiabilité',
    ru: 'Проверка надёжности',
    uk: 'Перевірка надійності',
    fa: 'فهرست اطمینان',
  );

  String get requiredForScreenOffTracking => _value(
    en: 'Required for screen-off tracking',
    es: 'Necesario para rastrear con pantalla apagada',
    fr: 'Nécessaire pour le suivi écran éteint',
    ru: 'Нужно для отслеживания с выключенным экраном',
    uk: 'Потрібно для відстеження з вимкненим екраном',
    fa: 'برای ردیابی با صفحه خاموش لازم است',
  );

  String get recommendedForTripAlerts => _value(
    en: 'Recommended for trip saved alerts',
    es: 'Recomendado para alertas de viaje guardado',
    fr: 'Recommandé pour les alertes de trajet enregistré',
    ru: 'Рекомендуется для уведомлений о поездках',
    uk: 'Рекомендовано для сповіщень про поїздки',
    fa: 'برای اعلان‌های ذخیره سفر توصیه می‌شود',
  );

  String get likelyCause => _value(
    en: 'Likely cause',
    es: 'Causa probable',
    fr: 'Cause probable',
    ru: 'Вероятная причина',
    uk: 'Ймовірна причина',
    fa: 'علت احتمالی',
  );

  // Shown on iPhone and Android alike, so it names neither.
  String get likelyCauseGpsGap => _value(
    en: 'The system likely paused location updates while the screen was off or battery optimization limited the app.',
    es: 'Probablemente el sistema pausó la ubicación con la pantalla apagada o la batería limitó la app.',
    fr: 'Le système a probablement mis la localisation en pause écran éteint ou la batterie a limité l’app.',
    ru: 'Система, вероятно, приостановила геолокацию при выключенном экране или батарея ограничила приложение.',
    uk: 'Система, ймовірно, призупинила геолокацію при вимкненому екрані або батарея обмежила додаток.',
    fa: 'احتمالاً سیستم هنگام خاموش بودن صفحه مکان‌یابی را متوقف کرده یا بهینه‌سازی باتری برنامه را محدود کرده است.',
  );

  String get likelyCausePoorAccuracy => _value(
    en: 'The GPS signal was weak. Open sky usually improves accuracy.',
    es: 'La señal GPS fue débil. Cielo abierto suele mejorar la precisión.',
    fr: 'Le signal GPS était faible. Le ciel dégagé améliore souvent la précision.',
    ru: 'Сигнал GPS был слабым. На открытом месте точность обычно лучше.',
    uk: 'Сигнал GPS був слабким. На відкритому місці точність зазвичай краща.',
    fa: 'سیگنال GPS ضعیف بود. فضای باز معمولاً دقت را بهتر می‌کند.',
  );

  String get setupChecklist => _value(
    en: 'Setup checklist',
    es: 'Lista de configuración',
    fr: 'Liste de configuration',
    ru: 'Список настройки',
    uk: 'Список налаштування',
    fa: 'فهرست راه‌اندازی',
  );

  String get checklistChooseCountry => _value(
    en: 'Choose country',
    es: 'Elegir país',
    fr: 'Choisir le pays',
    ru: 'Выбрать страну',
    uk: 'Обрати країну',
    fa: 'انتخاب کشور',
  );

  String get checklistAddVehicle => _value(
    en: 'Add vehicle',
    es: 'Agregar vehículo',
    fr: 'Ajouter un véhicule',
    ru: 'Добавить авто',
    uk: 'Додати авто',
    fa: 'افزودن خودرو',
  );

  String get checklistEnableAutoDetection => _value(
    en: 'Enable auto detection',
    es: 'Activar detección automática',
    fr: 'Activer la détection automatique',
    ru: 'Включить автообнаружение',
    uk: 'Увімкнути авто-виявлення',
    fa: 'فعال کردن تشخیص خودکار',
  );

  String get checklistAddWorkShift => _value(
    en: 'Add work shift',
    es: 'Agregar turno de trabajo',
    fr: 'Ajouter un créneau de travail',
    ru: 'Добавить рабочую смену',
    uk: 'Додати робочу зміну',
    fa: 'افزودن شیفت کاری',
  );

  String get checklistCloudBackup => _value(
    en: 'Make cloud backup',
    es: 'Crear copia en la nube',
    fr: 'Faire une sauvegarde cloud',
    ru: 'Сделать облачную копию',
    uk: 'Зробити cloud backup',
    fa: 'ایجاد پشتیبان ابری',
  );

  String get weeklyOdometerReminder => _value(
    en: 'Weekly odometer check',
    es: 'Revisión semanal del odómetro',
    fr: 'Vérification hebdomadaire du compteur',
    ru: 'Еженедельная проверка одометра',
    uk: 'Щотижнева перевірка одометра',
    fa: 'بررسی هفتگی کیلومترشمار',
  );

  String get weeklyOdometerReminderMessage => _value(
    en: 'Enter the current odometer reading so oil and brake pad reminders stay accurate.',
    es: 'Ingresa el odómetro actual para mantener precisos los recordatorios de aceite y frenos.',
    fr: 'Saisissez le kilométrage actuel pour garder les rappels huile et freins précis.',
    ru: 'Введите текущий одометр, чтобы напоминания о масле и колодках были точными.',
    uk: 'Введіть поточний показник одометра, щоб нагадування про масло та колодки були точними.',
    fa: 'عدد فعلی کیلومترشمار را وارد کنید تا یادآوری روغن و لنت ترمز دقیق بماند.',
  );

  String get updateOdometer => _value(
    en: 'Update odometer',
    es: 'Actualizar odómetro',
    fr: 'Mettre à jour le compteur',
    ru: 'Обновить одометр',
    uk: 'Оновити одометр',
    fa: 'به‌روزرسانی کیلومترشمار',
  );

  String get odometerUpdated => _value(
    en: 'Odometer updated',
    es: 'Odómetro actualizado',
    fr: 'Compteur mis à jour',
    ru: 'Одометр обновлён',
    uk: 'Одометр оновлено',
    fa: 'کیلومترشمار به‌روزرسانی شد',
  );

  String get quickReview => _value(
    en: 'Quick review',
    es: 'Revisión rápida',
    fr: 'Vérification rapide',
    ru: 'Быстрая проверка',
    uk: 'Швидка перевірка',
    fa: 'بررسی سریع',
  );

  String get allPendingTripsReviewed => _value(
    en: 'All pending trips reviewed',
    es: 'Todos los viajes pendientes fueron revisados',
    fr: 'Tous les trajets en attente ont été vérifiés',
    ru: 'Все поездки на проверку проверены',
    uk: 'Усі очікувані поїздки перевірено',
    fa: 'همه سفرهای منتظر بررسی شدند',
  );

  String suggestedPlatform(String platform) => _value(
    en: 'Suggested: $platform',
    es: 'Sugerido: $platform',
    fr: 'Suggéré : $platform',
    ru: 'Предложено: $platform',
    uk: 'Пропозиція: $platform',
    fa: 'پیشنهاد: $platform',
  );

  String usePlatform(String platform) => _value(
    en: 'Use $platform',
    es: 'Usar $platform',
    fr: 'Utiliser $platform',
    ru: 'Использовать $platform',
    uk: 'Використати $platform',
    fa: 'استفاده از $platform',
  );

  String get mergeWithPreviousTrip => _value(
    en: 'Merge with previous trip',
    es: 'Unir con el viaje anterior',
    fr: 'Fusionner avec le trajet précédent',
    ru: 'Объединить с предыдущей поездкой',
    uk: 'Об’єднати з попередньою поїздкою',
    fa: 'ادغام با سفر قبلی',
  );

  String get mergeWithNextTrip => _value(
    en: 'Merge with next trip',
    es: 'Unir con el viaje siguiente',
    fr: 'Fusionner avec le trajet suivant',
    ru: 'Объединить со следующей поездкой',
    uk: 'Об’єднати з наступною поїздкою',
    fa: 'ادغام با سفر بعدی',
  );

  String get tripSegmentsMerged => _value(
    en: 'Trip segments merged',
    es: 'Segmentos del viaje unidos',
    fr: 'Segments du trajet fusionnés',
    ru: 'Сегменты поездки объединены',
    uk: 'Сегменти поїздки об’єднано',
    fa: 'بخش‌های سفر ادغام شدند',
  );

  String get whatNeedsAttention => _value(
    en: 'What needs attention',
    es: 'Qué requiere atención',
    fr: 'Éléments à vérifier',
    ru: 'Что требует внимания',
    uk: 'Що потребує уваги',
    fa: 'چه چیزی نیاز به توجه دارد',
  );

  String detectedTripsNeedReview(int count) => _value(
    en: '$count detected trips need review',
    es: '$count viajes detectados requieren revisión',
    fr: '$count trajets détectés sont à vérifier',
    ru: '$count обнаруженных поездок требуют проверки',
    uk: '$count авто-виявлених поїздок потребують перевірки',
    fa: '$count سفر شناسایی‌شده نیاز به بررسی دارد',
  );

  String tripsHaveGpsIssues(int count) => _value(
    en: '$count trips have GPS gaps or weak accuracy',
    es: '$count viajes tienen pausas de GPS o baja precisión',
    fr: '$count trajets ont des coupures GPS ou une faible précision',
    ru: '$count поездок имеют пробелы GPS или низкую точность',
    uk: '$count поїздок мають GPS-паузи або слабку точність',
    fa: '$count سفر دارای وقفه GPS یا دقت ضعیف است',
  );

  String get taxReportTemplates => _value(
    en: 'Tax report templates',
    es: 'Plantillas de informes fiscales',
    fr: 'Modèles de rapports fiscaux',
    ru: 'Шаблоны налоговых отчётов',
    uk: 'Шаблони податкових звітів',
    fa: 'قالب‌های گزارش مالیاتی',
  );

  String get mileageSummary => _value(
    en: 'Mileage summary',
    es: 'Resumen de millaje',
    fr: 'Résumé du kilométrage',
    ru: 'Сводка пробега',
    uk: 'Зведення пробігу',
    fa: 'خلاصه مسافت',
  );

  String businessMileage(String distance) => _value(
    en: '$distance business mileage',
    es: '$distance de millaje de trabajo',
    fr: '$distance de kilométrage professionnel',
    ru: '$distance рабочего пробега',
    uk: '$distance робочого пробігу',
    fa: '$distance مسافت کاری',
  );

  String get platformBreakdownReport => _value(
    en: 'Platform breakdown',
    es: 'Desglose por plataforma',
    fr: 'Répartition par plateforme',
    ru: 'Разбивка по платформам',
    uk: 'Розбивка за платформами',
    fa: 'تفکیک بر اساس پلتفرم',
  );

  // ─── Help hints ───────────────────────────────────────────────────────────

  /// Screen-reader label for a "?" button, e.g. "Help: Reports".
  String helpFor(String title) => _value(
    en: 'Help: $title',
    es: 'Ayuda: $title',
    fr: 'Aide : $title',
    ru: 'Пояснение: $title',
    uk: 'Пояснення: $title',
    fa: 'راهنما: $title',
  );

  String get close => _value(
    en: 'Close',
    es: 'Cerrar',
    fr: 'Fermer',
    ru: 'Закрыть',
    uk: 'Закрити',
    fa: 'بستن',
  );

  /// Lead-in before a help example, punctuation included.
  String get helpExampleLead => _value(
    en: 'For example: ',
    es: 'Por ejemplo: ',
    fr: 'Par exemple : ',
    ru: 'Например: ',
    uk: 'Наприклад: ',
    fa: 'مثال: ',
  );

  // ─── Report charts ────────────────────────────────────────────────────────

  String get platformOverview => _value(
    en: 'Platform overview',
    es: 'Resumen por plataforma',
    fr: 'Aperçu par plateforme',
    ru: 'Обзор по платформам',
    uk: 'Огляд за платформами',
    fa: 'نمای کلی پلتفرم‌ها',
  );

  String get periodWeek => _value(
    en: 'Week',
    es: 'Semana',
    fr: 'Semaine',
    ru: 'Неделя',
    uk: 'Тиждень',
    fa: 'هفته',
  );

  String get periodMonth => _value(
    en: 'Month',
    es: 'Mes',
    fr: 'Mois',
    ru: 'Месяц',
    uk: 'Місяць',
    fa: 'ماه',
  );

  String get periodAllTime => _value(
    en: 'All time',
    es: 'Todo',
    fr: 'Tout',
    ru: 'Всё время',
    uk: 'Весь час',
    fa: 'همه زمان‌ها',
  );

  String get tripShareByPlatform => _value(
    en: 'Share of trips',
    es: 'Reparto de viajes',
    fr: 'Répartition des trajets',
    ru: 'Доля поездок',
    uk: 'Частка поїздок',
    fa: 'سهم سفرها',
  );

  String get expensesByType => _value(
    en: 'Expenses by type',
    es: 'Gastos por tipo',
    fr: 'Dépenses par type',
    ru: 'Расходы по видам',
    uk: 'Витрати за видами',
    fa: 'هزینه‌ها بر اساس نوع',
  );

  String expensesTotal(String amount) => _value(
    en: 'Total: $amount',
    es: 'Total: $amount',
    fr: 'Total : $amount',
    ru: 'Всего: $amount',
    uk: 'Разом: $amount',
    fa: 'مجموع: $amount',
  );

  String get otherWork => _value(
    en: 'Other work',
    es: 'Otro trabajo',
    fr: 'Autre travail',
    ru: 'Другая работа',
    uk: 'Інша робота',
    fa: 'کار دیگر',
  );

  String get personalTrips => _value(
    en: 'Personal',
    es: 'Personales',
    fr: 'Personnels',
    ru: 'Личные',
    uk: 'Особисті',
    fa: 'شخصی',
  );

  /// The word for "trip" in the grammatical form [count] needs, without the
  /// number — e.g. under a large total in the centre of a chart.
  String tripCountWord(int count) => _value(
    en: count == 1 ? 'trip' : 'trips',
    es: count == 1 ? 'viaje' : 'viajes',
    fr: count <= 1 ? 'trajet' : 'trajets',
    ru: _slavicPlural(count, 'поездка', 'поездки', 'поездок'),
    uk: _slavicPlural(count, 'поїздка', 'поїздки', 'поїздок'),
    fa: 'سفر',
  );

  String tripCount(int count) => '$count ${tripCountWord(count)}';

  String get chartsEmptyMessage => _value(
    en: 'Add your first trip — the split by platform will appear here.',
    es: 'Añade tu primer viaje: aquí verás el reparto por plataforma.',
    fr: 'Ajoutez votre premier trajet : la répartition par plateforme apparaîtra ici.',
    ru: 'Добавьте первую поездку — и здесь появится распределение по платформам.',
    uk: 'Додайте першу поїздку — і тут зʼявиться розподіл за платформами.',
    fa: 'اولین سفر خود را اضافه کنید — تفکیک بر اساس پلتفرم اینجا نمایش داده می‌شود.',
  );

  String get noTripsInPeriod => _value(
    en: 'No trips in this period',
    es: 'No hay viajes en este periodo',
    fr: 'Aucun trajet sur cette période',
    ru: 'За этот период поездок нет',
    uk: 'За цей період поїздок немає',
    fa: 'در این بازه سفری نیست',
  );

  String get showAllTime => _value(
    en: 'Show all time',
    es: 'Ver todo',
    fr: 'Voir tout',
    ru: 'Показать всё время',
    uk: 'Показати весь час',
    fa: 'نمایش همه زمان‌ها',
  );

  String get noExpensesInPeriod => _value(
    en: 'No expenses in this period',
    es: 'No hay gastos en este periodo',
    fr: 'Aucune dépense sur cette période',
    ru: 'За этот период расходов нет',
    uk: 'За цей період витрат немає',
    fa: 'در این بازه هزینه‌ای نیست',
  );

  String get createReport => _value(
    en: 'Create report',
    es: 'Crear informe',
    fr: 'Créer un rapport',
    ru: 'Создать отчёт',
    uk: 'Створити звіт',
    fa: 'ایجاد گزارش',
  );

  /// Ukrainian and Russian pick the noun form from the last digits:
  /// 1 поїздка, 2–4 поїздки, 5–20 поїздок, 21 поїздка, 22 поїздки…
  static String _slavicPlural(int n, String one, String few, String many) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  String platformCount(int count) => _value(
    en: '$count platforms',
    es: '$count plataformas',
    fr: '$count plateformes',
    ru: '$count платформ',
    uk: '$count платформ',
    fa: '$count پلتفرم',
  );

  String get rawTripLog => _value(
    en: 'Raw trip log',
    es: 'Registro completo de viajes',
    fr: 'Journal brut des trajets',
    ru: 'Полный журнал поездок',
    uk: 'Повний журнал поїздок',
    fa: 'ثبت خام سفرها',
  );

  String tripsAsCsv(int count) => _value(
    en: '$count trips as CSV',
    es: '$count viajes como CSV',
    fr: '$count trajets en CSV',
    ru: '$count поездок в CSV',
    uk: '$count поїздок у CSV',
    fa: '$count سفر به صورت CSV',
  );

  String get tripQualityManual => _value(
    en: 'Manual',
    es: 'Manual',
    fr: 'Manuel',
    ru: 'Вручную',
    uk: 'Вручну',
    fa: 'دستی',
  );

  String get tripQualityManualDetail => _value(
    en: 'No GPS quality diagnostics.',
    es: 'Sin diagnóstico de calidad GPS.',
    fr: 'Aucun diagnostic de qualité GPS.',
    ru: 'Нет диагностики качества GPS.',
    uk: 'Немає діагностики якості GPS.',
    fa: 'عیب‌یابی کیفیت GPS وجود ندارد.',
  );

  String get tripQualityGpsGaps => _value(
    en: 'GPS gaps',
    es: 'Pausas GPS',
    fr: 'Coupures GPS',
    ru: 'Пробелы GPS',
    uk: 'GPS-паузи',
    fa: 'وقفه‌های GPS',
  );

  String get tripQualityGpsGapsDetail => _value(
    en: 'Large GPS pauses may undercount mileage.',
    es: 'Las pausas grandes de GPS pueden reducir el millaje calculado.',
    fr: 'De grandes coupures GPS peuvent sous-estimer la distance.',
    ru: 'Большие паузы GPS могут занижать пробег.',
    uk: 'Великі GPS-паузи можуть занижувати пробіг.',
    fa: 'وقفه‌های زیاد GPS ممکن است مسافت را کم حساب کند.',
  );

  String get tripQualityLowGps => _value(
    en: 'Low GPS',
    es: 'GPS bajo',
    fr: 'GPS faible',
    ru: 'Слабый GPS',
    uk: 'Слабкий GPS',
    fa: 'GPS ضعیف',
  );

  String get tripQualityLowGpsDetail => _value(
    en: 'Average GPS accuracy was weak.',
    es: 'La precisión media del GPS fue baja.',
    fr: 'La précision GPS moyenne était faible.',
    ru: 'Средняя точность GPS была низкой.',
    uk: 'Середня точність GPS була слабкою.',
    fa: 'دقت میانگین GPS ضعیف بود.',
  );

  String get tripQualityGpsGood => _value(
    en: 'GPS good',
    es: 'GPS bueno',
    fr: 'GPS bon',
    ru: 'GPS хороший',
    uk: 'GPS добрий',
    fa: 'GPS خوب',
  );

  String get tripQualityGpsGoodDetail => _value(
    en: 'Mileage quality looks healthy.',
    es: 'La calidad del millaje se ve bien.',
    fr: 'La qualité du kilométrage semble bonne.',
    ru: 'Качество пробега выглядит хорошим.',
    uk: 'Якість пробігу виглядає нормальною.',
    fa: 'کیفیت مسافت خوب به نظر می‌رسد.',
  );

  String get authEmailAlreadyInUse => _value(
    en: 'This email is already registered. Try signing in.',
    es: 'Este correo ya está registrado. Intenta iniciar sesión.',
    fr: 'Cet e-mail est déjà enregistré. Essayez de vous connecter.',
    ru: 'Этот адрес уже зарегистрирован. Попробуйте войти.',
    uk: 'Цю електронну адресу вже зареєстровано. Спробуйте увійти.',
    fa: 'این ایمیل قبلاً ثبت شده است. وارد شوید.',
  );

  String get authInvalidEmail => _value(
    en: 'Please enter a valid email address.',
    es: 'Ingresa una dirección de correo válida.',
    fr: 'Saisissez une adresse e-mail valide.',
    ru: 'Введите действительный адрес электронной почты.',
    uk: 'Введіть дійсну електронну адресу.',
    fa: 'لطفاً یک ایمیل معتبر وارد کنید.',
  );

  String get authWeakPassword => _value(
    en: 'Password is too weak. Use at least 6 characters.',
    es: 'La contraseña es demasiado débil. Usa al menos 6 caracteres.',
    fr: 'Le mot de passe est trop faible. Utilisez au moins 6 caractères.',
    ru: 'Пароль слишком слабый. Используйте минимум 6 символов.',
    uk: 'Пароль занадто слабкий. Використайте щонайменше 6 символів.',
    fa: 'رمز عبور خیلی ضعیف است. حداقل از ۶ نویسه استفاده کنید.',
  );

  String get authWrongPassword => _value(
    en: 'Incorrect password.',
    es: 'Contraseña incorrecta.',
    fr: 'Mot de passe incorrect.',
    ru: 'Неверный пароль.',
    uk: 'Неправильний пароль.',
    fa: 'رمز عبور نادرست است.',
  );

  String get authUserNotFound => _value(
    en: 'No account found with this email.',
    es: 'No se encontró una cuenta con este correo.',
    fr: 'Aucun compte trouvé avec cet e-mail.',
    ru: 'Аккаунт с этим адресом не найден.',
    uk: 'Обліковий запис із цією адресою не знайдено.',
    fa: 'هیچ حسابی با این ایمیل پیدا نشد.',
  );

  String get networkErrorCheckConnection => _value(
    en: 'Network error. Check your internet connection.',
    es: 'Error de red. Revisa tu conexión a internet.',
    fr: 'Erreur réseau. Vérifiez votre connexion internet.',
    ru: 'Ошибка сети. Проверьте подключение к интернету.',
    uk: 'Помилка мережі. Перевірте підключення до інтернету.',
    fa: 'خطای شبکه. اتصال اینترنت خود را بررسی کنید.',
  );

  String get authTooManyRequests => _value(
    en: 'Too many attempts. Try again later.',
    es: 'Demasiados intentos. Inténtalo más tarde.',
    fr: 'Trop de tentatives. Réessayez plus tard.',
    ru: 'Слишком много попыток. Попробуйте позже.',
    uk: 'Забагато спроб. Спробуйте пізніше.',
    fa: 'تلاش‌های زیادی انجام شد. بعداً دوباره امتحان کنید.',
  );

  String get authOperationNotAllowed => _value(
    en: 'Email/password sign-in is not enabled.',
    es: 'El inicio con correo y contraseña no está habilitado.',
    fr: 'La connexion par e-mail/mot de passe n’est pas activée.',
    ru: 'Вход по email/паролю не включён.',
    uk: 'Вхід через email/пароль не ввімкнено.',
    fa: 'ورود با ایمیل/رمز عبور فعال نیست.',
  );

  String get authSignInMethodUnavailable => _value(
    en: 'This sign-in method is not available right now.',
    es: 'Este método de inicio de sesión no está disponible ahora.',
    fr: 'Cette méthode de connexion n’est pas disponible pour le moment.',
    ru: 'Этот способ входа сейчас недоступен.',
    uk: 'Цей спосіб входу зараз недоступний.',
    fa: 'این روش ورود اکنون در دسترس نیست.',
  );

  String get authenticationFailedTryAgain => _value(
    en: 'Authentication failed. Please try again.',
    es: 'Autenticación fallida. Inténtalo de nuevo.',
    fr: 'Échec de l’authentification. Veuillez réessayer.',
    ru: 'Ошибка аутентификации. Попробуйте снова.',
    uk: 'Помилка автентифікації. Спробуйте ще раз.',
    fa: 'احراز هویت ناموفق بود. دوباره تلاش کنید.',
  );

  String get cloudBackupFailedTryAgain => _value(
    en: 'Cloud backup failed. Please try again.',
    es: 'La copia en la nube falló. Inténtalo de nuevo.',
    fr: 'La sauvegarde cloud a échoué. Veuillez réessayer.',
    ru: 'Не удалось создать облачную копию. Попробуйте снова.',
    uk: 'Не вдалося створити хмарну резервну копію. Спробуйте ще раз.',
    fa: 'پشتیبان‌گیری ابری ناموفق بود. دوباره تلاش کنید.',
  );

  String get cloudRestoreFailedTryAgain => _value(
    en: 'Cloud restore failed. Please try again.',
    es: 'La restauración desde la nube falló. Inténtalo de nuevo.',
    fr: 'La restauration cloud a échoué. Veuillez réessayer.',
    ru: 'Не удалось восстановить из облака. Попробуйте снова.',
    uk: 'Не вдалося відновити з хмари. Спробуйте ще раз.',
    fa: 'بازیابی ابری ناموفق بود. دوباره تلاش کنید.',
  );

  String get cloudBackupPermissionDenied => _value(
    en: 'Cloud backup permission denied. Please sign in again.',
    es: 'Permiso de copia en la nube denegado. Inicia sesión de nuevo.',
    fr: 'Autorisation de sauvegarde cloud refusée. Reconnectez-vous.',
    ru: 'Доступ к облачной копии запрещён. Войдите снова.',
    uk: 'Доступ до хмарної резервної копії заборонено. Увійдіть знову.',
    fa: 'مجوز پشتیبان‌گیری ابری رد شد. دوباره وارد شوید.',
  );

  String get fuelLog => _value(
    en: 'Fuel Log',
    es: 'Registro de combustible',
    fr: 'Journal carburant',
    ru: 'Журнал топлива',
    uk: 'Журнал пального',
    fa: 'ثبت سوخت',
  );

  String get fuelSummary => _value(
    en: 'Fuel summary',
    es: 'Resumen de combustible',
    fr: 'Résumé carburant',
    ru: 'Сводка топлива',
    uk: 'Підсумок пального',
    fa: 'خلاصه سوخت',
  );

  String get fuelCost => _value(
    en: 'Fuel cost',
    es: 'Costo de combustible',
    fr: 'Coût du carburant',
    ru: 'Стоимость топлива',
    uk: 'Вартість пального',
    fa: 'هزینه سوخت',
  );

  String get addFuel => _value(
    en: 'Add Fuel',
    es: 'Agregar combustible',
    fr: 'Ajouter du carburant',
    ru: 'Добавить топливо',
    uk: 'Додати пальне',
    fa: 'افزودن سوخت',
  );

  String get editFuel => _value(
    en: 'Edit Fuel',
    es: 'Editar combustible',
    fr: 'Modifier le carburant',
    ru: 'Редактировать топливо',
    uk: 'Редагувати пальне',
    fa: 'ویرایش سوخت',
  );

  String get fuelAmount => _value(
    en: 'Fuel amount',
    es: 'Cantidad de combustible',
    fr: 'Quantité de carburant',
    ru: 'Количество топлива',
    uk: 'Кількість пального',
    fa: 'مقدار سوخت',
  );

  String get averageFuelPrice => _value(
    en: 'Average fuel price',
    es: 'Precio promedio del combustible',
    fr: 'Prix moyen du carburant',
    ru: 'Средняя цена топлива',
    uk: 'Середня ціна пального',
    fa: 'میانگین قیمت سوخت',
  );

  String get costPerMile => _value(
    en: 'Cost per mile',
    es: 'Costo por milla',
    fr: 'Coût par mile',
    ru: 'Стоимость за милю',
    uk: 'Вартість за милю',
    fa: 'هزینه در هر مایل',
  );

  String get costPerKm => _value(
    en: 'Cost per km',
    es: 'Costo por km',
    fr: 'Coût par km',
    ru: 'Стоимость за км',
    uk: 'Вартість за км',
    fa: 'هزینه در هر کیلومتر',
  );

  String get perGallon => _value(
    en: 'per gallon',
    es: 'por galón',
    fr: 'par gallon',
    ru: 'за галлон',
    uk: 'за галон',
    fa: 'در هر گالن',
  );

  String get perLiter => _value(
    en: 'per liter',
    es: 'por litro',
    fr: 'par litre',
    ru: 'за литр',
    uk: 'за літр',
    fa: 'در هر لیتر',
  );

  String get notAvailable => _value(
    en: 'N/A',
    es: 'N/D',
    fr: 'N/D',
    ru: 'Н/Д',
    uk: 'Н/Д',
    fa: 'ناموجود',
  );

  String get gallons =>
      _value(en: 'gal', es: 'gal', fr: 'gal', ru: 'гал', uk: 'гал', fa: 'گالن');

  String get liters =>
      _value(en: 'L', es: 'L', fr: 'L', ru: 'л', uk: 'л', fa: 'لیتر');

  String get totalCost => _value(
    en: 'Total cost',
    es: 'Costo total',
    fr: 'Coût total',
    ru: 'Общая стоимость',
    uk: 'Загальна вартість',
    fa: 'هزینه کل',
  );

  String get stationName => _value(
    en: 'Station name',
    es: 'Nombre de la gasolinera',
    fr: 'Nom de la station',
    ru: 'Название заправки',
    uk: 'Назва заправки',
    fa: 'نام پمپ بنزین',
  );

  String get fuelEntrySaved => _value(
    en: 'Fuel entry saved',
    es: 'Registro de combustible guardado',
    fr: 'Entrée carburant enregistrée',
    ru: 'Запись о топливе сохранена',
    uk: 'Запис про пальне збережено',
    fa: 'ثبت سوخت ذخیره شد',
  );

  String get fuelEntryDeleted => _value(
    en: 'Fuel entry deleted',
    es: 'Registro de combustible eliminado',
    fr: 'Entrée carburant supprimée',
    ru: 'Запись о топливе удалена',
    uk: 'Запис про пальне видалено',
    fa: 'ثبت سوخت حذف شد',
  );

  String get fuelAmountMustBePositive => _value(
    en: 'Fuel amount must be greater than 0',
    es: 'La cantidad de combustible debe ser mayor que 0',
    fr: 'La quantité de carburant doit être supérieure à 0',
    ru: 'Количество топлива должно быть больше 0',
    uk: 'Кількість пального має бути більшою за 0',
    fa: 'مقدار سوخت باید بیشتر از ۰ باشد',
  );

  String get totalCostCannotBeNegative => _value(
    en: 'Total cost cannot be negative',
    es: 'El costo total no puede ser negativo',
    fr: 'Le coût total ne peut pas être négatif',
    ru: 'Общая стоимость не может быть отрицательной',
    uk: 'Загальна вартість не може бути від’ємною',
    fa: 'هزینه کل نمی‌تواند منفی باشد',
  );

  String get noFuelEntries => _value(
    en: 'No fuel entries yet',
    es: 'Aún no hay registros de combustible',
    fr: 'Aucune entrée carburant pour le moment',
    ru: 'Записей о топливе пока нет',
    uk: 'Записів про пальне ще немає',
    fa: 'هنوز ثبت سوختی وجود ندارد',
  );

  String get deleteFuelEntry => _value(
    en: 'Delete fuel entry',
    es: 'Eliminar registro de combustible',
    fr: 'Supprimer l’entrée carburant',
    ru: 'Удалить запись о топливе',
    uk: 'Видалити запис про пальне',
    fa: 'حذف ثبت سوخت',
  );

  String get deleteFuelEntryConfirm => _value(
    en: 'Delete this fuel purchase?',
    es: '¿Eliminar esta compra de combustible?',
    fr: 'Supprimer cet achat de carburant ?',
    ru: 'Удалить эту покупку топлива?',
    uk: 'Видалити цю покупку пального?',
    fa: 'این خرید سوخت حذف شود؟',
  );

  String get date => _value(
    en: 'Date',
    es: 'Fecha',
    fr: 'Date',
    ru: 'Дата',
    uk: 'Дата',
    fa: 'تاریخ',
  );

  String get odometer => _value(
    en: 'Odometer',
    es: 'Odómetro',
    fr: 'Compteur',
    ru: 'Одометр',
    uk: 'Одометр',
    fa: 'کیلومترشمار',
  );

  String get saving => _value(
    en: 'Saving...',
    es: 'Guardando...',
    fr: 'Enregistrement...',
    ru: 'Сохранение...',
    uk: 'Збереження...',
    fa: 'در حال ذخیره...',
  );

  String _value({
    required String en,
    required String es,
    required String fr,
    required String ru,
    required String uk,
    required String fa,
  }) {
    switch (currentLanguage) {
      case AppLanguage.english:
        return en;
      case AppLanguage.spanish:
        return es;
      case AppLanguage.french:
        return fr;
      case AppLanguage.russian:
        return ru;
      case AppLanguage.ukrainian:
        return uk;
      case AppLanguage.dari:
        return fa;
    }
  }
}

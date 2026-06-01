// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Planly';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get undo => 'Undo';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get paid => 'Paid';

  @override
  String get total => 'Total';

  @override
  String get urgent => 'Urgent';

  @override
  String loadFailed(String error) {
    return 'Failed to load: $error';
  }

  @override
  String excelExportFailed(String error) {
    return 'Failed to export Excel: $error';
  }

  @override
  String get tabTasks => 'Tasks';

  @override
  String get tabFinance => 'Finance';

  @override
  String get tabGroups => 'Groups';

  @override
  String get tabSettings => 'Settings';

  @override
  String get groupsEmpty => 'No groups yet.\nTap + to create a new group.';

  @override
  String urgentItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String unpaidColon(String amount) {
    return 'Unpaid: $amount';
  }

  @override
  String get groupDuplicated => 'Group duplicated';

  @override
  String get deleteGroupTitle => 'Delete group?';

  @override
  String deleteGroupMessage(String title) {
    return 'Group \"$title\" and all of its items will be permanently deleted.';
  }

  @override
  String get greetingMorning => 'Good morning ☀️';

  @override
  String get greetingAfternoon => 'Good afternoon 🌤️';

  @override
  String get greetingEvening => 'Good evening 🌅';

  @override
  String get greetingNight => 'Good night 🌙';

  @override
  String get groupNotFound => 'Group not found.';

  @override
  String get exportGroupTooltip => 'Export group';

  @override
  String get exportText => 'Export as text';

  @override
  String get exportExcel => 'Export to Excel';

  @override
  String get editGroupTooltip => 'Edit group';

  @override
  String exportShareSubject(String title) {
    return 'Export $title';
  }

  @override
  String itemDeleted(String name) {
    return '\"$name\" deleted';
  }

  @override
  String get itemsEmpty => 'No items yet.\nTap + to add an item.';

  @override
  String get newGroup => 'New Group';

  @override
  String get editGroup => 'Edit Group';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get groupNameHint => 'e.g. Monthly Groceries';

  @override
  String get groupNameRequired => 'Group name is required';

  @override
  String get labelColor => 'Label color';

  @override
  String get newItem => 'New Item';

  @override
  String get editItem => 'Edit Item';

  @override
  String get itemNameLabel => 'Item name';

  @override
  String get itemNameHint => 'e.g. 5kg Rice';

  @override
  String get itemNameRequired => 'Item name is required';

  @override
  String get costLabel => 'Cost (optional)';

  @override
  String get costHelper => 'Leave empty if the cost is unknown';

  @override
  String get pickDueDateHelp => 'Select due date';

  @override
  String get reminder => 'Reminder';

  @override
  String get dueDateLabel => 'Due date (optional)';

  @override
  String get notSet => 'Not set';

  @override
  String get clearDateTooltip => 'Clear date';

  @override
  String get remindH7Title => 'Remind 7 days before';

  @override
  String get remindH7Subtitle => '7 days before';

  @override
  String get remindH3Title => 'Remind 3 days before';

  @override
  String get remindH3Subtitle => '3 days before';

  @override
  String get remindH1Title => 'Remind 1 day before';

  @override
  String get remindH1Subtitle => 'One day before';

  @override
  String get remindH0Title => 'Remind on due day';

  @override
  String get remindH0Subtitle => 'On the due date';

  @override
  String get priority => 'Priority';

  @override
  String get priorityNone => 'Not urgent';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get paymentProofPhoto => 'Payment proof photo';

  @override
  String get addPhoto => 'Add Photo';

  @override
  String get removePhotoTooltip => 'Remove photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get financeTitle => 'Finance';

  @override
  String get summaryPerGroup => 'Summary per group';

  @override
  String get grandTotal => 'Grand total';

  @override
  String urgentItemsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count urgent items',
      one: '1 urgent item',
    );
    return '$_temp0';
  }

  @override
  String itemsPaidProgress(int paid, int total) {
    return '$paid/$total items paid';
  }

  @override
  String unpaidAmount(String amount) {
    return 'Unpaid $amount';
  }

  @override
  String get financeEmpty =>
      'No groups yet.\nCreate a group to see the financial summary.';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get filterAll => 'All';

  @override
  String get filterUrgent => 'Urgent';

  @override
  String get filterDueSoon => 'Due Soon';

  @override
  String get filterUnpaid => 'Unpaid';

  @override
  String get tasksEmptyAll => 'No tasks.\nEverything is paid 🎉';

  @override
  String get tasksEmptyUrgent => 'No urgent items.';

  @override
  String get tasksEmptyDueSoon => 'No items with a due date.';

  @override
  String get tasksEmptyUnpaid => 'No unpaid items.';

  @override
  String get totalUnpaid => 'Total unpaid';

  @override
  String itemMarkedPaid(String name) {
    return '\"$name\" marked as paid';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionDisplay => 'Display';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get language => 'Language';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get enableNotifications => 'Enable notifications';

  @override
  String get reminderHour => 'Reminder time on due day';

  @override
  String get sectionData => 'Data';

  @override
  String get exportAllExcel => 'Export all groups to Excel';

  @override
  String get deleteAllData => 'Delete all data';

  @override
  String get sectionAbout => 'About';

  @override
  String get appNameLabel => 'App name';

  @override
  String get version => 'Version';

  @override
  String get developer => 'Developer';

  @override
  String get license => 'License';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get sectionOther => 'Other';

  @override
  String get reportBug => 'Report a bug';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get comingSoonPlayStore => 'Coming soon to the Play Store';

  @override
  String get noDataToExport => 'No data to export yet';

  @override
  String get exportAllShareText => 'Export all Planly groups';

  @override
  String get deleteAllTitle => 'Delete all data?';

  @override
  String get deleteAllMessage =>
      'Are you sure you want to delete all groups and items?';

  @override
  String get cannotBeUndoneTitle => 'Cannot be undone';

  @override
  String get deleteAllConfirmMessage =>
      'All data will be permanently deleted and cannot be undone. Continue?';

  @override
  String get allDataDeleted => 'All data has been deleted';

  @override
  String cannotOpenUrl(String url) {
    return 'Cannot open $url';
  }

  @override
  String get privacyPolicyBody =>
      'Planly is designed with privacy as the top priority.\n\n- All data is stored locally on your device\n- No internet connection is required\n- No account or login is needed\n- The developer has no access to your data\n- No ads or activity tracking\n- Camera permission is used only for payment proof photos\n- Notification permission is only for due-date reminders\n\nThe source code of this app is open and can be inspected at github.com/anandabint/planly';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Precision Calibration Management'**
  String get appTagline;

  /// No description provided for @loginIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee ID / Email'**
  String get loginIdentifierLabel;

  /// No description provided for @loginIdentifierHint.
  ///
  /// In en, this message translates to:
  /// **'SDK-0001 or name@pt-sidik.com'**
  String get loginIdentifierHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordLink;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccount;

  /// No description provided for @loginRegisterLink.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get loginRegisterLink;

  /// No description provided for @loginIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Employee ID or email is required.'**
  String get loginIdentifierRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Please try again.'**
  String get errorNoConnection;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your technician profile'**
  String get registerSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Andi Pratama'**
  String get nameHint;

  /// No description provided for @employeeIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get employeeIdLabel;

  /// No description provided for @departmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get departmentLabel;

  /// No description provided for @departmentHint.
  ///
  /// In en, this message translates to:
  /// **'Select department'**
  String get departmentHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@pt-sidik.com'**
  String get emailHint;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHelper;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerSubmit;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @registerLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get registerLoginLink;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get nameRequired;

  /// No description provided for @employeeIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Employee ID is required.'**
  String get employeeIdRequired;

  /// No description provided for @departmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a department.'**
  String get departmentRequired;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format.'**
  String get emailInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @registerSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration submitted'**
  String get registerSuccessTitle;

  /// No description provided for @registerSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is still awaiting admin approval. You can\'t sign in until an admin approves it and assigns your role.\n\nContact an admin if you don\'t hear back for a while.'**
  String get registerSuccessBody;

  /// No description provided for @registerSuccessDismiss.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get registerSuccessDismiss;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email, then set a new password'**
  String get forgotSubtitle;

  /// No description provided for @forgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you used to register. If it matches, you can create a new password right here.'**
  String get forgotBody;

  /// No description provided for @forgotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get forgotSubmit;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @resetNewPassTitle.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get resetNewPassTitle;

  /// No description provided for @resetNewPassSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new password for {email}'**
  String resetNewPassSubtitle(String email);

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get passwordMismatch;

  /// No description provided for @resetSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get resetSubmit;

  /// No description provided for @resetDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get resetDoneTitle;

  /// No description provided for @resetDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated. Sign in with your new password now.'**
  String get resetDoneBody;

  /// No description provided for @backToLoginCaps.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLoginCaps;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get navEquipment;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @dashGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,'**
  String get dashGreeting;

  /// No description provided for @dashTotalDevices.
  ///
  /// In en, this message translates to:
  /// **'Total devices'**
  String get dashTotalDevices;

  /// No description provided for @dashOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dashOverdue;

  /// No description provided for @dashPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get dashPendingApproval;

  /// No description provided for @dashCalibrationDraft.
  ///
  /// In en, this message translates to:
  /// **'Calibration drafts'**
  String get dashCalibrationDraft;

  /// No description provided for @dashCertsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Certificates this month'**
  String get dashCertsThisMonth;

  /// No description provided for @dashLabScope.
  ///
  /// In en, this message translates to:
  /// **'Lab-wide'**
  String get dashLabScope;

  /// No description provided for @dashTotalCerts.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get dashTotalCerts;

  /// No description provided for @dashCertsThisMonthSub.
  ///
  /// In en, this message translates to:
  /// **'{count} this month'**
  String dashCertsThisMonthSub(int count);

  /// No description provided for @dashCalibrationMine.
  ///
  /// In en, this message translates to:
  /// **'My calibrations'**
  String get dashCalibrationMine;

  /// No description provided for @dashCalibrationLab.
  ///
  /// In en, this message translates to:
  /// **'Lab calibrations'**
  String get dashCalibrationLab;

  /// No description provided for @dashTrendUp.
  ///
  /// In en, this message translates to:
  /// **'{count} more completed than last period'**
  String dashTrendUp(int count);

  /// No description provided for @dashTrendDown.
  ///
  /// In en, this message translates to:
  /// **'{count} fewer completed than last period'**
  String dashTrendDown(int count);

  /// No description provided for @dashTrendFlat.
  ///
  /// In en, this message translates to:
  /// **'Same as last period'**
  String get dashTrendFlat;

  /// No description provided for @dashQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashQuickActions;

  /// No description provided for @dashStartCalibration.
  ///
  /// In en, this message translates to:
  /// **'Start calibration'**
  String get dashStartCalibration;

  /// No description provided for @dashAddDevice.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get dashAddDevice;

  /// No description provided for @dashRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dashRetry;

  /// No description provided for @dashSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get dashSessionExpired;

  /// No description provided for @dashLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the dashboard.'**
  String get dashLoadFailed;

  /// No description provided for @dashOverdueWarning.
  ///
  /// In en, this message translates to:
  /// **'{count} device(s) past their calibration due date. Measurements from overdue devices can\'t be relied upon.'**
  String dashOverdueWarning(int count);

  /// No description provided for @dashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get dashEmptyTitle;

  /// No description provided for @dashEmptyBodyInput.
  ///
  /// In en, this message translates to:
  /// **'No devices registered yet. Start by adding your first measuring device.'**
  String get dashEmptyBodyInput;

  /// No description provided for @dashEmptyBodyReadonly.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to show yet.'**
  String get dashEmptyBodyReadonly;

  /// No description provided for @snackCalibInputSoon.
  ///
  /// In en, this message translates to:
  /// **'Calibration input is planned for week 4.'**
  String get snackCalibInputSoon;

  /// No description provided for @profAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get profAccountInfo;

  /// No description provided for @profRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profRoleLabel;

  /// No description provided for @profChangePhotoSheet.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profChangePhotoSheet;

  /// No description provided for @profChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get profChooseGallery;

  /// No description provided for @profTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get profTakePhoto;

  /// No description provided for @profRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profRemovePhoto;

  /// No description provided for @profPhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated.'**
  String get profPhotoUpdated;

  /// No description provided for @profPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed.'**
  String get profPhotoRemoved;

  /// No description provided for @profPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t pick the photo. Try again.'**
  String get profPhotoFailed;

  /// No description provided for @profAdminMenu.
  ///
  /// In en, this message translates to:
  /// **'Admin Menu'**
  String get profAdminMenu;

  /// No description provided for @profUserManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get profUserManagement;

  /// No description provided for @profUserManagementSub.
  ///
  /// In en, this message translates to:
  /// **'Planned for phase 3'**
  String get profUserManagementSub;

  /// No description provided for @profOrgData.
  ///
  /// In en, this message translates to:
  /// **'Organization Data'**
  String get profOrgData;

  /// No description provided for @profOrgDataSub.
  ///
  /// In en, this message translates to:
  /// **'Name, address & accreditation no. printed on certificates'**
  String get profOrgDataSub;

  /// No description provided for @profTandaTangan.
  ///
  /// In en, this message translates to:
  /// **'Certificate Signature'**
  String get profTandaTangan;

  /// No description provided for @profTandaTanganSub.
  ///
  /// In en, this message translates to:
  /// **'Signature printed on issued certificates'**
  String get profTandaTanganSub;

  /// No description provided for @profCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get profCustomers;

  /// No description provided for @profCustomersSub.
  ///
  /// In en, this message translates to:
  /// **'Manage the lab\'s customer list'**
  String get profCustomersSub;

  /// No description provided for @profStandards.
  ///
  /// In en, this message translates to:
  /// **'Reference Standards'**
  String get profStandards;

  /// No description provided for @profStandardsSub.
  ///
  /// In en, this message translates to:
  /// **'Manage the lab\'s reference/standard equipment'**
  String get profStandardsSub;

  /// No description provided for @profPreferensi.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profPreferensi;

  /// No description provided for @profTema.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profTema;

  /// No description provided for @profTemaTerang.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profTemaTerang;

  /// No description provided for @profTemaGelap.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profTemaGelap;

  /// No description provided for @profTemaSistem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get profTemaSistem;

  /// No description provided for @profBahasa.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profBahasa;

  /// No description provided for @rumusTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration Formulas'**
  String get rumusTitle;

  /// No description provided for @rumusKetBatasan.
  ///
  /// In en, this message translates to:
  /// **'What you can change here are the parameters and versions — the calculation itself lives in the program and is not edited from the app. Every change becomes a new version so past results stay explainable.'**
  String get rumusKetBatasan;

  /// No description provided for @rumusKosong.
  ///
  /// In en, this message translates to:
  /// **'No formulas recorded yet.'**
  String get rumusKosong;

  /// No description provided for @rumusCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get rumusCobaLagi;

  /// No description provided for @rumusVersiBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Version {nomor} in effect'**
  String rumusVersiBerlaku(int nomor);

  /// No description provided for @rumusTanpaVersiBerlaku.
  ///
  /// In en, this message translates to:
  /// **'No version in effect'**
  String get rumusTanpaVersiBerlaku;

  /// No description provided for @rumusJumlahVersi.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} version(s)'**
  String rumusJumlahVersi(int jumlah);

  /// No description provided for @rumusVersiKe.
  ///
  /// In en, this message translates to:
  /// **'Version {nomor}'**
  String rumusVersiKe(int nomor);

  /// No description provided for @rumusStatusAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get rumusStatusAktif;

  /// No description provided for @rumusStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get rumusStatusDraft;

  /// No description provided for @rumusStatusArsip.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get rumusStatusArsip;

  /// No description provided for @rumusBerlakuSejak.
  ///
  /// In en, this message translates to:
  /// **'In effect since {mulai}'**
  String rumusBerlakuSejak(String mulai);

  /// No description provided for @rumusBerlakuRentang.
  ///
  /// In en, this message translates to:
  /// **'In effect {mulai} – {selesai}'**
  String rumusBerlakuRentang(String mulai, String selesai);

  /// No description provided for @rumusDibuatSistem.
  ///
  /// In en, this message translates to:
  /// **'Created by the system'**
  String get rumusDibuatSistem;

  /// No description provided for @rumusDibuatOleh.
  ///
  /// In en, this message translates to:
  /// **'Published by {nama}'**
  String rumusDibuatOleh(String nama);

  /// No description provided for @rumusTerbitkanVersi.
  ///
  /// In en, this message translates to:
  /// **'Publish new version'**
  String get rumusTerbitkanVersi;

  /// No description provided for @rumusTerbitkan.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get rumusTerbitkan;

  /// No description provided for @rumusBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get rumusBatal;

  /// No description provided for @rumusAktifkan.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get rumusAktifkan;

  /// No description provided for @rumusAktifkanJudul.
  ///
  /// In en, this message translates to:
  /// **'Activate this version?'**
  String get rumusAktifkanJudul;

  /// No description provided for @rumusAktifkanKet.
  ///
  /// In en, this message translates to:
  /// **'This version will be used for calculations from its effective date, and the previous version\'s range is closed.'**
  String get rumusAktifkanKet;

  /// No description provided for @rumusFormKet.
  ///
  /// In en, this message translates to:
  /// **'A new version is published, not overwritten. Results already issued keep pointing at the version used at the time.'**
  String get rumusFormKet;

  /// No description provided for @rumusBerlakuDari.
  ///
  /// In en, this message translates to:
  /// **'Effective from'**
  String get rumusBerlakuDari;

  /// No description provided for @rumusParameter.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get rumusParameter;

  /// No description provided for @rumusCatatan.
  ///
  /// In en, this message translates to:
  /// **'Change note'**
  String get rumusCatatan;

  /// No description provided for @rumusCatatanHint.
  ///
  /// In en, this message translates to:
  /// **'Why the rule changed — this is what gets read during an audit.'**
  String get rumusCatatanHint;

  /// No description provided for @rumusLangsungAktif.
  ///
  /// In en, this message translates to:
  /// **'Activate immediately'**
  String get rumusLangsungAktif;

  /// No description provided for @rumusLangsungAktifKet.
  ///
  /// In en, this message translates to:
  /// **'If off, the version is saved as a draft — not used for calculations yet, so it is safe to try.'**
  String get rumusLangsungAktifKet;

  /// No description provided for @rumusVersiTerbit.
  ///
  /// In en, this message translates to:
  /// **'Version {nomor} published.'**
  String rumusVersiTerbit(int nomor);

  /// No description provided for @profRumus.
  ///
  /// In en, this message translates to:
  /// **'Calibration Formulas'**
  String get profRumus;

  /// No description provided for @profRumusSub.
  ///
  /// In en, this message translates to:
  /// **'Parameters & calculation version history'**
  String get profRumusSub;

  /// No description provided for @ruanganTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab Rooms'**
  String get ruanganTitle;

  /// No description provided for @ruanganTambah.
  ///
  /// In en, this message translates to:
  /// **'Add room'**
  String get ruanganTambah;

  /// No description provided for @ruanganUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit room'**
  String get ruanganUbah;

  /// No description provided for @ruanganKosong.
  ///
  /// In en, this message translates to:
  /// **'No rooms recorded yet. While this is empty, lab sessions run without a room — so there is no answer to where the work was done or whether conditions were within limits.'**
  String get ruanganKosong;

  /// No description provided for @ruanganKode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get ruanganKode;

  /// No description provided for @ruanganNama.
  ///
  /// In en, this message translates to:
  /// **'Room name'**
  String get ruanganNama;

  /// No description provided for @ruanganLokasi.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get ruanganLokasi;

  /// No description provided for @ruanganSyarat.
  ///
  /// In en, this message translates to:
  /// **'Environmental limits'**
  String get ruanganSyarat;

  /// No description provided for @ruanganSuhuMin.
  ///
  /// In en, this message translates to:
  /// **'Temp min (°C)'**
  String get ruanganSuhuMin;

  /// No description provided for @ruanganSuhuMaks.
  ///
  /// In en, this message translates to:
  /// **'Temp max (°C)'**
  String get ruanganSuhuMaks;

  /// No description provided for @ruanganRhMin.
  ///
  /// In en, this message translates to:
  /// **'RH min (%)'**
  String get ruanganRhMin;

  /// No description provided for @ruanganRhMaks.
  ///
  /// In en, this message translates to:
  /// **'RH max (%)'**
  String get ruanganRhMaks;

  /// No description provided for @ruanganAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ruanganAktif;

  /// No description provided for @ruanganAktifKet.
  ///
  /// In en, this message translates to:
  /// **'Inactive ones are kept, not deleted — older sessions point here.'**
  String get ruanganAktifKet;

  /// No description provided for @ruanganNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get ruanganNonaktif;

  /// No description provided for @ruanganWajib.
  ///
  /// In en, this message translates to:
  /// **'Code and name are required.'**
  String get ruanganWajib;

  /// No description provided for @ruanganRentangKebalik.
  ///
  /// In en, this message translates to:
  /// **'Minimum cannot be greater than maximum.'**
  String get ruanganRentangKebalik;

  /// No description provided for @ruanganBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ruanganBatal;

  /// No description provided for @ruanganSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ruanganSimpan;

  /// No description provided for @metodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration Methods'**
  String get metodeTitle;

  /// No description provided for @metodeTambah.
  ///
  /// In en, this message translates to:
  /// **'Add method'**
  String get metodeTambah;

  /// No description provided for @metodeUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit method'**
  String get metodeUbah;

  /// No description provided for @metodeKosong.
  ///
  /// In en, this message translates to:
  /// **'No calibration methods (work instructions) recorded yet.'**
  String get metodeKosong;

  /// No description provided for @metodeKode.
  ///
  /// In en, this message translates to:
  /// **'Method code'**
  String get metodeKode;

  /// No description provided for @metodeRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get metodeRevisi;

  /// No description provided for @metodeRevisiKet.
  ///
  /// In en, this message translates to:
  /// **'The certificate prints the revision in force when the calibration was performed.'**
  String get metodeRevisiKet;

  /// No description provided for @metodeNama.
  ///
  /// In en, this message translates to:
  /// **'Method name'**
  String get metodeNama;

  /// No description provided for @metodeBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Effective from'**
  String get metodeBerlaku;

  /// No description provided for @metodeBerlakuKosong.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get metodeBerlakuKosong;

  /// No description provided for @metodeBerlakuMulai.
  ///
  /// In en, this message translates to:
  /// **'Effective from {tanggal}'**
  String metodeBerlakuMulai(String tanggal);

  /// No description provided for @metodeAktifKet.
  ///
  /// In en, this message translates to:
  /// **'Inactive ones are kept — older certificates cite this method.'**
  String get metodeAktifKet;

  /// No description provided for @profRuangan.
  ///
  /// In en, this message translates to:
  /// **'Lab Rooms'**
  String get profRuangan;

  /// No description provided for @profRuanganSub.
  ///
  /// In en, this message translates to:
  /// **'Rooms & their environmental limits'**
  String get profRuanganSub;

  /// No description provided for @profMetode.
  ///
  /// In en, this message translates to:
  /// **'Calibration Methods'**
  String get profMetode;

  /// No description provided for @profMetodeSub.
  ///
  /// In en, this message translates to:
  /// **'Work instructions (IK) & revisions'**
  String get profMetodeSub;

  /// No description provided for @profArsip.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get profArsip;

  /// No description provided for @profArsipSub.
  ///
  /// In en, this message translates to:
  /// **'Company folders, instruments & certificate files'**
  String get profArsipSub;

  /// No description provided for @profDesignSystem.
  ///
  /// In en, this message translates to:
  /// **'Design System'**
  String get profDesignSystem;

  /// No description provided for @profDesignSystemSub.
  ///
  /// In en, this message translates to:
  /// **'Color, typography & component catalog'**
  String get profDesignSystemSub;

  /// No description provided for @profAppInfo.
  ///
  /// In en, this message translates to:
  /// **'App Info'**
  String get profAppInfo;

  /// No description provided for @profEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get profEnvironment;

  /// No description provided for @profApiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'API base URL'**
  String get profApiBaseUrl;

  /// No description provided for @profSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get profSecurity;

  /// No description provided for @profLogoutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get profLogoutAll;

  /// No description provided for @profLogoutAllSub.
  ///
  /// In en, this message translates to:
  /// **'For when your phone is lost. Every session is revoked — other phones, tablets, including this one.'**
  String get profLogoutAllSub;

  /// No description provided for @profLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profLogout;

  /// No description provided for @profLogoutAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices?'**
  String get profLogoutAllConfirmTitle;

  /// No description provided for @profLogoutAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All your sessions will be revoked, including on this phone — you\'ll be asked to sign in again.\n\nUse this if your phone is lost or stolen.'**
  String get profLogoutAllConfirmBody;

  /// No description provided for @profCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profCancel;

  /// No description provided for @profRevokeAll.
  ///
  /// In en, this message translates to:
  /// **'Revoke all sessions'**
  String get profRevokeAll;

  /// No description provided for @profSessionsRevoked.
  ///
  /// In en, this message translates to:
  /// **'{count} session(s) revoked. Please sign in again.'**
  String profSessionsRevoked(int count);

  /// No description provided for @profAllSessionsRevoked.
  ///
  /// In en, this message translates to:
  /// **'All sessions revoked. Please sign in again.'**
  String get profAllSessionsRevoked;

  /// No description provided for @profRevokeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t revoke sessions: {message}'**
  String profRevokeFailed(String message);

  /// No description provided for @equipLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the device list.'**
  String get equipLoadFailed;

  /// No description provided for @equipSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search device name'**
  String get equipSearchHint;

  /// No description provided for @equipFilterKategoriHint.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get equipFilterKategoriHint;

  /// No description provided for @equipFilterStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get equipFilterStatusHint;

  /// No description provided for @equipFilterSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get equipFilterSemua;

  /// No description provided for @equipStatusAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get equipStatusAktif;

  /// No description provided for @equipStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get equipStatusOverdue;

  /// No description provided for @equipStatusNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get equipStatusNonaktif;

  /// No description provided for @equipEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No devices yet'**
  String get equipEmptyTitle;

  /// No description provided for @equipEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first device using the button below.'**
  String get equipEmptyBody;

  /// No description provided for @equipRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get equipRetry;

  /// No description provided for @equipAdd.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get equipAdd;

  /// No description provided for @equipEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit device'**
  String get equipEdit;

  /// No description provided for @equipMuatLebihBanyak.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get equipMuatLebihBanyak;

  /// No description provided for @equipDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete device?'**
  String get equipDeleteConfirmTitle;

  /// No description provided for @equipDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{nama}\" will be permanently deleted.'**
  String equipDeleteConfirmBody(String nama);

  /// No description provided for @equipDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {pesan}'**
  String equipDeleteFailed(String pesan);

  /// No description provided for @equipNamaAlat.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get equipNamaAlat;

  /// No description provided for @equipSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get equipSerialNumber;

  /// No description provided for @equipKategori.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get equipKategori;

  /// No description provided for @equipKategoriHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a device category'**
  String get equipKategoriHint;

  /// No description provided for @equipPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get equipPelanggan;

  /// No description provided for @equipPelangganHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get equipPelangganHint;

  /// No description provided for @equipPelangganCariHint.
  ///
  /// In en, this message translates to:
  /// **'Search company name'**
  String get equipPelangganCariHint;

  /// No description provided for @equipPelangganGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the customer list.'**
  String get equipPelangganGagal;

  /// No description provided for @equipPelangganKosong.
  ///
  /// In en, this message translates to:
  /// **'No customer found.'**
  String get equipPelangganKosong;

  /// No description provided for @equipNamaAlatKemampuan.
  ///
  /// In en, this message translates to:
  /// **'Device Type (Calibration Capability)'**
  String get equipNamaAlatKemampuan;

  /// No description provided for @equipNamaAlatKemampuanHint.
  ///
  /// In en, this message translates to:
  /// **'Choose device type (optional, for accurate CMC)'**
  String get equipNamaAlatKemampuanHint;

  /// No description provided for @equipNamaAlatKemampuanKosong.
  ///
  /// In en, this message translates to:
  /// **'This category has no calibration capabilities yet'**
  String get equipNamaAlatKemampuanKosong;

  /// No description provided for @equipNamaAlatKemampuanGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load calibration capabilities.'**
  String get equipNamaAlatKemampuanGagal;

  /// No description provided for @equipCatatan.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get equipCatatan;

  /// No description provided for @equipMerk.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get equipMerk;

  /// No description provided for @equipModel.
  ///
  /// In en, this message translates to:
  /// **'Model/Type'**
  String get equipModel;

  /// No description provided for @equipNoIdentifikasi.
  ///
  /// In en, this message translates to:
  /// **'Identification no.'**
  String get equipNoIdentifikasi;

  /// No description provided for @equipRangeMin.
  ///
  /// In en, this message translates to:
  /// **'Range min.'**
  String get equipRangeMin;

  /// No description provided for @equipRangeMax.
  ///
  /// In en, this message translates to:
  /// **'Range max.'**
  String get equipRangeMax;

  /// No description provided for @equipSatuan.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get equipSatuan;

  /// No description provided for @equipRentangOtomatis.
  ///
  /// In en, this message translates to:
  /// **'Filled in from PT Sidik\'s master data. Edit it if the customer\'s unit differs.'**
  String get equipRentangOtomatis;

  /// No description provided for @equipRentangPilihan.
  ///
  /// In en, this message translates to:
  /// **'Ranges from PT Sidik\'s master data — tap the one matching the customer\'s unit:'**
  String get equipRentangPilihan;

  /// No description provided for @equipRentangChip.
  ///
  /// In en, this message translates to:
  /// **'{min}–{maks} {satuan}'**
  String equipRentangChip(String min, String maks, String satuan);

  /// No description provided for @equipRentangChipBerparameter.
  ///
  /// In en, this message translates to:
  /// **'{parameter} · {min}–{maks} {satuan}'**
  String equipRentangChipBerparameter(
    String parameter,
    String min,
    String maks,
    String satuan,
  );

  /// No description provided for @equipResolusi.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get equipResolusi;

  /// No description provided for @equipResolusiRentang.
  ///
  /// In en, this message translates to:
  /// **'Resolution per point'**
  String get equipResolusiRentang;

  /// No description provided for @equipResolusiRentangHint.
  ///
  /// In en, this message translates to:
  /// **'Fill this in when the device is NOT uniform — the resolution or the unit changes between points. Leave it empty when the single resolution above already says everything. This decides the unit on each worksheet row and the decimals printed on the certificate.'**
  String get equipResolusiRentangHint;

  /// No description provided for @equipResolusiBentukTitik.
  ///
  /// In en, this message translates to:
  /// **'Standard point'**
  String get equipResolusiBentukTitik;

  /// No description provided for @equipResolusiBentukMaks.
  ///
  /// In en, this message translates to:
  /// **'Upper bound'**
  String get equipResolusiBentukMaks;

  /// No description provided for @equipResolusiTitik.
  ///
  /// In en, this message translates to:
  /// **'Standard point'**
  String get equipResolusiTitik;

  /// No description provided for @equipResolusiMaks.
  ///
  /// In en, this message translates to:
  /// **'Upper bound'**
  String get equipResolusiMaks;

  /// No description provided for @equipResolusiMaksKosong.
  ///
  /// In en, this message translates to:
  /// **'empty = last band'**
  String get equipResolusiMaksKosong;

  /// No description provided for @equipResolusiTambahBaris.
  ///
  /// In en, this message translates to:
  /// **'Add resolution row'**
  String get equipResolusiTambahBaris;

  /// No description provided for @equipResolusiHapusBaris.
  ///
  /// In en, this message translates to:
  /// **'Delete row'**
  String get equipResolusiHapusBaris;

  /// No description provided for @equipResolusiBarisWajib.
  ///
  /// In en, this message translates to:
  /// **'Required, greater than 0.'**
  String get equipResolusiBarisWajib;

  /// No description provided for @equipResolusiTitikWajib.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get equipResolusiTitikWajib;

  /// No description provided for @equipResolusiBarisAdaYangSalah.
  ///
  /// In en, this message translates to:
  /// **'Check the resolution rows below.'**
  String get equipResolusiBarisAdaYangSalah;

  /// No description provided for @equipToleransi.
  ///
  /// In en, this message translates to:
  /// **'Tolerance'**
  String get equipToleransi;

  /// No description provided for @equipToleransiWajib.
  ///
  /// In en, this message translates to:
  /// **'Tolerance is required.'**
  String get equipToleransiWajib;

  /// No description provided for @equipToleransiWajibHint.
  ///
  /// In en, this message translates to:
  /// **'A device without a tolerance can\'t be calibrated — there\'s no way to decide PASS/FAIL.'**
  String get equipToleransiWajibHint;

  /// No description provided for @equipToleransiTidakDivonisHint.
  ///
  /// In en, this message translates to:
  /// **'This device type gets no PASS/FAIL verdict — the master stops at U95%. Leaving it empty is fine.'**
  String get equipToleransiTidakDivonisHint;

  /// No description provided for @equipLokasi.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get equipLokasi;

  /// No description provided for @equipStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get equipStatus;

  /// No description provided for @equipSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get equipSave;

  /// No description provided for @equipSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {pesan}'**
  String equipSaveFailed(String pesan);

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Completed calibration sessions will show up here.'**
  String get historyEmptyBody;

  /// Shown at startup when the saved session cannot be verified because the server is unreachable. Deliberately NOT the login screen: the token is still valid and still stored, so asking for the password again would be wrong.
  ///
  /// In en, this message translates to:
  /// **'Nggak bisa menghubungi server.'**
  String get authServerTakTerjangkau;

  /// Reassures the technician that they were not logged out.
  ///
  /// In en, this message translates to:
  /// **'Sesi kamu masih tersimpan — nggak perlu masuk ulang. Cek koneksi, lalu coba lagi.'**
  String get authServerTakTerjangkauPesan;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load history.'**
  String get historyLoadFailed;

  /// No description provided for @historySessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get historySessionExpired;

  /// No description provided for @historyRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get historyRetry;

  /// No description provided for @historySegarkan.
  ///
  /// In en, this message translates to:
  /// **'Refresh list'**
  String get historySegarkan;

  /// No description provided for @historyPeringatanJudul.
  ///
  /// In en, this message translates to:
  /// **'Check this before approving'**
  String get historyPeringatanJudul;

  /// No description provided for @historyPeringatanBody.
  ///
  /// In en, this message translates to:
  /// **'The system re-checked this session and found things worth a second look. You can still approve — but the certificate will be issued on this data.'**
  String get historyPeringatanBody;

  /// No description provided for @historyPeringatanBatal.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get historyPeringatanBatal;

  /// No description provided for @historyPeringatanLanjut.
  ///
  /// In en, this message translates to:
  /// **'Approve anyway'**
  String get historyPeringatanLanjut;

  /// No description provided for @historyCertNumber.
  ///
  /// In en, this message translates to:
  /// **'Certificate no. {nomor}'**
  String historyCertNumber(String nomor);

  /// No description provided for @historyStatusPass.
  ///
  /// In en, this message translates to:
  /// **'PASS'**
  String get historyStatusPass;

  /// No description provided for @historyStatusFail.
  ///
  /// In en, this message translates to:
  /// **'FAIL'**
  String get historyStatusFail;

  /// No description provided for @historyStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get historyStatusDraft;

  /// No description provided for @historyStatusMenungguApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get historyStatusMenungguApproval;

  /// No description provided for @historyStatusPerluRevisi.
  ///
  /// In en, this message translates to:
  /// **'Needs revision'**
  String get historyStatusPerluRevisi;

  /// No description provided for @statusAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusAktif;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusNonaktif;

  /// No description provided for @statusDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusDisetujui;

  /// No description provided for @statusBaru.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusBaru;

  /// No description provided for @statusDiproses.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusDiproses;

  /// No description provided for @statusSelesai.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusSelesai;

  /// No description provided for @statusDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusDibatalkan;

  /// No description provided for @historyApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get historyApprove;

  /// No description provided for @historyReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get historyReject;

  /// No description provided for @historyApproveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t approve: {pesan}'**
  String historyApproveFailed(String pesan);

  /// No description provided for @historyRejectDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this calibration session?'**
  String get historyRejectDialogTitle;

  /// No description provided for @historyRejectDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason (required, the technician will see this)'**
  String get historyRejectDialogHint;

  /// No description provided for @historyRejectDialogSubmit.
  ///
  /// In en, this message translates to:
  /// **'Reject session'**
  String get historyRejectDialogSubmit;

  /// No description provided for @historyRejectDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get historyRejectDialogCancel;

  /// No description provided for @historyRejectDialogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason is required.'**
  String get historyRejectDialogEmpty;

  /// No description provided for @historyRejectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reject: {pesan}'**
  String historyRejectFailed(String pesan);

  /// No description provided for @historyCatatanRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revision note: {catatan}'**
  String historyCatatanRevisi(String catatan);

  /// No description provided for @historyViewCertificate.
  ///
  /// In en, this message translates to:
  /// **'View certificate'**
  String get historyViewCertificate;

  /// No description provided for @certTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certTitle;

  /// No description provided for @certLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load certificate.'**
  String get certLoadFailed;

  /// No description provided for @certStatusMenungguGenerate.
  ///
  /// In en, this message translates to:
  /// **'Still generating, hang on'**
  String get certStatusMenungguGenerate;

  /// No description provided for @certStatusGagal.
  ///
  /// In en, this message translates to:
  /// **'Generation failed'**
  String get certStatusGagal;

  /// No description provided for @certRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry generate'**
  String get certRetry;

  /// No description provided for @certOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get certOpenPdf;

  /// Section on the certificate screen showing a scannable QR that resolves to the public verification page.
  ///
  /// In en, this message translates to:
  /// **'Verification QR'**
  String get certQrJudul;

  /// No description provided for @certQrIsi.
  ///
  /// In en, this message translates to:
  /// **'Scan to check this certificate against our records. Works without logging in.'**
  String get certQrIsi;

  /// No description provided for @certQrBelumAda.
  ///
  /// In en, this message translates to:
  /// **'The QR isn\'t available yet — the server hasn\'t issued a verification token for this certificate.'**
  String get certQrBelumAda;

  /// No description provided for @certOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'No app found to open the PDF: {message}'**
  String certOpenFailed(String message);

  /// No description provided for @certBelumTerbit.
  ///
  /// In en, this message translates to:
  /// **'Certificate not issued yet'**
  String get certBelumTerbit;

  /// No description provided for @certQrToken.
  ///
  /// In en, this message translates to:
  /// **'QR token: {token}'**
  String certQrToken(String token);

  /// No description provided for @certRingkasanTitle.
  ///
  /// In en, this message translates to:
  /// **'Result Summary'**
  String get certRingkasanTitle;

  /// No description provided for @certIdentitasTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Details'**
  String get certIdentitasTitle;

  /// No description provided for @certTanggalKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration date'**
  String get certTanggalKalibrasi;

  /// No description provided for @certTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get certTeknisi;

  /// No description provided for @certLokasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration location'**
  String get certLokasi;

  /// No description provided for @certMetode.
  ///
  /// In en, this message translates to:
  /// **'Calibration method'**
  String get certMetode;

  /// No description provided for @certReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration Report'**
  String get certReportTitle;

  /// No description provided for @certColStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard Value'**
  String get certColStandard;

  /// No description provided for @certColUut.
  ///
  /// In en, this message translates to:
  /// **'Unit Under Test'**
  String get certColUut;

  /// No description provided for @certColKoreksi.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get certColKoreksi;

  /// No description provided for @certColU95.
  ///
  /// In en, this message translates to:
  /// **'U95% (±)'**
  String get certColU95;

  /// No description provided for @certStandarDipakai.
  ///
  /// In en, this message translates to:
  /// **'Standard used'**
  String get certStandarDipakai;

  /// No description provided for @certBelumDihitung.
  ///
  /// In en, this message translates to:
  /// **'The measurement points haven\'t been calculated by the backend yet, so the report table can\'t be shown.'**
  String get certBelumDihitung;

  /// No description provided for @certDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'— Calibration results are not to be announced and only apply to related tools —'**
  String get certDisclaimer;

  /// No description provided for @certLihatDetail.
  ///
  /// In en, this message translates to:
  /// **'View calculation detail'**
  String get certLihatDetail;

  /// No description provided for @detailTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration Result Detail'**
  String get detailTitle;

  /// No description provided for @detailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load calibration detail.'**
  String get detailLoadFailed;

  /// Shown in the right pane of the two-pane History layout (wide windows only) when nothing is selected yet.
  ///
  /// In en, this message translates to:
  /// **'No session selected'**
  String get detailPaneEmptyTitle;

  /// No description provided for @detailPaneEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a session on the left to see its measurement points here.'**
  String get detailPaneEmptyBody;

  /// No description provided for @detailNomorSesi.
  ///
  /// In en, this message translates to:
  /// **'Session no. {nomor}'**
  String detailNomorSesi(String nomor);

  /// No description provided for @detailKondisiLingkungan.
  ///
  /// In en, this message translates to:
  /// **'Environmental Condition & Standard'**
  String get detailKondisiLingkungan;

  /// No description provided for @detailStandarAcuan.
  ///
  /// In en, this message translates to:
  /// **'Reference standard'**
  String get detailStandarAcuan;

  /// No description provided for @detailSuhuRuang.
  ///
  /// In en, this message translates to:
  /// **'Room temperature'**
  String get detailSuhuRuang;

  /// No description provided for @detailKelembaban.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get detailKelembaban;

  /// No description provided for @detailLokasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration location'**
  String get detailLokasi;

  /// No description provided for @detailLokasiLab.
  ///
  /// In en, this message translates to:
  /// **'At the lab'**
  String get detailLokasiLab;

  /// No description provided for @detailLokasiOnsite.
  ///
  /// In en, this message translates to:
  /// **'At customer site (onsite)'**
  String get detailLokasiOnsite;

  /// No description provided for @detailTitikUkurTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement Points'**
  String get detailTitikUkurTitle;

  /// No description provided for @detailBelumDihitung.
  ///
  /// In en, this message translates to:
  /// **'This session hasn\'t been calculated by the server yet — results will show up once it\'s processed.'**
  String get detailBelumDihitung;

  /// No description provided for @detailLihatSertifikat.
  ///
  /// In en, this message translates to:
  /// **'View certificate'**
  String get detailLihatSertifikat;

  /// No description provided for @detailTitikLabel.
  ///
  /// In en, this message translates to:
  /// **'Point {index} · {nilai}'**
  String detailTitikLabel(int index, String nilai);

  /// No description provided for @detailProsesHitung.
  ///
  /// In en, this message translates to:
  /// **'Calculation steps'**
  String get detailProsesHitung;

  /// No description provided for @detailProsesCatatan.
  ///
  /// In en, this message translates to:
  /// **'Formulas are copied from the lab\'s master workbook; the numbers come from the server, not the phone.'**
  String get detailProsesCatatan;

  /// No description provided for @detailRumusTypeA.
  ///
  /// In en, this message translates to:
  /// **'= STDEV / repeatability divisor'**
  String get detailRumusTypeA;

  /// No description provided for @detailRumusTypeB.
  ///
  /// In en, this message translates to:
  /// **'= SQRT(sum of squares of the components below)'**
  String get detailRumusTypeB;

  /// No description provided for @detailVeff.
  ///
  /// In en, this message translates to:
  /// **'Effective degrees of freedom'**
  String get detailVeff;

  /// No description provided for @detailJumlahPengulangan.
  ///
  /// In en, this message translates to:
  /// **'Readings taken'**
  String get detailJumlahPengulangan;

  /// No description provided for @detailKolStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get detailKolStandard;

  /// No description provided for @detailKolU95.
  ///
  /// In en, this message translates to:
  /// **'U95%'**
  String get detailKolU95;

  /// No description provided for @detailRataRata.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get detailRataRata;

  /// No description provided for @detailError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get detailError;

  /// No description provided for @detailKoreksi.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get detailKoreksi;

  /// No description provided for @detailStandarDeviasi.
  ///
  /// In en, this message translates to:
  /// **'Standard deviation'**
  String get detailStandarDeviasi;

  /// No description provided for @detailMaxStdev.
  ///
  /// In en, this message translates to:
  /// **'Max STDEV'**
  String get detailMaxStdev;

  /// No description provided for @detailMaxStdevSebelum.
  ///
  /// In en, this message translates to:
  /// **'Before adjustment'**
  String get detailMaxStdevSebelum;

  /// No description provided for @detailTypeA.
  ///
  /// In en, this message translates to:
  /// **'Type A'**
  String get detailTypeA;

  /// No description provided for @detailTypeB.
  ///
  /// In en, this message translates to:
  /// **'Type B'**
  String get detailTypeB;

  /// No description provided for @detailKomponenTypeB.
  ///
  /// In en, this message translates to:
  /// **'Type B component breakdown'**
  String get detailKomponenTypeB;

  /// No description provided for @detailToleransi.
  ///
  /// In en, this message translates to:
  /// **'Tolerance'**
  String get detailToleransi;

  /// No description provided for @detailKetidakpastianGabungan.
  ///
  /// In en, this message translates to:
  /// **'Combined uncertainty (uc)'**
  String get detailKetidakpastianGabungan;

  /// No description provided for @detailFaktorCakupan.
  ///
  /// In en, this message translates to:
  /// **'Coverage factor (k)'**
  String get detailFaktorCakupan;

  /// No description provided for @detailU95.
  ///
  /// In en, this message translates to:
  /// **'Expanded uncertainty (U95%)'**
  String get detailU95;

  /// No description provided for @detailAwal.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get detailAwal;

  /// No description provided for @detailAkhir.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get detailAkhir;

  /// No description provided for @detailNilaiTerkoreksi.
  ///
  /// In en, this message translates to:
  /// **'Corrected value'**
  String get detailNilaiTerkoreksi;

  /// No description provided for @detailU95Lingkungan.
  ///
  /// In en, this message translates to:
  /// **'U95%'**
  String get detailU95Lingkungan;

  /// No description provided for @detailThermohygro.
  ///
  /// In en, this message translates to:
  /// **'Thermohygrometer'**
  String get detailThermohygro;

  /// No description provided for @detailMetode.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get detailMetode;

  /// No description provided for @detailSuhuLarutan.
  ///
  /// In en, this message translates to:
  /// **'Solution temp.'**
  String get detailSuhuLarutan;

  /// No description provided for @detailSebelumAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Before adjustment (as found)'**
  String get detailSebelumAdjustment;

  /// No description provided for @detailSesudahAdjustment.
  ///
  /// In en, this message translates to:
  /// **'After adjustment (certified)'**
  String get detailSesudahAdjustment;

  /// No description provided for @detailAlatBantu.
  ///
  /// In en, this message translates to:
  /// **'Heat source'**
  String get detailAlatBantu;

  /// No description provided for @detailTipePencelupan.
  ///
  /// In en, this message translates to:
  /// **'Immersion type'**
  String get detailTipePencelupan;

  /// No description provided for @detailTipeSensor.
  ///
  /// In en, this message translates to:
  /// **'Standard sensor type'**
  String get detailTipeSensor;

  /// No description provided for @bannerStandarTanpaNama.
  ///
  /// In en, this message translates to:
  /// **'Unnamed standard'**
  String get bannerStandarTanpaNama;

  /// No description provided for @bannerStandarLewat.
  ///
  /// In en, this message translates to:
  /// **'{nama} — certificate expired {hari} days ago'**
  String bannerStandarLewat(String nama, int hari);

  /// No description provided for @bannerStandarSegera.
  ///
  /// In en, this message translates to:
  /// **'{nama} — certificate expires in {hari} days'**
  String bannerStandarSegera(String nama, int hari);

  /// No description provided for @detailUjiTitikEs.
  ///
  /// In en, this message translates to:
  /// **'Ice point test (30 min)'**
  String get detailUjiTitikEs;

  /// No description provided for @detailTitikEsKe.
  ///
  /// In en, this message translates to:
  /// **'X{ke}'**
  String detailTitikEsKe(Object ke);

  /// No description provided for @detailRentangTitikEs.
  ///
  /// In en, this message translates to:
  /// **'Range (Tmax − Tmin)'**
  String get detailRentangTitikEs;

  /// No description provided for @detailPembacaanStandar.
  ///
  /// In en, this message translates to:
  /// **'Standard reading (lab probe)'**
  String get detailPembacaanStandar;

  /// No description provided for @detailPembacaanUut.
  ///
  /// In en, this message translates to:
  /// **'UUT reading (customer instrument)'**
  String get detailPembacaanUut;

  /// No description provided for @detailAsFoundCatatan.
  ///
  /// In en, this message translates to:
  /// **'Documents the state the instrument arrived in — not part of the certified result.'**
  String get detailAsFoundCatatan;

  /// No description provided for @detailPerluVerifikasi.
  ///
  /// In en, this message translates to:
  /// **'Some OCR readings still need confirming — this session can\'t be approved yet.'**
  String get detailPerluVerifikasi;

  /// No description provided for @detailVerifikasiTombol.
  ///
  /// In en, this message translates to:
  /// **'I\'ve checked these readings'**
  String get detailVerifikasiTombol;

  /// No description provided for @detailVerifikasiSukses.
  ///
  /// In en, this message translates to:
  /// **'Readings confirmed. This session can now be reviewed by an admin.'**
  String get detailVerifikasiSukses;

  /// No description provided for @detailVerifikasiGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm: {pesan}'**
  String detailVerifikasiGagal(String pesan);

  /// No description provided for @arsipTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get arsipTitle;

  /// No description provided for @arsipCariPerusahaan.
  ///
  /// In en, this message translates to:
  /// **'Search company...'**
  String get arsipCariPerusahaan;

  /// No description provided for @arsipPerusahaanKosong.
  ///
  /// In en, this message translates to:
  /// **'No companies yet.'**
  String get arsipPerusahaanKosong;

  /// No description provided for @arsipFolderKosong.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get arsipFolderKosong;

  /// No description provided for @arsipLoadGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the archive.'**
  String get arsipLoadGagal;

  /// No description provided for @arsipRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get arsipRetry;

  /// No description provided for @arsipRingkasPerusahaan.
  ///
  /// In en, this message translates to:
  /// **'{alat} instruments · {sertifikat} certificates'**
  String arsipRingkasPerusahaan(int alat, int sertifikat);

  /// No description provided for @arsipRingkasFolder.
  ///
  /// In en, this message translates to:
  /// **'{subfolder} folders · {berkas} files'**
  String arsipRingkasFolder(int subfolder, int berkas);

  /// No description provided for @arsipFolderBaru.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get arsipFolderBaru;

  /// No description provided for @arsipNamaFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get arsipNamaFolder;

  /// No description provided for @arsipNamaFolderHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2026'**
  String get arsipNamaFolderHint;

  /// No description provided for @arsipBuat.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get arsipBuat;

  /// No description provided for @arsipBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get arsipBatal;

  /// No description provided for @arsipSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get arsipSimpan;

  /// No description provided for @arsipGantiNama.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get arsipGantiNama;

  /// No description provided for @arsipHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get arsipHapus;

  /// No description provided for @arsipHapusJudul.
  ///
  /// In en, this message translates to:
  /// **'Delete this folder?'**
  String get arsipHapusJudul;

  /// No description provided for @arsipHapusIsi.
  ///
  /// In en, this message translates to:
  /// **'Folder \"{nama}\" will be removed. Only empty folders can be deleted.'**
  String arsipHapusIsi(String nama);

  /// No description provided for @arsipTakBisaHapus.
  ///
  /// In en, this message translates to:
  /// **'Move or delete its contents first.'**
  String get arsipTakBisaHapus;

  /// No description provided for @arsipFolderSistem.
  ///
  /// In en, this message translates to:
  /// **'Company folder — managed automatically.'**
  String get arsipFolderSistem;

  /// No description provided for @arsipBerkasTanpaSertifikat.
  ///
  /// In en, this message translates to:
  /// **'No certificate yet'**
  String get arsipBerkasTanpaSertifikat;

  /// No description provided for @arsipDibuat.
  ///
  /// In en, this message translates to:
  /// **'Folder created.'**
  String get arsipDibuat;

  /// No description provided for @arsipDiubah.
  ///
  /// In en, this message translates to:
  /// **'Folder renamed.'**
  String get arsipDiubah;

  /// No description provided for @arsipDihapus.
  ///
  /// In en, this message translates to:
  /// **'Folder deleted.'**
  String get arsipDihapus;

  /// No description provided for @certSuksesJudul.
  ///
  /// In en, this message translates to:
  /// **'Certificate created'**
  String get certSuksesJudul;

  /// No description provided for @certSuksesNomor.
  ///
  /// In en, this message translates to:
  /// **'Certificate number'**
  String get certSuksesNomor;

  /// No description provided for @certAksiPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get certAksiPdf;

  /// No description provided for @certAksiExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get certAksiExcel;

  /// No description provided for @certAksiQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get certAksiQr;

  /// No description provided for @certAksiSalinTautan.
  ///
  /// In en, this message translates to:
  /// **'Copy verification link'**
  String get certAksiSalinTautan;

  /// No description provided for @certAksiEmail.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get certAksiEmail;

  /// No description provided for @certAksiWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get certAksiWhatsapp;

  /// No description provided for @certAksiTutup.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get certAksiTutup;

  /// No description provided for @certQrModalJudul.
  ///
  /// In en, this message translates to:
  /// **'Certificate QR'**
  String get certQrModalJudul;

  /// No description provided for @certQrScanUntukVerifikasi.
  ///
  /// In en, this message translates to:
  /// **'Scan to verify'**
  String get certQrScanUntukVerifikasi;

  /// No description provided for @certQrSimpanPng.
  ///
  /// In en, this message translates to:
  /// **'Save PNG'**
  String get certQrSimpanPng;

  /// No description provided for @certTautanDisalin.
  ///
  /// In en, this message translates to:
  /// **'Verification link copied.'**
  String get certTautanDisalin;

  /// No description provided for @certPngDisimpan.
  ///
  /// In en, this message translates to:
  /// **'QR saved to {lokasi}'**
  String certPngDisimpan(String lokasi);

  /// No description provided for @certGagalBuka.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {tujuan} on this device.'**
  String certGagalBuka(String tujuan);

  /// No description provided for @certBelumAdaTautan.
  ///
  /// In en, this message translates to:
  /// **'The backend hasn\'t issued a verification token yet, so there\'s no link to share.'**
  String get certBelumAdaTautan;

  /// No description provided for @certPesanBagikan.
  ///
  /// In en, this message translates to:
  /// **'Hello,\n\nYour calibration certificate has been generated.\n\nCertificate Number:\n{nomor}\n\nVerification Link:\n{tautan}\n\nScan the QR code or open the link above.\n\nThank you.'**
  String certPesanBagikan(String nomor, String tautan);

  /// No description provided for @certSubjekEmail.
  ///
  /// In en, this message translates to:
  /// **'Calibration Certificate {nomor}'**
  String certSubjekEmail(String nomor);

  /// No description provided for @alurTitle.
  ///
  /// In en, this message translates to:
  /// **'Workflow'**
  String get alurTitle;

  /// No description provided for @alurSub.
  ///
  /// In en, this message translates to:
  /// **'From the technician\'s entry to the certificate landing in the client\'s inbox.'**
  String get alurSub;

  /// No description provided for @alurPilihSesi.
  ///
  /// In en, this message translates to:
  /// **'Pick a session on the left to see where it stands.'**
  String get alurPilihSesi;

  /// No description provided for @alurCari.
  ///
  /// In en, this message translates to:
  /// **'Search device or technician...'**
  String get alurCari;

  /// No description provided for @alurKosong.
  ///
  /// In en, this message translates to:
  /// **'No calibration sessions yet.'**
  String get alurKosong;

  /// No description provided for @alurSesiBaru.
  ///
  /// In en, this message translates to:
  /// **'New calibration'**
  String get alurSesiBaru;

  /// No description provided for @alurTahapLembarKerja.
  ///
  /// In en, this message translates to:
  /// **'Worksheet'**
  String get alurTahapLembarKerja;

  /// No description provided for @alurTahapPerhitungan.
  ///
  /// In en, this message translates to:
  /// **'Calculation & approval'**
  String get alurTahapPerhitungan;

  /// No description provided for @alurTahapSertifikat.
  ///
  /// In en, this message translates to:
  /// **'Certificate issued'**
  String get alurTahapSertifikat;

  /// No description provided for @alurTahapKirim.
  ///
  /// In en, this message translates to:
  /// **'Sent to client'**
  String get alurTahapKirim;

  /// No description provided for @alurBukaLembarKerja.
  ///
  /// In en, this message translates to:
  /// **'Open worksheet'**
  String get alurBukaLembarKerja;

  /// No description provided for @alurBukaPerhitungan.
  ///
  /// In en, this message translates to:
  /// **'Open calculation sheet'**
  String get alurBukaPerhitungan;

  /// No description provided for @alurLihatSertifikat.
  ///
  /// In en, this message translates to:
  /// **'View certificate'**
  String get alurLihatSertifikat;

  /// No description provided for @alurKirimPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Send to client'**
  String get alurKirimPelanggan;

  /// No description provided for @alurDetailSesi.
  ///
  /// In en, this message translates to:
  /// **'Session details'**
  String get alurDetailSesi;

  /// No description provided for @alurStatusDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get alurStatusDisetujui;

  /// No description provided for @alurSertifikatDigenerate.
  ///
  /// In en, this message translates to:
  /// **'The certificate is still being generated on the server. Reload in a moment.'**
  String get alurSertifikatDigenerate;

  /// No description provided for @alurCatatanRevisi.
  ///
  /// In en, this message translates to:
  /// **'Sent back by the admin: {catatan}'**
  String alurCatatanRevisi(String catatan);

  /// No description provided for @alurLangkahSekarang.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get alurLangkahSekarang;

  /// No description provided for @alurLangkahSelesai.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get alurLangkahSelesai;

  /// No description provided for @panelSeksiOperasional.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get panelSeksiOperasional;

  /// No description provided for @panelSeksiDokumen.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get panelSeksiDokumen;

  /// No description provided for @panelSeksiSistem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get panelSeksiSistem;

  /// No description provided for @panelCariMenu.
  ///
  /// In en, this message translates to:
  /// **'Search menu...'**
  String get panelCariMenu;

  /// No description provided for @panelMenuKosong.
  ///
  /// In en, this message translates to:
  /// **'No menu matches that.'**
  String get panelMenuKosong;

  /// No description provided for @panelSinkronAktif.
  ///
  /// In en, this message translates to:
  /// **'Live sync on'**
  String get panelSinkronAktif;

  /// No description provided for @panelSinkronMati.
  ///
  /// In en, this message translates to:
  /// **'Live sync off'**
  String get panelSinkronMati;

  /// No description provided for @panelTema.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get panelTema;

  /// No description provided for @panelSubjudul.
  ///
  /// In en, this message translates to:
  /// **'Desktop · {akreditasi}'**
  String panelSubjudul(String akreditasi);

  /// No description provided for @panelRingkasan.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get panelRingkasan;

  /// No description provided for @panelRingkasanSub.
  ///
  /// In en, this message translates to:
  /// **'Where the lab stands right now.'**
  String get panelRingkasanSub;

  /// No description provided for @panelBukaAntrean.
  ///
  /// In en, this message translates to:
  /// **'Open approval queue'**
  String get panelBukaAntrean;

  /// No description provided for @panelSebaranStatus.
  ///
  /// In en, this message translates to:
  /// **'Session status spread'**
  String get panelSebaranStatus;

  /// No description provided for @panelPerluTindakLanjut.
  ///
  /// In en, this message translates to:
  /// **'FOLLOW UP'**
  String get panelPerluTindakLanjut;

  /// No description provided for @panelSesiSelesai.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions completed'**
  String panelSesiSelesai(int count);

  /// No description provided for @panelMasihDraft.
  ///
  /// In en, this message translates to:
  /// **'Plus {count} still in draft'**
  String panelMasihDraft(int count);

  /// No description provided for @panelTotalSepanjangMasa.
  ///
  /// In en, this message translates to:
  /// **'All-time total {count}'**
  String panelTotalSepanjangMasa(int count);

  /// No description provided for @panelStatusBelumLengkap.
  ///
  /// In en, this message translates to:
  /// **'\"Needs revision\" isn\'t in the dashboard response yet — backend request pending.'**
  String get panelStatusBelumLengkap;

  /// No description provided for @arsipPetunjukPindah.
  ///
  /// In en, this message translates to:
  /// **'Press and hold an item to move it.'**
  String get arsipPetunjukPindah;

  /// No description provided for @arsipTakBisaDipindah.
  ///
  /// In en, this message translates to:
  /// **'Auto-generated folder — its place follows the client/year.'**
  String get arsipTakBisaDipindah;

  /// No description provided for @arsipFolderDipindah.
  ///
  /// In en, this message translates to:
  /// **'Folder moved into \"{tujuan}\".'**
  String arsipFolderDipindah(String tujuan);

  /// No description provided for @arsipBerkasDipindah.
  ///
  /// In en, this message translates to:
  /// **'File moved into \"{tujuan}\".'**
  String arsipBerkasDipindah(String tujuan);

  /// No description provided for @orgTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization Data'**
  String get orgTitle;

  /// No description provided for @orgNama.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get orgNama;

  /// No description provided for @orgAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get orgAlamat;

  /// No description provided for @orgTelepon.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get orgTelepon;

  /// No description provided for @orgEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get orgEmail;

  /// No description provided for @orgNoAkreditasi.
  ///
  /// In en, this message translates to:
  /// **'Accreditation no.'**
  String get orgNoAkreditasi;

  /// No description provided for @orgAkreditasi.
  ///
  /// In en, this message translates to:
  /// **'Accreditation Status'**
  String get orgAkreditasi;

  /// No description provided for @orgAkreditasiBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get orgAkreditasiBerlaku;

  /// No description provided for @orgAkreditasiKadaluarsa.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get orgAkreditasiKadaluarsa;

  /// No description provided for @orgStandarAkreditasi.
  ///
  /// In en, this message translates to:
  /// **'Accreditation standard'**
  String get orgStandarAkreditasi;

  /// No description provided for @orgStandarAkreditasiHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ISO/IEC 17025:2017'**
  String get orgStandarAkreditasiHint;

  /// No description provided for @orgAkreditasiMulai.
  ///
  /// In en, this message translates to:
  /// **'Valid from'**
  String get orgAkreditasiMulai;

  /// No description provided for @orgAkreditasiBerakhir.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get orgAkreditasiBerakhir;

  /// No description provided for @orgPilihTanggal.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get orgPilihTanggal;

  /// No description provided for @orgSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get orgSave;

  /// No description provided for @orgSaved.
  ///
  /// In en, this message translates to:
  /// **'Organization data saved.'**
  String get orgSaved;

  /// No description provided for @orgSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {pesan}'**
  String orgSaveFailed(String pesan);

  /// No description provided for @orgLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load organization data.'**
  String get orgLoadFailed;

  /// No description provided for @orgRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get orgRetry;

  /// No description provided for @standarTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference Standards'**
  String get standarTitle;

  /// No description provided for @standarLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reference standards.'**
  String get standarLoadFailed;

  /// No description provided for @standarAdd.
  ///
  /// In en, this message translates to:
  /// **'Add standard'**
  String get standarAdd;

  /// No description provided for @standarEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit standard'**
  String get standarEdit;

  /// No description provided for @standarEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reference standards yet'**
  String get standarEmptyTitle;

  /// No description provided for @standarEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first standard using the button below.'**
  String get standarEmptyBody;

  /// No description provided for @standarRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get standarRetry;

  /// No description provided for @standarBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get standarBerlaku;

  /// No description provided for @standarKadaluarsa.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get standarKadaluarsa;

  /// No description provided for @standarDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete reference standard?'**
  String get standarDeleteConfirmTitle;

  /// No description provided for @standarDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{nama}\" will be permanently deleted.'**
  String standarDeleteConfirmBody(String nama);

  /// No description provided for @standarDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {pesan}'**
  String standarDeleteFailed(String pesan);

  /// No description provided for @standarSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {pesan}'**
  String standarSaveFailed(String pesan);

  /// No description provided for @standarFaktorCakupanInvalid.
  ///
  /// In en, this message translates to:
  /// **'Coverage factor (k) must be at least 1 — usually 2.'**
  String get standarFaktorCakupanInvalid;

  /// No description provided for @standarNama.
  ///
  /// In en, this message translates to:
  /// **'Standard name'**
  String get standarNama;

  /// No description provided for @standarMerk.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get standarMerk;

  /// No description provided for @standarModel.
  ///
  /// In en, this message translates to:
  /// **'Model/Type'**
  String get standarModel;

  /// No description provided for @standarSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get standarSerialNumber;

  /// No description provided for @standarNoSertifikat.
  ///
  /// In en, this message translates to:
  /// **'Certificate no.'**
  String get standarNoSertifikat;

  /// No description provided for @standarTertelusurKe.
  ///
  /// In en, this message translates to:
  /// **'Traceable to'**
  String get standarTertelusurKe;

  /// No description provided for @standarTertelusurKeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. SNSU-BSN'**
  String get standarTertelusurKeHint;

  /// No description provided for @standarBerlakuSampai.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get standarBerlakuSampai;

  /// No description provided for @standarKetidakpastianTitle.
  ///
  /// In en, this message translates to:
  /// **'Uncertainty (from the standard\'s certificate)'**
  String get standarKetidakpastianTitle;

  /// No description provided for @standarKetidakpastian.
  ///
  /// In en, this message translates to:
  /// **'Uncertainty (expanded)'**
  String get standarKetidakpastian;

  /// No description provided for @standarSatuanKetidakpastian.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get standarSatuanKetidakpastian;

  /// No description provided for @standarFaktorCakupan.
  ///
  /// In en, this message translates to:
  /// **'Coverage factor (k)'**
  String get standarFaktorCakupan;

  /// No description provided for @standarDrift.
  ///
  /// In en, this message translates to:
  /// **'Annual drift'**
  String get standarDrift;

  /// No description provided for @standarSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get standarSave;

  /// No description provided for @custTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get custTitle;

  /// No description provided for @custSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search customer name'**
  String get custSearchHint;

  /// No description provided for @custEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get custEmptyTitle;

  /// No description provided for @custEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer using the button below.'**
  String get custEmptyBody;

  /// No description provided for @custLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load customers.'**
  String get custLoadFailed;

  /// No description provided for @custRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get custRetry;

  /// No description provided for @custAdd.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get custAdd;

  /// No description provided for @custEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get custEdit;

  /// No description provided for @custNama.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get custNama;

  /// No description provided for @custAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get custAlamat;

  /// No description provided for @custContactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get custContactPerson;

  /// No description provided for @custTelepon.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get custTelepon;

  /// No description provided for @custEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get custEmail;

  /// No description provided for @custSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get custSave;

  /// No description provided for @custCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get custCancel;

  /// No description provided for @custDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get custDelete;

  /// No description provided for @custDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete customer?'**
  String get custDeleteConfirmTitle;

  /// No description provided for @custDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{nama}\" will be permanently deleted.'**
  String custDeleteConfirmBody(String nama);

  /// No description provided for @custDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {pesan}'**
  String custDeleteFailed(String pesan);

  /// No description provided for @custSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {pesan}'**
  String custSaveFailed(String pesan);

  /// No description provided for @custEquipmentCount.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} devices'**
  String custEquipmentCount(int jumlah);

  /// No description provided for @custFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get custFieldRequired;

  /// No description provided for @calibTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration Input'**
  String get calibTitle;

  /// No description provided for @calibKategori.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get calibKategori;

  /// No description provided for @calibKategoriHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a device category'**
  String get calibKategoriHint;

  /// No description provided for @calibAlat.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get calibAlat;

  /// No description provided for @calibAlatHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a device'**
  String get calibAlatHint;

  /// No description provided for @calibAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'No devices in this category.'**
  String get calibAlatKosong;

  /// No description provided for @calibStandar.
  ///
  /// In en, this message translates to:
  /// **'Reference Standard'**
  String get calibStandar;

  /// No description provided for @calibStandarHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a reference standard'**
  String get calibStandarHint;

  /// No description provided for @calibStandarKadaluarsa.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get calibStandarKadaluarsa;

  /// No description provided for @calibTanggal.
  ///
  /// In en, this message translates to:
  /// **'Calibration date'**
  String get calibTanggal;

  /// No description provided for @calibNomorOrder.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get calibNomorOrder;

  /// No description provided for @calibNomorOrderHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2405.13.A (optional)'**
  String get calibNomorOrderHint;

  /// No description provided for @calibTanggalTerima.
  ///
  /// In en, this message translates to:
  /// **'Equipment received date'**
  String get calibTanggalTerima;

  /// No description provided for @calibLokasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration location'**
  String get calibLokasi;

  /// No description provided for @calibLokasiLab.
  ///
  /// In en, this message translates to:
  /// **'At the lab'**
  String get calibLokasiLab;

  /// No description provided for @calibLokasiOnsite.
  ///
  /// In en, this message translates to:
  /// **'At customer site (onsite)'**
  String get calibLokasiOnsite;

  /// No description provided for @calibSuhuRuang.
  ///
  /// In en, this message translates to:
  /// **'Room temperature (°C)'**
  String get calibSuhuRuang;

  /// No description provided for @calibKelembaban.
  ///
  /// In en, this message translates to:
  /// **'Humidity (%)'**
  String get calibKelembaban;

  /// No description provided for @calibTitikUkur.
  ///
  /// In en, this message translates to:
  /// **'Measurement point {index}'**
  String calibTitikUkur(int index);

  /// No description provided for @calibNilaiTarget.
  ///
  /// In en, this message translates to:
  /// **'Target value'**
  String get calibNilaiTarget;

  /// No description provided for @calibSatuan.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get calibSatuan;

  /// No description provided for @calibPembacaan.
  ///
  /// In en, this message translates to:
  /// **'Reading {index}'**
  String calibPembacaan(int index);

  /// No description provided for @calibTambahTitik.
  ///
  /// In en, this message translates to:
  /// **'Add measurement point'**
  String get calibTambahTitik;

  /// No description provided for @calibHapusTitik.
  ///
  /// In en, this message translates to:
  /// **'Remove measurement point'**
  String get calibHapusTitik;

  /// No description provided for @calibTambahPembacaan.
  ///
  /// In en, this message translates to:
  /// **'+ Add reading'**
  String get calibTambahPembacaan;

  /// No description provided for @calibValidasiKategori.
  ///
  /// In en, this message translates to:
  /// **'Choose a category first.'**
  String get calibValidasiKategori;

  /// No description provided for @calibValidasiAlat.
  ///
  /// In en, this message translates to:
  /// **'Choose a device first.'**
  String get calibValidasiAlat;

  /// No description provided for @calibValidasiStandar.
  ///
  /// In en, this message translates to:
  /// **'Choose a reference standard first.'**
  String get calibValidasiStandar;

  /// No description provided for @calibValidasiAngka.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get calibValidasiAngka;

  /// No description provided for @calibValidasiPembacaan.
  ///
  /// In en, this message translates to:
  /// **'Each measurement point needs at least 2 numeric readings.'**
  String get calibValidasiPembacaan;

  /// No description provided for @calibSimpanDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get calibSimpanDraft;

  /// No description provided for @calibKirimApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get calibKirimApproval;

  /// No description provided for @calibDraftTitikDilewat.
  ///
  /// In en, this message translates to:
  /// **'Draft saved, but {jumlah} rows were not saved because their reference value is still empty. Fill the reference value in if the readings on those rows should be kept.'**
  String calibDraftTitikDilewat(int jumlah);

  /// No description provided for @calibBerhasilDraft.
  ///
  /// In en, this message translates to:
  /// **'Calibration draft saved.'**
  String get calibBerhasilDraft;

  /// No description provided for @calibBerhasilApproval.
  ///
  /// In en, this message translates to:
  /// **'Calibration session submitted for approval.'**
  String get calibBerhasilApproval;

  /// Ditampilkan waktu teknisi menekan Kirim sementara ada rilis wajib. Menyebut Simpan Draft supaya jalan keluarnya kelihatan, bukan cuma penolakannya.
  ///
  /// In en, this message translates to:
  /// **'A mandatory update must be installed before this session can be sent. Save a draft first — your entries are kept.'**
  String get kirimTertahanRilisWajib;

  /// No description provided for @calibGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {pesan}'**
  String calibGagal(String pesan);

  /// No description provided for @calibLoadPilihanGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load category/standard options.'**
  String get calibLoadPilihanGagal;

  /// No description provided for @calibRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get calibRetry;

  /// No description provided for @calibPilihKategoriTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Equipment Category'**
  String get calibPilihKategoriTitle;

  /// No description provided for @calibPilihKategoriSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the measurement group first, then the specific instrument type.'**
  String get calibPilihKategoriSubtitle;

  /// No description provided for @calibKategoriKosong.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get calibKategoriKosong;

  /// No description provided for @calibJumlahAlat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} instrument type{jumlah, plural, =1{} other{s}}'**
  String calibJumlahAlat(int jumlah);

  /// No description provided for @calibPilihInstrumenTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Instrument Type'**
  String get calibPilihInstrumenTitle;

  /// No description provided for @calibInstrumenKosong.
  ///
  /// In en, this message translates to:
  /// **'This category doesn\'t have any calibration capability data yet.'**
  String get calibInstrumenKosong;

  /// No description provided for @calibInstrumenMetodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get calibInstrumenMetodeLabel;

  /// No description provided for @calibCariInstrumenHint.
  ///
  /// In en, this message translates to:
  /// **'Search instrument type...'**
  String get calibCariInstrumenHint;

  /// No description provided for @calibInstrumenTidakDitemukan.
  ///
  /// In en, this message translates to:
  /// **'No matching instrument type.'**
  String get calibInstrumenTidakDitemukan;

  /// No description provided for @calibTambahAlatCta.
  ///
  /// In en, this message translates to:
  /// **'Instrument not on the list? Add it yourself.'**
  String get calibTambahAlatCta;

  /// No description provided for @calibTambahAlatDariCari.
  ///
  /// In en, this message translates to:
  /// **'Add \"{nama}\" as a new instrument'**
  String calibTambahAlatDariCari(String nama);

  /// No description provided for @calibTambahAlatJudul.
  ///
  /// In en, this message translates to:
  /// **'Add Instrument Type'**
  String get calibTambahAlatJudul;

  /// No description provided for @calibTambahAlatLabel.
  ///
  /// In en, this message translates to:
  /// **'INSTRUMENT NAME'**
  String get calibTambahAlatLabel;

  /// No description provided for @calibTambahAlatHint.
  ///
  /// In en, this message translates to:
  /// **'Type it exactly as written on the instrument'**
  String get calibTambahAlatHint;

  /// No description provided for @calibTambahAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'Enter the instrument name first.'**
  String get calibTambahAlatKosong;

  /// No description provided for @calibTambahAlatPeringatanJudul.
  ///
  /// In en, this message translates to:
  /// **'Read this before saving'**
  String get calibTambahAlatPeringatanJudul;

  /// No description provided for @calibTambahAlatPeringatanIsi.
  ///
  /// In en, this message translates to:
  /// **'An instrument you add yourself has no accredited limit from the lab scope yet. The session still runs and the certificate still prints — but the ± figure comes from the generic route, and it can come out SMALLER than what we normally print for registered instruments. Nothing errors out; the number just looks too good. You may still continue, but tell an admin so this instrument gets registered properly.'**
  String get calibTambahAlatPeringatanIsi;

  /// No description provided for @calibTambahAlatSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save & use'**
  String get calibTambahAlatSimpan;

  /// No description provided for @calibTambahAlatBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get calibTambahAlatBatal;

  /// No description provided for @calibTambahAlatBerhasil.
  ///
  /// In en, this message translates to:
  /// **'\"{nama}\" is on the list now — ready to pick.'**
  String calibTambahAlatBerhasil(String nama);

  /// No description provided for @calibTambahAlatKembar.
  ///
  /// In en, this message translates to:
  /// **'\"{nama}\" already exists in this category. Close this box and look for it in the list.'**
  String calibTambahAlatKembar(String nama);

  /// No description provided for @calibTambahAlatGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t add the instrument: {pesan}'**
  String calibTambahAlatGagal(String pesan);

  /// No description provided for @calibInstrumenTanpaCmc.
  ///
  /// In en, this message translates to:
  /// **'No CMC range yet'**
  String get calibInstrumenTanpaCmc;

  /// No description provided for @calibTiNama.
  ///
  /// In en, this message translates to:
  /// **'Temperature Indicator'**
  String get calibTiNama;

  /// No description provided for @calibTiKartuRingkas.
  ///
  /// In en, this message translates to:
  /// **'Two kinds — first pick whether the sensor is calibrated too'**
  String get calibTiKartuRingkas;

  /// No description provided for @calibTiGerbangPengantar.
  ///
  /// In en, this message translates to:
  /// **'First pick whether the sensor is calibrated too. Everything on the next sheet follows this choice — the measuring points, the reference standards, right down to the uncertainty formula. Picking wrong raises no error at all, so settle it here.'**
  String get calibTiGerbangPengantar;

  /// No description provided for @calibTiTanpaSensorJudul.
  ///
  /// In en, this message translates to:
  /// **'Without Sensor'**
  String get calibTiTanpaSensorJudul;

  /// No description provided for @calibTiTanpaSensorKeterangan.
  ///
  /// In en, this message translates to:
  /// **'The sensor is NOT calibrated. The calibrator is wired into the indicator terminals and stands in for the sensor, so only the indicator reading is checked.'**
  String get calibTiTanpaSensorKeterangan;

  /// No description provided for @calibTiDenganSensorJudul.
  ///
  /// In en, this message translates to:
  /// **'With Sensor'**
  String get calibTiDenganSensorJudul;

  /// No description provided for @calibTiDenganSensorKeterangan.
  ///
  /// In en, this message translates to:
  /// **'The sensor IS calibrated. Sensor and indicator are checked as one chain — the sensor goes into the medium alongside the reference thermometer, so the reading covers the whole chain.'**
  String get calibTiDenganSensorKeterangan;

  /// No description provided for @calibTiRentang.
  ///
  /// In en, this message translates to:
  /// **'Measuring range {rentang}'**
  String calibTiRentang(String rentang);

  /// No description provided for @calibTiCmc.
  ///
  /// In en, this message translates to:
  /// **'CMC {cmc} · {jumlah, plural, =1{1 capability row} other{{jumlah} capability rows}}'**
  String calibTiCmc(String cmc, int jumlah);

  /// No description provided for @calibTiBelumSiap.
  ///
  /// In en, this message translates to:
  /// **'Not on this server yet'**
  String get calibTiBelumSiap;

  /// No description provided for @calibTiBelumSiapPesan.
  ///
  /// In en, this message translates to:
  /// **'The \"{varian}\" worksheet is not on the server in use yet. Tell an admin first — forcing it open now would hand you another instrument\'s sheet, and nothing would error out.'**
  String calibTiBelumSiapPesan(String varian);

  /// No description provided for @phCalibTitle.
  ///
  /// In en, this message translates to:
  /// **'pH Meter Calibration'**
  String get phCalibTitle;

  /// No description provided for @phCalibThermohygro.
  ///
  /// In en, this message translates to:
  /// **'Thermohygrometer used'**
  String get phCalibThermohygro;

  /// No description provided for @phCalibThermohygroHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. TH-3'**
  String get phCalibThermohygroHint;

  /// No description provided for @phCalibThermohygroCustom.
  ///
  /// In en, this message translates to:
  /// **'Other (enter manually)'**
  String get phCalibThermohygroCustom;

  /// No description provided for @phCalibStandarSesi.
  ///
  /// In en, this message translates to:
  /// **'Reference Standard (Thermometer & Sensor)'**
  String get phCalibStandarSesi;

  /// No description provided for @phCalibStandarSesiHint.
  ///
  /// In en, this message translates to:
  /// **'Used for environmental conditions (temp/humidity)'**
  String get phCalibStandarSesiHint;

  /// No description provided for @phCalibStandarBuffer.
  ///
  /// In en, this message translates to:
  /// **'Buffer standard for this point'**
  String get phCalibStandarBuffer;

  /// No description provided for @phCalibStandarBufferHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a buffer solution'**
  String get phCalibStandarBufferHint;

  /// No description provided for @phCalibValidasiStandarBuffer.
  ///
  /// In en, this message translates to:
  /// **'Choose a buffer standard for every point (4, 7, 10) first.'**
  String get phCalibValidasiStandarBuffer;

  /// No description provided for @phCalibKondisiLingkungan.
  ///
  /// In en, this message translates to:
  /// **'Environmental Conditions'**
  String get phCalibKondisiLingkungan;

  /// No description provided for @phCalibSuhuAwal.
  ///
  /// In en, this message translates to:
  /// **'Start temperature (°C)'**
  String get phCalibSuhuAwal;

  /// No description provided for @phCalibSuhuAkhir.
  ///
  /// In en, this message translates to:
  /// **'End temperature (°C)'**
  String get phCalibSuhuAkhir;

  /// No description provided for @phCalibKelembabanAwal.
  ///
  /// In en, this message translates to:
  /// **'Start humidity (%)'**
  String get phCalibKelembabanAwal;

  /// No description provided for @phCalibKelembabanAkhir.
  ///
  /// In en, this message translates to:
  /// **'End humidity (%)'**
  String get phCalibKelembabanAkhir;

  /// No description provided for @phCalibTitikBuffer.
  ///
  /// In en, this message translates to:
  /// **'pH {label} buffer'**
  String phCalibTitikBuffer(String label);

  /// No description provided for @phCalibNilaiStandar.
  ///
  /// In en, this message translates to:
  /// **'Reference value (temp-corrected)'**
  String get phCalibNilaiStandar;

  /// No description provided for @phCalibNilaiStandarHelper.
  ///
  /// In en, this message translates to:
  /// **'Copy from the worksheet — the buffer value after temperature correction, not the round number.'**
  String get phCalibNilaiStandarHelper;

  /// No description provided for @phCalibNilaiStandarSebelum.
  ///
  /// In en, this message translates to:
  /// **'As-found reference value'**
  String get phCalibNilaiStandarSebelum;

  /// No description provided for @phCalibSebelumAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Before adjustment (as found)'**
  String get phCalibSebelumAdjustment;

  /// No description provided for @phCalibSesudahAdjustment.
  ///
  /// In en, this message translates to:
  /// **'After adjustment (as left)'**
  String get phCalibSesudahAdjustment;

  /// No description provided for @phCalibIdMerk.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get phCalibIdMerk;

  /// No description provided for @phCalibIdType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get phCalibIdType;

  /// No description provided for @phCalibIdNoSeri.
  ///
  /// In en, this message translates to:
  /// **'Serial no.'**
  String get phCalibIdNoSeri;

  /// No description provided for @phCalibIdRentang.
  ///
  /// In en, this message translates to:
  /// **'Measuring range'**
  String get phCalibIdRentang;

  /// No description provided for @phCalibIdResolusi.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get phCalibIdResolusi;

  /// No description provided for @phCalibIdCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get phCalibIdCustomer;

  /// No description provided for @phCalibFotoMembaca.
  ///
  /// In en, this message translates to:
  /// **'Reading the numbers from your photo…'**
  String get phCalibFotoMembaca;

  /// No description provided for @phCalibIdentitasCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get phCalibIdentitasCustomer;

  /// No description provided for @phCalibIdNamaAlat.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get phCalibIdNamaAlat;

  /// No description provided for @phCalibIdKapasitasMax.
  ///
  /// In en, this message translates to:
  /// **'Max. capacity'**
  String get phCalibIdKapasitasMax;

  /// No description provided for @phCalibIdAlamatCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer address'**
  String get phCalibIdAlamatCustomer;

  /// No description provided for @phCalibIdCertificateNumber.
  ///
  /// In en, this message translates to:
  /// **'Certificate no.'**
  String get phCalibIdCertificateNumber;

  /// No description provided for @phCalibIdOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order no.'**
  String get phCalibIdOrderNumber;

  /// No description provided for @phCalibIdTechnicianId.
  ///
  /// In en, this message translates to:
  /// **'Technician ID'**
  String get phCalibIdTechnicianId;

  /// No description provided for @phCalibIdCalibrationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calibration method'**
  String get phCalibIdCalibrationMethod;

  /// No description provided for @phCalibIssuanceDate.
  ///
  /// In en, this message translates to:
  /// **'Issuance date'**
  String get phCalibIssuanceDate;

  /// No description provided for @phCalibCalculatedBy.
  ///
  /// In en, this message translates to:
  /// **'Calculated by (initials)'**
  String get phCalibCalculatedBy;

  /// No description provided for @phCalibCalculatedByHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. NR'**
  String get phCalibCalculatedByHint;

  /// No description provided for @phCalibSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by (full name)'**
  String get phCalibSignedBy;

  /// No description provided for @phCalibSignedByHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex Misramto'**
  String get phCalibSignedByHint;

  /// No description provided for @phCalibLiveJudul.
  ///
  /// In en, this message translates to:
  /// **'Point at the table'**
  String get phCalibLiveJudul;

  /// No description provided for @phCalibLivePetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the worksheet table. Numbers that are recognised will float on screen.'**
  String get phCalibLivePetunjuk;

  /// No description provided for @phCalibLivePakai.
  ///
  /// In en, this message translates to:
  /// **'Use these numbers'**
  String get phCalibLivePakai;

  /// No description provided for @phCalibLiveTanpaKamera.
  ///
  /// In en, this message translates to:
  /// **'No camera found on this phone. You can still type the values in.'**
  String get phCalibLiveTanpaKamera;

  /// No description provided for @phCalibCaraJudul.
  ///
  /// In en, this message translates to:
  /// **'How do you want to fill this in?'**
  String get phCalibCaraJudul;

  /// No description provided for @phCalibCaraSub.
  ///
  /// In en, this message translates to:
  /// **'Pick once. You can still use the camera button later on the data page.'**
  String get phCalibCaraSub;

  /// No description provided for @phCalibCaraFoto.
  ///
  /// In en, this message translates to:
  /// **'Photograph the worksheet'**
  String get phCalibCaraFoto;

  /// No description provided for @phCalibCaraFotoKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Snap the filled-in table — the fields populate automatically'**
  String get phCalibCaraFotoKeterangan;

  /// No description provided for @phCalibCaraManual.
  ///
  /// In en, this message translates to:
  /// **'Type it in'**
  String get phCalibCaraManual;

  /// No description provided for @phCalibCaraManualKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Fill each field yourself'**
  String get phCalibCaraManualKeterangan;

  /// No description provided for @phCalibCaraCatatan.
  ///
  /// In en, this message translates to:
  /// **'Values from a photo must still be checked before submitting. An issued certificate cannot be changed.'**
  String get phCalibCaraCatatan;

  /// No description provided for @phCalibFotoHeaderHasil.
  ///
  /// In en, this message translates to:
  /// **'Plus {jumlah} fields outside the table (conditions, notes, standards used) — please check them.'**
  String phCalibFotoHeaderHasil(int jumlah);

  /// No description provided for @phCalibOcrBelumDikonfirmasi.
  ///
  /// In en, this message translates to:
  /// **'From camera — please check'**
  String get phCalibOcrBelumDikonfirmasi;

  /// No description provided for @phCalibOcrKonfirmasi.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get phCalibOcrKonfirmasi;

  /// No description provided for @phCalibPembacaanKe.
  ///
  /// In en, this message translates to:
  /// **'Reading {index}'**
  String phCalibPembacaanKe(int index);

  /// No description provided for @phCalibSuhu.
  ///
  /// In en, this message translates to:
  /// **'Temp.'**
  String get phCalibSuhu;

  /// No description provided for @phCalibValidasiLingkungan.
  ///
  /// In en, this message translates to:
  /// **'Fill in the environmental conditions (temperature & humidity) first.'**
  String get phCalibValidasiLingkungan;

  /// No description provided for @phCalibValidasiPembacaan.
  ///
  /// In en, this message translates to:
  /// **'Each buffer point needs at least {minimum} valid after-adjustment readings.'**
  String phCalibValidasiPembacaan(int minimum);

  /// No description provided for @phCalibValidasiNilaiAcuan.
  ///
  /// In en, this message translates to:
  /// **'Fill in the temperature-corrected reference value for every buffer point.'**
  String get phCalibValidasiNilaiAcuan;

  /// No description provided for @phCalibLangkahIdentitas.
  ///
  /// In en, this message translates to:
  /// **'Identity & conditions'**
  String get phCalibLangkahIdentitas;

  /// No description provided for @phCalibLangkahHasil.
  ///
  /// In en, this message translates to:
  /// **'Calibration results'**
  String get phCalibLangkahHasil;

  /// No description provided for @phCalibLangkahKe.
  ///
  /// In en, this message translates to:
  /// **'Step {nomor} of {total}'**
  String phCalibLangkahKe(int nomor, int total);

  /// No description provided for @phCalibIdentitasAlat.
  ///
  /// In en, this message translates to:
  /// **'Instrument Identity'**
  String get phCalibIdentitasAlat;

  /// No description provided for @phCalibPengerjaan.
  ///
  /// In en, this message translates to:
  /// **'Job Details'**
  String get phCalibPengerjaan;

  /// No description provided for @phCalibPelangganOtomatis.
  ///
  /// In en, this message translates to:
  /// **'Customer details follow the selected instrument — the certificate is filed under the right company automatically.'**
  String get phCalibPelangganOtomatis;

  /// No description provided for @phCalibKoreksiSuhu.
  ///
  /// In en, this message translates to:
  /// **'Temperature correction (°C)'**
  String get phCalibKoreksiSuhu;

  /// No description provided for @phCalibKoreksiKelembaban.
  ///
  /// In en, this message translates to:
  /// **'Humidity correction (%)'**
  String get phCalibKoreksiKelembaban;

  /// No description provided for @phCalibU95Suhu.
  ///
  /// In en, this message translates to:
  /// **'Temperature U95%'**
  String get phCalibU95Suhu;

  /// No description provided for @phCalibU95Kelembaban.
  ///
  /// In en, this message translates to:
  /// **'Humidity U95%'**
  String get phCalibU95Kelembaban;

  /// No description provided for @phCalibDariSertifikatTh.
  ///
  /// In en, this message translates to:
  /// **'From the thermohygrometer certificate — the server derives the environmental U95% from these.'**
  String get phCalibDariSertifikatTh;

  /// No description provided for @phCalibLanjutkan.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get phCalibLanjutkan;

  /// No description provided for @phCalibKembali.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get phCalibKembali;

  /// No description provided for @phCalibDisertifikasi.
  ///
  /// In en, this message translates to:
  /// **'Certified'**
  String get phCalibDisertifikasi;

  /// No description provided for @phCalibDokumentasi.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get phCalibDokumentasi;

  /// No description provided for @phCalibDihitungServer.
  ///
  /// In en, this message translates to:
  /// **'Averages, uncertainty budget, environmental U95% and the PASS/FAIL call are all computed by the server.'**
  String get phCalibDihitungServer;

  /// No description provided for @phCalibOpsional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get phCalibOpsional;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Due-date reminders & approval updates will show up here.'**
  String get notifEmptyBody;

  /// No description provided for @notifLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications.'**
  String get notifLoadFailed;

  /// No description provided for @notifSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get notifSessionExpired;

  /// No description provided for @notifRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get notifRetry;

  /// No description provided for @notifMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'Marked as read.'**
  String get notifMarkedRead;

  /// No description provided for @notifTypeDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get notifTypeDueDate;

  /// No description provided for @notifTypeApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get notifTypeApproval;

  /// No description provided for @notifTypeRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get notifTypeRevision;

  /// No description provided for @teknisiTitle.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get teknisiTitle;

  /// No description provided for @teknisiFilterSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teknisiFilterSemua;

  /// No description provided for @teknisiFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teknisiFilterPending;

  /// No description provided for @teknisiFilterAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get teknisiFilterAktif;

  /// No description provided for @teknisiFilterNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get teknisiFilterNonaktif;

  /// No description provided for @teknisiKosong.
  ///
  /// In en, this message translates to:
  /// **'No accounts in this filter yet.'**
  String get teknisiKosong;

  /// No description provided for @teknisiLoadGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts.'**
  String get teknisiLoadGagal;

  /// No description provided for @teknisiRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get teknisiRetry;

  /// No description provided for @teknisiSetujui.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get teknisiSetujui;

  /// No description provided for @teknisiTolak.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get teknisiTolak;

  /// No description provided for @certKirimEmail.
  ///
  /// In en, this message translates to:
  /// **'Send to customer'**
  String get certKirimEmail;

  /// No description provided for @emailTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Certificate'**
  String get emailTitle;

  /// No description provided for @emailHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only admins can send certificates.'**
  String get emailHanyaAdmin;

  /// No description provided for @emailKeLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get emailKeLabel;

  /// No description provided for @emailKeHint.
  ///
  /// In en, this message translates to:
  /// **'customer@company.com'**
  String get emailKeHint;

  /// No description provided for @emailCcLabel.
  ///
  /// In en, this message translates to:
  /// **'Cc (optional)'**
  String get emailCcLabel;

  /// No description provided for @emailPisahKoma.
  ///
  /// In en, this message translates to:
  /// **'Separate multiple addresses with commas. Max {maks} each.'**
  String emailPisahKoma(int maks);

  /// No description provided for @emailKirim.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get emailKirim;

  /// Shown while POST /certificates/{id}/kirim-email is in flight. The call is synchronous on purpose, so this can take a while.
  ///
  /// In en, this message translates to:
  /// **'Sending — this waits until the mail server actually accepts it.'**
  String get emailMengirim;

  /// No description provided for @emailTerkirim.
  ///
  /// In en, this message translates to:
  /// **'Certificate sent.'**
  String get emailTerkirim;

  /// No description provided for @emailKeKosong.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one recipient.'**
  String get emailKeKosong;

  /// No description provided for @emailAlamatSalah.
  ///
  /// In en, this message translates to:
  /// **'Not a valid email address: {alamat}'**
  String emailAlamatSalah(String alamat);

  /// No description provided for @emailKebanyakan.
  ///
  /// In en, this message translates to:
  /// **'Max {maks} addresses.'**
  String emailKebanyakan(int maks);

  /// No description provided for @emailRiwayatJudul.
  ///
  /// In en, this message translates to:
  /// **'Send history'**
  String get emailRiwayatJudul;

  /// No description provided for @emailRiwayatKosong.
  ///
  /// In en, this message translates to:
  /// **'Never sent yet.'**
  String get emailRiwayatKosong;

  /// No description provided for @emailRiwayatBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get emailRiwayatBerhasil;

  /// No description provided for @emailRiwayatGagal.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get emailRiwayatGagal;

  /// No description provided for @emailRiwayatOleh.
  ///
  /// In en, this message translates to:
  /// **'by {nama}'**
  String emailRiwayatOleh(String nama);

  /// No description provided for @emailGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the send history.'**
  String get emailGagalMuat;

  /// No description provided for @emailRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get emailRetry;

  /// No description provided for @emailFormatJudul.
  ///
  /// In en, this message translates to:
  /// **'What to send'**
  String get emailFormatJudul;

  /// No description provided for @emailFormatPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get emailFormatPdf;

  /// No description provided for @emailFormatExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get emailFormatExcel;

  /// No description provided for @emailFormatTautan.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get emailFormatTautan;

  /// No description provided for @emailFormatPdfKet.
  ///
  /// In en, this message translates to:
  /// **'The official document, attached to the email.'**
  String get emailFormatPdfKet;

  /// No description provided for @emailFormatExcelKet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet version, attached — for customers who process the data further.'**
  String get emailFormatExcelKet;

  /// No description provided for @emailFormatTautanKet.
  ///
  /// In en, this message translates to:
  /// **'Verification link only, no attachment. The customer downloads it from that page.'**
  String get emailFormatTautanKet;

  /// No description provided for @ttdTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate Signature'**
  String get ttdTitle;

  /// No description provided for @ttdHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only admins can manage the certificate signature.'**
  String get ttdHanyaAdmin;

  /// No description provided for @ttdBelumAda.
  ///
  /// In en, this message translates to:
  /// **'No signature uploaded yet'**
  String get ttdBelumAda;

  /// No description provided for @ttdBelumAdaIsi.
  ///
  /// In en, this message translates to:
  /// **'Certificates will print without a signature until one is uploaded.'**
  String get ttdBelumAdaIsi;

  /// No description provided for @ttdUnggah.
  ///
  /// In en, this message translates to:
  /// **'Upload signature'**
  String get ttdUnggah;

  /// No description provided for @ttdGanti.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get ttdGanti;

  /// No description provided for @ttdHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get ttdHapus;

  /// No description provided for @ttdHapusKonfirmJudul.
  ///
  /// In en, this message translates to:
  /// **'Delete the signature?'**
  String get ttdHapusKonfirmJudul;

  /// No description provided for @ttdHapusKonfirmIsi.
  ///
  /// In en, this message translates to:
  /// **'New certificates will print without a signature until you upload another one. Certificates already issued keep theirs.'**
  String get ttdHapusKonfirmIsi;

  /// No description provided for @ttdHanyaPng.
  ///
  /// In en, this message translates to:
  /// **'PNG only — JPG has no transparent background, so it prints as a white box covering the signature line.'**
  String get ttdHanyaPng;

  /// No description provided for @ttdPosisiJudul.
  ///
  /// In en, this message translates to:
  /// **'Print position'**
  String get ttdPosisiJudul;

  /// No description provided for @ttdPosisiIsi.
  ///
  /// In en, this message translates to:
  /// **'Applies to every certificate, not just one. Already-issued certificates keep the position they were printed with.'**
  String get ttdPosisiIsi;

  /// No description provided for @ttdGeserX.
  ///
  /// In en, this message translates to:
  /// **'Horizontal ({nilai} mm)'**
  String ttdGeserX(String nilai);

  /// No description provided for @ttdGeserY.
  ///
  /// In en, this message translates to:
  /// **'Vertical ({nilai} mm)'**
  String ttdGeserY(String nilai);

  /// No description provided for @ttdLebar.
  ///
  /// In en, this message translates to:
  /// **'Width ({nilai} mm)'**
  String ttdLebar(String nilai);

  /// No description provided for @ttdArahX.
  ///
  /// In en, this message translates to:
  /// **'negative = left'**
  String get ttdArahX;

  /// Critical: backend treats positive geser_y_mm as UP, opposite of screen coordinates.
  ///
  /// In en, this message translates to:
  /// **'positive = up'**
  String get ttdArahY;

  /// No description provided for @ttdSimpanPosisi.
  ///
  /// In en, this message translates to:
  /// **'Save position'**
  String get ttdSimpanPosisi;

  /// No description provided for @ttdPosisiTersimpan.
  ///
  /// In en, this message translates to:
  /// **'Print position saved.'**
  String get ttdPosisiTersimpan;

  /// No description provided for @ttdTerunggah.
  ///
  /// In en, this message translates to:
  /// **'Signature uploaded.'**
  String get ttdTerunggah;

  /// No description provided for @ttdTerhapus.
  ///
  /// In en, this message translates to:
  /// **'Signature deleted.'**
  String get ttdTerhapus;

  /// No description provided for @ttdGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the signature settings.'**
  String get ttdGagalMuat;

  /// No description provided for @ttdRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get ttdRetry;

  /// No description provided for @teknisiResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get teknisiResetPassword;

  /// Admin-only action on the Technician Data screen. Exists because password reset goes through email while login uses the employee ID, so a typo'd email locks the person out permanently unless an admin can correct it.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get teknisiEdit;

  /// No description provided for @teknisiEditJudul.
  ///
  /// In en, this message translates to:
  /// **'Edit {nama}'**
  String teknisiEditJudul(String nama);

  /// No description provided for @teknisiEditNama.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get teknisiEditNama;

  /// No description provided for @teknisiEditEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get teknisiEditEmail;

  /// No description provided for @teknisiEditEmployeeId.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get teknisiEditEmployeeId;

  /// No description provided for @teknisiEditDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department (optional)'**
  String get teknisiEditDepartment;

  /// No description provided for @teknisiEditRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teknisiEditRole;

  /// No description provided for @teknisiEditSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get teknisiEditSimpan;

  /// No description provided for @teknisiEditNamaKosong.
  ///
  /// In en, this message translates to:
  /// **'Name can\'t be empty.'**
  String get teknisiEditNamaKosong;

  /// No description provided for @teknisiEditEmailKosong.
  ///
  /// In en, this message translates to:
  /// **'Email can\'t be empty.'**
  String get teknisiEditEmailKosong;

  /// No description provided for @teknisiEditEmailSalah.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like an email address.'**
  String get teknisiEditEmailSalah;

  /// No description provided for @teknisiEditEmployeeIdKosong.
  ///
  /// In en, this message translates to:
  /// **'Employee ID can\'t be empty — it\'s what they log in with.'**
  String get teknisiEditEmployeeIdKosong;

  /// No description provided for @teknisiDiubah.
  ///
  /// In en, this message translates to:
  /// **'Account updated.'**
  String get teknisiDiubah;

  /// No description provided for @teknisiPilihRole.
  ///
  /// In en, this message translates to:
  /// **'Choose a role for this account'**
  String get teknisiPilihRole;

  /// No description provided for @teknisiPilihRoleBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get teknisiPilihRoleBatal;

  /// No description provided for @teknisiDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Account approved.'**
  String get teknisiDisetujui;

  /// No description provided for @teknisiDitolak.
  ///
  /// In en, this message translates to:
  /// **'Account deactivated.'**
  String get teknisiDitolak;

  /// No description provided for @teknisiPasswordDireset.
  ///
  /// In en, this message translates to:
  /// **'Password reset. Tell the new password to the account owner directly.'**
  String get teknisiPasswordDireset;

  /// No description provided for @teknisiResetPasswordJudul.
  ///
  /// In en, this message translates to:
  /// **'Reset account password'**
  String get teknisiResetPasswordJudul;

  /// No description provided for @teknisiResetPasswordIsi.
  ///
  /// In en, this message translates to:
  /// **'Set a new password for {nama}. Their sessions on every device will be revoked.'**
  String teknisiResetPasswordIsi(String nama);

  /// No description provided for @teknisiResetPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get teknisiResetPasswordLabel;

  /// No description provided for @teknisiResetPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters. The backend sends no email — tell them directly.'**
  String get teknisiResetPasswordHelper;

  /// No description provided for @teknisiResetPasswordTerlaluPendek.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get teknisiResetPasswordTerlaluPendek;

  /// No description provided for @teknisiGagal.
  ///
  /// In en, this message translates to:
  /// **'Action failed. Please try again.'**
  String get teknisiGagal;

  /// No description provided for @teknisiKonfirmTolakJudul.
  ///
  /// In en, this message translates to:
  /// **'Deactivate this account?'**
  String get teknisiKonfirmTolakJudul;

  /// No description provided for @teknisiKonfirmTolakIsi.
  ///
  /// In en, this message translates to:
  /// **'They will be signed out of every device and can no longer sign in. Past calibration records stay intact.'**
  String get teknisiKonfirmTolakIsi;

  /// No description provided for @teknisiTanpaEmployeeId.
  ///
  /// In en, this message translates to:
  /// **'No employee ID'**
  String get teknisiTanpaEmployeeId;

  /// No description provided for @teknisiHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only admins can manage accounts.'**
  String get teknisiHanyaAdmin;

  /// No description provided for @menuUtama.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get menuUtama;

  /// No description provided for @menuMasterData.
  ///
  /// In en, this message translates to:
  /// **'Master Data'**
  String get menuMasterData;

  /// No description provided for @menuPengaturan.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuPengaturan;

  /// No description provided for @sheetTutup.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get sheetTutup;

  /// No description provided for @sheetCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sheetCobaLagi;

  /// No description provided for @sheetKirimBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Sent!'**
  String get sheetKirimBerhasil;

  /// No description provided for @sheetKirimBerhasilPesan.
  ///
  /// In en, this message translates to:
  /// **'The session is now in the admin approval queue.'**
  String get sheetKirimBerhasilPesan;

  /// No description provided for @sheetKirimGagal.
  ///
  /// In en, this message translates to:
  /// **'There is a problem'**
  String get sheetKirimGagal;

  /// No description provided for @sheetDraftBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get sheetDraftBerhasil;

  /// No description provided for @sheetDraftBerhasilPesan.
  ///
  /// In en, this message translates to:
  /// **'You can pick it up again anytime from history.'**
  String get sheetDraftBerhasilPesan;

  /// No description provided for @phCalibTitikLengkap.
  ///
  /// In en, this message translates to:
  /// **'This point is complete'**
  String get phCalibTitikLengkap;

  /// No description provided for @dashCalibrationDone.
  ///
  /// In en, this message translates to:
  /// **'Calibrations done'**
  String get dashCalibrationDone;

  /// No description provided for @dashWorkChart.
  ///
  /// In en, this message translates to:
  /// **'Workload trend'**
  String get dashWorkChart;

  /// No description provided for @tugasTitle.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get tugasTitle;

  /// No description provided for @tugasKosong.
  ///
  /// In en, this message translates to:
  /// **'No equipment assigned to you yet.'**
  String get tugasKosong;

  /// No description provided for @tugasLoadGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load your task queue.'**
  String get tugasLoadGagal;

  /// No description provided for @tugasRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tugasRetry;

  /// No description provided for @tugasJumlahAlat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} items'**
  String tugasJumlahAlat(int jumlah);

  /// No description provided for @tugasTelat.
  ///
  /// In en, this message translates to:
  /// **'Past due date'**
  String get tugasTelat;

  /// No description provided for @tugasMasuk.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get tugasMasuk;

  /// No description provided for @tugasJanji.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get tugasJanji;

  /// No description provided for @tugasBelumDitugaskan.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get tugasBelumDitugaskan;

  /// No description provided for @dashSummaryOrg.
  ///
  /// In en, this message translates to:
  /// **'Organization summary'**
  String get dashSummaryOrg;

  /// No description provided for @dashSummaryYours.
  ///
  /// In en, this message translates to:
  /// **'Your summary'**
  String get dashSummaryYours;

  /// No description provided for @snackAddDeviceSoon.
  ///
  /// In en, this message translates to:
  /// **'Adding devices is planned for week 3.'**
  String get snackAddDeviceSoon;

  /// No description provided for @dashStartPhCalibration.
  ///
  /// In en, this message translates to:
  /// **'pH meter calibration'**
  String get dashStartPhCalibration;

  /// No description provided for @lkTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration Worksheet'**
  String get lkTitle;

  /// No description provided for @lkSubtitleDraft.
  ///
  /// In en, this message translates to:
  /// **'Continue draft'**
  String get lkSubtitleDraft;

  /// No description provided for @lkSubtitleRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revise — returned by admin'**
  String get lkSubtitleRevisi;

  /// No description provided for @lkLoadGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the worksheet form.'**
  String get lkLoadGagal;

  /// No description provided for @lkRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get lkRetry;

  /// No description provided for @lkPilihAlat.
  ///
  /// In en, this message translates to:
  /// **'Choose equipment'**
  String get lkPilihAlat;

  /// No description provided for @lkAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'No equipment available yet.'**
  String get lkAlatKosong;

  /// No description provided for @lkRuanganGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the room list.'**
  String get lkRuanganGagal;

  /// Contoh isian di bawah kotak nama tempat sesi Insitu. Yang dipakai nama pelanggan yang didatangi — itu yang kecetak di sertifikat sebagai Calibration Location : Insitu (PT. Niaga Contoh).
  ///
  /// In en, this message translates to:
  /// **'Example: PT. Niaga Contoh'**
  String get lkContohNamaTempat;

  /// No description provided for @lkDrafTidakTersimpan.
  ///
  /// In en, this message translates to:
  /// **'Draft is not saved on this phone.'**
  String get lkDrafTidakTersimpan;

  /// No description provided for @pindaiAwanKoneksiAman.
  ///
  /// In en, this message translates to:
  /// **'Secure connection failed. Check the phone\'s date & time.'**
  String get pindaiAwanKoneksiAman;

  /// No description provided for @lkBelumPilihAlat.
  ///
  /// In en, this message translates to:
  /// **'Choose the equipment first — the identity and owner fields fill in automatically.'**
  String get lkBelumPilihAlat;

  /// No description provided for @lkOtomatis.
  ///
  /// In en, this message translates to:
  /// **'Filled automatically'**
  String get lkOtomatis;

  /// No description provided for @lkLegendaJudul.
  ///
  /// In en, this message translates to:
  /// **'What the field colors mean'**
  String get lkLegendaJudul;

  /// No description provided for @lkLegendaRingkasWajib.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get lkLegendaRingkasWajib;

  /// No description provided for @lkLegendaRingkasTerisi.
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get lkLegendaRingkasTerisi;

  /// No description provided for @lkLegendaRingkasOpsional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get lkLegendaRingkasOpsional;

  /// No description provided for @lkLegendaRingkasOtomatis.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get lkLegendaRingkasOtomatis;

  /// No description provided for @lkLegendaWajibKosongJudul.
  ///
  /// In en, this message translates to:
  /// **'Required, still empty (red, * mark)'**
  String get lkLegendaWajibKosongJudul;

  /// No description provided for @lkLegendaWajibKosongIsi.
  ///
  /// In en, this message translates to:
  /// **'Fill this in before sending. A figure-deciding column left empty on a row you used blocks the send. An empty equipment identity (serial number, brand, type, …) does not block the send, but it is printed on the certificate — complete it.'**
  String get lkLegendaWajibKosongIsi;

  /// No description provided for @lkLegendaWajibTerisiJudul.
  ///
  /// In en, this message translates to:
  /// **'Required, filled (soft green)'**
  String get lkLegendaWajibTerisiJudul;

  /// No description provided for @lkLegendaWajibTerisiIsi.
  ///
  /// In en, this message translates to:
  /// **'Already filled in. Nothing more to do here.'**
  String get lkLegendaWajibTerisiIsi;

  /// No description provided for @lkLegendaOpsionalJudul.
  ///
  /// In en, this message translates to:
  /// **'Optional (no color)'**
  String get lkLegendaOpsionalJudul;

  /// No description provided for @lkLegendaOpsionalIsi.
  ///
  /// In en, this message translates to:
  /// **'Can stay empty. A draft can always be saved half-finished.'**
  String get lkLegendaOpsionalIsi;

  /// No description provided for @lkLegendaOtomatisJudul.
  ///
  /// In en, this message translates to:
  /// **'Automatic (blue-grey)'**
  String get lkLegendaOtomatisJudul;

  /// No description provided for @lkLegendaOtomatisIsi.
  ///
  /// In en, this message translates to:
  /// **'Calculated by the server or read-only (e.g. Order Number). You cannot edit it here.'**
  String get lkLegendaOtomatisIsi;

  /// No description provided for @lkLegendaIdentitas.
  ///
  /// In en, this message translates to:
  /// **'Equipment identity printed on the certificate (serial number, brand, type, capacity, resolution, location, calibration date, customer) is colored by its content: green when filled, orange while empty. A lock icon = filled automatically from the equipment record; if empty, complete it in the equipment record.'**
  String get lkLegendaIdentitas;

  /// No description provided for @lkLengkapiDiDataAlat.
  ///
  /// In en, this message translates to:
  /// **'Complete it in the equipment record'**
  String get lkLengkapiDiDataAlat;

  /// No description provided for @lkLegendaTanda.
  ///
  /// In en, this message translates to:
  /// **'A * after a label also marks a required field or an equipment identity, so the meaning does not depend on color alone. Only fields the app checks before sending and equipment identities printed on the certificate are marked.'**
  String get lkLegendaTanda;

  /// No description provided for @lkKosong.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get lkKosong;

  /// No description provided for @lkPilihTanggal.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get lkPilihTanggal;

  /// No description provided for @lkHapusTanggal.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get lkHapusTanggal;

  /// Judul tabel kondisi lingkungan di lembar kerja.
  ///
  /// In en, this message translates to:
  /// **'Environment Condition'**
  String get lkKondisiLingkungan;

  /// Kepala kolom waktu (First/End) di tabel kondisi lingkungan.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get lkWaktu;

  /// Kepala kolom suhu di tabel kondisi lingkungan.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get lkSuhu;

  /// Kepala kolom kelembaban di tabel kondisi lingkungan.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get lkKelembaban;

  /// Kepala kolom tekanan udara di tabel kondisi lingkungan. Cuma muncul buat Gas Detector.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get lkTekanan;

  /// Baris pengukuran awal di tabel kondisi lingkungan.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get lkAwal;

  /// Baris pengukuran akhir di tabel kondisi lingkungan.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get lkAkhir;

  /// Out-of-memory while decoding/processing a scan photo on a low-RAM phone.
  ///
  /// In en, this message translates to:
  /// **'The photo is too large for this phone. Please take it again.'**
  String get lkGalatFotoTerlaluBesar;

  /// Pesan waktu foto gagal didekode atau pindai gagal karena sebab tak terduga.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be read. Try taking it again.'**
  String get lkPindaiGagalFoto;

  /// Pesan waktu template belum punya koordinat sel.
  ///
  /// In en, this message translates to:
  /// **'This sheet\'s cell coordinates are not on the server yet.'**
  String get lkPindaiTanpaGeometri;

  /// Pesan waktu empat penanda sudut tidak ditemukan di foto.
  ///
  /// In en, this message translates to:
  /// **'The four corner markers were not found. Make sure the whole sheet is in frame and well lit.'**
  String get lkPindaiMarkerHilang;

  /// Pesan waktu geometri foto meleset terlalu jauh.
  ///
  /// In en, this message translates to:
  /// **'The photo is too skewed. Shoot it more square-on above the sheet.'**
  String get lkPindaiTerlaluMiring;

  /// No description provided for @lkFotoTabel.
  ///
  /// In en, this message translates to:
  /// **'Photograph this table'**
  String get lkFotoTabel;

  /// No description provided for @lkFotoTabelGagal.
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be read. Take it again.'**
  String get lkFotoTabelGagal;

  /// No description provided for @lkFotoTabelTanpaJangkar.
  ///
  /// In en, this message translates to:
  /// **'No reading could be placed with certainty. Make sure the standard-value column (left) and the repeat headers (numbers 1..5, or X1 / Repeat 1) are in frame — all of them, none cut off. You can still type the values manually.'**
  String get lkFotoTabelTanpaJangkar;

  /// Tabel yang backend-nya menyatakan `simpan_ke: null` (Pembacaan Standard lembar TIDS).
  ///
  /// In en, this message translates to:
  /// **'The numbers in this table are recorded on the sheet but are NOT sent to the server yet — there is no column for them. Keep the paper.'**
  String get lkTabelBelumDisimpan;

  /// Matriks Autoklaf: nggak ada jangkar baris/kolom yang ketemu di foto.
  ///
  /// In en, this message translates to:
  /// **'No reading could be placed with certainty. Make sure the left-hand column of quantity names (Temp. Disk 1, Indikator Pressure, …) and the time-point headers along the top are in frame — all of them, none cut off. A row whose name could not be read is never filled.'**
  String get lkMatriksFotoTanpaJangkar;

  /// Grid Enclosure: foto satu blok set point, tapi nggak ada jangkar baris/kolom yang ketemu.
  ///
  /// In en, this message translates to:
  /// **'No reading could be placed with certainty. Make sure the No. column (the thermocouple numbers, on the left) and the repeat headers along the top are in frame — all of them, none cut off. Rows whose number you have not typed in yet are never filled from a photo.'**
  String get lkGridFotoTanpaJangkar;

  /// No description provided for @lkGridFotoNomorKembar.
  ///
  /// In en, this message translates to:
  /// **'This set point can\'t be photographed: thermocouple number {nomor} is used on more than one row, so there is no way to tell which row a reading belongs to. Fix the duplicated number first.'**
  String lkGridFotoNomorKembar(String nomor);

  /// Foto tabel gagal karena label sub-kolom (mis. cP / °C) nggak kebaca. Sengaja nolak semua, bukan naruh sebagian.
  ///
  /// In en, this message translates to:
  /// **'The {kolom} column header couldn\'t be read, so nothing was filled in — forcing it risks numbers landing in the neighbouring column unnoticed. Retake the photo with the unit row of the table header in frame.'**
  String lkFotoTabelKolomHilang(String kolom);

  /// No description provided for @lkFotoTabelBarisKembar.
  ///
  /// In en, this message translates to:
  /// **'This sheet\'s table can\'t be photographed: row marker {baris} is used more than once, so there\'s no way to tell which row a reading belongs to. This is the sheet\'s shape, not your photo — retaking won\'t help. Fill it in by hand.'**
  String lkFotoTabelBarisKembar(String baris);

  /// Jangkar baris & kolom ketemu semua, tapi nol angka di badan tabel — biasanya kertas/lembar yang difoto memang belum diisi.
  ///
  /// In en, this message translates to:
  /// **'The table was recognised, but its cells are still empty — no handwritten numbers were found inside. Fill in the sheet first, then photograph it.'**
  String get lkFotoTabelKosong;

  /// Foto tabel gagal total di lembar yang Repeat-nya turun ke bawah (Conductivity) — jangkarnya beda dari bentuk pH, jadi petunjuknya juga beda.
  ///
  /// In en, this message translates to:
  /// **'No reading could be placed with certainty. Make sure the Repeat column (left) and the solution headers along the top are in frame — without them the numbers cannot be placed safely. You can still type the values manually.'**
  String get lkFotoTabelTanpaJangkarKeBawah;

  /// No description provided for @lkFotoTabelTerisi.
  ///
  /// In en, this message translates to:
  /// **'{terisi} cells filled from the photo. All are flagged for checking — compare them with the paper.'**
  String lkFotoTabelTerisi(int terisi);

  /// No description provided for @lkFotoTabelSebagian.
  ///
  /// In en, this message translates to:
  /// **'{terisi} cells filled; {terbuang} numbers skipped because their position was uncertain. Type the empty ones manually.'**
  String lkFotoTabelSebagian(int terisi, int terbuang);

  /// No description provided for @lkFotoTabelError.
  ///
  /// In en, this message translates to:
  /// **'Table photo failed: {pesan}'**
  String lkFotoTabelError(String pesan);

  /// No description provided for @lkPindaiTemplateGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the scan template: {pesan}'**
  String lkPindaiTemplateGagal(String pesan);

  /// No description provided for @lkPindaiTemplateMemuat.
  ///
  /// In en, this message translates to:
  /// **'Preparing scan…'**
  String get lkPindaiTemplateMemuat;

  /// No description provided for @lkPindaiQrHilang.
  ///
  /// In en, this message translates to:
  /// **'The sheet\'s version QR code could not be read. Old forms without a QR cannot be scanned — reprint the sheet, or type the values manually.'**
  String get lkPindaiQrHilang;

  /// No description provided for @lkPindaiQrLembarLain.
  ///
  /// In en, this message translates to:
  /// **'The QR belongs to a different sheet or version. Retaking the photo won\'t help — make sure you have the right sheet.'**
  String get lkPindaiQrLembarLain;

  /// No description provided for @lkPindaiBuram.
  ///
  /// In en, this message translates to:
  /// **'The photo is blurry. Hold the phone steadier and take it again.'**
  String get lkPindaiBuram;

  /// No description provided for @lkPindaiGelap.
  ///
  /// In en, this message translates to:
  /// **'Too dark. Find brighter light, then take the photo again.'**
  String get lkPindaiGelap;

  /// No description provided for @lkPindaiSilau.
  ///
  /// In en, this message translates to:
  /// **'So bright the numbers washed out. Reduce direct light, then take the photo again.'**
  String get lkPindaiSilau;

  /// No description provided for @lkPindaiPantulan.
  ///
  /// In en, this message translates to:
  /// **'There is glare on the sheet. Shift its position slightly, then take the photo again.'**
  String get lkPindaiPantulan;

  /// No description provided for @lkPindaiKejauhan.
  ///
  /// In en, this message translates to:
  /// **'The photo is too far away — the numbers are too small to read. Move the phone closer and take it again.'**
  String get lkPindaiKejauhan;

  /// No description provided for @lkPindaiTerpakai.
  ///
  /// In en, this message translates to:
  /// **'{terisi} cells filled from the scan. Cells that already had values were left untouched.'**
  String lkPindaiTerpakai(int terisi);

  /// No description provided for @lkPindaiBugAplikasi.
  ///
  /// In en, this message translates to:
  /// **'Scan rejected by the server: {pesan} This is an app defect, not your photo — report it to the team and type the values manually for now.'**
  String lkPindaiBugAplikasi(String pesan);

  /// Header of the repeat-number column on sheets whose Repeat runs downwards.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get lkRepeat;

  /// No description provided for @lkUsageCheckKosong.
  ///
  /// In en, this message translates to:
  /// **'No reference standards in master data yet.'**
  String get lkUsageCheckKosong;

  /// No description provided for @lkUsageCheckKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get lkUsageCheckKeterangan;

  /// No description provided for @lkStandarPerTitik.
  ///
  /// In en, this message translates to:
  /// **'Point standard'**
  String get lkStandarPerTitik;

  /// No description provided for @lkStandarKadaluarsa.
  ///
  /// In en, this message translates to:
  /// **'certificate expired'**
  String get lkStandarKadaluarsa;

  /// No description provided for @lkStandarTitikDipakai.
  ///
  /// In en, this message translates to:
  /// **'Point {label} — {standar}'**
  String lkStandarTitikDipakai(String label, String standar);

  /// No description provided for @lkStandarTitikGanti.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get lkStandarTitikGanti;

  /// No description provided for @lkStandarSemuaTitikDipakai.
  ///
  /// In en, this message translates to:
  /// **'All points — {standar}'**
  String lkStandarSemuaTitikDipakai(String standar);

  /// No description provided for @lkStandarTitikTercetak.
  ///
  /// In en, this message translates to:
  /// **'As printed on the worksheet'**
  String get lkStandarTitikTercetak;

  /// No description provided for @antreanSemuaPt.
  ///
  /// In en, this message translates to:
  /// **'All companies ({jumlah})'**
  String antreanSemuaPt(int jumlah);

  /// No description provided for @kirimLewatJudul.
  ///
  /// In en, this message translates to:
  /// **'Send via'**
  String get kirimLewatJudul;

  /// No description provided for @kirimLewatEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get kirimLewatEmail;

  /// No description provided for @kirimLewatWa.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get kirimLewatWa;

  /// No description provided for @waKeLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get waKeLabel;

  /// No description provided for @waKeHint.
  ///
  /// In en, this message translates to:
  /// **'08123456789'**
  String get waKeHint;

  /// No description provided for @waKeKosong.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one WhatsApp number.'**
  String get waKeKosong;

  /// No description provided for @waNomorSalah.
  ///
  /// In en, this message translates to:
  /// **'One of the numbers isn\'t in a readable format.'**
  String get waNomorSalah;

  /// No description provided for @waKirim.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get waKirim;

  /// No description provided for @waTercatat.
  ///
  /// In en, this message translates to:
  /// **'Send recorded in the history.'**
  String get waTercatat;

  /// No description provided for @waTakBisaDibuka.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp can\'t be opened on this device.'**
  String get waTakBisaDibuka;

  /// No description provided for @waKetPdf.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp can\'t carry attachments, so a direct PDF download link is sent instead.'**
  String get waKetPdf;

  /// No description provided for @waKetExcel.
  ///
  /// In en, this message translates to:
  /// **'A direct download link for the Excel file is sent.'**
  String get waKetExcel;

  /// No description provided for @waKetTautan.
  ///
  /// In en, this message translates to:
  /// **'The verification page link is sent — the customer views the certificate there and downloads it themselves.'**
  String get waKetTautan;

  /// No description provided for @tolakJudul.
  ///
  /// In en, this message translates to:
  /// **'Send back to technician'**
  String get tolakJudul;

  /// No description provided for @tolakPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Pick what needs fixing. The fields you flag get highlighted on the technician\'s worksheet, so they don\'t have to hunt for them.'**
  String get tolakPetunjuk;

  /// No description provided for @tolakDariPemeriksaan.
  ///
  /// In en, this message translates to:
  /// **'From the validation check'**
  String get tolakDariPemeriksaan;

  /// No description provided for @tolakAlasanUmum.
  ///
  /// In en, this message translates to:
  /// **'Other reasons'**
  String get tolakAlasanUmum;

  /// No description provided for @tolakAlasanSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number doesn\'t match'**
  String get tolakAlasanSerial;

  /// No description provided for @tolakAlasanIdentitas.
  ///
  /// In en, this message translates to:
  /// **'Equipment identity incomplete'**
  String get tolakAlasanIdentitas;

  /// No description provided for @tolakAlasanPemilik.
  ///
  /// In en, this message translates to:
  /// **'Owner details wrong'**
  String get tolakAlasanPemilik;

  /// No description provided for @tolakAlasanEnv.
  ///
  /// In en, this message translates to:
  /// **'Env. Condition incomplete'**
  String get tolakAlasanEnv;

  /// No description provided for @tolakAlasanThermohygro.
  ///
  /// In en, this message translates to:
  /// **'Thermohygro not selected'**
  String get tolakAlasanThermohygro;

  /// No description provided for @tolakAlasanPembacaan.
  ///
  /// In en, this message translates to:
  /// **'Readings look wrong, redo them'**
  String get tolakAlasanPembacaan;

  /// No description provided for @tolakAlasanUsageCheck.
  ///
  /// In en, this message translates to:
  /// **'Usage Check not ticked'**
  String get tolakAlasanUsageCheck;

  /// No description provided for @tolakCatatanTambahan.
  ///
  /// In en, this message translates to:
  /// **'Extra note (optional)'**
  String get tolakCatatanTambahan;

  /// No description provided for @tolakCatatanHint.
  ///
  /// In en, this message translates to:
  /// **'Say why, so it doesn\'t happen again.'**
  String get tolakCatatanHint;

  /// No description provided for @tolakPratinjau.
  ///
  /// In en, this message translates to:
  /// **'What the technician will see'**
  String get tolakPratinjau;

  /// No description provided for @tolakKirim.
  ///
  /// In en, this message translates to:
  /// **'Send back to technician'**
  String get tolakKirim;

  /// No description provided for @lkPerluDibetulin.
  ///
  /// In en, this message translates to:
  /// **'Admin asked you to fix this'**
  String get lkPerluDibetulin;

  /// No description provided for @lkBannerRevisiTanpaKolom.
  ///
  /// In en, this message translates to:
  /// **'Admin sent this worksheet back. Read the note below.'**
  String get lkBannerRevisiTanpaKolom;

  /// No description provided for @lkCatatanAdmin.
  ///
  /// In en, this message translates to:
  /// **'ADMIN\'S NOTE'**
  String get lkCatatanAdmin;

  /// No description provided for @lkRevisiJumlahKolom.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} field(s) flagged for correction.'**
  String lkRevisiJumlahKolom(int jumlah);

  /// No description provided for @lkBannerRevisi.
  ///
  /// In en, this message translates to:
  /// **'Admin sent this worksheet back. The flagged fields below are the ones to fix.'**
  String get lkBannerRevisi;

  /// No description provided for @lkStandarBelumTerdaftar.
  ///
  /// In en, this message translates to:
  /// **'not registered in the standards master'**
  String get lkStandarBelumTerdaftar;

  /// No description provided for @antreanMasukBaru.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 new worksheet in the approval queue} other{{jumlah} new worksheets in the approval queue}}'**
  String antreanMasukBaru(int jumlah);

  /// No description provided for @lkThermohygroKosong.
  ///
  /// In en, this message translates to:
  /// **'No thermohygro units registered yet.'**
  String get lkThermohygroKosong;

  /// No description provided for @lkHalamanKe.
  ///
  /// In en, this message translates to:
  /// **'Page {nomor} of {dari}'**
  String lkHalamanKe(int nomor, int dari);

  /// No description provided for @lkHalamanLanjut.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get lkHalamanLanjut;

  /// No description provided for @lkHalamanKembali.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get lkHalamanKembali;

  /// No description provided for @lkPilih.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get lkPilih;

  /// No description provided for @lkKirim.
  ///
  /// In en, this message translates to:
  /// **'Submit to admin'**
  String get lkKirim;

  /// No description provided for @lkSimpanDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get lkSimpanDraft;

  /// No description provided for @lkBerhasilKirim.
  ///
  /// In en, this message translates to:
  /// **'Worksheet submitted to admin.'**
  String get lkBerhasilKirim;

  /// No description provided for @lkBerhasilDraft.
  ///
  /// In en, this message translates to:
  /// **'Saved as draft.'**
  String get lkBerhasilDraft;

  /// No description provided for @lkGagalKirim.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {pesan}'**
  String lkGagalKirim(String pesan);

  /// No description provided for @sesiBerakhirMasukLagi.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended, please sign in again.'**
  String get sesiBerakhirMasukLagi;

  /// No description provided for @lkSemuaOpsional.
  ///
  /// In en, this message translates to:
  /// **'Any field you can\'t fill in the field may be left blank — the worksheet can still be submitted.'**
  String get lkSemuaOpsional;

  /// No description provided for @lkBagianBelumBisaDiisi.
  ///
  /// In en, this message translates to:
  /// **'NOT FILLABLE YET'**
  String get lkBagianBelumBisaDiisi;

  /// No description provided for @pindaiReviewJudul.
  ///
  /// In en, this message translates to:
  /// **'Check Scan Result'**
  String get pindaiReviewJudul;

  /// No description provided for @pindaiRingkasan.
  ///
  /// In en, this message translates to:
  /// **'{total} cells read · {kuning} need checking · {merah} unreadable · {kosong} empty'**
  String pindaiRingkasan(int total, int kuning, int merah, int kosong);

  /// No description provided for @pindaiCatatanKuning.
  ///
  /// In en, this message translates to:
  /// **'Handwriting is never marked safe automatically — so it\'s normal for almost every cell to need checking. Compare each number with the cropped photo beside it.'**
  String get pindaiCatatanKuning;

  /// No description provided for @pindaiPakaiAngka.
  ///
  /// In en, this message translates to:
  /// **'Use these numbers'**
  String get pindaiPakaiAngka;

  /// No description provided for @pindaiDitahanServer.
  ///
  /// In en, this message translates to:
  /// **'Some cells could not be read. Fix them, or type the sheet manually.'**
  String get pindaiDitahanServer;

  /// No description provided for @pindaiRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat {nomor}'**
  String pindaiRepeat(int nomor);

  /// No description provided for @pindaiTerbaca.
  ///
  /// In en, this message translates to:
  /// **'Read as: {teks}'**
  String pindaiTerbaca(String teks);

  /// No description provided for @pindaiNormalisasi.
  ///
  /// In en, this message translates to:
  /// **'Server adjusted: {catatan}'**
  String pindaiNormalisasi(String catatan);

  /// No description provided for @pindaiKoreksiGagal.
  ///
  /// In en, this message translates to:
  /// **'The numbers were kept, but the correction log failed to send: {pesan}'**
  String pindaiKoreksiGagal(String pesan);

  /// No description provided for @pindaiAlasanMeluber.
  ///
  /// In en, this message translates to:
  /// **'the writing spills out of its box and may have been read from the next column'**
  String get pindaiAlasanMeluber;

  /// No description provided for @pindaiAlasanLuarRentang.
  ///
  /// In en, this message translates to:
  /// **'the number is outside the sensible range for this point'**
  String get pindaiAlasanLuarRentang;

  /// No description provided for @pindaiAlasanMagnitudo.
  ///
  /// In en, this message translates to:
  /// **'the number is far from this point’s standard value'**
  String get pindaiAlasanMagnitudo;

  /// No description provided for @pindaiAlasanKoreksiKarakter.
  ///
  /// In en, this message translates to:
  /// **'a letter was guessed as a digit'**
  String get pindaiAlasanKoreksiKarakter;

  /// No description provided for @pindaiAlasanDesimalBanyak.
  ///
  /// In en, this message translates to:
  /// **'more decimals than the instrument resolution'**
  String get pindaiAlasanDesimalBanyak;

  /// No description provided for @pindaiAlasanBukanKelipatan.
  ///
  /// In en, this message translates to:
  /// **'an instrument with this resolution cannot produce that number'**
  String get pindaiAlasanBukanKelipatan;

  /// No description provided for @pindaiAlasanJauhDariRepeat.
  ///
  /// In en, this message translates to:
  /// **'far off from the other repeats in this row'**
  String get pindaiAlasanJauhDariRepeat;

  /// No description provided for @pindaiAlasanSebarTakDiuji.
  ///
  /// In en, this message translates to:
  /// **'too few repeats were read to compare'**
  String get pindaiAlasanSebarTakDiuji;

  /// No description provided for @pindaiAlasanBanyakSubstitusi.
  ///
  /// In en, this message translates to:
  /// **'too many characters had to be guessed'**
  String get pindaiAlasanBanyakSubstitusi;

  /// No description provided for @pindaiAlasanKarakterAsing.
  ///
  /// In en, this message translates to:
  /// **'contains a character that is not a digit'**
  String get pindaiAlasanKarakterAsing;

  /// No description provided for @pindaiAlasanBentukTakWajar.
  ///
  /// In en, this message translates to:
  /// **'the number shape does not make sense'**
  String get pindaiAlasanBentukTakWajar;

  /// No description provided for @pindaiAlasanDigitBanyak.
  ///
  /// In en, this message translates to:
  /// **'too many digits for this column'**
  String get pindaiAlasanDigitBanyak;

  /// No description provided for @pindaiAlasanPemisahTakWajar.
  ///
  /// In en, this message translates to:
  /// **'the decimal separator sits in an odd place'**
  String get pindaiAlasanPemisahTakWajar;

  /// No description provided for @pindaiAlasanDesimalAmbigu.
  ///
  /// In en, this message translates to:
  /// **'unclear whether that dot is a decimal point or a thousands separator'**
  String get pindaiAlasanDesimalAmbigu;

  /// No description provided for @pindaiAlasanMinusTengah.
  ///
  /// In en, this message translates to:
  /// **'a minus sign in the middle of the number'**
  String get pindaiAlasanMinusTengah;

  /// No description provided for @pindaiAlasanMinusTakBoleh.
  ///
  /// In en, this message translates to:
  /// **'this column cannot be negative'**
  String get pindaiAlasanMinusTakBoleh;

  /// No description provided for @lkRepeatMenyimpang.
  ///
  /// In en, this message translates to:
  /// **'At point {titik} one reading is far off from the other repeats — check it, two digits may have been swapped while typing. A single number like this can throw the certificate uncertainty off by hundreds of times.'**
  String lkRepeatMenyimpang(String titik);

  /// No description provided for @lkPenentuAngkaKosong.
  ///
  /// In en, this message translates to:
  /// **'{field} has not been chosen yet. Without it the server cannot compute a single point — every row comes back uncalculated. Send anyway?'**
  String lkPenentuAngkaKosong(String field);

  /// No description provided for @lkPindaiBelumDiukur.
  ///
  /// In en, this message translates to:
  /// **'This sheet has no cell-measurement file yet, so scanning is not available. Fill it in manually as usual.'**
  String get lkPindaiBelumDiukur;

  /// No description provided for @lkPindaiBelumDiverifikasi.
  ///
  /// In en, this message translates to:
  /// **'The printed sheet has never been checked against a real photo, so scanning is held back. Fill it in manually as usual.'**
  String get lkPindaiBelumDiverifikasi;

  /// No description provided for @lkPindaiKurangKotak.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} cells have no coordinates yet, so scanning is held back to stop readings landing in the wrong box.'**
  String lkPindaiKurangKotak(int jumlah);

  /// No description provided for @lkPindaiLembar.
  ///
  /// In en, this message translates to:
  /// **'Scan worksheet'**
  String get lkPindaiLembar;

  /// No description provided for @lkPindaiBelumSiap.
  ///
  /// In en, this message translates to:
  /// **'Not scannable yet: {alasan}'**
  String lkPindaiBelumSiap(String alasan);

  /// No description provided for @lkPratinjauJudul.
  ///
  /// In en, this message translates to:
  /// **'PRELIMINARY RESULTS'**
  String get lkPratinjauJudul;

  /// No description provided for @lkPratinjauCatatan.
  ///
  /// In en, this message translates to:
  /// **'Computed by the server from what\'s filled in right now, not on the phone. These numbers can change as other rows are filled.'**
  String get lkPratinjauCatatan;

  /// No description provided for @lkPratinjauGagalBasi.
  ///
  /// In en, this message translates to:
  /// **'Last preview failed — the numbers below do not include your latest changes.'**
  String get lkPratinjauGagalBasi;

  /// No description provided for @lkPratinjauKolomTitik.
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get lkPratinjauKolomTitik;

  /// No description provided for @lkPratinjauKolomRata.
  ///
  /// In en, this message translates to:
  /// **'Mean'**
  String get lkPratinjauKolomRata;

  /// No description provided for @lkPratinjauKolomKoreksi.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get lkPratinjauKolomKoreksi;

  /// No description provided for @lkPratinjauKolomU95.
  ///
  /// In en, this message translates to:
  /// **'U95'**
  String get lkPratinjauKolomU95;

  /// No description provided for @lkPratinjauBelumDihitung.
  ///
  /// In en, this message translates to:
  /// **'NOT COMPUTED YET'**
  String get lkPratinjauBelumDihitung;

  /// No description provided for @lkPratinjauTitikKe.
  ///
  /// In en, this message translates to:
  /// **'Point {nomor}'**
  String lkPratinjauTitikKe(int nomor);

  /// No description provided for @lkKeluarTanpaSimpan.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get lkKeluarTanpaSimpan;

  /// No description provided for @lkKeluarTanpaSimpanBody.
  ///
  /// In en, this message translates to:
  /// **'What you\'ve typed will be lost.'**
  String get lkKeluarTanpaSimpanBody;

  /// No description provided for @lkKeluarBatal.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get lkKeluarBatal;

  /// No description provided for @lkKeluarLanjut.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get lkKeluarLanjut;

  /// No description provided for @lkSuhuDiLuarRentang.
  ///
  /// In en, this message translates to:
  /// **'Outside this room\'s range ({min}–{max}).'**
  String lkSuhuDiLuarRentang(String min, String max);

  /// No description provided for @navFolderManager.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get navFolderManager;

  /// No description provided for @folderTitle.
  ///
  /// In en, this message translates to:
  /// **'Folder Manager'**
  String get folderTitle;

  /// No description provided for @folderEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get folderEmptyTitle;

  /// No description provided for @folderEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Folders are created automatically per client as certificates are issued.'**
  String get folderEmptyBody;

  /// No description provided for @folderLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load folders.'**
  String get folderLoadFailed;

  /// No description provided for @folderRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get folderRetry;

  /// No description provided for @folderIsiKosong.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get folderIsiKosong;

  /// No description provided for @folderJumlahFolder.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} folder{jumlah, plural, =1{} other{s}}'**
  String folderJumlahFolder(int jumlah);

  /// No description provided for @folderJumlahFile.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} file{jumlah, plural, =1{} other{s}}'**
  String folderJumlahFile(int jumlah);

  /// No description provided for @folderOtomatis.
  ///
  /// In en, this message translates to:
  /// **'Created automatically'**
  String get folderOtomatis;

  /// No description provided for @folderUnduh.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get folderUnduh;

  /// No description provided for @folderSertifikatBelumSiap.
  ///
  /// In en, this message translates to:
  /// **'The certificate PDF is still being generated.'**
  String get folderSertifikatBelumSiap;

  /// No description provided for @folderBukaBerkas.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get folderBukaBerkas;

  /// No description provided for @folderBagikanBerkas.
  ///
  /// In en, this message translates to:
  /// **'Share certificate'**
  String get folderBagikanBerkas;

  /// No description provided for @folderUnduhGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download: {pesan}'**
  String folderUnduhGagal(String pesan);

  /// No description provided for @notifTandaiSemua.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifTandaiSemua;

  /// No description provided for @notifSemuaDibaca.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get notifSemuaDibaca;

  /// No description provided for @notifKategoriJatuhTempo.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get notifKategoriJatuhTempo;

  /// No description provided for @notifKategoriMenungguApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get notifKategoriMenungguApproval;

  /// No description provided for @notifKategoriDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get notifKategoriDisetujui;

  /// No description provided for @notifKategoriPerluRevisi.
  ///
  /// In en, this message translates to:
  /// **'Needs revision'**
  String get notifKategoriPerluRevisi;

  /// No description provided for @notifKategoriSertifikat.
  ///
  /// In en, this message translates to:
  /// **'Certificate issued'**
  String get notifKategoriSertifikat;

  /// No description provided for @notifKategoriUmum.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get notifKategoriUmum;

  /// No description provided for @phCalibCaraScan.
  ///
  /// In en, this message translates to:
  /// **'Live scan'**
  String get phCalibCaraScan;

  /// No description provided for @phCalibCaraScanKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Point the camera — numbers float over the preview'**
  String get phCalibCaraScanKeterangan;

  /// No description provided for @folderBuat.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get folderBuat;

  /// No description provided for @folderBuatJudul.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get folderBuatJudul;

  /// No description provided for @folderNamaLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderNamaLabel;

  /// No description provided for @folderGantiNama.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get folderGantiNama;

  /// No description provided for @folderGantiNamaJudul.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get folderGantiNamaJudul;

  /// No description provided for @folderHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get folderHapus;

  /// No description provided for @folderHapusJudul.
  ///
  /// In en, this message translates to:
  /// **'Delete this folder?'**
  String get folderHapusJudul;

  /// No description provided for @folderHapusBody.
  ///
  /// In en, this message translates to:
  /// **'\"{nama}\" will be removed. This can\'t be undone.'**
  String folderHapusBody(String nama);

  /// No description provided for @folderBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get folderBatal;

  /// No description provided for @folderSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get folderSimpan;

  /// No description provided for @folderHapusLanjut.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get folderHapusLanjut;

  /// No description provided for @folderSistemDikunci.
  ///
  /// In en, this message translates to:
  /// **'Created automatically — the name follows the client/year and can\'t be changed.'**
  String get folderSistemDikunci;

  /// No description provided for @folderNamaKosong.
  ///
  /// In en, this message translates to:
  /// **'Enter a folder name.'**
  String get folderNamaKosong;

  /// No description provided for @antreanTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval queue'**
  String get antreanTitle;

  /// No description provided for @antreanKosong.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for approval'**
  String get antreanKosong;

  /// No description provided for @antreanKosongBody.
  ///
  /// In en, this message translates to:
  /// **'Worksheets submitted by technicians show up here.'**
  String get antreanKosongBody;

  /// No description provided for @antreanGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the queue.'**
  String get antreanGagal;

  /// No description provided for @antreanOleh.
  ///
  /// In en, this message translates to:
  /// **'by {nama}'**
  String antreanOleh(String nama);

  /// No description provided for @waktuHariIni.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get waktuHariIni;

  /// No description provided for @waktuKemarin.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get waktuKemarin;

  /// Pengganti tanggal kalibrasi yang belum diisi (draf). Sengaja em dash, bukan tanggal hari ini — tanggal palsu di daftar riwayat kelihatan sah dan nggak ada yang curiga.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get tanggalKosong;

  /// Jarak waktu di bawah satu menit — dipakai daftar Draf. Juga jaring buat jam HP yang meleset ke depan, biar nggak kecetak "-3 menit lalu".
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get waktuBaruSaja;

  /// No description provided for @waktuMenitLalu.
  ///
  /// In en, this message translates to:
  /// **'{menit} min ago'**
  String waktuMenitLalu(int menit);

  /// No description provided for @waktuJamLalu.
  ///
  /// In en, this message translates to:
  /// **'{jam} hours ago'**
  String waktuJamLalu(int jam);

  /// No description provided for @waktuHariLalu.
  ///
  /// In en, this message translates to:
  /// **'{hari} days ago'**
  String waktuHariLalu(int hari);

  /// Judul layar Draf, sekaligus label item menu samping.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get drafTitle;

  /// No description provided for @drafSubjudul.
  ///
  /// In en, this message translates to:
  /// **'Worksheets saved but not submitted yet'**
  String get drafSubjudul;

  /// No description provided for @drafCariHint.
  ///
  /// In en, this message translates to:
  /// **'Search equipment or customer'**
  String get drafCariHint;

  /// Jumlah draf di satu kelompok jenis alat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} drafts'**
  String drafGrupJumlah(int jumlah);

  /// Kapan draf terakhir disimpen, dalam bahasa manusia ("2 jam lalu").
  ///
  /// In en, this message translates to:
  /// **'Saved {waktu}'**
  String drafDisimpan(String waktu);

  /// No description provided for @drafKosongJudul.
  ///
  /// In en, this message translates to:
  /// **'No drafts saved'**
  String get drafKosongJudul;

  /// No description provided for @drafKosongBody.
  ///
  /// In en, this message translates to:
  /// **'Worksheets you save with SAVE DRAFT wait for you here.'**
  String get drafKosongBody;

  /// No description provided for @drafCariKosong.
  ///
  /// In en, this message translates to:
  /// **'No draft matches that.'**
  String get drafCariKosong;

  /// No description provided for @drafGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the drafts.'**
  String get drafGagal;

  /// No description provided for @perhitTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation sheet'**
  String get perhitTitle;

  /// No description provided for @perhitIdentitasAlat.
  ///
  /// In en, this message translates to:
  /// **'EQUIPMENT IDENTITY'**
  String get perhitIdentitasAlat;

  /// No description provided for @perhitIdentitasCustomer.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER IDENTITY'**
  String get perhitIdentitasCustomer;

  /// No description provided for @perhitKondisi.
  ///
  /// In en, this message translates to:
  /// **'ENVIRONMENTAL CONDITION CALCULATION'**
  String get perhitKondisi;

  /// No description provided for @perhitHasil.
  ///
  /// In en, this message translates to:
  /// **'CALIBRATION RESULT DATA'**
  String get perhitHasil;

  /// No description provided for @perhitNamaAlat.
  ///
  /// In en, this message translates to:
  /// **'Equipment name'**
  String get perhitNamaAlat;

  /// No description provided for @perhitMerk.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get perhitMerk;

  /// No description provided for @perhitType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get perhitType;

  /// No description provided for @perhitNoSeri.
  ///
  /// In en, this message translates to:
  /// **'Serial no.'**
  String get perhitNoSeri;

  /// No description provided for @perhitRentang.
  ///
  /// In en, this message translates to:
  /// **'Measuring range'**
  String get perhitRentang;

  /// No description provided for @perhitKapasitas.
  ///
  /// In en, this message translates to:
  /// **'Max. capacity'**
  String get perhitKapasitas;

  /// No description provided for @perhitResolusi.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get perhitResolusi;

  /// No description provided for @perhitCustNama.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get perhitCustNama;

  /// No description provided for @perhitCustAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get perhitCustAlamat;

  /// No description provided for @perhitTglTerima.
  ///
  /// In en, this message translates to:
  /// **'Received date'**
  String get perhitTglTerima;

  /// No description provided for @perhitTglKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration date'**
  String get perhitTglKalibrasi;

  /// No description provided for @perhitSuhuRuangan.
  ///
  /// In en, this message translates to:
  /// **'Room temperature'**
  String get perhitSuhuRuangan;

  /// No description provided for @perhitKelembaban.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get perhitKelembaban;

  /// No description provided for @perhitAwal.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get perhitAwal;

  /// No description provided for @perhitAkhir.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get perhitAkhir;

  /// No description provided for @perhitAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get perhitAverage;

  /// No description provided for @perhitObserved.
  ///
  /// In en, this message translates to:
  /// **'observed (before temp. correction)'**
  String get perhitObserved;

  /// No description provided for @perhitIndexed.
  ///
  /// In en, this message translates to:
  /// **'Indexed Value'**
  String get perhitIndexed;

  /// No description provided for @perhitCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get perhitCorrection;

  /// No description provided for @perhitDelta.
  ///
  /// In en, this message translates to:
  /// **'Δ'**
  String get perhitDelta;

  /// No description provided for @perhitU95Std.
  ///
  /// In en, this message translates to:
  /// **'U95% Std TH'**
  String get perhitU95Std;

  /// No description provided for @perhitU95Sertifikat.
  ///
  /// In en, this message translates to:
  /// **'U95% Certificate'**
  String get perhitU95Sertifikat;

  /// No description provided for @perhitThermohygro.
  ///
  /// In en, this message translates to:
  /// **'Thermohygro Used'**
  String get perhitThermohygro;

  /// No description provided for @perhitThermohygroKosong.
  ///
  /// In en, this message translates to:
  /// **'Not selected yet — correction & U95% stay empty until it is.'**
  String get perhitThermohygroKosong;

  /// No description provided for @perhitStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get perhitStandard;

  /// No description provided for @perhitRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get perhitRepeat;

  /// No description provided for @perhitStdev.
  ///
  /// In en, this message translates to:
  /// **'STDEV'**
  String get perhitStdev;

  /// No description provided for @perhitMaxStdev.
  ///
  /// In en, this message translates to:
  /// **'MAX STDEV'**
  String get perhitMaxStdev;

  /// No description provided for @perhitCorrectionCatatan.
  ///
  /// In en, this message translates to:
  /// **'On this sheet Correction = Average − Standard. On the certificate the sign is reversed.'**
  String get perhitCorrectionCatatan;

  /// No description provided for @perhitStandardCatatan.
  ///
  /// In en, this message translates to:
  /// **'Standard is the buffer value at the solution temperature, not the nominal value.'**
  String get perhitStandardCatatan;

  /// No description provided for @perhitGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the calculation sheet.'**
  String get perhitGagal;

  /// No description provided for @perhitPeriksa.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get perhitPeriksa;

  /// No description provided for @perhitSetujui.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get perhitSetujui;

  /// No description provided for @perhitTolak.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get perhitTolak;

  /// No description provided for @perhitMemeriksa.
  ///
  /// In en, this message translates to:
  /// **'Recalculating from the raw readings…'**
  String get perhitMemeriksa;

  /// No description provided for @perhitTemuanJudul.
  ///
  /// In en, this message translates to:
  /// **'Check findings'**
  String get perhitTemuanJudul;

  /// No description provided for @perhitTemuanBersih.
  ///
  /// In en, this message translates to:
  /// **'No findings. Safe to approve.'**
  String get perhitTemuanBersih;

  /// No description provided for @perhitTingkatError.
  ///
  /// In en, this message translates to:
  /// **'Blocks issuance'**
  String get perhitTingkatError;

  /// No description provided for @perhitTingkatPeringatan.
  ///
  /// In en, this message translates to:
  /// **'Needs confirmation'**
  String get perhitTingkatPeringatan;

  /// No description provided for @perhitTingkatInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get perhitTingkatInfo;

  /// No description provided for @perhitApproveDiblokir.
  ///
  /// In en, this message translates to:
  /// **'There are findings that block issuance. Approve is disabled.'**
  String get perhitApproveDiblokir;

  /// No description provided for @perhitKonfirmasiJudul.
  ///
  /// In en, this message translates to:
  /// **'Warnings found. Continue?'**
  String get perhitKonfirmasiJudul;

  /// No description provided for @perhitKonfirmasiBody.
  ///
  /// In en, this message translates to:
  /// **'Approving anyway issues the certificate with the saved numbers.'**
  String get perhitKonfirmasiBody;

  /// No description provided for @perhitKonfirmasiBatal.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get perhitKonfirmasiBatal;

  /// No description provided for @perhitKonfirmasiLanjut.
  ///
  /// In en, this message translates to:
  /// **'Approve anyway'**
  String get perhitKonfirmasiLanjut;

  /// No description provided for @perhitTolakJudul.
  ///
  /// In en, this message translates to:
  /// **'Send back for revision'**
  String get perhitTolakJudul;

  /// No description provided for @perhitTolakLabel.
  ///
  /// In en, this message translates to:
  /// **'What needs fixing?'**
  String get perhitTolakLabel;

  /// No description provided for @perhitTolakKosong.
  ///
  /// In en, this message translates to:
  /// **'Write what the technician has to fix.'**
  String get perhitTolakKosong;

  /// No description provided for @perhitTolakKirim.
  ///
  /// In en, this message translates to:
  /// **'Send back'**
  String get perhitTolakKirim;

  /// No description provided for @perhitDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Approved. The certificate is being generated.'**
  String get perhitDisetujui;

  /// No description provided for @perhitDitolak.
  ///
  /// In en, this message translates to:
  /// **'Sent back to the technician.'**
  String get perhitDitolak;

  /// No description provided for @perhitKolomAdmin.
  ///
  /// In en, this message translates to:
  /// **'ADMINISTRATIVE FIELDS'**
  String get perhitKolomAdmin;

  /// No description provided for @perhitNomorOrder.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get perhitNomorOrder;

  /// No description provided for @perhitPilihThermohygro.
  ///
  /// In en, this message translates to:
  /// **'Thermohygro used'**
  String get perhitPilihThermohygro;

  /// No description provided for @perhitSimpanAdmin.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get perhitSimpanAdmin;

  /// No description provided for @perhitAdminTersimpan.
  ///
  /// In en, this message translates to:
  /// **'Administrative fields saved.'**
  String get perhitAdminTersimpan;

  /// No description provided for @sertPratinjau.
  ///
  /// In en, this message translates to:
  /// **'Certificate preview'**
  String get sertPratinjau;

  /// No description provided for @sertHasilJudul.
  ///
  /// In en, this message translates to:
  /// **'Calibration Report'**
  String get sertHasilJudul;

  /// No description provided for @sertKolStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard Value'**
  String get sertKolStandard;

  /// No description provided for @sertKolUut.
  ///
  /// In en, this message translates to:
  /// **'Unit Under Test'**
  String get sertKolUut;

  /// No description provided for @sertKolCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get sertKolCorrection;

  /// No description provided for @sertKolU95.
  ///
  /// In en, this message translates to:
  /// **'U95%, k=2'**
  String get sertKolU95;

  /// No description provided for @sertU95Baris.
  ///
  /// In en, this message translates to:
  /// **'Uncertainty U95% = ±'**
  String get sertU95Baris;

  /// No description provided for @sertFaktorCakupan.
  ///
  /// In en, this message translates to:
  /// **'Coverage factor (k) = {k}, confidence level 95 %'**
  String sertFaktorCakupan(String k);

  /// No description provided for @sertKolRemark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get sertKolRemark;

  /// No description provided for @sertStandarJudul.
  ///
  /// In en, this message translates to:
  /// **'Standard Used'**
  String get sertStandarJudul;

  /// No description provided for @sertKolName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sertKolName;

  /// No description provided for @sertKolMerk.
  ///
  /// In en, this message translates to:
  /// **'Merk/Type'**
  String get sertKolMerk;

  /// No description provided for @sertKolSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial Number'**
  String get sertKolSerial;

  /// No description provided for @sertKolTraceable.
  ///
  /// In en, this message translates to:
  /// **'Traceable to SI through'**
  String get sertKolTraceable;

  /// No description provided for @sertFooterTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issuance Date'**
  String get sertFooterTerbit;

  /// No description provided for @sertFooterTtd.
  ///
  /// In en, this message translates to:
  /// **'Signed by'**
  String get sertFooterTtd;

  /// No description provided for @sertFooterJabatan.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get sertFooterJabatan;

  /// No description provided for @sertFooterKode.
  ///
  /// In en, this message translates to:
  /// **'Document code'**
  String get sertFooterKode;

  /// No description provided for @sertUnduhPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get sertUnduhPdf;

  /// No description provided for @sertUnduhExcel.
  ///
  /// In en, this message translates to:
  /// **'EXCEL'**
  String get sertUnduhExcel;

  /// No description provided for @sertLihatQr.
  ///
  /// In en, this message translates to:
  /// **'QR CODE'**
  String get sertLihatQr;

  /// No description provided for @sertBelumTerbit.
  ///
  /// In en, this message translates to:
  /// **'The certificate file isn\'t ready yet.'**
  String get sertBelumTerbit;

  /// No description provided for @sertGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the certificate.'**
  String get sertGagalMuat;

  /// No description provided for @sertUnduhGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download: {pesan}'**
  String sertUnduhGagal(String pesan);

  /// No description provided for @sertQrJudul.
  ///
  /// In en, this message translates to:
  /// **'Certificate QR'**
  String get sertQrJudul;

  /// No description provided for @sertQrBody.
  ///
  /// In en, this message translates to:
  /// **'Scan to open the verification page for this certificate.'**
  String get sertQrBody;

  /// No description provided for @sertCorrectionCatatan.
  ///
  /// In en, this message translates to:
  /// **'On the certificate Correction = Standard − Average — the reverse of the calculation sheet.'**
  String get sertCorrectionCatatan;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Excel'**
  String get importTitle;

  /// No description provided for @importPilihTipe.
  ///
  /// In en, this message translates to:
  /// **'What are you importing?'**
  String get importPilihTipe;

  /// No description provided for @importTipeCustomers.
  ///
  /// In en, this message translates to:
  /// **'Clients / companies'**
  String get importTipeCustomers;

  /// No description provided for @importTipeStandards.
  ///
  /// In en, this message translates to:
  /// **'Reference standards'**
  String get importTipeStandards;

  /// No description provided for @importTipeEquipments.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get importTipeEquipments;

  /// No description provided for @importUrutanCatatan.
  ///
  /// In en, this message translates to:
  /// **'Import order: clients → standards → equipment. Equipment needs its company to exist first.'**
  String get importUrutanCatatan;

  /// No description provided for @importPilihFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get importPilihFile;

  /// No description provided for @importFileTerpilih.
  ///
  /// In en, this message translates to:
  /// **'File: {nama}'**
  String importFileTerpilih(String nama);

  /// No description provided for @importUjiCoba.
  ///
  /// In en, this message translates to:
  /// **'Dry run'**
  String get importUjiCoba;

  /// No description provided for @importTerapkan.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get importTerapkan;

  /// No description provided for @importUlangi.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get importUlangi;

  /// No description provided for @importBelumAdaFile.
  ///
  /// In en, this message translates to:
  /// **'Choose an .xlsx file first.'**
  String get importBelumAdaFile;

  /// No description provided for @importSedangJalan.
  ///
  /// In en, this message translates to:
  /// **'Reading the file…'**
  String get importSedangJalan;

  /// No description provided for @importRingkasan.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get importRingkasan;

  /// No description provided for @importDibaca.
  ///
  /// In en, this message translates to:
  /// **'read'**
  String get importDibaca;

  /// No description provided for @importDibuat.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get importDibuat;

  /// No description provided for @importDiperbarui.
  ///
  /// In en, this message translates to:
  /// **'updated'**
  String get importDiperbarui;

  /// No description provided for @importDilewati.
  ///
  /// In en, this message translates to:
  /// **'skipped'**
  String get importDilewati;

  /// No description provided for @importUjiCobaCatatan.
  ///
  /// In en, this message translates to:
  /// **'Dry run — nothing has been saved yet. Check the rows below, then apply.'**
  String get importUjiCobaCatatan;

  /// No description provided for @importSelesai.
  ///
  /// In en, this message translates to:
  /// **'Import applied.'**
  String get importSelesai;

  /// No description provided for @importTanpaPerubahan.
  ///
  /// In en, this message translates to:
  /// **'Nothing would change — no need to apply.'**
  String get importTanpaPerubahan;

  /// No description provided for @importKolomDikenal.
  ///
  /// In en, this message translates to:
  /// **'Recognised columns'**
  String get importKolomDikenal;

  /// No description provided for @importKolomDiabaikan.
  ///
  /// In en, this message translates to:
  /// **'Ignored columns'**
  String get importKolomDiabaikan;

  /// No description provided for @importBarisKe.
  ///
  /// In en, this message translates to:
  /// **'Row {nomor}'**
  String importBarisKe(int nomor);

  /// No description provided for @importGagal.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {pesan}'**
  String importGagal(String pesan);

  /// No description provided for @lkKirimAdmin.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get lkKirimAdmin;

  /// No description provided for @lkScanMemproses.
  ///
  /// In en, this message translates to:
  /// **'AI is reading the table…'**
  String get lkScanMemproses;

  /// No description provided for @lkPengulanganRingkas.
  ///
  /// In en, this message translates to:
  /// **'{n}x'**
  String lkPengulanganRingkas(int n);

  /// No description provided for @lkPengulanganTooltip.
  ///
  /// In en, this message translates to:
  /// **'Number of repeat columns'**
  String get lkPengulanganTooltip;

  /// No description provided for @lkPengulanganPilihan.
  ///
  /// In en, this message translates to:
  /// **'{n} repetitions'**
  String lkPengulanganPilihan(int n);

  /// No description provided for @lkUbahPengulanganJudul.
  ///
  /// In en, this message translates to:
  /// **'Change repetitions?'**
  String get lkUbahPengulanganJudul;

  /// No description provided for @lkUbahPengulanganPesan.
  ///
  /// In en, this message translates to:
  /// **'The results table will have {n} columns. Numbers already typed are KEPT. If you reduce the count, hidden repetition columns are not sent (they come back if you increase it again).'**
  String lkUbahPengulanganPesan(int n);

  /// No description provided for @lkUbahPengulanganLanjut.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get lkUbahPengulanganLanjut;

  /// No description provided for @lkPengulanganBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lkPengulanganBatal;

  /// No description provided for @lkSuhuWajib.
  ///
  /// In en, this message translates to:
  /// **'Reading filled without solution temperature at point {titik}. Temperature is required — the reference value shifts with it.'**
  String lkSuhuWajib(String titik);

  /// Guard before submit on matrix sheets (Autoclave). Names the COLUMN NUMBER visible on screen, not the backend validator's `waktu.0`.
  ///
  /// In en, this message translates to:
  /// **'Time column {kolom} is not in a readable format. Just type the digits — the colons appear on their own (e.g. 0830 becomes 08:30). Leave it empty if that time point was not taken.'**
  String lkJamTidakTerbaca(String kolom);

  /// No description provided for @lkStandarBelumDicentang.
  ///
  /// In en, this message translates to:
  /// **'Point {titik} has readings but its reference standard is not ticked — those numbers cannot be calculated. Tick the standard, or clear the row if this instrument does not use that point.'**
  String lkStandarBelumDicentang(String titik);

  /// No description provided for @lkSetPointKosong.
  ///
  /// In en, this message translates to:
  /// **'Point {titik} has readings but its Setpoint box is empty or not a valid number — the WHOLE row, including the readings already entered, will not be submitted. Fill in the setpoint, or clear the row if that point is not used.'**
  String lkSetPointKosong(String titik);

  /// No description provided for @lkPembacaanTakTerpulih.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} saved readings had no matching row on this sheet and were not restored. Check the table before submitting.'**
  String lkPembacaanTakTerpulih(int jumlah);

  /// No description provided for @lkSesiLamaGagalDimuat.
  ///
  /// In en, this message translates to:
  /// **'This sheet\'s saved entries couldn\'t be loaded. What you see does NOT include the earlier readings and notes yet.'**
  String get lkSesiLamaGagalDimuat;

  /// No description provided for @lkMuatUlangSesiLama.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get lkMuatUlangSesiLama;

  /// No description provided for @lkTimpaSesiLamaJudul.
  ///
  /// In en, this message translates to:
  /// **'Saved entries not loaded'**
  String get lkTimpaSesiLamaJudul;

  /// No description provided for @lkTimpaSesiLamaIsi.
  ///
  /// In en, this message translates to:
  /// **'Saving now replaces what is already stored on the server with what is on this screen — earlier readings and notes that didn\'t load will be lost. Reload first.'**
  String get lkTimpaSesiLamaIsi;

  /// No description provided for @lkSimpanTetap.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get lkSimpanTetap;

  /// No description provided for @lkPembacaanJauhDariTitik.
  ///
  /// In en, this message translates to:
  /// **'Readings at point {titik} are more than 10× off the point value — check the unit, or the decimal place. If the reading really is that value, switch to the row with the correct unit first.'**
  String lkPembacaanJauhDariTitik(String titik);

  /// Badge for a point on an instrument that is not assessed PASS/FAIL (no tolerance limit)
  ///
  /// In en, this message translates to:
  /// **'NO PASS/FAIL'**
  String get detailTanpaVonis;

  /// No description provided for @statusTanpaKeputusan.
  ///
  /// In en, this message translates to:
  /// **'No pass/fail'**
  String get statusTanpaKeputusan;

  /// No description provided for @detailEditAdmin.
  ///
  /// In en, this message translates to:
  /// **'Edit sheet'**
  String get detailEditAdmin;

  /// No description provided for @detailPerbaikiRevisi.
  ///
  /// In en, this message translates to:
  /// **'Fix worksheet'**
  String get detailPerbaikiRevisi;

  /// No description provided for @detailLanjutkanDraft.
  ///
  /// In en, this message translates to:
  /// **'Continue draft'**
  String get detailLanjutkanDraft;

  /// Short note under a locked row label. Kept short on purpose: the cell clips at 2 lines, and a longer sentence gets ellipsized exactly where the explanation begins.
  ///
  /// In en, this message translates to:
  /// **'Locked: alternate unit'**
  String get lkTitikAlternatifSatuan;

  /// Shown when the technician taps a locked row. Says HOW to switch units, which the clipped inline note could never fit.
  ///
  /// In en, this message translates to:
  /// **'This row is an alternate unit of the same standard, so only one of the two gets filled. Want to use this unit instead? Clear every entry in the other row first — this one unlocks on its own.'**
  String get lkTitikAlternatifSatuanBantuan;

  /// Resolution row in the table header when the instrument resolution is not filled in — mirrors the empty box on the printed sheet.
  ///
  /// In en, this message translates to:
  /// **'Resolution: ( )'**
  String get lkResolusiKosong;

  /// Resolution row in the table header, filled from the instrument specification.
  ///
  /// In en, this message translates to:
  /// **'Resolution: {nilai} {satuan}'**
  String lkResolusiNilai(String nilai, String satuan);

  /// Note on a column that is printed on the sheet but has no registered standard solution.
  ///
  /// In en, this message translates to:
  /// **'no standard registered'**
  String get lkSlotTanpaLarutan;

  /// Shown when the sheet shrinks after picking an instrument and some filled points no longer exist.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, other{{jumlah} point(s) are not on this instrument’s sheet — their entries were discarded}}'**
  String lkIsianTitikKebuang(int jumlah);

  /// No description provided for @lkKonfirmasiJudul.
  ///
  /// In en, this message translates to:
  /// **'Check the numbers before sending'**
  String get lkKonfirmasiJudul;

  /// No description provided for @lkKonfirmasiCatatan.
  ///
  /// In en, this message translates to:
  /// **'Averages of the After adjustment readings. Correction and uncertainty are computed by the server once this is sent.'**
  String get lkKonfirmasiCatatan;

  /// No description provided for @lkKonfirmasiDariFoto.
  ///
  /// In en, this message translates to:
  /// **'Some numbers in this table were read from a photo; those still yellow have not been changed by you. By sending, you confirm you have seen every number and that they match the instrument.'**
  String get lkKonfirmasiDariFoto;

  /// No description provided for @lkKonfirmasiGagalTandai.
  ///
  /// In en, this message translates to:
  /// **'Sent, but marking them as checked failed: {pesan}. Open the session in History and tap \"I\'ve checked these readings\".'**
  String lkKonfirmasiGagalTandai(String pesan);

  /// No description provided for @lkKonfirmasiBaris.
  ///
  /// In en, this message translates to:
  /// **'{terisi} of {total} boxes · average {rata}'**
  String lkKonfirmasiBaris(int terisi, int total, String rata);

  /// No description provided for @lkKonfirmasiBarisKosong.
  ///
  /// In en, this message translates to:
  /// **'Not filled in'**
  String get lkKonfirmasiBarisKosong;

  /// No description provided for @lkKonfirmasiPeriksaLagi.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get lkKonfirmasiPeriksaLagi;

  /// No description provided for @lkKonfirmasiKirim.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get lkKonfirmasiKirim;

  /// No description provided for @lkPeringatanAngkaJudul.
  ///
  /// In en, this message translates to:
  /// **'These readings look implausible'**
  String get lkPeringatanAngkaJudul;

  /// No description provided for @lkPeringatanAngkaLanjut.
  ///
  /// In en, this message translates to:
  /// **'The reading really is that — send'**
  String get lkPeringatanAngkaLanjut;

  /// No description provided for @lkGantiSatuanJudul.
  ///
  /// In en, this message translates to:
  /// **'Switching units clears the table'**
  String get lkGantiSatuanJudul;

  /// No description provided for @lkGantiSatuanPesan.
  ///
  /// In en, this message translates to:
  /// **'{dari} uses different standard solutions than {ke}, so the table rows change and any readings you entered are discarded. A {dari} value is not a {ke} value.'**
  String lkGantiSatuanPesan(String dari, String ke);

  /// No description provided for @lkGantiSatuanBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lkGantiSatuanBatal;

  /// No description provided for @lkGantiSatuanLanjut.
  ///
  /// In en, this message translates to:
  /// **'Switch & clear'**
  String get lkGantiSatuanLanjut;

  /// No description provided for @emailRiwayatBelumKeluar.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get emailRiwayatBelumKeluar;

  /// No description provided for @emailKontakKosong.
  ///
  /// In en, this message translates to:
  /// **'{pt} has no email in the customer record. Add it in the admin panel → Customers so it can be picked here.'**
  String emailKontakKosong(String pt);

  /// No description provided for @emailKontakKosongWa.
  ///
  /// In en, this message translates to:
  /// **'{pt} has no WhatsApp number in the customer record. Add it in the admin panel → Customers so it can be picked here.'**
  String emailKontakKosongWa(String pt);

  /// No description provided for @dashLiveWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Live workspace'**
  String get dashLiveWorkspace;

  /// No description provided for @dashGreetingName.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String dashGreetingName(String name);

  /// No description provided for @dashActiveTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} active tasks'**
  String dashActiveTasks(int count);

  /// No description provided for @dashSpin3d.
  ///
  /// In en, this message translates to:
  /// **'Swipe the object to rotate it'**
  String get dashSpin3d;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter workspace'**
  String get onbEnter;

  /// No description provided for @onbStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Every instrument, one place.'**
  String get onbStep1Title;

  /// No description provided for @onbStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Pick an instrument, start the calibration, and watch its status without waiting for somebody else\'s report.'**
  String get onbStep1Body;

  /// No description provided for @onbStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Photograph the worksheet.'**
  String get onbStep2Title;

  /// No description provided for @onbStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Readings on paper are picked up straight from your camera. No retyping — and the photo never leaves your phone.'**
  String get onbStep2Body;

  /// No description provided for @onbStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Certificates land sooner.'**
  String get onbStep3Title;

  /// No description provided for @onbStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Send to the admin once the data is complete. Approval and issuing happen in this same app.'**
  String get onbStep3Body;

  /// No description provided for @profSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe for the next section'**
  String get profSwipeHint;

  /// No description provided for @profSectionWorkspace.
  ///
  /// In en, this message translates to:
  /// **'WORKSPACE'**
  String get profSectionWorkspace;

  /// No description provided for @profSectionSystem.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM'**
  String get profSectionSystem;

  /// No description provided for @profSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get profSectionAccount;

  /// No description provided for @profPreferensiSub.
  ///
  /// In en, this message translates to:
  /// **'Tune how this device works for you.'**
  String get profPreferensiSub;

  /// No description provided for @profAdminMenuSub.
  ///
  /// In en, this message translates to:
  /// **'Manage the lab\'s core records.'**
  String get profAdminMenuSub;

  /// No description provided for @profLabSettings.
  ///
  /// In en, this message translates to:
  /// **'Lab setup'**
  String get profLabSettings;

  /// No description provided for @profLabSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Methods, rooms, and working formulas.'**
  String get profLabSettingsSub;

  /// No description provided for @profSecuritySub.
  ///
  /// In en, this message translates to:
  /// **'Device status and account access.'**
  String get profSecuritySub;

  /// No description provided for @profSectionOf.
  ///
  /// In en, this message translates to:
  /// **'Section {current} of {total}'**
  String profSectionOf(int current, int total);

  /// No description provided for @profChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profChangePhoto;

  /// No description provided for @profChangePhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Taken from your gallery or camera'**
  String get profChangePhotoSub;

  /// No description provided for @profTechnicianCode.
  ///
  /// In en, this message translates to:
  /// **'Technician code'**
  String get profTechnicianCode;

  /// No description provided for @profTechnicianCodeSub.
  ///
  /// In en, this message translates to:
  /// **'Printed on the certificates you sign'**
  String get profTechnicianCodeSub;

  /// Tombol pratinjau olah data Autoklaf — menghitung tanpa menyimpan sesi.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get acHitung;

  /// Tombol kirim sesi Autoklaf ke antrean approval admin.
  ///
  /// In en, this message translates to:
  /// **'Save & Send'**
  String get acSimpanKirim;

  /// Judul panel hasil hitungan yang datang dari backend.
  ///
  /// In en, this message translates to:
  /// **'Processed Result'**
  String get acHasilOlahData;

  /// Judul blok catatan & tanda tangan di lembar Autoklaf.
  ///
  /// In en, this message translates to:
  /// **'Notes:'**
  String get acCatatan;

  /// Penjaga: tanpa Set Point, olah data suhu nggak punya acuan.
  ///
  /// In en, this message translates to:
  /// **'Set Point is required.'**
  String get acSetPointWajib;

  /// Penjaga: sesi tanpa alat nggak bisa ditelusuri balik ke perangkat mana pun.
  ///
  /// In en, this message translates to:
  /// **'Select the Equipment before saving.'**
  String get acPilihAlatDulu;

  /// Penjaga: lembar kosong melompong nggak ada yang bisa dihitung.
  ///
  /// In en, this message translates to:
  /// **'Fill in at least one block: Temperature (disk/indicator) or Pressure.'**
  String get acIsiMinimalSatuBlok;

  /// Token hilang waktu menyimpan — bukan salah datanya.
  ///
  /// In en, this message translates to:
  /// **'Your session expired, please sign in again.'**
  String get acSesiLoginHabis;

  /// Konfirmasi sesudah sesi tersimpan.
  ///
  /// In en, this message translates to:
  /// **'Autoclave session sent to the admin.'**
  String get acTerkirimKeAdmin;

  /// Kegagalan simpan sesi Autoklaf, pesannya apa adanya dari server.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {pesan}'**
  String acGagalMenyimpan(String pesan);

  /// Kegagalan pratinjau olah data.
  ///
  /// In en, this message translates to:
  /// **'Failed to calculate: {pesan}'**
  String acGagalMenghitung(String pesan);

  /// Daftar alat nggak kebaca — teknisi belum bisa milih Equipment.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the equipment list: {pesan}'**
  String acGagalMuatAlat(String pesan);

  /// Penanda bahwa blok ini nggak ada di formulir cetak.
  ///
  /// In en, this message translates to:
  /// **'Not on the printed form — Pressure Disk Logger download'**
  String get acDiLuarKertas;

  /// Petunjuk kenapa blok tekanan boleh kosong.
  ///
  /// In en, this message translates to:
  /// **'These numbers are downloaded from the disk logger, not written in the field. Leaving them empty is fine: the sheet still submits, and the pressure calculation waits until they are complete.'**
  String get acPetunjukDiskLogger;

  /// Nama penandatangan diambil dari akun yang login, bukan diketik.
  ///
  /// In en, this message translates to:
  /// **'Name: (from the signed-in technician account)'**
  String get acNamaOtomatis;

  /// Petunjuk di dropdown Equipment lembar Autoklaf.
  ///
  /// In en, this message translates to:
  /// **'select equipment'**
  String get acPetunjukPilihAlat;

  /// No description provided for @lkAlatBaru.
  ///
  /// In en, this message translates to:
  /// **'New equipment'**
  String get lkAlatBaru;

  /// No description provided for @lkAlatKosongAjakan.
  ///
  /// In en, this message translates to:
  /// **'No equipment for this worksheet yet. Register it first — the type and category are already filled in.'**
  String get lkAlatKosongAjakan;

  /// No description provided for @lkAlatBaruTersimpan.
  ///
  /// In en, this message translates to:
  /// **'Equipment \"{nama}\" saved and selected for this worksheet.'**
  String lkAlatBaruTersimpan(String nama);

  /// No description provided for @dinamisPerluDiperiksa.
  ///
  /// In en, this message translates to:
  /// **'Needs checking'**
  String get dinamisPerluDiperiksa;

  /// No description provided for @dinamisPerluDiperiksaKeyakinan.
  ///
  /// In en, this message translates to:
  /// **'Needs checking — {persen}% confidence'**
  String dinamisPerluDiperiksaKeyakinan(int persen);

  /// No description provided for @dinamisPerluDiperiksaJumlah.
  ///
  /// In en, this message translates to:
  /// **'{count} values need checking before saving'**
  String dinamisPerluDiperiksaJumlah(int count);

  /// No description provided for @dinamisTercetak.
  ///
  /// In en, this message translates to:
  /// **'Pre-printed'**
  String get dinamisTercetak;

  /// No description provided for @dinamisBelumTerbaca.
  ///
  /// In en, this message translates to:
  /// **'Not read'**
  String get dinamisBelumTerbaca;

  /// No description provided for @dinamisTanpaLabel.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get dinamisTanpaLabel;

  /// No description provided for @dinamisTanpaJudulKolom.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get dinamisTanpaJudulKolom;

  /// No description provided for @dinamisLihatAsal.
  ///
  /// In en, this message translates to:
  /// **'Show where this came from'**
  String get dinamisLihatAsal;

  /// No description provided for @dokBacaJudul.
  ///
  /// In en, this message translates to:
  /// **'Read worksheet'**
  String get dokBacaJudul;

  /// No description provided for @dokBacaAjakan.
  ///
  /// In en, this message translates to:
  /// **'Photograph the worksheet. The form follows what\'s on the sheet — no template needed.'**
  String get dokBacaAjakan;

  /// No description provided for @dokBacaTombolFoto.
  ///
  /// In en, this message translates to:
  /// **'Photograph sheet'**
  String get dokBacaTombolFoto;

  /// No description provided for @dokBacaSedang.
  ///
  /// In en, this message translates to:
  /// **'Reading the sheet…'**
  String get dokBacaSedang;

  /// No description provided for @dokBacaUlangFoto.
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get dokBacaUlangFoto;

  /// No description provided for @dokBacaMulaiLagi.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get dokBacaMulaiLagi;

  /// No description provided for @dokBacaNamaAlatLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment name (optional)'**
  String get dokBacaNamaAlatLabel;

  /// No description provided for @dokBacaNamaAlatBantuan.
  ///
  /// In en, this message translates to:
  /// **'Only a hint for the AI. If the sheet says otherwise, the sheet wins.'**
  String get dokBacaNamaAlatBantuan;

  /// No description provided for @dokSimpanTombol.
  ///
  /// In en, this message translates to:
  /// **'Save corrections'**
  String get dokSimpanTombol;

  /// No description provided for @dokSimpanSedang.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get dokSimpanSedang;

  /// No description provided for @dokSimpanBerhasil.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} corrections saved'**
  String dokSimpanBerhasil(int jumlah);

  /// No description provided for @dokSimpanBelumAda.
  ///
  /// In en, this message translates to:
  /// **'Nothing corrected yet'**
  String get dokSimpanBelumAda;

  /// No description provided for @dokReviewTakBisaDitunjuk.
  ///
  /// In en, this message translates to:
  /// **'Can\'t point to where this value came from'**
  String get dokReviewTakBisaDitunjuk;

  /// No description provided for @dokReviewKetukUntukSorot.
  ///
  /// In en, this message translates to:
  /// **'Tap a value to see where it came from'**
  String get dokReviewKetukUntukSorot;

  /// No description provided for @fotoReviewJudul.
  ///
  /// In en, this message translates to:
  /// **'Check {jumlah, plural, =1{1 reading} other{{jumlah} readings}}'**
  String fotoReviewJudul(int jumlah);

  /// No description provided for @fotoReviewPengantar.
  ///
  /// In en, this message translates to:
  /// **'The readings below were taken from the photo and are not in the sheet yet. Compare each one against its image crop, fix what is wrong, then tap Insert. Handwriting is never treated as certain — however high the percentage.'**
  String get fotoReviewPengantar;

  /// No description provided for @fotoReviewMasukkan.
  ///
  /// In en, this message translates to:
  /// **'Insert into sheet'**
  String get fotoReviewMasukkan;

  /// No description provided for @fotoReviewKetikSendiri.
  ///
  /// In en, this message translates to:
  /// **'Type it yourself — the reading cannot be trusted'**
  String get fotoReviewKetikSendiri;

  /// No description provided for @fotoReviewKeyakinan.
  ///
  /// In en, this message translates to:
  /// **'Confidence {persen}%'**
  String fotoReviewKeyakinan(int persen);

  /// No description provided for @fotoReviewKeyakinanTakAda.
  ///
  /// In en, this message translates to:
  /// **'Confidence not reported'**
  String get fotoReviewKeyakinanTakAda;

  /// No description provided for @fotoReviewMasihKosong.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 cell is still empty and must be filled.} other{{jumlah} cells are still empty and must be filled.}}'**
  String fotoReviewMasihKosong(int jumlah);

  /// No description provided for @skemaDinamisJudul.
  ///
  /// In en, this message translates to:
  /// **'Unrecognised sheet'**
  String get skemaDinamisJudul;

  /// No description provided for @skemaDinamisPengantar.
  ///
  /// In en, this message translates to:
  /// **'This sheet has no fixed shape in the app yet, so its contents were read straight from the photo. Check every field before saving — nothing here is treated as certain.'**
  String get skemaDinamisPengantar;

  /// No description provided for @skemaDinamisTanpaSatuan.
  ///
  /// In en, this message translates to:
  /// **'no unit'**
  String get skemaDinamisTanpaSatuan;

  /// No description provided for @skemaDinamisTabel.
  ///
  /// In en, this message translates to:
  /// **'Table {nomor}'**
  String skemaDinamisTabel(int nomor);

  /// No description provided for @skemaDinamisSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save what was read'**
  String get skemaDinamisSimpan;

  /// No description provided for @skemaDinamisMasihKosong.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 red-verdict field is still empty and must be filled.} other{{jumlah} red-verdict fields are still empty and must be filled.}}'**
  String skemaDinamisMasihKosong(int jumlah);

  /// No description provided for @skemaDinamisKosong.
  ///
  /// In en, this message translates to:
  /// **'No fields or tables were read from this photo. Try again with the whole sheet in frame.'**
  String get skemaDinamisKosong;

  /// No description provided for @petaKolomJudul.
  ///
  /// In en, this message translates to:
  /// **'What each column means'**
  String get petaKolomJudul;

  /// No description provided for @petaKolomPengantar.
  ///
  /// In en, this message translates to:
  /// **'The app can see how many columns the sheet has, but it cannot know which one is the reference value and which are instrument readings. That is your call. Getting it backwards flips the sign of the correction on the certificate, with numbers that still look reasonable.'**
  String get petaKolomPengantar;

  /// No description provided for @petaKolomAbaikan.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get petaKolomAbaikan;

  /// No description provided for @petaKolomNilaiAcuan.
  ///
  /// In en, this message translates to:
  /// **'Reference value'**
  String get petaKolomNilaiAcuan;

  /// No description provided for @petaKolomPembacaan.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get petaKolomPembacaan;

  /// No description provided for @petaKolomSatuan.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get petaKolomSatuan;

  /// No description provided for @petaKolomSatuanBantu.
  ///
  /// In en, this message translates to:
  /// **'Typed, not read off the sheet — a wrong unit changes what every number means.'**
  String get petaKolomSatuanBantu;

  /// No description provided for @petaKolomSatuanWajib.
  ///
  /// In en, this message translates to:
  /// **'The unit is still empty.'**
  String get petaKolomSatuanWajib;

  /// No description provided for @petaKolomKolomKe.
  ///
  /// In en, this message translates to:
  /// **'Column {nomor}'**
  String petaKolomKolomKe(int nomor);

  /// No description provided for @petaKolomContoh.
  ///
  /// In en, this message translates to:
  /// **'sample: {nilai}'**
  String petaKolomContoh(String nilai);

  /// No description provided for @petaKolomTanpaAcuan.
  ///
  /// In en, this message translates to:
  /// **'No column has been marked as the reference value yet.'**
  String get petaKolomTanpaAcuan;

  /// No description provided for @petaKolomAcuanDobel.
  ///
  /// In en, this message translates to:
  /// **'Two columns are marked as the reference value. A measurement point has only one.'**
  String get petaKolomAcuanDobel;

  /// No description provided for @petaKolomPembacaanKurang.
  ///
  /// In en, this message translates to:
  /// **'At least {jumlah} reading columns are needed — a single number has no spread to compute.'**
  String petaKolomPembacaanKurang(int jumlah);

  /// No description provided for @petaKolomRingkas.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 measurement point will be filled in} other{{jumlah} measurement points will be filled in}}.'**
  String petaKolomRingkas(int jumlah);

  /// No description provided for @petaKolomDilewat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 row was skipped because its reference value is empty} other{{jumlah} rows were skipped because their reference value is empty}}.'**
  String petaKolomDilewat(int jumlah);

  /// No description provided for @petaKolomTerapkan.
  ///
  /// In en, this message translates to:
  /// **'Fill measurement points'**
  String get petaKolomTerapkan;

  /// No description provided for @calibBacaFoto.
  ///
  /// In en, this message translates to:
  /// **'Read from sheet photo'**
  String get calibBacaFoto;

  /// No description provided for @calibBacaFotoGagal.
  ///
  /// In en, this message translates to:
  /// **'That photo could not be read. Try again with the whole sheet in frame.'**
  String get calibBacaFotoGagal;

  /// No description provided for @calibBacaFotoTanpaTabel.
  ///
  /// In en, this message translates to:
  /// **'No table was read from this photo. Measurement points come from the table on the sheet, so make sure the table is in frame.'**
  String get calibBacaFotoTanpaTabel;

  /// No description provided for @calibBacaFotoSelesai.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 measurement point was filled in from the photo} other{{jumlah} measurement points were filled in from the photo}}. Check the numbers before submitting.'**
  String calibBacaFotoSelesai(int jumlah);

  /// No description provided for @pilihTabelJudul.
  ///
  /// In en, this message translates to:
  /// **'Which table should be used?'**
  String get pilihTabelJudul;

  /// No description provided for @pilihTabelPengantar.
  ///
  /// In en, this message translates to:
  /// **'This photo has more than one table. Pick the one holding the measurement points — not the instrument identity table.'**
  String get pilihTabelPengantar;

  /// No description provided for @equipPelangganTidakKetemu.
  ///
  /// In en, this message translates to:
  /// **'Not in the lab\'s customer list?'**
  String get equipPelangganTidakKetemu;

  /// No description provided for @equipPelangganDaftarBaru.
  ///
  /// In en, this message translates to:
  /// **'Register a new company'**
  String get equipPelangganDaftarBaru;

  /// No description provided for @pelangganBaruJudul.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get pelangganBaruJudul;

  /// No description provided for @pelangganBaruPengantar.
  ///
  /// In en, this message translates to:
  /// **'Search the company directory, or type the name and address by hand. Whatever you save here is used straight away — it doesn\'t wait for an admin.'**
  String get pelangganBaruPengantar;

  /// No description provided for @pelangganBaruNama.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get pelangganBaruNama;

  /// No description provided for @pelangganBaruAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get pelangganBaruAlamat;

  /// No description provided for @pelangganBaruAlamatBantu.
  ///
  /// In en, this message translates to:
  /// **'Printed in the OWNER block of the certificate.'**
  String get pelangganBaruAlamatBantu;

  /// No description provided for @pelangganBaruCariDirektori.
  ///
  /// In en, this message translates to:
  /// **'Search the directory'**
  String get pelangganBaruCariDirektori;

  /// No description provided for @pelangganBaruDirektoriJudul.
  ///
  /// In en, this message translates to:
  /// **'Directory results'**
  String get pelangganBaruDirektoriJudul;

  /// No description provided for @pelangganBaruDirektoriKosong.
  ///
  /// In en, this message translates to:
  /// **'No company in the directory matches that. Type the name and address by hand.'**
  String get pelangganBaruDirektoriKosong;

  /// No description provided for @pelangganBaruDirektoriCatatan.
  ///
  /// In en, this message translates to:
  /// **'The directory lists businesses as they appear on the map, not as they appear on the deed. Check it against the customer\'s order form before saving.'**
  String get pelangganBaruDirektoriCatatan;

  /// No description provided for @pelangganBaruDaftarkan.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get pelangganBaruDaftarkan;

  /// No description provided for @pelangganBaruNamaWajib.
  ///
  /// In en, this message translates to:
  /// **'Company name is required.'**
  String get pelangganBaruNamaWajib;

  /// No description provided for @pelangganBaruMiripJudul.
  ///
  /// In en, this message translates to:
  /// **'Already in the list — did you mean one of these?'**
  String get pelangganBaruMiripJudul;

  /// No description provided for @pelangganBaruMiripPilih.
  ///
  /// In en, this message translates to:
  /// **'Tap one to use it instead.'**
  String get pelangganBaruMiripPilih;

  /// No description provided for @pelangganBaruTetapBuat.
  ///
  /// In en, this message translates to:
  /// **'Different company — register anyway'**
  String get pelangganBaruTetapBuat;

  /// No description provided for @pelangganBaruGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t register the customer.'**
  String get pelangganBaruGagal;

  /// No description provided for @pelangganBaruDirektoriTiadaLab.
  ///
  /// In en, this message translates to:
  /// **'Company directory isn\'t available for this lab. Type the name and address below.'**
  String get pelangganBaruDirektoriTiadaLab;

  /// No description provided for @pelangganBaruDirektoriMati.
  ///
  /// In en, this message translates to:
  /// **'The directory can\'t be reached right now. Type the name and address below, or try again later.'**
  String get pelangganBaruDirektoriMati;

  /// No description provided for @equipPelangganDariSimpanan.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing the copy saved on this phone. Customers added recently may be missing.'**
  String get equipPelangganDariSimpanan;

  /// No description provided for @statusMenungguPengesahan.
  ///
  /// In en, this message translates to:
  /// **'Awaiting sign-off'**
  String get statusMenungguPengesahan;

  /// No description provided for @aksiLainnya.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get aksiLainnya;

  /// No description provided for @standarSampai.
  ///
  /// In en, this message translates to:
  /// **'until {tanggal}'**
  String standarSampai(String tanggal);

  /// No description provided for @standarHabisHari.
  ///
  /// In en, this message translates to:
  /// **'expires in {hari} days'**
  String standarHabisHari(int hari);

  /// No description provided for @ttdPratinjauCetak.
  ///
  /// In en, this message translates to:
  /// **'Preview on the certificate'**
  String get ttdPratinjauCetak;

  /// No description provided for @ttdPratinjauGaris.
  ///
  /// In en, this message translates to:
  /// **'Signatory name & title are printed here'**
  String get ttdPratinjauGaris;

  /// No description provided for @pelacakanJudul.
  ///
  /// In en, this message translates to:
  /// **'Order tracking'**
  String get pelacakanJudul;

  /// No description provided for @pelacakanCari.
  ///
  /// In en, this message translates to:
  /// **'Search order number or customer'**
  String get pelacakanCari;

  /// No description provided for @pelacakanCumaTerlambat.
  ///
  /// In en, this message translates to:
  /// **'Late only'**
  String get pelacakanCumaTerlambat;

  /// No description provided for @pelacakanKosong.
  ///
  /// In en, this message translates to:
  /// **'No orders to track yet.'**
  String get pelacakanKosong;

  /// No description provided for @pelacakanGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load orders.'**
  String get pelacakanGagalMuat;

  /// No description provided for @pelacakanSelesaiDari.
  ///
  /// In en, this message translates to:
  /// **'{selesai} of {total} done'**
  String pelacakanSelesaiDari(int selesai, int total);

  /// No description provided for @pelacakanTerlambat.
  ///
  /// In en, this message translates to:
  /// **'{hari} d late'**
  String pelacakanTerlambat(int hari);

  /// No description provided for @pelacakanJanji.
  ///
  /// In en, this message translates to:
  /// **'Promised {tanggal}'**
  String pelacakanJanji(String tanggal);

  /// No description provided for @pelacakanAlatDalamPaket.
  ///
  /// In en, this message translates to:
  /// **'Instruments in this order ({jumlah})'**
  String pelacakanAlatDalamPaket(int jumlah);

  /// No description provided for @pelacakanDiserahkanKepada.
  ///
  /// In en, this message translates to:
  /// **'Handed to {nama}'**
  String pelacakanDiserahkanKepada(String nama);

  /// No description provided for @pelacakanTandaiSiapDiambil.
  ///
  /// In en, this message translates to:
  /// **'Mark as ready for pickup'**
  String get pelacakanTandaiSiapDiambil;

  /// No description provided for @pelacakanTandaiDiserahkan.
  ///
  /// In en, this message translates to:
  /// **'Mark as handed over'**
  String get pelacakanTandaiDiserahkan;

  /// No description provided for @pelacakanNamaPenerima.
  ///
  /// In en, this message translates to:
  /// **'Recipient name'**
  String get pelacakanNamaPenerima;

  /// No description provided for @pelacakanNamaPenerimaContoh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Budi (QC, PT Maju)'**
  String get pelacakanNamaPenerimaContoh;

  /// No description provided for @pelacakanSimpanSerahTerima.
  ///
  /// In en, this message translates to:
  /// **'Save handover'**
  String get pelacakanSimpanSerahTerima;

  /// No description provided for @penugasanJudul.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get penugasanJudul;

  /// No description provided for @penugasanTugasSaya.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get penugasanTugasSaya;

  /// No description provided for @penugasanTugaskan.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get penugasanTugaskan;

  /// No description provided for @penugasanKosongPembagi.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet. Tap Assign to split the work among technicians.'**
  String get penugasanKosongPembagi;

  /// No description provided for @penugasanKosongTeknisi.
  ///
  /// In en, this message translates to:
  /// **'No tasks for you right now.'**
  String get penugasanKosongTeknisi;

  /// No description provided for @penugasanGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load assignments.'**
  String get penugasanGagalMuat;

  /// No description provided for @penugasanTarget.
  ///
  /// In en, this message translates to:
  /// **'Due {tanggal}'**
  String penugasanTarget(String tanggal);

  /// No description provided for @penugasanTim.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get penugasanTim;

  /// No description provided for @penugasanBelumDilihat.
  ///
  /// In en, this message translates to:
  /// **'Not opened yet'**
  String get penugasanBelumDilihat;

  /// No description provided for @penugasanSudahDilihat.
  ///
  /// In en, this message translates to:
  /// **'Opened {tanggal}'**
  String penugasanSudahDilihat(String tanggal);

  /// No description provided for @penugasanKetua.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get penugasanKetua;

  /// No description provided for @penugasanRincian.
  ///
  /// In en, this message translates to:
  /// **'Work breakdown'**
  String get penugasanRincian;

  /// No description provided for @penugasanSelesaiDari.
  ///
  /// In en, this message translates to:
  /// **'{selesai} of {jumlah} done'**
  String penugasanSelesaiDari(int selesai, int jumlah);

  /// No description provided for @penugasanKurangi.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get penugasanKurangi;

  /// No description provided for @penugasanTambah.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get penugasanTambah;

  /// No description provided for @penugasanJudulIsian.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get penugasanJudulIsian;

  /// No description provided for @penugasanJudulContoh.
  ///
  /// In en, this message translates to:
  /// **'e.g. PT Maju order, 12 calipers'**
  String get penugasanJudulContoh;

  /// No description provided for @penugasanPilihTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a due date (optional)'**
  String get penugasanPilihTarget;

  /// No description provided for @penugasanPilihTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get penugasanPilihTeknisi;

  /// No description provided for @penugasanKetuaPertama.
  ///
  /// In en, this message translates to:
  /// **'The first one you pick becomes the lead.'**
  String get penugasanKetuaPertama;

  /// No description provided for @penugasanTeknisiKosong.
  ///
  /// In en, this message translates to:
  /// **'No active technicians yet.'**
  String get penugasanTeknisiKosong;

  /// No description provided for @penugasanJenisAlat.
  ///
  /// In en, this message translates to:
  /// **'Instrument type'**
  String get penugasanJenisAlat;

  /// No description provided for @penugasanJumlah.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get penugasanJumlah;

  /// No description provided for @penugasanHapusBaris.
  ///
  /// In en, this message translates to:
  /// **'Remove row'**
  String get penugasanHapusBaris;

  /// No description provided for @penugasanTambahBaris.
  ///
  /// In en, this message translates to:
  /// **'Add instrument type'**
  String get penugasanTambahBaris;

  /// No description provided for @penugasanCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get penugasanCatatan;

  /// No description provided for @penugasanKirim.
  ///
  /// In en, this message translates to:
  /// **'Send assignment'**
  String get penugasanKirim;

  /// No description provided for @penugasanGalatJudul.
  ///
  /// In en, this message translates to:
  /// **'Fill in the title.'**
  String get penugasanGalatJudul;

  /// No description provided for @penugasanGalatTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one technician.'**
  String get penugasanGalatTeknisi;

  /// No description provided for @penugasanGalatBaris.
  ///
  /// In en, this message translates to:
  /// **'Add at least one instrument type with a quantity.'**
  String get penugasanGalatBaris;

  /// No description provided for @kelolaJudul.
  ///
  /// In en, this message translates to:
  /// **'Manage lab'**
  String get kelolaJudul;

  /// No description provided for @kelolaGrupDataMaster.
  ///
  /// In en, this message translates to:
  /// **'Master data'**
  String get kelolaGrupDataMaster;

  /// No description provided for @kelolaGrupMetode.
  ///
  /// In en, this message translates to:
  /// **'Methods & rooms'**
  String get kelolaGrupMetode;

  /// No description provided for @kelolaGrupDokumen.
  ///
  /// In en, this message translates to:
  /// **'Documents & system'**
  String get kelolaGrupDokumen;

  /// No description provided for @kelolaPenggunaSub.
  ///
  /// In en, this message translates to:
  /// **'Technician accounts, roles, and codes'**
  String get kelolaPenggunaSub;

  /// No description provided for @kelolaImportSub.
  ///
  /// In en, this message translates to:
  /// **'Bring in old data from Excel workbooks'**
  String get kelolaImportSub;

  /// No description provided for @menuKerjaHarian.
  ///
  /// In en, this message translates to:
  /// **'Daily work'**
  String get menuKerjaHarian;

  /// No description provided for @menuPantau.
  ///
  /// In en, this message translates to:
  /// **'Monitor (read only)'**
  String get menuPantau;

  /// No description provided for @menuArsip.
  ///
  /// In en, this message translates to:
  /// **'Archive & data'**
  String get menuArsip;

  /// No description provided for @kelolaSemua.
  ///
  /// In en, this message translates to:
  /// **'All lab settings'**
  String get kelolaSemua;

  /// No description provided for @kelolaSemuaSub.
  ///
  /// In en, this message translates to:
  /// **'Customers, standards, technicians, methods, formulas, rooms, signatures, organization, Excel import'**
  String get kelolaSemuaSub;

  /// No description provided for @menuCatatanSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'All Master Data and technician actions. Approving a session issues the certificate directly. Sessions you filled in yourself (or whose scan you confirmed) still need someone else to approve.'**
  String get menuCatatanSuperAdmin;

  /// No description provided for @menuCatatanViewer.
  ///
  /// In en, this message translates to:
  /// **'This account can only view. Need to fill in or review? Ask an admin to change your role.'**
  String get menuCatatanViewer;

  /// No description provided for @jatuhTempoJudul.
  ///
  /// In en, this message translates to:
  /// **'Due dates'**
  String get jatuhTempoJudul;

  /// No description provided for @jatuhTempoRingkas.
  ///
  /// In en, this message translates to:
  /// **'{lewat} overdue · {dekat} due within 30 days'**
  String jatuhTempoRingkas(int lewat, int dekat);

  /// No description provided for @jatuhTempoPeringatan.
  ///
  /// In en, this message translates to:
  /// **'Equipment past its due date can no longer vouch for its readings.'**
  String get jatuhTempoPeringatan;

  /// No description provided for @jatuhTempoTabLewat.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get jatuhTempoTabLewat;

  /// No description provided for @jatuhTempoTab30.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get jatuhTempoTab30;

  /// No description provided for @jatuhTempoUrutLama.
  ///
  /// In en, this message translates to:
  /// **'Longest overdue first'**
  String get jatuhTempoUrutLama;

  /// No description provided for @jatuhTempoUrutDekat.
  ///
  /// In en, this message translates to:
  /// **'Soonest first'**
  String get jatuhTempoUrutDekat;

  /// No description provided for @jatuhTempoPer.
  ///
  /// In en, this message translates to:
  /// **'As of {tanggal}'**
  String jatuhTempoPer(String tanggal);

  /// No description provided for @jatuhTempoLewatHari.
  ///
  /// In en, this message translates to:
  /// **'{hari} d overdue'**
  String jatuhTempoLewatHari(int hari);

  /// No description provided for @jatuhTempoLewatJadwal.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get jatuhTempoLewatJadwal;

  /// No description provided for @jatuhTempoHariIni.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get jatuhTempoHariIni;

  /// No description provided for @jatuhTempoHariLagi.
  ///
  /// In en, this message translates to:
  /// **'In {hari} d'**
  String jatuhTempoHariLagi(int hari);

  /// No description provided for @jatuhTempoTanggalKosong.
  ///
  /// In en, this message translates to:
  /// **'No date set'**
  String get jatuhTempoTanggalKosong;

  /// No description provided for @jatuhTempoKosongLewat.
  ///
  /// In en, this message translates to:
  /// **'No equipment is overdue.'**
  String get jatuhTempoKosongLewat;

  /// No description provided for @jatuhTempoKosongDekat.
  ///
  /// In en, this message translates to:
  /// **'Nothing falls due in the next {hari} days.'**
  String jatuhTempoKosongDekat(int hari);

  /// No description provided for @jatuhTempoGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load the due-date list.'**
  String get jatuhTempoGagal;

  /// No description provided for @jatuhTempoKetuk.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to see details and schedule recalibration.'**
  String get jatuhTempoKetuk;

  /// No description provided for @jatuhTempoSn.
  ///
  /// In en, this message translates to:
  /// **'SN {sn}'**
  String jatuhTempoSn(String sn);

  /// No description provided for @jadwalJudul.
  ///
  /// In en, this message translates to:
  /// **'Recalibration schedule'**
  String get jadwalJudul;

  /// No description provided for @jadwalSub.
  ///
  /// In en, this message translates to:
  /// **'Customer equipment due for calibration again'**
  String get jadwalSub;

  /// No description provided for @jadwalTabLewat.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get jadwalTabLewat;

  /// No description provided for @jadwalTab30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get jadwalTab30;

  /// No description provided for @jadwalTab90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get jadwalTab90;

  /// No description provided for @jadwalInfo.
  ///
  /// In en, this message translates to:
  /// **'Change an item\'s due date with the button on its row. Tap the row.'**
  String get jadwalInfo;

  /// No description provided for @pusatJudul.
  ///
  /// In en, this message translates to:
  /// **'Customer hub'**
  String get pusatJudul;

  /// No description provided for @pusatSub.
  ///
  /// In en, this message translates to:
  /// **'Everything the lab knows about one customer'**
  String get pusatSub;

  /// No description provided for @pusatCari.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get pusatCari;

  /// No description provided for @pusatHasil.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get pusatHasil;

  /// No description provided for @pusatCocok.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} customers found'**
  String pusatCocok(int jumlah);

  /// No description provided for @pusatKosong.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get pusatKosong;

  /// No description provided for @pusatKosongCari.
  ///
  /// In en, this message translates to:
  /// **'No customer matches.'**
  String get pusatKosongCari;

  /// No description provided for @pusatGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load customers.'**
  String get pusatGagal;

  /// No description provided for @pusatAlat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} devices'**
  String pusatAlat(int jumlah);

  /// No description provided for @pusatLewatJadwal.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} overdue'**
  String pusatLewatJadwal(int jumlah);

  /// No description provided for @pusatPic.
  ///
  /// In en, this message translates to:
  /// **'Contact {nama}'**
  String pusatPic(String nama);

  /// No description provided for @pusatTanpaPic.
  ///
  /// In en, this message translates to:
  /// **'No contact person'**
  String get pusatTanpaPic;

  /// No description provided for @pelangganDetailJudul.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get pelangganDetailJudul;

  /// No description provided for @pelangganAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get pelangganAlamat;

  /// No description provided for @pelangganPic.
  ///
  /// In en, this message translates to:
  /// **'Customer contact'**
  String get pelangganPic;

  /// No description provided for @pelangganTelepon.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get pelangganTelepon;

  /// No description provided for @pelangganEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get pelangganEmail;

  /// No description provided for @pelangganAlatPerlu.
  ///
  /// In en, this message translates to:
  /// **'Equipment due for recalibration'**
  String get pelangganAlatPerlu;

  /// No description provided for @pelangganAlatBersih.
  ///
  /// In en, this message translates to:
  /// **'No equipment is overdue or close to its due date.'**
  String get pelangganAlatBersih;

  /// No description provided for @pelangganPaket.
  ///
  /// In en, this message translates to:
  /// **'Packages in progress'**
  String get pelangganPaket;

  /// No description provided for @pelangganPaketKosong.
  ///
  /// In en, this message translates to:
  /// **'No packages in progress.'**
  String get pelangganPaketKosong;

  /// No description provided for @pelangganGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load this customer.'**
  String get pelangganGagal;

  /// No description provided for @pelangganPaketJalan.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} packages in progress'**
  String pelangganPaketJalan(int jumlah);

  /// No description provided for @berandaSaSapaan.
  ///
  /// In en, this message translates to:
  /// **'Hello, {nama}'**
  String berandaSaSapaan(String nama);

  /// No description provided for @berandaSaPeran.
  ///
  /// In en, this message translates to:
  /// **'Super admin · overseer & approver'**
  String get berandaSaPeran;

  /// No description provided for @berandaSaTertua.
  ///
  /// In en, this message translates to:
  /// **'Oldest: {alat}'**
  String berandaSaTertua(String alat);

  /// No description provided for @berandaSaHariLalu.
  ///
  /// In en, this message translates to:
  /// **'{hari} d ago'**
  String berandaSaHariLalu(int hari);

  /// No description provided for @berandaSaBukaGerbang.
  ///
  /// In en, this message translates to:
  /// **'Open the certificate gate'**
  String get berandaSaBukaGerbang;

  /// No description provided for @berandaSaPaket.
  ///
  /// In en, this message translates to:
  /// **'Customer packages in progress'**
  String get berandaSaPaket;

  /// No description provided for @berandaSaSemuaPaket.
  ///
  /// In en, this message translates to:
  /// **'All packages'**
  String get berandaSaSemuaPaket;

  /// No description provided for @berandaSaPaketKosong.
  ///
  /// In en, this message translates to:
  /// **'No packages in progress.'**
  String get berandaSaPaketKosong;

  /// No description provided for @berandaSaPerhatian.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get berandaSaPerhatian;

  /// No description provided for @berandaSaAlatLewat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} customer devices overdue for calibration'**
  String berandaSaAlatLewat(int jumlah);

  /// No description provided for @berandaSaAlatLewatTerlama.
  ///
  /// In en, this message translates to:
  /// **'Longest {hari} days.'**
  String berandaSaAlatLewatTerlama(int hari);

  /// No description provided for @berandaSaAlatDekat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} devices due within 30 days'**
  String berandaSaAlatDekat(int jumlah);

  /// No description provided for @berandaSaPaketTerlambat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} packages past their promised date'**
  String berandaSaPaketTerlambat(int jumlah);

  /// No description provided for @berandaSaAman.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention right now.'**
  String get berandaSaAman;

  /// No description provided for @berandaSaAksi.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get berandaSaAksi;

  /// No description provided for @berandaSaTugaskan.
  ///
  /// In en, this message translates to:
  /// **'Assign a technician'**
  String get berandaSaTugaskan;

  /// No description provided for @berandaSaGagalBagian.
  ///
  /// In en, this message translates to:
  /// **'This section could not be loaded.'**
  String get berandaSaGagalBagian;

  /// No description provided for @permintaanJudul.
  ///
  /// In en, this message translates to:
  /// **'Customer requests'**
  String get permintaanJudul;

  /// No description provided for @permintaanCari.
  ///
  /// In en, this message translates to:
  /// **'Search number or company'**
  String get permintaanCari;

  /// No description provided for @permintaanStatusBaru.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get permintaanStatusBaru;

  /// No description provided for @permintaanStatusDiterima.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get permintaanStatusDiterima;

  /// No description provided for @permintaanStatusDitolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get permintaanStatusDitolak;

  /// No description provided for @permintaanStatusDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get permintaanStatusDibatalkan;

  /// No description provided for @permintaanTabSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get permintaanTabSemua;

  /// No description provided for @permintaanKosongBaru.
  ///
  /// In en, this message translates to:
  /// **'No new requests. Requests from the customer app will show up here.'**
  String get permintaanKosongBaru;

  /// No description provided for @permintaanKosong.
  ///
  /// In en, this message translates to:
  /// **'No requests in this tab yet.'**
  String get permintaanKosong;

  /// No description provided for @permintaanKosongCari.
  ///
  /// In en, this message translates to:
  /// **'No requests match your search.'**
  String get permintaanKosongCari;

  /// No description provided for @permintaanGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Customer requests could not be loaded.'**
  String get permintaanGagalMuat;

  /// No description provided for @permintaanRingkas.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} requests'**
  String permintaanRingkas(int jumlah);

  /// No description provided for @permintaanJumlahAlat.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} instruments'**
  String permintaanJumlahAlat(int jumlah);

  /// No description provided for @permintaanMenungguHari.
  ///
  /// In en, this message translates to:
  /// **'Waiting {hari} d'**
  String permintaanMenungguHari(int hari);

  /// No description provided for @permintaanMasukHariIni.
  ///
  /// In en, this message translates to:
  /// **'Received today'**
  String get permintaanMasukHariIni;

  /// No description provided for @permintaanBadge.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} new requests'**
  String permintaanBadge(int jumlah);

  /// No description provided for @permintaanBacaSaja.
  ///
  /// In en, this message translates to:
  /// **'Super admin can view only. Admins accept, reject and reply.'**
  String get permintaanBacaSaja;

  /// No description provided for @permintaanTabRincian.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get permintaanTabRincian;

  /// No description provided for @permintaanTabPesan.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get permintaanTabPesan;

  /// No description provided for @permintaanTabPesanJumlah.
  ///
  /// In en, this message translates to:
  /// **'Messages ({jumlah})'**
  String permintaanTabPesanJumlah(int jumlah);

  /// No description provided for @permintaanGagalDetail.
  ///
  /// In en, this message translates to:
  /// **'This request was not found or could not be loaded.'**
  String get permintaanGagalDetail;

  /// No description provided for @permintaanPemohon.
  ///
  /// In en, this message translates to:
  /// **'Requester'**
  String get permintaanPemohon;

  /// No description provided for @permintaanPengantaran.
  ///
  /// In en, this message translates to:
  /// **'Instrument delivery'**
  String get permintaanPengantaran;

  /// No description provided for @permintaanDiantarSendiri.
  ///
  /// In en, this message translates to:
  /// **'Brought in by the customer'**
  String get permintaanDiantarSendiri;

  /// No description provided for @permintaanDiambilLab.
  ///
  /// In en, this message translates to:
  /// **'Picked up by the lab'**
  String get permintaanDiambilLab;

  /// No description provided for @permintaanTanggalDiinginkan.
  ///
  /// In en, this message translates to:
  /// **'Preferred dates'**
  String get permintaanTanggalDiinginkan;

  /// No description provided for @permintaanTanggalHanyaKeinginan.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s wish, not a promise. The lab sets the actual date.'**
  String get permintaanTanggalHanyaKeinginan;

  /// No description provided for @permintaanTanggalRentang.
  ///
  /// In en, this message translates to:
  /// **'{dari} – {sampai}'**
  String permintaanTanggalRentang(String dari, String sampai);

  /// No description provided for @permintaanTanggalSejak.
  ///
  /// In en, this message translates to:
  /// **'From {dari}'**
  String permintaanTanggalSejak(String dari);

  /// No description provided for @permintaanTanggalSampaiSaja.
  ///
  /// In en, this message translates to:
  /// **'By {sampai}'**
  String permintaanTanggalSampaiSaja(String sampai);

  /// No description provided for @permintaanCatatanPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Customer note'**
  String get permintaanCatatanPelanggan;

  /// No description provided for @permintaanAlasanPenolakan.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get permintaanAlasanPenolakan;

  /// No description provided for @permintaanOrderLahir.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get permintaanOrderLahir;

  /// No description provided for @permintaanDiputuskanOleh.
  ///
  /// In en, this message translates to:
  /// **'Decided by {nama}'**
  String permintaanDiputuskanOleh(String nama);

  /// No description provided for @permintaanAlatDaftar.
  ///
  /// In en, this message translates to:
  /// **'Instruments ({jumlah})'**
  String permintaanAlatDaftar(int jumlah);

  /// No description provided for @permintaanAlatTerdaftar.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get permintaanAlatTerdaftar;

  /// No description provided for @permintaanAlatBaru.
  ///
  /// In en, this message translates to:
  /// **'New instrument'**
  String get permintaanAlatBaru;

  /// No description provided for @permintaanSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get permintaanSerial;

  /// No description provided for @permintaanSerialKosong.
  ///
  /// In en, this message translates to:
  /// **'Serial number not provided'**
  String get permintaanSerialKosong;

  /// No description provided for @permintaanNoIdentifikasi.
  ///
  /// In en, this message translates to:
  /// **'Identification no.'**
  String get permintaanNoIdentifikasi;

  /// No description provided for @permintaanRentang.
  ///
  /// In en, this message translates to:
  /// **'Measuring range'**
  String get permintaanRentang;

  /// No description provided for @permintaanResolusi.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get permintaanResolusi;

  /// No description provided for @permintaanLokasi.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permintaanLokasi;

  /// No description provided for @permintaanCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get permintaanCatatan;

  /// No description provided for @permintaanPerluDilengkapi.
  ///
  /// In en, this message translates to:
  /// **'Complete when accepting'**
  String get permintaanPerluDilengkapi;

  /// No description provided for @permintaanTerima.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get permintaanTerima;

  /// No description provided for @permintaanTolak.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get permintaanTolak;

  /// No description provided for @permintaanTerimaJudul.
  ///
  /// In en, this message translates to:
  /// **'Accept request'**
  String get permintaanTerimaJudul;

  /// No description provided for @permintaanTerimaInfo.
  ///
  /// In en, this message translates to:
  /// **'An order is created from this request, and new instruments are registered under the customer\'s company.'**
  String get permintaanTerimaInfo;

  /// No description provided for @permintaanLengkapiAlatBaru.
  ///
  /// In en, this message translates to:
  /// **'Complete new instruments'**
  String get permintaanLengkapiAlatBaru;

  /// No description provided for @permintaanKategori.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get permintaanKategori;

  /// No description provided for @permintaanKategoriWajib.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get permintaanKategoriWajib;

  /// No description provided for @permintaanKategoriGagal.
  ///
  /// In en, this message translates to:
  /// **'The category list could not be loaded.'**
  String get permintaanKategoriGagal;

  /// No description provided for @permintaanKategoriIdKosong.
  ///
  /// In en, this message translates to:
  /// **'Categories cannot be chosen yet: the server did not send category ids.'**
  String get permintaanKategoriIdKosong;

  /// No description provided for @permintaanSerialWajib.
  ///
  /// In en, this message translates to:
  /// **'Enter the serial number'**
  String get permintaanSerialWajib;

  /// No description provided for @permintaanSerialBentrokSaran.
  ///
  /// In en, this message translates to:
  /// **'Change the serial number, or reject this request and ask the customer to pick the instrument from their list.'**
  String get permintaanSerialBentrokSaran;

  /// No description provided for @permintaanTanggalMasuk.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get permintaanTanggalMasuk;

  /// No description provided for @permintaanJanjiSelesai.
  ///
  /// In en, this message translates to:
  /// **'Promised by (optional)'**
  String get permintaanJanjiSelesai;

  /// No description provided for @permintaanCatatanOrder.
  ///
  /// In en, this message translates to:
  /// **'Note for the order (optional)'**
  String get permintaanCatatanOrder;

  /// No description provided for @permintaanTerimaKirim.
  ///
  /// In en, this message translates to:
  /// **'Accept and create order'**
  String get permintaanTerimaKirim;

  /// No description provided for @permintaanGalatLain.
  ///
  /// In en, this message translates to:
  /// **'The request could not be accepted. Check the form.'**
  String get permintaanGalatLain;

  /// No description provided for @permintaanDiterimaToast.
  ///
  /// In en, this message translates to:
  /// **'Request accepted. Order {nomor} created.'**
  String permintaanDiterimaToast(String nomor);

  /// No description provided for @permintaanDitolakToast.
  ///
  /// In en, this message translates to:
  /// **'Request rejected. The reason was sent to the customer.'**
  String get permintaanDitolakToast;

  /// No description provided for @permintaanTolakJudul.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get permintaanTolakJudul;

  /// No description provided for @permintaanTolakPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Write for the customer, not an internal note'**
  String get permintaanTolakPetunjuk;

  /// No description provided for @permintaanTolakHelper.
  ///
  /// In en, this message translates to:
  /// **'The customer reads this as written. At least {minimal} characters.'**
  String permintaanTolakHelper(int minimal);

  /// No description provided for @permintaanTolakKirim.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get permintaanTolakKirim;

  /// No description provided for @permintaanPesanKosong.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get permintaanPesanKosong;

  /// No description provided for @permintaanPesanTulis.
  ///
  /// In en, this message translates to:
  /// **'Write a message to the customer'**
  String get permintaanPesanTulis;

  /// No description provided for @permintaanPesanKirim.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get permintaanPesanKirim;

  /// No description provided for @permintaanPesanDitutup.
  ///
  /// In en, this message translates to:
  /// **'The conversation is closed because this request was rejected or cancelled.'**
  String get permintaanPesanDitutup;

  /// No description provided for @permintaanPesanGagal.
  ///
  /// In en, this message translates to:
  /// **'Messages could not be loaded.'**
  String get permintaanPesanGagal;

  /// No description provided for @permintaanPesanKamu.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get permintaanPesanKamu;

  /// No description provided for @sertDokStatus.
  ///
  /// In en, this message translates to:
  /// **'Document status'**
  String get sertDokStatus;

  /// No description provided for @sertDokBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get sertDokBerlaku;

  /// No description provided for @sertDokDigantikan.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get sertDokDigantikan;

  /// No description provided for @sertDokDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get sertDokDibatalkan;

  /// No description provided for @sertDokBelumTerbit.
  ///
  /// In en, this message translates to:
  /// **'Not yet issued'**
  String get sertDokBelumTerbit;

  /// No description provided for @sertDokRevisiKe.
  ///
  /// In en, this message translates to:
  /// **'Revision {n}'**
  String sertDokRevisiKe(int n);

  /// No description provided for @sertDokMenggantikan.
  ///
  /// In en, this message translates to:
  /// **'replaces'**
  String get sertDokMenggantikan;

  /// No description provided for @sertDokAlasanRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revision reason (internal)'**
  String get sertDokAlasanRevisi;

  /// No description provided for @sertDokDigantikanOleh.
  ///
  /// In en, this message translates to:
  /// **'Superseded by'**
  String get sertDokDigantikanOleh;

  /// No description provided for @sertDokDibatalkanPada.
  ///
  /// In en, this message translates to:
  /// **'Cancelled on'**
  String get sertDokDibatalkanPada;

  /// No description provided for @sertDokDibatalkanOleh.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by'**
  String get sertDokDibatalkanOleh;

  /// No description provided for @sertDokAlasanInternal.
  ///
  /// In en, this message translates to:
  /// **'Reason (internal)'**
  String get sertDokAlasanInternal;

  /// No description provided for @sertDokCatatanPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Note for the customer'**
  String get sertDokCatatanPelanggan;

  /// No description provided for @sertRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revise certificate'**
  String get sertRevisi;

  /// No description provided for @sertBatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancel certificate'**
  String get sertBatalkan;

  /// No description provided for @sertRevisiTanpaData.
  ///
  /// In en, this message translates to:
  /// **'This certificate was issued before its printed data was stored, so it cannot be revised from the app yet.'**
  String get sertRevisiTanpaData;

  /// No description provided for @revisiJudul.
  ///
  /// In en, this message translates to:
  /// **'Revise certificate'**
  String get revisiJudul;

  /// No description provided for @revisiPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'The fields start with the values printed on this certificate. Change only what is wrong; the old certificate stays as it is and a new revision is issued.'**
  String get revisiPetunjuk;

  /// No description provided for @revisiFieldPemilik.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get revisiFieldPemilik;

  /// No description provided for @revisiFieldAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get revisiFieldAlamat;

  /// No description provided for @revisiFieldMerk.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get revisiFieldMerk;

  /// No description provided for @revisiFieldTipe.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get revisiFieldTipe;

  /// No description provided for @revisiFieldNomorSeri.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get revisiFieldNomorSeri;

  /// No description provided for @revisiFieldLokasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration location'**
  String get revisiFieldLokasi;

  /// No description provided for @revisiFieldTanggalKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration date'**
  String get revisiFieldTanggalKalibrasi;

  /// No description provided for @revisiFieldBerlakuSampai.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get revisiFieldBerlakuSampai;

  /// No description provided for @revisiAlasan.
  ///
  /// In en, this message translates to:
  /// **'Revision reason'**
  String get revisiAlasan;

  /// No description provided for @revisiAlasanHelper.
  ///
  /// In en, this message translates to:
  /// **'Internal, not shown to the customer.'**
  String get revisiAlasanHelper;

  /// No description provided for @revisiCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note for the customer (optional)'**
  String get revisiCatatan;

  /// No description provided for @revisiCatatanHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown to the customer as written on the revised certificate.'**
  String get revisiCatatanHelper;

  /// No description provided for @revisiKirim.
  ///
  /// In en, this message translates to:
  /// **'Issue revision'**
  String get revisiKirim;

  /// No description provided for @revisiAlasanWajib.
  ///
  /// In en, this message translates to:
  /// **'A revision reason is required.'**
  String get revisiAlasanWajib;

  /// No description provided for @revisiIsianWajib.
  ///
  /// In en, this message translates to:
  /// **'This field cannot be left empty.'**
  String get revisiIsianWajib;

  /// No description provided for @revisiTidakAdaPerubahan.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed. Change at least one field.'**
  String get revisiTidakAdaPerubahan;

  /// No description provided for @revisiBerlakuSesudah.
  ///
  /// In en, this message translates to:
  /// **'Must be after the calibration date.'**
  String get revisiBerlakuSesudah;

  /// No description provided for @revisiPeriksaIsian.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields.'**
  String get revisiPeriksaIsian;

  /// No description provided for @revisiTerkirim.
  ///
  /// In en, this message translates to:
  /// **'Revision {nomor} is being issued.'**
  String revisiTerkirim(String nomor);

  /// No description provided for @batalJudul.
  ///
  /// In en, this message translates to:
  /// **'Cancel {nomor}?'**
  String batalJudul(String nomor);

  /// No description provided for @batalPenjelasan.
  ///
  /// In en, this message translates to:
  /// **'Cancellation is final and cannot be undone. A previous certificate that was already superseded does not become valid again.'**
  String get batalPenjelasan;

  /// No description provided for @batalJadwalDikosongkan.
  ///
  /// In en, this message translates to:
  /// **'This is the only valid certificate for this instrument. Its recalibration schedule will be cleared.'**
  String get batalJadwalDikosongkan;

  /// No description provided for @batalJatuhKe.
  ///
  /// In en, this message translates to:
  /// **'The instrument recalibration schedule will go back to {nomor} (valid until {tanggal}).'**
  String batalJatuhKe(String nomor, String tanggal);

  /// No description provided for @batalAlasan.
  ///
  /// In en, this message translates to:
  /// **'Cancellation reason'**
  String get batalAlasan;

  /// No description provided for @batalAlasanHelper.
  ///
  /// In en, this message translates to:
  /// **'Internal, not shown to the customer.'**
  String get batalAlasanHelper;

  /// No description provided for @batalCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note for the customer (optional)'**
  String get batalCatatan;

  /// No description provided for @batalCatatanHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown to the customer as written in their app.'**
  String get batalCatatanHelper;

  /// No description provided for @batalKirim.
  ///
  /// In en, this message translates to:
  /// **'Cancel certificate'**
  String get batalKirim;

  /// No description provided for @batalAlasanWajib.
  ///
  /// In en, this message translates to:
  /// **'A cancellation reason is required.'**
  String get batalAlasanWajib;

  /// No description provided for @batalBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Certificate cancelled.'**
  String get batalBerhasil;

  /// No description provided for @fotoPelangganBuka.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get fotoPelangganBuka;

  /// No description provided for @koreksiJudul.
  ///
  /// In en, this message translates to:
  /// **'Customer corrections'**
  String get koreksiJudul;

  /// No description provided for @koreksiBadge.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} corrections pending'**
  String koreksiBadge(int jumlah);

  /// No description provided for @koreksiTabMenunggu.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get koreksiTabMenunggu;

  /// No description provided for @koreksiTabDiterima.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get koreksiTabDiterima;

  /// No description provided for @koreksiTabDitolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get koreksiTabDitolak;

  /// No description provided for @koreksiTabSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get koreksiTabSemua;

  /// No description provided for @koreksiStatusMenunggu.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get koreksiStatusMenunggu;

  /// No description provided for @koreksiStatusDiterima.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get koreksiStatusDiterima;

  /// No description provided for @koreksiStatusDitolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get koreksiStatusDitolak;

  /// No description provided for @koreksiKosongMenunggu.
  ///
  /// In en, this message translates to:
  /// **'No corrections are waiting.'**
  String get koreksiKosongMenunggu;

  /// No description provided for @koreksiKosong.
  ///
  /// In en, this message translates to:
  /// **'No corrections here yet.'**
  String get koreksiKosong;

  /// No description provided for @koreksiGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Corrections could not be loaded.'**
  String get koreksiGagalMuat;

  /// No description provided for @koreksiGagalDetail.
  ///
  /// In en, this message translates to:
  /// **'This correction was not found or could not be loaded.'**
  String get koreksiGagalDetail;

  /// No description provided for @koreksiJenisAlat.
  ///
  /// In en, this message translates to:
  /// **'Instrument correction'**
  String get koreksiJenisAlat;

  /// No description provided for @koreksiJenisSertifikat.
  ///
  /// In en, this message translates to:
  /// **'Certificate correction'**
  String get koreksiJenisSertifikat;

  /// No description provided for @koreksiJumlahPerubahan.
  ///
  /// In en, this message translates to:
  /// **'{n} changes'**
  String koreksiJumlahPerubahan(int n);

  /// No description provided for @koreksiJumlahFoto.
  ///
  /// In en, this message translates to:
  /// **'{n} photos'**
  String koreksiJumlahFoto(int n);

  /// No description provided for @koreksiDetailJudul.
  ///
  /// In en, this message translates to:
  /// **'Correction #{id}'**
  String koreksiDetailJudul(int id);

  /// No description provided for @koreksiDiajukan.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get koreksiDiajukan;

  /// No description provided for @koreksiTargetAlat.
  ///
  /// In en, this message translates to:
  /// **'Instrument'**
  String get koreksiTargetAlat;

  /// No description provided for @koreksiTargetSertifikat.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get koreksiTargetSertifikat;

  /// No description provided for @koreksiPerubahanJudul.
  ///
  /// In en, this message translates to:
  /// **'Requested changes ({n})'**
  String koreksiPerubahanJudul(int n);

  /// No description provided for @koreksiNilaiLama.
  ///
  /// In en, this message translates to:
  /// **'Old value'**
  String get koreksiNilaiLama;

  /// No description provided for @koreksiNilaiBaru.
  ///
  /// In en, this message translates to:
  /// **'New value'**
  String get koreksiNilaiBaru;

  /// No description provided for @koreksiCatatanPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Customer note'**
  String get koreksiCatatanPelanggan;

  /// No description provided for @koreksiFoto.
  ///
  /// In en, this message translates to:
  /// **'Photos ({n})'**
  String koreksiFoto(int n);

  /// No description provided for @koreksiTanggapan.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get koreksiTanggapan;

  /// No description provided for @koreksiDitinjau.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get koreksiDitinjau;

  /// No description provided for @koreksiRevisiLahir.
  ///
  /// In en, this message translates to:
  /// **'Replacement certificate'**
  String get koreksiRevisiLahir;

  /// No description provided for @koreksiTerima.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get koreksiTerima;

  /// No description provided for @koreksiTolak.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get koreksiTolak;

  /// No description provided for @koreksiBacaSaja.
  ///
  /// In en, this message translates to:
  /// **'Super admins can only view. Accepting and rejecting corrections is done by admins.'**
  String get koreksiBacaSaja;

  /// No description provided for @koreksiDiterimaToast.
  ///
  /// In en, this message translates to:
  /// **'Correction accepted and applied.'**
  String get koreksiDiterimaToast;

  /// No description provided for @koreksiDiterimaRevisiToast.
  ///
  /// In en, this message translates to:
  /// **'Correction accepted. Revision {nomor} is being issued.'**
  String koreksiDiterimaRevisiToast(String nomor);

  /// No description provided for @koreksiDitolakToast.
  ///
  /// In en, this message translates to:
  /// **'Correction rejected.'**
  String get koreksiDitolakToast;

  /// No description provided for @koreksiTerimaJudul.
  ///
  /// In en, this message translates to:
  /// **'Accept correction'**
  String get koreksiTerimaJudul;

  /// No description provided for @koreksiTerimaPenjelasanAlat.
  ///
  /// In en, this message translates to:
  /// **'The instrument data will be changed right away and recorded in its history. Correct the values below if needed.'**
  String get koreksiTerimaPenjelasanAlat;

  /// No description provided for @koreksiTerimaPenjelasanSertifikat.
  ///
  /// In en, this message translates to:
  /// **'A certificate revision will be issued with the values below. Correct them if needed.'**
  String get koreksiTerimaPenjelasanSertifikat;

  /// No description provided for @koreksiNilaiDiminta.
  ///
  /// In en, this message translates to:
  /// **'Requested by the customer: {nilai}'**
  String koreksiNilaiDiminta(String nilai);

  /// No description provided for @koreksiNilaiWajib.
  ///
  /// In en, this message translates to:
  /// **'The value cannot be empty.'**
  String get koreksiNilaiWajib;

  /// No description provided for @koreksiAlasanRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revision reason (optional)'**
  String get koreksiAlasanRevisi;

  /// No description provided for @koreksiAlasanRevisiHelper.
  ///
  /// In en, this message translates to:
  /// **'Empty = \"Correction from customer #{id}\".'**
  String koreksiAlasanRevisiHelper(int id);

  /// No description provided for @koreksiTanggapanOpsional.
  ///
  /// In en, this message translates to:
  /// **'Response for the customer (optional)'**
  String get koreksiTanggapanOpsional;

  /// No description provided for @koreksiTanggapanHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown to the customer as written.'**
  String get koreksiTanggapanHelper;

  /// No description provided for @koreksiTerimaKirim.
  ///
  /// In en, this message translates to:
  /// **'Accept correction'**
  String get koreksiTerimaKirim;

  /// No description provided for @koreksiTanggapanWajib.
  ///
  /// In en, this message translates to:
  /// **'A response is required.'**
  String get koreksiTanggapanWajib;

  /// No description provided for @koreksiTolakJudul.
  ///
  /// In en, this message translates to:
  /// **'Reject correction'**
  String get koreksiTolakJudul;

  /// No description provided for @koreksiTolakPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Write the reason for rejecting, for the customer'**
  String get koreksiTolakPetunjuk;

  /// No description provided for @koreksiTolakHelper.
  ///
  /// In en, this message translates to:
  /// **'Required. Shown to the customer as written.'**
  String get koreksiTolakHelper;

  /// No description provided for @koreksiTolakKirim.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get koreksiTolakKirim;

  /// No description provided for @permintaanPerjalanan.
  ///
  /// In en, this message translates to:
  /// **'Instrument journey'**
  String get permintaanPerjalanan;

  /// No description provided for @permintaanProgres.
  ///
  /// In en, this message translates to:
  /// **'{selesai} of {total} instruments done'**
  String permintaanProgres(int selesai, int total);

  /// No description provided for @permintaanResi.
  ///
  /// In en, this message translates to:
  /// **'Shipping receipt'**
  String get permintaanResi;

  /// No description provided for @permintaanResiDiisi.
  ///
  /// In en, this message translates to:
  /// **'Filled in {waktu}'**
  String permintaanResiDiisi(String waktu);

  /// No description provided for @permintaanJadwal.
  ///
  /// In en, this message translates to:
  /// **'Technician schedule'**
  String get permintaanJadwal;

  /// No description provided for @permintaanAlatTiba.
  ///
  /// In en, this message translates to:
  /// **'Instrument arrived at the lab'**
  String get permintaanAlatTiba;

  /// No description provided for @permintaanFotoAlat.
  ///
  /// In en, this message translates to:
  /// **'Nameplate photos ({n})'**
  String permintaanFotoAlat(int n);

  /// No description provided for @permintaanJadwalkan.
  ///
  /// In en, this message translates to:
  /// **'Schedule technician'**
  String get permintaanJadwalkan;

  /// No description provided for @permintaanAlatTibaTombol.
  ///
  /// In en, this message translates to:
  /// **'Mark instrument arrived'**
  String get permintaanAlatTibaTombol;

  /// No description provided for @alatTibaToast.
  ///
  /// In en, this message translates to:
  /// **'Instrument marked as arrived.'**
  String get alatTibaToast;

  /// No description provided for @jadwalToast.
  ///
  /// In en, this message translates to:
  /// **'Technician schedule saved.'**
  String get jadwalToast;

  /// No description provided for @jadwalJudul2.
  ///
  /// In en, this message translates to:
  /// **'Schedule technician'**
  String get jadwalJudul2;

  /// No description provided for @jadwalPenjelasan.
  ///
  /// In en, this message translates to:
  /// **'A technician will collect the instrument at the customer location. The customer is notified in their app.'**
  String get jadwalPenjelasan;

  /// No description provided for @jadwalTanggal.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get jadwalTanggal;

  /// No description provided for @jadwalJam.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get jadwalJam;

  /// No description provided for @jadwalLokasi.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get jadwalLokasi;

  /// No description provided for @jadwalCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get jadwalCatatan;

  /// No description provided for @jadwalSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get jadwalSimpan;

  /// No description provided for @jadwalWaktuWajib.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time first.'**
  String get jadwalWaktuWajib;

  /// No description provided for @riwayatPersetujuanJudul.
  ///
  /// In en, this message translates to:
  /// **'Approval history'**
  String get riwayatPersetujuanJudul;

  /// No description provided for @riwayatPersetujuanRingkas.
  ///
  /// In en, this message translates to:
  /// **'Rejected {jumlah} times'**
  String riwayatPersetujuanRingkas(int jumlah);

  /// No description provided for @riwayatPersetujuanKosong.
  ///
  /// In en, this message translates to:
  /// **'No approval history yet.'**
  String get riwayatPersetujuanKosong;

  /// No description provided for @riwayatPersetujuanGagal.
  ///
  /// In en, this message translates to:
  /// **'Approval history could not be loaded.'**
  String get riwayatPersetujuanGagal;

  /// No description provided for @riwayatPersetujuanCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get riwayatPersetujuanCobaLagi;

  /// No description provided for @riwayatJenisDitolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected — needs revision'**
  String get riwayatJenisDitolak;

  /// No description provided for @riwayatJenisDiajukan.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get riwayatJenisDiajukan;

  /// No description provided for @riwayatJenisDiajukanUlang.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted after revision'**
  String get riwayatJenisDiajukanUlang;

  /// No description provided for @riwayatJenisDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get riwayatJenisDisetujui;

  /// No description provided for @riwayatJenisMenungguPengesahan.
  ///
  /// In en, this message translates to:
  /// **'Awaiting endorsement'**
  String get riwayatJenisMenungguPengesahan;

  /// No description provided for @riwayatJenisKembaliDraft.
  ///
  /// In en, this message translates to:
  /// **'Back to draft'**
  String get riwayatJenisKembaliDraft;

  /// No description provided for @riwayatOlehSistem.
  ///
  /// In en, this message translates to:
  /// **'system'**
  String get riwayatOlehSistem;

  /// No description provided for @riwayatKolomDitandai.
  ///
  /// In en, this message translates to:
  /// **'Marked fields/cells: {daftar}'**
  String riwayatKolomDitandai(String daftar);

  /// No description provided for @riwayatPersetujuanKetuk.
  ///
  /// In en, this message translates to:
  /// **'Tap to see every rejection and its reason'**
  String get riwayatPersetujuanKetuk;

  /// No description provided for @riwayatCariHint.
  ///
  /// In en, this message translates to:
  /// **'Search session no., device, customer, certificate/serial no.'**
  String get riwayatCariHint;

  /// No description provided for @riwayatCariHapus.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get riwayatCariHapus;

  /// No description provided for @riwayatCariKosong.
  ///
  /// In en, this message translates to:
  /// **'No history matches \"{kata}\".'**
  String riwayatCariKosong(String kata);

  /// No description provided for @riwayatCariKosongSaran.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or search by session or certificate number.'**
  String get riwayatCariKosongSaran;

  /// No description provided for @riwayatSemuaTersembunyi.
  ///
  /// In en, this message translates to:
  /// **'All of your history is hidden. The data is still stored.'**
  String get riwayatSemuaTersembunyi;

  /// No description provided for @riwayatAdaCocokTersembunyi.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} match(es) are in your hidden history.'**
  String riwayatAdaCocokTersembunyi(int jumlah);

  /// No description provided for @riwayatTampilkanTersembunyi.
  ///
  /// In en, this message translates to:
  /// **'Show hidden ({jumlah})'**
  String riwayatTampilkanTersembunyi(int jumlah);

  /// No description provided for @riwayatMenuOpsi.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get riwayatMenuOpsi;

  /// No description provided for @riwayatSembunyikan.
  ///
  /// In en, this message translates to:
  /// **'Hide from my History'**
  String get riwayatSembunyikan;

  /// No description provided for @riwayatSembunyikanKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Data & certificate stay stored'**
  String get riwayatSembunyikanKeterangan;

  /// No description provided for @riwayatTampilkanLagi.
  ///
  /// In en, this message translates to:
  /// **'Show in History again'**
  String get riwayatTampilkanLagi;

  /// No description provided for @riwayatDisembunyikanSnack.
  ///
  /// In en, this message translates to:
  /// **'Hidden from your History. Data & certificate stay stored.'**
  String get riwayatDisembunyikanSnack;

  /// No description provided for @riwayatDitampilkanLagiSnack.
  ///
  /// In en, this message translates to:
  /// **'Shown in History again.'**
  String get riwayatDitampilkanLagiSnack;

  /// No description provided for @riwayatUrungkan.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get riwayatUrungkan;

  /// No description provided for @riwayatSembunyikanGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t hide: {pesan}'**
  String riwayatSembunyikanGagal(String pesan);

  /// No description provided for @riwayatTampilkanLagiGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t show again: {pesan}'**
  String riwayatTampilkanLagiGagal(String pesan);

  /// No description provided for @riwayatSembunyikanDitolak.
  ///
  /// In en, this message translates to:
  /// **'This account can\'t hide history.'**
  String get riwayatSembunyikanDitolak;

  /// No description provided for @riwayatLencanaTersembunyi.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get riwayatLencanaTersembunyi;

  /// No description provided for @riwayatSertifikatTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get riwayatSertifikatTerbit;

  /// No description provided for @riwayatSertifikatDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get riwayatSertifikatDibatalkan;

  /// No description provided for @riwayatSertifikatDiproses.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get riwayatSertifikatDiproses;

  /// No description provided for @riwayatSertifikatGagal.
  ///
  /// In en, this message translates to:
  /// **'Generation failed'**
  String get riwayatSertifikatGagal;

  /// No description provided for @lkDisimpanDiHp.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device, will be sent automatically when online'**
  String get lkDisimpanDiHp;

  /// No description provided for @lkDipulihkanDariHp.
  ///
  /// In en, this message translates to:
  /// **'Restored from this device — last saved {waktu}'**
  String lkDipulihkanDariHp(String waktu);

  /// No description provided for @lkBuangSalinanHp.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get lkBuangSalinanHp;

  /// No description provided for @lkBuangSalinanHpJudul.
  ///
  /// In en, this message translates to:
  /// **'Discard the copy on this device?'**
  String get lkBuangSalinanHpJudul;

  /// No description provided for @lkBuangSalinanHpIsi.
  ///
  /// In en, this message translates to:
  /// **'Entries that haven\'t reached the server will be lost, and the worksheet reloads from the server version.'**
  String get lkBuangSalinanHpIsi;

  /// No description provided for @lkBuangSalinanHpBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get lkBuangSalinanHpBatal;

  /// No description provided for @lkSalinanHpLebihLama.
  ///
  /// In en, this message translates to:
  /// **'The copy on this device is older than the server version, so the server version is used.'**
  String get lkSalinanHpLebihLama;

  /// No description provided for @drafLokalJudul.
  ///
  /// In en, this message translates to:
  /// **'Not yet synced (on this device)'**
  String get drafLokalJudul;

  /// No description provided for @drafServerJudul.
  ///
  /// In en, this message translates to:
  /// **'Drafts on the server'**
  String get drafServerJudul;

  /// No description provided for @drafLokalMenunggu.
  ///
  /// In en, this message translates to:
  /// **'Waiting for signal — sent automatically'**
  String get drafLokalMenunggu;

  /// No description provided for @drafLokalPerluDiperbaiki.
  ///
  /// In en, this message translates to:
  /// **'Needs fixing: {pesan}'**
  String drafLokalPerluDiperbaiki(String pesan);

  /// No description provided for @drafLokalHanyaDiHp.
  ///
  /// In en, this message translates to:
  /// **'Only on this device — not saved to the server yet'**
  String get drafLokalHanyaDiHp;

  /// No description provided for @drafLokalTanpaAlat.
  ///
  /// In en, this message translates to:
  /// **'Worksheet without equipment'**
  String get drafLokalTanpaAlat;

  /// No description provided for @lkVersiBentrokJudul.
  ///
  /// In en, this message translates to:
  /// **'The server version is newer'**
  String get lkVersiBentrokJudul;

  /// No description provided for @lkVersiBentrokIsi.
  ///
  /// In en, this message translates to:
  /// **'This worksheet was changed on the server after the unsent draft on this device was saved. Choose which version to keep — the other one is discarded.'**
  String get lkVersiBentrokIsi;

  /// No description provided for @lkPakaiVersiHp.
  ///
  /// In en, this message translates to:
  /// **'Use this device\'s version'**
  String get lkPakaiVersiHp;

  /// No description provided for @lkPakaiVersiServer.
  ///
  /// In en, this message translates to:
  /// **'Use the server version'**
  String get lkPakaiVersiServer;

  /// No description provided for @drafTertundaMengirim.
  ///
  /// In en, this message translates to:
  /// **'Sending drafts that haven\'t reached the server…'**
  String get drafTertundaMengirim;

  /// No description provided for @drafTertundaLogoutJudul.
  ///
  /// In en, this message translates to:
  /// **'Unsent drafts'**
  String get drafTertundaLogoutJudul;

  /// No description provided for @drafTertundaLogoutIsi.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} drafts not sent yet. They stay saved on this tablet and are sent when you log in again.'**
  String drafTertundaLogoutIsi(int jumlah);

  /// No description provided for @drafTertundaLogoutBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get drafTertundaLogoutBatal;

  /// No description provided for @drafTertundaLogoutLanjut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get drafTertundaLogoutLanjut;

  /// Kaki lembar kerja: versi data acuan yang membangun lembar ini (CR-48 FR-21). paket = kode paket dari server, mis. micrometer; ditampilkan dengan huruf angka.
  ///
  /// In en, this message translates to:
  /// **'reference data {paket} v{nomor}'**
  String lkKakiVersiAcuan(String paket, int nomor);

  /// Studio Data Acuan (CR-48): judul menu & seksi. Istilah layar: 'data acuan', bukan 'database'/'rumus'.
  ///
  /// In en, this message translates to:
  /// **'Reference data'**
  String get acuanJudul;

  /// No description provided for @acuanPaketJudul.
  ///
  /// In en, this message translates to:
  /// **'Reference data packages'**
  String get acuanPaketJudul;

  /// No description provided for @acuanPaketKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Standard values, corrections, CMC bands and method constants per instrument, versioned on the server. This screen is read-only.'**
  String get acuanPaketKeterangan;

  /// No description provided for @acuanPaketKosong.
  ///
  /// In en, this message translates to:
  /// **'No reference data packages yet.'**
  String get acuanPaketKosong;

  /// Hanya ditampilkan ke super admin (04-UI-UX-Flow §5 S1 kosong).
  ///
  /// In en, this message translates to:
  /// **'Version 1 comes from the initial import on the server: php artisan acuan:impor-awal'**
  String get acuanPaketKosongPetunjuk;

  /// No description provided for @acuanBelumDiimpor.
  ///
  /// In en, this message translates to:
  /// **'Not imported yet'**
  String get acuanBelumDiimpor;

  /// No description provided for @acuanBelumDiimporKet.
  ///
  /// In en, this message translates to:
  /// **'The server has a schema for this instrument, but this lab has not imported version 1.'**
  String get acuanBelumDiimporKet;

  /// No description provided for @acuanVersiNomor.
  ///
  /// In en, this message translates to:
  /// **'v{nomor}'**
  String acuanVersiNomor(int nomor);

  /// No description provided for @acuanVersiBerlakuSejak.
  ///
  /// In en, this message translates to:
  /// **'v{nomor} · in force since {tanggal}'**
  String acuanVersiBerlakuSejak(int nomor, String tanggal);

  /// No description provided for @acuanTanpaVersiAktif.
  ///
  /// In en, this message translates to:
  /// **'No active version'**
  String get acuanTanpaVersiAktif;

  /// No description provided for @acuanTanpaVersiAktifKet.
  ///
  /// In en, this message translates to:
  /// **'No version of this package is in force today.'**
  String get acuanTanpaVersiAktifKet;

  /// No description provided for @acuanJumlahLembar.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 sheet} other{{n} sheets}}'**
  String acuanJumlahLembar(int n);

  /// No description provided for @acuanJumlahDraf.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 draft} other{{n} drafts}}'**
  String acuanJumlahDraf(int n);

  /// No description provided for @acuanTerjadwal.
  ///
  /// In en, this message translates to:
  /// **'Scheduled: v{nomor} from {tanggal}'**
  String acuanTerjadwal(int nomor, String tanggal);

  /// No description provided for @acuanGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Reference data could not be loaded.'**
  String get acuanGagalMuat;

  /// No description provided for @acuanCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get acuanCobaLagi;

  /// No description provided for @acuanButuhIzinJudul.
  ///
  /// In en, this message translates to:
  /// **'Requires data-acuan.lihat permission'**
  String get acuanButuhIzinJudul;

  /// No description provided for @acuanButuhIzinKet.
  ///
  /// In en, this message translates to:
  /// **'This account has no access to reference data. Ask the lab admin to grant it. The server rejects direct calls as well.'**
  String get acuanButuhIzinKet;

  /// No description provided for @acuanStatusDraf.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get acuanStatusDraf;

  /// No description provided for @acuanStatusDiajukan.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get acuanStatusDiajukan;

  /// No description provided for @acuanStatusTerjadwal.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get acuanStatusTerjadwal;

  /// No description provided for @acuanStatusAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get acuanStatusAktif;

  /// No description provided for @acuanStatusPensiun.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get acuanStatusPensiun;

  /// No description provided for @acuanStatusDitolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get acuanStatusDitolak;

  /// No description provided for @acuanStatusDitarik.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get acuanStatusDitarik;

  /// No description provided for @acuanStatusDibuang.
  ///
  /// In en, this message translates to:
  /// **'Discarded'**
  String get acuanStatusDibuang;

  /// No description provided for @acuanBukanVersiAktif.
  ///
  /// In en, this message translates to:
  /// **'This version is {status}: it is not the one used for today\'s sessions.'**
  String acuanBukanVersiAktif(String status);

  /// No description provided for @acuanInfoVersi.
  ///
  /// In en, this message translates to:
  /// **'Version info'**
  String get acuanInfoVersi;

  /// No description provided for @acuanGarisWaktu.
  ///
  /// In en, this message translates to:
  /// **'Version timeline'**
  String get acuanGarisWaktu;

  /// No description provided for @acuanGarisWaktuKosong.
  ///
  /// In en, this message translates to:
  /// **'This package has no versions yet.'**
  String get acuanGarisWaktuKosong;

  /// No description provided for @acuanSkemaKosong.
  ///
  /// In en, this message translates to:
  /// **'This package has no sheet schema on the server.'**
  String get acuanSkemaKosong;

  /// No description provided for @acuanLembarKosong.
  ///
  /// In en, this message translates to:
  /// **'This sheet has no data yet.'**
  String get acuanLembarKosong;

  /// No description provided for @acuanKakiLembar.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 row} other{{n} rows}} · values shown exactly as stored, not rounded'**
  String acuanKakiLembar(int n);

  /// No description provided for @acuanPerluKonfirmasi.
  ///
  /// In en, this message translates to:
  /// **'Needs lab confirmation'**
  String get acuanPerluKonfirmasi;

  /// No description provided for @acuanKolomKunci.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get acuanKolomKunci;

  /// Sel yang ADA di isi tapi bernilai null. Beda dari sel yang tidak ada (ditampilkan —).
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get acuanNilaiKosong;

  /// No description provided for @acuanJenisData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get acuanJenisData;

  /// No description provided for @acuanJenisBentuk.
  ///
  /// In en, this message translates to:
  /// **'Sheet layout'**
  String get acuanJenisBentuk;

  /// No description provided for @acuanInfoStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get acuanInfoStatus;

  /// No description provided for @acuanInfoJenis.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get acuanInfoJenis;

  /// No description provided for @acuanInfoBerlaku.
  ///
  /// In en, this message translates to:
  /// **'In force'**
  String get acuanInfoBerlaku;

  /// No description provided for @acuanBerlakuRentang.
  ///
  /// In en, this message translates to:
  /// **'{mulai} to {sampai}'**
  String acuanBerlakuRentang(String mulai, String sampai);

  /// No description provided for @acuanBerlakuTerbuka.
  ///
  /// In en, this message translates to:
  /// **'since {mulai}, open-ended'**
  String acuanBerlakuTerbuka(String mulai);

  /// No description provided for @acuanBerlakuBelum.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get acuanBerlakuBelum;

  /// No description provided for @acuanInfoSha.
  ///
  /// In en, this message translates to:
  /// **'Content SHA-256'**
  String get acuanInfoSha;

  /// No description provided for @acuanInfoShaBelum.
  ///
  /// In en, this message translates to:
  /// **'Not locked yet (draft)'**
  String get acuanInfoShaBelum;

  /// No description provided for @acuanInfoSkema.
  ///
  /// In en, this message translates to:
  /// **'Schema'**
  String get acuanInfoSkema;

  /// No description provided for @acuanInfoDibuat.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get acuanInfoDibuat;

  /// No description provided for @acuanInfoDisahkan.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get acuanInfoDisahkan;

  /// disahkan_oleh null (mis. versi 1 hasil impor). Jangan mengarang pengesah.
  ///
  /// In en, this message translates to:
  /// **'No approval recorded'**
  String get acuanInfoBelumDisahkan;

  /// Kontrak §15: *_oleh masih id user, bukan nama.
  ///
  /// In en, this message translates to:
  /// **'user #{id} · {waktu}'**
  String acuanInfoOlehPada(int id, String waktu);

  /// No description provided for @acuanInfoAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get acuanInfoAlasan;

  /// No description provided for @acuanInfoRujukan.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get acuanInfoRujukan;

  /// No description provided for @acuanSelJudul.
  ///
  /// In en, this message translates to:
  /// **'Cell details'**
  String get acuanSelJudul;

  /// No description provided for @acuanSelLembar.
  ///
  /// In en, this message translates to:
  /// **'Sheet'**
  String get acuanSelLembar;

  /// No description provided for @acuanSelKunci.
  ///
  /// In en, this message translates to:
  /// **'Row key'**
  String get acuanSelKunci;

  /// No description provided for @acuanSelNilai.
  ///
  /// In en, this message translates to:
  /// **'Stored value'**
  String get acuanSelNilai;

  /// No description provided for @acuanSelTidakAda.
  ///
  /// In en, this message translates to:
  /// **'Not present in this version'**
  String get acuanSelTidakAda;

  /// No description provided for @acuanSelTipe.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get acuanSelTipe;

  /// No description provided for @acuanSelAsal.
  ///
  /// In en, this message translates to:
  /// **'Master workbook cell'**
  String get acuanSelAsal;

  /// No description provided for @acuanSelAsalKosong.
  ///
  /// In en, this message translates to:
  /// **'Not mapped to a master cell'**
  String get acuanSelAsalKosong;

  /// No description provided for @acuanSelPerluKonfirmasiKet.
  ///
  /// In en, this message translates to:
  /// **'The origin of this value has not been confirmed by the lab yet.'**
  String get acuanSelPerluKonfirmasiKet;

  /// No description provided for @acuanSelRiwayat.
  ///
  /// In en, this message translates to:
  /// **'Cell history'**
  String get acuanSelRiwayat;

  /// No description provided for @acuanRiwayatPerVersi.
  ///
  /// In en, this message translates to:
  /// **'Value in each version'**
  String get acuanRiwayatPerVersi;

  /// No description provided for @acuanRiwayatSuntingan.
  ///
  /// In en, this message translates to:
  /// **'Edits'**
  String get acuanRiwayatSuntingan;

  /// No description provided for @acuanRiwayatSuntinganKosong.
  ///
  /// In en, this message translates to:
  /// **'No edits recorded for this cell.'**
  String get acuanRiwayatSuntinganKosong;

  /// No description provided for @acuanSumberKetik.
  ///
  /// In en, this message translates to:
  /// **'typed'**
  String get acuanSumberKetik;

  /// No description provided for @acuanSumberTempel.
  ///
  /// In en, this message translates to:
  /// **'pasted'**
  String get acuanSumberTempel;

  /// No description provided for @acuanSumberImpor.
  ///
  /// In en, this message translates to:
  /// **'imported'**
  String get acuanSumberImpor;

  /// No description provided for @acuanSumberAmbilAlih.
  ///
  /// In en, this message translates to:
  /// **'taken over'**
  String get acuanSumberAmbilAlih;

  /// No description provided for @acuanPenggunaTerhapus.
  ///
  /// In en, this message translates to:
  /// **'account no longer exists'**
  String get acuanPenggunaTerhapus;

  /// No description provided for @acuanBandingkan.
  ///
  /// In en, this message translates to:
  /// **'Compare versions'**
  String get acuanBandingkan;

  /// No description provided for @acuanBandingLama.
  ///
  /// In en, this message translates to:
  /// **'Older version'**
  String get acuanBandingLama;

  /// No description provided for @acuanBandingBaru.
  ///
  /// In en, this message translates to:
  /// **'Newer version'**
  String get acuanBandingBaru;

  /// No description provided for @acuanBandingTidakAdaBeda.
  ///
  /// In en, this message translates to:
  /// **'No differences'**
  String get acuanBandingTidakAdaBeda;

  /// No description provided for @acuanBandingTidakAdaBedaKet.
  ///
  /// In en, this message translates to:
  /// **'v{lama} and v{baru} have identical content in every sheet.'**
  String acuanBandingTidakAdaBedaKet(int lama, int baru);

  /// No description provided for @acuanBandingRingkasan.
  ///
  /// In en, this message translates to:
  /// **'{lembar} sheets changed · {sel} cells · {tambah} rows added · {hapus} rows removed'**
  String acuanBandingRingkasan(int lembar, int sel, int tambah, int hapus);

  /// No description provided for @acuanBandingTanpaVersiData.
  ///
  /// In en, this message translates to:
  /// **'There is no data version to compare yet.'**
  String get acuanBandingTanpaVersiData;

  /// No description provided for @acuanBandingBarisTambah.
  ///
  /// In en, this message translates to:
  /// **'Rows added'**
  String get acuanBandingBarisTambah;

  /// No description provided for @acuanBandingBarisHapus.
  ///
  /// In en, this message translates to:
  /// **'Rows removed'**
  String get acuanBandingBarisHapus;

  /// No description provided for @acuanLama.
  ///
  /// In en, this message translates to:
  /// **'old'**
  String get acuanLama;

  /// No description provided for @acuanBaru.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get acuanBaru;

  /// No description provided for @acuanSelisih.
  ///
  /// In en, this message translates to:
  /// **'difference'**
  String get acuanSelisih;

  /// No description provided for @acuanSelisihRelatif.
  ///
  /// In en, this message translates to:
  /// **'relative'**
  String get acuanSelisihRelatif;

  /// Cermin DataAcuanController::banding (404 untuk teknisi).
  ///
  /// In en, this message translates to:
  /// **'Version comparison is not available to the technician role.'**
  String get acuanBandingTidakTersedia;

  /// Cermin DataAcuanController::riwayatSel (404 untuk teknisi).
  ///
  /// In en, this message translates to:
  /// **'Cell history is not available to the technician role.'**
  String get acuanRiwayatTidakTersedia;

  /// No description provided for @galatPemisahanWewenang.
  ///
  /// In en, this message translates to:
  /// **'You helped fill in this session or confirmed its scanned result, so you cannot approve it yourself. Ask another admin to approve it.'**
  String get galatPemisahanWewenang;

  /// No description provided for @galatNomorOrderWajib.
  ///
  /// In en, this message translates to:
  /// **'The Order Number is still empty. Fill it in before approving.'**
  String get galatNomorOrderWajib;

  /// No description provided for @adminDataJudul.
  ///
  /// In en, this message translates to:
  /// **'Administrative data'**
  String get adminDataJudul;

  /// No description provided for @adminBelumDiisi.
  ///
  /// In en, this message translates to:
  /// **'Not filled in'**
  String get adminBelumDiisi;

  /// No description provided for @adminUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get adminUbah;

  /// No description provided for @adminMetode.
  ///
  /// In en, this message translates to:
  /// **'Calibration method'**
  String get adminMetode;

  /// No description provided for @adminRuangan.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get adminRuangan;

  /// No description provided for @adminTanggalTerima.
  ///
  /// In en, this message translates to:
  /// **'Received date'**
  String get adminTanggalTerima;

  /// No description provided for @adminNomorOrderJudul.
  ///
  /// In en, this message translates to:
  /// **'Fill in the Order Number'**
  String get adminNomorOrderJudul;

  /// No description provided for @adminNomorOrderPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Printed on the certificate. Filled in by Master Data or super admin, never by the technician.'**
  String get adminNomorOrderPetunjuk;

  /// No description provided for @adminNomorOrderKosong.
  ///
  /// In en, this message translates to:
  /// **'The Order Number is required.'**
  String get adminNomorOrderKosong;

  /// No description provided for @adminNomorOrderWajibSetujui.
  ///
  /// In en, this message translates to:
  /// **'Order Number is empty — Approve will ask for it first.'**
  String get adminNomorOrderWajibSetujui;

  /// No description provided for @adminBukaLembar.
  ///
  /// In en, this message translates to:
  /// **'Open technician worksheet'**
  String get adminBukaLembar;

  /// No description provided for @adminGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Administrative data could not be loaded.'**
  String get adminGagalMuat;

  /// No description provided for @adminPilihKosong.
  ///
  /// In en, this message translates to:
  /// **'Nothing to choose from yet.'**
  String get adminPilihKosong;

  /// No description provided for @lkNomorOrderBacaSaja.
  ///
  /// In en, this message translates to:
  /// **'Filled in by Master Data during review — not by the technician.'**
  String get lkNomorOrderBacaSaja;

  /// No description provided for @lkAlasanKoreksiJudul.
  ///
  /// In en, this message translates to:
  /// **'Reason for correction'**
  String get lkAlasanKoreksiJudul;

  /// No description provided for @lkAlasanKoreksiPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'The technician already submitted this session. Changed readings are kept together with their old values — write what was wrong and where the correct value comes from (min. 10 characters).'**
  String get lkAlasanKoreksiPetunjuk;

  /// No description provided for @lkAlasanKoreksiLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get lkAlasanKoreksiLabel;

  /// No description provided for @lkAlasanKoreksiPendek.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get lkAlasanKoreksiPendek;

  /// No description provided for @lkAlasanKoreksiSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get lkAlasanKoreksiSimpan;

  /// No description provided for @sertEncJudulA.
  ///
  /// In en, this message translates to:
  /// **'A) SEBARAN SUHU'**
  String get sertEncJudulA;

  /// No description provided for @sertEncJudulB.
  ///
  /// In en, this message translates to:
  /// **'B) KINERJA ENKLOSUR'**
  String get sertEncJudulB;

  /// No description provided for @sertEncIndikator.
  ///
  /// In en, this message translates to:
  /// **'Pembacaan Indikator Enklosur ({satuan})'**
  String sertEncIndikator(String satuan);

  /// No description provided for @sertEncStandarKoreksi.
  ///
  /// In en, this message translates to:
  /// **'Standar dan Koreksi Indikator ({satuan})'**
  String sertEncStandarKoreksi(String satuan);

  /// No description provided for @sertEncSensorNo.
  ///
  /// In en, this message translates to:
  /// **'Sensor No. ({acuan})'**
  String sertEncSensorNo(String acuan);

  /// No description provided for @sertEncAcuanSatu.
  ///
  /// In en, this message translates to:
  /// **'No. {no} Sensor Acuan'**
  String sertEncAcuanSatu(String no);

  /// No description provided for @sertEncAcuanPerSetPoint.
  ///
  /// In en, this message translates to:
  /// **'Sensor Acuan per set point: No. {daftar}'**
  String sertEncAcuanPerSetPoint(String daftar);

  /// No description provided for @sertEncTerukur.
  ///
  /// In en, this message translates to:
  /// **'Terukur ({satuan})'**
  String sertEncTerukur(String satuan);

  /// No description provided for @sertEncKoreksi.
  ///
  /// In en, this message translates to:
  /// **'Koreksi ({satuan})'**
  String sertEncKoreksi(String satuan);

  /// No description provided for @sertEncU95.
  ///
  /// In en, this message translates to:
  /// **'U95% ± ({satuan})'**
  String sertEncU95(String satuan);

  /// No description provided for @sertEncSuhuSetting.
  ///
  /// In en, this message translates to:
  /// **'Suhu Setting ({satuan})'**
  String sertEncSuhuSetting(String satuan);

  /// No description provided for @sertEncSuhuIndikator.
  ///
  /// In en, this message translates to:
  /// **'Suhu yang diukur Indikator Enklosur ({satuan})'**
  String sertEncSuhuIndikator(String satuan);

  /// No description provided for @sertEncKeseragaman.
  ///
  /// In en, this message translates to:
  /// **'Keseragaman ({satuan})'**
  String sertEncKeseragaman(String satuan);

  /// No description provided for @sertEncKestabilan.
  ///
  /// In en, this message translates to:
  /// **'Kestabilan ({satuan})'**
  String sertEncKestabilan(String satuan);

  /// No description provided for @sertEncVariasi.
  ///
  /// In en, this message translates to:
  /// **'Variasi Keseluruhan ({satuan})'**
  String sertEncVariasi(String satuan);

  /// No description provided for @sertEncKalimatK.
  ///
  /// In en, this message translates to:
  /// **'The uncertainty is taken at a confidence level 95 % and coverage factor ( k ) {tanda} {k}'**
  String sertEncKalimatK(String tanda, String k);

  /// No description provided for @adminThermohygroDiBlokKondisi.
  ///
  /// In en, this message translates to:
  /// **'Chosen in the Environmental Condition block above.'**
  String get adminThermohygroDiBlokKondisi;

  /// No description provided for @adminThermohygro.
  ///
  /// In en, this message translates to:
  /// **'Thermohygro'**
  String get adminThermohygro;

  /// No description provided for @navKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration'**
  String get navKalibrasi;

  /// No description provided for @tekKalibrasiJudul.
  ///
  /// In en, this message translates to:
  /// **'Calibration'**
  String get tekKalibrasiJudul;

  /// No description provided for @tekPerluRevisi.
  ///
  /// In en, this message translates to:
  /// **'Needs revision'**
  String get tekPerluRevisi;

  /// No description provided for @tekPerluRevisiKosong.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fix.'**
  String get tekPerluRevisiKosong;

  /// No description provided for @tekDrafKosong.
  ///
  /// In en, this message translates to:
  /// **'No drafts.'**
  String get tekDrafKosong;

  /// No description provided for @tekTerkirim.
  ///
  /// In en, this message translates to:
  /// **'Recently submitted'**
  String get tekTerkirim;

  /// No description provided for @tekTerkirimKosong.
  ///
  /// In en, this message translates to:
  /// **'Nothing submitted yet.'**
  String get tekTerkirimKosong;

  /// No description provided for @tekGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Could not load this list.'**
  String get tekGagalMuat;

  /// No description provided for @tekProfilTakDikenal.
  ///
  /// In en, this message translates to:
  /// **'This instrument type is not supported on the worksheet yet.'**
  String get tekProfilTakDikenal;

  /// No description provided for @setujuiJudul.
  ///
  /// In en, this message translates to:
  /// **'Approve & issue'**
  String get setujuiJudul;

  /// No description provided for @setujuiPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Master Data types the Order Number and Certificate No.; both are printed on the certificate.'**
  String get setujuiPetunjuk;

  /// No description provided for @setujuiNomorSertifikatLabel.
  ///
  /// In en, this message translates to:
  /// **'Certificate No.'**
  String get setujuiNomorSertifikatLabel;

  /// No description provided for @setujuiNomorSertifikatPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Unique in this lab. Letters, digits and . _ / - only; must not end in -R1, -R2 (revision numbers are system-made).'**
  String get setujuiNomorSertifikatPetunjuk;

  /// No description provided for @setujuiNomorSertifikatKosong.
  ///
  /// In en, this message translates to:
  /// **'Certificate No. is required.'**
  String get setujuiNomorSertifikatKosong;

  /// No description provided for @setujuiNomorSertifikatFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid Certificate No.: letters, digits and . _ / - only, up to 100 characters, no -R<number> suffix.'**
  String get setujuiNomorSertifikatFormat;

  /// No description provided for @setujuiNomorRevisiOtomatis.
  ///
  /// In en, this message translates to:
  /// **'The previous certificate was withdrawn: the revision number (…-R1) is generated by the system.'**
  String get setujuiNomorRevisiOtomatis;

  /// No description provided for @setujuiAksi.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get setujuiAksi;

  /// No description provided for @galatNomorSertifikatWajib.
  ///
  /// In en, this message translates to:
  /// **'The Certificate No. is empty. Type it before approving.'**
  String get galatNomorSertifikatWajib;

  /// No description provided for @galatNomorSertifikatTidakValid.
  ///
  /// In en, this message translates to:
  /// **'Invalid Certificate No.: letters, digits and . _ / - only, up to 100 characters, and no -R<number> suffix.'**
  String get galatNomorSertifikatTidakValid;

  /// No description provided for @galatNomorSertifikatDipakai.
  ///
  /// In en, this message translates to:
  /// **'This Certificate No. is already used by certificate {nomor}. Use another one.'**
  String galatNomorSertifikatDipakai(String nomor);

  /// No description provided for @galatNomorSertifikatDipakaiLain.
  ///
  /// In en, this message translates to:
  /// **'This Certificate No. is already used by another certificate in this lab. Use another one.'**
  String get galatNomorSertifikatDipakaiLain;

  /// No description provided for @tarikAksi.
  ///
  /// In en, this message translates to:
  /// **'Withdraw to worksheet'**
  String get tarikAksi;

  /// No description provided for @tarikJudul.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this certificate to the worksheet?'**
  String get tarikJudul;

  /// No description provided for @tarikPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'The certificate is marked withdrawn and the session returns to awaiting approval for correction. After re-approval a new certificate ending in -R1 is issued. The technician\'s original entries are kept.'**
  String get tarikPetunjuk;

  /// No description provided for @tarikAlasanLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (at least 10 characters)'**
  String get tarikAlasanLabel;

  /// No description provided for @tarikAlasanPendek.
  ///
  /// In en, this message translates to:
  /// **'The reason needs at least 10 characters.'**
  String get tarikAlasanPendek;

  /// No description provided for @tarikSandiLabel.
  ///
  /// In en, this message translates to:
  /// **'Your account password'**
  String get tarikSandiLabel;

  /// No description provided for @tarikSandiKosong.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get tarikSandiKosong;

  /// No description provided for @tarikKirim.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get tarikKirim;

  /// No description provided for @tarikBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Certificate withdrawn. The session is back to awaiting approval.'**
  String get tarikBerhasil;

  /// No description provided for @galatKonfirmasiSandiSalah.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Try again.'**
  String get galatKonfirmasiSandiSalah;

  /// No description provided for @statusDitarik.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get statusDitarik;

  /// No description provided for @stempelDraf.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get stempelDraf;

  /// No description provided for @stempelMenunggu.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get stempelMenunggu;

  /// No description provided for @stempelPerluRevisi.
  ///
  /// In en, this message translates to:
  /// **'Needs revision'**
  String get stempelPerluRevisi;

  /// No description provided for @stempelDisetujui.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get stempelDisetujui;

  /// No description provided for @stempelPass.
  ///
  /// In en, this message translates to:
  /// **'PASS'**
  String get stempelPass;

  /// No description provided for @stempelFail.
  ///
  /// In en, this message translates to:
  /// **'FAIL'**
  String get stempelFail;

  /// No description provided for @stempelDitarik.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get stempelDitarik;

  /// No description provided for @stempelAktif.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get stempelAktif;

  /// No description provided for @stempelNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get stempelNonaktif;

  /// No description provided for @stempelLewatJadwal.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get stempelLewatJadwal;

  /// No description provided for @stempelBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get stempelBerlaku;

  /// No description provided for @stempelSegera.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get stempelSegera;

  /// No description provided for @stempelMasaBerlakuBerakhir.
  ///
  /// In en, this message translates to:
  /// **'Validity ended'**
  String get stempelMasaBerlakuBerakhir;

  /// No description provided for @stempelTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get stempelTerbit;

  /// No description provided for @stempelSedangDibuat.
  ///
  /// In en, this message translates to:
  /// **'Being generated'**
  String get stempelSedangDibuat;

  /// No description provided for @stempelGagalDibuat.
  ///
  /// In en, this message translates to:
  /// **'Generation failed'**
  String get stempelGagalDibuat;

  /// No description provided for @stempelMenungguPersetujuan.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get stempelMenungguPersetujuan;

  /// No description provided for @stempelBaru.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get stempelBaru;

  /// No description provided for @stempelDiproses.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stempelDiproses;

  /// No description provided for @stempelSelesai.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stempelSelesai;

  /// No description provided for @stempelDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stempelDibatalkan;

  /// No description provided for @stempelDigantikanRevisi.
  ///
  /// In en, this message translates to:
  /// **'Superseded by revision'**
  String get stempelDigantikanRevisi;

  /// No description provided for @stempelBelumTerbit.
  ///
  /// In en, this message translates to:
  /// **'Not yet issued'**
  String get stempelBelumTerbit;

  /// No description provided for @stempelSemantik.
  ///
  /// In en, this message translates to:
  /// **'Status: {kata}'**
  String stempelSemantik(String kata);

  /// No description provided for @navLabBeranda.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navLabBeranda;

  /// No description provided for @navLabAntrean.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get navLabAntrean;

  /// No description provided for @navLabAntreanSemantik.
  ///
  /// In en, this message translates to:
  /// **'Approval queue'**
  String get navLabAntreanSemantik;

  /// No description provided for @navLabKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibrate'**
  String get navLabKalibrasi;

  /// No description provided for @navLabArsip.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get navLabArsip;

  /// No description provided for @navLabLainnya.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navLabLainnya;

  /// No description provided for @navLabProfil.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navLabProfil;

  /// No description provided for @navLabLencana.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get navLabLencana;

  /// No description provided for @navLabTabHint.
  ///
  /// In en, this message translates to:
  /// **'Tab {nomor} of {jumlah}'**
  String navLabTabHint(int nomor, int jumlah);

  /// No description provided for @bandingkanJudul.
  ///
  /// In en, this message translates to:
  /// **'Compare with original entries'**
  String get bandingkanJudul;

  /// No description provided for @bandingkanTombol.
  ///
  /// In en, this message translates to:
  /// **'Compare with technician\'s original'**
  String get bandingkanTombol;

  /// No description provided for @bandingkanTanpaAsli.
  ///
  /// In en, this message translates to:
  /// **'This worksheet has never been corrected — nothing has changed.'**
  String get bandingkanTanpaAsli;

  /// No description provided for @bandingkanRingkas.
  ///
  /// In en, this message translates to:
  /// **'{berubah} of {total} entries changed'**
  String bandingkanRingkas(int berubah, int total);

  /// No description provided for @bandingkanAsli.
  ///
  /// In en, this message translates to:
  /// **'Technician\'s original'**
  String get bandingkanAsli;

  /// No description provided for @bandingkanSekarang.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get bandingkanSekarang;

  /// No description provided for @bandingkanDiubahOleh.
  ///
  /// In en, this message translates to:
  /// **'Changed by {nama}'**
  String bandingkanDiubahOleh(String nama);

  /// No description provided for @bandingkanAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason: {alasan}'**
  String bandingkanAlasan(String alasan);

  /// No description provided for @bandingkanDibekukan.
  ///
  /// In en, this message translates to:
  /// **'Original entries frozen {waktu}'**
  String bandingkanDibekukan(String waktu);

  /// No description provided for @bandingkanGagal.
  ///
  /// In en, this message translates to:
  /// **'The comparison could not be loaded.'**
  String get bandingkanGagal;

  /// No description provided for @bandingkanTidakAdaBerubah.
  ///
  /// In en, this message translates to:
  /// **'No entries changed.'**
  String get bandingkanTidakAdaBerubah;

  /// No description provided for @bandingkanTidakBerubahJudul.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} entries unchanged'**
  String bandingkanTidakBerubahJudul(int jumlah);

  /// No description provided for @telusuriJudul.
  ///
  /// In en, this message translates to:
  /// **'Look up certificate no.'**
  String get telusuriJudul;

  /// No description provided for @telusuriCari.
  ///
  /// In en, this message translates to:
  /// **'Type a certificate no. (min. 2 characters)'**
  String get telusuriCari;

  /// No description provided for @telusuriPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters of the certificate number, including revisions such as -R1.'**
  String get telusuriPetunjuk;

  /// No description provided for @telusuriKosong.
  ///
  /// In en, this message translates to:
  /// **'No certificate matches that number.'**
  String get telusuriKosong;

  /// No description provided for @telusuriGagal.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Try again.'**
  String get telusuriGagal;

  /// No description provided for @telusuriStatusBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get telusuriStatusBerlaku;

  /// No description provided for @telusuriStatusDitarik.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get telusuriStatusDitarik;

  /// No description provided for @telusuriStatusDigantikan.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get telusuriStatusDigantikan;

  /// No description provided for @telusuriStatusDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get telusuriStatusDibatalkan;

  /// No description provided for @telusuriStatusBelumTerbit.
  ///
  /// In en, this message translates to:
  /// **'Not issued yet'**
  String get telusuriStatusBelumTerbit;

  /// No description provided for @telusuriTahap.
  ///
  /// In en, this message translates to:
  /// **'Order stage: {tahap}'**
  String telusuriTahap(String tahap);

  /// No description provided for @telusuriLihatPaket.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get telusuriLihatPaket;

  /// No description provided for @telusuriBukaPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get telusuriBukaPdf;

  /// No description provided for @tahapDiterima.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get tahapDiterima;

  /// No description provided for @tahapDikalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Being calibrated'**
  String get tahapDikalibrasi;

  /// No description provided for @tahapMenungguPemeriksaan.
  ///
  /// In en, this message translates to:
  /// **'Awaiting admin check'**
  String get tahapMenungguPemeriksaan;

  /// No description provided for @tahapMenungguPengesahan.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get tahapMenungguPengesahan;

  /// No description provided for @tahapSertifikatTerbit.
  ///
  /// In en, this message translates to:
  /// **'Certificate issued'**
  String get tahapSertifikatTerbit;

  /// No description provided for @tahapSiapDiambil.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get tahapSiapDiambil;

  /// No description provided for @tahapDiserahkan.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get tahapDiserahkan;

  /// No description provided for @arsipBerkasDiubah.
  ///
  /// In en, this message translates to:
  /// **'File name changed.'**
  String get arsipBerkasDiubah;

  /// No description provided for @jtUbahAksi.
  ///
  /// In en, this message translates to:
  /// **'Change due date'**
  String get jtUbahAksi;

  /// No description provided for @jtUbahJudul.
  ///
  /// In en, this message translates to:
  /// **'Change due date'**
  String get jtUbahJudul;

  /// No description provided for @jtUbahDampak.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get jtUbahDampak;

  /// No description provided for @jtUbahDampakSertifikat.
  ///
  /// In en, this message translates to:
  /// **'Instrument has an active certificate: the printed date changes, so a REVISION (-R1, -R2, ...) is created. The old certificate stays as history; the schedule follows once the revision PDF is issued.'**
  String get jtUbahDampakSertifikat;

  /// No description provided for @jtUbahDampakJadwal.
  ///
  /// In en, this message translates to:
  /// **'No active dated certificate: only the instrument schedule changes, immediately, and it is audit-logged.'**
  String get jtUbahDampakJadwal;

  /// No description provided for @jtUbahTanggal.
  ///
  /// In en, this message translates to:
  /// **'New due date'**
  String get jtUbahTanggal;

  /// No description provided for @jtUbahPilihTanggal.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get jtUbahPilihTanggal;

  /// No description provided for @jtUbahAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get jtUbahAlasan;

  /// No description provided for @jtUbahAlasanMin.
  ///
  /// In en, this message translates to:
  /// **'Reason needs at least 5 characters.'**
  String get jtUbahAlasanMin;

  /// No description provided for @jtUbahTanggalKosong.
  ///
  /// In en, this message translates to:
  /// **'Pick a date first.'**
  String get jtUbahTanggalKosong;

  /// No description provided for @jtUbahSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get jtUbahSimpan;

  /// No description provided for @jtUbahBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get jtUbahBatal;

  /// No description provided for @jtUbahBerhasilJadwal.
  ///
  /// In en, this message translates to:
  /// **'Due date schedule changed.'**
  String get jtUbahBerhasilJadwal;

  /// No description provided for @jtUbahBerhasilRevisi.
  ///
  /// In en, this message translates to:
  /// **'Revision {nomor} created: the printed certificate date changed.'**
  String jtUbahBerhasilRevisi(String nomor);

  /// No description provided for @sertRingNomor.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get sertRingNomor;

  /// No description provided for @sertRingPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get sertRingPelanggan;

  /// No description provided for @sertRingAlat.
  ///
  /// In en, this message translates to:
  /// **'Instrument'**
  String get sertRingAlat;

  /// No description provided for @sertRingBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get sertRingBerlaku;

  /// No description provided for @sertPdfGagal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the certificate PDF.'**
  String get sertPdfGagal;

  /// No description provided for @sertPdfLuring.
  ///
  /// In en, this message translates to:
  /// **'Showing the saved copy (offline).'**
  String get sertPdfLuring;

  /// No description provided for @kabarBaruJumlah.
  ///
  /// In en, this message translates to:
  /// **'{n} new updates'**
  String kabarBaruJumlah(int n);

  /// No description provided for @kabarBaruKetuk.
  ///
  /// In en, this message translates to:
  /// **'Tap to see them'**
  String get kabarBaruKetuk;

  /// No description provided for @izinNotifJudul.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications?'**
  String get izinNotifJudul;

  /// No description provided for @izinNotifIsi.
  ///
  /// In en, this message translates to:
  /// **'So you hear right away when a worksheet comes in, a session is approved or needs revision, or a certificate is issued. Android will ask for your permission next.'**
  String get izinNotifIsi;

  /// No description provided for @izinNotifLanjut.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get izinNotifLanjut;

  /// No description provided for @izinNotifNanti.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get izinNotifNanti;

  /// No description provided for @fotoReviewBelumDicek.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} yellow numbers not checked yet. Compare each with its photo crop, then tap the check.'**
  String fotoReviewBelumDicek(int jumlah);

  /// No description provided for @fotoReviewTandaiDicek.
  ///
  /// In en, this message translates to:
  /// **'Mark as checked'**
  String get fotoReviewTandaiDicek;

  /// No description provided for @fotoReviewSudahDicek.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get fotoReviewSudahDicek;

  /// No description provided for @fotoReviewIsiCepat.
  ///
  /// In en, this message translates to:
  /// **'Quick fill, one by one'**
  String get fotoReviewIsiCepat;

  /// No description provided for @fotoReviewKonfirmasiLanjut.
  ///
  /// In en, this message translates to:
  /// **'Confirm and next'**
  String get fotoReviewKonfirmasiLanjut;

  /// No description provided for @fotoReviewTutupKeypad.
  ///
  /// In en, this message translates to:
  /// **'Close keypad'**
  String get fotoReviewTutupKeypad;

  /// No description provided for @fotoReviewKeypadHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete one character'**
  String get fotoReviewKeypadHapus;

  /// No description provided for @fotoReviewKeypadMinus.
  ///
  /// In en, this message translates to:
  /// **'Minus sign'**
  String get fotoReviewKeypadMinus;

  /// No description provided for @fotoReviewUsulanMesin.
  ///
  /// In en, this message translates to:
  /// **'Machine suggestion: raw score, not a percentage'**
  String get fotoReviewUsulanMesin;

  /// No description provided for @fotoReviewSisaSel.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =0{All cells are done} =1{1 cell left} other{{jumlah} cells left}}'**
  String fotoReviewSisaSel(int jumlah);

  /// No description provided for @lkAsliMemproses.
  ///
  /// In en, this message translates to:
  /// **'Reading the photo on this phone... it is not sent anywhere.'**
  String get lkAsliMemproses;

  /// No description provided for @lkAsliBelumSiap.
  ///
  /// In en, this message translates to:
  /// **'This form cannot be scanned yet. Fill it in manually.'**
  String get lkAsliBelumSiap;

  /// No description provided for @lkAsliGeometriBelumLengkap.
  ///
  /// In en, this message translates to:
  /// **'The cell map for this form is incomplete. Fill it in manually.'**
  String get lkAsliGeometriBelumLengkap;

  /// No description provided for @pindaiAiGagal.
  ///
  /// In en, this message translates to:
  /// **'AI reading failed. Try again or fill in manually.'**
  String get pindaiAiGagal;

  /// No description provided for @lkAsliKodeTidakTerbaca.
  ///
  /// In en, this message translates to:
  /// **'The form code (SIDIK-FM-CAL-xxxx) at the bottom right was not readable. Photograph the whole sheet, upright and well lit.'**
  String get lkAsliKodeTidakTerbaca;

  /// No description provided for @lkAsliFormulirLain.
  ///
  /// In en, this message translates to:
  /// **'This is a different form ({kode}), not the one for this instrument. Use the right sheet or fill in manually.'**
  String lkAsliFormulirLain(String kode);

  /// No description provided for @lkAsliRevisiTidakTerbaca.
  ///
  /// In en, this message translates to:
  /// **'Form revision not readable — retake the photo'**
  String get lkAsliRevisiTidakTerbaca;

  /// No description provided for @lkAsliRevisiBeda.
  ///
  /// In en, this message translates to:
  /// **'The form revision in the photo ({terbaca}) differs from the one in the system. Use the latest revision or fill in manually.'**
  String lkAsliRevisiBeda(String terbaca);

  /// No description provided for @lkAsliJangkarKurang.
  ///
  /// In en, this message translates to:
  /// **'Too little printed text ({jumlah}) was read to straighten the photo. Retake it with the whole sheet in frame.'**
  String lkAsliJangkarKurang(int jumlah);

  /// No description provided for @lkAsliJangkarTidakMenyebar.
  ///
  /// In en, this message translates to:
  /// **'The readable parts of the form are bunched on one side. Keep the whole sheet in frame and retake.'**
  String get lkAsliJangkarTidakMenyebar;

  /// No description provided for @lkAsliTerisi.
  ///
  /// In en, this message translates to:
  /// **'{terisi} cells filled from the photo. Check them again before sending.'**
  String lkAsliTerisi(int terisi);

  /// No description provided for @lkAsliKondisiLingkungan.
  ///
  /// In en, this message translates to:
  /// **'Environmental conditions'**
  String get lkAsliKondisiLingkungan;

  /// No description provided for @lkAsliTerisiCentangManual.
  ///
  /// In en, this message translates to:
  /// **'{terisi} fields filled from the photo. Checkboxes (thermohygro, standards used) stay manual. Check again before sending.'**
  String lkAsliTerisiCentangManual(int terisi);

  /// No description provided for @lkAsliTakAdaSel.
  ///
  /// In en, this message translates to:
  /// **'No sheet data could be read.'**
  String get lkAsliTakAdaSel;

  /// No description provided for @lkAsliTabelTakCocok.
  ///
  /// In en, this message translates to:
  /// **'The photo table does not match this form — fill it in by hand or retake the photo.'**
  String get lkAsliTabelTakCocok;

  /// No description provided for @lkAsliNilaiTakDitempatkan.
  ///
  /// In en, this message translates to:
  /// **'{n} values from the photo could not be placed — check by hand.'**
  String lkAsliNilaiTakDitempatkan(int n);

  /// No description provided for @lkAsliGagalUmum.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be processed. Fill in manually or retake it.'**
  String get lkAsliGagalUmum;

  /// No description provided for @lkAsliFotoTerbalik.
  ///
  /// In en, this message translates to:
  /// **'The sheet appears upside down in the photo. Retake it with the sheet upright.'**
  String get lkAsliFotoTerbalik;

  /// No description provided for @lkAsliPembacaMati.
  ///
  /// In en, this message translates to:
  /// **'The text reader is not working: no cell could be read. Retake the photo or fill in manually.'**
  String get lkAsliPembacaMati;

  /// No description provided for @lkModulPembacaTeksDiunduh.
  ///
  /// In en, this message translates to:
  /// **'The text reader module is still being downloaded by Google Play Services and needs internet once. Connect to the internet and try again, or fill in manually.'**
  String get lkModulPembacaTeksDiunduh;

  /// No description provided for @lkModulPembacaQrDiunduh.
  ///
  /// In en, this message translates to:
  /// **'The QR reader module is still being downloaded by Google Play Services and needs internet once. Connect to the internet and try again, or fill in manually.'**
  String get lkModulPembacaQrDiunduh;

  /// No description provided for @lkGalatIzinKamera.
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. Tap the photo button again and choose Allow. If the permission dialog no longer appears, enable Camera in phone Settings → Apps → PT Sidik Calibration → Permissions.'**
  String get lkGalatIzinKamera;

  /// No description provided for @lkGalatKameraTidakAda.
  ///
  /// In en, this message translates to:
  /// **'No camera was found on this phone. Fill in the numbers manually.'**
  String get lkGalatKameraTidakAda;

  /// No description provided for @lkGalatKameraSibuk.
  ///
  /// In en, this message translates to:
  /// **'The camera is still open from a previous attempt. Wait a moment and try again.'**
  String get lkGalatKameraSibuk;

  /// No description provided for @lkGalatTanpaPlayServices.
  ///
  /// In en, this message translates to:
  /// **'The on-phone text reader needs Google Play Services enabled and up to date. Update Google Play Services from the Play Store, or fill in the numbers manually.'**
  String get lkGalatTanpaPlayServices;

  /// No description provided for @lkGalatServerBelumTersambung.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached yet — it may be starting up (up to 1–2 minutes) or the signal is weak. Wait a moment and try again.'**
  String get lkGalatServerBelumTersambung;

  /// No description provided for @lkFotoTabelGagalUmum.
  ///
  /// In en, this message translates to:
  /// **'The table photo could not be processed. Retake it or fill in manually.'**
  String get lkFotoTabelGagalUmum;

  /// No description provided for @lkServerSedangDinyalakan.
  ///
  /// In en, this message translates to:
  /// **'The server is starting up, please wait…'**
  String get lkServerSedangDinyalakan;

  /// No description provided for @lkFotoTertinggalJudul.
  ///
  /// In en, this message translates to:
  /// **'Previous photo found'**
  String get lkFotoTertinggalJudul;

  /// No description provided for @lkFotoTertinggalIsi.
  ///
  /// In en, this message translates to:
  /// **'The phone closed the app while the camera was open, but the photo was kept. Use it only if it is a photo of this sheet; if unsure, take a new photo.'**
  String get lkFotoTertinggalIsi;

  /// No description provided for @lkFotoTertinggalPakai.
  ///
  /// In en, this message translates to:
  /// **'Use this photo'**
  String get lkFotoTertinggalPakai;

  /// No description provided for @lkFotoTertinggalBaru.
  ///
  /// In en, this message translates to:
  /// **'New photo'**
  String get lkFotoTertinggalBaru;

  /// No description provided for @lkKameraMemuat.
  ///
  /// In en, this message translates to:
  /// **'Opening the camera…'**
  String get lkKameraMemuat;

  /// No description provided for @lkKameraTutup.
  ///
  /// In en, this message translates to:
  /// **'Close camera'**
  String get lkKameraTutup;

  /// No description provided for @lkKameraJepret.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get lkKameraJepret;

  /// No description provided for @lkKameraJepretGagal.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be taken. Tap the shutter button again.'**
  String get lkKameraJepretGagal;

  /// No description provided for @lkKameraSenterNyalakan.
  ///
  /// In en, this message translates to:
  /// **'Turn on torch'**
  String get lkKameraSenterNyalakan;

  /// No description provided for @lkKameraSenterMatikan.
  ///
  /// In en, this message translates to:
  /// **'Turn off torch'**
  String get lkKameraSenterMatikan;

  /// No description provided for @lkKameraSenterTidakAda.
  ///
  /// In en, this message translates to:
  /// **'This phone has no torch the app can turn on.'**
  String get lkKameraSenterTidakAda;

  /// No description provided for @lkKameraIzinJudul.
  ///
  /// In en, this message translates to:
  /// **'Camera permission needed'**
  String get lkKameraIzinJudul;

  /// No description provided for @lkKameraIzinLangkah.
  ///
  /// In en, this message translates to:
  /// **'The camera is used to photograph the worksheet; the photo is read on this phone and never uploaded. Tap Try again, then choose Allow. If the permission dialog no longer appears, enable Camera in the phone Settings → Apps → PT Sidik Calibration → Permissions.'**
  String get lkKameraIzinLangkah;

  /// No description provided for @lkKameraCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get lkKameraCobaLagi;

  /// No description provided for @lkKameraBantuanAlas.
  ///
  /// In en, this message translates to:
  /// **'Put the sheet on a dark or contrasting surface and keep the whole page inside the frame. Tap the sheet to focus.'**
  String get lkKameraBantuanAlas;

  /// No description provided for @lkKameraTipGelapNyalakanSenter.
  ///
  /// In en, this message translates to:
  /// **'Too dark. Turn on the torch (torch icon next to the shutter button).'**
  String get lkKameraTipGelapNyalakanSenter;

  /// No description provided for @lkKameraTipGelapTambahCahaya.
  ///
  /// In en, this message translates to:
  /// **'Still too dark. Find a brighter place.'**
  String get lkKameraTipGelapTambahCahaya;

  /// No description provided for @lkKameraTipBuram.
  ///
  /// In en, this message translates to:
  /// **'The image is blurry. Hold the phone still, then tap the sheet to focus.'**
  String get lkKameraTipBuram;

  /// No description provided for @lkKameraTipBuramGerak.
  ///
  /// In en, this message translates to:
  /// **'The image is smeared because the phone is moving. Hold it still before pressing the shutter.'**
  String get lkKameraTipBuramGerak;

  /// No description provided for @lkKameraTipBayangan.
  ///
  /// In en, this message translates to:
  /// **'There is a shadow on the sheet. Move the phone or your hand so the light is even.'**
  String get lkKameraTipBayangan;

  /// No description provided for @lkKameraTipAgakGelap.
  ///
  /// In en, this message translates to:
  /// **'A bit dark. A torch or extra light helps the reading.'**
  String get lkKameraTipAgakGelap;

  /// No description provided for @lkKameraBantuanAlasTabel.
  ///
  /// In en, this message translates to:
  /// **'Put the sheet on a dark or contrasting surface and keep the whole table you are photographing inside the frame. Tap the sheet to focus.'**
  String get lkKameraBantuanAlasTabel;

  /// No description provided for @lkKameraTipTerpotongTabel.
  ///
  /// In en, this message translates to:
  /// **'The whole table must be visible. Move the phone back until all four edges of the table are inside the frame.'**
  String get lkKameraTipTerpotongTabel;

  /// No description provided for @lkKameraPetunjukMati.
  ///
  /// In en, this message translates to:
  /// **'Automatic hints are not available on this phone. Make sure the sheet is bright, sharp, and fully inside the frame before shooting.'**
  String get lkKameraPetunjukMati;

  /// No description provided for @lkKameraTipSilau.
  ///
  /// In en, this message translates to:
  /// **'Too much glare. Move the phone or turn off the torch until the reflection is gone.'**
  String get lkKameraTipSilau;

  /// No description provided for @lkKameraTipTerpotong.
  ///
  /// In en, this message translates to:
  /// **'The whole page must be visible. Move the phone back until all four edges of the paper are inside the frame.'**
  String get lkKameraTipTerpotong;

  /// No description provided for @lkFotoUlang.
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get lkFotoUlang;

  /// No description provided for @lkFotoUlangJudul.
  ///
  /// In en, this message translates to:
  /// **'This photo cannot be used'**
  String get lkFotoUlangJudul;

  /// No description provided for @lkFotoUlangTutup.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get lkFotoUlangTutup;

  /// No description provided for @lkAsliHalamanTerpotong.
  ///
  /// In en, this message translates to:
  /// **'The page is cut off or not fully in the photo. Photograph the WHOLE page: all four paper corners and the form code at the bottom right must be inside the frame, with the sheet on a dark surface so its edges stand out.'**
  String get lkAsliHalamanTerpotong;

  /// No description provided for @aturanAsliBukanAngka.
  ///
  /// In en, this message translates to:
  /// **'Not a plain decimal number; type it yourself'**
  String get aturanAsliBukanAngka;

  /// No description provided for @aturanAsliDesimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal places do not match the balance resolution'**
  String get aturanAsliDesimal;

  /// No description provided for @aturanAsliStandarNominal.
  ///
  /// In en, this message translates to:
  /// **'Standard is far from the piece nominal'**
  String get aturanAsliStandarNominal;

  /// No description provided for @aturanAsliMpeBelumAda.
  ///
  /// In en, this message translates to:
  /// **'class MPE not available yet, rough 1% limit used'**
  String get aturanAsliMpeBelumAda;

  /// No description provided for @aturanAsliDuaUut.
  ///
  /// In en, this message translates to:
  /// **'The two UUT readings in this column differ too much'**
  String get aturanAsliDuaUut;

  /// No description provided for @aturanAsliBlokTidakLengkap.
  ///
  /// In en, this message translates to:
  /// **'Column incomplete: this cell is empty while others in the same column are filled'**
  String get aturanAsliBlokTidakLengkap;

  /// No description provided for @lkAsliPilihAlatDulu.
  ///
  /// In en, this message translates to:
  /// **'Pick the instrument first, then tap the \"Photo worksheet\" camera button above the sheet.'**
  String get lkAsliPilihAlatDulu;

  /// No description provided for @pembaruanWindowsSiap.
  ///
  /// In en, this message translates to:
  /// **'Version {versi} is ready — restart to install'**
  String pembaruanWindowsSiap(String versi);

  /// No description provided for @pembaruanWindowsKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Save your work first. The app closes and reopens on the new version.'**
  String get pembaruanWindowsKeterangan;

  /// No description provided for @pembaruanWindowsMulaiUlang.
  ///
  /// In en, this message translates to:
  /// **'Restart now'**
  String get pembaruanWindowsMulaiUlang;

  /// No description provided for @pembaruanWindowsNanti.
  ///
  /// In en, this message translates to:
  /// **'Later — installs the next time the app opens'**
  String get pembaruanWindowsNanti;

  /// No description provided for @pembaruanWindowsGagal.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed yet. Close and reopen the app to try again.'**
  String get pembaruanWindowsGagal;

  /// No description provided for @alurAcuanJudul.
  ///
  /// In en, this message translates to:
  /// **'Data reference versions'**
  String get alurAcuanJudul;

  /// No description provided for @alurAcuanKelolaSub.
  ///
  /// In en, this message translates to:
  /// **'Submit, simulate and activate reference data versions'**
  String get alurAcuanKelolaSub;

  /// No description provided for @alurAcuanBuka.
  ///
  /// In en, this message translates to:
  /// **'Version workflow'**
  String get alurAcuanBuka;

  /// No description provided for @alurAcuanKosong.
  ///
  /// In en, this message translates to:
  /// **'No data versions yet.'**
  String get alurAcuanKosong;

  /// No description provided for @alurAcuanBacaSajaJudul.
  ///
  /// In en, this message translates to:
  /// **'Read-only in Sidik Studio'**
  String get alurAcuanBacaSajaJudul;

  /// No description provided for @alurAcuanBacaSajaKet.
  ///
  /// In en, this message translates to:
  /// **'Submit, simulate, reject and activate are done from the lab app by an admin or super admin. Activation must be done by a second person — not whoever imported the master, edited or submitted the draft.'**
  String get alurAcuanBacaSajaKet;

  /// No description provided for @alurAcuanSimulasiJudul.
  ///
  /// In en, this message translates to:
  /// **'Simulation'**
  String get alurAcuanSimulasiJudul;

  /// No description provided for @alurAcuanSimBelumAda.
  ///
  /// In en, this message translates to:
  /// **'Not run yet'**
  String get alurAcuanSimBelumAda;

  /// No description provided for @alurAcuanSimTerbaru.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get alurAcuanSimTerbaru;

  /// No description provided for @alurAcuanSimKedaluwarsa.
  ///
  /// In en, this message translates to:
  /// **'Outdated — run it again'**
  String get alurAcuanSimKedaluwarsa;

  /// No description provided for @alurAcuanSimGagal.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get alurAcuanSimGagal;

  /// No description provided for @alurAcuanRingkasan.
  ///
  /// In en, this message translates to:
  /// **'{total} sessions · {berubah} changed · {cetak} printed changes · {terbit} already issued · {vonis} verdict changes · {gagal} failed'**
  String alurAcuanRingkasan(
    int total,
    int berubah,
    int cetak,
    int terbit,
    int vonis,
    int gagal,
  );

  /// No description provided for @alurAcuanBersama.
  ///
  /// In en, this message translates to:
  /// **'{n} shared values across master variants changed'**
  String alurAcuanBersama(int n);

  /// No description provided for @alurAcuanWajibDiakui.
  ///
  /// In en, this message translates to:
  /// **'Must be acknowledged on activation'**
  String get alurAcuanWajibDiakui;

  /// No description provided for @alurAcuanButirTerbit.
  ///
  /// In en, this message translates to:
  /// **'Printed numbers of ISSUED certificates change'**
  String get alurAcuanButirTerbit;

  /// No description provided for @alurAcuanButirBersama.
  ///
  /// In en, this message translates to:
  /// **'Shared data across master variants changes'**
  String get alurAcuanButirBersama;

  /// No description provided for @alurAcuanButirSesiGagal.
  ///
  /// In en, this message translates to:
  /// **'Some sessions failed to simulate'**
  String get alurAcuanButirSesiGagal;

  /// No description provided for @alurAcuanLihatLaporan.
  ///
  /// In en, this message translates to:
  /// **'View simulation report'**
  String get alurAcuanLihatLaporan;

  /// No description provided for @alurAcuanLog.
  ///
  /// In en, this message translates to:
  /// **'Log ({n})'**
  String alurAcuanLog(int n);

  /// No description provided for @alurAcuanAksiDibuat.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get alurAcuanAksiDibuat;

  /// No description provided for @alurAcuanAksiAjukan.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get alurAcuanAksiAjukan;

  /// No description provided for @alurAcuanAksiSimulasi.
  ///
  /// In en, this message translates to:
  /// **'Simulated'**
  String get alurAcuanAksiSimulasi;

  /// No description provided for @alurAcuanAksiSahkan.
  ///
  /// In en, this message translates to:
  /// **'Activated'**
  String get alurAcuanAksiSahkan;

  /// No description provided for @alurAcuanAksiTolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get alurAcuanAksiTolak;

  /// No description provided for @alurAcuanAksiBuang.
  ///
  /// In en, this message translates to:
  /// **'Discarded'**
  String get alurAcuanAksiBuang;

  /// No description provided for @alurAcuanAksiPensiun.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get alurAcuanAksiPensiun;

  /// No description provided for @alurAcuanOleh.
  ///
  /// In en, this message translates to:
  /// **'user #{id}'**
  String alurAcuanOleh(int id);

  /// No description provided for @alurAcuanAjukan.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get alurAcuanAjukan;

  /// No description provided for @alurAcuanJalankanSimulasi.
  ///
  /// In en, this message translates to:
  /// **'Run simulation'**
  String get alurAcuanJalankanSimulasi;

  /// No description provided for @alurAcuanTolak.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get alurAcuanTolak;

  /// No description provided for @alurAcuanAktifkan.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get alurAcuanAktifkan;

  /// No description provided for @alurAcuanAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get alurAcuanAlasan;

  /// No description provided for @alurAcuanAlasanMin.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get alurAcuanAlasanMin;

  /// No description provided for @alurAcuanRujukan.
  ///
  /// In en, this message translates to:
  /// **'References (optional)'**
  String get alurAcuanRujukan;

  /// No description provided for @alurAcuanTambahRujukan.
  ///
  /// In en, this message translates to:
  /// **'Add reference'**
  String get alurAcuanTambahRujukan;

  /// No description provided for @alurAcuanHapusRujukan.
  ///
  /// In en, this message translates to:
  /// **'Remove reference'**
  String get alurAcuanHapusRujukan;

  /// No description provided for @alurAcuanRujukanJenis.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get alurAcuanRujukanJenis;

  /// No description provided for @alurAcuanRujukanNilai.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get alurAcuanRujukanNilai;

  /// No description provided for @alurAcuanRujukanNilaiWajib.
  ///
  /// In en, this message translates to:
  /// **'Fill in the value or remove the row.'**
  String get alurAcuanRujukanNilaiWajib;

  /// No description provided for @alurAcuanJenisSertifikatStandar.
  ///
  /// In en, this message translates to:
  /// **'Standard certificate'**
  String get alurAcuanJenisSertifikatStandar;

  /// No description provided for @alurAcuanJenisIk.
  ///
  /// In en, this message translates to:
  /// **'Work instruction'**
  String get alurAcuanJenisIk;

  /// No description provided for @alurAcuanJenisLampiran.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get alurAcuanJenisLampiran;

  /// No description provided for @alurAcuanJenisSelMaster.
  ///
  /// In en, this message translates to:
  /// **'Master cell'**
  String get alurAcuanJenisSelMaster;

  /// No description provided for @alurAcuanJenisLain.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get alurAcuanJenisLain;

  /// No description provided for @alurAcuanKirim.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get alurAcuanKirim;

  /// No description provided for @alurAcuanBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get alurAcuanBatal;

  /// No description provided for @alurAcuanSimulasiKonfirmasi.
  ///
  /// In en, this message translates to:
  /// **'Recalculate every stored session of this profile with this version? Nothing is written to lab data.'**
  String get alurAcuanSimulasiKonfirmasi;

  /// No description provided for @alurAcuanTolakKet.
  ///
  /// In en, this message translates to:
  /// **'A draft is discarded; a submitted version is rejected. Recorded in the log.'**
  String get alurAcuanTolakKet;

  /// No description provided for @alurAcuanBerlakuMulai.
  ///
  /// In en, this message translates to:
  /// **'Effective from'**
  String get alurAcuanBerlakuMulai;

  /// No description provided for @alurAcuanUbahTanggal.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get alurAcuanUbahTanggal;

  /// No description provided for @alurAcuanSandi.
  ///
  /// In en, this message translates to:
  /// **'Your password (confirmation)'**
  String get alurAcuanSandi;

  /// No description provided for @alurAcuanSandiWajib.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get alurAcuanSandiWajib;

  /// No description provided for @alurAcuanCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get alurAcuanCatatan;

  /// No description provided for @alurAcuanPengakuanJudul.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgements (reason per item, min. 10 characters)'**
  String get alurAcuanPengakuanJudul;

  /// No description provided for @alurAcuanAktifkanKet.
  ///
  /// In en, this message translates to:
  /// **'The previous active version retires the day before this date. Sessions already stamped keep their version.'**
  String get alurAcuanAktifkanKet;

  /// No description provided for @alurAcuanSimulasiHarusTerbaru.
  ///
  /// In en, this message translates to:
  /// **'The last simulation is not up to date. Run the simulation again before activating.'**
  String get alurAcuanSimulasiHarusTerbaru;

  /// No description provided for @alurAcuanSuksesAjukan.
  ///
  /// In en, this message translates to:
  /// **'v{nomor} submitted.'**
  String alurAcuanSuksesAjukan(int nomor);

  /// No description provided for @alurAcuanSuksesSimulasi.
  ///
  /// In en, this message translates to:
  /// **'Simulation finished.'**
  String get alurAcuanSuksesSimulasi;

  /// No description provided for @alurAcuanSuksesTolak.
  ///
  /// In en, this message translates to:
  /// **'v{nomor} rejected.'**
  String alurAcuanSuksesTolak(int nomor);

  /// No description provided for @alurAcuanSuksesAktifkan.
  ///
  /// In en, this message translates to:
  /// **'v{nomor} activated.'**
  String alurAcuanSuksesAktifkan(int nomor);

  /// No description provided for @alurAcuanGalatStatus.
  ///
  /// In en, this message translates to:
  /// **'This version\'s status has changed. Reload and try again.'**
  String get alurAcuanGalatStatus;

  /// No description provided for @alurAcuanGalatJenis.
  ///
  /// In en, this message translates to:
  /// **'This workflow only supports data versions (layer 1).'**
  String get alurAcuanGalatJenis;

  /// No description provided for @alurAcuanGalatHanyaSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only a super admin can reject a submitted version.'**
  String get alurAcuanGalatHanyaSuperAdmin;

  /// No description provided for @alurAcuanGalatPengesahIkut.
  ///
  /// In en, this message translates to:
  /// **'You took part in this version (imported the master, edited or submitted it). Activation must be done by someone else.'**
  String get alurAcuanGalatPengesahIkut;

  /// No description provided for @alurAcuanGalatBerlakuLampau.
  ///
  /// In en, this message translates to:
  /// **'The effective date cannot be before today.'**
  String get alurAcuanGalatBerlakuLampau;

  /// No description provided for @alurAcuanGalatSimulasiBelumAda.
  ///
  /// In en, this message translates to:
  /// **'Run the simulation first; a version may not become active before its impact is reviewed.'**
  String get alurAcuanGalatSimulasiBelumAda;

  /// No description provided for @alurAcuanGalatSimulasiKedaluwarsa.
  ///
  /// In en, this message translates to:
  /// **'The version, or this profile\'s sessions/issued certificates, changed after the last simulation. Run the simulation again.'**
  String get alurAcuanGalatSimulasiKedaluwarsa;

  /// No description provided for @alurAcuanGalatSimulasiGagal.
  ///
  /// In en, this message translates to:
  /// **'The last simulation failed. Run it again.'**
  String get alurAcuanGalatSimulasiGagal;

  /// No description provided for @alurAcuanGalatPengakuan.
  ///
  /// In en, this message translates to:
  /// **'An acknowledgement (min. 10 characters) is required for: {butir}'**
  String alurAcuanGalatPengakuan(String butir);

  /// No description provided for @alurAcuanGalatRentang.
  ///
  /// In en, this message translates to:
  /// **'Another active version starts on or after this date. Pick a later date.'**
  String get alurAcuanGalatRentang;

  /// No description provided for @alurAcuanGalatSandi.
  ///
  /// In en, this message translates to:
  /// **'The confirmation password is wrong.'**
  String get alurAcuanGalatSandi;

  /// No description provided for @alurAcuanGalatBukanAplikasi.
  ///
  /// In en, this message translates to:
  /// **'This app cannot change data reference versions. Use the lab app.'**
  String get alurAcuanGalatBukanAplikasi;

  /// No description provided for @alurAcuanGalatTidakBerwenang.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do this.'**
  String get alurAcuanGalatTidakBerwenang;

  /// No description provided for @alurAcuanGalatTidakDitemukan.
  ///
  /// In en, this message translates to:
  /// **'Version not found or not available to you.'**
  String get alurAcuanGalatTidakDitemukan;

  /// No description provided for @alurAcuanGalatTerlaluSering.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get alurAcuanGalatTerlaluSering;

  /// No description provided for @alurAcuanGalatIsian.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the input. Check it and try again.'**
  String get alurAcuanGalatIsian;

  /// No description provided for @alurAcuanGalatKoneksi.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the connection and try again.'**
  String get alurAcuanGalatKoneksi;

  /// No description provided for @alurAcuanGalatUmum.
  ///
  /// In en, this message translates to:
  /// **'The action failed. Try again.'**
  String get alurAcuanGalatUmum;

  /// No description provided for @simAcuanJudul.
  ///
  /// In en, this message translates to:
  /// **'Simulation report v{nomor}'**
  String simAcuanJudul(int nomor);

  /// No description provided for @simAcuanBelumAda.
  ///
  /// In en, this message translates to:
  /// **'This version has not been simulated yet.'**
  String get simAcuanBelumAda;

  /// No description provided for @simAcuanHanyaBerubah.
  ///
  /// In en, this message translates to:
  /// **'Changed only'**
  String get simAcuanHanyaBerubah;

  /// No description provided for @simAcuanTidakAdaBerubah.
  ///
  /// In en, this message translates to:
  /// **'No session changes.'**
  String get simAcuanTidakAdaBerubah;

  /// No description provided for @simAcuanBerubah.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get simAcuanBerubah;

  /// No description provided for @simAcuanCetakBerubah.
  ///
  /// In en, this message translates to:
  /// **'Printed numbers change'**
  String get simAcuanCetakBerubah;

  /// No description provided for @simAcuanVonisBerubah.
  ///
  /// In en, this message translates to:
  /// **'Verdict changes'**
  String get simAcuanVonisBerubah;

  /// No description provided for @simAcuanGagal.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get simAcuanGagal;

  /// No description provided for @simAcuanTidakBerubah.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get simAcuanTidakBerubah;

  /// No description provided for @simAcuanSertifikatTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issued certificate: {nomor}'**
  String simAcuanSertifikatTerbit(String nomor);

  /// No description provided for @simAcuanTabelCetak.
  ///
  /// In en, this message translates to:
  /// **'Printed on the certificate'**
  String get simAcuanTabelCetak;

  /// No description provided for @simAcuanTabelSelisih.
  ///
  /// In en, this message translates to:
  /// **'Calculated values'**
  String get simAcuanTabelSelisih;

  /// No description provided for @simAcuanKolomTitik.
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get simAcuanKolomTitik;

  /// No description provided for @simAcuanKolomKolom.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get simAcuanKolomKolom;

  /// No description provided for @simAcuanKolomLama.
  ///
  /// In en, this message translates to:
  /// **'Old'**
  String get simAcuanKolomLama;

  /// No description provided for @simAcuanKolomBaru.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get simAcuanKolomBaru;

  /// No description provided for @simAcuanKolomSelisih.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get simAcuanKolomSelisih;

  /// No description provided for @simAcuanTitikTidakTerhitung.
  ///
  /// In en, this message translates to:
  /// **'Point {titik} is calculated on one side only'**
  String simAcuanTitikTidakTerhitung(String titik);

  /// No description provided for @simAcuanPembanding.
  ///
  /// In en, this message translates to:
  /// **'Compared with {versi}'**
  String simAcuanPembanding(String versi);

  /// No description provided for @simAcuanBersamaJudul.
  ///
  /// In en, this message translates to:
  /// **'Shared data across variants'**
  String get simAcuanBersamaJudul;

  /// No description provided for @simAcuanMasterLain.
  ///
  /// In en, this message translates to:
  /// **'Other variant master: {nama}'**
  String simAcuanMasterLain(String nama);

  /// No description provided for @simAcuanSesiJudul.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get simAcuanSesiJudul;

  /// No description provided for @titikSesiJudul.
  ///
  /// In en, this message translates to:
  /// **'Measurement points'**
  String get titikSesiJudul;

  /// No description provided for @titikSesiJudulSatuan.
  ///
  /// In en, this message translates to:
  /// **'Measurement points ({satuan})'**
  String titikSesiJudulSatuan(String satuan);

  /// No description provided for @titikSesiKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Saved on the server — every device sees the same points. Points are never deleted: deactivate with a reason; their readings stay stored.'**
  String get titikSesiKeterangan;

  /// No description provided for @titikSesiAktifRingkas.
  ///
  /// In en, this message translates to:
  /// **'{aktif} active (max. {maks})'**
  String titikSesiAktifRingkas(int aktif, int maks);

  /// No description provided for @titikSesiPengulangan.
  ///
  /// In en, this message translates to:
  /// **'Repetitions: {n}× (allowed {min}–{maks}; change it from the box-count menu above)'**
  String titikSesiPengulangan(int n, int min, int maks);

  /// No description provided for @titikSesiPengulanganDipatok.
  ///
  /// In en, this message translates to:
  /// **'Repetitions fixed by the sheet: {n}×'**
  String titikSesiPengulanganDipatok(int n);

  /// No description provided for @titikSesiKosong.
  ///
  /// In en, this message translates to:
  /// **'No points yet. Tap Add to start.'**
  String get titikSesiKosong;

  /// No description provided for @titikSesiTambah.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get titikSesiTambah;

  /// No description provided for @titikSesiTambahJudul.
  ///
  /// In en, this message translates to:
  /// **'Add point'**
  String get titikSesiTambahJudul;

  /// No description provided for @titikSesiNominal.
  ///
  /// In en, this message translates to:
  /// **'Nominal'**
  String get titikSesiNominal;

  /// No description provided for @titikSesiNominalSatuan.
  ///
  /// In en, this message translates to:
  /// **'Nominal ({satuan})'**
  String titikSesiNominalSatuan(String satuan);

  /// No description provided for @titikSesiAsalProfil.
  ///
  /// In en, this message translates to:
  /// **'Sheet default'**
  String get titikSesiAsalProfil;

  /// No description provided for @titikSesiAsalTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get titikSesiAsalTeknisi;

  /// No description provided for @titikSesiAsalPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Customer request'**
  String get titikSesiAsalPelanggan;

  /// No description provided for @titikSesiAlasanPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Basis of the request (e.g. PO number, min. 5 letters)'**
  String get titikSesiAlasanPelanggan;

  /// No description provided for @titikSesiAlasanOpsional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get titikSesiAlasanOpsional;

  /// No description provided for @titikSesiDenganSebelum.
  ///
  /// In en, this message translates to:
  /// **'Also read before adjustment (as-found)'**
  String get titikSesiDenganSebelum;

  /// No description provided for @titikSesiFaseSebelumRingkas.
  ///
  /// In en, this message translates to:
  /// **'with as-found'**
  String get titikSesiFaseSebelumRingkas;

  /// No description provided for @titikSesiTerkunciPertama.
  ///
  /// In en, this message translates to:
  /// **'first point, must stay active'**
  String get titikSesiTerkunciPertama;

  /// No description provided for @titikSesiNonaktifLabel.
  ///
  /// In en, this message translates to:
  /// **'inactive — {alasan}'**
  String titikSesiNonaktifLabel(String alasan);

  /// No description provided for @titikSesiAksi.
  ///
  /// In en, this message translates to:
  /// **'Point actions'**
  String get titikSesiAksi;

  /// No description provided for @titikSesiUbah.
  ///
  /// In en, this message translates to:
  /// **'Change nominal'**
  String get titikSesiUbah;

  /// No description provided for @titikSesiUbahJudul.
  ///
  /// In en, this message translates to:
  /// **'Change nominal {nominal}'**
  String titikSesiUbahJudul(String nominal);

  /// No description provided for @titikSesiNonaktifkan.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get titikSesiNonaktifkan;

  /// No description provided for @titikSesiNonaktifkanJudul.
  ///
  /// In en, this message translates to:
  /// **'Deactivate point {nominal}'**
  String titikSesiNonaktifkanJudul(String nominal);

  /// No description provided for @titikSesiNonaktifkanPesan.
  ///
  /// In en, this message translates to:
  /// **'Its readings are NOT deleted — they stay stored and visible in the audit trail, but are not calculated or printed on the certificate.'**
  String get titikSesiNonaktifkanPesan;

  /// No description provided for @titikSesiAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason (min. 5 letters)'**
  String get titikSesiAlasan;

  /// No description provided for @titikSesiAktifkan.
  ///
  /// In en, this message translates to:
  /// **'Activate again'**
  String get titikSesiAktifkan;

  /// No description provided for @titikSesiDiLuarCmc.
  ///
  /// In en, this message translates to:
  /// **'Outside the accredited CMC scope — the certificate is blocked until this point is justified or deactivated.'**
  String get titikSesiDiLuarCmc;

  /// No description provided for @titikSesiDiLuarCmcBerjustifikasi.
  ///
  /// In en, this message translates to:
  /// **'Outside the CMC scope, justified — the admin will see a warning.'**
  String get titikSesiDiLuarCmcBerjustifikasi;

  /// No description provided for @titikSesiJustifikasi.
  ///
  /// In en, this message translates to:
  /// **'CMC justification'**
  String get titikSesiJustifikasi;

  /// No description provided for @titikSesiJustifikasiJudul.
  ///
  /// In en, this message translates to:
  /// **'CMC justification for {nominal}'**
  String titikSesiJustifikasiJudul(String nominal);

  /// No description provided for @titikSesiJustifikasiTerisi.
  ///
  /// In en, this message translates to:
  /// **'justification: {teks}'**
  String titikSesiJustifikasiTerisi(String teks);

  /// No description provided for @titikSesiBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get titikSesiBatal;

  /// No description provided for @titikSesiSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get titikSesiSimpan;

  /// No description provided for @titikSesiTakDidukung.
  ///
  /// In en, this message translates to:
  /// **'Session measurement points are not available for this sheet yet: {alasan}'**
  String titikSesiTakDidukung(String alasan);

  /// No description provided for @titikSesiKonflik.
  ///
  /// In en, this message translates to:
  /// **'The measurement points of this session were changed on another device. The latest points are loaded and your readings are still on screen. Check the points, redo your change, then save again.'**
  String get titikSesiKonflik;

  /// No description provided for @titikSesiDiperbaruiPerangkatLain.
  ///
  /// In en, this message translates to:
  /// **'Measurement points were updated from another device.'**
  String get titikSesiDiperbaruiPerangkatLain;

  /// No description provided for @titikSesiDitolak.
  ///
  /// In en, this message translates to:
  /// **'Measurement points rejected: {pesan}'**
  String titikSesiDitolak(String pesan);

  /// No description provided for @titikSesiPengulanganKurang.
  ///
  /// In en, this message translates to:
  /// **'Repetitions cannot go below {n}: readings up to repetition {n} are already stored and are never deleted.'**
  String titikSesiPengulanganKurang(int n);

  /// No description provided for @titikSesiGalatTabel.
  ///
  /// In en, this message translates to:
  /// **'This point table is not on the sheet.'**
  String get titikSesiGalatTabel;

  /// No description provided for @titikSesiGalatTidakBolehTambah.
  ///
  /// In en, this message translates to:
  /// **'This sheet does not accept points outside its printed nominals.'**
  String get titikSesiGalatTidakBolehTambah;

  /// No description provided for @titikSesiGalatKembar.
  ///
  /// In en, this message translates to:
  /// **'That nominal is already used by another point (active or inactive).'**
  String get titikSesiGalatKembar;

  /// No description provided for @titikSesiGalatAktifPenuh.
  ///
  /// In en, this message translates to:
  /// **'The maximum number of active points is reached. Deactivate another point first.'**
  String get titikSesiGalatAktifPenuh;

  /// No description provided for @titikSesiGalatAktifMinimum.
  ///
  /// In en, this message translates to:
  /// **'This sheet already has the minimum number of active points.'**
  String get titikSesiGalatAktifMinimum;

  /// No description provided for @titikSesiGalatTotalPenuh.
  ///
  /// In en, this message translates to:
  /// **'At most 60 points per session, including inactive ones.'**
  String get titikSesiGalatTotalPenuh;

  /// No description provided for @titikSesiGalatAlasanPendek.
  ///
  /// In en, this message translates to:
  /// **'A reason is required, at least 5 letters.'**
  String get titikSesiGalatAlasanPendek;

  /// No description provided for @titikSesiGalatAlasanPelanggan.
  ///
  /// In en, this message translates to:
  /// **'A customer-requested point must state its basis (min. 5 letters), e.g. a PO number.'**
  String get titikSesiGalatAlasanPelanggan;

  /// No description provided for @titikSesiGalatTidakBolehNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Points on this sheet cannot be deactivated.'**
  String get titikSesiGalatTidakBolehNonaktif;

  /// No description provided for @titikSesiGalatPertama.
  ///
  /// In en, this message translates to:
  /// **'The first point cannot be deactivated — session values are read from the first point.'**
  String get titikSesiGalatPertama;

  /// No description provided for @titikSesiGalatPunyaPembacaan.
  ///
  /// In en, this message translates to:
  /// **'This point already has readings, so its nominal cannot change. Deactivate it, then add a new point.'**
  String get titikSesiGalatPunyaPembacaan;

  /// No description provided for @titikSesiGalatDipatok.
  ///
  /// In en, this message translates to:
  /// **'This nominal is fixed by the printed sheet.'**
  String get titikSesiGalatDipatok;

  /// No description provided for @titikSesiGalatFase.
  ///
  /// In en, this message translates to:
  /// **'The before-adjustment phase is not available on this sheet.'**
  String get titikSesiGalatFase;

  /// No description provided for @titikSesiGalatTidakAda.
  ///
  /// In en, this message translates to:
  /// **'Point not found.'**
  String get titikSesiGalatTidakAda;

  /// No description provided for @titikSesiGalatBarisPenuh.
  ///
  /// In en, this message translates to:
  /// **'All set-point rows are already filled.'**
  String get titikSesiGalatBarisPenuh;

  /// No description provided for @titikSesiGalatAngka.
  ///
  /// In en, this message translates to:
  /// **'The nominal is not a number yet.'**
  String get titikSesiGalatAngka;

  /// No description provided for @titikSesiBentrokJudul.
  ///
  /// In en, this message translates to:
  /// **'Point {nominal} was deactivated on another device'**
  String titikSesiBentrokJudul(String nominal);

  /// No description provided for @titikSesiBentrokPesan.
  ///
  /// In en, this message translates to:
  /// **'Reason: {alasan}. This point has numbers on this phone that are not saved yet, and an inactive point cannot take new readings. Choose what to do with them.'**
  String titikSesiBentrokPesan(String alasan);

  /// No description provided for @titikSesiBentrokAktifkan.
  ///
  /// In en, this message translates to:
  /// **'Reactivate this point'**
  String get titikSesiBentrokAktifkan;

  /// No description provided for @titikSesiBentrokBuang.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved numbers on this point'**
  String get titikSesiBentrokBuang;

  /// No description provided for @undangAnggota.
  ///
  /// In en, this message translates to:
  /// **'Invite member'**
  String get undangAnggota;

  /// No description provided for @undangJudul.
  ///
  /// In en, this message translates to:
  /// **'Invite a member to {perusahaan}'**
  String undangJudul(String perusahaan);

  /// No description provided for @undangEmail.
  ///
  /// In en, this message translates to:
  /// **'Member\'s email'**
  String get undangEmail;

  /// No description provided for @undangEmailKosong.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address.'**
  String get undangEmailKosong;

  /// No description provided for @undangEmailTidakValid.
  ///
  /// In en, this message translates to:
  /// **'That email address is not valid.'**
  String get undangEmailTidakValid;

  /// No description provided for @undangPeran.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get undangPeran;

  /// No description provided for @undangPeranPic.
  ///
  /// In en, this message translates to:
  /// **'Main PIC'**
  String get undangPeranPic;

  /// No description provided for @undangPeranStaf.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get undangPeranStaf;

  /// No description provided for @undangKirim.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get undangKirim;

  /// No description provided for @undangBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get undangBatal;

  /// No description provided for @undangGagalUmum.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be sent. Try again.'**
  String get undangGagalUmum;

  /// No description provided for @undangKodeJudul.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get undangKodeJudul;

  /// No description provided for @undangKodeUntuk.
  ///
  /// In en, this message translates to:
  /// **'For {email}'**
  String undangKodeUntuk(String email);

  /// No description provided for @undangSalin.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get undangSalin;

  /// No description provided for @undangDisalin.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get undangDisalin;

  /// No description provided for @undangBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid until {tanggal}'**
  String undangBerlaku(String tanggal);

  /// No description provided for @undangPeringatan.
  ///
  /// In en, this message translates to:
  /// **'Copy now — the code cannot be viewed again. Valid for 7 days. A new invitation to the same email cancels the old code.'**
  String get undangPeringatan;

  /// No description provided for @undangPetunjukPelanggan.
  ///
  /// In en, this message translates to:
  /// **'In the SIDIK Pelanggan app: Sign in → Use invitation code'**
  String get undangPetunjukPelanggan;

  /// No description provided for @undangTanpaKode.
  ///
  /// In en, this message translates to:
  /// **'Invitation created, but the code is not available on this server version — use the panel.'**
  String get undangTanpaKode;

  /// No description provided for @undangTutup.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get undangTutup;

  /// No description provided for @rskJudul.
  ///
  /// In en, this message translates to:
  /// **'Summary before sending'**
  String get rskJudul;

  /// No description provided for @rskTahanPesan.
  ///
  /// In en, this message translates to:
  /// **'Can\'t send yet: {jumlah, plural, =1{1 required item} other{{jumlah} required items}} to fix first. Tap an item to jump to it.'**
  String rskTahanPesan(int jumlah);

  /// No description provided for @rskPeringatanPesan.
  ///
  /// In en, this message translates to:
  /// **'Please look at these before sending. You can still send as it is.'**
  String get rskPeringatanPesan;

  /// No description provided for @rskBagianWajib.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get rskBagianWajib;

  /// No description provided for @rskBagianPeringatan.
  ///
  /// In en, this message translates to:
  /// **'Worth checking'**
  String get rskBagianPeringatan;

  /// No description provided for @rskIdentitasKosong.
  ///
  /// In en, this message translates to:
  /// **'{label} is empty. It is printed on the certificate.'**
  String rskIdentitasKosong(String label);

  /// No description provided for @rskOcrPerluDicek.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 camera reading is not checked yet. Check each one against the instrument; final send is held until all are checked.} other{{jumlah} camera readings are not checked yet. Check each one against the instrument; final send is held until all are checked.}}'**
  String rskOcrPerluDicek(int jumlah);

  /// No description provided for @rskTitikTerisi.
  ///
  /// In en, this message translates to:
  /// **'Points filled: {terisi} of {total}'**
  String rskTitikTerisi(int terisi, int total);

  /// No description provided for @rskKembali.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get rskKembali;

  /// No description provided for @rskKirim.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get rskKirim;

  /// No description provided for @rskTetapKirim.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get rskTetapKirim;

  /// No description provided for @rskLompatKet.
  ///
  /// In en, this message translates to:
  /// **'Tap to go to this field'**
  String get rskLompatKet;

  /// No description provided for @rskTidakBisaLompat.
  ///
  /// In en, this message translates to:
  /// **'That field could not be found on screen. Scroll to it by hand.'**
  String get rskTidakBisaLompat;

  /// No description provided for @kelolaGrupPengawasan.
  ///
  /// In en, this message translates to:
  /// **'Oversight'**
  String get kelolaGrupPengawasan;

  /// No description provided for @buatTekJudul.
  ///
  /// In en, this message translates to:
  /// **'Create technician account'**
  String get buatTekJudul;

  /// No description provided for @buatTekSub.
  ///
  /// In en, this message translates to:
  /// **'A new login for a technician, active right away'**
  String get buatTekSub;

  /// No description provided for @buatTekHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only admins can create technician accounts.'**
  String get buatTekHanyaAdmin;

  /// No description provided for @buatTekIntro.
  ///
  /// In en, this message translates to:
  /// **'The account is active right away with the Technician role. They log in with their employee ID or email. Hand the initial password to them in person.'**
  String get buatTekIntro;

  /// No description provided for @buatTekNama.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get buatTekNama;

  /// No description provided for @buatTekEmployeeId.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get buatTekEmployeeId;

  /// No description provided for @buatTekEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get buatTekEmail;

  /// No description provided for @buatTekDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department (optional)'**
  String get buatTekDepartment;

  /// No description provided for @buatTekPassword.
  ///
  /// In en, this message translates to:
  /// **'Initial password'**
  String get buatTekPassword;

  /// No description provided for @buatTekPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters. It is not shown again once the account is created.'**
  String get buatTekPasswordHelper;

  /// No description provided for @buatTekPasswordUlang.
  ///
  /// In en, this message translates to:
  /// **'Repeat initial password'**
  String get buatTekPasswordUlang;

  /// No description provided for @buatTekSimpan.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get buatTekSimpan;

  /// No description provided for @buatTekNamaKosong.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get buatTekNamaKosong;

  /// No description provided for @buatTekEmployeeIdKosong.
  ///
  /// In en, this message translates to:
  /// **'Employee ID is required.'**
  String get buatTekEmployeeIdKosong;

  /// No description provided for @buatTekEmployeeIdAt.
  ///
  /// In en, this message translates to:
  /// **'The employee ID cannot contain @. At login, an @ is read as an email.'**
  String get buatTekEmployeeIdAt;

  /// No description provided for @buatTekEmailKosong.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get buatTekEmailKosong;

  /// No description provided for @buatTekEmailSalah.
  ///
  /// In en, this message translates to:
  /// **'That email format does not look right.'**
  String get buatTekEmailSalah;

  /// No description provided for @buatTekPasswordPendek.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get buatTekPasswordPendek;

  /// No description provided for @buatTekPasswordBeda.
  ///
  /// In en, this message translates to:
  /// **'The two passwords do not match.'**
  String get buatTekPasswordBeda;

  /// No description provided for @buatTekGagal.
  ///
  /// In en, this message translates to:
  /// **'The account was not created. Try again.'**
  String get buatTekGagal;

  /// No description provided for @buatTekBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Technician account {nama} created (employee ID {employeeId}). Hand the initial password to them in person; it is not shown again.'**
  String buatTekBerhasil(String nama, String employeeId);

  /// No description provided for @auditJudul.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get auditJudul;

  /// No description provided for @auditSub.
  ///
  /// In en, this message translates to:
  /// **'Who changed what, when, and from what to what'**
  String get auditSub;

  /// No description provided for @auditHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only admins can view the change history.'**
  String get auditHanyaAdmin;

  /// No description provided for @auditBacaSaja.
  ///
  /// In en, this message translates to:
  /// **'Read only. History cannot be edited from here.'**
  String get auditBacaSaja;

  /// No description provided for @auditFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get auditFilter;

  /// No description provided for @auditFilterJudul.
  ///
  /// In en, this message translates to:
  /// **'Filter history'**
  String get auditFilterJudul;

  /// No description provided for @auditFilterAksi.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get auditFilterAksi;

  /// No description provided for @auditSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get auditSemua;

  /// No description provided for @auditAksiDibikin.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get auditAksiDibikin;

  /// No description provided for @auditAksiDiubah.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get auditAksiDiubah;

  /// No description provided for @auditAksiDihapus.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get auditAksiDihapus;

  /// No description provided for @auditAksiDipulihkan.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get auditAksiDipulihkan;

  /// No description provided for @auditFilterTipe.
  ///
  /// In en, this message translates to:
  /// **'Data type (table name)'**
  String get auditFilterTipe;

  /// No description provided for @auditFilterTipeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. standards'**
  String get auditFilterTipeHint;

  /// No description provided for @auditFilterId.
  ///
  /// In en, this message translates to:
  /// **'Data ID'**
  String get auditFilterId;

  /// No description provided for @auditFilterDari.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get auditFilterDari;

  /// No description provided for @auditFilterSampai.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get auditFilterSampai;

  /// No description provided for @auditPilihTanggal.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get auditPilihTanggal;

  /// No description provided for @auditTerapkan.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get auditTerapkan;

  /// No description provided for @auditReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get auditReset;

  /// No description provided for @auditKosong.
  ///
  /// In en, this message translates to:
  /// **'No history for these filters.'**
  String get auditKosong;

  /// No description provided for @auditGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Could not load the history.'**
  String get auditGagalMuat;

  /// No description provided for @auditCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get auditCobaLagi;

  /// No description provided for @auditMuatLagi.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get auditMuatLagi;

  /// No description provided for @auditMuatGagal.
  ///
  /// In en, this message translates to:
  /// **'The next page failed to load. Try again.'**
  String get auditMuatGagal;

  /// No description provided for @auditOleh.
  ///
  /// In en, this message translates to:
  /// **'by {nama}'**
  String auditOleh(String nama);

  /// No description provided for @auditOlehSistem.
  ///
  /// In en, this message translates to:
  /// **'by the system (automatic)'**
  String get auditOlehSistem;

  /// No description provided for @auditEntitas.
  ///
  /// In en, this message translates to:
  /// **'{tipe} #{id}'**
  String auditEntitas(String tipe, String id);

  /// No description provided for @auditTanpaRincian.
  ///
  /// In en, this message translates to:
  /// **'No column details for this action.'**
  String get auditTanpaRincian;

  /// No description provided for @auditNilaiKosong.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get auditNilaiKosong;

  /// No description provided for @auditNilaiDisembunyikan.
  ///
  /// In en, this message translates to:
  /// **'(hidden)'**
  String get auditNilaiDisembunyikan;

  /// No description provided for @auditSebelum.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get auditSebelum;

  /// No description provided for @auditSesudah.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get auditSesudah;

  /// No description provided for @auditCatatan.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get auditCatatan;

  /// No description provided for @auditTutup.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get auditTutup;

  /// No description provided for @logoOrgJudul.
  ///
  /// In en, this message translates to:
  /// **'Certificate letterhead logo'**
  String get logoOrgJudul;

  /// No description provided for @logoOrgSub.
  ///
  /// In en, this message translates to:
  /// **'The lab logo printed on the certificate letterhead (PNG or JPG)'**
  String get logoOrgSub;

  /// No description provided for @logoOrgHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only admins can manage the logo.'**
  String get logoOrgHanyaAdmin;

  /// No description provided for @logoOrgInfo.
  ///
  /// In en, this message translates to:
  /// **'This logo is printed on the certificate letterhead. PNG or JPG, 2 MB at most. WEBP and GIF cannot be printed in the PDF.'**
  String get logoOrgInfo;

  /// No description provided for @logoOrgBelum.
  ///
  /// In en, this message translates to:
  /// **'No custom logo yet. The certificate letterhead uses the default logo.'**
  String get logoOrgBelum;

  /// No description provided for @logoOrgUnggah.
  ///
  /// In en, this message translates to:
  /// **'Upload logo'**
  String get logoOrgUnggah;

  /// No description provided for @logoOrgGanti.
  ///
  /// In en, this message translates to:
  /// **'Replace logo'**
  String get logoOrgGanti;

  /// No description provided for @logoOrgHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete logo'**
  String get logoOrgHapus;

  /// No description provided for @logoOrgTerunggah.
  ///
  /// In en, this message translates to:
  /// **'Logo uploaded.'**
  String get logoOrgTerunggah;

  /// No description provided for @logoOrgTerhapus.
  ///
  /// In en, this message translates to:
  /// **'Logo deleted. The letterhead uses the default logo.'**
  String get logoOrgTerhapus;

  /// No description provided for @logoOrgHapusJudul.
  ///
  /// In en, this message translates to:
  /// **'Delete the logo?'**
  String get logoOrgHapusJudul;

  /// No description provided for @logoOrgHapusIsi.
  ///
  /// In en, this message translates to:
  /// **'The next certificate letterheads will use the default logo. You can upload a logo again at any time.'**
  String get logoOrgHapusIsi;

  /// No description provided for @logoOrgTerlaluBesar.
  ///
  /// In en, this message translates to:
  /// **'That file is over 2 MB. Pick a smaller logo.'**
  String get logoOrgTerlaluBesar;

  /// No description provided for @logoOrgGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'Could not load the logo.'**
  String get logoOrgGagalMuat;

  /// No description provided for @logoOrgRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get logoOrgRetry;

  /// No description provided for @logoOrgGagal.
  ///
  /// In en, this message translates to:
  /// **'The logo action failed. Try again.'**
  String get logoOrgGagal;

  /// No description provided for @logoOrgPratinjauGagal.
  ///
  /// In en, this message translates to:
  /// **'The logo image could not be shown.'**
  String get logoOrgPratinjauGagal;

  /// No description provided for @jlJudul.
  ///
  /// In en, this message translates to:
  /// **'Sheet type'**
  String get jlJudul;

  /// No description provided for @jlKodeTerbaca.
  ///
  /// In en, this message translates to:
  /// **'Form code read: {kode}'**
  String jlKodeTerbaca(String kode);

  /// No description provided for @jlKodeTidakTerbaca.
  ///
  /// In en, this message translates to:
  /// **'The form code was not readable. Choose the sheet type yourself.'**
  String get jlKodeTidakTerbaca;

  /// No description provided for @jlKodeTakDikenal.
  ///
  /// In en, this message translates to:
  /// **'This form code ({kode}) is not in the sheet list. Choose the sheet type yourself.'**
  String jlKodeTakDikenal(String kode);

  /// No description provided for @jlBeberapaKode.
  ///
  /// In en, this message translates to:
  /// **'Several form codes were read ({kode}). Choose the sheet type yourself.'**
  String jlBeberapaKode(String kode);

  /// No description provided for @jlBeberapaJenis.
  ///
  /// In en, this message translates to:
  /// **'This code is used by several sheet types. Pick the one that matches your instrument.'**
  String get jlBeberapaJenis;

  /// No description provided for @jlSatuJenis.
  ///
  /// In en, this message translates to:
  /// **'Suggested sheet type. Change it if it is not right.'**
  String get jlSatuJenis;

  /// No description provided for @jlDariJudul.
  ///
  /// In en, this message translates to:
  /// **'Suggested from the printed title only (the code was not read). Check it.'**
  String get jlDariJudul;

  /// No description provided for @jlPilihManual.
  ///
  /// In en, this message translates to:
  /// **'Choose sheet type manually'**
  String get jlPilihManual;

  /// No description provided for @jlPakai.
  ///
  /// In en, this message translates to:
  /// **'Use this sheet type'**
  String get jlPakai;

  /// No description provided for @jlCatatan.
  ///
  /// In en, this message translates to:
  /// **'This is only a hint. You decide the sheet type; nothing is filled in until you confirm.'**
  String get jlCatatan;

  /// No description provided for @jlDaftarManual.
  ///
  /// In en, this message translates to:
  /// **'All sheet types'**
  String get jlDaftarManual;

  /// No description provided for @pindaiLembarTombol.
  ///
  /// In en, this message translates to:
  /// **'Scan worksheet'**
  String get pindaiLembarTombol;

  /// No description provided for @pindaiLembarKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Photograph the sheet: its type is recognized and its content is filled in as suggestions for you to check'**
  String get pindaiLembarKeterangan;

  /// No description provided for @pindaiLembarMembaca.
  ///
  /// In en, this message translates to:
  /// **'Recognizing the sheet type...'**
  String get pindaiLembarMembaca;

  /// No description provided for @pindaiFotoBuram.
  ///
  /// In en, this message translates to:
  /// **'Photo is blurry — retake?'**
  String get pindaiFotoBuram;

  /// No description provided for @pindaiFotoGelap.
  ///
  /// In en, this message translates to:
  /// **'Photo is too dark — retake?'**
  String get pindaiFotoGelap;

  /// No description provided for @pindaiFotoSilau.
  ///
  /// In en, this message translates to:
  /// **'Photo has glare — retake?'**
  String get pindaiFotoSilau;

  /// No description provided for @pindaiFotoUlangi.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get pindaiFotoUlangi;

  /// No description provided for @pindaiFotoTetapKirim.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get pindaiFotoTetapKirim;

  /// No description provided for @pindaiLembarButuhKoneksi.
  ///
  /// In en, this message translates to:
  /// **'The sheet type list needs a connection. Try again or start manually.'**
  String get pindaiLembarButuhKoneksi;

  /// No description provided for @gwJudul.
  ///
  /// In en, this message translates to:
  /// **'Archive timeline'**
  String get gwJudul;

  /// No description provided for @gwCariHint.
  ///
  /// In en, this message translates to:
  /// **'Search serial no., certificate no., or order no.'**
  String get gwCariHint;

  /// No description provided for @gwCariHapus.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get gwCariHapus;

  /// No description provided for @gwCariMinHuruf.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search.'**
  String get gwCariMinHuruf;

  /// No description provided for @gwSemuaPt.
  ///
  /// In en, this message translates to:
  /// **'All customers'**
  String get gwSemuaPt;

  /// No description provided for @gwFilterTanggal.
  ///
  /// In en, this message translates to:
  /// **'Calibration date'**
  String get gwFilterTanggal;

  /// No description provided for @gwHapusFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear all filters'**
  String get gwHapusFilter;

  /// No description provided for @gwPilihPt.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer (PT)'**
  String get gwPilihPt;

  /// No description provided for @gwCariPtHint.
  ///
  /// In en, this message translates to:
  /// **'Search customer name'**
  String get gwCariPtHint;

  /// No description provided for @gwPtKosong.
  ///
  /// In en, this message translates to:
  /// **'No customer found.'**
  String get gwPtKosong;

  /// No description provided for @gwPtGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load the customer list.'**
  String get gwPtGagal;

  /// No description provided for @gwPilihRentang.
  ///
  /// In en, this message translates to:
  /// **'Choose the calibration date range'**
  String get gwPilihRentang;

  /// No description provided for @gwAkar.
  ///
  /// In en, this message translates to:
  /// **'All years'**
  String get gwAkar;

  /// No description provided for @gwJumlahDokumen.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 document} other{{jumlah} documents}}'**
  String gwJumlahDokumen(int jumlah);

  /// No description provided for @gwTotalDokumen.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 document in total} other{{jumlah} documents in total}}'**
  String gwTotalDokumen(int jumlah);

  /// No description provided for @gwKosong.
  ///
  /// In en, this message translates to:
  /// **'No documents here yet.'**
  String get gwKosong;

  /// No description provided for @gwHasilKosong.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{kata}\".'**
  String gwHasilKosong(String kata);

  /// No description provided for @gwHasilKosongFilter.
  ///
  /// In en, this message translates to:
  /// **'No sessions match these filters.'**
  String get gwHasilKosongFilter;

  /// No description provided for @gwHasilKosongSaran.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try another serial, certificate, or order number.'**
  String get gwHasilKosongSaran;

  /// No description provided for @gwHasilTotal.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 session matches} other{{jumlah} sessions match}}'**
  String gwHasilTotal(int jumlah);

  /// No description provided for @gwGabungSeri.
  ///
  /// In en, this message translates to:
  /// **'One row per instrument. Other sessions of the same instrument are folded away; the latest issued certificate is shown.'**
  String get gwGabungSeri;

  /// No description provided for @gwSesiLain.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 other session of this instrument} other{{jumlah} other sessions of this instrument}}'**
  String gwSesiLain(int jumlah);

  /// No description provided for @gwTutupRiwayatLain.
  ///
  /// In en, this message translates to:
  /// **'Hide other sessions'**
  String get gwTutupRiwayatLain;

  /// No description provided for @gwMuatLagi.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get gwMuatLagi;

  /// No description provided for @gwMuatLagiGagal.
  ///
  /// In en, this message translates to:
  /// **'Could not load the next page. Tap to try again.'**
  String get gwMuatLagiGagal;

  /// No description provided for @gwTanpaPt.
  ///
  /// In en, this message translates to:
  /// **'No customer'**
  String get gwTanpaPt;

  /// No description provided for @gwGalat403.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to view this archive.'**
  String get gwGalat403;

  /// No description provided for @gwGalat429.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment, then try again.'**
  String get gwGalat429;

  /// No description provided for @gwServerLama.
  ///
  /// In en, this message translates to:
  /// **'The server does not support the unified archive search yet. Contact an admin.'**
  String get gwServerLama;

  /// No description provided for @gwNoSeri.
  ///
  /// In en, this message translates to:
  /// **'Serial no. {nomor}'**
  String gwNoSeri(String nomor);

  /// No description provided for @gwOrder.
  ///
  /// In en, this message translates to:
  /// **'Order {nomor}'**
  String gwOrder(String nomor);

  /// No description provided for @gwTglKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibrated {tanggal}'**
  String gwTglKalibrasi(String tanggal);

  /// No description provided for @gwTglTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issued {tanggal}'**
  String gwTglTerbit(String tanggal);

  /// No description provided for @gwOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. The archive can only be opened online — check your network, then try again.'**
  String get gwOffline;

  /// No description provided for @gwMemuat.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get gwMemuat;

  /// No description provided for @cekTandaPerlu.
  ///
  /// In en, this message translates to:
  /// **'Needs checking'**
  String get cekTandaPerlu;

  /// No description provided for @cekTandaSudah.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get cekTandaSudah;

  /// No description provided for @cekSudahSaya.
  ///
  /// In en, this message translates to:
  /// **'I\'ve checked it'**
  String get cekSudahSaya;

  /// No description provided for @cekSudahSayaLanjut.
  ///
  /// In en, this message translates to:
  /// **'I\'ve checked it, next'**
  String get cekSudahSayaLanjut;

  /// No description provided for @cekLompat.
  ///
  /// In en, this message translates to:
  /// **'Go to the entry'**
  String get cekLompat;

  /// No description provided for @cekLewati.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get cekLewati;

  /// No description provided for @cekPanelTahan.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 camera reading still needs checking} other{{jumlah} camera readings still need checking}}'**
  String cekPanelTahan(int jumlah);

  /// No description provided for @cekPanelAlasan.
  ///
  /// In en, this message translates to:
  /// **'Final send is held until everything is checked. Doubtful cells are checked one by one; clearly read ones need one tap on All correct in their table. Saving a draft still works.'**
  String get cekPanelAlasan;

  /// No description provided for @cekPanelSel.
  ///
  /// In en, this message translates to:
  /// **'{judul}: {nilai}'**
  String cekPanelSel(String judul, String nilai);

  /// No description provided for @cekPanelSelNomor.
  ///
  /// In en, this message translates to:
  /// **'{judul}, repeat {nomor}: {nilai}'**
  String cekPanelSelNomor(String judul, int nomor, String nilai);

  /// No description provided for @cekPanelSelesai.
  ///
  /// In en, this message translates to:
  /// **'All camera readings are checked ({jumlah}).'**
  String cekPanelSelesai(int jumlah);

  /// No description provided for @cekKirimDitahan.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{Final send is held: 1 camera reading is not checked yet.} other{Final send is held: {jumlah} camera readings are not checked yet.}}'**
  String cekKirimDitahan(int jumlah);

  /// No description provided for @cekBukaPemeriksa.
  ///
  /// In en, this message translates to:
  /// **'Check next'**
  String get cekBukaPemeriksa;

  /// No description provided for @cekSheetJudul.
  ///
  /// In en, this message translates to:
  /// **'Check camera readings'**
  String get cekSheetJudul;

  /// No description provided for @cekTutup.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get cekTutup;

  /// No description provided for @cekGridSetPoint.
  ///
  /// In en, this message translates to:
  /// **'Set point {nomor}'**
  String cekGridSetPoint(int nomor);

  /// No description provided for @cekGridSetPointTitik.
  ///
  /// In en, this message translates to:
  /// **'Set point {titik}'**
  String cekGridSetPointTitik(String titik);

  /// No description provided for @cekGridTermokopel.
  ///
  /// In en, this message translates to:
  /// **'Thermocouple {nomor}'**
  String cekGridTermokopel(int nomor);

  /// No description provided for @cekGridNomorTermokopel.
  ///
  /// In en, this message translates to:
  /// **'thermocouple {nomor} number'**
  String cekGridNomorTermokopel(int nomor);

  /// No description provided for @cekGridIndikator.
  ///
  /// In en, this message translates to:
  /// **'Indicator'**
  String get cekGridIndikator;

  /// No description provided for @cekGridSuhuRuang.
  ///
  /// In en, this message translates to:
  /// **'Room temperature'**
  String get cekGridSuhuRuang;

  /// No description provided for @detailVerifikasiLewatLembar.
  ///
  /// In en, this message translates to:
  /// **'This is a draft. Open the worksheet, check each camera reading one by one, then send. The confirm-all button is hidden here on purpose.'**
  String get detailVerifikasiLewatLembar;

  /// No description provided for @biruAwanKembali.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get biruAwanKembali;

  /// No description provided for @biruAwanSedangDiproses.
  ///
  /// In en, this message translates to:
  /// **'in progress'**
  String get biruAwanSedangDiproses;

  /// No description provided for @biruAwanLabelWajib.
  ///
  /// In en, this message translates to:
  /// **'{label} (required)'**
  String biruAwanLabelWajib(String label);

  /// No description provided for @biruAwanIsianGalat.
  ///
  /// In en, this message translates to:
  /// **'Error: {pesan}'**
  String biruAwanIsianGalat(String pesan);

  /// No description provided for @biruAwanChipJumlah.
  ///
  /// In en, this message translates to:
  /// **'{label}, {jumlah}'**
  String biruAwanChipJumlah(String label, int jumlah);

  /// No description provided for @biruAwanTanpaKeputusan.
  ///
  /// In en, this message translates to:
  /// **'No PASS/FAIL'**
  String get biruAwanTanpaKeputusan;

  /// No description provided for @biruAwanLangkahKe.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String biruAwanLangkahKe(int n, int total);

  /// No description provided for @biruAwanLangkahSelesai.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get biruAwanLangkahSelesai;

  /// No description provided for @biruAwanLangkahSekarang.
  ///
  /// In en, this message translates to:
  /// **'current step'**
  String get biruAwanLangkahSekarang;

  /// No description provided for @biruAwanLangkahBelum.
  ///
  /// In en, this message translates to:
  /// **'not yet'**
  String get biruAwanLangkahBelum;

  /// No description provided for @biruAwanCari.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get biruAwanCari;

  /// No description provided for @shellTutupMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get shellTutupMenu;

  /// No description provided for @masukJudul.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your lab account'**
  String get masukJudul;

  /// No description provided for @masukAkreditasi.
  ///
  /// In en, this message translates to:
  /// **'KAN accreditation {nomor}, ISO/IEC 17025'**
  String masukAkreditasi(String nomor);

  /// No description provided for @masukTampilkanSandi.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get masukTampilkanSandi;

  /// No description provided for @masukSembunyikanSandi.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get masukSembunyikanSandi;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'KAN-accredited calibration'**
  String get splashTagline;

  /// No description provided for @tekBerandaMerek.
  ///
  /// In en, this message translates to:
  /// **'SIDIK Lab'**
  String get tekBerandaMerek;

  /// No description provided for @tekBerandaKeteranganMerek.
  ///
  /// In en, this message translates to:
  /// **'KAN-accredited calibration'**
  String get tekBerandaKeteranganMerek;

  /// No description provided for @tekBerandaNotifikasiBelumDibaca.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {n, plural, =1{1 unread} other{{n} unread}}'**
  String tekBerandaNotifikasiBelumDibaca(int n);

  /// No description provided for @tekBerandaDrafBelumDikirim.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 draft not sent yet.} other{{n} drafts not sent yet.}}'**
  String tekBerandaDrafBelumDikirim(int n);

  /// No description provided for @tekBerandaBersih.
  ///
  /// In en, this message translates to:
  /// **'All worksheets have been sent.'**
  String get tekBerandaBersih;

  /// No description provided for @tekBerandaJudulNetral.
  ///
  /// In en, this message translates to:
  /// **'Your worksheets'**
  String get tekBerandaJudulNetral;

  /// No description provided for @tekHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'New calibration'**
  String get tekHeroLabel;

  /// No description provided for @tekHeroJudul.
  ///
  /// In en, this message translates to:
  /// **'Start with the instrument that arrived today'**
  String get tekHeroJudul;

  /// No description provided for @tekTanpaKoneksi.
  ///
  /// In en, this message translates to:
  /// **'No connection. This list could not be loaded.'**
  String get tekTanpaKoneksi;

  /// No description provided for @tekMemuatDaftar.
  ///
  /// In en, this message translates to:
  /// **'Loading list'**
  String get tekMemuatDaftar;

  /// No description provided for @tekBerandaKirimanMenunggu.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 recent submission awaiting approval.} other{{n} recent submissions awaiting approval.}}'**
  String tekBerandaKirimanMenunggu(int n);

  /// No description provided for @biruAwanTutup.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get biruAwanTutup;

  /// No description provided for @biruAwanBuka.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get biruAwanBuka;

  /// No description provided for @biruAwanJenisSukses.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get biruAwanJenisSukses;

  /// No description provided for @biruAwanJenisInfo.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get biruAwanJenisInfo;

  /// No description provided for @biruAwanJenisPeringatan.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get biruAwanJenisPeringatan;

  /// No description provided for @biruAwanJenisGalat.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get biruAwanJenisGalat;

  /// No description provided for @biruAwanMemuat.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get biruAwanMemuat;

  /// No description provided for @jlBertentangan.
  ///
  /// In en, this message translates to:
  /// **'The printed code and the printed title point to different sheet types. Pick one yourself.'**
  String get jlBertentangan;

  /// No description provided for @jlSamarCocok.
  ///
  /// In en, this message translates to:
  /// **'The print is a little blurry, but it matches one sheet type. Check it before using it.'**
  String get jlSamarCocok;

  /// No description provided for @jlSamarUsulan.
  ///
  /// In en, this message translates to:
  /// **'The print is blurry. These are the closest suggestions, none is selected for you. Pick the one that matches your instrument.'**
  String get jlSamarUsulan;

  /// No description provided for @saHubJudul.
  ///
  /// In en, this message translates to:
  /// **'Super Admin management'**
  String get saHubJudul;

  /// No description provided for @saHubKelolaSub.
  ///
  /// In en, this message translates to:
  /// **'Your own account password'**
  String get saHubKelolaSub;

  /// No description provided for @saHubPenggunaJudul.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get saHubPenggunaJudul;

  /// No description provided for @saHubPenggunaSub.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, reset password, deactivate accounts'**
  String get saHubPenggunaSub;

  /// No description provided for @saHubPelangganJudul.
  ///
  /// In en, this message translates to:
  /// **'Customers & members'**
  String get saHubPelangganJudul;

  /// No description provided for @saHubPelangganSub.
  ///
  /// In en, this message translates to:
  /// **'Members, invitations, and the contact person of each customer'**
  String get saHubPelangganSub;

  /// No description provided for @saHubGantiSub.
  ///
  /// In en, this message translates to:
  /// **'Change the password of your own account'**
  String get saHubGantiSub;

  /// No description provided for @saHubKosong.
  ///
  /// In en, this message translates to:
  /// **'This account has no screen it can open here yet.'**
  String get saHubKosong;

  /// No description provided for @saTanpaIzin.
  ///
  /// In en, this message translates to:
  /// **'This screen is only for accounts the server has granted permission.'**
  String get saTanpaIzin;

  /// No description provided for @saBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get saBatal;

  /// No description provided for @saCobaLagi.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get saCobaLagi;

  /// No description provided for @saMuatLagi.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get saMuatLagi;

  /// No description provided for @saAksiUntuk.
  ///
  /// In en, this message translates to:
  /// **'Actions for {nama}'**
  String saAksiUntuk(String nama);

  /// No description provided for @saGalatUmum.
  ///
  /// In en, this message translates to:
  /// **'The action did not go through. Try again.'**
  String get saGalatUmum;

  /// No description provided for @saGalatTidakAda.
  ///
  /// In en, this message translates to:
  /// **'That record was not found; it may have changed. The list is reloading.'**
  String get saGalatTidakAda;

  /// No description provided for @saGantiJudul.
  ///
  /// In en, this message translates to:
  /// **'Change my password'**
  String get saGantiJudul;

  /// No description provided for @saGantiIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password, then the new one twice. Other devices using this account are signed out; this device stays signed in.'**
  String get saGantiIntro;

  /// No description provided for @saGantiLama.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get saGantiLama;

  /// No description provided for @saGantiBaru.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get saGantiBaru;

  /// No description provided for @saGantiUlang.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get saGantiUlang;

  /// No description provided for @saGantiHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters. The server judges the strength.'**
  String get saGantiHelper;

  /// No description provided for @saGantiLamaKosong.
  ///
  /// In en, this message translates to:
  /// **'The current password is required.'**
  String get saGantiLamaKosong;

  /// No description provided for @saGantiBaruKosong.
  ///
  /// In en, this message translates to:
  /// **'The new password is required.'**
  String get saGantiBaruKosong;

  /// No description provided for @saGantiBeda.
  ///
  /// In en, this message translates to:
  /// **'The new password and its repeat do not match.'**
  String get saGantiBeda;

  /// No description provided for @saGantiSimpan.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get saGantiSimpan;

  /// No description provided for @saGantiBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get saGantiBerhasil;

  /// No description provided for @saGantiSesiLain.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} other devices were signed out.'**
  String saGantiSesiLain(int jumlah);

  /// No description provided for @saGantiGagal.
  ///
  /// In en, this message translates to:
  /// **'The password could not be changed. Try again.'**
  String get saGantiGagal;

  /// No description provided for @saPenggunaJudul.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get saPenggunaJudul;

  /// No description provided for @saPenggunaCari.
  ///
  /// In en, this message translates to:
  /// **'Search name, email, or employee ID'**
  String get saPenggunaCari;

  /// No description provided for @saPeranSemua.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get saPeranSemua;

  /// No description provided for @saPeranAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get saPeranAdmin;

  /// No description provided for @saPeranAdminMasterData.
  ///
  /// In en, this message translates to:
  /// **'Admin (Master Data)'**
  String get saPeranAdminMasterData;

  /// No description provided for @saPeranTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get saPeranTeknisi;

  /// No description provided for @saPeranViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get saPeranViewer;

  /// No description provided for @saPenggunaKosong.
  ///
  /// In en, this message translates to:
  /// **'No users match these filters.'**
  String get saPenggunaKosong;

  /// No description provided for @saPenggunaGagal.
  ///
  /// In en, this message translates to:
  /// **'The user list could not be loaded.'**
  String get saPenggunaGagal;

  /// No description provided for @saTambahPengguna.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get saTambahPengguna;

  /// No description provided for @saAksiUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get saAksiUbah;

  /// No description provided for @saAksiSetelSandi.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get saAksiSetelSandi;

  /// No description provided for @saAksiNonaktifkan.
  ///
  /// In en, this message translates to:
  /// **'Deactivate account'**
  String get saAksiNonaktifkan;

  /// No description provided for @saAksiAktifkan.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get saAksiAktifkan;

  /// No description provided for @saAksiSetujui.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get saAksiSetujui;

  /// No description provided for @saAksiTolak.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get saAksiTolak;

  /// No description provided for @saNonaktifJudul.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {nama}?'**
  String saNonaktifJudul(String nama);

  /// No description provided for @saNonaktifIsi.
  ///
  /// In en, this message translates to:
  /// **'This account can no longer sign in and all its devices are signed out on their next request. Calibration history and certificates in its name stay as they are. The account can be reactivated.'**
  String get saNonaktifIsi;

  /// No description provided for @saNonaktifAksi.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get saNonaktifAksi;

  /// No description provided for @saNonaktifBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Account deactivated.'**
  String get saNonaktifBerhasil;

  /// No description provided for @saAktifJudul.
  ///
  /// In en, this message translates to:
  /// **'Reactivate {nama}?'**
  String saAktifJudul(String nama);

  /// No description provided for @saAktifIsi.
  ///
  /// In en, this message translates to:
  /// **'They can sign in again with their old password. The role does not change. If a new password is needed, reset it afterwards.'**
  String get saAktifIsi;

  /// No description provided for @saAktifAksi.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get saAktifAksi;

  /// No description provided for @saAktifBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Account reactivated.'**
  String get saAktifBerhasil;

  /// No description provided for @saAlasanWajib.
  ///
  /// In en, this message translates to:
  /// **'Reason (required, 3 to 500 characters)'**
  String get saAlasanWajib;

  /// No description provided for @saAlasanOpsional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get saAlasanOpsional;

  /// No description provided for @saAlasanCatatan.
  ///
  /// In en, this message translates to:
  /// **'This reason is recorded in the change history under your name.'**
  String get saAlasanCatatan;

  /// No description provided for @saAlasanPendek.
  ///
  /// In en, this message translates to:
  /// **'The reason needs at least 3 characters.'**
  String get saAlasanPendek;

  /// No description provided for @saAlasanPanjang.
  ///
  /// In en, this message translates to:
  /// **'The reason can be at most 500 characters.'**
  String get saAlasanPanjang;

  /// No description provided for @saSetelJudul.
  ///
  /// In en, this message translates to:
  /// **'Reset password for {nama}'**
  String saSetelJudul(String nama);

  /// No description provided for @saSetelIsi.
  ///
  /// In en, this message translates to:
  /// **'All devices of this person are signed out. Hand the new password to them in person.'**
  String get saSetelIsi;

  /// No description provided for @saSetelLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get saSetelLabel;

  /// No description provided for @saSetelHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters. Not shown again.'**
  String get saSetelHelper;

  /// No description provided for @saSetelPendek.
  ///
  /// In en, this message translates to:
  /// **'The password needs at least 8 characters.'**
  String get saSetelPendek;

  /// No description provided for @saSetelAksi.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get saSetelAksi;

  /// No description provided for @saSetelBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Password for {nama} was reset.'**
  String saSetelBerhasil(String nama);

  /// No description provided for @saSetujuiJudul.
  ///
  /// In en, this message translates to:
  /// **'Approve {nama}'**
  String saSetujuiJudul(String nama);

  /// No description provided for @saSetujuiIsi.
  ///
  /// In en, this message translates to:
  /// **'Choose the role of this account.'**
  String get saSetujuiIsi;

  /// No description provided for @saSetujuiBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Account approved.'**
  String get saSetujuiBerhasil;

  /// No description provided for @saTolakJudul.
  ///
  /// In en, this message translates to:
  /// **'Reject {nama}?'**
  String saTolakJudul(String nama);

  /// No description provided for @saTolakIsi.
  ///
  /// In en, this message translates to:
  /// **'This account is deactivated and cannot sign in.'**
  String get saTolakIsi;

  /// No description provided for @saTolakBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Applicant rejected.'**
  String get saTolakBerhasil;

  /// No description provided for @saGalatSudahNonaktif.
  ///
  /// In en, this message translates to:
  /// **'This account is already inactive. The list is reloading.'**
  String get saGalatSudahNonaktif;

  /// No description provided for @saGalatSudahAktif.
  ///
  /// In en, this message translates to:
  /// **'This account is already active. The list is reloading.'**
  String get saGalatSudahAktif;

  /// No description provided for @saGalatPerluPersetujuan.
  ///
  /// In en, this message translates to:
  /// **'This account is still awaiting approval. Use Approve.'**
  String get saGalatPerluPersetujuan;

  /// No description provided for @saFormTambahJudul.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get saFormTambahJudul;

  /// No description provided for @saFormUbahJudul.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get saFormUbahJudul;

  /// No description provided for @saFormPeran.
  ///
  /// In en, this message translates to:
  /// **'Account role'**
  String get saFormPeran;

  /// No description provided for @saFormIntroTambah.
  ///
  /// In en, this message translates to:
  /// **'The account is active right away. They sign in with their employee ID or email. Hand over the initial password in person.'**
  String get saFormIntroTambah;

  /// No description provided for @saFormIntroUbah.
  ///
  /// In en, this message translates to:
  /// **'Only the fields you change are sent. The password is not changed here; use Reset password.'**
  String get saFormIntroUbah;

  /// No description provided for @saFormBuat.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get saFormBuat;

  /// No description provided for @saFormSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saFormSimpan;

  /// No description provided for @saFormBerhasilBuat.
  ///
  /// In en, this message translates to:
  /// **'Account {nama} created (employee ID {id}). Hand the initial password over in person and ask them to change it via Change password.'**
  String saFormBerhasilBuat(String nama, String id);

  /// No description provided for @saFormBerhasilUbah.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get saFormBerhasilUbah;

  /// No description provided for @saFormTanpaPerubahan.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been changed.'**
  String get saFormTanpaPerubahan;

  /// No description provided for @saFormPeranTetap.
  ///
  /// In en, this message translates to:
  /// **'The {peran} role cannot be changed here.'**
  String saFormPeranTetap(String peran);

  /// No description provided for @saPelJudul.
  ///
  /// In en, this message translates to:
  /// **'Customers & members'**
  String get saPelJudul;

  /// No description provided for @saPelCari.
  ///
  /// In en, this message translates to:
  /// **'Search customer name'**
  String get saPelCari;

  /// No description provided for @saPelKosong.
  ///
  /// In en, this message translates to:
  /// **'No customers match.'**
  String get saPelKosong;

  /// No description provided for @saPelGagal.
  ///
  /// In en, this message translates to:
  /// **'The customer list could not be loaded.'**
  String get saPelGagal;

  /// No description provided for @saDetGagal.
  ///
  /// In en, this message translates to:
  /// **'The members of this customer could not be loaded.'**
  String get saDetGagal;

  /// No description provided for @saDetKuota.
  ///
  /// In en, this message translates to:
  /// **'{aktif} of at most {maks} active members'**
  String saDetKuota(int aktif, int maks);

  /// No description provided for @saDetPicAdmin.
  ///
  /// In en, this message translates to:
  /// **'Lab contact admin'**
  String get saDetPicAdmin;

  /// No description provided for @saDetPicAdminKosong.
  ///
  /// In en, this message translates to:
  /// **'Not assigned. Notifications for this customer go to all admins.'**
  String get saDetPicAdminKosong;

  /// No description provided for @saDetUbahPic.
  ///
  /// In en, this message translates to:
  /// **'Change contact admin'**
  String get saDetUbahPic;

  /// No description provided for @saPicJudul.
  ///
  /// In en, this message translates to:
  /// **'Choose contact admin'**
  String get saPicJudul;

  /// No description provided for @saPicIsi.
  ///
  /// In en, this message translates to:
  /// **'The contact admin receives the submission and equipment verification notifications of this customer.'**
  String get saPicIsi;

  /// No description provided for @saPicLepas.
  ///
  /// In en, this message translates to:
  /// **'Remove contact admin'**
  String get saPicLepas;

  /// No description provided for @saPicKosong.
  ///
  /// In en, this message translates to:
  /// **'There is no active admin in this lab yet.'**
  String get saPicKosong;

  /// No description provided for @saPicGagalMuat.
  ///
  /// In en, this message translates to:
  /// **'The admin list could not be loaded.'**
  String get saPicGagalMuat;

  /// No description provided for @saPicBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Contact admin updated.'**
  String get saPicBerhasil;

  /// No description provided for @saPicDilepas.
  ///
  /// In en, this message translates to:
  /// **'Contact admin removed.'**
  String get saPicDilepas;

  /// No description provided for @saAnggotaJudul.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get saAnggotaJudul;

  /// No description provided for @saAnggotaKosong.
  ///
  /// In en, this message translates to:
  /// **'No members yet. Invite the first person with the button above.'**
  String get saAnggotaKosong;

  /// No description provided for @saPeranPicUtama.
  ///
  /// In en, this message translates to:
  /// **'Main contact'**
  String get saPeranPicUtama;

  /// No description provided for @saPeranStaf.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get saPeranStaf;

  /// No description provided for @saTanpaNamaAnggota.
  ///
  /// In en, this message translates to:
  /// **'(account no longer exists)'**
  String get saTanpaNamaAnggota;

  /// No description provided for @saBergabung.
  ///
  /// In en, this message translates to:
  /// **'Joined {tanggal}'**
  String saBergabung(String tanggal);

  /// No description provided for @saDinonaktifkanOleh.
  ///
  /// In en, this message translates to:
  /// **'Deactivated {tanggal} by {oleh}'**
  String saDinonaktifkanOleh(String tanggal, String oleh);

  /// No description provided for @saDinonaktifkanSaja.
  ///
  /// In en, this message translates to:
  /// **'Deactivated {tanggal}'**
  String saDinonaktifkanSaja(String tanggal);

  /// No description provided for @saPicTerakhir.
  ///
  /// In en, this message translates to:
  /// **'Last main contact. Invite another main contact before removing this one.'**
  String get saPicTerakhir;

  /// No description provided for @saCabutAkses.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get saCabutAkses;

  /// No description provided for @saCabutJudul.
  ///
  /// In en, this message translates to:
  /// **'Remove access for {nama}?'**
  String saCabutJudul(String nama);

  /// No description provided for @saCabutIsi.
  ///
  /// In en, this message translates to:
  /// **'{nama} can no longer open the data of {perusahaan} and their sessions are revoked. A removed member stays on record as history. To restore, invite the same person again.'**
  String saCabutIsi(String nama, String perusahaan);

  /// No description provided for @saCabutBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Member access removed.'**
  String get saCabutBerhasil;

  /// No description provided for @saGalatPicTerakhir.
  ///
  /// In en, this message translates to:
  /// **'This is the only active main contact, so access cannot be removed. Invite another main contact first.'**
  String get saGalatPicTerakhir;

  /// No description provided for @saGalatSudahNonaktifAnggota.
  ///
  /// In en, this message translates to:
  /// **'This member is already inactive. The list is reloading.'**
  String get saGalatSudahNonaktifAnggota;

  /// No description provided for @saUndanganJudul.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get saUndanganJudul;

  /// No description provided for @saUndanganKosong.
  ///
  /// In en, this message translates to:
  /// **'No invitations are waiting.'**
  String get saUndanganKosong;

  /// No description provided for @saUndanganBerlaku.
  ///
  /// In en, this message translates to:
  /// **'Valid until {tanggal}'**
  String saUndanganBerlaku(String tanggal);

  /// No description provided for @saUndanganOleh.
  ///
  /// In en, this message translates to:
  /// **'Invited by {nama}'**
  String saUndanganOleh(String nama);

  /// No description provided for @saBatalkanUndangan.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get saBatalkanUndangan;

  /// No description provided for @saBatalkanJudul.
  ///
  /// In en, this message translates to:
  /// **'Cancel the invitation?'**
  String get saBatalkanJudul;

  /// No description provided for @saBatalkanUntuk.
  ///
  /// In en, this message translates to:
  /// **'Invitation for {email}.'**
  String saBatalkanUntuk(String email);

  /// No description provided for @saBatalkanIsi.
  ///
  /// In en, this message translates to:
  /// **'The code stops working. To invite again, send a new invitation.'**
  String get saBatalkanIsi;

  /// No description provided for @saBatalkanTidak.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get saBatalkanTidak;

  /// No description provided for @saBatalkanBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Invitation cancelled.'**
  String get saBatalkanBerhasil;

  /// No description provided for @saAlatJudul.
  ///
  /// In en, this message translates to:
  /// **'Customer equipment'**
  String get saAlatJudul;

  /// No description provided for @saAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'This customer has no equipment yet.'**
  String get saAlatKosong;

  /// No description provided for @saAlatGagal.
  ///
  /// In en, this message translates to:
  /// **'The equipment list could not be loaded.'**
  String get saAlatGagal;

  /// No description provided for @saAlatLanjutGagal.
  ///
  /// In en, this message translates to:
  /// **'The next equipment could not be loaded.'**
  String get saAlatLanjutGagal;

  /// No description provided for @saAlatSeri.
  ///
  /// In en, this message translates to:
  /// **'Serial no. {seri}'**
  String saAlatSeri(String seri);

  /// No description provided for @saAlatTanpaSeri.
  ///
  /// In en, this message translates to:
  /// **'No serial number'**
  String get saAlatTanpaSeri;

  /// No description provided for @saAlatJadwal.
  ///
  /// In en, this message translates to:
  /// **'Next calibration {tanggal}'**
  String saAlatJadwal(String tanggal);

  /// No description provided for @saAlatTanpaJadwal.
  ///
  /// In en, this message translates to:
  /// **'No recalibration scheduled'**
  String get saAlatTanpaJadwal;

  /// No description provided for @saAlatJumlahSert.
  ///
  /// In en, this message translates to:
  /// **'{jumlah} certificates'**
  String saAlatJumlahSert(int jumlah);

  /// No description provided for @saMemuat.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get saMemuat;

  /// No description provided for @saRiwayatJudul.
  ///
  /// In en, this message translates to:
  /// **'Certificate history'**
  String get saRiwayatJudul;

  /// No description provided for @saRiwayatKosong.
  ///
  /// In en, this message translates to:
  /// **'This equipment has no certificates yet.'**
  String get saRiwayatKosong;

  /// No description provided for @saRiwayatGagal.
  ///
  /// In en, this message translates to:
  /// **'The certificate history could not be loaded.'**
  String get saRiwayatGagal;

  /// No description provided for @saRiwayatLanjutGagal.
  ///
  /// In en, this message translates to:
  /// **'The next certificates could not be loaded.'**
  String get saRiwayatLanjutGagal;

  /// No description provided for @saRiwayatTanpaTanggal.
  ///
  /// In en, this message translates to:
  /// **'No issue date'**
  String get saRiwayatTanpaTanggal;

  /// No description provided for @saRiwayatTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issued {tanggal}'**
  String saRiwayatTerbit(String tanggal);

  /// No description provided for @saSertTerbit.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get saSertTerbit;

  /// No description provided for @saSertDigantikan.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get saSertDigantikan;

  /// No description provided for @saSertDitarik.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get saSertDitarik;

  /// No description provided for @saSertDibatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get saSertDibatalkan;

  /// No description provided for @saSertGagal.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get saSertGagal;

  /// No description provided for @saSertMenunggu.
  ///
  /// In en, this message translates to:
  /// **'Awaiting issue'**
  String get saSertMenunggu;

  /// No description provided for @saSertBuka.
  ///
  /// In en, this message translates to:
  /// **'Open certificate preview'**
  String get saSertBuka;

  /// No description provided for @saAlatStatusTerkalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibrated'**
  String get saAlatStatusTerkalibrasi;

  /// No description provided for @saAlatStatusMendekati.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get saAlatStatusMendekati;

  /// No description provided for @saAlatStatusLewat.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get saAlatStatusLewat;

  /// No description provided for @saAlatStatusBelum.
  ///
  /// In en, this message translates to:
  /// **'Never calibrated'**
  String get saAlatStatusBelum;

  /// No description provided for @saAlatStatusNonaktif.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get saAlatStatusNonaktif;

  /// No description provided for @saAlatHariLagi.
  ///
  /// In en, this message translates to:
  /// **'in {hari} days'**
  String saAlatHariLagi(int hari);

  /// No description provided for @saAlatHariIni.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get saAlatHariIni;

  /// No description provided for @saAlatTerlambat.
  ///
  /// In en, this message translates to:
  /// **'{hari} days late'**
  String saAlatTerlambat(int hari);

  /// No description provided for @saAlatTerbaru.
  ///
  /// In en, this message translates to:
  /// **'Latest certificate {nomor}'**
  String saAlatTerbaru(String nomor);

  /// No description provided for @saSertDigantikanOleh.
  ///
  /// In en, this message translates to:
  /// **'Superseded by {nomor}'**
  String saSertDigantikanOleh(String nomor);

  /// No description provided for @saSertRevisiDari.
  ///
  /// In en, this message translates to:
  /// **'Revision of {nomor}'**
  String saSertRevisiDari(String nomor);

  /// No description provided for @saSertDitarikPada.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn {tanggal}'**
  String saSertDitarikPada(String tanggal);

  /// No description provided for @saSertDibatalkanPada.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {tanggal}'**
  String saSertDibatalkanPada(String tanggal);

  /// No description provided for @saPelRingkas.
  ///
  /// In en, this message translates to:
  /// **'{alat} equipment · {sertifikat} certificates · {anggota} members'**
  String saPelRingkas(int alat, int sertifikat, int anggota);

  /// No description provided for @saPelTanpaAkun.
  ///
  /// In en, this message translates to:
  /// **'No customer account yet'**
  String get saPelTanpaAkun;

  /// No description provided for @saDetTanpaAkunIsi.
  ///
  /// In en, this message translates to:
  /// **'This company has equipment or certificates, but nobody can see them yet. Invite the first member.'**
  String get saDetTanpaAkunIsi;

  /// No description provided for @saDetNamaNormalKosong.
  ///
  /// In en, this message translates to:
  /// **'Duplicate-company detection does not work for this company yet. Save the company again in the Customers screen to fix it.'**
  String get saDetNamaNormalKosong;

  /// No description provided for @saPindahJudul.
  ///
  /// In en, this message translates to:
  /// **'Move equipment'**
  String get saPindahJudul;

  /// No description provided for @saPindahTombol.
  ///
  /// In en, this message translates to:
  /// **'Move equipment'**
  String get saPindahTombol;

  /// No description provided for @saPindahIntro.
  ///
  /// In en, this message translates to:
  /// **'Move equipment and its certificates to another company, for example when a company was misspelled or duplicated. Certificate numbers and contents do not change.'**
  String get saPindahIntro;

  /// No description provided for @saPindahTujuan.
  ///
  /// In en, this message translates to:
  /// **'Destination company'**
  String get saPindahTujuan;

  /// No description provided for @saPindahTujuanKosong.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get saPindahTujuanKosong;

  /// No description provided for @saPindahPilihTujuan.
  ///
  /// In en, this message translates to:
  /// **'Choose destination'**
  String get saPindahPilihTujuan;

  /// No description provided for @saPindahGantiTujuan.
  ///
  /// In en, this message translates to:
  /// **'Change destination'**
  String get saPindahGantiTujuan;

  /// No description provided for @saPindahAlatJudul.
  ///
  /// In en, this message translates to:
  /// **'Equipment to move'**
  String get saPindahAlatJudul;

  /// No description provided for @saPindahDipilih.
  ///
  /// In en, this message translates to:
  /// **'{n} equipment selected'**
  String saPindahDipilih(int n);

  /// No description provided for @saPindahPilihMuat.
  ///
  /// In en, this message translates to:
  /// **'Select all loaded'**
  String get saPindahPilihMuat;

  /// No description provided for @saPindahKosongkan.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get saPindahKosongkan;

  /// No description provided for @saPindahMaks.
  ///
  /// In en, this message translates to:
  /// **'At most 100 items per move.'**
  String get saPindahMaks;

  /// No description provided for @saPindahAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'This company has no equipment to move.'**
  String get saPindahAlatKosong;

  /// No description provided for @saPindahLihatPratinjau.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get saPindahLihatPratinjau;

  /// No description provided for @saPilihPtJudul.
  ///
  /// In en, this message translates to:
  /// **'Choose destination company'**
  String get saPilihPtJudul;

  /// No description provided for @saPilihPtCari.
  ///
  /// In en, this message translates to:
  /// **'Search company name'**
  String get saPilihPtCari;

  /// No description provided for @saPilihPtKosong.
  ///
  /// In en, this message translates to:
  /// **'No other company matches.'**
  String get saPilihPtKosong;

  /// No description provided for @saPratinjauJudul.
  ///
  /// In en, this message translates to:
  /// **'Move preview'**
  String get saPratinjauJudul;

  /// No description provided for @saPratinjauDari.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get saPratinjauDari;

  /// No description provided for @saPratinjauKe.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get saPratinjauKe;

  /// No description provided for @saPratinjauAnggotaPt.
  ///
  /// In en, this message translates to:
  /// **'{n} active members'**
  String saPratinjauAnggotaPt(int n);

  /// No description provided for @saPratinjauAlat.
  ///
  /// In en, this message translates to:
  /// **'{n} equipment moved'**
  String saPratinjauAlat(int n);

  /// No description provided for @saPratinjauSertTerdampak.
  ///
  /// In en, this message translates to:
  /// **'{n} certificates move along'**
  String saPratinjauSertTerdampak(int n);

  /// No description provided for @saPratinjauSertTerlihat.
  ///
  /// In en, this message translates to:
  /// **'{n} of them are visible in the customer app'**
  String saPratinjauSertTerlihat(int n);

  /// No description provided for @saPratinjauMulai.
  ///
  /// In en, this message translates to:
  /// **'Start seeing this equipment'**
  String get saPratinjauMulai;

  /// No description provided for @saPratinjauBerhenti.
  ///
  /// In en, this message translates to:
  /// **'Stop seeing this equipment'**
  String get saPratinjauBerhenti;

  /// No description provided for @saPratinjauTidakAda.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get saPratinjauTidakAda;

  /// No description provided for @saPratinjauPaket.
  ///
  /// In en, this message translates to:
  /// **'{n} package/order lines point to this equipment and do NOT move.'**
  String saPratinjauPaket(int n);

  /// No description provided for @saPeringatanPaket.
  ///
  /// In en, this message translates to:
  /// **'Package/order lines pointing to this equipment do not move.'**
  String get saPeringatanPaket;

  /// No description provided for @saPeringatanArsip.
  ///
  /// In en, this message translates to:
  /// **'Old archive files stay in the original company folder until the owner runs the archive tidy-up.'**
  String get saPeringatanArsip;

  /// No description provided for @saPeringatanIsi.
  ///
  /// In en, this message translates to:
  /// **'Certificate numbers and contents, including the printed owner name, are not changed.'**
  String get saPeringatanIsi;

  /// No description provided for @saPindahEksekusi.
  ///
  /// In en, this message translates to:
  /// **'Move {n} equipment'**
  String saPindahEksekusi(int n);

  /// No description provided for @saPindahKonfirmJudul.
  ///
  /// In en, this message translates to:
  /// **'Move {n} equipment to {pt}?'**
  String saPindahKonfirmJudul(int n, String pt);

  /// No description provided for @saPindahKonfirmIsi.
  ///
  /// In en, this message translates to:
  /// **'{n} certificates move along. Certificates are not changed or deleted; equipment can be moved again if this was a mistake. It is recorded in the change history under your name.'**
  String saPindahKonfirmIsi(int n);

  /// No description provided for @saPindahAksi.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get saPindahAksi;

  /// No description provided for @saPindahBerhasil.
  ///
  /// In en, this message translates to:
  /// **'{n} equipment moved to {pt}.'**
  String saPindahBerhasil(int n, String pt);

  /// No description provided for @saPindahBerhasilIsi.
  ///
  /// In en, this message translates to:
  /// **'{s} certificates moved along ({t} visible in the customer app).'**
  String saPindahBerhasilIsi(int s, int t);

  /// No description provided for @saPindahSelesai.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get saPindahSelesai;

  /// No description provided for @saPratinjauGagal.
  ///
  /// In en, this message translates to:
  /// **'The preview could not be loaded.'**
  String get saPratinjauGagal;

  /// No description provided for @saPratinjauUlang.
  ///
  /// In en, this message translates to:
  /// **'Repeat preview'**
  String get saPratinjauUlang;

  /// No description provided for @saGalatAlatSudahPindah.
  ///
  /// In en, this message translates to:
  /// **'Another admin already moved the equipment. Repeat the preview to see the latest state.'**
  String get saGalatAlatSudahPindah;

  /// No description provided for @saGalatAlatBukanMilik.
  ///
  /// In en, this message translates to:
  /// **'Some equipment no longer belongs to the original company. Repeat the preview.'**
  String get saGalatAlatBukanMilik;

  /// No description provided for @saGalatPtSama.
  ///
  /// In en, this message translates to:
  /// **'The destination cannot be the original company.'**
  String get saGalatPtSama;

  /// No description provided for @crudGalatKategoriKembar.
  ///
  /// In en, this message translates to:
  /// **'A category with that name already exists.'**
  String get crudGalatKategoriKembar;

  /// No description provided for @crudGalatKategoriDipakai.
  ///
  /// In en, this message translates to:
  /// **'This category is still in use{rincian}. Deactivate it instead so it is no longer offered.'**
  String crudGalatKategoriDipakai(String rincian);

  /// No description provided for @crudGalatKategoriNonaktif.
  ///
  /// In en, this message translates to:
  /// **'This category is inactive, so it cannot be used for new data.'**
  String get crudGalatKategoriNonaktif;

  /// No description provided for @crudGalatKodeBentrok.
  ///
  /// In en, this message translates to:
  /// **'Two people created a category at the same time. Please try again.'**
  String get crudGalatKodeBentrok;

  /// No description provided for @crudGalatBukanDraf.
  ///
  /// In en, this message translates to:
  /// **'Only drafts can be archived; this worksheet is {status}.'**
  String crudGalatBukanDraf(String status);

  /// No description provided for @crudGalatTidakDiarsipkan.
  ///
  /// In en, this message translates to:
  /// **'This draft is no longer archived. The list was reloaded.'**
  String get crudGalatTidakDiarsipkan;

  /// No description provided for @crudGalatStatusBerubah.
  ///
  /// In en, this message translates to:
  /// **'The worksheet status changed (it may have been submitted from another device). Reload and try again.'**
  String get crudGalatStatusBerubah;

  /// No description provided for @crudGalatHanyaAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only Master Data or Super Admin can open the draft archive.'**
  String get crudGalatHanyaAdmin;

  /// No description provided for @crudGalatPenugasanTidakAktif.
  ///
  /// In en, this message translates to:
  /// **'This assignment is already {status}, so it can no longer be edited or cancelled.'**
  String crudGalatPenugasanTidakAktif(String status);

  /// No description provided for @crudGalatPenugasanSelesai.
  ///
  /// In en, this message translates to:
  /// **'This assignment is already complete, so it cannot be cancelled.'**
  String get crudGalatPenugasanSelesai;

  /// No description provided for @crudGalatItemSudahDikerjakan.
  ///
  /// In en, this message translates to:
  /// **'A row with recorded progress cannot be removed. Change its quantity instead.'**
  String get crudGalatItemSudahDikerjakan;

  /// No description provided for @crudGalat403.
  ///
  /// In en, this message translates to:
  /// **'Your account is not allowed to do this.'**
  String get crudGalat403;

  /// No description provided for @crudGalat409.
  ///
  /// In en, this message translates to:
  /// **'The data changed elsewhere. Reload and try again.'**
  String get crudGalat409;

  /// No description provided for @crudGalat429.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get crudGalat429;

  /// No description provided for @crudGalat500.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Try again shortly; if it keeps happening, contact the system administrator.'**
  String get crudGalat500;

  /// No description provided for @crudGalatKoneksi.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection and try again.'**
  String get crudGalatKoneksi;

  /// No description provided for @crudGalatKoneksiSimpan.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped while saving. The data may already be saved; check the list before creating it again.'**
  String get crudGalatKoneksiSimpan;

  /// No description provided for @crudPemakaiAlat.
  ///
  /// In en, this message translates to:
  /// **'{n} equipment'**
  String crudPemakaiAlat(int n);

  /// No description provided for @crudPemakaiKemampuan.
  ///
  /// In en, this message translates to:
  /// **'{n} capabilities'**
  String crudPemakaiKemampuan(int n);

  /// No description provided for @crudPemakaiPenugasan.
  ///
  /// In en, this message translates to:
  /// **'{n} assignments'**
  String crudPemakaiPenugasan(int n);

  /// No description provided for @crudPemakaiMetode.
  ///
  /// In en, this message translates to:
  /// **'{n} methods'**
  String crudPemakaiMetode(int n);

  /// No description provided for @crudPemakaiRumus.
  ///
  /// In en, this message translates to:
  /// **'{n} formulas'**
  String crudPemakaiRumus(int n);

  /// No description provided for @crudTanpaIzin.
  ///
  /// In en, this message translates to:
  /// **'Your account has no permission for this section.'**
  String get crudTanpaIzin;

  /// No description provided for @crudSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get crudSimpan;

  /// No description provided for @crudAksiUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get crudAksiUbah;

  /// No description provided for @crudAksiHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get crudAksiHapus;

  /// No description provided for @crudBatalDialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get crudBatalDialog;

  /// No description provided for @crudTutup.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get crudTutup;

  /// No description provided for @crudHubJudul.
  ///
  /// In en, this message translates to:
  /// **'Orders & lab data'**
  String get crudHubJudul;

  /// No description provided for @crudHubKelolaSub.
  ///
  /// In en, this message translates to:
  /// **'Orders, assignments, equipment categories and the draft archive.'**
  String get crudHubKelolaSub;

  /// No description provided for @crudHubOrderJudul.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get crudHubOrderJudul;

  /// No description provided for @crudHubOrderSub.
  ///
  /// In en, this message translates to:
  /// **'Record, edit and delete customer equipment orders.'**
  String get crudHubOrderSub;

  /// No description provided for @crudHubPenugasanJudul.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get crudHubPenugasanJudul;

  /// No description provided for @crudHubPenugasanSub.
  ///
  /// In en, this message translates to:
  /// **'Edit or cancel assignments that are still active.'**
  String get crudHubPenugasanSub;

  /// No description provided for @crudHubKategoriJudul.
  ///
  /// In en, this message translates to:
  /// **'Equipment categories'**
  String get crudHubKategoriJudul;

  /// No description provided for @crudHubKategoriSub.
  ///
  /// In en, this message translates to:
  /// **'Add, rename, deactivate and delete categories.'**
  String get crudHubKategoriSub;

  /// No description provided for @crudHubArsipJudul.
  ///
  /// In en, this message translates to:
  /// **'Draft archive'**
  String get crudHubArsipJudul;

  /// No description provided for @crudHubArsipSub.
  ///
  /// In en, this message translates to:
  /// **'Archived worksheet drafts; restore them when needed.'**
  String get crudHubArsipSub;

  /// No description provided for @crudHubKosong.
  ///
  /// In en, this message translates to:
  /// **'No menu is available for this account.'**
  String get crudHubKosong;

  /// No description provided for @crudOrderJudul.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get crudOrderJudul;

  /// No description provided for @crudOrderCari.
  ///
  /// In en, this message translates to:
  /// **'Search order number or company'**
  String get crudOrderCari;

  /// No description provided for @crudOrderSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get crudOrderSemua;

  /// No description provided for @crudOrderKosong.
  ///
  /// In en, this message translates to:
  /// **'There are no orders yet.'**
  String get crudOrderKosong;

  /// No description provided for @crudOrderKosongCari.
  ///
  /// In en, this message translates to:
  /// **'No order matches this search.'**
  String get crudOrderKosongCari;

  /// No description provided for @crudOrderGagal.
  ///
  /// In en, this message translates to:
  /// **'The order list could not be loaded.'**
  String get crudOrderGagal;

  /// No description provided for @crudOrderBuat.
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get crudOrderBuat;

  /// No description provided for @crudOrderAlat.
  ///
  /// In en, this message translates to:
  /// **'{n} equipment'**
  String crudOrderAlat(int n);

  /// No description provided for @crudOrderMasuk.
  ///
  /// In en, this message translates to:
  /// **'Received {tanggal}'**
  String crudOrderMasuk(String tanggal);

  /// No description provided for @crudOrderJanji.
  ///
  /// In en, this message translates to:
  /// **'Due {tanggal}'**
  String crudOrderJanji(String tanggal);

  /// No description provided for @crudOrderTelat.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get crudOrderTelat;

  /// No description provided for @crudOrderDetailJudul.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get crudOrderDetailJudul;

  /// No description provided for @crudOrderDiterima.
  ///
  /// In en, this message translates to:
  /// **'Received by {nama}'**
  String crudOrderDiterima(String nama);

  /// No description provided for @crudOrderCatatan.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get crudOrderCatatan;

  /// No description provided for @crudOrderAlatJudul.
  ///
  /// In en, this message translates to:
  /// **'Equipment in this order'**
  String get crudOrderAlatJudul;

  /// No description provided for @crudOrderAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'This order has no equipment yet.'**
  String get crudOrderAlatKosong;

  /// No description provided for @crudOrderBelumDibagi.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get crudOrderBelumDibagi;

  /// No description provided for @crudOrderTeknisiNama.
  ///
  /// In en, this message translates to:
  /// **'Technician: {nama}'**
  String crudOrderTeknisiNama(String nama);

  /// No description provided for @crudOrderKondisi.
  ///
  /// In en, this message translates to:
  /// **'Condition on receipt'**
  String get crudOrderKondisi;

  /// No description provided for @crudOrderKelengkapan.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get crudOrderKelengkapan;

  /// No description provided for @crudOrderDetailGagal.
  ///
  /// In en, this message translates to:
  /// **'This order could not be loaded.'**
  String get crudOrderDetailGagal;

  /// No description provided for @crudOrderFormBuat.
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get crudOrderFormBuat;

  /// No description provided for @crudOrderFormUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get crudOrderFormUbah;

  /// No description provided for @crudOrderIntroBuat.
  ///
  /// In en, this message translates to:
  /// **'The order number is created automatically by the server on save.'**
  String get crudOrderIntroBuat;

  /// No description provided for @crudOrderIntroUbah.
  ///
  /// In en, this message translates to:
  /// **'Number {nomor} does not change. The customer cannot be changed from here.'**
  String crudOrderIntroUbah(String nomor);

  /// No description provided for @crudOrderPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Customer (company)'**
  String get crudOrderPelanggan;

  /// No description provided for @crudOrderPilihPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get crudOrderPilihPelanggan;

  /// No description provided for @crudOrderCariPelanggan.
  ///
  /// In en, this message translates to:
  /// **'Search customer name'**
  String get crudOrderCariPelanggan;

  /// No description provided for @crudOrderPelangganKosong.
  ///
  /// In en, this message translates to:
  /// **'No customer found.'**
  String get crudOrderPelangganKosong;

  /// No description provided for @crudOrderPelangganGagal.
  ///
  /// In en, this message translates to:
  /// **'The customer list could not be loaded.'**
  String get crudOrderPelangganGagal;

  /// No description provided for @crudOrderPelangganWajib.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer first.'**
  String get crudOrderPelangganWajib;

  /// No description provided for @crudOrderTanggalMasuk.
  ///
  /// In en, this message translates to:
  /// **'Date received'**
  String get crudOrderTanggalMasuk;

  /// No description provided for @crudOrderTanggalJanji.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get crudOrderTanggalJanji;

  /// No description provided for @crudOrderPilihTanggal.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get crudOrderPilihTanggal;

  /// No description provided for @crudOrderKosongkanTanggal.
  ///
  /// In en, this message translates to:
  /// **'Clear the due date'**
  String get crudOrderKosongkanTanggal;

  /// No description provided for @crudOrderTanggalMasukWajib.
  ///
  /// In en, this message translates to:
  /// **'The received date is required.'**
  String get crudOrderTanggalMasukWajib;

  /// No description provided for @crudOrderJanjiSebelumMasuk.
  ///
  /// In en, this message translates to:
  /// **'The due date cannot be before the received date.'**
  String get crudOrderJanjiSebelumMasuk;

  /// No description provided for @crudOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get crudOrderStatus;

  /// No description provided for @crudOrderCatatanLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get crudOrderCatatanLabel;

  /// No description provided for @crudOrderCatatanPanjang.
  ///
  /// In en, this message translates to:
  /// **'Notes can be at most 1000 characters.'**
  String get crudOrderCatatanPanjang;

  /// No description provided for @crudOrderAlatBagian.
  ///
  /// In en, this message translates to:
  /// **'Equipment ({n})'**
  String crudOrderAlatBagian(int n);

  /// No description provided for @crudOrderTambahAlat.
  ///
  /// In en, this message translates to:
  /// **'Add equipment'**
  String get crudOrderTambahAlat;

  /// No description provided for @crudOrderAlatWajib.
  ///
  /// In en, this message translates to:
  /// **'Add at least one piece of equipment.'**
  String get crudOrderAlatWajib;

  /// No description provided for @crudOrderAlatPilihPtDulu.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer first to add equipment of that company.'**
  String get crudOrderAlatPilihPtDulu;

  /// No description provided for @crudOrderBuangAlat.
  ///
  /// In en, this message translates to:
  /// **'Remove {nama} from the order'**
  String crudOrderBuangAlat(String nama);

  /// No description provided for @crudOrderCatatanSesi.
  ///
  /// In en, this message translates to:
  /// **'Equipment already in calibration stays in the order even if removed from this list.'**
  String get crudOrderCatatanSesi;

  /// No description provided for @crudOrderBerhasilBuat.
  ///
  /// In en, this message translates to:
  /// **'Order {nomor} created.'**
  String crudOrderBerhasilBuat(String nomor);

  /// No description provided for @crudOrderBerhasilUbah.
  ///
  /// In en, this message translates to:
  /// **'Order updated.'**
  String get crudOrderBerhasilUbah;

  /// No description provided for @crudOrderGalatUmum.
  ///
  /// In en, this message translates to:
  /// **'The order was not saved. Check the fields marked with errors.'**
  String get crudOrderGalatUmum;

  /// No description provided for @crudItemTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get crudItemTeknisi;

  /// No description provided for @crudItemPilihTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Choose a technician'**
  String get crudItemPilihTeknisi;

  /// No description provided for @crudItemTanpaTeknisi.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get crudItemTanpaTeknisi;

  /// No description provided for @crudItemTeknisiKosong.
  ///
  /// In en, this message translates to:
  /// **'There are no active technicians.'**
  String get crudItemTeknisiKosong;

  /// No description provided for @crudItemTeknisiGagal.
  ///
  /// In en, this message translates to:
  /// **'The technician list could not be loaded.'**
  String get crudItemTeknisiGagal;

  /// No description provided for @crudItemRincian.
  ///
  /// In en, this message translates to:
  /// **'Receiving details'**
  String get crudItemRincian;

  /// No description provided for @crudItemKondisi.
  ///
  /// In en, this message translates to:
  /// **'Condition on receipt'**
  String get crudItemKondisi;

  /// No description provided for @crudItemKelengkapan.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get crudItemKelengkapan;

  /// No description provided for @crudItemCatatan.
  ///
  /// In en, this message translates to:
  /// **'Equipment notes'**
  String get crudItemCatatan;

  /// No description provided for @crudPilihAlatJudul.
  ///
  /// In en, this message translates to:
  /// **'Choose equipment of {pt}'**
  String crudPilihAlatJudul(String pt);

  /// No description provided for @crudPilihAlatCari.
  ///
  /// In en, this message translates to:
  /// **'Search name or serial number'**
  String get crudPilihAlatCari;

  /// No description provided for @crudPilihAlatKosong.
  ///
  /// In en, this message translates to:
  /// **'No matching equipment for this company.'**
  String get crudPilihAlatKosong;

  /// No description provided for @crudPilihAlatGagal.
  ///
  /// In en, this message translates to:
  /// **'The equipment could not be loaded.'**
  String get crudPilihAlatGagal;

  /// No description provided for @crudPilihAlatSudah.
  ///
  /// In en, this message translates to:
  /// **'Already in the order'**
  String get crudPilihAlatSudah;

  /// No description provided for @crudPilihAlatTambah.
  ///
  /// In en, this message translates to:
  /// **'Add {n} equipment'**
  String crudPilihAlatTambah(int n);

  /// No description provided for @crudPilihAlatPilihDulu.
  ///
  /// In en, this message translates to:
  /// **'Choose equipment first'**
  String get crudPilihAlatPilihDulu;

  /// No description provided for @crudOrderHapusJudul.
  ///
  /// In en, this message translates to:
  /// **'Delete order {nomor}?'**
  String crudOrderHapusJudul(String nomor);

  /// No description provided for @crudOrderHapusIsi.
  ///
  /// In en, this message translates to:
  /// **'The order and its equipment list will be deleted. An order whose equipment is already in calibration cannot be deleted; set its status to Cancelled so the history stays intact.'**
  String get crudOrderHapusIsi;

  /// No description provided for @crudOrderHapusAksi.
  ///
  /// In en, this message translates to:
  /// **'Delete order'**
  String get crudOrderHapusAksi;

  /// No description provided for @crudOrderHapusBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Order deleted.'**
  String get crudOrderHapusBerhasil;

  /// No description provided for @crudOrderHapusDitolak.
  ///
  /// In en, this message translates to:
  /// **'This order has equipment that is already in calibration, so it cannot be deleted. Set its status to Cancelled so the history stays intact.'**
  String get crudOrderHapusDitolak;

  /// No description provided for @crudOrderAlatDikosongkan.
  ///
  /// In en, this message translates to:
  /// **'The equipment list was cleared because the customer changed.'**
  String get crudOrderAlatDikosongkan;

  /// No description provided for @crudAlasanWajib.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get crudAlasanWajib;

  /// No description provided for @crudAlasanOpsional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get crudAlasanOpsional;

  /// No description provided for @crudAlasanCatatan.
  ///
  /// In en, this message translates to:
  /// **'Reason of 5 to 400 characters; recorded in the audit trail.'**
  String get crudAlasanCatatan;

  /// No description provided for @crudAlasanCatatanOpsional.
  ///
  /// In en, this message translates to:
  /// **'At most 400 characters; recorded in the audit trail.'**
  String get crudAlasanCatatanOpsional;

  /// No description provided for @crudAlasanPendek.
  ///
  /// In en, this message translates to:
  /// **'The reason must be at least 5 characters.'**
  String get crudAlasanPendek;

  /// No description provided for @crudAlasanPanjang.
  ///
  /// In en, this message translates to:
  /// **'The reason can be at most 400 characters.'**
  String get crudAlasanPanjang;

  /// No description provided for @crudPenugasanJudul.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get crudPenugasanJudul;

  /// No description provided for @crudPenugasanKosong.
  ///
  /// In en, this message translates to:
  /// **'There are no assignments yet.'**
  String get crudPenugasanKosong;

  /// No description provided for @crudPenugasanKosongStatus.
  ///
  /// In en, this message translates to:
  /// **'No assignment has this status.'**
  String get crudPenugasanKosongStatus;

  /// No description provided for @crudPenugasanGagal.
  ///
  /// In en, this message translates to:
  /// **'The assignment list could not be loaded.'**
  String get crudPenugasanGagal;

  /// No description provided for @crudPenugasanSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get crudPenugasanSemua;

  /// No description provided for @crudPenugasanTim.
  ///
  /// In en, this message translates to:
  /// **'Team: {nama}'**
  String crudPenugasanTim(String nama);

  /// No description provided for @crudPenugasanTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {tanggal}'**
  String crudPenugasanTarget(String tanggal);

  /// No description provided for @crudPenugasanTerlambat.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get crudPenugasanTerlambat;

  /// No description provided for @crudPenugasanProgres.
  ///
  /// In en, this message translates to:
  /// **'{persen}% complete'**
  String crudPenugasanProgres(int persen);

  /// No description provided for @crudPenugasanBaris.
  ///
  /// In en, this message translates to:
  /// **'{n} equipment rows'**
  String crudPenugasanBaris(int n);

  /// No description provided for @crudPenugasanTipeGrup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get crudPenugasanTipeGrup;

  /// No description provided for @crudPenugasanTipePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get crudPenugasanTipePersonal;

  /// No description provided for @crudPenugasanBatalAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason: {alasan}'**
  String crudPenugasanBatalAlasan(String alasan);

  /// No description provided for @crudPenugasanBatalOleh.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {nama}'**
  String crudPenugasanBatalOleh(String nama);

  /// No description provided for @crudPenugasanBatalPada.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {tanggal}'**
  String crudPenugasanBatalPada(String tanggal);

  /// No description provided for @crudPenugasanBatalOlehPada.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {nama}, {tanggal}'**
  String crudPenugasanBatalOlehPada(String nama, String tanggal);

  /// No description provided for @crudPenugasanAksiBatalkan.
  ///
  /// In en, this message translates to:
  /// **'Cancel assignment'**
  String get crudPenugasanAksiBatalkan;

  /// No description provided for @crudPenugasanBatalJudul.
  ///
  /// In en, this message translates to:
  /// **'Cancel the assignment \"{judul}\"?'**
  String crudPenugasanBatalJudul(String judul);

  /// No description provided for @crudPenugasanBatalIsi.
  ///
  /// In en, this message translates to:
  /// **'The assignment is marked Cancelled. Members, equipment rows and progress stay readable as history, and members are notified.'**
  String get crudPenugasanBatalIsi;

  /// No description provided for @crudPenugasanBatalAksi.
  ///
  /// In en, this message translates to:
  /// **'Cancel assignment'**
  String get crudPenugasanBatalAksi;

  /// No description provided for @crudPenugasanBatalBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Assignment cancelled.'**
  String get crudPenugasanBatalBerhasil;

  /// No description provided for @crudPenugasanUbahJudul.
  ///
  /// In en, this message translates to:
  /// **'Edit assignment'**
  String get crudPenugasanUbahJudul;

  /// No description provided for @crudPenugasanUbahIntro.
  ///
  /// In en, this message translates to:
  /// **'Only active assignments can be edited. Progress already reported by technicians does not change.'**
  String get crudPenugasanUbahIntro;

  /// No description provided for @crudPenugasanJudulLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get crudPenugasanJudulLabel;

  /// No description provided for @crudPenugasanJudulWajib.
  ///
  /// In en, this message translates to:
  /// **'The title is required.'**
  String get crudPenugasanJudulWajib;

  /// No description provided for @crudPenugasanJudulPanjang.
  ///
  /// In en, this message translates to:
  /// **'The title can be at most 150 characters.'**
  String get crudPenugasanJudulPanjang;

  /// No description provided for @crudPenugasanTanggalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get crudPenugasanTanggalTarget;

  /// No description provided for @crudPenugasanKosongkanTarget.
  ///
  /// In en, this message translates to:
  /// **'Clear the target'**
  String get crudPenugasanKosongkanTarget;

  /// No description provided for @crudPenugasanTanggalLewat.
  ///
  /// In en, this message translates to:
  /// **'A new target date cannot be before today.'**
  String get crudPenugasanTanggalLewat;

  /// No description provided for @crudPenugasanCatatanLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get crudPenugasanCatatanLabel;

  /// No description provided for @crudPenugasanCatatanPanjang.
  ///
  /// In en, this message translates to:
  /// **'Notes can be at most 1000 characters.'**
  String get crudPenugasanCatatanPanjang;

  /// No description provided for @crudPenugasanTeknisiBagian.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get crudPenugasanTeknisiBagian;

  /// No description provided for @crudPenugasanTeknisiIntro.
  ///
  /// In en, this message translates to:
  /// **'The first one chosen becomes the leader.'**
  String get crudPenugasanTeknisiIntro;

  /// No description provided for @crudPenugasanKetua.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get crudPenugasanKetua;

  /// No description provided for @crudPenugasanTeknisiWajib.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one technician.'**
  String get crudPenugasanTeknisiWajib;

  /// No description provided for @crudPenugasanTeknisiMaks.
  ///
  /// In en, this message translates to:
  /// **'At most 20 technicians.'**
  String get crudPenugasanTeknisiMaks;

  /// No description provided for @crudPenugasanTeknisiNonaktif.
  ///
  /// In en, this message translates to:
  /// **'{nama} (inactive)'**
  String crudPenugasanTeknisiNonaktif(String nama);

  /// No description provided for @crudPenugasanBarisBagian.
  ///
  /// In en, this message translates to:
  /// **'Equipment rows ({n})'**
  String crudPenugasanBarisBagian(int n);

  /// No description provided for @crudPenugasanBarisWajib.
  ///
  /// In en, this message translates to:
  /// **'Add at least one row.'**
  String get crudPenugasanBarisWajib;

  /// No description provided for @crudPenugasanBarisMaks.
  ///
  /// In en, this message translates to:
  /// **'At most 50 rows.'**
  String get crudPenugasanBarisMaks;

  /// No description provided for @crudPenugasanTambahBaris.
  ///
  /// In en, this message translates to:
  /// **'Add a row'**
  String get crudPenugasanTambahBaris;

  /// No description provided for @crudPenugasanJenisAlat.
  ///
  /// In en, this message translates to:
  /// **'Equipment type'**
  String get crudPenugasanJenisAlat;

  /// No description provided for @crudPenugasanJenisWajib.
  ///
  /// In en, this message translates to:
  /// **'The equipment type is required.'**
  String get crudPenugasanJenisWajib;

  /// No description provided for @crudPenugasanJenisPanjang.
  ///
  /// In en, this message translates to:
  /// **'The equipment type can be at most 120 characters.'**
  String get crudPenugasanJenisPanjang;

  /// No description provided for @crudPenugasanJumlah.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get crudPenugasanJumlah;

  /// No description provided for @crudPenugasanJumlahSalah.
  ///
  /// In en, this message translates to:
  /// **'The quantity must be 1 to 999.'**
  String get crudPenugasanJumlahSalah;

  /// No description provided for @crudPenugasanSelesaiN.
  ///
  /// In en, this message translates to:
  /// **'Done {n}'**
  String crudPenugasanSelesaiN(int n);

  /// No description provided for @crudPenugasanPaket.
  ///
  /// In en, this message translates to:
  /// **'Package {nomor}'**
  String crudPenugasanPaket(String nomor);

  /// No description provided for @crudPenugasanBarisCatatan.
  ///
  /// In en, this message translates to:
  /// **'Row notes (optional)'**
  String get crudPenugasanBarisCatatan;

  /// No description provided for @crudPenugasanBuangBaris.
  ///
  /// In en, this message translates to:
  /// **'Remove row {nama}'**
  String crudPenugasanBuangBaris(String nama);

  /// No description provided for @crudPenugasanBarisTerkunci.
  ///
  /// In en, this message translates to:
  /// **'Progress is recorded: this row cannot be removed.'**
  String get crudPenugasanBarisTerkunci;

  /// No description provided for @crudPenugasanBerhasilUbah.
  ///
  /// In en, this message translates to:
  /// **'Assignment updated.'**
  String get crudPenugasanBerhasilUbah;

  /// No description provided for @crudPenugasanGalatUmum.
  ///
  /// In en, this message translates to:
  /// **'The assignment was not saved. Check the fields marked with errors.'**
  String get crudPenugasanGalatUmum;

  /// No description provided for @crudPenugasanTeknisiGagal.
  ///
  /// In en, this message translates to:
  /// **'The technician list could not be loaded.'**
  String get crudPenugasanTeknisiGagal;

  /// No description provided for @crudKategoriJudul.
  ///
  /// In en, this message translates to:
  /// **'Equipment categories'**
  String get crudKategoriJudul;

  /// No description provided for @crudKategoriKosong.
  ///
  /// In en, this message translates to:
  /// **'There are no categories yet.'**
  String get crudKategoriKosong;

  /// No description provided for @crudKategoriKosongSaring.
  ///
  /// In en, this message translates to:
  /// **'No category has this status.'**
  String get crudKategoriKosongSaring;

  /// No description provided for @crudKategoriGagal.
  ///
  /// In en, this message translates to:
  /// **'The category list could not be loaded.'**
  String get crudKategoriGagal;

  /// No description provided for @crudKategoriSemua.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get crudKategoriSemua;

  /// No description provided for @crudKategoriTambah.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get crudKategoriTambah;

  /// No description provided for @crudKategoriKode.
  ///
  /// In en, this message translates to:
  /// **'Code: {kode}'**
  String crudKategoriKode(String kode);

  /// No description provided for @crudKategoriTanpaCmc.
  ///
  /// In en, this message translates to:
  /// **'{n} without CMC'**
  String crudKategoriTanpaCmc(int n);

  /// No description provided for @crudKategoriNonaktifSejak.
  ///
  /// In en, this message translates to:
  /// **'Inactive since {tanggal}'**
  String crudKategoriNonaktifSejak(String tanggal);

  /// No description provided for @crudKategoriAksiUbahNama.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get crudKategoriAksiUbahNama;

  /// No description provided for @crudKategoriAksiNonaktifkan.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get crudKategoriAksiNonaktifkan;

  /// No description provided for @crudKategoriAksiAktifkan.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get crudKategoriAksiAktifkan;

  /// No description provided for @crudKategoriAksiHapus.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get crudKategoriAksiHapus;

  /// No description provided for @crudKategoriFormTambahJudul.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get crudKategoriFormTambahJudul;

  /// No description provided for @crudKategoriFormTambahIsi.
  ///
  /// In en, this message translates to:
  /// **'A category is a measurement group, e.g. Pressure or Mass.'**
  String get crudKategoriFormTambahIsi;

  /// No description provided for @crudKategoriFormUbahJudul.
  ///
  /// In en, this message translates to:
  /// **'Rename {nama}'**
  String crudKategoriFormUbahJudul(String nama);

  /// No description provided for @crudKategoriFormUbahIsi.
  ///
  /// In en, this message translates to:
  /// **'Only the name changes; the category code never changes.'**
  String get crudKategoriFormUbahIsi;

  /// No description provided for @crudKategoriNamaLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get crudKategoriNamaLabel;

  /// No description provided for @crudKategoriNamaCatatan.
  ///
  /// In en, this message translates to:
  /// **'The code is created automatically from the name and does not change afterwards.'**
  String get crudKategoriNamaCatatan;

  /// No description provided for @crudKategoriNamaPendek.
  ///
  /// In en, this message translates to:
  /// **'The name must be at least 2 characters.'**
  String get crudKategoriNamaPendek;

  /// No description provided for @crudKategoriNamaPanjang.
  ///
  /// In en, this message translates to:
  /// **'The name can be at most 100 characters.'**
  String get crudKategoriNamaPanjang;

  /// No description provided for @crudKategoriSimpanTambah.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get crudKategoriSimpanTambah;

  /// No description provided for @crudKategoriSimpanUbah.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get crudKategoriSimpanUbah;

  /// No description provided for @crudKategoriBerhasilBuat.
  ///
  /// In en, this message translates to:
  /// **'Category created.'**
  String get crudKategoriBerhasilBuat;

  /// No description provided for @crudKategoriBerhasilUbah.
  ///
  /// In en, this message translates to:
  /// **'Category renamed.'**
  String get crudKategoriBerhasilUbah;

  /// No description provided for @crudGalatKategoriKembarNonaktif.
  ///
  /// In en, this message translates to:
  /// **'A category with that name already exists but is inactive. Reactivate it from the list.'**
  String get crudGalatKategoriKembarNonaktif;

  /// No description provided for @crudKategoriNonaktifJudul.
  ///
  /// In en, this message translates to:
  /// **'Deactivate {nama}?'**
  String crudKategoriNonaktifJudul(String nama);

  /// No description provided for @crudKategoriNonaktifIsi.
  ///
  /// In en, this message translates to:
  /// **'The category is no longer offered for new equipment, assignments and equipment names. Existing equipment still shows it. It can be reactivated.'**
  String get crudKategoriNonaktifIsi;

  /// No description provided for @crudKategoriNonaktifAksi.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get crudKategoriNonaktifAksi;

  /// No description provided for @crudKategoriNonaktifBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Category deactivated.'**
  String get crudKategoriNonaktifBerhasil;

  /// No description provided for @crudKategoriAktifJudul.
  ///
  /// In en, this message translates to:
  /// **'Reactivate {nama}?'**
  String crudKategoriAktifJudul(String nama);

  /// No description provided for @crudKategoriAktifIsi.
  ///
  /// In en, this message translates to:
  /// **'The category is offered again for new data.'**
  String get crudKategoriAktifIsi;

  /// No description provided for @crudKategoriAktifAksi.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get crudKategoriAktifAksi;

  /// No description provided for @crudKategoriAktifBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Category reactivated.'**
  String get crudKategoriAktifBerhasil;

  /// No description provided for @crudKategoriHapusJudul.
  ///
  /// In en, this message translates to:
  /// **'Delete {nama}?'**
  String crudKategoriHapusJudul(String nama);

  /// No description provided for @crudKategoriHapusIsi.
  ///
  /// In en, this message translates to:
  /// **'A category not used by anything is removed from the list and recorded in the audit. One still in use cannot be deleted; deactivate it instead.'**
  String get crudKategoriHapusIsi;

  /// No description provided for @crudKategoriHapusAksi.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get crudKategoriHapusAksi;

  /// No description provided for @crudKategoriHapusBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Category deleted.'**
  String get crudKategoriHapusBerhasil;

  /// No description provided for @crudArsipJudul.
  ///
  /// In en, this message translates to:
  /// **'Draft archive'**
  String get crudArsipJudul;

  /// No description provided for @crudArsipIntro.
  ///
  /// In en, this message translates to:
  /// **'Archived drafts disappear from the technician lists, but their readings and session numbers stay stored. Restore them when needed.'**
  String get crudArsipIntro;

  /// No description provided for @crudArsipCari.
  ///
  /// In en, this message translates to:
  /// **'Search session number, equipment or company'**
  String get crudArsipCari;

  /// No description provided for @crudArsipKosong.
  ///
  /// In en, this message translates to:
  /// **'No drafts have been archived yet.'**
  String get crudArsipKosong;

  /// No description provided for @crudArsipKosongCari.
  ///
  /// In en, this message translates to:
  /// **'No archived draft matches this search.'**
  String get crudArsipKosongCari;

  /// No description provided for @crudArsipGagal.
  ///
  /// In en, this message translates to:
  /// **'The draft archive could not be loaded.'**
  String get crudArsipGagal;

  /// No description provided for @crudArsipAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason: {alasan}'**
  String crudArsipAlasan(String alasan);

  /// No description provided for @crudArsipOleh.
  ///
  /// In en, this message translates to:
  /// **'Archived by {nama}, {tanggal}'**
  String crudArsipOleh(String nama, String tanggal);

  /// No description provided for @crudArsipOlehTanpaNama.
  ///
  /// In en, this message translates to:
  /// **'Archived {tanggal}'**
  String crudArsipOlehTanpaNama(String tanggal);

  /// No description provided for @crudArsipAksiPulihkan.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get crudArsipAksiPulihkan;

  /// No description provided for @crudArsipPulihkanJudul.
  ///
  /// In en, this message translates to:
  /// **'Restore draft {nomor}?'**
  String crudArsipPulihkanJudul(String nomor);

  /// No description provided for @crudArsipPulihkanIsi.
  ///
  /// In en, this message translates to:
  /// **'The draft returns to its owner\'s list with the same content as before it was archived.'**
  String get crudArsipPulihkanIsi;

  /// No description provided for @crudArsipPulihkanAksi.
  ///
  /// In en, this message translates to:
  /// **'Restore draft'**
  String get crudArsipPulihkanAksi;

  /// No description provided for @crudArsipPulihkanBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Draft restored.'**
  String get crudArsipPulihkanBerhasil;

  /// No description provided for @crudArsipTanpaNomor.
  ///
  /// In en, this message translates to:
  /// **'No session number'**
  String get crudArsipTanpaNomor;

  /// No description provided for @crudDrafArsipkanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Archive draft {nama}'**
  String crudDrafArsipkanTooltip(String nama);

  /// No description provided for @crudDrafArsipkanJudul.
  ///
  /// In en, this message translates to:
  /// **'Archive draft {nama}?'**
  String crudDrafArsipkanJudul(String nama);

  /// No description provided for @crudDrafArsipkanIsi.
  ///
  /// In en, this message translates to:
  /// **'The draft disappears from lists, the dashboard and reports. Its readings, session number and results are not deleted, and Master Data can restore it.'**
  String get crudDrafArsipkanIsi;

  /// No description provided for @crudDrafArsipkanAksi.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get crudDrafArsipkanAksi;

  /// No description provided for @crudDrafArsipkanBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Draft archived.'**
  String get crudDrafArsipkanBerhasil;

  /// No description provided for @crudGalatPernahDikirim.
  ///
  /// In en, this message translates to:
  /// **'This draft comes from a worksheet that was once submitted and returned, so it cannot be archived. Continue the worksheet and submit it again.'**
  String get crudGalatPernahDikirim;

  /// No description provided for @pindaiPilihSatuJudul.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get pindaiPilihSatuJudul;

  /// No description provided for @pindaiJenisLain.
  ///
  /// In en, this message translates to:
  /// **'Other type...'**
  String get pindaiJenisLain;

  /// No description provided for @pindaiTakDikenaliJudul.
  ///
  /// In en, this message translates to:
  /// **'Can\'t tell which sheet this is'**
  String get pindaiTakDikenaliJudul;

  /// No description provided for @pindaiTakDikenaliPesan.
  ///
  /// In en, this message translates to:
  /// **'The app is not sure which sheet this is, so it will not guess. Retake the photo with the title and form code at the top of the sheet clearly visible, or start from \"Start calibration\".'**
  String get pindaiTakDikenaliPesan;

  /// No description provided for @pindaiBelumBisaJudul.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be read automatically yet'**
  String get pindaiBelumBisaJudul;

  /// No description provided for @pindaiBelumBisaPesan.
  ///
  /// In en, this message translates to:
  /// **'The {jenis} sheet was recognized, but the app cannot read it automatically yet. Start from \"Start calibration\" and fill it in by hand.'**
  String pindaiBelumBisaPesan(String jenis);

  /// No description provided for @pindaiPerluKonfirmasi.
  ///
  /// In en, this message translates to:
  /// **'The form code was read clearly, but the printed revision differs from the one the app holds. Make sure this is the right type.'**
  String get pindaiPerluKonfirmasi;

  /// No description provided for @pindaiPilihAlatJudul.
  ///
  /// In en, this message translates to:
  /// **'Pick the instrument'**
  String get pindaiPilihAlatJudul;

  /// No description provided for @pindaiPilihAlatPesan.
  ///
  /// In en, this message translates to:
  /// **'There are {jumlah} {jenis} instruments. Pick the one being calibrated.'**
  String pindaiPilihAlatPesan(String jenis, int jumlah);

  /// No description provided for @pindaiCariAlat.
  ///
  /// In en, this message translates to:
  /// **'Search instruments'**
  String get pindaiCariAlat;

  /// No description provided for @pindaiPilihAlatNanti.
  ///
  /// In en, this message translates to:
  /// **'Choose later on the sheet'**
  String get pindaiPilihAlatNanti;

  /// No description provided for @pindaiMenyiapkanLembar.
  ///
  /// In en, this message translates to:
  /// **'Preparing the sheet...'**
  String get pindaiMenyiapkanLembar;

  /// No description provided for @pindaiBannerOtomatis.
  ///
  /// In en, this message translates to:
  /// **'Recognized automatically: {jenis} (from the photo). Wrong?'**
  String pindaiBannerOtomatis(String jenis);

  /// No description provided for @pindaiBannerDipilih.
  ///
  /// In en, this message translates to:
  /// **'Sheet type: {jenis} (picked from the photo). Wrong?'**
  String pindaiBannerDipilih(String jenis);

  /// No description provided for @pindaiGantiJenis.
  ///
  /// In en, this message translates to:
  /// **'Change type'**
  String get pindaiGantiJenis;

  /// No description provided for @pindaiBannerPilihAlat.
  ///
  /// In en, this message translates to:
  /// **'Pick the instrument below, then tap \"Fill from photo\".'**
  String get pindaiBannerPilihAlat;

  /// No description provided for @pindaiGantiJenisJudul.
  ///
  /// In en, this message translates to:
  /// **'Change sheet type'**
  String get pindaiGantiJenisJudul;

  /// No description provided for @pindaiGantiJenisPesan.
  ///
  /// In en, this message translates to:
  /// **'Now: {jenis}. Pick the right type and the same photo is read again. Entries that are not saved yet do not carry over.'**
  String pindaiGantiJenisPesan(String jenis);

  /// No description provided for @lkIsiDariFoto.
  ///
  /// In en, this message translates to:
  /// **'Fill from photo'**
  String get lkIsiDariFoto;

  /// No description provided for @pindaiBannerRingkas.
  ///
  /// In en, this message translates to:
  /// **'{jenis} · from photo'**
  String pindaiBannerRingkas(String jenis);

  /// No description provided for @identitasMencocokkan.
  ///
  /// In en, this message translates to:
  /// **'Matching the instrument to registered data…'**
  String get identitasMencocokkan;

  /// No description provided for @identitasAlatTerdaftar.
  ///
  /// In en, this message translates to:
  /// **'Registered instrument: {nama}'**
  String identitasAlatTerdaftar(String nama);

  /// No description provided for @identitasPakaiAlat.
  ///
  /// In en, this message translates to:
  /// **'Use this instrument'**
  String get identitasPakaiAlat;

  /// No description provided for @identitasMaksudAnda.
  ///
  /// In en, this message translates to:
  /// **'Did you mean?'**
  String get identitasMaksudAnda;

  /// No description provided for @identitasSeriDiKertas.
  ///
  /// In en, this message translates to:
  /// **'Serial number on the paper: {seri}'**
  String identitasSeriDiKertas(String seri);

  /// No description provided for @identitasBukanSatuPun.
  ///
  /// In en, this message translates to:
  /// **'None of these, new instrument'**
  String get identitasBukanSatuPun;

  /// No description provided for @identitasAlatBaruPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Filled from the paper. Check it, then create.'**
  String get identitasAlatBaruPetunjuk;

  /// No description provided for @identitasBuatLanjut.
  ///
  /// In en, this message translates to:
  /// **'Create and continue'**
  String get identitasBuatLanjut;

  /// No description provided for @identitasSedangMembuat.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get identitasSedangMembuat;

  /// No description provided for @identitasBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get identitasBatal;

  /// No description provided for @identitasTutup.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get identitasTutup;

  /// No description provided for @identitasSeriWajib.
  ///
  /// In en, this message translates to:
  /// **'Serial number not readable. Type it from the instrument body.'**
  String get identitasSeriWajib;

  /// No description provided for @identitasJenisAlat.
  ///
  /// In en, this message translates to:
  /// **'Type: {jenis}'**
  String identitasJenisAlat(String jenis);

  /// No description provided for @identitasAlamat.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get identitasAlamat;

  /// No description provided for @identitasBedaBaris.
  ///
  /// In en, this message translates to:
  /// **'{label}: paper \"{kertas}\", registered \"{terdaftar}\"'**
  String identitasBedaBaris(String label, String kertas, String terdaftar);

  /// No description provided for @identitasPakaiTerdaftar.
  ///
  /// In en, this message translates to:
  /// **'Use registered'**
  String get identitasPakaiTerdaftar;

  /// No description provided for @identitasTidakTerbaca.
  ///
  /// In en, this message translates to:
  /// **'The identity on the paper could not be read. Pick an instrument below, or create a new one.'**
  String get identitasTidakTerbaca;

  /// No description provided for @identitasGagalCocok.
  ///
  /// In en, this message translates to:
  /// **'Could not match the instrument (server unreachable). Pick one below.'**
  String get identitasGagalCocok;

  /// No description provided for @identitasGagalBuat.
  ///
  /// In en, this message translates to:
  /// **'Instrument not created: {pesan}'**
  String identitasGagalBuat(String pesan);

  /// No description provided for @identitasGagalUmum.
  ///
  /// In en, this message translates to:
  /// **'Not done yet. Check the signal and try again.'**
  String get identitasGagalUmum;

  /// No description provided for @identitasSeriSudahTerdaftar.
  ///
  /// In en, this message translates to:
  /// **'This serial number is already registered to \"{alat}\" ({pt}). Use that instrument, or change the serial number.'**
  String identitasSeriSudahTerdaftar(String alat, String pt);

  /// No description provided for @identitasSeriAlatLain.
  ///
  /// In en, this message translates to:
  /// **'This serial number is registered to another instrument: \"{alat}\" ({pt}), not this worksheet\'s instrument type. It is not used and no new instrument is created. Check the serial number.'**
  String identitasSeriAlatLain(String alat, String pt);

  /// No description provided for @identitasSeriPemilikBeda.
  ///
  /// In en, this message translates to:
  /// **'Owner on the paper: {pemilik}. The registered owner is different; check before using it.'**
  String identitasSeriPemilikBeda(String pemilik);

  /// No description provided for @identitasPtMirip.
  ///
  /// In en, this message translates to:
  /// **'Similar companies exist. Pick an existing one, or create a new company anyway.'**
  String get identitasPtMirip;

  /// No description provided for @identitasPtBaru.
  ///
  /// In en, this message translates to:
  /// **'Create as a new company'**
  String get identitasPtBaru;

  /// No description provided for @identitasPtBaruAkanDidaftarkan.
  ///
  /// In en, this message translates to:
  /// **'A new company will be registered: {nama}'**
  String identitasPtBaruAkanDidaftarkan(String nama);

  /// No description provided for @identitasTanggalKalibrasi.
  ///
  /// In en, this message translates to:
  /// **'Calibration date on the paper: {tanggal}'**
  String identitasTanggalKalibrasi(String tanggal);

  /// No description provided for @identitasTanggalTerima.
  ///
  /// In en, this message translates to:
  /// **'Received date on the paper: {tanggal}'**
  String identitasTanggalTerima(String tanggal);

  /// No description provided for @identitasPakaiTanggal.
  ///
  /// In en, this message translates to:
  /// **'Use this date'**
  String get identitasPakaiTanggal;

  /// No description provided for @identitasLengkapiNanti.
  ///
  /// In en, this message translates to:
  /// **'Range and resolution can be completed later in Instrument master.'**
  String get identitasLengkapiNanti;

  /// No description provided for @identitasBukaAlatBaru.
  ///
  /// In en, this message translates to:
  /// **'Check and create the instrument'**
  String get identitasBukaAlatBaru;

  /// No description provided for @ditahanJudul.
  ///
  /// In en, this message translates to:
  /// **'Issuance on hold'**
  String get ditahanJudul;

  /// No description provided for @ditahanIsi.
  ///
  /// In en, this message translates to:
  /// **'Certificate issuance for this instrument type is on hold, waiting for the Technical Manager. The worksheet can still be filled in and calculated.'**
  String get ditahanIsi;

  /// No description provided for @ditahanRujukan.
  ///
  /// In en, this message translates to:
  /// **'TM reference: {rujukan}'**
  String ditahanRujukan(String rujukan);

  /// No description provided for @ditahanVarian.
  ///
  /// In en, this message translates to:
  /// **'Applies to: {varian}'**
  String ditahanVarian(String varian);

  /// No description provided for @ditahanSelengkapnya.
  ///
  /// In en, this message translates to:
  /// **'Read the full reason'**
  String get ditahanSelengkapnya;

  /// No description provided for @ditahanSetujuTertahan.
  ///
  /// In en, this message translates to:
  /// **'Approve becomes available once the Technical Manager lifts the hold.'**
  String get ditahanSetujuTertahan;

  /// No description provided for @ditahanDialogJudul.
  ///
  /// In en, this message translates to:
  /// **'Certificate issuance is on hold'**
  String get ditahanDialogJudul;

  /// No description provided for @ditahanDialogIsi.
  ///
  /// In en, this message translates to:
  /// **'This certificate cannot be issued yet. The session is still waiting for approval and the certificate number you typed is not used.'**
  String get ditahanDialogIsi;

  /// No description provided for @ditahanDialogAlasan.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get ditahanDialogAlasan;

  /// No description provided for @ditahanDialogTutup.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get ditahanDialogTutup;

  /// No description provided for @crudPenugasanAksiSelesaikan.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get crudPenugasanAksiSelesaikan;

  /// No description provided for @crudPenugasanAksiBukaLagi.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get crudPenugasanAksiBukaLagi;

  /// No description provided for @crudPenugasanSiapDitutup.
  ///
  /// In en, this message translates to:
  /// **'Ready to complete'**
  String get crudPenugasanSiapDitutup;

  /// No description provided for @crudPenugasanSelesaiPada.
  ///
  /// In en, this message translates to:
  /// **'Completed {tanggal}'**
  String crudPenugasanSelesaiPada(String tanggal);

  /// No description provided for @crudPenugasanSelesaiJudul.
  ///
  /// In en, this message translates to:
  /// **'Complete the assignment \"{judul}\"?'**
  String crudPenugasanSelesaiJudul(String judul);

  /// No description provided for @crudPenugasanSelesaiIsi.
  ///
  /// In en, this message translates to:
  /// **'All equipment rows are done. The assignment is marked Completed and its members are notified. Only a super admin can reopen it.'**
  String get crudPenugasanSelesaiIsi;

  /// No description provided for @crudPenugasanSelesaiAksi.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get crudPenugasanSelesaiAksi;

  /// No description provided for @crudPenugasanSelesaiBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Assignment completed.'**
  String get crudPenugasanSelesaiBerhasil;

  /// No description provided for @crudPenugasanSudahSelesai.
  ///
  /// In en, this message translates to:
  /// **'This assignment was already completed.'**
  String get crudPenugasanSudahSelesai;

  /// No description provided for @crudPenugasanBukaLagiJudul.
  ///
  /// In en, this message translates to:
  /// **'Reopen the assignment \"{judul}\"?'**
  String crudPenugasanBukaLagiJudul(String judul);

  /// No description provided for @crudPenugasanBukaLagiIsi.
  ///
  /// In en, this message translates to:
  /// **'The assignment becomes Active again: technicians can report progress and it can be completed again. Reported progress does not change. Members are notified with your reason.'**
  String get crudPenugasanBukaLagiIsi;

  /// No description provided for @crudPenugasanBukaLagiAksi.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get crudPenugasanBukaLagiAksi;

  /// No description provided for @crudPenugasanBukaLagiBerhasil.
  ///
  /// In en, this message translates to:
  /// **'Assignment reopened.'**
  String get crudPenugasanBukaLagiBerhasil;

  /// No description provided for @crudGalatPenugasanBelumTuntas.
  ///
  /// In en, this message translates to:
  /// **'This assignment is only {persen}% complete. Have the technician report progress on every row first, then try again.'**
  String crudGalatPenugasanBelumTuntas(int persen);

  /// No description provided for @crudGalatPenugasanBelumTuntasUmum.
  ///
  /// In en, this message translates to:
  /// **'This assignment is not complete yet. Have the technician report progress on every row first, then try again.'**
  String get crudGalatPenugasanBelumTuntasUmum;

  /// No description provided for @crudGalatPenugasanTidakSelesai.
  ///
  /// In en, this message translates to:
  /// **'This assignment is not marked Completed, so it cannot be reopened. A cancelled assignment is never reopened; create a new one.'**
  String get crudGalatPenugasanTidakSelesai;

  /// No description provided for @perhitSesiTidakAda.
  ///
  /// In en, this message translates to:
  /// **'This session no longer exists on the server. It may have been archived or deleted by an admin.'**
  String get perhitSesiTidakAda;

  /// No description provided for @crudPenugasanSudahAktif.
  ///
  /// In en, this message translates to:
  /// **'This assignment was already reopened.'**
  String get crudPenugasanSudahAktif;

  /// No description provided for @ocrAwanJudul.
  ///
  /// In en, this message translates to:
  /// **'Cloud reading suggestions'**
  String get ocrAwanJudul;

  /// No description provided for @ocrAwanPenjelasan.
  ///
  /// In en, this message translates to:
  /// **'These are suggestions, not results. Compare each number with the paper, then decide one by one.'**
  String get ocrAwanPenjelasan;

  /// No description provided for @ocrAwanSisa.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =0{All suggestions are decided.} =1{1 suggestion is not decided yet.} other{{jumlah} suggestions are not decided yet.}}'**
  String ocrAwanSisa(int jumlah);

  /// No description provided for @ocrAwanSebagian.
  ///
  /// In en, this message translates to:
  /// **'Some cells were not read by the cloud in time.'**
  String get ocrAwanSebagian;

  /// No description provided for @ocrAwanDilewati.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 cell was not read by the cloud. Fill it in yourself or use the reader on the phone.} other{{jumlah} cells were not read by the cloud. Fill them in yourself or use the reader on the phone.}}'**
  String ocrAwanDilewati(int jumlah);

  /// No description provided for @ocrAwanLabelAwan.
  ///
  /// In en, this message translates to:
  /// **'Read by the cloud'**
  String get ocrAwanLabelAwan;

  /// No description provided for @ocrAwanLabelNormal.
  ///
  /// In en, this message translates to:
  /// **'Tidied into a number'**
  String get ocrAwanLabelNormal;

  /// No description provided for @ocrAwanLabelUsulan.
  ///
  /// In en, this message translates to:
  /// **'Suggested number'**
  String get ocrAwanLabelUsulan;

  /// No description provided for @ocrAwanDuaBentukBeda.
  ///
  /// In en, this message translates to:
  /// **'These two forms differ. Choose the one that matches the paper.'**
  String get ocrAwanDuaBentukBeda;

  /// No description provided for @ocrAwanPakai.
  ///
  /// In en, this message translates to:
  /// **'Use suggestion'**
  String get ocrAwanPakai;

  /// No description provided for @ocrAwanUbah.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get ocrAwanUbah;

  /// No description provided for @ocrAwanTolak.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get ocrAwanTolak;

  /// No description provided for @ocrAwanBatalkan.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get ocrAwanBatalkan;

  /// No description provided for @ocrAwanSimpan.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ocrAwanSimpan;

  /// No description provided for @ocrAwanBatal.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ocrAwanBatal;

  /// No description provided for @ocrAwanPerluDicek.
  ///
  /// In en, this message translates to:
  /// **'Needs checking'**
  String get ocrAwanPerluDicek;

  /// No description provided for @ocrAwanDipakai.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get ocrAwanDipakai;

  /// No description provided for @ocrAwanDiubah.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get ocrAwanDiubah;

  /// No description provided for @ocrAwanDitolak.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ocrAwanDitolak;

  /// No description provided for @ocrAwanLabelIsian.
  ///
  /// In en, this message translates to:
  /// **'Number from the paper'**
  String get ocrAwanLabelIsian;

  /// No description provided for @ocrAwanGalatIsian.
  ///
  /// In en, this message translates to:
  /// **'Numbers only, e.g. 4,01'**
  String get ocrAwanGalatIsian;

  /// No description provided for @ocrAwanNilaiPegangan.
  ///
  /// In en, this message translates to:
  /// **'Value: {teks}'**
  String ocrAwanNilaiPegangan(String teks);

  /// No description provided for @ocrAwanJudulTanpaUsulan.
  ///
  /// In en, this message translates to:
  /// **'No suggestion, fill in yourself'**
  String get ocrAwanJudulTanpaUsulan;

  /// No description provided for @ocrAwanTanpaMerah.
  ///
  /// In en, this message translates to:
  /// **'The cloud reading is not used. Fill it in yourself from the paper.'**
  String get ocrAwanTanpaMerah;

  /// No description provided for @ocrAwanTanpaKosong.
  ///
  /// In en, this message translates to:
  /// **'The cloud saw no writing in this cell. It stays empty until you fill it in.'**
  String get ocrAwanTanpaKosong;

  /// No description provided for @ocrAwanTanpaBentukTakDikenal.
  ///
  /// In en, this message translates to:
  /// **'The cloud reading is not a plain number, so it is not offered. Fill it in yourself.'**
  String get ocrAwanTanpaBentukTakDikenal;

  /// No description provided for @ocrAwanTanpaIdentitas.
  ///
  /// In en, this message translates to:
  /// **'Identity fields are not read by the cloud. Fill them in yourself.'**
  String get ocrAwanTanpaIdentitas;

  /// No description provided for @ocrAwanAlasanTeksMeluber.
  ///
  /// In en, this message translates to:
  /// **'The writing runs outside the box and may have been read from the next column.'**
  String get ocrAwanAlasanTeksMeluber;

  /// No description provided for @ocrAwanAlasanDiLuarRentang.
  ///
  /// In en, this message translates to:
  /// **'The number is outside the normal range for this point.'**
  String get ocrAwanAlasanDiLuarRentang;

  /// No description provided for @ocrAwanAlasanMagnitudoMeleset.
  ///
  /// In en, this message translates to:
  /// **'The number is far from the standard value of this point.'**
  String get ocrAwanAlasanMagnitudoMeleset;

  /// No description provided for @ocrAwanAlasanAdaKoreksiKarakter.
  ///
  /// In en, this message translates to:
  /// **'A letter was guessed to be a digit.'**
  String get ocrAwanAlasanAdaKoreksiKarakter;

  /// No description provided for @ocrAwanAlasanDesimalKebanyakan.
  ///
  /// In en, this message translates to:
  /// **'It has more decimals than the instrument resolution.'**
  String get ocrAwanAlasanDesimalKebanyakan;

  /// No description provided for @ocrAwanAlasanBukanKelipatanResolusi.
  ///
  /// In en, this message translates to:
  /// **'This number cannot come from an instrument with this resolution.'**
  String get ocrAwanAlasanBukanKelipatanResolusi;

  /// No description provided for @ocrAwanAlasanJauhDariRepeatLain.
  ///
  /// In en, this message translates to:
  /// **'The number differs a lot from the other Repeats in this row.'**
  String get ocrAwanAlasanJauhDariRepeatLain;

  /// No description provided for @ocrAwanAlasanSebarRepeatTidakDiuji.
  ///
  /// In en, this message translates to:
  /// **'Too few Repeats were read to compare.'**
  String get ocrAwanAlasanSebarRepeatTidakDiuji;

  /// No description provided for @ocrAwanAlasanTerlaluBanyakSubstitusi.
  ///
  /// In en, this message translates to:
  /// **'Too many letters had to be guessed.'**
  String get ocrAwanAlasanTerlaluBanyakSubstitusi;

  /// No description provided for @ocrAwanAlasanKarakterDiLuarWhitelist.
  ///
  /// In en, this message translates to:
  /// **'There is a character that is not a digit, so the reading is rejected.'**
  String get ocrAwanAlasanKarakterDiLuarWhitelist;

  /// No description provided for @ocrAwanAlasanSpasiDiDalamAngka.
  ///
  /// In en, this message translates to:
  /// **'There is a space inside the number.'**
  String get ocrAwanAlasanSpasiDiDalamAngka;

  /// No description provided for @ocrAwanAlasanPemisahRibuan.
  ///
  /// In en, this message translates to:
  /// **'There is a thousands separator (e.g. 1.234,56). It is not removed automatically.'**
  String get ocrAwanAlasanPemisahRibuan;

  /// No description provided for @ocrAwanAlasanBentukAngkaTidakWajar.
  ///
  /// In en, this message translates to:
  /// **'The shape of the number does not make sense.'**
  String get ocrAwanAlasanBentukAngkaTidakWajar;

  /// No description provided for @ocrAwanAlasanDigitKebanyakan.
  ///
  /// In en, this message translates to:
  /// **'It has too many digits for this column.'**
  String get ocrAwanAlasanDigitKebanyakan;

  /// No description provided for @ocrAwanAlasanPemisahDesimalTidakWajar.
  ///
  /// In en, this message translates to:
  /// **'The comma or dot is in an odd place.'**
  String get ocrAwanAlasanPemisahDesimalTidakWajar;

  /// No description provided for @ocrAwanAlasanDesimalAmbigu.
  ///
  /// In en, this message translates to:
  /// **'It is unclear whether the dot is a decimal comma or a thousands separator.'**
  String get ocrAwanAlasanDesimalAmbigu;

  /// No description provided for @ocrAwanAlasanMinusDiTengah.
  ///
  /// In en, this message translates to:
  /// **'There is a minus sign inside the number.'**
  String get ocrAwanAlasanMinusDiTengah;

  /// No description provided for @ocrAwanAlasanMinusTidakDiizinkan.
  ///
  /// In en, this message translates to:
  /// **'This column must not be negative.'**
  String get ocrAwanAlasanMinusTidakDiizinkan;

  /// No description provided for @ocrAwanAlasanTakDikenal.
  ///
  /// In en, this message translates to:
  /// **'The server sent a note this app does not know yet. Check it against the paper.'**
  String get ocrAwanAlasanTakDikenal;

  /// No description provided for @ocrAwanMinta.
  ///
  /// In en, this message translates to:
  /// **'Ask for cloud suggestions'**
  String get ocrAwanMinta;

  /// No description provided for @ocrAwanMeminta.
  ///
  /// In en, this message translates to:
  /// **'Asking for cloud suggestions ({selesai} of {total})...'**
  String ocrAwanMeminta(int selesai, int total);

  /// No description provided for @ocrAwanKeterangan.
  ///
  /// In en, this message translates to:
  /// **'Only image crops of number cells are sent to the cloud service, not the whole photo and not identity fields. The result is only a suggestion; the technician still decides each cell.'**
  String get ocrAwanKeterangan;

  /// No description provided for @ocrAwanTertahanDiHp.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 crop was not sent because its size is out of range. Fill it in yourself or use the reader on the phone.} other{{jumlah} crops were not sent because their size is out of range. Fill them in yourself or use the reader on the phone.}}'**
  String ocrAwanTertahanDiHp(int jumlah);

  /// No description provided for @ocrAwanBelumTerkirim.
  ///
  /// In en, this message translates to:
  /// **'{jumlah, plural, =1{1 cell was not sent in time. Fill it in yourself or use the reader on the phone.} other{{jumlah} cells were not sent in time. Fill them in yourself or use the reader on the phone.}}'**
  String ocrAwanBelumTerkirim(int jumlah);

  /// No description provided for @ocrAwanGagalTidakAdaSel.
  ///
  /// In en, this message translates to:
  /// **'No cell needs to be sent to the cloud.'**
  String get ocrAwanGagalTidakAdaSel;

  /// No description provided for @ocrAwanGagalFiturMati.
  ///
  /// In en, this message translates to:
  /// **'Cloud reading is switched off by an admin. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalFiturMati;

  /// No description provided for @ocrAwanGagalAwanBelumSiap.
  ///
  /// In en, this message translates to:
  /// **'Cloud reading is not active on the server yet. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalAwanBelumSiap;

  /// No description provided for @ocrAwanGagalJatahHabis.
  ///
  /// In en, this message translates to:
  /// **'The cloud reading quota for this sheet is used up. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalJatahHabis;

  /// No description provided for @ocrAwanGagalTerlaluSering.
  ///
  /// In en, this message translates to:
  /// **'Cloud reading was requested too often. Try again later, or continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalTerlaluSering;

  /// No description provided for @ocrAwanGagalAwanGagal.
  ///
  /// In en, this message translates to:
  /// **'The cloud could not read these crops. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalAwanGagal;

  /// No description provided for @ocrAwanGagalDitolakServer.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept these crops. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalDitolakServer;

  /// No description provided for @ocrAwanGagalAkses.
  ///
  /// In en, this message translates to:
  /// **'This account may not use cloud reading. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalAkses;

  /// No description provided for @ocrAwanGagalJaringan.
  ///
  /// In en, this message translates to:
  /// **'There is no network or the connection dropped. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalJaringan;

  /// No description provided for @ocrAwanGagalLainnya.
  ///
  /// In en, this message translates to:
  /// **'Cloud reading is not available right now. Continue with the reader on the phone or fill in yourself.'**
  String get ocrAwanGagalLainnya;

  /// No description provided for @lkAsliStatusJudul.
  ///
  /// In en, this message translates to:
  /// **'Photo result: {tabel}, point {titik}'**
  String lkAsliStatusJudul(String tabel, String titik);

  /// No description provided for @lkAsliStatusPetunjuk.
  ///
  /// In en, this message translates to:
  /// **'Every number from the photo is a suggestion. Tap a cell to confirm it or type it.'**
  String get lkAsliStatusPetunjuk;

  /// No description provided for @lkAsliStatusCadanganGrid.
  ///
  /// In en, this message translates to:
  /// **'The printed text of the form was hard to read. Cell positions come from the table lines, so check every number one by one.'**
  String get lkAsliStatusCadanganGrid;

  /// No description provided for @lkAsliStatusUlang.
  ///
  /// In en, this message translates to:
  /// **'Repeat {n}'**
  String lkAsliStatusUlang(int n);

  /// No description provided for @lkAsliStatusLihat.
  ///
  /// In en, this message translates to:
  /// **'View status'**
  String get lkAsliStatusLihat;

  /// No description provided for @lkAsliStatusTerbaca.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get lkAsliStatusTerbaca;

  /// No description provided for @lkAsliStatusPerluDicek.
  ///
  /// In en, this message translates to:
  /// **'Needs checking'**
  String get lkAsliStatusPerluDicek;

  /// No description provided for @lkAsliStatusTakTerbaca.
  ///
  /// In en, this message translates to:
  /// **'Not readable'**
  String get lkAsliStatusTakTerbaca;

  /// No description provided for @lkAsliStatusKosong.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get lkAsliStatusKosong;

  /// No description provided for @lkAsliAlasanTidakAdaTulisan.
  ///
  /// In en, this message translates to:
  /// **'no writing'**
  String get lkAsliAlasanTidakAdaTulisan;

  /// No description provided for @lkAsliAlasanCoretan.
  ///
  /// In en, this message translates to:
  /// **'struck through'**
  String get lkAsliAlasanCoretan;

  /// No description provided for @lkAsliAlasanTintaTanpaBacaan.
  ///
  /// In en, this message translates to:
  /// **'ink, not readable'**
  String get lkAsliAlasanTintaTanpaBacaan;

  /// No description provided for @lkAsliAlasanKeyakinanRendah.
  ///
  /// In en, this message translates to:
  /// **'low confidence'**
  String get lkAsliAlasanKeyakinanRendah;

  /// No description provided for @lkAsliAlasanBukanAngka.
  ///
  /// In en, this message translates to:
  /// **'not a number'**
  String get lkAsliAlasanBukanAngka;

  /// No description provided for @lkAsliAlasanDiLuarKotak.
  ///
  /// In en, this message translates to:
  /// **'outside the box'**
  String get lkAsliAlasanDiLuarKotak;

  /// No description provided for @lkAsliAlasanFormatTidakCocok.
  ///
  /// In en, this message translates to:
  /// **'decimals do not match'**
  String get lkAsliAlasanFormatTidakCocok;

  /// No description provided for @lkAsliAlasanDiLuarPita.
  ///
  /// In en, this message translates to:
  /// **'out of range'**
  String get lkAsliAlasanDiLuarPita;

  /// No description provided for @lkAsliAlasanAturanFormulir.
  ///
  /// In en, this message translates to:
  /// **'form rule'**
  String get lkAsliAlasanAturanFormulir;

  /// No description provided for @lkAsliAlasanGeometriCadangan.
  ///
  /// In en, this message translates to:
  /// **'position from table lines'**
  String get lkAsliAlasanGeometriCadangan;

  /// No description provided for @lkAsliIsianSuhuAwal.
  ///
  /// In en, this message translates to:
  /// **'Temp. start'**
  String get lkAsliIsianSuhuAwal;

  /// No description provided for @lkAsliIsianKelembabanAwal.
  ///
  /// In en, this message translates to:
  /// **'RH start'**
  String get lkAsliIsianKelembabanAwal;

  /// No description provided for @lkAsliIsianSuhuAkhir.
  ///
  /// In en, this message translates to:
  /// **'Temp. end'**
  String get lkAsliIsianSuhuAkhir;

  /// No description provided for @lkAsliIsianKelembabanAkhir.
  ///
  /// In en, this message translates to:
  /// **'RH end'**
  String get lkAsliIsianKelembabanAkhir;

  /// No description provided for @cekTandaYakin.
  ///
  /// In en, this message translates to:
  /// **'Read clearly'**
  String get cekTandaYakin;

  /// No description provided for @cekSemuaBenar.
  ///
  /// In en, this message translates to:
  /// **'All correct ({jumlah})'**
  String cekSemuaBenar(int jumlah);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

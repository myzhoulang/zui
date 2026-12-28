import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'z_localizations_en.dart';
import 'z_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ZLocalizations
/// returned by `ZLocalizations.of(context)`.
///
/// Applications need to include `ZLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/z_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ZLocalizations.localizationsDelegates,
///   supportedLocales: ZLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ZLocalizations.supportedLocales
/// property.
abstract class ZLocalizations {
  ZLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ZLocalizations? of(BuildContext context) {
    return Localizations.of<ZLocalizations>(context, ZLocalizations);
  }

  static const LocalizationsDelegate<ZLocalizations> delegate =
      _ZLocalizationsDelegate();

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
    Locale('zh')
  ];

  /// No description provided for @actionBack.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get actionBack;

  /// No description provided for @actionCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get actionCancel;

  /// No description provided for @actionClear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get actionClear;

  /// No description provided for @actionClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get actionClose;

  /// No description provided for @actionConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get actionConfirm;

  /// No description provided for @actionSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get actionSearch;

  /// No description provided for @apiData.
  ///
  /// In zh, this message translates to:
  /// **'mock 数据返回成功'**
  String get apiData;

  /// No description provided for @apiError.
  ///
  /// In zh, this message translates to:
  /// **'mock 接口错误'**
  String get apiError;

  /// No description provided for @apiLoad.
  ///
  /// In zh, this message translates to:
  /// **'加载成功'**
  String get apiLoad;

  /// No description provided for @apiLoadError.
  ///
  /// In zh, this message translates to:
  /// **'加载失败'**
  String get apiLoadError;

  /// No description provided for @apiLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中…'**
  String get apiLoading;

  /// No description provided for @apiSection.
  ///
  /// In zh, this message translates to:
  /// **'接口三态（mock）'**
  String get apiSection;

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'商旅脚手架'**
  String get appTitle;

  /// No description provided for @approvalApprove.
  ///
  /// In zh, this message translates to:
  /// **'同意'**
  String get approvalApprove;

  /// No description provided for @approvalCorporatePay.
  ///
  /// In zh, this message translates to:
  /// **'企业支付'**
  String get approvalCorporatePay;

  /// No description provided for @approvalPersonalPay.
  ///
  /// In zh, this message translates to:
  /// **'个人补差'**
  String get approvalPersonalPay;

  /// No description provided for @approvalReject.
  ///
  /// In zh, this message translates to:
  /// **'驳回'**
  String get approvalReject;

  /// No description provided for @backTopSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'返回顶部'**
  String get backTopSemanticLabel;

  /// No description provided for @bannerWarning.
  ///
  /// In zh, this message translates to:
  /// **'受台风影响，部分列车停运'**
  String get bannerWarning;

  /// No description provided for @buttonPrimary.
  ///
  /// In zh, this message translates to:
  /// **'主按钮'**
  String get buttonPrimary;

  /// No description provided for @buttonSecondary.
  ///
  /// In zh, this message translates to:
  /// **'次按钮'**
  String get buttonSecondary;

  /// No description provided for @calendarEnd.
  ///
  /// In zh, this message translates to:
  /// **'结束'**
  String get calendarEnd;

  /// No description provided for @calendarRangeSelectPrompt.
  ///
  /// In zh, this message translates to:
  /// **'请选择日期范围'**
  String get calendarRangeSelectPrompt;

  /// No description provided for @calendarSelectDate.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get calendarSelectDate;

  /// No description provided for @calendarStart.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get calendarStart;

  /// No description provided for @calendarToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get calendarToday;

  /// No description provided for @calendarWeekdays.
  ///
  /// In zh, this message translates to:
  /// **'日,一,二,三,四,五,六'**
  String get calendarWeekdays;

  /// No description provided for @capabilityIm.
  ///
  /// In zh, this message translates to:
  /// **'IM'**
  String get capabilityIm;

  /// No description provided for @capabilityMap.
  ///
  /// In zh, this message translates to:
  /// **'地图'**
  String get capabilityMap;

  /// No description provided for @capabilityPayment.
  ///
  /// In zh, this message translates to:
  /// **'支付'**
  String get capabilityPayment;

  /// No description provided for @capabilitySection.
  ///
  /// In zh, this message translates to:
  /// **'平台能力预留'**
  String get capabilitySection;

  /// No description provided for @capabilityUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'未接入'**
  String get capabilityUnavailable;

  /// No description provided for @cascaderLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'加载失败，点击重试'**
  String get cascaderLoadFailed;

  /// No description provided for @cascaderPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'请选择'**
  String get cascaderPlaceholder;

  /// No description provided for @cascaderSelectTitle.
  ///
  /// In zh, this message translates to:
  /// **'请选择'**
  String get cascaderSelectTitle;

  /// No description provided for @chipCompliant.
  ///
  /// In zh, this message translates to:
  /// **'差规标准'**
  String get chipCompliant;

  /// No description provided for @chipSelected.
  ///
  /// In zh, this message translates to:
  /// **'商旅精选'**
  String get chipSelected;

  /// No description provided for @cityPickerCurrentLocation.
  ///
  /// In zh, this message translates to:
  /// **'当前定位'**
  String get cityPickerCurrentLocation;

  /// No description provided for @cityPickerDomestic.
  ///
  /// In zh, this message translates to:
  /// **'国内'**
  String get cityPickerDomestic;

  /// No description provided for @cityPickerHotCities.
  ///
  /// In zh, this message translates to:
  /// **'热门城市'**
  String get cityPickerHotCities;

  /// No description provided for @cityPickerInternational.
  ///
  /// In zh, this message translates to:
  /// **'海外/港澳台'**
  String get cityPickerInternational;

  /// No description provided for @cityPickerLocateFailed.
  ///
  /// In zh, this message translates to:
  /// **'定位失败，点击重试'**
  String get cityPickerLocateFailed;

  /// No description provided for @cityPickerLocating.
  ///
  /// In zh, this message translates to:
  /// **'定位中…'**
  String get cityPickerLocating;

  /// No description provided for @cityPickerRecentCities.
  ///
  /// In zh, this message translates to:
  /// **'历史访问'**
  String get cityPickerRecentCities;

  /// No description provided for @cityPickerSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索城市或机场代码'**
  String get cityPickerSearchHint;

  /// No description provided for @cityPickerTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择城市'**
  String get cityPickerTitle;

  /// No description provided for @collapseCollapsed.
  ///
  /// In zh, this message translates to:
  /// **'已收起'**
  String get collapseCollapsed;

  /// No description provided for @collapseExpanded.
  ///
  /// In zh, this message translates to:
  /// **'已展开'**
  String get collapseExpanded;

  /// No description provided for @componentSection.
  ///
  /// In zh, this message translates to:
  /// **'组件层演示'**
  String get componentSection;

  /// No description provided for @deepLinkNone.
  ///
  /// In zh, this message translates to:
  /// **'无（从短信链接打开后在此显示目标）'**
  String get deepLinkNone;

  /// No description provided for @deepLinkSection.
  ///
  /// In zh, this message translates to:
  /// **'深链落点'**
  String get deepLinkSection;

  /// No description provided for @demoTitle.
  ///
  /// In zh, this message translates to:
  /// **'基础架构演示'**
  String get demoTitle;

  /// No description provided for @dropdownMenuClose.
  ///
  /// In zh, this message translates to:
  /// **'收起菜单'**
  String get dropdownMenuClose;

  /// No description provided for @dropdownMenuReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get dropdownMenuReset;

  /// No description provided for @emptyDefaultTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get emptyDefaultTitle;

  /// No description provided for @emptyNetworkTitle.
  ///
  /// In zh, this message translates to:
  /// **'网络连接异常'**
  String get emptyNetworkTitle;

  /// No description provided for @emptyRetry.
  ///
  /// In zh, this message translates to:
  /// **'重新加载'**
  String get emptyRetry;

  /// No description provided for @emptySearchTitle.
  ///
  /// In zh, this message translates to:
  /// **'未找到相关内容'**
  String get emptySearchTitle;

  /// No description provided for @fieldRequired.
  ///
  /// In zh, this message translates to:
  /// **'必填'**
  String get fieldRequired;

  /// No description provided for @floatingPanelDragHandleSemantic.
  ///
  /// In zh, this message translates to:
  /// **'拖拽调整面板高度'**
  String get floatingPanelDragHandleSemantic;

  /// No description provided for @imageLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片加载失败'**
  String get imageLoadFailed;

  /// No description provided for @imagePreviewSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'图片预览'**
  String get imagePreviewSemanticLabel;

  /// No description provided for @inputHidePassword.
  ///
  /// In zh, this message translates to:
  /// **'隐藏密码'**
  String get inputHidePassword;

  /// No description provided for @inputShowPassword.
  ///
  /// In zh, this message translates to:
  /// **'显示密码'**
  String get inputShowPassword;

  /// No description provided for @journeyDirect.
  ///
  /// In zh, this message translates to:
  /// **'直达'**
  String get journeyDirect;

  /// No description provided for @keyboardClose.
  ///
  /// In zh, this message translates to:
  /// **'收起键盘'**
  String get keyboardClose;

  /// No description provided for @keyboardDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get keyboardDelete;

  /// No description provided for @keyboardSecurityTitle.
  ///
  /// In zh, this message translates to:
  /// **'安全数字键盘'**
  String get keyboardSecurityTitle;

  /// No description provided for @loadMoreError.
  ///
  /// In zh, this message translates to:
  /// **'加载失败，点击重试'**
  String get loadMoreError;

  /// No description provided for @loadMoreIdle.
  ///
  /// In zh, this message translates to:
  /// **'上拉加载更多'**
  String get loadMoreIdle;

  /// No description provided for @loadMoreLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中…'**
  String get loadMoreLoading;

  /// No description provided for @loadMoreNoMore.
  ///
  /// In zh, this message translates to:
  /// **'没有更多了'**
  String get loadMoreNoMore;

  /// No description provided for @localeSection.
  ///
  /// In zh, this message translates to:
  /// **'语言切换'**
  String get localeSection;

  /// No description provided for @loginButton.
  ///
  /// In zh, this message translates to:
  /// **'模拟登录'**
  String get loginButton;

  /// No description provided for @loginTitle.
  ///
  /// In zh, this message translates to:
  /// **'登录（占位）'**
  String get loginTitle;

  /// No description provided for @passcodeSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'密码或验证码输入框'**
  String get passcodeSemanticLabel;

  /// No description provided for @pickerDayUnit.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get pickerDayUnit;

  /// No description provided for @pickerHourUnit.
  ///
  /// In zh, this message translates to:
  /// **'时'**
  String get pickerHourUnit;

  /// No description provided for @pickerMinuteUnit.
  ///
  /// In zh, this message translates to:
  /// **'分'**
  String get pickerMinuteUnit;

  /// No description provided for @pickerMonthUnit.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get pickerMonthUnit;

  /// No description provided for @pickerSelectDate.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get pickerSelectDate;

  /// No description provided for @pickerSelectDateTime.
  ///
  /// In zh, this message translates to:
  /// **'选择日期时间'**
  String get pickerSelectDateTime;

  /// No description provided for @pickerSelectPrompt.
  ///
  /// In zh, this message translates to:
  /// **'请选择'**
  String get pickerSelectPrompt;

  /// No description provided for @pickerSelectTime.
  ///
  /// In zh, this message translates to:
  /// **'选择时间'**
  String get pickerSelectTime;

  /// No description provided for @pickerSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'滚轮选择器'**
  String get pickerSemanticLabel;

  /// No description provided for @pickerYearUnit.
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get pickerYearUnit;

  /// No description provided for @priceBreakdownCorporate.
  ///
  /// In zh, this message translates to:
  /// **'企业账户支付'**
  String get priceBreakdownCorporate;

  /// No description provided for @priceBreakdownPersonal.
  ///
  /// In zh, this message translates to:
  /// **'个人超标自付'**
  String get priceBreakdownPersonal;

  /// No description provided for @priceBreakdownTitle.
  ///
  /// In zh, this message translates to:
  /// **'价格明细'**
  String get priceBreakdownTitle;

  /// No description provided for @priceBreakdownTotal.
  ///
  /// In zh, this message translates to:
  /// **'应付总额'**
  String get priceBreakdownTotal;

  /// No description provided for @privacyAgree.
  ///
  /// In zh, this message translates to:
  /// **'同意并继续'**
  String get privacyAgree;

  /// No description provided for @privacyDisagree.
  ///
  /// In zh, this message translates to:
  /// **'暂不同意'**
  String get privacyDisagree;

  /// No description provided for @privacyTitle.
  ///
  /// In zh, this message translates to:
  /// **'服务协议与隐私保护提示'**
  String get privacyTitle;

  /// No description provided for @pullRefreshError.
  ///
  /// In zh, this message translates to:
  /// **'刷新失败'**
  String get pullRefreshError;

  /// No description provided for @pullRefreshLoading.
  ///
  /// In zh, this message translates to:
  /// **'刷新中…'**
  String get pullRefreshLoading;

  /// No description provided for @pullRefreshLoosing.
  ///
  /// In zh, this message translates to:
  /// **'释放即可刷新…'**
  String get pullRefreshLoosing;

  /// No description provided for @pullRefreshPulling.
  ///
  /// In zh, this message translates to:
  /// **'下拉即可刷新…'**
  String get pullRefreshPulling;

  /// No description provided for @pullRefreshSuccess.
  ///
  /// In zh, this message translates to:
  /// **'刷新成功'**
  String get pullRefreshSuccess;

  /// No description provided for @rateSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'评分'**
  String get rateSemanticLabel;

  /// No description provided for @rateStarsValue.
  ///
  /// In zh, this message translates to:
  /// **'{value} 星'**
  String rateStarsValue(String value);

  /// No description provided for @searchPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'请输入搜索关键词'**
  String get searchPlaceholder;

  /// No description provided for @sliderEndLabel.
  ///
  /// In zh, this message translates to:
  /// **'范围上限'**
  String get sliderEndLabel;

  /// No description provided for @sliderSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'滑块'**
  String get sliderSemanticLabel;

  /// No description provided for @sliderStartLabel.
  ///
  /// In zh, this message translates to:
  /// **'范围下限'**
  String get sliderStartLabel;

  /// No description provided for @stepperDecrease.
  ///
  /// In zh, this message translates to:
  /// **'减少'**
  String get stepperDecrease;

  /// No description provided for @stepperIncrease.
  ///
  /// In zh, this message translates to:
  /// **'增加'**
  String get stepperIncrease;

  /// No description provided for @stepperSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'步进器'**
  String get stepperSemanticLabel;

  /// No description provided for @tagCorp.
  ///
  /// In zh, this message translates to:
  /// **'因公'**
  String get tagCorp;

  /// No description provided for @tagDanger.
  ///
  /// In zh, this message translates to:
  /// **'不合规'**
  String get tagDanger;

  /// No description provided for @tagSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已通过'**
  String get tagSuccess;

  /// No description provided for @tagWarning.
  ///
  /// In zh, this message translates to:
  /// **'待审批'**
  String get tagWarning;

  /// No description provided for @textEllipsisCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get textEllipsisCollapse;

  /// No description provided for @textEllipsisExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开'**
  String get textEllipsisExpand;

  /// No description provided for @themeSection.
  ///
  /// In zh, this message translates to:
  /// **'主题切换'**
  String get themeSection;

  /// No description provided for @travelBusinessTrip.
  ///
  /// In zh, this message translates to:
  /// **'因公出行'**
  String get travelBusinessTrip;

  /// No description provided for @travelPersonalTrip.
  ///
  /// In zh, this message translates to:
  /// **'因私出行'**
  String get travelPersonalTrip;

  /// No description provided for @travelSearchAction.
  ///
  /// In zh, this message translates to:
  /// **'立即查询'**
  String get travelSearchAction;

  /// No description provided for @travelSwapSemantic.
  ///
  /// In zh, this message translates to:
  /// **'交换出发地与目的地'**
  String get travelSwapSemantic;

  /// No description provided for @uploaderAdd.
  ///
  /// In zh, this message translates to:
  /// **'上传'**
  String get uploaderAdd;

  /// No description provided for @uploaderDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除附件'**
  String get uploaderDelete;

  /// No description provided for @uploaderFailed.
  ///
  /// In zh, this message translates to:
  /// **'上传失败'**
  String get uploaderFailed;

  /// No description provided for @uploaderRetry.
  ///
  /// In zh, this message translates to:
  /// **'点击重试'**
  String get uploaderRetry;

  /// No description provided for @uploaderSemanticLabel.
  ///
  /// In zh, this message translates to:
  /// **'文件上传'**
  String get uploaderSemanticLabel;

  /// No description provided for @uploaderUploading.
  ///
  /// In zh, this message translates to:
  /// **'上传中'**
  String get uploaderUploading;
}

class _ZLocalizationsDelegate extends LocalizationsDelegate<ZLocalizations> {
  const _ZLocalizationsDelegate();

  @override
  Future<ZLocalizations> load(Locale locale) {
    return SynchronousFuture<ZLocalizations>(lookupZLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_ZLocalizationsDelegate old) => false;
}

ZLocalizations lookupZLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ZLocalizationsEn();
    case 'zh':
      return ZLocalizationsZh();
  }

  throw FlutterError(
      'ZLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

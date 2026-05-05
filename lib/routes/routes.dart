import 'package:get/get.dart';
import 'package:multisafety/bindings/save_form_data_bindings.dart';
import 'package:multisafety/routes/routes_string.dart';
import 'package:multisafety/views/app_infor.dart';
import 'package:multisafety/views/form_page.dart';
import 'package:multisafety/views/home_page/home_page.dart';
import 'package:multisafety/views/login_view.dart';
import 'package:multisafety/views/module_page.dart';
import 'package:multisafety/views/profile_page.dart';
import 'package:multisafety/views/reporting_page.dart';
import 'package:multisafety/views/safety_training.dart';
import 'package:multisafety/views/saved_form_data/saved_form_data.dart';
import 'package:multisafety/views/user_details.dart';
import 'package:multisafety/views/user_details_list_view.dart';

class AppRoutes {
  static final routes = [
    GetPage(name: Routes.loginPage, page: () => LoginPage()),
    GetPage(name: Routes.homePage, page: () => HomePage()),
    GetPage(name: Routes.profilePage, page: () => ProfilePage()),
    GetPage(
      name: Routes.formPage,
      page: () => FormPage(),
      binding: SavedFormDataBindings(),
    ),
    GetPage(name: Routes.modulePage, page: () => DynamicModulePage()),
    GetPage(name: Routes.safetyTraining, page: () => SafetyTraining()),
    GetPage(name: Routes.reportPage, page: () => ReportingPage()),
    GetPage(name: Routes.userDetailsDataPage, page: () => USerDetailsData()),
    GetPage(
      name: Routes.savedFormData,
      page: () => SavedFormData(),
      binding: SavedFormDataBindings(),
    ),
    GetPage(
      name: Routes.userDetailsListView,
      page: () => UserDetailsListView(),
    ),
    GetPage(name: Routes.packageInfoPage, page: () => PackageInfoPage()),
  ];
}

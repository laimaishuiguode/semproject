import 'package:get/get.dart';

import 'package:cleaner_management/pages/cleaning_activity/update_status.dart';
import 'package:cleaner_management/pages/dashboard/cleaner_dashboard.dart';
import 'package:cleaner_management/pages/tabs.dart';
import 'package:cleaner_management/pages/dashboard/owner_dashboard.dart';
import 'package:cleaner_management/pages/cleaning_activity/track_status.dart';

class AppPage {
  static final routes = [
    GetPage(name: "/", page: () => const Tabs()),
    GetPage(name: "/updatestatus", page: () => UpdateStatusPage()),
    GetPage(name: "/cleanerdashboard", page: () => CleanerDashboardPage()),
    GetPage(name: "/ownerdashboard", page: () => const OwnerDashboardPage()),
    GetPage(name: "/trackstatus", page: () => const TrackStatusPage()),
    // add more routes here
  ];
}

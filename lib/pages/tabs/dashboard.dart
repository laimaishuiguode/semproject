import 'package:flutter/material.dart';
import 'package:get/get.dart';

// import '../dashboard/cleaner_dashboard.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/user_provider.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<UserProvider>(builder: (userProvider) {
      if (userProvider.userLogin.role == "cleaner") {
        return _CleanerSummary(cleanerId: userProvider.userLogin.id);
      }
      return _OwnerSummary(ownerId: userProvider.userLogin.id);
    });
  }
}

class _CleanerSummary extends StatelessWidget {
  final String cleanerId;

  _CleanerSummary({super.key, required this.cleanerId});

  @override
  Widget build(BuildContext context) {
    final DashboardProvider dashboardProvider = Get.find<DashboardProvider>();

    // Fetch data when the widget is built
    dashboardProvider.getBookingSummary(cleanerId, null);

    return Center(
      // child: CleanerDashboardPage(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            child: Text(
              "Last 7 Days",
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Container(
              height: 100,
              padding: EdgeInsets.all(8.0),
              margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
              decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(5.0)),
              child: Column(
                children: [
                  Text("Total Cleaned House",
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Divider(),
                  Obx(() => Text(
                        '${dashboardProvider.totalBookings.value} units',
                        style: TextStyle(fontSize: 20),
                      )),
                ],
              )),
          Container(
              height: 100,
              padding: EdgeInsets.all(8.0),
              margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
              decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(5.0)),
              child: Column(
                children: [
                  Text("Total Earning",
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Divider(),
                  Obx(() => Text(
                        'RM ${dashboardProvider.totalPayments.value.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 20),
                      )),
                ],
              )),
          SizedBox(
            height: 40,
            width: 300,
            child: ElevatedButton.icon(
              icon: Icon(Icons.chevron_right_outlined),
              onPressed: () {
                Get.toNamed("/cleanerdashboard", arguments: {
                  "title": "I am cleaner dashboard",
                  "cleanerId": cleanerId
                });
              },
              label: Text("View more ..."),
              iconAlignment: IconAlignment.end,
            ),
          ),
          SizedBox(
            height: 50,
          )
        ],
      ),
    );
  }
}

class _OwnerSummary extends StatelessWidget {
  final String ownerId;

  _OwnerSummary({super.key, required this.ownerId});

  @override
  Widget build(BuildContext context) {
    final DashboardProvider dashboardProvider = Get.find<DashboardProvider>();

    // Fetch data when the widget is built
    dashboardProvider.getBookingSummary(null, ownerId);

    return Center(
      // child: CleanerDashboardPage(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Row(
              children: [
                // Decorative Line
                Expanded(
                  child: Divider(
                    color: Colors.grey[400],
                    thickness: 1.5,
                    endIndent: 10.0,
                  ),
                ),
                // Title Text with Styling
                Text(
                  "Last 7 Days",
                  style: TextStyle(
                    fontSize: 22.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                    letterSpacing: 1.5,
                  ),
                ),
                // Decorative Line
                Expanded(
                  child: Divider(
                    color: Colors.grey[400],
                    thickness: 1.5,
                    indent: 10.0,
                  ),
                ),
              ],
            ),
          ),
          Container(
              height: 100,
              padding: EdgeInsets.all(8.0),
              margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
              decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(5.0)),
              child: Column(
                children: [
                  Text("Total Cleaned House",
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Divider(),
                  Obx(() => Text(
                        '${dashboardProvider.totalBookings.value} units',
                        style: TextStyle(fontSize: 20),
                      )),
                ],
              )),
          Container(
              height: 100,
              padding: EdgeInsets.all(8.0),
              margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
              decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(5.0)),
              child: Column(
                children: [
                  Text("Total Payment",
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Divider(),
                  Obx(() => Text(
                        'RM ${dashboardProvider.totalPayments.value.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 20),
                      )),
                ],
              )),
          SizedBox(
            height: 40,
            width: 300,
            child: ElevatedButton.icon(
              icon: Icon(Icons.chevron_right_outlined),
              onPressed: () {
                Get.toNamed("/ownerdashboard", arguments: {
                  "title": "I am owner dashboard",
                  "ownerId": ownerId
                });
              },
              label: Text("View more ..."),
              iconAlignment: IconAlignment.end,
            ),
          ),
          SizedBox(
            height: 50,
          )
        ],
      ),
    );
  }
}

/* class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

// ONLY Display last 7 days bcoz easier to implement
class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    return Center(
      // child: CleanerDashboardPage(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton(onPressed: () {}, child: Text("Past 7 days")),
            ],
          ),
          Container(
              height: 100,
              padding: EdgeInsets.all(8.0),
              margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
              decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(5.0)),
              child: Column(
                children: [
                  Text("Total Cleaned House",
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Divider(),
                  Text("xxx units", style: TextStyle(fontSize: 18)),
                ],
              )),
          Container(
              height: 100,
              padding: EdgeInsets.all(8.0),
              margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
              decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(5.0)),
              child: Column(
                children: [
                  Text("Total Earning",
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Divider(),
                  Text("RM xxxx.xx", style: TextStyle(fontSize: 18)),
                ],
              )),
          SizedBox(
            height: 40,
            width: 300,
            child: ElevatedButton.icon(
              icon: Icon(Icons.chevron_right_outlined),
              onPressed: () {
                Get.toNamed("/cleanerdashboard",
                    arguments: {"title": "I am cleaner dashboard", "id": 1});
              },
              label: Text("View more ..."),
              iconAlignment: IconAlignment.end,
            ),
          ),
          SizedBox(
            height: 50,
          )
        ],
      ),
    );

    /* Center(
      child: Column(
        children: [
          const Text('Dashboard Page'),
          const SizedBox(height: 20),
          ElevatedButton(
              onPressed: () {
                Get.toNamed("/cleanerdashboard",
                    arguments: {"title": "I am cleaner dashboard", "id": 1});
              },
              child: const Text("Cleaner dashboard"))
        ],
      ),
    ); */
  }
} */

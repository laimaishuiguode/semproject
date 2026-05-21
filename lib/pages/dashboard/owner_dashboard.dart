import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../providers/dashboard_provider.dart';

class OwnerDashboardPage extends StatelessWidget {
  const OwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardProvider dashboardProvider = Get.find<DashboardProvider>();
    String ownerId = Get.arguments["ownerId"];

    dashboardProvider.fetchCompletedActivities(ownerId);

    return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Owner Dashboard",
            style: TextStyle(fontSize: 15),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                  padding: EdgeInsets.all(8.0),
                  margin: EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(5.0)),
                  child: FutureBuilder(
                      future: dashboardProvider
                          .calculateDaysSinceLastCleaning(ownerId),
                      builder: (context, snapshot) {
                        final daysSinceLastCleaning = snapshot.data;

                        if (daysSinceLastCleaning != -1) {
                          return Column(
                            children: [
                              Text("Days Count from Last Cleaning",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20)),
                              Divider(),
                              Text(
                                '$daysSinceLastCleaning days',
                                style: TextStyle(fontSize: 20),
                              ),
                            ],
                          );
                        } else {
                          return Text('Not found');
                        }
                      })),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      color: Colors.blueGrey[100],
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      child: Row(
                        children: const [
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Date",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              "Address",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Payment",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Cleaner",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Table Body
                    Obx(() {
                      return Expanded(
                        child: ListView.separated(
                          itemCount:
                              dashboardProvider.completedActivitiesList.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final activity = dashboardProvider
                                .completedActivitiesList[index];
                            final String address =
                                activity['address'] as String;
                            final String cleanerEmail =
                                activity['cleanerEmail'] as String;
                            final DateTime endTime =
                                activity['endTime'] as DateTime;
                            final double payment =
                                activity['payment'] as double;

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 8,
                              ),
                              color: index.isEven
                                  ? Colors.grey[50]
                                  : Colors.grey[200],
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      endTime
                                          .toString()
                                          .substring(0, 10), // Format date
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      address,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      "\$${payment.toStringAsFixed(2)}",
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      cleanerEmail,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    })
                  ],
                ),
              ),
            ),
          ],
        ));
  }
}

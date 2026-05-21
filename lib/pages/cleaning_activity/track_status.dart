import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../providers/activity_provider.dart';

class TrackStatusPage extends StatelessWidget {
  const TrackStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ActivityProvider activityProvider = Get.find<ActivityProvider>();
    String bookingId = Get.arguments["bookingId"];
    String bookingAddress = Get.arguments["address"];

    // Fetch activity by ID during initialization
    activityProvider.getActivityByBookingId(bookingId);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Track Activity Progress"),
      ),
      body: Obx(() {
        // Calculate room cleaning progress
        activityProvider.calculateProgress(bookingId);
        if (activityProvider.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        } else if (activityProvider.loadedActivity.value == null) {
          return Center(child: Text("No data found"));
        } else {
          var loadedActivity = activityProvider.loadedActivity.value!;
          return Center(
              child: Column(children: [
            // House detail
            Expanded(
                flex: 1,
                child: Container(
                    padding: EdgeInsets.all(8.0),
                    margin: EdgeInsets.all(20.0),
                    height: 80,
                    decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(5.0)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bookingId),
                        Divider(),
                        Text(bookingAddress),
                      ],
                    ))),
            // Room status list tile
            Expanded(
              flex: 3,
              child: Container(
                padding: EdgeInsets.all(8.0),
                margin: EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(5.0)),
                child: ListView.builder(
                  itemCount: loadedActivity.roomsStatus.length,
                  itemBuilder: (BuildContext context, int index) {
                    return ListTile(
                      leading: loadedActivity.roomsStatus[index]['status']
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: Checkbox(
                                value: loadedActivity.roomsStatus[index]
                                        ['status']
                                    ? true
                                    : false,
                                onChanged: (newValue) {
                                  print(
                                      "${loadedActivity.roomsStatus[index]['room']} is ${newValue}");
                                },
                              ))
                          : SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator()),
                      title: Text(
                        loadedActivity.roomsStatus[index]['room'],
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
                flex: 1,
                child: Padding(
                  padding: EdgeInsets.all(15.0),
                  child: LinearPercentIndicator(
                    width: MediaQuery.of(context).size.width - 50,
                    animation: true,
                    lineHeight: 20.0,
                    animationDuration: 1000,
                    percent: activityProvider.progress.value / 100,
                    center: Text(
                        "${activityProvider.progress.value.toStringAsFixed(2)}%"),
                    linearStrokeCap: LinearStrokeCap.roundAll,
                    progressColor: Colors.green,
                  ),
                )),
            // Back button
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all<Color>(Colors.teal),
                padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
                    EdgeInsets.all(5)),
              ),
              onPressed: () {
                Get.back();
              },
              child: Padding(
                  padding: EdgeInsets.fromLTRB(10, 3, 10, 3),
                  child: const Text(
                    "Back",
                    style: TextStyle(color: Colors.white),
                  )),
            ),
          ]));
        }
      }),
    );
  }
}

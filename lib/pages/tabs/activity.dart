import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../providers/booking_provider.dart';
import '../../providers/activity_provider.dart';
import '../../providers/user_provider.dart';

class ActivityPage extends StatelessWidget {
  final TabController tabController;

  ActivityPage({super.key, required this.tabController}) {
    // Load booking data
    loadBookingData();
  }

  final BookingProvider bookingProvider = Get.find<BookingProvider>();
  final ActivityProvider activityProvider = Get.find<ActivityProvider>();

  final UserProvider userProvider = Get.find<UserProvider>();

  Future<void> loadBookingData() async {
    // Ensure booking data is loaded
    await bookingProvider.getAllNotCompletedBookings();
  }

  Future<List<Widget>> _initBookingList() async {
    var listTileList =
        await Future.wait(bookingProvider.bookingList.map((value) async {
      String bookingId = value["id"];
      String bookingAddress = value["address"];
      // Check if activity exists for the bookingId
      bool activityExists =
          await activityProvider.checkActivityExists(bookingId);

      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        elevation: 5.0,
        color: activityExists ? Colors.blue[100] : null,
        margin: EdgeInsets.all(10.0),
        child: ListTile(
          contentPadding: EdgeInsets.all(10.0),
          title: Text(bookingId),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
          subtitle: Text(bookingAddress),
          trailing: activityExists
              ? Text(
                  "Processing",
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
          onTap: () {
            Get.defaultDialog(
              title: "Start Activity for $bookingId",
              middleText: "Confirm to start?",
              confirm: ElevatedButton(
                onPressed: () async {
                  if (!activityExists) {
                    // Create a new activity if it doesn't exist
                    await activityProvider.addActivity(
                        bookingId, userProvider.userLogin.id);
                  }

                  // Navigate to the update status page
                  Get.offNamed("/updatestatus", arguments: {
                    "title": "I am update status page",
                    "bookingId": bookingId,
                    "address": bookingAddress,
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    Colors.blue,
                  ),
                  foregroundColor: WidgetStateProperty.all(
                    Colors.white,
                  ),
                ),
                child: Text("Confirm"),
              ),
              cancel: ElevatedButton(
                onPressed: () {
                  Get.back();
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    Colors.red,
                  ),
                  foregroundColor: WidgetStateProperty.all(
                    Colors.white,
                  ),
                ),
                child: Text("Cancel"),
              ),
            );
          },
        ),
      );
    }));

    return listTileList.toList();
  }

  @override
  Widget build(BuildContext context) {
    activityProvider.getCompletedActivities(userProvider.userLogin.id, null);

    if (userProvider.userLogin.role == "cleaner") {
      return Obx(() {
        loadBookingData();
        return TabBarView(controller: tabController, children: [
          Center(
              child: FutureBuilder(
                  future: _initBookingList(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return ListView(
                        children: snapshot.data ?? [],
                      );
                    } else {
                      return Text("Loading... No data available");
                    }
                  })),
          ListView.builder(
            itemCount: activityProvider.completedActivitiesList.length,
            itemBuilder: (context, index) {
              final activity = activityProvider.completedActivitiesList[index];
              final String overallStatus = activity['overallStatus'] as String;
              final String bookingId = activity['bookingId'] as String;
              final String address = activity['address'] as String;

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                elevation: 5.0,
                color: overallStatus == 'completed' ? Colors.amber[100] : null,
                margin: EdgeInsets.all(10.0),
                child: ListTile(
                  contentPadding: EdgeInsets.all(10.0),
                  title: Text(bookingId),
                  titleTextStyle: TextStyle(
                    color: Colors.black,
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                  subtitle: Text(address),
                  trailing: overallStatus == 'completed'
                      ? Text(
                          "Completed",
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontSize: 12.0,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        ]);
      });
    } else {
      return _OwnerTabBarView(tabController: tabController);
    }
  }
}

class _OwnerTabBarView extends StatefulWidget {
  final TabController tabController;

  const _OwnerTabBarView({super.key, required this.tabController});

  @override
  State<_OwnerTabBarView> createState() => __OwnerTabBarViewState();
}

class __OwnerTabBarViewState extends State<_OwnerTabBarView> {
  @override
  Widget build(BuildContext context) {
    final ActivityProvider activityProvider = Get.find<ActivityProvider>();
    final UserProvider userProvider = Get.find<UserProvider>();

    activityProvider.getCompletedActivities(null, userProvider.userLogin.id);

    return Obx(() {
      return TabBarView(controller: widget.tabController, children: [
        FutureBuilder(
          future: activityProvider
              .getProgressingActivity(userProvider.userLogin.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  "An error occurred: ${snapshot.error}",
                  style: TextStyle(color: Colors.red, fontSize: 16.0),
                ),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              final activity = snapshot.data!;
              final overallStatus =
                  activity['overallStatus'] ?? 'Unknown Status';
              final bookingId = activity['bookingId'] ?? 'Unknown Booking ID';
              final address = activity['address'] ?? 'Unknown Address';

              return ListView(children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 5.0,
                  color:
                      overallStatus == 'processing' ? Colors.blue[100] : null,
                  margin: EdgeInsets.all(10.0),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(10.0),
                    title: Text(bookingId),
                    titleTextStyle: TextStyle(
                      color: Colors.black,
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                    subtitle: Text(address),
                    trailing: overallStatus == 'processing'
                        ? Text(
                            "Processing",
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                    onTap: () {
                      Get.defaultDialog(
                        title: "Activity $bookingId",
                        middleText: "Check activity progress?",
                        confirm: ElevatedButton(
                          onPressed: () async {
                            // if (!activityExists) {
                            //   // Create a new activity if it doesn't exist
                            //   await activityProvider.addActivity(
                            //       bookingId, userProvider.userLogin.id);
                            // }

                            // Navigate to the update status page
                            Get.offNamed("/trackstatus", arguments: {
                              "title": "I am track status page",
                              "bookingId": bookingId,
                              "address": address,
                            });
                          },
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.all(
                              Colors.blue,
                            ),
                            foregroundColor: WidgetStateProperty.all(
                              Colors.white,
                            ),
                          ),
                          child: Text("Yes"),
                        ),
                        cancel: ElevatedButton(
                          onPressed: () {
                            Get.back();
                          },
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.all(
                              Colors.red,
                            ),
                            foregroundColor: WidgetStateProperty.all(
                              Colors.white,
                            ),
                          ),
                          child: Text("No"),
                        ),
                      );
                    },
                  ),
                )
              ]);
            } else {
              return Center(
                child: Text(
                  "No progressing activity found.",
                  style: TextStyle(color: Colors.grey, fontSize: 16.0),
                ),
              );
            }
          },
        ),
        ListView.builder(
          itemCount: activityProvider.completedActivitiesList.length,
          itemBuilder: (context, index) {
            final activity = activityProvider.completedActivitiesList[index];
            final String overallStatus = activity['overallStatus'] as String;
            final String bookingId = activity['bookingId'] as String;
            final String address = activity['address'] as String;

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              elevation: 5.0,
              color: overallStatus == 'completed' ? Colors.amber[100] : null,
              margin: EdgeInsets.all(10.0),
              child: ListTile(
                contentPadding: EdgeInsets.all(10.0),
                title: Text(bookingId),
                titleTextStyle: TextStyle(
                  color: Colors.black,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                ),
                subtitle: Text(address),
                trailing: overallStatus == 'completed'
                    ? Text(
                        "Completed",
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
            );
          },
        ),
      ]);
    });
  }
}

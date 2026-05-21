import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardProvider extends GetxController {
  // Observable variables for reactive updates
  var totalBookings = 0.obs;
  var totalPayments = 0.0.obs;
  var lastSevenDaysPayments = <FlSpot>[].obs;
  var currentDate = DateTime.now().obs;
  var completedActivitiesList = <Map<String, dynamic>>[].obs;

  // Firestore bookings collection reference
  final CollectionReference bookingsCollection =
      FirebaseFirestore.instance.collection('bookings');
  final CollectionReference activitiesCollection =
      FirebaseFirestore.instance.collection('activities');

// Retrieve list of completed activities
  Future<void> fetchCompletedActivities(String ownerId) async {
    try {
      // Firestore instance
      final firestore = FirebaseFirestore.instance;

      // Step 1: Query activities where overallStatus is "completed"
      QuerySnapshot activitiesSnapshot = await firestore
          .collection('activities')
          .where('overallStatus', isEqualTo: 'completed')
          .get();

      // Loop through each activity document
      for (var activityDoc in activitiesSnapshot.docs) {
        Map<String, dynamic> activityData =
            activityDoc.data() as Map<String, dynamic>;

        // Fetch the booking associated with the activity
        String bookingId = activityData['bookingId'];
        DocumentSnapshot bookingDoc =
            await firestore.collection('bookings').doc(bookingId).get();

        // Ensure the booking exists and matches the ownerId
        if (bookingDoc.exists) {
          Map<String, dynamic> bookingData =
              bookingDoc.data() as Map<String, dynamic>;
          if (bookingData['ownerId'] == ownerId) {
            // Fetch the cleaner email from the users collection
            String cleanerId = activityData['cleanerId'];
            DocumentSnapshot userDoc =
                await firestore.collection('users').doc(cleanerId).get();
            String cleanerEmail = userDoc.exists
                ? (userDoc.data() as Map<String, dynamic>)['email']
                : 'Unknown';

            // Convert Firestore Timestamp to DateTime for endTime
            Timestamp? endTimeTimestamp = activityData['endTime'] as Timestamp?;
            DateTime? endTime = endTimeTimestamp?.toDate();

            // Construct the completed activity object
            completedActivitiesList.add({
              'activityId': activityDoc.id,
              'cleanerEmail': cleanerEmail,
              'address': bookingData['address'],
              'payment': bookingData['payment'],
              'endTime': endTime, // Now correctly a DateTime object
            });
          }
        }
      }

      // Log the list for debugging
      print('Completed Activities List: $completedActivitiesList');
    } catch (e) {
      print('Error fetching completed activities: $e');
    }
  }

// Calculate the number of days since the last cleaning
  Future<int> calculateDaysSinceLastCleaning(String ownerId) async {
    final firestore = FirebaseFirestore.instance;

    try {
      // Step 1: Query the latest booking for the given ownerId
      final bookingSnapshot = await firestore
          .collection('bookings')
          .where('ownerId', isEqualTo: ownerId)
          .orderBy('timestamp', descending: true)
          .get();

      if (bookingSnapshot.docs.isEmpty) {
        throw Exception("No bookings found for the given ownerId.");
      }

      for (var bookingDoc in bookingSnapshot.docs) {
        final bookingData = bookingDoc.data();
        final bookingId = bookingData['id'];

        // Step 2: Query activities for the given bookingId with "completed" status
        final activitySnapshot = await firestore
            .collection('activities')
            .where('bookingId', isEqualTo: bookingId)
            .where('overallStatus', isEqualTo: "completed")
            .orderBy('endTime', descending: true)
            .get();

        if (activitySnapshot.docs.isNotEmpty) {
          // Step 3: Get the latest activity and calculate the days difference
          final activityData = activitySnapshot.docs.first.data();
          final endTime = activityData['endTime'];

          if (endTime != null && endTime is Timestamp) {
            final endDateTime =
                endTime.toDate(); // Convert Timestamp to DateTime
            final currentDate = DateTime.now();
            final difference = currentDate.difference(endDateTime).inDays;
            return difference;
          }
        }
      }

      // If no completed activity found for any bookings
      throw Exception("No completed activities found for any bookings.");
    } catch (e) {
      print("Error calculating days since last cleaning: $e");
      return -1; // Return -1 to indicate an error
    }
  }

// Calculate average time taken per activity in last 7 days
  Future<String> calculateAverageTimeTaken() async {
    try {
      // Get the current timestamp and calculate 7 days ago
      final now = Timestamp.now();
      final sevenDaysAgo = Timestamp.fromMillisecondsSinceEpoch(
          now.millisecondsSinceEpoch - Duration(days: 7).inMilliseconds);

      // Firestore query to fetch activities in the last 7 days with overallStatus "completed"
      final snapshot = await FirebaseFirestore.instance
          .collection('activities')
          .where('overallStatus', isEqualTo: 'completed')
          .where('startTime', isGreaterThanOrEqualTo: sevenDaysAgo)
          .where('startTime', isLessThanOrEqualTo: now)
          .get();

      // Parse documents and calculate time taken for each activity
      int totalTimeTakenInMinutes =
          0; // Total time taken for all activities in minutes
      int totalActivities =
          0; // Count of activities with valid start and end times

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        // Check if both startTime and endTime exist
        if (data['startTime'] != null && data['endTime'] != null) {
          final startTime = (data['startTime'] as Timestamp).toDate();
          final endTime = (data['endTime'] as Timestamp).toDate();

          // Calculate the time difference in minutes
          final timeTakenInMinutes = endTime.difference(startTime).inMinutes;

          // Add to total time taken and increment activity count
          totalTimeTakenInMinutes += timeTakenInMinutes;
          totalActivities++;
        }
      }

      // Calculate average time taken per activity
      final double averageTimeTakenInMinutes =
          totalActivities > 0 ? totalTimeTakenInMinutes / totalActivities : 0.0;

      // Convert average time to hours and minutes
      final int hours = averageTimeTakenInMinutes ~/ 60;
      final int minutes = (averageTimeTakenInMinutes % 60).toInt();

      // Format the output as a string
      final String averageTimeFormatted = "$hours hrs $minutes mins";

      print("Total activities: $totalActivities");
      print("Total time taken: $totalTimeTakenInMinutes minutes");
      print("Average time taken per activity: $averageTimeFormatted");

      return averageTimeFormatted;
    } catch (error) {
      print("Error calculating average time taken: $error");
      return "Error";
    }
  }

// Calculate average activities per day in last 7 days
  Future<int> calculateAverageActivitiesPerDay() async {
    try {
      // Get current timestamp and calculate 7 days ago using Firestore's Timestamp
      final now = Timestamp.now();
      final sevenDaysAgo = Timestamp.fromMillisecondsSinceEpoch(
          now.millisecondsSinceEpoch - Duration(days: 7).inMilliseconds);

      // Firestore query to fetch activities in the last 7 days with overallStatus "completed"
      final snapshot = await activitiesCollection
          .where('overallStatus', isEqualTo: 'completed')
          .where('startTime', isGreaterThanOrEqualTo: sevenDaysAgo)
          .where('startTime', isLessThanOrEqualTo: now)
          .get();

      // Parse documents
      final List<Map<String, dynamic>> activities = snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();

      // Group activities by day
      Map<String, int> dailyCounts = {};
      for (var activity in activities) {
        // Extract startTime as a DateTime from Firestore Timestamp
        final startTime = (activity['startTime'] as Timestamp).toDate();
        final dayKey = DateTime(startTime.year, startTime.month, startTime.day);

        dailyCounts[dayKey.toIso8601String()] =
            (dailyCounts[dayKey.toIso8601String()] ?? 0) + 1;
      }

      // Calculate average
      final int totalDays = 7;
      final int totalActivities =
          dailyCounts.values.fold(0, (sum, count) => sum + count);

      final double average = totalActivities / totalDays;

      final int upperCeilingAverage = average.ceil();

      print("Total activities: $totalActivities");
      print("Average activities per day: $average");
      print("Upper ceiling average: $upperCeilingAverage");

      return upperCeilingAverage;
    } catch (error) {
      print("Error calculating average activities: $error");
      return 0;
    }
  }

// Fetch bookings summary from Firestore
  Future<void> getBookingSummary(String? cleanerId, String? ownerId) async {
    try {
      // Calculate the timestamp for 7 days ago
      final now = Timestamp.now();
      final sevenDaysAgo = Timestamp.fromMillisecondsSinceEpoch(
        now.millisecondsSinceEpoch -
            7 * 24 * 60 * 60 * 1000, // Subtract 7 days in milliseconds
      );

      // Query Firestore for activities within the last 7 days with overallStatus "completed"
      Query activityQuery = FirebaseFirestore.instance
          .collection('activities')
          .where('overallStatus', isEqualTo: 'completed')
          .where('startTime', isGreaterThanOrEqualTo: sevenDaysAgo);

      if (cleanerId != null) {
        activityQuery = activityQuery.where('cleanerId', isEqualTo: cleanerId);
        print("THIS is cleanerId: $cleanerId");
      }

      final activitySnapshot = await activityQuery.get();

      // Extract bookingIds from the activities
      final bookingIds = activitySnapshot.docs
          .map((doc) =>
              (doc.data() as Map<String, dynamic>)['bookingId'] as String?)
          .where((id) => id != null)
          .toSet(); // Use a Set to avoid duplicates

      if (bookingIds.isEmpty) {
        // No bookings found, reset reactive variables
        totalBookings.value = 0;
        totalPayments.value = 0.0;
        print("No bookings found for the given criteria.");
        return;
      }

      // Query Firestore for bookings with matching bookingIds
      Query bookingQuery = bookingsCollection.where(FieldPath.documentId,
          whereIn: bookingIds.toList());

      if (ownerId != null) {
        bookingQuery = bookingQuery.where('ownerId', isEqualTo: ownerId);
        print("THIS is ownerId: $ownerId");
      }

      final bookingSnapshot = await bookingQuery.get();

      // Temporary counters to hold calculations
      int bookingCount = bookingSnapshot.docs.length;
      double earningsSum = 0.0;

      // Sum up payments
      for (var doc in bookingSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        earningsSum += (data['payment'] ?? 0.0) as double;
      }

      // Update reactive variables
      totalBookings.value = bookingCount;
      totalPayments.value = earningsSum;

      print("Total Bookings: ${totalBookings.value}");
      print("Total Earnings: ${totalPayments.value.toStringAsFixed(2)}");
    } catch (error) {
      print("Error getting booking summary: $error");
    }
  }

// Fetch payments summary for the last 7 days
  Future<void> getLastSevenDaysPayment(String cleanerId) async {
    try {
      // Current timestamp and month
      final now = DateTime.now();
      final currentMonth = now.month;
      final List<FlSpot> spots = [];

      // Reactive state for current date
      currentDate.value = now;

      // Calculate the timestamp for 7 days ago
      final sevenDaysAgo = now.subtract(Duration(days: 7));

      // Initialize a map for payments with 0 for each day in the last 7 days
      Map<int, double> dailyPayments = {};
      for (int i = 0; i < 7; i++) {
        final date = now.subtract(Duration(days: i));
        if (date.month == currentMonth) {
          dailyPayments[date.day] = 0.0; // Initialize with 0 payments
        }
      }

      // Step 1: Query activities where overallStatus is "completed" and matches cleanerId
      final activitiesSnapshot = await activitiesCollection
          .where('cleanerId', isEqualTo: cleanerId)
          .where('overallStatus', isEqualTo: 'completed')
          .get();

      if (activitiesSnapshot.docs.isEmpty) {
        print("No completed activities found for cleanerId: $cleanerId");
        lastSevenDaysPayments.value = [];
        return;
      }

      // Step 2: Loop through each activity document and fetch associated bookings
      for (var activityDoc in activitiesSnapshot.docs) {
        final activityData = activityDoc.data() as Map<String, dynamic>;
        final bookingId = activityData['bookingId'] as String;

        // Fetch the specific booking document using its ID
        final bookingDoc = await bookingsCollection.doc(bookingId).get();

        if (!bookingDoc.exists) continue;

        final bookingData = bookingDoc.data() as Map<String, dynamic>;
        final timestamp = bookingData['timestamp'] as Timestamp?;
        final payment = (bookingData['payment'] ?? 0.0) as double;

        // Ensure the timestamp exists
        if (timestamp != null) {
          // Convert timestamp to DateTime and extract day and month
          final bookingDate = timestamp.toDate();
          final dayOfMonth = bookingDate.day;
          final month = bookingDate.month;

          // Only include payments from the current month
          if (month == currentMonth && dailyPayments.containsKey(dayOfMonth)) {
            dailyPayments[dayOfMonth] = (dailyPayments[dayOfMonth]! + payment);
          }
        }
      }

      // Step 3: Generate FlSpot objects including days with 0 payments
      spots.addAll(dailyPayments.entries
          .map((entry) => FlSpot(entry.key.toDouble(), entry.value)));

      // Update reactive state
      lastSevenDaysPayments.value = spots;

      print(
          "Last 7 Days Payments (Filtered for Current Month with 0s): $lastSevenDaysPayments");
    } catch (error) {
      print("Error retrieving last 7 days payments: $error");
    }
  }
}

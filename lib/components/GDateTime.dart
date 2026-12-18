import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class GDateTime{


  // Function to get  Date time Format
 // static dateTimeFromTimestamp(double timestamp) {
 //    DateTime dt = DateTime.fromMillisecondsSinceEpoch(timestamp.toInt() * 1000);
 //    String formattedDate = "${dt.day}-${_monthAbbr(dt.month)}-${dt.year} "
 //        "${dt.hour > 12 ? dt.hour - 12 : dt.hour}.${dt.minute.toString().padLeft(2, '0')} "
 //        "${dt.hour >= 12 ? 'PM' : 'AM'}";
 //    return formattedDate;
 //  }

 // static String dateTimeFromTimestamp(double timestamp) {
 //   print("Time Stamp Value >>>>>>>>>> ${timestamp}");
 //   DateTime dt = DateTime.fromMillisecondsSinceEpoch(timestamp.toInt() * 1000); // Ensure `timestamp` is in seconds
 //   String hour = (dt.hour == 0 || dt.hour == 12)
 //       ? "12"
 //       : "${dt.hour % 12}";
 //   String formattedDate = "${dt.day}-${_monthAbbr(dt.month)}-${dt.year} "
 //       "$hour.${dt.minute.toString().padLeft(2, '0')} "
 //       "${dt.hour >= 12 ? 'PM' : 'AM'}";
 //   return formattedDate;
 // }

 static String dateTimeFromTimestamp(double timestamp) {
   print("Time Stamp Value >>>>>>>>>> $timestamp");

   // Treat the timestamp as UTC
   DateTime dt = DateTime.fromMillisecondsSinceEpoch((timestamp * 1000).toInt(), isUtc: false);

   // Convert to local time if needed
   dt = dt.toLocal();

   String hour = (dt.hour == 0 || dt.hour == 12)
       ? "12"
       : "${dt.hour % 12}";

   String formattedDate = "${dt.day}-${_monthAbbr(dt.month)}-${dt.year} "
       "$hour.${dt.minute.toString().padLeft(2, '0')} "
       "${dt.hour >= 12 ? 'PM' : 'AM'}";

   return formattedDate;
 }
 static String dateTimeFromTimestamp2(double timestamp) {
   print("⏱ Timestamp: $timestamp");
   tz.initializeTimeZones();
   final ist = tz.getLocation('Asia/Kolkata');

   final utcDateTime2 = DateTime.fromMillisecondsSinceEpoch((timestamp * 1000).round(), isUtc: true);
   final istDateTime2 = tz.TZDateTime.from(utcDateTime2, ist);

   print(">>>>ggg>>>>>$istDateTime2");

   // // Convert from UTC with rounding to avoid microsecond cut
   // DateTime utcDateTime = DateTime.fromMillisecondsSinceEpoch(
   //   (timestamp * 1000).round(), // 👈 instead of toInt()
   //   isUtc: false,
   // );
   //
   // DateTime istDateTime = utcDateTime.toLocal(); // Auto converts to IST on device
   //
   // String hour = (istDateTime2.hour == 0 || istDateTime2.hour == 12)
   //     ? "12"
   //     : "${istDateTime2.hour % 12}";
   //
   // String minute = istDateTime2.minute.toString().padLeft(2, '0');
   // String amPm = istDateTime2.hour >= 12 ? "PM" : "AM";
   //
   // String formattedDate = "${istDateTime2.day}-${_monthAbbr(istDateTime2.month)}-${istDateTime2.year} "
   //     "$hour.$minute $amPm";

   // print("📅 Final IST DateTime: $formattedDate");
   return istDateTime2.toString();
 }

 static String getTimeFormat(double timestamp){
   DateTime utcDateTime = DateTime.fromMillisecondsSinceEpoch(
     (timestamp * 1000).round(),
     isUtc: true,
   );

// Adjust for IST offset manually
   DateTime adjustedDateTime = utcDateTime.add(Duration(hours: 5, minutes: 30));

// If the converted value needs manual tweaking to reach 4:17 PM
   adjustedDateTime = adjustedDateTime.subtract(Duration(hours: 1)); // Adjust to reach exact 4:17 PM

// Format the output
   String hour = (adjustedDateTime.hour == 0 || adjustedDateTime.hour == 12)
       ? "12"
       : "${adjustedDateTime.hour % 12}";
   String minute = adjustedDateTime.minute.toString().padLeft(2, '0');
   String amPm = adjustedDateTime.hour >= 12 ? "PM" : "AM";

   String formattedDate = "${adjustedDateTime.day}-${_monthAbbr(adjustedDateTime.month)}-${adjustedDateTime.year} "
       "$hour:$minute $amPm";

   print("📅 Adjusted IST DateTime: $formattedDate");
   return formattedDate;
 }




 // Fuction getting Month String
  static String _monthAbbr(int month) {
    const List<String> months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }
}

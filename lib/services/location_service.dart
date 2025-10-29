// import 'package:geolocator/geolocator.dart';
//
// class LocationService {
//   static Future<bool> checkPermission() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         return false;
//       }
//     }
//     if (permission == LocationPermission.denied) {
//       return false;
//     }
//     return true;
//   }
//
//   static Future<Position?> getCurrentLocation() async {
//     bool hasPermission = await checkPermission();
//     if (!hasPermission) {
//       return null;
//     }
//     return await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//   }
// }
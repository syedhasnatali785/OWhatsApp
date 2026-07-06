// Nearby Connections aur permissions ke packages ko import kar rahe hain.
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';
// Bytes me data send karne ke liye typed_data package.
import 'dart:typed_data';

// P2P (Peer-to-Peer) connections ko handle karne ke liye service class.
// Alternative: Sockets ya WebRTC bhi use kar sakte the magar offline k liye nearby_connections asaan aur behtar hai.
class P2PService {
  // Strategy.P2P_CLUSTER: Ye topology un devices ke liye behtar hai jo chotey groups me connect hote hain (e.g. chat apps).
  // Alternative: P2P_STAR (ek host baqi clients) ya P2P_POINT_TO_POINT (sirf 2 devices).
  final Strategy strategy = Strategy.P2P_CLUSTER;
  
  // Apne device ka naam jo dusron ko dikhega.
  final String userName = "User_${DateTime.now().second}"; // Abhi ke liye random naam rakha hai.

  // Permissions mangne ka function kyun ke offline connection k liye Bluetooth, Location zaroori hain.
  Future<void> requestPermissions() async {
    // Location, Bluetooth aur Nearby devices ki permissions mang rahe hain.
    await [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.nearbyWifiDevices,
    ].request(); // request() user ko popup show karta hai permissions k liye.
  }

  // Apne aap ko advertise karna (Dusron ko batana ke main mojood hu).
  Future<void> startAdvertising(
    OnConnectionInitiated onConnectionInitiated,
    OnConnectionResult onConnectionResult,
    OnDisconnected onDisconnected,
  ) async {
    try {
      // Nearby() package se advertising start kar rahe hain.
      await Nearby().startAdvertising(
        userName, // Hamara naam.
        strategy, // Connection ki topology.
        onConnectionInitiated: onConnectionInitiated, // Jab koi connect karne ki koshish kare.
        onConnectionResult: onConnectionResult, // Jab connection ban jaye ya fail ho jaye.
        onDisconnected: onDisconnected, // Jab connection toot jaye.
      );
    } catch (e) {
      // Agar error aaye (maslan bluetooth off ho) to console me print kar dein.
      print("Advertising error: $e");
    }
  }

  // Dusre devices ko dhundne ka function.
  Future<void> startDiscovery(
    OnEndpointFound onEndpointFound,
    OnEndpointLost onEndpointLost,
  ) async {
    try {
      // Nearby() package se discovery start kar rahe hain.
      await Nearby().startDiscovery(
        userName, // Humara naam.
        strategy, // Connection ki topology.
        onEndpointFound: onEndpointFound, // Jab koi naya banda mile.
        onEndpointLost: onEndpointLost, // Jab koi banda range se bahar jaye.
      );
    } catch (e) {
      // Error handle kar rahe hain print kar ke.
      print("Discovery error: $e");
    }
  }

  // Jab discovery me koi mile, usay connect karne ki request bhejne ka function.
  Future<void> requestConnection(
    String endpointId,
    OnConnectionInitiated onConnectionInitiated,
    OnConnectionResult onConnectionResult,
    OnDisconnected onDisconnected,
  ) async {
    try {
      // EndpointId (samne wale ki ID) ko connect karne ki request bhje rahe hain.
      await Nearby().requestConnection(
        userName, // Hamara naam.
        endpointId, // Dusre ka naam/ID.
        onConnectionInitiated: onConnectionInitiated,
        onConnectionResult: onConnectionResult,
        onDisconnected: onDisconnected,
      );
    } catch (e) {
      // Connection fail hone pe error print.
      print("Connection error: $e");
    }
  }

  // Jab koi connection bheje, to usay accept karne ka function.
  Future<void> acceptConnection(
    String endpointId,
    OnPayloadReceived onPayloadReceived,
  ) async {
    // acceptConnection call karne pe connection final ho jata hai.
    await Nearby().acceptConnection(
      endpointId, // Jisne request bheji uski ID.
      onPayLoadRecieved: onPayloadReceived, // Jab wahan se koi data (message/file) aaye.
      onPayloadTransferUpdate: (endpointId, payloadTransferUpdate) {
        // Data aane ka status (kitne percent aya). Abhi k liye khali chhora hai kyu k text message me percentage nahi chahye hoti.
      },
    );
  }

  // Kisi ko text message bhejne ka function.
  Future<void> sendMessage(String endpointId, String message) async {
    // Message (String) ko bytes me convert kar rahe hain kyu k internet ke bina data bytes (Uint8List) me jata hai.
    // Alternative: Files bhejne ke liye Payload.File() use kar sakte hain agar video/image bhejna ho.
    await Nearby().sendBytesPayload(
      endpointId, // Jisko bhejna hai uski ID.
      // String ko Uint8List (Bytes array) me tabdeel kar rahe hain.
      Uint8List.fromList(message.codeUnits),
    );
  }

  // Advertising aur Discovery ko band karne ka function taake battery bache.
  void stopAll() {
    Nearby().stopAdvertising(); // Apne ap ko chupana.
    Nearby().stopDiscovery(); // Dhundna band karna.
    Nearby().stopAllEndpoints(); // Sab connections tor dena.
  }
}

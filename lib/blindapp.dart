// // import 'dart:convert';
// // import 'dart:io';
// // import 'dart:async';   // <<< ADDED
// // import 'package:flutter/material.dart';
// // import 'package:camera/camera.dart';
// // import 'package:flutter/services.dart';
// // import 'package:flutter_contacts/flutter_contacts.dart';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:speech_to_text/speech_to_text.dart' as stt;
// // import 'package:flutter_tts/flutter_tts.dart';
// // import 'package:permission_handler/permission_handler.dart';
// //
// // // GOOGLE ML KIT OCR
// // import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// //
// // void main() async {
// //   WidgetsFlutterBinding.ensureInitialized();
// //   final cameras = await availableCameras();
// //   final firstCamera = cameras.first;
// //
// //   runApp(BlindDetectionApp(camera: firstCamera));
// // }
// //
// // class BlindDetectionApp extends StatelessWidget {
// //   final CameraDescription camera;
// //
// //   const BlindDetectionApp({super.key, required this.camera});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'Blind Detection',
// //       theme: ThemeData(
// //         primaryColor: const Color(0xFF6C63FF),
// //         useMaterial3: true,
// //       ),
// //       home: BlindDetectionPage(camera: camera),
// //     );
// //   }
// // }
// //
// // class BlindDetectionPage extends StatefulWidget {
// //   final CameraDescription camera;
// //
// //   const BlindDetectionPage({super.key, required this.camera});
// //
// //   @override
// //   _BlindDetectionPageState createState() => _BlindDetectionPageState();
// // }
// //
// // class _BlindDetectionPageState extends State<BlindDetectionPage> {
// //   late CameraController _controller;
// //   late Future<void> _initializeControllerFuture;
// //   final stt.SpeechToText _speech = stt.SpeechToText();
// //   final FlutterTts _flutterTts = FlutterTts();
// //
// //   bool _isListening = false;
// //   bool _speechInitialized = false;
// //   bool _isCapturing = false;
// //   bool _showStatus = true;
// //   bool _listening = false;
// //   bool _autoSpeak = true;
// //   bool _permissionDenied = false;
// //
// //   String _lastWords = '';
// //   String? _blindId;
// //   String _last = 'Waiting for SMS...';
// //
// //   int _lastMsgId = 1; // <<< ADDED (track last message ID)
// //
// //   static const MethodChannel _methodChannel =
// //   MethodChannel('com.example.sms_notification_reader/channel');
// //   static const EventChannel _eventChannel =
// //   EventChannel('com.example.sms_notification_reader/events');
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadBlindId();
// //     _initializeCamera();
// //     _initSpeech();
// //     _initTTS();
// //     _requestAndStart();
// //
// //     // <<< ADDED — CHECK FOR NEW SERVER MESSAGES EVERY 3 SECONDS
// //     Timer.periodic(const Duration(seconds: 3), (timer) {
// //       _checkForMessages();
// //     });
// //   }
// //
// //   // ------------------- CHECK SERVER MESSAGES --------------------
// //   Future<void> _checkForMessages() async {
// //     if (_blindId == null) return;
// //
// //     try {
// //       SharedPreferences sh = await SharedPreferences.getInstance();
// //       String? url = sh.getString('url');
// //       if (url == null) return;
// //
// //       final response = await http.post(
// //         Uri.parse("$url/blind_view_message/"),
// //         body: {
// //           "nid": _lastMsgId.toString(),
// //           "blind_id": _blindId!,
// //         },
// //       );
// //
// //       final data = json.decode(response.body);
// //
// //       // If message exists
// //       if (data["status"] == "ok" && data["obj"] != null) {
// //         String msg = data["obj"].toString();
// //         int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;
// //
// //         await _flutterTts.speak(msg);
// //
// //         // Update last message ID from server
// //         _lastMsgId = newId + 1;
// //       }
// //
// //     } catch (e) {
// //       // ignore errors to avoid crash
// //     }
// //   }
// //
// //
// //   // ------------------- SMS Reading --------------------
// //
// //   Future<void> _speakSms(String address, String body) async {
// //     if (!_autoSpeak) return;
// //     try {
// //       String name = await _fetchContactName(address);
// //       String message = "New SMS from $name. Message: $body";
// //       await _flutterTts.speak(message);
// //     } catch (e) {}
// //   }
// //
// //   Future<String> _fetchContactName(String address) async {
// //     try {
// //       if (!await FlutterContacts.requestPermission(readonly: true)) {
// //         setState(() => _permissionDenied = true);
// //         return address;
// //       }
// //       final contacts = await FlutterContacts.getContacts(withProperties: true);
// //       for (var contact in contacts) {
// //         print(contact.phones);
// //         for (var phone in contact.phones) {
// //           String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
// //           String normalizedAddress =
// //           address.replaceAll(RegExp(r'[\s\-\+]'), '');
// //           if (normalizedPhone.endsWith(normalizedAddress) ||
// //               normalizedAddress.endsWith(normalizedPhone)) {
// //             return contact.displayName;
// //           }
// //         }
// //       }
// //       return address;
// //     } catch (e) {
// //       return address;
// //     }
// //   }
// //
// //   Future<void> _requestAndStart() async {
// //     await Permission.sms.request();
// //     await Permission.audio.request();
// //     await Permission.contacts.request();
// //
// //     try {
// //       await _methodChannel.invokeMethod('startSmsListener');
// //       if (!_listening) {
// //         _eventChannel.receiveBroadcastStream().listen((dynamic event) async {
// //           if (event is Map) {
// //             final address = event['address']?.toString() ?? 'Unknown';
// //             final body = event['body']?.toString() ?? '';
// //             setState(() => _last = 'From: $address\nMessage: $body');
// //             await _speakSms(address, body);
// //           }
// //         });
// //       }
// //       setState(() => _listening = true);
// //     } on PlatformException catch (e) {
// //       setState(() => _last = 'Failed to start listener: ${e.message}');
// //     }
// //   }
// //
// //   // ------------------- Initialization --------------------
// //
// //   Future<void> _loadBlindId() async {
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     setState(() => _blindId = sh.getString('blind_id'));
// //   }
// //
// //   void _initializeCamera() {
// //     _controller = CameraController(widget.camera, ResolutionPreset.high);
// //     _initializeControllerFuture = _controller.initialize().then((_) {
// //       if (!mounted) return;
// //       setState(() {});
// //     });
// //   }
// //
// //   void _initTTS() async {
// //     await _flutterTts.setLanguage("en-US");
// //     await _flutterTts.setPitch(1.0);
// //     await _flutterTts.setSpeechRate(0.5);
// //   }
// //
// //   void _initSpeech() async {
// //     bool available = await _speech.initialize(
// //       onStatus: (status) {
// //         setState(() => _isListening = status == 'listening');
// //         if (status == 'done' || status == 'notListening') {
// //           Future.delayed(const Duration(milliseconds: 100), () {
// //             if (mounted) _startListening();
// //           });
// //         }
// //       },
// //       onError: (error) {
// //         Future.delayed(const Duration(seconds: 2), () {
// //           if (mounted) _startListening();
// //         });
// //       },
// //     );
// //     if (available) {
// //       setState(() => _speechInitialized = true);
// //       _startListening();
// //     }
// //   }
// //
// //   // ------------------- Listening & Commands --------------------
// //
// //   void _startListening() {
// //     if (!_speechInitialized || _speech.isListening) return;
// //
// //     _speech.listen(
// //       onResult: (result) {
// //         setState(() => _lastWords = result.recognizedWords.toLowerCase().trim());
// //
// //         if (!_isCapturing) {
// //           if (_lastWords.contains('detect')) {
// //             _captureAndSendImage('object');
// //           } else if (_lastWords.contains('currency')) {
// //             _captureAndSendImage('currency');
// //           } else if (_lastWords.contains('face')) {
// //             _captureAndSendImage('face');
// //           } else if (_lastWords.contains('ocr')) {
// //             _captureAndSendImage('ocr');
// //           }else if (_lastWords.contains('caption')) {
// //             _captureAndSendImage('caption');
// //           }
// //         }
// //       },
// //       listenFor: const Duration(minutes: 1),
// //       pauseFor: const Duration(seconds: 3),
// //       partialResults: true,
// //       localeId: 'en_US',
// //       cancelOnError: true,
// //       listenMode: stt.ListenMode.dictation,
// //     );
// //   }
// //
// //   // ------------------- Image Capture --------------------
// //
// //   Future<void> _captureAndSendImage(String type) async {
// //     if (_isCapturing) return;
// //
// //     setState(() {
// //       _isCapturing = true;
// //       _showStatus = true;
// //       _lastWords = 'Capturing image for $type...';
// //     });
// //
// //     await _flutterTts.speak("Capturing image for $type");
// //
// //     try {
// //       await _initializeControllerFuture;
// //       XFile imageFile = await _controller.takePicture();
// //       File image = File(imageFile.path);
// //
// //       if (type == 'ocr') {
// //         await _performLocalOCR(image);
// //       } else {
// //         await _sendImageToServer(image, type);
// //       }
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
// //     } finally {
// //       setState(() => _isCapturing = false);
// //       Future.delayed(const Duration(seconds: 1), () {
// //         if (mounted) _startListening();
// //       });
// //     }
// //   }
// //
// //   // ------------------- LOCAL OCR (Google ML Kit) --------------------
// //
// //   Future<void> _performLocalOCR(File image) async {
// //     try {
// //       final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
// //       final inputImage = InputImage.fromFile(image);
// //
// //       final RecognizedText recognizedText =
// //       await textRecognizer.processImage(inputImage);
// //
// //       String extracted = recognizedText.text.trim();
// //
// //       if (extracted.isEmpty) {
// //         await _flutterTts.speak("No text found");
// //         Fluttertoast.showToast(
// //             msg: "No text detected", backgroundColor: Colors.red);
// //       } else {
// //         await _flutterTts.speak("Text detected is: $extracted");
// //         Fluttertoast.showToast(
// //             msg: extracted, backgroundColor: Colors.green);
// //       }
// //
// //       await textRecognizer.close();
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: "OCR Error: $e", backgroundColor: Colors.red);
// //       await _flutterTts.speak("OCR failed");
// //     }
// //   }
// //
// //   // ------------------- Server Upload (Object / Face / Currency) --------------------
// //
// //   Future<void> _sendImageToServer(File image, String type) async {
// //     try {
// //       SharedPreferences sh = await SharedPreferences.getInstance();
// //       String? url = sh.getString('url');
// //       if (url == null) throw Exception('Server URL not found');
// //       if (_blindId == null) throw Exception('Blind ID not found');
// //
// //       String endpoint = '';
// //       if (type == 'object') {
// //         endpoint = '$url/blind_detect_image/';
// //       } else if (type == 'currency') {
// //         endpoint = '$url/blind_currency_detect/';
// //       } else if (type == 'face') {
// //         endpoint = '$url/blind_face_detect/';
// //       }else if (type == 'caption') {
// //         endpoint = '$url/blind_caption/';
// //       }
// //
// //       var request =
// //       http.MultipartRequest('POST', Uri.parse(endpoint));
// //
// //       request.fields['blind_id'] = _blindId!;
// //       request.files.add(await http.MultipartFile.fromPath('image', image.path));
// //
// //       var response = await request.send();
// //       var responseData = await response.stream.bytesToString();
// //       var jsonResponse = json.decode(responseData);
// //
// //       if (response.statusCode == 200 && jsonResponse['status'] == 'ok') {
// //         String obj = jsonResponse['obj'].toString();
// //         await _flutterTts.speak(obj);
// //       } else {
// //         String errorMsg = jsonResponse['obj'] ?? 'Detection failed';
// //         await _flutterTts.speak("Error. $errorMsg");
// //       }
// //     } catch (e) {
// //       await _flutterTts.speak("Failed to send image");
// //       throw Exception('Failed to send image: $e');
// //     }
// //   }
// //
// //   // ------------------- UI --------------------
// //
// //   @override
// //   void dispose() {
// //     _speech.stop();
// //     _controller.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.black,
// //       body: Stack(
// //         children: [
// //           FutureBuilder<void>(
// //             future: _initializeControllerFuture,
// //             builder: (context, snapshot) {
// //               if (snapshot.connectionState == ConnectionState.done) {
// //                 return CameraPreview(_controller);
// //               } else {
// //                 return const Center(
// //                   child: Column(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: [
// //                       CircularProgressIndicator(color: Colors.white),
// //                       SizedBox(height: 20),
// //                       Text(
// //                         'Initializing Camera...',
// //                         style: TextStyle(color: Colors.white, fontSize: 18),
// //                       ),
// //                     ],
// //                   ),
// //                 );
// //               }
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_contacts/flutter_contacts.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// import 'package:flutter_gemini/flutter_gemini.dart';
// import 'package:intl/intl.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize Gemini
//   await _initializeGemini();
//
//   final cameras = await availableCameras();
//   final firstCamera = cameras.first;
//   runApp(BlindDetectionApp(camera: firstCamera));
// }
//
// Future<void> _initializeGemini() async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   String? savedApiKey = prefs.getString('gemini_api_key');
//
//   if (savedApiKey != null && savedApiKey.isNotEmpty) {
//     Gemini.init(apiKey: savedApiKey);
//   } else {
//     print('No Gemini API key found. Will prompt user.');
//   }
// }
//
// class BlindDetectionApp extends StatelessWidget {
//   final CameraDescription camera;
//   const BlindDetectionApp({super.key, required this.camera});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Blind Detection',
//       theme: ThemeData(
//         primaryColor: const Color(0xFF6C63FF),
//         useMaterial3: true,
//       ),
//       home: BlindDetectionPage(camera: camera),
//     );
//   }
// }
//
// class BlindDetectionPage extends StatefulWidget {
//   final CameraDescription camera;
//   const BlindDetectionPage({super.key, required this.camera});
//
//   @override
//   _BlindDetectionPageState createState() => _BlindDetectionPageState();
// }
//
// class _BlindDetectionPageState extends State<BlindDetectionPage> {
//   late CameraController _controller;
//   late Future<void> _initializeControllerFuture;
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final FlutterTts _flutterTts = FlutterTts();
//
//   bool _isListening = false;
//   bool _speechInitialized = false;
//   bool _isCapturing = false;
//   bool _listening = false;
//   bool _autoSpeak = true;
//   bool _permissionDenied = false;
//
//   String _lastWords = '';
//   String? _blindId;
//   String _last = 'Waiting for SMS...';
//
//   int _lastMsgId = 1;
//   int _volumePressCount = 0;
//   Timer? _volumePressTimer;
//
//   static const MethodChannel _methodChannel =
//   MethodChannel('com.example.sms_notification_reader/channel');
//   static const EventChannel _eventChannel =
//   EventChannel('com.example.sms_notification_reader/events');
//   static const MethodChannel _volumeChannel =
//   MethodChannel('com.example.volumeWatcher');
//
//   @override
//   void initState() {
//     super.initState();
//     _loadBlindId();
//     _initializeCamera();
//     _initSpeech();
//     _initTTS();
//     _requestAndStart();
//     _setupVolumeListener();
//
//     Timer.periodic(const Duration(seconds: 3), (timer) {
//       _checkForMessages();
//     });
//   }
//
//   void _setupVolumeListener() {
//     _volumeChannel.setMethodCallHandler((call) async {
//       if (call.method == 'volumeChanged') {
//         _handleVolumePress();
//       }
//       return null;
//     });
//   }
//
//   void _handleVolumePress() {
//     if (_volumePressTimer != null && _volumePressTimer!.isActive) {
//       _volumePressTimer!.cancel();
//     }
//
//     _volumePressCount++;
//
//     if (_volumePressCount >= 3) {
//       _navigateToMemoryPage();
//       return;
//     }
//
//     _volumePressTimer = Timer(const Duration(seconds: 2), () {
//       _volumePressCount = 0;
//     });
//   }
//
//   Future<void> _navigateToMemoryPage() async {
//     await _stopAllActivities();
//     _volumePressCount = 0;
//
//     if (mounted) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => MemoryRecallPage()),
//       );
//     }
//   }
//
//   Future<void> _stopAllActivities() async {
//     try {
//       if (_speech.isListening) {
//         await _speech.stop();
//       }
//       await _flutterTts.stop();
//       if (_isCapturing) {
//         _isCapturing = false;
//       }
//       _volumePressTimer?.cancel();
//     } catch (e) {
//       print("Error stopping activities: $e");
//     }
//   }
//
//   Future<void> _checkForMessages() async {
//     if (_blindId == null) return;
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       if (url == null) return;
//
//       final response = await http.post(
//         Uri.parse("$url/blind_view_message/"),
//         body: {
//           "nid": _lastMsgId.toString(),
//           "blind_id": _blindId!,
//         },
//       );
//
//       final data = json.decode(response.body);
//
//       if (data["status"] == "ok" && data["obj"] != null) {
//         String msg = data["obj"].toString();
//         int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;
//
//         await _flutterTts.speak(msg);
//         _lastMsgId = newId + 1;
//       }
//     } catch (e) {
//       // ignore errors to avoid crash
//     }
//   }
//
//   Future<void> _speakSms(String address, String body) async {
//     if (!_autoSpeak) return;
//     try {
//       String name = await _fetchContactName(address);
//       String message = "New SMS from $name. Message: $body";
//       await _flutterTts.speak(message);
//     } catch (e) {}
//   }
//
//   Future<String> _fetchContactName(String address) async {
//     try {
//       if (!await FlutterContacts.requestPermission(readonly: true)) {
//         setState(() => _permissionDenied = true);
//         return address;
//       }
//       final contacts = await FlutterContacts.getContacts(withProperties: true);
//       for (var contact in contacts) {
//         for (var phone in contact.phones) {
//           String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
//           String normalizedAddress = address.replaceAll(RegExp(r'[\s\-\+]'), '');
//           if (normalizedPhone.endsWith(normalizedAddress) ||
//               normalizedAddress.endsWith(normalizedPhone)) {
//             return contact.displayName;
//           }
//         }
//       }
//       return address;
//     } catch (e) {
//       return address;
//     }
//   }
//
//   Future<void> _requestAndStart() async {
//     await Permission.sms.request();
//     await Permission.audio.request();
//     await Permission.contacts.request();
//
//     try {
//       await _methodChannel.invokeMethod('startSmsListener');
//       if (!_listening) {
//         _eventChannel.receiveBroadcastStream().listen((dynamic event) async {
//           if (event is Map) {
//             final address = event['address']?.toString() ?? 'Unknown';
//             final body = event['body']?.toString() ?? '';
//             setState(() => _last = 'From: $address\nMessage: $body');
//             await _speakSms(address, body);
//           }
//         });
//       }
//       setState(() => _listening = true);
//     } on PlatformException catch (e) {
//       setState(() => _last = 'Failed to start listener: ${e.message}');
//     }
//   }
//
//   Future<void> _loadBlindId() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     setState(() => _blindId = sh.getString('blind_id'));
//   }
//
//   void _initializeCamera() {
//     _controller = CameraController(widget.camera, ResolutionPreset.high);
//     _initializeControllerFuture = _controller.initialize().then((_) {
//       if (mounted) setState(() {});
//     });
//   }
//
//   void _initTTS() async {
//     await _flutterTts.setLanguage("en-US");
//     await _flutterTts.setPitch(1.0);
//     await _flutterTts.setSpeechRate(0.5);
//   }
//
//   void _initSpeech() async {
//     bool available = await _speech.initialize(
//       onStatus: (status) {
//         setState(() => _isListening = status == 'listening');
//         if (status == 'done' || status == 'notListening') {
//           Future.delayed(const Duration(milliseconds: 100), () {
//             if (mounted) _startListening();
//           });
//         }
//       },
//       onError: (error) {
//         Future.delayed(const Duration(seconds: 2), () {
//           if (mounted) _startListening();
//         });
//       },
//     );
//     if (available) {
//       setState(() => _speechInitialized = true);
//       _startListening();
//     }
//   }
//
//   void _startListening() {
//     if (!_speechInitialized || _speech.isListening) return;
//
//     _speech.listen(
//       onResult: (result) {
//         setState(() => _lastWords = result.recognizedWords.toLowerCase().trim());
//
//         if (!_isCapturing) {
//           if (_lastWords.contains('detect')) {
//             _captureAndSendImage('object');
//           } else if (_lastWords.contains('currency')) {
//             _captureAndSendImage('currency');
//           } else if (_lastWords.contains('face')) {
//             _captureAndSendImage('face');
//           } else if (_lastWords.contains('ocr')) {
//             _captureAndSendImage('ocr');
//           } else if (_lastWords.contains('caption')) {
//             _captureAndSendImage('caption');
//           }
//         }
//       },
//       listenFor: const Duration(minutes: 1),
//       pauseFor: const Duration(seconds: 3),
//       partialResults: true,
//       localeId: 'en_US',
//       cancelOnError: true,
//       listenMode: stt.ListenMode.dictation,
//     );
//   }
//
//   Future<void> _captureAndSendImage(String type) async {
//     if (_isCapturing) return;
//
//     setState(() {
//       _isCapturing = true;
//       _lastWords = 'Capturing image for $type...';
//     });
//
//     await _flutterTts.speak("Capturing image for $type");
//
//     try {
//       await _initializeControllerFuture;
//       XFile imageFile = await _controller.takePicture();
//       File image = File(imageFile.path);
//
//       if (type == 'ocr') {
//         await _performLocalOCR(image);
//       } else {
//         await _sendImageToServer(image, type);
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
//     } finally {
//       setState(() => _isCapturing = false);
//       Future.delayed(const Duration(seconds: 1), () {
//         if (mounted) _startListening();
//       });
//     }
//   }
//
//   Future<void> _performLocalOCR(File image) async {
//     try {
//       final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
//       final inputImage = InputImage.fromFile(image);
//
//       final RecognizedText recognizedText =
//       await textRecognizer.processImage(inputImage);
//
//       String extracted = recognizedText.text.trim();
//
//       if (extracted.isEmpty) {
//         await _flutterTts.speak("No text found");
//         Fluttertoast.showToast(
//             msg: "No text detected", backgroundColor: Colors.red);
//       } else {
//         await _flutterTts.speak("Text detected is: $extracted");
//         Fluttertoast.showToast(msg: extracted, backgroundColor: Colors.green);
//       }
//
//       await textRecognizer.close();
//     } catch (e) {
//       Fluttertoast.showToast(msg: "OCR Error: $e", backgroundColor: Colors.red);
//       await _flutterTts.speak("OCR failed");
//     }
//   }
//
//   Future<void> _sendImageToServer(File image, String type) async {
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       if (url == null) throw Exception('Server URL not found');
//       if (_blindId == null) throw Exception('Blind ID not found');
//
//       String endpoint = '';
//       if (type == 'object') {
//         endpoint = '$url/blind_detect_image/';
//       } else if (type == 'currency') {
//         endpoint = '$url/blind_currency_detect/';
//       } else if (type == 'face') {
//         endpoint = '$url/blind_face_detect/';
//       } else if (type == 'caption') {
//         endpoint = '$url/blind_caption/';
//       }
//
//       var request = http.MultipartRequest('POST', Uri.parse(endpoint));
//       request.fields['blind_id'] = _blindId!;
//       request.files.add(await http.MultipartFile.fromPath('image', image.path));
//
//       var response = await request.send();
//       var responseData = await response.stream.bytesToString();
//       var jsonResponse = json.decode(responseData);
//
//       if (response.statusCode == 200 && jsonResponse['status'] == 'ok') {
//         String obj = jsonResponse['obj'].toString();
//         await _flutterTts.speak(obj);
//       } else {
//         String errorMsg = jsonResponse['obj'] ?? 'Detection failed';
//         await _flutterTts.speak("Error. $errorMsg");
//       }
//     } catch (e) {
//       await _flutterTts.speak("Failed to send image");
//       throw Exception('Failed to send image: $e');
//     }
//   }
//
//   @override
//   void dispose() {
//     _stopAllActivities();
//     _volumePressTimer?.cancel();
//     _speech.stop();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           FutureBuilder<void>(
//             future: _initializeControllerFuture,
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.done) {
//                 return CameraPreview(_controller);
//               } else {
//                 return const Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CircularProgressIndicator(color: Colors.white),
//                       SizedBox(height: 20),
//                       Text(
//                         'Initializing Camera...',
//                         style: TextStyle(color: Colors.white, fontSize: 18),
//                       ),
//                     ],
//                   ),
//                 );
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // MemoryRecallPage remains exactly as you provided
// class MemoryRecallApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Memory Recall Assistant',
//       theme: ThemeData(
//         primaryColor: const Color(0xFF6C63FF),
//         scaffoldBackgroundColor: Colors.black,
//         useMaterial3: true,
//       ),
//       home: MemoryRecallPage(),
//     );
//   }
// }
//
// class MemoryRecallPage extends StatefulWidget {
//   @override
//   _MemoryRecallPageState createState() => _MemoryRecallPageState();
// }
//
// class _MemoryRecallPageState extends State<MemoryRecallPage> {
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final FlutterTts _flutterTts = FlutterTts();
//   final Gemini _gemini = Gemini.instance;
//   final TextEditingController _questionController = TextEditingController();
//
//   String _tempApiKey = '';
//   bool _speechInitialized = false;
//   bool _isListening = false;
//   bool _isProcessing = false;
//   bool _isLoadingCaptions = false;
//   String _lastQuestion = '';
//   String? _blindId;
//   String _currentAnswer = 'Ask me about your memories...';
//
//   List<Map<String, String>> _captions = [];
//   List<Map<String, String>> _filteredCaptions = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _initTTS();
//     _initSpeech();
//     _loadBlindId();
//   }
//
//   Future<void> _loadBlindId() async {
//     SharedPreferences sh = await SharedPreferences.getInstance();
//     setState(() => _blindId = sh.getString('blind_id'));
//     if (_blindId != null) {
//       _loadCaptions();
//     } else {
//       await _flutterTts.speak("Please log in first to access your memories.");
//     }
//   }
//
//   void _initTTS() async {
//     await _flutterTts.setLanguage("en-US");
//     await _flutterTts.setPitch(1.0);
//     await _flutterTts.setSpeechRate(0.5);
//     await _flutterTts.setVolume(1.0);
//   }
//
//   void _initSpeech() async {
//     bool available = await _speech.initialize(
//       onStatus: (status) {
//         setState(() => _isListening = status == 'listening');
//         if (status == 'done' || status == 'notListening') {
//           Future.delayed(const Duration(milliseconds: 100), () {
//             if (mounted) _startListening();
//           });
//         }
//       },
//       onError: (error) {
//         Future.delayed(const Duration(seconds: 2), () {
//           if (mounted) _startListening();
//         });
//       },
//     );
//     if (available) {
//       setState(() => _speechInitialized = true);
//       _startListening();
//     }
//   }
//
//   Future<void> _loadCaptions() async {
//     if (_blindId == null) return;
//
//     setState(() => _isLoadingCaptions = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String? url = sh.getString('url');
//       if (url == null) throw Exception('Server URL not found');
//
//       final response = await http.post(
//         Uri.parse("$url/blind_get_captions/"),
//         body: {"blind_id": _blindId!},
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data["status"] == "ok") {
//           List<dynamic> captionList = data["captions"] ?? [];
//           _captions = captionList.map<Map<String, String>>((item) {
//             String date = item['date'] ?? '';
//             String time = item['time'] ?? '';
//             String captionText = item['caption'] ?? '';
//             String timestamp = _createTimestamp(date, time);
//
//             return {
//               'timestamp': timestamp,
//               'date': date,
//               'time': time,
//               'caption': captionText,
//             };
//           }).toList();
//
//           _captions.sort((a, b) {
//             DateTime? dateA = _parseDateTime(a['date']!, a['time']!);
//             DateTime? dateB = _parseDateTime(b['date']!, b['time']!);
//             if (dateA == null || dateB == null) return 0;
//             return dateB.compareTo(dateA);
//           });
//
//           _filteredCaptions = List.from(_captions);
//
//           if (_captions.isNotEmpty) {
//             await _flutterTts.speak(
//                 "Welcome! I have loaded ${_captions.length} of your memories. "
//                     "You can ask me questions like: Did I see an iPhone yesterday? "
//                     "What did I capture today? Tell me about my recent memories. "
//                     "Or ask about specific dates like: What did I see on December 27th?"
//             );
//           } else {
//             await _flutterTts.speak(
//                 "Welcome! You don't have any saved memories yet. "
//                     "Start capturing images to build your memory bank."
//             );
//           }
//         }
//       } else {
//         throw Exception('Failed to load captions: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error loading captions: $e');
//       await _flutterTts.speak("Failed to load your memories. Please check your internet connection.");
//     } finally {
//       setState(() => _isLoadingCaptions = false);
//     }
//   }
//
//   String _createTimestamp(String date, String time) {
//     try {
//       return "$date $time";
//     } catch (e) {
//       return date;
//     }
//   }
//
//   DateTime? _parseDateTime(String date, String time) {
//     try {
//       String dateStr = date.trim();
//       String timeStr = time.trim();
//
//       if (dateStr.contains('-') && timeStr.contains(':')) {
//         return DateTime.parse("$dateStr $timeStr");
//       }
//
//       List<String> dateParts = dateStr.split('-');
//       if (dateParts.length == 3) {
//         int year = int.tryParse(dateParts[0]) ?? DateTime.now().year;
//         int month = int.tryParse(dateParts[1]) ?? 1;
//         int day = int.tryParse(dateParts[2]) ?? 1;
//
//         List<String> timeParts = timeStr.split(':');
//         int hour = timeParts.length > 0 ? int.tryParse(timeParts[0]) ?? 0 : 0;
//         int minute = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;
//         int second = timeParts.length > 2 ? int.tryParse(timeParts[2]) ?? 0 : 0;
//
//         return DateTime(year, month, day, hour, minute, second);
//       }
//     } catch (e) {
//       print('Error parsing date/time: $date $time - $e');
//     }
//     return null;
//   }
//
//   void _startListening() {
//     if (!_speechInitialized || _speech.isListening || _isProcessing) return;
//
//     _speech.listen(
//       onResult: (result) {
//         String question = result.recognizedWords.trim();
//         if (question.isNotEmpty) {
//           setState(() => _lastQuestion = question);
//           _handleQuestion(question);
//         }
//       },
//       listenFor: const Duration(seconds: 10),
//       pauseFor: const Duration(seconds: 3),
//       partialResults: false,
//       localeId: 'en_US',
//       cancelOnError: true,
//       listenMode: stt.ListenMode.dictation,
//     );
//   }
//
//   Future<void> _handleQuestion(String question) async {
//     if (_isProcessing || _captions.isEmpty) {
//       if (_captions.isEmpty) {
//         await _flutterTts.speak("You don't have any memories yet. Start capturing images first.");
//       }
//       return;
//     }
//
//     setState(() {
//       _isProcessing = true;
//       _currentAnswer = 'Thinking...';
//     });
//
//     try {
//       _filterCaptionsByQuestion(question);
//
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String? apiKey = prefs.getString('gemini_api_key');
//
//       if (apiKey == null || apiKey.isEmpty || _filteredCaptions.isEmpty) {
//         String simpleAnswer = _generateSimpleAnswer(question);
//         setState(() => _currentAnswer = simpleAnswer);
//         await _flutterTts.speak(simpleAnswer);
//       } else {
//         String context = _createContextFromCaptions();
//         String answer = await _getGeminiAnswer(question, context);
//         setState(() => _currentAnswer = answer);
//         await _flutterTts.speak(answer);
//       }
//
//     } catch (e) {
//       print('Error processing question: $e');
//       String errorMsg = "Sorry, I couldn't process that question. Please try again.";
//       setState(() => _currentAnswer = errorMsg);
//       await _flutterTts.speak(errorMsg);
//     } finally {
//       setState(() => _isProcessing = false);
//     }
//   }
//
//   void _filterCaptionsByQuestion(String question) {
//     if (question.isEmpty) {
//       _filteredCaptions = List.from(_captions);
//       return;
//     }
//
//     String lowerQuestion = question.toLowerCase();
//     DateTime? specificDate = _extractDateFromQuestion(lowerQuestion);
//     if (specificDate != null) {
//       _filterSpecificDateCaptions(specificDate);
//       return;
//     }
//
//     if (lowerQuestion.contains('today')) {
//       _filterTodayCaptions();
//     } else if (lowerQuestion.contains('yesterday')) {
//       _filterYesterdayCaptions();
//     } else if (lowerQuestion.contains('last week') || lowerQuestion.contains('this week')) {
//       _filterWeekCaptions();
//     } else if (lowerQuestion.contains('month')) {
//       _filterMonthCaptions();
//     } else {
//       List<String> keywords = _extractKeywords(lowerQuestion);
//       _filteredCaptions = _captions.where((caption) {
//         String lowerCaption = caption['caption']!.toLowerCase();
//         return keywords.any((keyword) => lowerCaption.contains(keyword));
//       }).toList();
//     }
//   }
//
//   DateTime? _extractDateFromQuestion(String question) {
//     try {
//       String cleanedQuestion = question.replaceAll(RegExp(r'(what|did|do|see|saw|on|at|in|the)'), '').trim();
//
//       List<RegExp> patterns = [
//         RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{4})'),
//         RegExp(r'(\d{1,2})[/-](\d{1,2})(?!\d)'),
//         RegExp(r'(january|february|march|april|may|june|july|august|september|october|november|december)\s+(\d{1,2})', caseSensitive: false),
//         RegExp(r'(\d{1,2})\s+(january|february|march|april|may|june|july|august|september|october|november|december)', caseSensitive: false),
//         RegExp(r'(\d{1,2})(?:st|nd|rd|th)?\s+(january|february|march|april|may|june|july|august|september|october|november|december)', caseSensitive: false),
//         RegExp(r'(january|february|march|april|may|june|july|august|september|october|november|december)\s+(\d{4})', caseSensitive: false),
//       ];
//
//       for (var pattern in patterns) {
//         var match = pattern.firstMatch(cleanedQuestion);
//         if (match != null) {
//           if (pattern == patterns[0]) {
//             int day = int.parse(match.group(1)!);
//             int month = int.parse(match.group(2)!);
//             int year = int.parse(match.group(3)!);
//             return DateTime(year, month, day);
//           } else if (pattern == patterns[1]) {
//             int day = int.parse(match.group(1)!);
//             int month = int.parse(match.group(2)!);
//             int year = DateTime.now().year;
//             return DateTime(year, month, day);
//           } else if (pattern == patterns[2] || pattern == patterns[3] || pattern == patterns[4]) {
//             int day;
//             String monthStr;
//
//             if (pattern == patterns[2]) {
//               monthStr = match.group(1)!.toLowerCase();
//               day = int.parse(match.group(2)!);
//             } else {
//               day = int.parse(match.group(1)!);
//               monthStr = match.group(2)!.toLowerCase();
//             }
//
//             Map<String, int> months = {
//               'january': 1, 'february': 2, 'march': 3, 'april': 4,
//               'may': 5, 'june': 6, 'july': 7, 'august': 8,
//               'september': 9, 'october': 10, 'november': 11, 'december': 12
//             };
//
//             int month = months[monthStr]!;
//             int year = DateTime.now().year;
//             return DateTime(year, month, day);
//           } else if (pattern == patterns[5]) {
//             String monthStr = match.group(1)!.toLowerCase();
//             int year = int.parse(match.group(2)!);
//
//             Map<String, int> months = {
//               'january': 1, 'february': 2, 'march': 3, 'april': 4,
//               'may': 5, 'june': 6, 'july': 7, 'august': 8,
//               'september': 9, 'october': 10, 'november': 11, 'december': 12
//             };
//
//             int month = months[monthStr]!;
//             return DateTime(year, month, 1);
//           }
//         }
//       }
//
//       RegExp relativePattern = RegExp(r'(\d+)\s+(day|week|month|year)s?\s+ago', caseSensitive: false);
//       var relativeMatch = relativePattern.firstMatch(question);
//       if (relativeMatch != null) {
//         int amount = int.parse(relativeMatch.group(1)!);
//         String unit = relativeMatch.group(2)!.toLowerCase();
//
//         DateTime now = DateTime.now();
//         switch (unit) {
//           case 'day':
//             return now.subtract(Duration(days: amount));
//           case 'week':
//             return now.subtract(Duration(days: amount * 7));
//           case 'month':
//             return DateTime(now.year, now.month - amount, now.day);
//           case 'year':
//             return DateTime(now.year - amount, now.month, now.day);
//         }
//       }
//
//       return null;
//     } catch (e) {
//       print('Error extracting date: $e');
//       return null;
//     }
//   }
//
//   void _filterSpecificDateCaptions(DateTime targetDate) {
//     _filteredCaptions = _captions.where((caption) {
//       DateTime? captionDate = _parseDateTime(caption['date']!, caption['time']!);
//       if (captionDate == null) return false;
//
//       return captionDate.year == targetDate.year &&
//           captionDate.month == targetDate.month &&
//           captionDate.day == targetDate.day;
//     }).toList();
//   }
//
//   List<String> _extractKeywords(String question) {
//     Set<String> stopWords = {
//       'did', 'do', 'see', 'saw', 'have', 'has', 'what', 'when', 'where',
//       'which', 'who', 'whom', 'why', 'how', 'a', 'an', 'the', 'and',
//       'or', 'but', 'in', 'on', 'at', 'by', 'with', 'about', 'against',
//       'on', 'at', 'in', 'the', 'of', 'january', 'february', 'march',
//       'april', 'may', 'june', 'july', 'august', 'september', 'october',
//       'november', 'december', 'today', 'yesterday', 'tomorrow', 'week',
//       'month', 'year', 'ago', 'last', 'this', 'next'
//     };
//
//     return question.split(' ')
//         .where((word) => word.length > 2 && !stopWords.contains(word.toLowerCase()))
//         .toList();
//   }
//
//   void _filterTodayCaptions() {
//     DateTime today = DateTime.now();
//     _filteredCaptions = _captions.where((caption) {
//       DateTime? captionDate = _parseDateTime(caption['date']!, caption['time']!);
//       if (captionDate == null) return false;
//       return captionDate.year == today.year &&
//           captionDate.month == today.month &&
//           captionDate.day == today.day;
//     }).toList();
//   }
//
//   void _filterYesterdayCaptions() {
//     DateTime yesterday = DateTime.now().subtract(Duration(days: 1));
//     _filteredCaptions = _captions.where((caption) {
//       DateTime? captionDate = _parseDateTime(caption['date']!, caption['time']!);
//       if (captionDate == null) return false;
//       return captionDate.year == yesterday.year &&
//           captionDate.month == yesterday.month &&
//           captionDate.day == yesterday.day;
//     }).toList();
//   }
//
//   void _filterWeekCaptions() {
//     DateTime weekAgo = DateTime.now().subtract(Duration(days: 7));
//     _filteredCaptions = _captions.where((caption) {
//       DateTime? captionDate = _parseDateTime(caption['date']!, caption['time']!);
//       if (captionDate == null) return false;
//       return captionDate.isAfter(weekAgo);
//     }).toList();
//   }
//
//   void _filterMonthCaptions() {
//     DateTime monthAgo = DateTime.now().subtract(Duration(days: 30));
//     _filteredCaptions = _captions.where((caption) {
//       DateTime? captionDate = _parseDateTime(caption['date']!, caption['time']!);
//       if (captionDate == null) return false;
//       return captionDate.isAfter(monthAgo);
//     }).toList();
//   }
//
//   String _generateSimpleAnswer(String question) {
//     if (_filteredCaptions.isEmpty) {
//       DateTime? specificDate = _extractDateFromQuestion(question.toLowerCase());
//       if (specificDate != null) {
//         String formattedDate = _formatDateForDisplay(specificDate);
//         return "I couldn't find any memories from $formattedDate.";
//       }
//       return "I couldn't find any memories matching your question.";
//     }
//
//     String lowerQuestion = question.toLowerCase();
//     DateTime? specificDate = _extractDateFromQuestion(lowerQuestion);
//
//     if (_filteredCaptions.length == 1) {
//       var caption = _filteredCaptions.first;
//       String timeAgo = _getTimeAgo(caption['date']!, caption['time']!);
//
//       if (specificDate != null) {
//         String formattedDate = _formatDateForDisplay(specificDate);
//         return "On $formattedDate, you saw ${caption['caption']}.";
//       }
//
//       return "Yes, you saw ${caption['caption']} $timeAgo.";
//     } else {
//       var firstCaption = _filteredCaptions.first;
//       String timeAgo = _getTimeAgo(firstCaption['date']!, firstCaption['time']!);
//
//       if (specificDate != null) {
//         String formattedDate = _formatDateForDisplay(specificDate);
//         return "I found ${_filteredCaptions.length} memories from $formattedDate. "
//             "Including: ${firstCaption['caption']}";
//       }
//
//       return "I found ${_filteredCaptions.length} memories. "
//           "Most recent was ${firstCaption['caption']} $timeAgo.";
//     }
//   }
//
//   String _formatDateForDisplay(DateTime date) {
//     return DateFormat('MMMM d, yyyy').format(date);
//   }
//
//   String _getTimeAgo(String date, String time) {
//     try {
//       DateTime? captionDate = _parseDateTime(date, time);
//       if (captionDate == null) return 'previously';
//
//       Duration difference = DateTime.now().difference(captionDate);
//
//       if (difference.inDays > 365) {
//         int years = (difference.inDays / 365).floor();
//         return '$years year${years > 1 ? 's' : ''} ago';
//       } else if (difference.inDays > 30) {
//         int months = (difference.inDays / 30).floor();
//         return '$months month${months > 1 ? 's' : ''} ago';
//       } else if (difference.inDays > 0) {
//         return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
//       } else if (difference.inHours > 0) {
//         return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
//       } else if (difference.inMinutes > 0) {
//         return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
//       } else {
//         return 'just now';
//       }
//     } catch (e) {
//       return 'previously';
//     }
//   }
//
//   String _createContextFromCaptions() {
//     if (_filteredCaptions.isEmpty) {
//       return "No relevant memories found.";
//     }
//
//     StringBuffer context = StringBuffer();
//     context.write("Here are the user's image captions with timestamps:\n\n");
//
//     for (var caption in _filteredCaptions.take(15)) {
//       String timeAgo = _getTimeAgo(caption['date']!, caption['time']!);
//       context.write("• $timeAgo - ${caption['caption']}\n");
//     }
//
//     if (_filteredCaptions.length > 15) {
//       context.write("\n... and ${_filteredCaptions.length - 15} more memories.");
//     }
//
//     return context.toString();
//   }
//
//   Future<String> _getGeminiAnswer(String question, String context) async {
//     final prompt = """
// You are a helpful assistant for a visually impaired person.
// You help them recall their memories based on image captions they've captured.
//
// Context (User's image captions with timestamps):
// $context
//
// User's question: "$question"
//
// Instructions:
// 1. Answer in a clear, conversational, and helpful manner
// 2. Speak directly to the user (use "you" and "your")
// 3. If relevant captions exist, mention specific details and timings
// 4. If no relevant captions exist, say so politely
// 5. Keep answers concise but informative (1-3 sentences)
// 6. Focus on answering what was asked, don't add extra information
// 7. Use simple, clear language suitable for a visually impaired person
//
// Now answer the user's question directly:
// """;
//
//     try {
//       final response = await _gemini.text(prompt);
//       return response?.output ?? "I couldn't generate an answer. Please try again.";
//     } catch (e) {
//       print('Gemini Error: $e');
//       return _generateSimpleAnswer(question);
//     }
//   }
//
//   void _askQuestion() {
//     String question = _questionController.text.trim();
//     if (question.isNotEmpty) {
//       _questionController.clear();
//       FocusScope.of(context).unfocus();
//       _handleQuestion(question);
//     }
//   }
//
//   Future<void> _clearCache() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.remove('gemini_api_key');
//     setState(() {
//       _captions = [];
//       _filteredCaptions = [];
//       _currentAnswer = 'Ask me about your memories...';
//     });
//     await _flutterTts.speak("Cache cleared. Please restart the app.");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Memory Recall Assistant'),
//         backgroundColor: Color(0xFF6C63FF),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.refresh),
//             onPressed: _loadCaptions,
//             tooltip: 'Reload memories',
//           ),
//         ],
//       ),
//       body: InkWell(
//         onTap: (){
//           if (_isListening) {
//             _speech.stop();
//           } else {
//             _startListening();
//           }
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             children: [
//               Card(
//                 elevation: 4,
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Ask about your memories:',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey[700],
//                         ),
//                       ),
//                       SizedBox(height: 10),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextField(
//                               controller: _questionController,
//                               decoration: InputDecoration(
//                                 hintText: 'e.g., Did I see an iPhone yesterday?',
//                                 border: OutlineInputBorder(),
//                                 suffixIcon: IconButton(
//                                   icon: Icon(Icons.send),
//                                   onPressed: _askQuestion,
//                                 ),
//                               ),
//                               onSubmitted: (_) => _askQuestion(),
//                             ),
//                           ),
//                           SizedBox(width: 10),
//                           FloatingActionButton.small(
//                             onPressed: () {
//                               if (_isListening) {
//                                 _speech.stop();
//                               } else {
//                                 _startListening();
//                               }
//                             },
//                             backgroundColor: _isListening ? Colors.red : Color(0xFF6C63FF),
//                             child: Icon(
//                               _isListening ? Icons.mic_off : Icons.mic,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                       if (_lastQuestion.isNotEmpty)
//                         Padding(
//                           padding: const EdgeInsets.only(top: 8.0),
//                           child: Text(
//                             'Last question: "$_lastQuestion"',
//                             style: TextStyle(
//                               fontStyle: FontStyle.italic,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//
//               SizedBox(height: 20),
//
//               Expanded(
//                 child: Card(
//                   elevation: 4,
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Icon(Icons.record_voice_over, color: Color(0xFF6C63FF)),
//                             SizedBox(width: 10),
//                             Text(
//                               'Answer:',
//                               style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             Spacer(),
//                             if (_isProcessing)
//                               SizedBox(
//                                 width: 20,
//                                 height: 20,
//                                 child: CircularProgressIndicator(strokeWidth: 2),
//                               ),
//                           ],
//                         ),
//                         SizedBox(height: 15),
//                         Expanded(
//                           child: SingleChildScrollView(
//                             child: Text(
//                               _currentAnswer,
//                               style: TextStyle(fontSize: 16, height: 1.5),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//
//               SizedBox(height: 20),
//
//               Card(
//                 elevation: 4,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12.0),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildStat('Total Memories', _captions.length.toString()),
//                       _buildStat('Relevant', _filteredCaptions.length.toString()),
//                       _buildStat('Status', _isLoadingCaptions ? 'Loading...' : 'Ready'),
//                     ],
//                   ),
//                 ),
//               ),
//
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Text(
//                   'Say: "Did I see..." or "What did I capture on [date]..."',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: Colors.grey[600],
//                     fontStyle: FontStyle.italic,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStat(String title, String value) {
//     return Column(
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 12,
//             color: Colors.grey[600],
//           ),
//         ),
//         SizedBox(height: 4),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF6C63FF),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   void dispose() {
//     _speech.stop();
//     _flutterTts.stop();
//     _questionController.dispose();
//     super.dispose();
//   }
// }

import 'dart:convert';
import 'dart:io';
import 'dart:async';   // <<< ADDED
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

// GOOGLE ML KIT OCR
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:vlm/Videocall.dart';

void main() async {
  // Gemini.init(
  //   apiKey: "AIzaSyCX9zECZMJX3xKNl-icIXEkqcQ6dv17CJQ",
  // );
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  final firstCamera = cameras.first;

  runApp(BlindDetectionApp(camera: firstCamera));
}

class BlindDetectionApp extends StatelessWidget {
  final CameraDescription camera;

  const BlindDetectionApp({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Blind Detection',
      theme: ThemeData(
        primaryColor: const Color(0xFF6C63FF),
        useMaterial3: true,
      ),
      home: BlindDetectionPage(camera: camera),
    );
  }
}

class BlindDetectionPage extends StatefulWidget {
  final CameraDescription camera;

  const BlindDetectionPage({super.key, required this.camera});

  @override
  _BlindDetectionPageState createState() => _BlindDetectionPageState();
}

class _BlindDetectionPageState extends State<BlindDetectionPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  bool _speechInitialized = false;
  bool _isCapturing = false;
  bool _showStatus = true;
  bool _listening = false;
  bool _autoSpeak = true;
  bool _permissionDenied = false;

  String _lastWords = '';
  String? _blindId;
  String _last = 'Waiting for SMS...';

  int _lastMsgId = 1; // <<< ADDED (track last message ID)

  static const MethodChannel _methodChannel =
  MethodChannel('com.example.sms_notification_reader/channel');
  static const EventChannel _eventChannel =
  EventChannel('com.example.sms_notification_reader/events');
  bool _hasCallPermission = false;

  Future<void> _checkPermissions() async {
    var status = await Permission.phone.status;
    setState(() {
      _hasCallPermission = status.isGranted;
    });
  }

  Future<void> _requestPermissions() async {
    await Permission.phone.request();
    await _checkPermissions();
  }

  Future<void> _makeDirectCall(String number) async {
    if (!_hasCallPermission) {
      await _requestPermissions();
      return;
    }

    bool? res = await FlutterPhoneDirectCaller.callNumber(number);
    if (res != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to make call')),
      );
    }
  }

  // ---------------- AGORA ----------------
  late RtcEngine _agoraEngine;
  bool _inVideoCall = false;
  int? _remoteUid;

  static const String _agoraAppId = "f96965cef80149539f568dfdee346bf6";
  static const String _agoraToken = "007eJxTYFj5g2nyG/2l+yS1jONqGbMiDu0STS59UcvascPd+q2R0jwFhjRLM0sz0+TUNAsDQxNLU2PLNFMzi5S0lNRUYxOzpDQz6d6KzIZARobQHG0WRgYIBPHZGBKTkg2NjBkYAAWlHUo=";
  static const String _agoraChannel = "abc123";



  bool _localUserJoined = false;
  Future<void> _startVideoCall() async {
    if (_inVideoCall) return;

    await _flutterTts.speak("Starting video call");

    await [Permission.camera, Permission.microphone].request();

    _agoraEngine = createAgoraRtcEngine();
    await _agoraEngine.initialize(const RtcEngineContext(
      appId: _agoraAppId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));
    _agoraEngine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          debugPrint("local user ${connection.localUid} joined");
          setState(() {
            _localUserJoined = true;
          });
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          debugPrint("remote user $remoteUid joined");
          setState(() {
            _remoteUid = remoteUid;
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid,
            UserOfflineReasonType reason) {
          debugPrint("remote user $remoteUid left channel");
          setState(() {
            _remoteUid = null;
          });
        },
        onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
          debugPrint(
              '[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
        },
      ),
    );


    await _agoraEngine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _agoraEngine.enableVideo();
    await _agoraEngine.startPreview();

    await _agoraEngine.joinChannel(
      token: _agoraToken,
      channelId: _agoraChannel,
      uid: 0,
      options: const ChannelMediaOptions(),
    );

    setState(() => _inVideoCall = true);
  }

  Future<void> _endVideoCall() async {
    if (!_inVideoCall) return;

    await _flutterTts.speak("Ending video call");

    await _agoraEngine.leaveChannel();
    await _agoraEngine.release();


    setState(() {
      _inVideoCall = false;
      _remoteUid = null;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadBlindId();
    _initializeCamera();
    _initSpeech();
    _initTTS();
    _requestAndStart();
    _checkPermissions();


    // <<< ADDED — CHECK FOR NEW SERVER MESSAGES EVERY 3 SECONDS
    Timer.periodic(const Duration(seconds: 3), (timer) {
      _checkForMessages();
    });
  }

  String carenum="";

  // ------------------- CHECK SERVER MESSAGES --------------------
  Future<void> _checkForMessages() async {
    if (_blindId == null) return;

    try {
      LocationData? locationData = await _getCurrentLocation();
      if (locationData == null) return;

      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      if (url == null) return;

      final response = await http.post(
        Uri.parse("$url/blind_view_message/"),
        body: {
          "nid": _lastMsgId.toString(),
          "blind_id": _blindId!,
          "lat": locationData.latitude.toString(),
          "long": locationData.longitude.toString(),
        },
      );

      final data = json.decode(response.body);

      // If message exists
      if (data["status"] == "ok" && data["obj"] != null) {
        String msg = data["obj"].toString();
        setState(() {
          _memoryLog=data["caption"].toString();
          carenum=data["carenum"].toString();
        });
        int newId = int.tryParse(data["nid"].toString()) ?? _lastMsgId;

        await _flutterTts.speak(msg);

        // Update last message ID from server
        _lastMsgId = newId + 1;
      }

    } catch (e) {
      // ignore errors to avoid crash
    }
  }
  String _memoryLog = """

""";
  bool _isSpeaking = false;


  // ------------------- SMS Reading --------------------

  Future<void> _speakSms(String address, String body) async {
    if (!_autoSpeak) return;
    try {
      String name = await _fetchContactName(address);
      String message = "New SMS from $name. Message: $body";
      await _flutterTts.speak(message);
    } catch (e) {}
  }

  Future<String> _fetchContactName(String address) async {
    try {
      if (!await FlutterContacts.requestPermission(readonly: true)) {
        setState(() => _permissionDenied = true);
        return address;
      }
      final contacts = await FlutterContacts.getContacts(withProperties: true);
      for (var contact in contacts) {
        print(contact.phones);
        for (var phone in contact.phones) {
          String normalizedPhone = phone.number.replaceAll(RegExp(r'[\s\-\+]'), '');
          String normalizedAddress =
          address.replaceAll(RegExp(r'[\s\-\+]'), '');
          if (normalizedPhone.endsWith(normalizedAddress) ||
              normalizedAddress.endsWith(normalizedPhone)) {
            return contact.displayName;
          }
        }
      }
      return address;
    } catch (e) {
      return address;
    }
  }

  Future<void> _requestAndStart() async {
    await Permission.sms.request();
    await Permission.audio.request();
    await Permission.contacts.request();
    await Permission.location.request();
    await Permission.locationWhenInUse.request();


    try {
      await _methodChannel.invokeMethod('startSmsListener');
      if (!_listening) {
        _eventChannel.receiveBroadcastStream().listen((dynamic event) async {
          if (event is Map) {
            final address = event['address']?.toString() ?? 'Unknown';
            final body = event['body']?.toString() ?? '';
            setState(() => _last = 'From: $address\nMessage: $body');
            await _speakSms(address, body);
          }
        });
      }
      setState(() => _listening = true);
    } on PlatformException catch (e) {
      setState(() => _last = 'Failed to start listener: ${e.message}');
    }
  }

  // ------------------- Initialization --------------------

  Future<void> _loadBlindId() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    setState(() => _blindId = sh.getString('blind_id'));
  }

  void _initializeCamera() {
    _controller = CameraController(widget.camera, ResolutionPreset.high);
    _initializeControllerFuture = _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);

    // 🔴 When TTS starts → STOP listening
    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
      if (_speech.isListening) {
        _speech.stop();
      }
    });

    // 🟢 When TTS finishes → RESTART listening
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      Future.delayed(const Duration(milliseconds: 300), () {
        _startListening();
      });
    });

    // 🔁 In case of error → restart listening
    _flutterTts.setErrorHandler((message) {
      _isSpeaking = false;
      _startListening();
    });
  }
  final Location _location = Location();

  void _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        setState(() => _isListening = status == 'listening');
        if (status == 'done' || status == 'notListening') {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) _startListening();
          });
        }
      },
      onError: (error) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _startListening();
        });
      },
    );
    if (available) {
      setState(() => _speechInitialized = true);
      _startListening();
    }
  }
  Future<LocationData?> _getCurrentLocation() async {
    bool serviceEnabled;

    serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        await _flutterTts.speak("Location service is disabled");
        return null;
      }
    }


    return await _location.getLocation();
  }


  Future<void> _sendEmergency() async {
    try {
      await _flutterTts.speak("Sending emergency alert");

      LocationData? locationData = await _getCurrentLocation();
      if (locationData == null) return;

      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');

      if (url == null || _blindId == null) {
        await _flutterTts.speak("Unable to contact emergency service");
        return;
      }

      final response = await http.post(
        Uri.parse("$url/blind_emergency/"),
        body: {
          "blind_id": _blindId!,
          "latitude": locationData.latitude.toString(),
          "longitude": locationData.longitude.toString(),
        },
      );

      if (response.statusCode == 200) {
        await _flutterTts.speak(
            "Emergency alert sent with your location");
      } else {
        await _flutterTts.speak("Failed to send emergency alert");
      }
    } catch (e) {
      await _flutterTts.speak("Emergency service not available");
    }
  }


  // ------------------- Listening & Commands --------------------

  void _startListening() {
    if (!_speechInitialized || _speech.isListening || _isSpeaking) return;

    _speech.listen(
      onResult: (result) {
        _lastWords = result.recognizedWords.toLowerCase().trim();
        print(_lastWords);

        if (!_isCapturing) {
          if (_lastWords.startsWith("say")) {
            String query =
            _lastWords.replaceFirst("say", "").trim();
            if (query.isNotEmpty) {
              _recallWithGemini(query);
            } else {
              _flutterTts.speak("Please say what to recall");
            }
          }
          else if (_lastWords.contains("detect")) {
            _captureAndSendImage("object");
          }
          else if (_lastWords.contains("emergency")) {
            _sendEmergency();
            _startVideoCall();
          }
          else if (_lastWords.contains("currency")) {
            _captureAndSendImage("currency");
          }
          else if (_lastWords.contains("face")) {
            _captureAndSendImage("face");
          }
          else if (_lastWords.contains("ocr")) {
            _captureAndSendImage("ocr");
          }
          else if (_lastWords.contains("caption")) {
            _captureAndSendImage("caption");
          }
          else if (_lastWords.contains("call")) {
            _makeDirectCall(carenum);
          }
          // else if (_lastWords.contains("video")){
          //   _startVideoCall();
          // }
        }
      },
      listenFor: const Duration(minutes: 1),
      partialResults: true,
      localeId: 'en_US',
    );
  }
  Future<void> _recallWithGemini(String userQuestion) async {
    try {
      await _flutterTts.speak("Checking your records");

      final prompt = """
You are a smart, friendly voice assistant helping a blind user recall past observations.

TODAY'S DATE:
${DateTime.now().toIso8601String()}

BEHAVIOR RULES:
- Be polite, clear, and conversational
- Speak answers as if talking to a person
- Understand phrases like:
  • today
  • yesterday
  • current time
  • current date
  • specific dates (example: 25 December 2025)
- If the user asks for current time or date, answer using TODAY'S DATE
- If the user asks for today or yesterday summary, filter records by date
- If the user asks for a specific date, answer only for that date
- First clean and normalize the messy text internally
- Use ONLY the data provided below
- If information is NOT present, say exactly: "No record found"
- Do NOT guess or invent anything

DATA (memory log):
$_memoryLog

USER QUESTION:
$userQuestion

ANSWER FORMAT:
- Short
- Spoken-friendly
- No bullet points
""";

      final response = await Gemini.instance.text(prompt);

      final answer =
          response?.output?.trim() ?? "No record found";

      await _flutterTts.speak(answer);
    } catch (e) {
      await _flutterTts.speak("Unable to recall from records");
    }
  }

  // ------------------- Image Capture --------------------

  Future<void> _captureAndSendImage(String type) async {
    if (_isCapturing) return;

    setState(() {
      _isCapturing = true;
      _showStatus = true;
      _lastWords = 'Capturing image for $type...';
    });

    await _flutterTts.speak("Capturing image for $type");

    try {
      await _initializeControllerFuture;
      XFile imageFile = await _controller.takePicture();
      File image = File(imageFile.path);

      if (type == 'ocr') {
        await _performLocalOCR(image);
      } else {
        await _sendImageToServer(image, type);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
    } finally {
      setState(() => _isCapturing = false);
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _startListening();
      });
    }
  }

  // ------------------- LOCAL OCR (Google ML Kit) --------------------

  Future<void> _performLocalOCR(File image) async {
    try {
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final inputImage = InputImage.fromFile(image);

      final RecognizedText recognizedText =
      await textRecognizer.processImage(inputImage);

      String extracted = recognizedText.text.trim();

      if (extracted.isEmpty) {
        await _flutterTts.speak("No text found");
        Fluttertoast.showToast(
            msg: "No text detected", backgroundColor: Colors.red);
      } else {
        await _flutterTts.speak("Text detected is: $extracted");
        Fluttertoast.showToast(
            msg: extracted, backgroundColor: Colors.green);
      }

      await textRecognizer.close();
    } catch (e) {
      Fluttertoast.showToast(msg: "OCR Error: $e", backgroundColor: Colors.red);
      await _flutterTts.speak("OCR failed");
    }
  }

  // ------------------- Server Upload (Object / Face / Currency) --------------------

  Future<void> _sendImageToServer(File image, String type) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      if (url == null) throw Exception('Server URL not found');
      if (_blindId == null) throw Exception('Blind ID not found');

      String endpoint = '';
      if (type == 'object') {
        endpoint = '$url/blind_detect_image/';
      } else if (type == 'currency') {
        endpoint = '$url/blind_currency_detect/';
      } else if (type == 'face') {
        endpoint = '$url/blind_face_detect/';
      }else if (type == 'caption') {
        endpoint = '$url/blind_caption/';
      }

      var request =
      http.MultipartRequest('POST', Uri.parse(endpoint));

      request.fields['blind_id'] = _blindId!;
      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      if (response.statusCode == 200 && jsonResponse['status'] == 'ok') {
        String obj = jsonResponse['obj'].toString();
        await _flutterTts.speak(obj);
      } else {
        String errorMsg = jsonResponse['obj'] ?? 'Detection failed';
        await _flutterTts.speak("Error. $errorMsg");
      }
    } catch (e) {
      await _flutterTts.speak("Failed to send image");
      throw Exception('Failed to send image: $e');
    }
  }

  // ------------------- UI --------------------

  @override
  void dispose() {
    _speech.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 🔴 Existing Camera Preview
          FutureBuilder(
            future: _initializeControllerFuture,
            builder: (_, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return CameraPreview(_controller);
              }
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
          ),

          // 🟢 Remote Video (Helper)
          if (_inVideoCall && _remoteUid != null)
            Positioned.fill(
              child: InkWell(
                onDoubleTap: (){
                  _endVideoCall();
                },
                child: AgoraVideoView(
                  controller: VideoViewController.remote(
                    rtcEngine: _agoraEngine,
                    canvas: VideoCanvas(uid: _remoteUid),
                    connection:
                    const RtcConnection(channelId: _agoraChannel),
                  ),
                ),
              ),
            ),

          // 🔵 Local Preview (Small)
          if (_inVideoCall)
            Positioned(
              right: 20,
              top: 40,
              width: 120,
              height: 160,
              child: AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine: _agoraEngine,
                  canvas: const VideoCanvas(uid: 0),
                ),
              ),
            ),

          // 🔴 End Call Button
          if (_inVideoCall)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingActionButton(
                  backgroundColor: Colors.red,
                  onPressed: _endVideoCall,
                  child: const Icon(Icons.call_end),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

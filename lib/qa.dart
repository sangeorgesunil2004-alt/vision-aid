import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';

void main(){
  runApp(Myappp());
}

class Myappp extends StatelessWidget {
  const Myappp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DirectCallScreen(),
    );
  }
}


class DirectCallScreen extends StatefulWidget {
  @override
  _DirectCallScreenState createState() => _DirectCallScreenState();
}

class _DirectCallScreenState extends State<DirectCallScreen> {
  bool _hasCallPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Direct Call')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_hasCallPermission)
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Phone permission required',
                  style: TextStyle(color: Colors.red),
                ),
              ),

            ElevatedButton(
              onPressed: () => _makeDirectCall('+1234567890'),
              child: Text('Call Emergency'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => _makeDirectCall('*100#'),
              child: Text('Check Balance'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
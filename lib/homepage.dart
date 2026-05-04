import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vlm/Videocallcomp.dart';
import 'package:vlm/emergency%20help.dart';
import 'package:vlm/send%20complaint.dart';
import 'package:vlm/send%20feedback.dart';
import 'package:vlm/view%20blind.dart';
import 'package:vlm/view%20profile.dart';
import 'package:vlm/view%20reply.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'add blind.dart';
import 'login.dart';
import 'package:http/http.dart' as http;

class CompanionHomePage extends StatefulWidget {
  @override
  _CompanionHomePageState createState() => _CompanionHomePageState();
}

void callbackDispatcher(String message) {
  print("hiii");

  // Workmanager().executeTask((task, inputData) {
  // initialise the plugin of flutterlocalnotifications.
  FlutterLocalNotificationsPlugin flip =
  new FlutterLocalNotificationsPlugin();

  // app_icon needs to be a added as a drawable
  // resource to the Android head project.
  var android = new AndroidInitializationSettings('@mipmap/ic_launcher');
  // var IOS = new IOSInitializationSettings();

  // initialise settings for both Android and iOS device.
  var settings = new InitializationSettings(android: android);
  flip.initialize(settings);
  _showNotificationWithDefaultSound(flip, message);
  // return Future.value(true);
  // });
}

Future _showNotificationWithDefaultSound(flip,String message) async {
// Show a notification after every 15 minute with the first
// appearance happening a minute after invoking the method
  var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'your channel id', 'your channel name',
      importance: Importance.max, priority: Priority.high);

// initialise channel platform for both Android and iOS device.
  var platformChannelSpecifics =
  new NotificationDetails(android: androidPlatformChannelSpecifics);
  await flip.show(
      0,
      'Emergency Help',
      message,
      platformChannelSpecifics,
      payload: 'Default_Sound');
}

class _CompanionHomePageState extends State<CompanionHomePage> {
  String companionName = "John Doe";
  Timer? t_;
  _CompanionHomePageState(){
    t_ = Timer.periodic(Duration(seconds: 5), (timer) {
      getdata();
    },);
  }

  Future<void> getdata() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    try {
      // String url = "${sh.getString("url").toString()}/viewNotification/";


      String url = sh.getString('url').toString();
      String lid = sh.getString('lid').toString();

      final urls = Uri.parse('$url'
          '/viewNotification/');

      String nid="0";
      if(sh.containsKey("nid")==false) {}
      else{
        nid=sh.getString('nid').toString();
      }
      // Fluttertoast.showToast(msg:nid);

      var datas = await http
          .post(urls, body: {
            'nid': nid,
            'lid': lid,
          });
      var jsondata = json.decode(datas.body);
      String status = jsondata['status'];
      print(status);
      if (status == "ok") {
        String nid = jsondata['nid'];
        String message = jsondata['message'];
        sh.setString('nid',nid);
        callbackDispatcher(message);

      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      print("Error ------------------- " + e.toString());
      //there is error during converting file image to base64 encoding.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            _buildHeader(),
            SizedBox(height: 20),

            // Quick Actions Grid
            Expanded(
              child: _buildQuickActions(),
            ),
          ],
        ),
      ),

    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[700]!, Colors.purple[700]!],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome Back,",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    companionName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  color: Colors.blue[700],
                  size: 30,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "You're currently assisting 3 blind users",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Quick Actions",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 15),
          Expanded(
            child: GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.1,
              ),
              children: [
                _buildActionCard(
                  "Profile",
                  Icons.chat,
                  Colors.purple,
                      () => _navigateToViewCompanionProfile(),
                ),
                _buildActionCard(
                  "Blind Users",
                  Icons.people,
                  Colors.green,
                      () => _navigateToViewBlind(),
                ),
                _buildActionCard(
                  "Send Feedback",
                  Icons.feedback,
                  Colors.orange,
                      () => _navigateToSendFeedback(),
                ),

                _buildActionCard(
                  "Complaint",
                  Icons.chat,
                  Colors.purple,
                      () => _navigateToViewReplies(),
                ),

                _buildActionCard(
                  "Video call",
                  Icons.videocam_off,
                  Colors.red[700]!,
                      () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => VideoCallComp(),));


                  },

                ),


                _buildActionCard(
                  "Emergency Help",
                  Icons.emergency,
                  Colors.red[700]!,
                      () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => ViewEmergencyHelp(title: '',),));


                      },

                ),
                _buildActionCard(
                  "Logout",
                  Icons.logout,
                  Colors.red[700]!,
                      (){
                    Navigator.push(context, MaterialPageRoute(builder: (context) => MyLoginPage(title: '',),));
                      },

                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),
              SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Navigation Methods

  void _navigateToViewBlind() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewBlindPerson(title: '',)),
    );
  }

  void _navigateToSendFeedback() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Sendreview(title: '',)),
    );
  }


  void _navigateToViewReplies() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewReply(title: '',)),
    );

  }
  void _navigateToViewCompanionProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewCompanionProfile()),
    );

  }


  void _handleEmergency() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Emergency Help"),
        content: Text("Are you sure you want to send an emergency alert?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendEmergencyAlert();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Send Alert"),
          ),
        ],
      ),
    );
  }

  void _sendEmergencyAlert() {
    // Implement emergency alert functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Emergency alert sent successfully!"),
        backgroundColor: Colors.green,
      ),
    );
  }
}

// Placeholder pages for navigation
class AddBlindUserPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Blind User")),
      body: Center(child: Text("Add Blind User Page")),
    );
  }
}

class ViewBlindUsersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("View Blind Users")),
      body: Center(child: Text("View Blind Users Page")),
    );
  }
}

class SendFeedbackPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Send Feedback")),
      body: Center(child: Text("Send Feedback Page")),
    );
  }
}

class SendComplaintPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Send Complaint")),
      body: Center(child: Text("Send Complaint Page")),
    );
  }
}

class ViewRepliesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("View Replies")),
      body: Center(child: Text("View Replies Page")),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: CompanionHomePage(),
    theme: ThemeData(
      primarySwatch: Colors.blue,
      fontFamily: 'Inter',
    ),
  ));
}
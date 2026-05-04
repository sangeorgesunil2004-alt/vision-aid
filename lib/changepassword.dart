import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';


void main() {
  runApp( MyAddUserPage(title: '',));
}

class MyAddUserPage extends StatefulWidget {
  const MyAddUserPage({super.key, required this.title});

  final String title;
  @override
  State<MyAddUserPage> createState() => _MyAddUserPageState();

}
class _MyAddUserPageState extends State<MyAddUserPage> {

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController currentpasswordtextcontroller = TextEditingController();
  final TextEditingController newpasswordtextcontroller = TextEditingController();
  final TextEditingController confirmpasswordtextcontroller = TextEditingController();





  Future<void> _sendData() async {
    String currentpassword = currentpasswordtextcontroller.text;
    String newpassword = newpasswordtextcontroller.text;
    String confirmpassword = confirmpasswordtextcontroller.text;


    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');

    if (url == null) {
      Fluttertoast.showToast(msg: "Server URL not found.");
      return;
    }

    final uri = Uri.parse('$url/flutt_adduser_post/');
    var request = http.MultipartRequest('POST', uri);
    request.fields['currentpassword'] = currentpassword;
    request.fields['newpassword'] = newpassword;
    request.fields['confirmpassword'] = confirmpassword;


    try {
      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      var data = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Submitted successfully.");
      } else {
        Fluttertoast.showToast(msg: "Submission failed.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (context) => const BankingDashboard()),
        // );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [

                TextFormField(
                  controller: currentpasswordtextcontroller,
                  decoration: const InputDecoration(
                    labelText: 'Enter Your currentpassword',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),

                TextFormField(
                  controller: newpasswordtextcontroller,
                  decoration: const InputDecoration(
                    labelText: 'Enter Your newpassword',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Dob is required';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),
                TextFormField(
                  controller: confirmpasswordtextcontroller,
                  decoration: const InputDecoration(
                    labelText: 'Enter Your confirmpassword',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Dob is required';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _sendData();
                    } else {
                      Fluttertoast.showToast(msg: "Please fix errors in the form");
                    }
                  },
                  child: const Text("Submit"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

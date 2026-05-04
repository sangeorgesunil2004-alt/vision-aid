import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:vlm/add%20blind.dart';
import 'package:vlm/add%20familiar.dart';
import 'package:vlm/send%20message.dart';
import 'package:vlm/view%20familiar.dart';
import 'package:vlm/edit%20blind.dart';
import 'package:vlm/view%20messages.dart';

void main() {
  runApp(const ViewHouseApp());
}

class ViewHouseApp extends StatelessWidget {
  const ViewHouseApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ViewBlindPerson(title: 'View Users'),
    );
  }
}

class ViewBlindPerson extends StatefulWidget {
  const ViewBlindPerson({super.key, required this.title});
  final String title;

  @override
  State<ViewBlindPerson> createState() => _ViewBlindPersonState();
}

class _ViewBlindPersonState extends State<ViewBlindPerson> {
  List<Map<String, dynamic>> users = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    viewUsers("");
  }

  Future<void> viewUsers(String searchValue) async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String img = sh.getString('img_url') ?? '';
      String apiUrl = '$urls/companion_view_blindperson/';

      var response = await http.post(Uri.parse(apiUrl), body: {
        'lid': lid,
        'search': searchValue,
      });
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'ok') {
        List<Map<String, dynamic>> tempList = [];
        for (var item in jsonData['data']) {
          tempList.add({
            'id': item['id'],
            'name': item['name'],
            'gender': item['gender'],
            'phone': item['phone'],
            'dob': item['dob'],
            'place': item['place'],
            'district': item['district'],
            'houseno': item['houseno'],
            'state': item['state'],
            'pin': item['pin'],
            'long': item['long'],
            'lat': item['lat'],
            'photo': img + item['photo'],
          });
        }
        setState(() {
          users = tempList;
          _isLoading = false;
        });
      } else {
        setState(() {
          users = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching users: $e");
      Fluttertoast.showToast(msg: "Network error. Please try again.");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteUser(String userId, String userName) async {
    bool? confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Confirm Delete',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
          ),
          content: Text('Delete $userName permanently?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF718096))),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmDelete != true) return;

    SharedPreferences sh = await SharedPreferences.getInstance();
    String? url = sh.getString('url');
    if (url == null) {
      Fluttertoast.showToast(msg: "Server URL missing.");
      return;
    }

    final uri = Uri.parse('$url/companion_delete_blindperson/');
    var request = http.MultipartRequest('POST', uri);
    request.fields['id'] = userId;

    try {
      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      var data = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Deleted successfully.");
        viewUsers("");
      } else {
        Fluttertoast.showToast(msg: "Failed to delete.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header: Image + Name + Gender + Phone
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      user['photo'],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.white,
                        child: const Icon(Icons.visibility_off, color: Color(0xFF6A11CB), size: 40),
                      ),
                      loadingBuilder: (_, child, progress) =>
                      progress == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            user['gender'] == 'male'
                                ? Icons.male
                                : user['gender'] == 'female'
                                ? Icons.female
                                : Icons.transgender,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${user['gender']} • ${user['dob']}',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            user['phone'],
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Details + Action Buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Date of Birth', Icons.cake, user['dob']),
                const SizedBox(height: 12),
                _buildDetailRow('Address', Icons.home, '${user['houseno']}, ${user['place']}'),
                const SizedBox(height: 12),
                _buildDetailRow('Location', Icons.location_on, '${user['district']}, ${user['state']}'),
                const SizedBox(height: 12),
                _buildDetailRow('PIN Code', Icons.pin_drop, user['pin']),
                const SizedBox(height: 24),

                // 2×2 Action Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3.2,
                  children: [
                    _buildActionButton(
                      label: 'Edit',
                      icon: Icons.edit,
                      gradient: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditBlind(
                              title: '',
                              id: user['id'].toString(),
                              image: user['photo'],
                              name: user['name'],
                              gender: user['gender'],
                              dob: user['dob'],
                              place: user['place'],
                              houseno: user['houseno'],
                              district: user['district'],
                              state: user['state'],
                              pin: user['pin'],
                              phone: user['phone'],
                            ),
                          ),
                        );
                      },
                    ),

                    _buildActionButton(
                      label: 'Delete',
                      icon: Icons.delete,
                      borderColor: Colors.red,
                      backgroundOpacity: 0.1,
                      textColor: Colors.red,
                      iconColor: Colors.red,
                      onTap: () => _deleteUser(user['id'].toString(), user['name']),
                    ),

                    _buildActionButton(
                      label: 'Familiar',
                      icon: Icons.group,
                      gradient: const [Color(0xFF4CAF50), Color(0xFF45a049)],
                      onTap: () async {
                        SharedPreferences sh = await SharedPreferences.getInstance();
                        sh.setString("bid", user['id'].toString());
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ViewFamiliarPerson(title: '')),
                        );
                      },
                    ),

                    _buildActionButton(
                      label: 'Message',
                      icon: Icons.message,
                      gradient: const [Color(0xFF00BCD4), Color(0xFF0097A7)],
                      onTap: () async {
                        SharedPreferences sh = await SharedPreferences.getInstance();
                        sh.setString("bid", user['id'].toString());

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ViewMessages(title: '',),
                          ),
                        );
                      },
                    ),

                    _buildActionButton(
                      label: 'Track',
                      icon: Icons.location_searching,
                      gradient: const [Color(0xFFFF9800), Color(0xFFF57C00)],
                      onTap: () async {

                        if (!await launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${user['lat']},${user['long']}'))) {
                          throw Exception('Could not launch ');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    List<Color>? gradient,
    Color? borderColor,
    double? backgroundOpacity,
    Color? textColor,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    final bool useGradient = gradient != null;
    final bool useBorder = borderColor != null;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: useGradient ? LinearGradient(colors: gradient!) : null,
        color: useGradient ? null : (backgroundOpacity != null ? borderColor!.withOpacity(backgroundOpacity) : null),
        borderRadius: BorderRadius.circular(14),
        border: useBorder ? Border.all(color: borderColor!) : null,
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: iconColor ?? Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: textColor ?? Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, IconData icon, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF6A11CB).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF6A11CB), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF718096), fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748), fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAFC),
        appBar: AppBar(
          title: const Text('Blind Persons Under Care', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: const Color(0xFF6A11CB),
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
        ),
        body: Column(
          children: [
            // Search Bar
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name...',
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFF6A11CB).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.search, color: Color(0xFF6A11CB)),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: (value) => viewUsers(value),
                ),
              ),
            ),

            // Info Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF90CAF9), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.visibility_off, color: Color(0xFF1565C0), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Persons Under Your Care', style: TextStyle(color: Color(0xFF1565C0), fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Manage and assist blind persons in your care', style: TextStyle(color: Color(0xFF1565C0), fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Users List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF6A11CB)))
                  : users.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.visibility_off, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text('No Blind Persons Found', style: TextStyle(fontSize: 18, color: Color(0xFF718096), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    const Text('Add blind persons to manage them here', style: TextStyle(color: Color(0xFFA0AEC0))),
                  ],
                ),
              )
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: users.length,
                itemBuilder: (context, index) => _buildUserCard(users[index]),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddBlindPerson(title: ''))),
          backgroundColor: const Color(0xFF6A11CB),
          foregroundColor: Colors.white,
          elevation: 8,
          child: const Icon(Icons.person_add_alt_1),
        ),
      ),
    );
  }
}
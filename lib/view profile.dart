import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'editprofile.dart';

class ViewCompanionProfile extends StatefulWidget {
  const ViewCompanionProfile({super.key});

  @override
  State<ViewCompanionProfile> createState() => _ViewCompanionProfileState();
}

class _ViewCompanionProfileState extends State<ViewCompanionProfile> {
  Map<String, dynamic> _companionData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCompanionProfile();
  }

  Future<void> _fetchCompanionProfile() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      String? lid = sh.getString('lid');
      String? imgUrl = sh.getString('img_url');

      if (url == null || lid == null) {
        Fluttertoast.showToast(msg: "Server configuration not found.");
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final response = await http.post(
          Uri.parse('$url/companion_view_profile/'),
          body: {'lid': lid}
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok' && data['data'] != null) {
          setState(() {
            _companionData = data['data'];
            if (imgUrl != null && _companionData['photo'] != null) {
              _companionData['photo_url'] = imgUrl + _companionData['photo'];
            }
            _isLoading = false;
          });
        } else {
          Fluttertoast.showToast(msg: "Failed to load profile data.");
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        Fluttertoast.showToast(msg: "Server error: ${response.statusCode}");
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching profile: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Picture
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: _companionData['photo_url'] != null
                    ? ClipOval(
                  child: Image.network(
                    _companionData['photo_url'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.white,
                        child: const Icon(
                          Icons.person,
                          color: Color(0xFF6A11CB),
                          size: 50,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      );
                    },
                  ),
                )
                    : Container(
                  color: Colors.white,
                  child: const Icon(
                    Icons.person,
                    color: Color(0xFF6A11CB),
                    size: 50,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF6A11CB), width: 2),
                  ),
                  child: Icon(
                    _companionData['gender'] == 'female'
                        ? Icons.female
                        : _companionData['gender'] == 'male'
                        ? Icons.male
                        : Icons.transgender,
                    color: const Color(0xFF6A11CB),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Name and Status
          Text(
            _companionData['name'] ?? 'Not Available',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _companionData['status']?.toString().toUpperCase() ?? 'UNKNOWN',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFF6A11CB).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF6A11CB),
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718096),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isNotEmpty ? value : 'Not Available',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF2D3748),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3748),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF6A11CB),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _fetchCompanionProfile,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6A11CB)),
        ),
      )
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),
            const SizedBox(height: 30),

            // Personal Information Section
            _buildSectionHeader('Personal Information'),
            _buildInfoCard('Email Address', _companionData['email'] ?? '', Icons.email_outlined),
            _buildInfoCard('Phone Number', _companionData['phone'] ?? '', Icons.phone_outlined),
            _buildInfoCard('Date of Birth', _companionData['dob'] ?? '', Icons.cake_outlined),
            _buildInfoCard('Gender', _companionData['gender'] ?? '', Icons.person_outlined),

            const SizedBox(height: 20),

            // Address Information Section
            _buildSectionHeader('Address Information'),
            _buildInfoCard('House/Apartment', _companionData['house_no'] ?? '', Icons.home_outlined),
            _buildInfoCard('City/Town', _companionData['place'] ?? '', Icons.location_city_outlined),
            _buildInfoCard('District', _companionData['district'] ?? '', Icons.map_outlined),
            _buildInfoCard('State', _companionData['state'] ?? '', Icons.flag_outlined),
            _buildInfoCard('PIN Code', _companionData['pin'] ?? '', Icons.location_on_outlined),

            const SizedBox(height: 30),

            // Account Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6A11CB).withOpacity(0.1),
                    const Color(0xFF2575FC).withOpacity(0.1),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF6A11CB).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 40,
                    color: Color(0xFF6A11CB),
                  ),
                  ElevatedButton(onPressed: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context) => EditCompanionProfile(),));
                  }, child: Text("Edit"))
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
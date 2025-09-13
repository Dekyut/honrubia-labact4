import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';
import '../utils/loading.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _userService = UserService();
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      // First try to get full profile from backend
      try {
        final userData = await _userService.getFullUserProfile();
        setState(() {
          _userData = userData;
          _isLoading = false;
        });
      } catch (e) {
        // If backend fails, fall back to local data
        print('Backend profile fetch failed, using local data: $e');
        final userData = await _userService.getUserData();
        setState(() {
          _userData = userData;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load user data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadUserData,
            icon: Icon(
              Icons.refresh,
              color: Theme.of(context).iconTheme.color,
            ),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Loading()
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Header
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50.r,
                          backgroundColor: Theme.of(context).primaryColor,
                          child: CustomText(
                            text: _getInitials(_userData['firstName']?.toString() ?? ''),
                            fontSize: 32.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        CustomText(
                          text: '${_userData['firstName'] ?? 'Unknown'} ${_userData['lastName'] ?? 'User'}',
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: _getTypeColor(_userData['type'] ?? 'viewer'),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: CustomText(
                            text: (_userData['type'] ?? 'viewer').toUpperCase(),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),

                  // User Information Section
                  CustomText(
                    text: 'Personal Information',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: 16.h),

                  _buildInfoCard([
                    _buildInfoRow('First Name', _userData['firstName'] ?? 'Not provided'),
                    _buildInfoRow('Last Name', _userData['lastName'] ?? 'Not provided'),
                    _buildInfoRow('Email', _userData['email'] ?? 'Not provided'),
                    _buildInfoRow('User Type', (_userData['type'] ?? 'viewer').toUpperCase()),
                  ]),

                  SizedBox(height: 24.h),

                  // Account Status
                  CustomText(
                    text: 'Account Status',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: 16.h),

                  _buildInfoCard([
                    _buildInfoRow('Status', 'Active', isStatus: true),
                  ]),

                  SizedBox(height: 32.h),

                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: CustomText(
              text: '$label:',
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          Expanded(
            child: CustomText(
              text: value,
              fontSize: 14.sp,
              fontWeight: isStatus ? FontWeight.w600 : FontWeight.normal,
              color: isStatus ? Colors.green : null,
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    return name.substring(0, 1).toUpperCase();
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'editor':
        return Colors.blue;
      case 'viewer':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showUserDataDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('User Data'),
          content: SingleChildScrollView(
            child: Text(
              _userData.toString(),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

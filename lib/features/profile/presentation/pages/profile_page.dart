import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/services/device_service.dart';
import '../../../../core/widgets/base_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart'
    show AuthCubit, UserRole;
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _deviceService = const DeviceService();
  final ImagePicker _picker = ImagePicker();
  String? _avatarPath;
  List<ContactEntry> _contacts = const [];
  bool _loading = false;

  Future<void> _pickImage(ImageSource source) async {
    PermissionStatus status;

    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
    }

    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Cần cấp quyền Camera'
                  : 'Cần cấp quyền truy cập thư viện',
            ),
          ),
        );
      }
      return;
    }

    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() {
        _avatarPath = image.path;
      });
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadContacts() async {
    setState(() => _loading = true);
    final contacts = await _deviceService.loadContacts();
    if (mounted) {
      setState(() {
        _contacts = contacts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;

    // ❌ CHƯA LOGIN
    if (!auth.isAuthenticated) {
      return BaseScreen(
        title: 'Hồ sơ',
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_off, size: 80),

                const SizedBox(height: 16),

                const Text(
                  'Bạn chưa đăng nhập',
                  style: TextStyle(fontSize: 18),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.push('/login'),
                    child: const Text('Đăng nhập'),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.push('/register'),
                    child: const Text('Đăng ký'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ✅ ĐÃ LOGIN → GIỮ NGUYÊN CODE CŨ CỦA BẠN
    return BaseScreen(
      title: 'Tài khoản',
      isLoading: _loading,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header giống Shopee
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _showImagePickerOptions,
                  child: CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    backgroundImage: _avatarPath != null
                        ? FileImage(File(_avatarPath!))
                        : null,
                    child: _avatarPath == null
                        ? const Icon(
                            Icons.person,
                            size: 35,
                            color: Colors.orange,
                          )
                        : null,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.displayName ?? 'Người dùng',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        auth.role == UserRole.admin
                            ? 'Quản trị viên'
                            : 'Khách hàng',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: _showImagePickerOptions,
                  icon: const Icon(Icons.camera_alt, color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Đơn hàng của tôi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          _buildMenu(Icons.favorite_border, 'Sản phẩm yêu thích', () {}),
          _buildMenu(Icons.shopping_bag_outlined, 'Lịch sử đơn hàng', () {}),
          _buildMenu(
            Icons.discount_outlined,
            'Kho voucher',
            () => context.push('/my-vouchers'),
          ),

          _buildMenu(
            Icons.rate_review_outlined,
            'Lịch sử bình luận',
            () => context.push('/my-reviews'),
          ),
          _buildMenu(
            Icons.history_outlined,
            'Sản phẩm đã xem',
            () => context.push('/view-history'),
          ),
          _buildMenu(
            Icons.description_outlined,
            'Điều khoản & Chính sách',
            () => context.push('/privacy-policy'),
          ),

          const SizedBox(height: 20),

          const Text(
            'Tài khoản',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          _buildMenu(Icons.contacts_outlined, 'Mời bạn bè', _loadContacts),

          _buildMenu(Icons.settings_outlined, 'Cài đặt', () {}),

          _buildMenu(Icons.logout, 'Đăng xuất', () {
            context.read<AuthCubit>().logout();
          }),

          if (_contacts.isNotEmpty) ...[
            const SizedBox(height: 24),

            const Text(
              'Danh bạ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            ..._contacts.map(
              (contact) => Card(
                child: ListTile(
                  title: Text(contact.displayName),
                  subtitle: Text(contact.phoneNumber),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenu(IconData icon, String title, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ignore_for_file: deprecated_member_use

import 'package:dnpadmin/history.dart';
import 'package:dnpadmin/home.dart';
import 'package:dnpadmin/notification.dart';
import 'package:dnpadmin/profile.dart';
import 'package:dnpadmin/ticket/scan.dart';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Menu extends StatefulWidget {
  const Menu({super.key, this.pageIndex});
  final int? pageIndex;

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> with SingleTickerProviderStateMixin {
  late final List<Widget> _pages;
  int _currentPage = 0;
  DateTime? _currentBackPressTime;

  @override
  void initState() {
    super.initState();
    _pages = [
      const HomePage(),
      const HistoryPage(),
      const ScanPage(),
      const NotificationList(),
      const ProfilePage(),
    ];

    // ถ้ามี pageIndex ที่ส่งมา ให้ตั้งค่าหน้าเริ่มต้น
    if (widget.pageIndex != null) {
      _currentPage = widget.pageIndex!;
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<bool> _confirmExit() {
    final now = DateTime.now();
    if (_currentBackPressTime == null ||
        now.difference(_currentBackPressTime!) > const Duration(seconds: 2)) {
      _currentBackPressTime = now;
      Fluttertoast.showToast(
        msg: 'กดอีกครั้งเพื่อออก',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return Future.value(false);
    }
    return Future.value(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF1E1E1E),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: WillPopScope(
          onWillPop: _confirmExit,
          child: IndexedStack(index: _currentPage, children: _pages),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 70 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, 'assets/icons/home.png'),
            _buildNavItem(1, 'assets/icons/history.png'),
            _buildNavItem(2, 'assets/icons/scan.png'),
            _buildNavItem(3, 'assets/icons/bell.png', showBadge: false),
            _buildNavItem(4, 'assets/icons/profile.png'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String iconPath, {bool showBadge = false}) {
    final isActive = _currentPage == index;
    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        splashColor: Theme.of(context).primaryColor.withOpacity(0.1),
        highlightColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          isActive
                              ? Theme.of(context).primaryColor.withOpacity(0.1)
                              : Colors.transparent,
                      // shape: BoxShape.circle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      iconPath,
                      height: 24,
                      width: 24,
                      color:
                          isActive
                              ? Theme.of(context).primaryColor
                              : Colors.grey[400],
                    ),
                  ),
                  if (showBadge)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        height: 8,
                        width: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFE40000),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 2,
                width: isActive ? 24 : 0,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/screens/customer/home/home_tab.dart';
import 'package:tracker_service_handphone/screens/customer/go_service/go_service_tab.dart';
import 'package:tracker_service_handphone/screens/customer/cek_service/cek_service_tab.dart';
import 'package:tracker_service_handphone/widgets/notch_dock_nav_bar.dart';
import 'package:tracker_service_handphone/widgets/transisi_halus.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeTab(onNavigateTab: _navigateToTab),
      const GoServiceTab(),
      const CekServiceTab(),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: false, // latar & footer tetap diam
      extendBody: true,
      backgroundColor: const Color(0xFFDCE8F8),
      body: Stack(
        children: [
          TabHalus(
            index: _currentIndex,
            children: pages,
          ),

          // Bilah Navigasi Melayang di Bagian Bawah (Notch Dock)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NotchDockNavBar(
              currentIndex: _currentIndex,
              onTap: _navigateToTab,
            ),
          ),
        ],
      ),
    );
  }
}
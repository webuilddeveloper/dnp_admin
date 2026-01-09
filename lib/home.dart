// ignore_for_file: unrelated_type_equality_checks

import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dnpadmin/booking/booking.dart';
import 'package:dnpadmin/history.dart';
import 'package:dnpadmin/history_detail.dart';
import 'package:dnpadmin/local_db/home_repository.dart';
import 'package:dnpadmin/notification.dart';
import 'package:dnpadmin/theme/app_theme.dart';
import 'package:dnpadmin/ticket/sales/sale_ticket.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  bool isLoading = true;
  bool _isOnline = true; // สถานะการเชื่อมต่อ (true = ออนไลน์, false = ออฟไลน์)
  final repo = HomeRepository();

  int page = 1;
  int _currentBannerIndex = 0;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  List<Map<String, dynamic>> history = [];

  Future<bool> checkInternet() async {
    final result = await Connectivity().checkConnectivity();

    return result != ConnectivityResult.none;
  }

  List<Map<String, dynamic>> banners = [
    {
      'id': 1,
      'image_url':
          'https://img.wongnai.com/p/1968x0/2024/01/24/fcbe0b9618bf455fa97ed89b8bf68f25.jpg',
      'link_url': '',
    },
    {
      'id': 2,
      'image_url':
          'https://img.wongnai.com/p/1968x0/2023/12/27/0ffaa4ca91d44fd59f207ce1604ec028.jpg',
      'link_url': '',
    },
    {
      'id': 3,
      'image_url':
          'https://www.riverkwairesotel.net/wp-content/uploads/2025/02/5.2-%E0%B9%80%E0%B8%9B%E0%B8%B4%E0%B8%94%E0%B8%9E%E0%B8%B4%E0%B8%81%E0%B8%B1%E0%B8%94%E0%B8%81%E0%B8%B4%E0%B8%88%E0%B8%81%E0%B8%A3%E0%B8%A3%E0%B8%A1%E0%B9%83%E0%B8%99%E0%B8%AD%E0%B8%B8%E0%B8%97%E0%B8%A2%E0%B8%B2%E0%B8%99%E0%B8%97%E0%B8%AD%E0%B8%87%E0%B8%9C%E0%B8%B2%E0%B8%A0%E0%B8%B9%E0%B8%A1%E0%B8%B4.webp',
      'link_url': '',
    },
  ];

  List<Map<String, dynamic>> checkInHistory = [
    {
      "booking_id": "BK20251215001",
      "visitor_name": "นายทดสอบ ระบบ",
      "park_name": "อุทยานแห่งชาติเขาใหญ่",
      "entrance": "ด่านปากช่อง",
      "ticket_type": "E-TICKET",
      "checkin_time": "2025-12-16 08:45",
      "total_visitors": 5,
      "vehicles": "รถยนต์ 1 คัน, รถจักรยานยนต์ 2 คัน",
      "status": "CHECKED_IN",
    },
    {
      "booking_id": "BK20251215003",
      "visitor_name": "ไทย ทดสอบ",
      "park_name": "อุทยานแห่งชาติเขาใหญ่",
      "entrance": "ด่านเนินหอม",
      "ticket_type": "E-TICKET",
      "checkin_time": "2025-12-16 09:30",
      "total_visitors": 1,
      "vehicles": "รถจักรยานยนต์ 1 คัน",
      "status": "CHECKED_IN",
    },
    {
      "booking_id": "BK20251214008",
      "visitor_name": "John Smith",
      "park_name": "อุทยานแห่งชาติเขาใหญ่",
      "entrance": "ด่านปากช่อง",
      "ticket_type": "E-TICKET",
      "checkin_time": "2025-12-15 14:10",
      "total_visitors": 3,
      "vehicles": "รถยนต์ 1 คัน",
      "status": "CHECKED_IN",
    },
  ];

  List<Map<String, dynamic>> bookingToday = [
    {
      "booking_id": "BK20251216010",
      "visitor_name": "นางสาว ทดลอง ระบบ",
      "park_name": "อุทยานแห่งชาติเขาใหญ่",
      "entrance": "ด่านปากช่อง",
      "visit_date": "2025-12-16",
      "total_visitors": 2,
      "status": "BOOKED",
    },
    {
      "booking_id": "BK20251216011",
      "visitor_name": "Mr. David Brown",
      "park_name": "อุทยานแห่งชาติเขาใหญ่",
      "entrance": "ด่านเนินหอม",
      "visit_date": "2025-12-16",
      "total_visitors": 4,
      "status": "BOOKED",
    },
  ];

  Map<String, dynamic> mockOfficer = {
    "officer_id": "OF20260105001",
    "full_name": "วีบิลด์ ทำเอง",
    "position": "เจ้าหน้าที่อุทยานแห่งชาติ",
    "image_url":
        "https://img.freepik.com/premium-vector/cute-cartoon-ranger-holding-gun_278713-1289.jpg",

    "park_name": "อุทยานแห่งชาติเขาใหญ่",
    "entrance_name": "ด่านปากช่อง",
  };

  // ################### save local DB ###################
  Future<void> syncBanners() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await repo.saveBanners(
      banners
          .map(
            (e) => {
              'id': e['id'].toString(),
              'image_url': e['image_url'],
              'link_url': e['link_url'],
            },
          )
          .toList(),
    );
  }

  Future<void> syncHistory() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await repo.saveHistory(
      checkInHistory
          .map(
            (e) => {
              'booking_id': e['booking_id'],
              'visitor_name': e['visitor_name'],
              'park_name': e['park_name'],
              'entrance': e['entrance'],
              'ticket_type': e['ticket_type'],
              'checkin_time': e['checkin_time'],
              'total_visitors': e['total_visitors'],
              'vehicles': e['vehicles'],
              'status': e['status'],
            },
          )
          .toList(),
    );
  }

  Future<void> syncOfficer() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await repo.saveOfficer(mockOfficer);
  }

  // ######################################################

  // ################### get local DB ####################
  Future<void> loadLocalData() async {
    final localBanners = await repo.getBanners();
    final localHistory = await repo.getHistory();
    final localOfficer = await repo.getOfficer();

    setState(() {
      banners = localBanners;
      checkInHistory = localHistory;
      mockOfficer = localOfficer as Map<String, dynamic>;
    });
  }
  // ######################################################

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final result = await Connectivity().checkConnectivity();
    _isOnline = result != ConnectivityResult.none;

    await fetchHomeData();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      result,
    ) async {
      final online =
          result.isNotEmpty && result.first != ConnectivityResult.none;

      if (_isOnline != online) {
        setState(() => _isOnline = online);
        await fetchHomeData();
      }
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _connectivitySubscription.cancel(); // 👈 ต้อง cancel
    super.dispose();
  }

  Future<void> fetchHomeData() async {
    setState(() => isLoading = true);

    try {
      if (_isOnline) {
        await syncBanners();
        await syncHistory();
        await syncOfficer();
      }

      await loadLocalData();

      setState(() => isLoading = false);
      _refreshController.refreshCompleted();
    } catch (e) {
      setState(() => isLoading = false);
      _refreshController.refreshFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 72,
      automaticallyImplyLeading: false,

      title: Row(
        children: [
          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryColor, width: 1.5),
            ),
            child: ClipOval(
              child: Image.network(
                mockOfficer['image_url'],
                fit: BoxFit.cover,
                key: ValueKey(
                  _isOnline
                      ? 'online_${mockOfficer['officer_id']}'
                      : 'offline_${mockOfficer['officer_id']}',
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey.shade200,
                    child: Center(
                      child: CircularProgressIndicator(
                        value:
                            loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade100,
                    child: Icon(
                      Icons.person,
                      size: 32,
                      color: Colors.grey.shade400,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        // 'วีบิลด์ ทำเอง',
                        mockOfficer['full_name'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _isOnline ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isOnline ? 'ออนไลน์' : 'ออฟไลน์',
                      style: TextStyle(
                        fontSize: 11,
                        color: _isOnline ? Colors.green : Colors.grey,

                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  // 'เจ้าหน้าที่อุทยานแห่งชาติ',
                  mockOfficer['position'],

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),

      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(
                Icons.notifications_active,
                size: 22,
                color: AppTheme.primaryColor,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotificationPage()),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/lotties/Loading.json',
              width: 160,
              height: 160,
              repeat: true,
            ),
            const SizedBox(height: 12),
            const Text(
              'กำลังโหลดข้อมูล...',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      // header: const WaterDropHeader(),
      header: CustomHeader(
        height: 80,
        builder: (BuildContext context, RefreshStatus? mode) {
          return Center(
            child: Lottie.asset(
              'assets/lotties/Loading.json',
              width: 60,
              height: 60,
              fit: BoxFit.contain,
              repeat: true,
            ),
          );
        },
      ),
      onRefresh: fetchHomeData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 👇 ปุ่มทดสอบ (ลบออกได้เมื่อไม่ใช้)
                  const SizedBox(height: 10),
                  _buildBannerSection(),
                  const SizedBox(height: 20),
                  _buildservice(),
                  const SizedBox(height: 20),
                  _buildHistory(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSection() {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: banners.length,
          options: CarouselOptions(
            height: 150,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            enlargeCenterPage: true,
            viewportFraction: 1,
            aspectRatio: 16 / 9,
            onPageChanged: (index, reason) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
          ),
          itemBuilder: (context, index, realIndex) {
            final banner = banners[index];
            return GestureDetector(
              onTap: () => _onBannerTap(banner),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        banner['image_url'],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey.shade200,
                            child: Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade100,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.wifi_off,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'ไม่สามารถโหลดรูปภาพได้',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _onBannerTap(banner),
                          splashColor: Colors.white.withOpacity(0.2),
                          highlightColor: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: _currentBannerIndex == index ? 24 : 6,
              decoration: BoxDecoration(
                color:
                    _currentBannerIndex == index
                        ? AppTheme.primaryColor
                        : AppTheme.secondaryColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onBannerTap(Map<String, dynamic> banner) {
    print('Tapped banner: ${banner['title']}');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('คุณกด: ${banner['title']}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildservice() {
    return Column(
      children: [
        // Grid 2 คอลัมน์สำหรับสถิติบนสุด
        Row(
          children: [
            // การ์ดการจองวันนี้ (ย้ายมาซ้าย)
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                BookingTodayPage(bookingToday: bookingToday),
                      ),
                    );
                  },
                  child: Ink(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Color(0xFFFFF9E6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.calendar_today_rounded,
                                  color: Color(0xFFE8A317),
                                  size: 16,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  'การจองวันนี้',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${bookingToday.length}',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFE8A317),
                                      height: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'รายการ',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.black45,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: Colors.black26,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // การ์ดผู้ใช้บริการ (ย้ายมาขวา)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.fourColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppTheme.fourColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.people_rounded,
                            color: AppTheme.fourColor,
                            size: 16,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            'ผู้ใช้บริการ',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '2',
                      style: TextStyle(
                        fontSize: 22,
                        color: AppTheme.fourColor,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'คน',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black45,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // การ์ดรายได้วันนี้
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.payments_rounded,
                  size: 20,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'รายได้วันนี้',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '฿1,000',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // ปุ่มจำหน่ายบัตร
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SaleTicket()),
              );
            },
            child: const Text(
              'จำหน่ายบัตร',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistory() {
    final displayList =
        checkInHistory.length > 3
            ? checkInHistory.take(3).toList()
            : checkInHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'รายการเข้าใช้งาน',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            HistoryPage(checkInHistory: checkInHistory),
                  ),
                );
              },
              child: Text(
                'ดูทั้งหมด',
                style: TextStyle(fontSize: 14, color: AppTheme.primaryColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        ...displayList.map((item) => _buildHistoryItem(item)).toList(),
      ],
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HistoryDetail(mock: [item])),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.qr_code_scanner_rounded,
                color: Theme.of(context).primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['visitor_name'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item['park_name']} • ${item['entrance']}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['checkin_time'],
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'เช็คอินแล้ว',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  String selectedFilter = 'ทั้งหมด';
  final List<String> filters = ['ทั้งหมด', 'ยังไม่อ่าน', 'อ่านแล้ว'];

  // Mock Data
  final List<Map<String, dynamic>> notifications = [
    {
      "id": 1,
      "type": "booking",
      "title": "การจองใหม่",
      "message": "มีการจองเข้าชมวันที่ 28 ธ.ค. 2568 จำนวน 5 คน",
      "time": "2025-12-26 14:30",
      "isRead": false,
      "icon": Icons.calendar_today,
      "color": Colors.blue,
    },
    {
      "id": 2,
      "type": "checkin",
      "title": "เช็คอินสำเร็จ",
      "message": "นายทดสอบ ระบบ ได้เช็คอินที่ด่านปากช่อง",
      "time": "2025-12-26 10:15",
      "isRead": false,
      "icon": Icons.check_circle,
      "color": Colors.green,
    },
    {
      "id": 3,
      "type": "alert",
      "title": "แจ้งเตือนสำคัญ",
      "message": "จำนวนผู้เข้าชมใกล้ถึงขีดจำกัดวันนี้ (80%)",
      "time": "2025-12-26 09:00",
      "isRead": false,
      "icon": Icons.warning_amber_rounded,
      "color": Colors.orange,
    },
    {
      "id": 4,
      "type": "system",
      "title": "อัปเดตระบบ",
      "message": "ระบบได้รับการอัปเดตเวอร์ชันใหม่ v2.1.0",
      "time": "2025-12-25 18:00",
      "isRead": true,
      "icon": Icons.system_update,
      "color": Colors.purple,
    },
    {
      "id": 5,
      "type": "booking",
      "title": "ยกเลิกการจอง",
      "message": "John Smith ยกเลิกการจอง BK20251225010",
      "time": "2025-12-25 16:45",
      "isRead": true,
      "icon": Icons.cancel,
      "color": Colors.red,
    },
    {
      "id": 6,
      "type": "checkin",
      "title": "เช็คอินสำเร็จ",
      "message": "Mary Johnson ได้เช็คอินที่ด่านเนินหอม",
      "time": "2025-12-25 14:20",
      "isRead": true,
      "icon": Icons.check_circle,
      "color": Colors.green,
    },
    {
      "id": 7,
      "type": "report",
      "title": "รายงานประจำวัน",
      "message": "รายงานสรุปผู้เข้าชมวันที่ 24 ธ.ค. 2568 พร้อมแล้ว",
      "time": "2025-12-25 08:00",
      "isRead": true,
      "icon": Icons.description,
      "color": Colors.teal,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: filters.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      // TODO: เรียก API โหลดข้อมูลใหม่
    });
    _refreshController.refreshCompleted();
  }

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'ยังไม่อ่าน') {
      return notifications.where((n) => !n['isRead']).toList();
    } else if (selectedFilter == 'อ่านแล้ว') {
      return notifications.where((n) => n['isRead']).toList();
    }
    return notifications;
  }

  int get unreadCount {
    return notifications.where((n) => !n['isRead']).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'การแจ้งเตือน',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (unreadCount > 0)
              Text(
                '$unreadCount รายการใหม่',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () {
                setState(() {
                  for (var notification in notifications) {
                    notification['isRead'] = true;
                  }
                });
              },
              child: Text(
                'อ่านทั้งหมด',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: TabBar(
              controller: _tabController,
              onTap: (index) {
                setState(() {
                  selectedFilter = filters[index];
                });
              },
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: Theme.of(context).primaryColor,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
              tabs:
                  filters.map((filter) {
                    final count =
                        filter == 'ยังไม่อ่าน'
                            ? unreadCount
                            : filter == 'อ่านแล้ว'
                            ? notifications.where((n) => n['isRead']).length
                            : notifications.length;
                    return Tab(text: '$filter ($count)');
                  }).toList(),
            ),
          ),

          // Notification List
          Expanded(
            child: SmartRefresher(
              controller: _refreshController,
              enablePullDown: true,
              header: const WaterDropHeader(),
              onRefresh: _onRefresh,
              child:
                  filteredNotifications.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredNotifications.length,
                        itemBuilder: (context, index) {
                          return _buildNotificationItem(
                            filteredNotifications[index],
                          );
                        },
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    final isRead = notification['isRead'] as bool;

    return GestureDetector(
      onTap: () {
        setState(() {
          notification['isRead'] = true;
        });
        // TODO: เปิดหน้ารายละเอียด
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRead ? Colors.grey.shade200 : Colors.blue.withOpacity(0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (notification['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                notification['icon'] as IconData,
                color: notification['color'] as Color,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification['title'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                                isRead ? FontWeight.w600 : FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification['message'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(notification['time'] as String),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'ไม่มีการแจ้งเตือน',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'การแจ้งเตือนจะแสดงที่นี่',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  String _formatTime(String dateTime) {
    final parts = dateTime.split(' ');
    if (parts.length != 2) return dateTime;

    final dateParts = parts[0].split('-');
    if (dateParts.length != 3) return dateTime;

    final now = DateTime.now();
    final notifDate = DateTime(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
    );

    final difference = now.difference(notifDate).inDays;

    if (difference == 0) {
      return 'วันนี้ ${parts[1]}';
    } else if (difference == 1) {
      return 'เมื่อวาน ${parts[1]}';
    } else if (difference < 7) {
      return '$difference วันที่แล้ว';
    } else {
      final months = [
        '',
        'ม.ค.',
        'ก.พ.',
        'มี.ค.',
        'เม.ย.',
        'พ.ค.',
        'มิ.ย.',
        'ก.ค.',
        'ส.ค.',
        'ก.ย.',
        'ต.ค.',
        'พ.ย.',
        'ธ.ค.',
      ];

      final day = int.parse(dateParts[2]);
      final month = months[int.parse(dateParts[1])];

      return '$day $month ${parts[1]}';
    }
  }
}

import 'package:dnpadmin/booking/booking_detail.dart';
import 'package:dnpadmin/theme/app_theme.dart';
import 'package:flutter/material.dart';

class BookingTodayPage extends StatefulWidget {
  final List<Map<String, dynamic>> bookingToday;

  const BookingTodayPage({super.key, required this.bookingToday});

  @override
  State<BookingTodayPage> createState() => _BookingTodayPageState();
}

class _BookingTodayPageState extends State<BookingTodayPage> {
  late List<Map<String, dynamic>> filteredList;

  @override
  void initState() {
    super.initState();
    filteredList = widget.bookingToday;
  }

  void _onSearch(String keyword) {
    setState(() {
      if (keyword.isEmpty) {
        filteredList = widget.bookingToday;
      } else {
        final lower = keyword.toLowerCase();
        filteredList =
            widget.bookingToday.where((item) {
              return item['visitor_name'].toLowerCase().contains(lower) ||
                  item['booking_id'].toLowerCase().contains(lower);
            }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('รายการจองวันนี้'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          // 🔍 Search + Summary
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                // Summary
                // Row(
                //   children: [
                //     Container(
                //       padding: const EdgeInsets.all(8),
                //       decoration: BoxDecoration(
                //         color: AppTheme.primaryColor.withOpacity(0.1),
                //         borderRadius: BorderRadius.circular(8),
                //       ),
                //       child: Icon(
                //         Icons.calendar_today_rounded,
                //         color: AppTheme.primaryColor,
                //         size: 20,
                //       ),
                //     ),
                //     const SizedBox(width: 12),
                //     Text(
                //       '${filteredList.length} รายการ',
                //       style: TextStyle(
                //         fontSize: 20,
                //         fontWeight: FontWeight.bold,
                //         color: AppTheme.primaryColor,
                //       ),
                //     ),
                //   ],
                // ),
                // const SizedBox(height: 12),
                // Search
                TextField(
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'ค้นหาชื่อหรือเลขที่การจอง',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppTheme.primaryColor),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          // Align(
          //   alignment: Alignment.centerLeft,
          //   child: Padding(
          //     padding: const EdgeInsets.symmetric(
          //       horizontal: 16.0,
          //       vertical: 6,
          //     ),
          //     child: Text(
          //       '${filteredList.length} รายการ',
          //       style: TextStyle(
          //         fontSize: 14,
          //         fontWeight: FontWeight.w600,
          //         color: AppTheme.primaryColor,
          //       ),
          //     ),
          //   ),
          // ),

          // 📋 Booking List
          Expanded(
            child:
                filteredList.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ไม่พบรายการจอง',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        BookingDetailPage(booking: item),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                // Icon
                                Container(
                                  height: 36,
                                  width: 36,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.person_outline,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['visitor_name'],
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${item['entrance']} • ${item['total_visitors']} คน',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Status
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'รอเช็คอิน',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.orange,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

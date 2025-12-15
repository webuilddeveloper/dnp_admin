import 'package:flutter/material.dart';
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
  List<String> items = [];
  int page = 1;

  @override
  void initState() {
    super.initState();
    fetchHomeData();
  }

  // refresh
  Future<void> fetchHomeData() async {
    isLoading = true;
    setState(() {});

    try {
      // เรียก  API โหลดข้อมูล

      // final bannerFuture = fetchBanner();
      // final latestFuture = fetchLatest();
      // final recommendFuture = fetchRecommend();

      // final bannerResult = await bannerFuture;
      // final latestResult = await latestFuture;
      // final recommendResult = await recommendFuture;

      setState(() {
        // เซ็ทข้อมูลไปใช้

        // banners = bannerResult;
        // latest = latestResult;
        // recommends = recommendResult;
        isLoading = false;
      });

      _refreshController.refreshCompleted();
    } catch (e) {
      _refreshController.refreshFailed();
    }
  }

  // โหลกเพิ่ม
  // Future<List<String>> fetchItems({required int page}) async {
  //   await Future.delayed(const Duration(seconds: 2)); // mock API
  //   return List.generate(10, (i) => "Item ${(page - 1) * 10 + i}");
  // }

  // Future<void> loadMore() async {
  //   page++;

  //   try {
  //     final newItems = await fetchItems(page: page);

  //     setState(() {
  //       items.addAll(newItems); // 👈 ต่อท้ายของเก่า
  //     });

  //     _refreshController.loadComplete();
  //   } catch (e) {
  //     page--; // กัน page เพี้ยน
  //     _refreshController.loadFailed();
  //   }
  // }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.white,
      body: SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        enablePullUp: true,
        header: const WaterDropHeader(),
        footer: const ClassicFooter(),
        onRefresh: fetchHomeData,
        // onLoading: loadMore,
        child:
            isLoading
                ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Container(
                      color: Colors.red,
                      height: MediaQuery.of(context).size.height,
                      child: const Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    ),
                  ],
                )
                : ListView(
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(
                        horizontal: 16,
                        vertical: 40,
                      ),
                      child: Column(children: []),
                    ),
                  ],
                ),
      ),
    );
  }
}

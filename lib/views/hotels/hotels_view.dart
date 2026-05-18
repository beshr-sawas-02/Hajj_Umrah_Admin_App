import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/hotels_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/state_widgets.dart';
import 'hotel_form_view.dart';
import 'widgets/hotel_card.dart';

class HotelsView extends StatelessWidget {
  const HotelsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HotelsController());
    final controller = Get.find<HotelsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الفنادق'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              hint: 'بحث بالموقع (مكة، المدينة...)',
              onChanged: controller.setSearch,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.hotels.isEmpty) {
                return const LoadingState();
              }
              if (controller.hotels.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  color: AppColors.primary,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: const EmptyState(
                        icon: Icons.hotel_outlined,
                        title: 'لا توجد فنادق',
                        subtitle: 'اضغط على + لإضافة فندق جديد',
                      ),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.refresh,
                color: AppColors.primary,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: controller.hotels.length,
                  itemBuilder: (context, index) {
                    final hotel = controller.hotels[index];
                    return HotelCard(
                      hotel: hotel,
                      onTap: () => Get.to(() => HotelFormView(hotel: hotel)),
                      onDelete: () => controller.deleteHotel(hotel.hotelId),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const HotelFormView()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'إضافة فندق',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
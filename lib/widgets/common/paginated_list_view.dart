import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/paginated_list_controller.dart';
import '../../utils/app_colors.dart';
import 'state_widgets.dart';

/// Reusable paginated list view that handles infinite scroll, refresh, and states.
class PaginatedListView<T> extends StatefulWidget {
  final PaginatedListController<T> controller;
  final Widget Function(T item, int index) itemBuilder;
  final IconData emptyIcon;
  final String emptyTitle;
  final String? emptySubtitle;
  final EdgeInsets? padding;

  const PaginatedListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'لا توجد عناصر',
    this.emptySubtitle,
    this.padding,
  });

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      widget.controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // First load
      if (widget.controller.isLoading.value &&
          widget.controller.items.isEmpty) {
        return const LoadingState();
      }

      // Error state
      if (widget.controller.errorMessage.value.isNotEmpty &&
          widget.controller.items.isEmpty) {
        return ErrorState(
          message: widget.controller.errorMessage.value,
          onRetry: widget.controller.loadFirst,
        );
      }

      // Empty state
      if (widget.controller.items.isEmpty) {
        return RefreshIndicator(
          onRefresh: widget.controller.refresh,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: EmptyState(
                icon: widget.emptyIcon,
                title: widget.emptyTitle,
                subtitle: widget.emptySubtitle,
              ),
            ),
          ),
        );
      }

      // List
      return RefreshIndicator(
        onRefresh: widget.controller.refresh,
        color: AppColors.primary,
        child: ListView.builder(
          controller: _scrollController,
          padding: widget.padding ?? const EdgeInsets.all(16),
          itemCount: widget.controller.items.length +
              (widget.controller.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            // Loading more indicator
            if (index == widget.controller.items.length) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: widget.controller.isLoadingMore.value
                      ? const CircularProgressIndicator(
                    color: AppColors.primary,
                  )
                      : const SizedBox.shrink(),
                ),
              );
            }
            return widget.itemBuilder(widget.controller.items[index], index);
          },
        ),
      );
    });
  }
}
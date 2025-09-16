import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/transaction.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/widgets/no_data.dart';
import 'package:siopay/widgets/transaction_history_item.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final PagingController<int, TransactionResponse> _pagingController =
      PagingController(firstPageKey: 1);
  final int _pageSize = 20;
  String errorMsg = "";
  final _dateFormatter = DateFormat('dd MMM yyyy, h:mm a');

  DateTimeRange? range;
  final List<String> allStatuses = [
    "Success", 'Pending',
    'Completed',
    'Failed',
    'Cancelled',
    // Add all possible statuses here
  ];
  String selectedStatuses = "";
  String startDate = "";
  String endDate = "";
  String selectedType = "";
  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _searchTerm = "";

  @override
  void initState() {
    super.initState();

    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });

    transferService.trxNotifier.addListener(() {
      if (mounted) {
        _refresh();
      }
    });
  }

  Future<void> _fetchPage(int pageKey) async {
    var req = {
      'page': pageKey,
      'limit': _pageSize,
      if (selectedStatuses.isNotEmpty) 'transaction_status': selectedStatuses,
      if (_searchTerm.isNotEmpty) 'search': _searchTerm,
      if (startDate.isNotEmpty) 'from_date': startDate,
      if (endDate.isNotEmpty) 'to_date': endDate,
      if (selectedType.isNotEmpty) 'type': selectedType.toLowerCase(),
    };
    NetworkResult result = await transferService.getTransactionHistory(req);

    if (result is SuccessState) {
      List<TransactionResponse> fetched = result.value;

      bool isLastPage = fetched.length < _pageSize;
      List<TransactionResponse> data = fetched;
      if (isLastPage) {
        _pagingController.appendLastPage(data);
      } else {
        final nextPageKey = pageKey + 1;
        _pagingController.appendPage(data, nextPageKey);
      }
    } else if (result is ErrorState) {
      errorMsg = result.msg;

      Utils.toast(msg: result.msg);

      try {
        _pagingController.error = errorMsg;
      } on Exception {
        return;
      }
    }
  }

  _refresh() {
    setState(() {});
    _pagingController.refresh();
  }

  Future<void> _showStatusFilterDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)?.filterByStatus ??
              'Filter by Status'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  (transferService.transactionStatuses ?? []).map((status) {
                return ListTile(
                  // value: tempSelected.contains(status),
                  title: Text(status.toTitleCase()),
                  onTap: () {
                    selectedStatuses = status;
                    Navigator.of(context).pop();
                    _refresh();
                    // tempSelected.add(status);
                  },
                  // onChanged: (bool? checked) {
                  //   setState(() {
                  //     if (checked == true) {
                  //       tempSelected.add(status);
                  //     } else {
                  //       tempSelected.remove(status);
                  // }
                  // }
                  // );
                  // },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context)?.cancel ?? 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedStatuses = "";
                });
                _refresh();
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context)?.reset ?? 'Reset'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);

    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size(size.width, 60.h),
            child: MAppBar(
              title: AppLocalizations.of(context)?.transactionHistory ??
                  'Transaction History',
              actions: [
                PopupMenuButton(
                  child: Icon(
                    Icons.filter_list_outlined,
                    color: Colors.black,
                    size: 25.r,
                  ),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 1,
                      child: Text(
                        AppLocalizations.of(context)?.sortByStatus ??
                            'Sort by Status',
                        style: theme.regularTxt,
                      ),
                    ),
                    PopupMenuItem(
                      value: 2,
                      child: Text(
                        AppLocalizations.of(context)?.sortByDate ??
                            'Sort by Date',
                        style: theme.regularTxt,
                      ),
                    ),
                    PopupMenuItem(
                      value: 3,
                      child: Text(
                        AppLocalizations.of(context)?.sortByType ??
                            'Sort by type',
                        style: theme.regularTxt,
                      ),
                    ),
                    PopupMenuItem(
                      value: 4,
                      child: Text(
                        AppLocalizations.of(context)?.resetFilters ??
                            'Reset Filters',
                        style: theme.regularTxt,
                      ),
                    ),
                  ],
                  onSelected: (i) async {
                    if (i == 1) {
                      selectedStatuses = "";
                      startDate = "";
                      endDate = "";
                      selectedType = "";
                      await _showStatusFilterDialog();
                    }
                    if (i == 2) {
                      selectedStatuses = "";
                      startDate = "";
                      endDate = "";
                      selectedType = "";
                      var res = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(DateTime.now().year, 1, 1),
                          lastDate: DateTime.now());

                      if (res is DateTimeRange) {
                        startDate = DateFormat('yyyy-MM-dd').format(res.start);
                        endDate = DateFormat('yyyy-MM-dd').format(res.end);
                        _refresh();
                        setState(() {
                          range = res;
                        });
                      }
                    }

                    if (i == 3) {
                      selectedStatuses = "";
                      startDate = "";
                      endDate = "";
                      selectedType = "";
                      await _showTypeFilterDialog(context);
                      // await _showTypeFilterDialog();
                    }

                    if (i == 4) {
                      setState(() {
                        selectedStatuses = "";
                        startDate = "";
                        endDate = "";
                        selectedType = "";
                        _refresh();
                      });
                    }
                  },
                ),
                Gap(15.w)
              ],
            ),
          ),
          body: SizedBox.expand(
            child: RefreshIndicator(
              onRefresh: () => Future.sync(() => _refresh()),
              child: Column(
                children: [
                  Expanded(
                    child: PagedListView<int, TransactionResponse>(
                        pagingController: _pagingController,
                        padding: const EdgeInsets.all(8.0),
                        scrollDirection: Axis.vertical,
                        physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics()),
                        builderDelegate:
                            PagedChildBuilderDelegate<TransactionResponse>(
                          itemBuilder: (context, item, index) {
                            return TransactionHistoryItem(
                              item: item,
                            );
                          },
                          firstPageErrorIndicatorBuilder: (_) => LoadingError(
                            callback: _refresh,
                            msg: errorMsg,
                          ),
                          noItemsFoundIndicatorBuilder: (_) => NoData(
                            callback: _refresh,
                            msg: AppLocalizations.of(context)
                                    ?.noTransactionHistory ??
                                "You do not have any transaction history",
                          ),
                          firstPageProgressIndicatorBuilder: (_) =>
                              _loadingItems(),
                        )),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _loadingItems() {
    return const Column(
      children: [
        TransactionHistoryItemLoading(),
        TransactionHistoryItemLoading(),
        TransactionHistoryItemLoading(),
        TransactionHistoryItemLoading(),
      ],
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showTypeFilterDialog(BuildContext context) async {
    var result = await transferService.getServices();
    if (result is SuccessState) {
      var services = List<ServiceModel>.from(result.value);
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title:
              Text(AppLocalizations.of(context)?.selectType ?? 'Select Type'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: services
                .map<Widget>((e) => ListTile(
                      title: Text(e.name),
                      onTap: () {
                        setState(() {
                          selectedType = e.name;
                        });
                        Navigator.of(context).pop();
                        _refresh();
                      },
                    ))
                .toList(),
          ),
        ),
      );
    }
  }
}

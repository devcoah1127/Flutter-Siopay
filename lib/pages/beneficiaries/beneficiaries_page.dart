import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/models/enums/beneficiaries_action.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/beneficiaries/add_beneficiary.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/beneficiary_list_item.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/widgets/no_data.dart';
import 'package:siopay/l10n/app_localizations.dart';

class BeneficiariesPage extends StatefulWidget {
  const BeneficiariesPage({super.key, this.action, this.filter});
  final BeneficiariesAction? action;
  final String? filter;

  @override
  State<BeneficiariesPage> createState() => _BeneficiariesPageState();
}

class _BeneficiariesPageState extends State<BeneficiariesPage>
    with AutomaticKeepAliveClientMixin {
  PagingController<int, Beneficiary> _pagingController =
      PagingController(firstPageKey: 1);
  final int _pageSize = 20;
  List<Beneficiary>? filteredBeneficiaries;
  String errorMsg = "";
  final searchController = TextEditingController();
  Timer? _debounce;

  double reducedHeight = 0;

  @override
  void initState() {
    super.initState();

    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
  }

  Future<void> _fetchPage(int pageKey) async {
    NetworkResult result = await beneficiaryService.getBeneficiaries(
        '?page=$pageKey'
        '&limit=$_pageSize'
        '${widget.action == BeneficiariesAction.pickBank ? '&country=${widget.filter}' : ''}');

    if (result is SuccessState) {
      if (result.value != null && result.value.length != 0) {
        List<Beneficiary> fetched = result.value;

        bool isLastPage = fetched.length < _pageSize;

        if (isLastPage) {
          _pagingController.appendLastPage(fetched);
        } else {
          final nextPageKey = pageKey + 1;
          _pagingController.appendPage(fetched, nextPageKey);
        }
        setState(() {});
      } else {
        _pagingController.appendLastPage([]);
        setState(() {});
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

  Future<void> _filterBeneficiaries(String query) async {
    Map<String, dynamic> req = {
      "search": searchController.text.trim(),
    };
    NetworkResult result =
        await beneficiaryService.searchBeneficiaries('/search', req);

    if (result is SuccessState) {
      _pagingController = PagingController(firstPageKey: 0);

      if (result.value != null && result.value.length != 0) {
        filteredBeneficiaries = result.value;

        _pagingController.appendLastPage(filteredBeneficiaries ?? []);
        setState(() {});
      } else {
        _pagingController.appendPage([], 0);
        setState(() {});
        // _pagingController.;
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
    // final results = allBeneficiaries.where((beneficiary) {
    //   return beneficiary.toLowerCase().contains(query.toLowerCase());
    // }).toList();

    // setState(() {
    //   filteredBeneficiaries = results;
    // });
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (value.isEmpty) {
        _pagingController = PagingController(firstPageKey: 1);
        // _pagingController.addPageRequestListener((pageKey) {
        _fetchPage(1);
        // });
      } else {
        _filterBeneficiaries(value);
      }
    });
  }

  void _hideKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;

    Size size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(size.width, 60.h),
        child: MAppBar(
          title:
              widget.action == null ? l10n.beneficiaries : l10n.selectReceiver,
        ),
      ),
      body: SizedBox.expand(
        child: RefreshIndicator(
          onRefresh: () => Future.sync(() => _refresh()),
          child: Column(
            children: [
              // Search Field
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  onChanged: _onSearchChanged,
                  controller: searchController,
                  onTapOutside: (event) => _hideKeyboard(),
                  decoration: InputDecoration(
                    hintText: l10n.searchBeneficiaries,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.cancel),
                      onPressed: () {
                        searchController.clear();
                        searchController.text = "";
                        _onSearchChanged('');
                        _hideKeyboard();
                      },
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              Expanded(
                  child: PagedListView<int, Beneficiary>(
                      pagingController: _pagingController,
                      padding: const EdgeInsets.all(8.0),
                      scrollDirection: Axis.vertical,
                      physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics()),
                      builderDelegate: PagedChildBuilderDelegate<Beneficiary>(
                        itemBuilder: (context, item, index) {
                          return BeneficiaryListItem(
                            beneficiary: item,
                            refresh: (v) {
                              if (widget.action == null) {
                                if (v == true) {
                                  _refresh();
                                }
                              } else {
                                Navigator.of(context).pop(v);
                              }
                            },
                            action: widget.action,
                          );
                        },
                        firstPageErrorIndicatorBuilder: (_) => LoadingError(
                          callback: _refresh,
                          msg: errorMsg,
                        ),
                        noItemsFoundIndicatorBuilder: (_) => NoData(
                          callback: _refresh,
                          msg: widget.filter == null
                              ? l10n.noBeneficiaries
                              : l10n.noBeneficiariesFoundFromSelectedCountry,
                        ),
                        firstPageProgressIndicatorBuilder: (_) =>
                            _loadingItems(),
                      ))),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        heroTag: 'beneficiary-fab',
        onPressed: () async {
          _hideKeyboard();

          await Navigator.of(context)
              .push(MaterialPageRoute(
                  builder: (_) => AddBeneficiaryPage(screen: "add")))
              .then((value) => value == null ? null : _refresh());
          // await Navigator.of(context).push(
          //   MaterialPageRoute(
          //     builder: (_) => AddBeneficiaryPage(),
          //   ),
          // );
          // var res = await Utils.showBottom(context, const AddBeneficiaryPage(),
          //     dismissible: true, showHandler: false);

          // if (res == true) {
          //   _refresh();
          // }
        },
        child: Icon(
          Icons.add,
          color: theme.primaryColor,
          size: 30.r,
        ),
      ),
    );
  }

  Widget _loadingItems() {
    return const SizedBox.expand(
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;
}

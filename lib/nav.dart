import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/beneficiaries/beneficiaries_page.dart';
import 'package:siopay/pages/history/history_page.dart';
import 'package:siopay/pages/home/new_home_screen.dart';
import 'package:siopay/pages/home/services_views/money_transfer_page.dart';
import 'package:siopay/pages/kyc/kyc_intro.dart';
import 'package:siopay/pages/more/more_page.dart';
import 'package:siopay/pages/transaction/send_page.dart';
import 'package:siopay/res/assets.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class Nav extends StatefulWidget {
  const Nav({super.key});

  @override
  State<Nav> createState() => NavState();
}

class NavState extends State<Nav> {
  static late BuildContext baseContext;
  static PageController controller = PageController();
  static ValueNotifier<int> indexNotifier = ValueNotifier(0);
  List<ServiceModel>? services;
  bool checkedKyc = false;
  List<c.Countries> fromcountries = [];

  @override
  void initState() {
    super.initState();
    controller = PageController();
    getAllCountries();
    getServices();
  }

  getServices() async {
    try {
      var result = await transferService.getServices();
      if (result is SuccessState) {
        services = result.value;
        // selectBankField =
        //     bankList?.bankDetail!.firstWhere((test) => test.id == bankId);
        // bankPaymentMethodController.text = selectBankField?.type ?? "";
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {}
  }

  Future<void> getAllCountries() async {
    // if (!mounted) return;
    // setState(() {
    //   countriesResult = NetworkResult.loading('');
    // });

    try {
      final result = await transferService.getCountries();

      if (!mounted) return;

      if (result is SuccessState) {
        fromcountries = result.value.data.countries;
        setState(() {});
      } else if (result is ErrorState) {}
    } catch (e, stack) {
      if (!mounted) return;
    }
  }

  static jumpPage(int page) {
    indexNotifier.value = page;
    controller.jumpToPage(page);
  }

  var icons = [
    [Icons.dashboard_outlined, 'home'],
    [Icons.history, 'history'],
    [CupertinoIcons.person_2, 'beneficiaries'],
    [Icons.more_vert, 'more']
  ];

  @override
  Widget build(BuildContext context) {
    baseContext = context;

    if (!checkedKyc) {
      _checkKycStatus();
    }

    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return AnnotatedRegion(
          value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              systemNavigationBarColor: Colors.white),
          child: Scaffold(
            body: PageView(
              controller: controller,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                NewHomePages(),
                HistoryPage(),
                BeneficiariesPage(),
                MorePage()
              ],
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                var serviceValue = services
                    ?.firstWhere((test) => test.name == "Money Transfer");
                push(context, MoneyTransferForm(service: serviceValue));
              },
              backgroundColor: theme.primaryColor,
              tooltip: AppLocalizations.of(context)?.sendMoney ?? 'Send Money',
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r)),
              elevation: 5,
              child: Image.asset(
                Assets.iconPlane,
                color: Colors.white,
                width: 25.r,
                height: 25.r,
              ),
            ),
            bottomNavigationBar: ValueListenableBuilder(
              valueListenable: indexNotifier,
              builder: (_, index, __) {
                return AnimatedBottomNavigationBar.builder(
                  itemCount: 4,
                  activeIndex: index,
                  onTap: (i) {
                    jumpPage(i);
                  },
                  tabBuilder: (idx, active) {
                    return Column(
                      children: [
                        Gap(3.h),
                        Icon(
                          icons[idx][0] as IconData?,
                          size: 25.r,
                          color: active ? theme.primaryColor : Colors.grey,
                        ),
                        Gap(3.h),
                        Text(
                          _getLocalizedText(context, icons[idx][1].toString()),
                          style: theme.regularTxt.copyWith(
                              fontSize: 12.sp,
                              color: active ? theme.primaryColor : Colors.grey),
                        )
                      ],
                    );
                  },
                  gapLocation: GapLocation.center,
                  notchSmoothness: NotchSmoothness.smoothEdge,
                  blurEffect: true,
                  backgroundColor: Colors.white,
                  elevation: 10,
                  shadow: BoxShadow(
                      color: Colors.black.withOpacity(.5),
                      spreadRadius: 8.r,
                      blurRadius: 6.r),
                );
              },
            ),
          ),
        );
      },
    );
  }

  _checkKycStatus() async {
    NetworkResult result = await userService.getKycStatus();

    if (result is SuccessState) {
      checkedKyc = true;

      KycStatus status = result.value;

      if (!status.info) {
        push(
            baseContext,
            KycIntroPage(
              kycStatus: status,
            ));
      }
    }
  }

  String _getLocalizedText(BuildContext context, String key) {
    switch (key) {
      case 'home':
        return AppLocalizations.of(context)?.home ?? 'Home';
      case 'history':
        return AppLocalizations.of(context)?.history ?? 'History';
      case 'beneficiaries':
        return AppLocalizations.of(context)?.beneficiaries ?? 'Beneficiaries';
      case 'more':
        return AppLocalizations.of(context)?.more ?? 'More';
      default:
        return key;
    }
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera/camera.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_camera_overlay/flutter_camera_overlay.dart';
import 'package:flutter_camera_overlay/model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/network/file_service.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/utils/custom_dropdown_field.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/l10n/app_localizations.dart';

class DSKycIdTab extends StatefulWidget {
  const DSKycIdTab({super.key, required this.next, required this.back});
  final Function next;
  final Function back;

  @override
  State<DSKycIdTab> createState() => _DSKycIdTabState();
}

class _DSKycIdTabState extends State<DSKycIdTab> {
  List<String> docTypes = [];
  String? docType;

  late KycStatus kycStatus;
  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  File? _front, _back;
  c.Countries? selectedIssueCountry;
  c.States? selectedIssueStates;
  c.Cities? selectedIssueCity;
  List<c.States> availableIssueStates = [];
  List<c.Cities> availableIssueCities = [];
  static List<c.Countries> fromcountries = [];
  final issueCountryController = TextEditingController();
  final issueStateController = TextEditingController();
  final issueCityController = TextEditingController();
  final identityNo = TextEditingController();
  final issueAuthorityController = TextEditingController();
  final issueDateController = TextEditingController();
  final expiryDateController = TextEditingController();

  @override
  void initState() {
    super.initState();

    kycStatus = kycService.kycStatus;
    _fetchCountries();
    _getData();
  }

  Future<void> _fetchCountries() async {
    final result = await transferService.getCountries();
    if (result is SuccessState) {
      setState(() {
        fromcountries = result.value.data.countries;
      });
    }
    // Optionally handle error state here
  }

  _getData() async {
    if (kycStatus.identity) {
      // We'll set the docType in build method after l10n is available
      _front = kycStatus.data['document_front'] == null
          ? null
          : File(kycStatus.data['document_front']);
      _back = kycStatus.data['document_back'] == null
          ? null
          : File(kycStatus.data['document_back']);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;

    // Initialize localized document types
    docTypes = [
      l10n.passport,
      l10n.idCard,
      l10n.license,
      l10n.nationalCard,
      l10n.euResidentCard
    ];

    // Set docType based on saved data if available
    if (kycStatus.identity && docType == null) {
      docType = kycStatus.data['document_type_id'].toString() == '1'
          ? l10n.passport
          : l10n.idCard;
    }

    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: theme.screenPadding,
        physics: theme.bouncingPhysics,
        child: _body(context),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      autovalidateMode: validationMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(5.h),
          FormLabel(label: l10n.documentType),
          SizedBox(
            width: _size.width,
            child: DropdownButtonFormField(
              value: docType,
              decoration:
                  theme.formDeco.copyWith(hintText: l10n.selectDocumentType),
              isExpanded: true,
              items: docTypes
                  .map((e) => DropdownMenuItem<String?>(
                      value: e,
                      child: SizedBox(
                        child: AutoSizeText(
                          e,
                          style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                        ),
                      )))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  docType = v;
                });
              },
              validator: (v) {
                if (v == null) {
                  return l10n.selectDocumentTypeValidation;
                }

                return null;
              },
            ),
          ),
          Gap(30.h),

          ///ADDRESS FIELD
          FormLabel(label: l10n.identityNo),
          TextFormField(
            controller: identityNo,
            keyboardType: TextInputType.numberWithOptions(signed: true),
            textInputAction: TextInputAction.next,
            enableSuggestions: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Gap(10.w),
                  Icon(
                    Icons.perm_identity,
                    color: theme.primaryColor,
                  ),
                  Gap(10.w),
                ],
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return l10n.enterIdentityNo;
              }
              return null;
            },
          ),
          Gap(20.h),
          FormLabel(label: l10n.issueCountry),
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Colors.grey.withOpacity(.3)),
            child: fromcountries.isEmpty
                ? TextFormField(
                    controller: issueCountryController,
                    enabled: false,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      hintText: l10n.loadingCountries,
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.flag,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                    ),
                  )
                : Row(
                    children: [
                      if (selectedIssueCountry != null)
                        Padding(
                          padding: EdgeInsets.only(left: 12.w),
                          child: Flag.fromString(
                            selectedIssueCountry!.id.toString(),
                            width: 25.r,
                            height: 25.r,
                          ),
                        ),
                      Expanded(
                        child: CustomDropDownSearch(
                          validator: (p0) {
                            if (p0 == null) {
                              return l10n.selectIssueCountry;
                            }
                            return null;
                          },
                          searchText: l10n.searchIssueCountry,
                          hintText: l10n.searchIssueCountry,
                          maxPopupHeight: 250,
                          showSearchbar: true,
                          filterFn: (p0, p1) {
                            return (p0?.toString() ?? '')
                                .toLowerCase()
                                .contains(p1.toLowerCase());
                          },
                          itemAsString: (val) => val.toString(),
                          selectedItem: selectedIssueCountry?.name,
                          items:
                              fromcountries.map((e) => e.name ?? "").toList(),
                          onChanged: (newValue) {
                            setState(() {
                              selectedIssueCountry = fromcountries
                                  .firstWhere((e) => newValue == e.name);
                              availableIssueStates =
                                  selectedIssueCountry?.states ?? [];
                              selectedIssueStates = null;
                              issueStateController.clear();
                              availableIssueCities = [];
                              selectedIssueCity = null;
                              issueCityController.clear();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
          ),
          Gap(20.h),
          FormLabel(label: l10n.issueState),
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Colors.grey.withOpacity(.3)),
            child: availableIssueStates.isEmpty
                ? TextFormField(
                    controller: issueStateController,
                    enabled: false,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      hintText: l10n.selectIssueCountryFirst,
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.location_city,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: CustomDropDownSearch(
                          validator: (p0) {
                            if (p0 == null) {
                              return l10n.selectIssueState;
                            }
                            return null;
                          },
                          searchText: l10n.searchIssueState,
                          hintText: l10n.searchIssueState,
                          maxPopupHeight: 200,
                          showSearchbar: true,
                          filterFn: (p0, p1) {
                            return (p0?.toString() ?? '')
                                .toLowerCase()
                                .contains(p1.toLowerCase());
                          },
                          itemAsString: (val) => val.toString(),
                          selectedItem: selectedIssueStates?.name,
                          items: availableIssueStates
                              .map((e) => e.name ?? '')
                              .toList(),
                          onChanged: (newValue) {
                            setState(() {
                              selectedIssueStates = availableIssueStates
                                  .firstWhere((e) => newValue == e.name);
                              issueStateController.text =
                                  selectedIssueStates?.name ?? '';
                              availableIssueCities =
                                  selectedIssueCountry?.city ?? [];
                              selectedIssueCity = null;
                              issueCityController.clear();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
          ),
          Gap(20.h),
          FormLabel(label: l10n.issueCity),
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Colors.grey.withOpacity(.3)),
            child: availableIssueCities.isEmpty
                ? TextFormField(
                    controller: issueCityController,
                    enabled: false,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      hintText: l10n.selectIssueStateFirst,
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.location_on,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: CustomDropDownSearch(
                          validator: (p0) {
                            if (p0 == null) {
                              return l10n.selectIssueCity;
                            }
                            return null;
                          },
                          searchText: l10n.searchIssueCity,
                          hintText: l10n.searchIssueCity,
                          maxPopupHeight: 200,
                          showSearchbar: true,
                          filterFn: (p0, p1) {
                            return (p0?.toString() ?? '')
                                .toLowerCase()
                                .contains(p1.toLowerCase());
                          },
                          itemAsString: (val) => val.toString(),
                          selectedItem: selectedIssueCity?.name,
                          items: availableIssueCities
                              .map((e) => e.name ?? '')
                              .toList(),
                          onChanged: (newValue) {
                            setState(() {
                              selectedIssueCity = availableIssueCities
                                  .firstWhere((e) => newValue == e.name);
                              issueCityController.text =
                                  selectedIssueCity?.name ?? '';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
          ),
          Gap(20.h),
          FormLabel(label: l10n.issueAuthority),
          TextFormField(
            controller: issueAuthorityController,
            textInputAction: TextInputAction.next,
            enableSuggestions: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(
              hintText: l10n.enterIssueAuthority,
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Gap(10.w),
                  Icon(
                    Icons.account_balance,
                    color: theme.primaryColor,
                  ),
                  Gap(10.w),
                ],
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return l10n.enterIssueAuthorityValidation;
              }
              return null;
            },
          ),
          Gap(20.h),
          FormLabel(label: l10n.issueDate),
          TextFormField(
            controller: issueDateController,
            readOnly: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(
              hintText: l10n.selectIssueDate,
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Gap(10.w),
                  Icon(
                    Icons.date_range,
                    color: theme.primaryColor,
                  ),
                  Gap(10.w),
                ],
              ),
            ),
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                issueDateController.text =
                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
              }
            },
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return l10n.selectIssueDateValidation;
              }
              return null;
            },
          ),
          Gap(20.h),
          FormLabel(label: l10n.expiryDate),
          TextFormField(
            controller: expiryDateController,
            readOnly: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(
              hintText: l10n.selectExpiryDate,
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Gap(10.w),
                  Icon(
                    Icons.event,
                    color: theme.primaryColor,
                  ),
                  Gap(10.w),
                ],
              ),
            ),
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                expiryDateController.text =
                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
              }
            },
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return l10n.selectExpiryDateValidation;
              }
              return null;
            },
          ),
          Gap(20.h),

          ///FRONT SIDE
          InkWell(
            onTap: () async {
              var res =
                  await pushWait(context, SnapID(title: l10n.scanFrontOfCard));

              if (res is XFile) {
                setState(() {
                  _front = File(res.path);
                });
              }
            },
            child: Container(
              width: _size.width,
              height: 200.h,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: theme.primaryColor,
                  ),
                  color: theme.primaryColor.withOpacity(.3)),
              child: _front == null && kycStatus.data['document_front'] == null
                  ? Center(
                      child: SizedBox(
                        width: 220.w,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.photo_on_rectangle,
                              color: theme.primaryColor,
                              size: 40.r,
                            ),
                            Gap(10.h),
                            Text(
                              l10n.frontSide,
                              style: theme.semiBoldTxt
                                  .copyWith(color: theme.primaryColor),
                            ),
                            Gap(10.h),
                            Text(
                              l10n.tapToScanFrontSide,
                              style: theme.mediumTxt
                                  .copyWith(color: theme.primaryColor),
                              textAlign: TextAlign.center,
                            )
                          ],
                        ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.file(
                        _front!,
                        fit: BoxFit.cover,
                      )),
            ),
          ),
          Gap(20.h),

          ///BACK SIDE
          InkWell(
            onTap: () async {
              var res =
                  await pushWait(context, SnapID(title: l10n.scanBackOfCard));

              if (res is XFile) {
                setState(() {
                  _back = File(res.path);
                });
              }
            },
            child: Container(
              width: _size.width,
              height: 200.h,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: theme.primaryColor,
                  ),
                  color: theme.primaryColor.withOpacity(.3)),
              child: _back == null && kycStatus.data['document_back'] == null
                  ? Center(
                      child: SizedBox(
                        width: 220.w,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.photo_on_rectangle,
                              color: theme.primaryColor,
                              size: 40.r,
                            ),
                            Gap(10.h),
                            Text(
                              l10n.backSide,
                              style: theme.semiBoldTxt
                                  .copyWith(color: theme.primaryColor),
                            ),
                            Gap(10.h),
                            Text(
                              l10n.tapToScanBackSide,
                              style: theme.mediumTxt
                                  .copyWith(color: theme.primaryColor),
                              textAlign: TextAlign.center,
                            )
                          ],
                        ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.file(
                        _back!,
                        fit: BoxFit.cover,
                      )),
            ),
          ),
          Gap(30.h),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () async {
                if (_front == null) {
                  await showAlert(msg: l10n.scanFrontSideOfDocument);
                  return;
                }
                if (_back == null) {
                  await showAlert(msg: l10n.scanBackSideOfDocument);
                  return;
                }

                if (!_formKey.currentState!.validate()) {
                  setState(() {
                    validationMode = AutovalidateMode.onUserInteraction;
                  });
                  return;
                }

                _submitIdentificationInfo();
                SimpleFontelicoProgressDialog pr = showPr(context);

                Map country =
                    Utils.getCountryByAlpha2(userService.userDetails.country);

                for (int i = 0; i < 2; i++) {
                  Map<String, String> data = {
                    'document_type': _getDocumentTypeForApi(docType, l10n),
                    'side': i == 0 ? 'front' : 'back',
                    'issued_country': country['alpha3']
                  };

                  NetworkResult result = await kycService.updateKycID(
                      i == 0 ? _front! : _back!, data);

                  if (result is SuccessState) {
                    if (i == 0) continue;

                    var syncResult = await _toSioApi();

                    if (syncResult is SuccessState) {
                      pr.hide();
                      await showAlert(
                          msg: l10n.submittedSuccessfully,
                          txt: l10n.continueToNextStep,
                          type: ArtSweetAlertType.success);

                      widget.next();
                    } else {
                      pr.hide();
                      showAlert(msg: (syncResult as ErrorState).msg);
                      break;
                    }
                  } else {
                    pr.hide();
                    showAlert(msg: (result as ErrorState).msg);
                    break;
                  }
                }
              },
              style: theme.priBtnStyle,
              child: SizedBox(
                height: theme.kBtnHeight,
                width: _size.width * .8,
                child: Center(
                  child: Text(
                    l10n.submit,
                    style: theme.semiBoldTxt.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          Gap(10.h),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () {
                widget.back();
              },
              child: Text(
                l10n.back,
                style: theme.mediumTxt
                    .copyWith(decoration: TextDecoration.underline),
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<NetworkResult> _toSioApi() async {
    final l10n = AppLocalizations.of(context)!;
    return await FileService().fileUploadMultipart(
      files: [
        /*{
        'key': 'document_front',
        'file': _front
      },{
        'key': 'document_back',
        'file': _back
      },*/
      ],
      field: {
        'document_type_id':
            _getDocumentTypeForApi(docType, l10n) == 'passport' ? '1' : '2',
      },
      urlPath: 'kyc/document-verification',
    );
  }

  // Helper method to convert localized document type to API format
  String _getDocumentTypeForApi(
      String? localizedDocType, AppLocalizations l10n) {
    if (localizedDocType == null) return '';

    // Convert localized strings back to API format
    if (localizedDocType == l10n.passport) return 'passport';
    if (localizedDocType == l10n.idCard) return 'id_card';
    if (localizedDocType == l10n.license) return 'license';
    if (localizedDocType == l10n.nationalCard) return 'national_card';
    if (localizedDocType == l10n.euResidentCard) return 'eu_resident_card';

    // Fallback to original logic
    return localizedDocType.replaceAll(' ', '_').toLowerCase();
  }

  Future<void> _submitIdentificationInfo() async {
    final l10n = AppLocalizations.of(context)!;
    String? frontBase64File;
    String? backBase64File;
    if (_front != null) {
      final bytes = await _front!.readAsBytes();
      frontBase64File = base64Encode(bytes);
    }

    if (_back != null) {
      final bytes = await _back!.readAsBytes();
      backBase64File = base64Encode(bytes);
    }
    final req = {
      "identity_type": _getDocumentTypeForApi(docType, l10n),
      "identity_no": identityNo.text.trim(),
      "issue_country": selectedIssueCountry?.id,
      "issue_state": selectedIssueStates?.id,
      "issue_city": selectedIssueCity?.id,
      "issue_authority": issueAuthorityController.text.trim(),
      "issue_date": issueDateController.text.trim(),
      "expiry_date": expiryDateController.text.trim(),
      "identity_front_image": _front != null ? frontBase64File : null,
      "identity_back_image": _back != null ? backBase64File : null,
    };
    final result = await userService.updateIdInfo(req);
    setState(() {});
    if (result is SuccessState) {
      // await showAlert(
      //   msg: 'Identification information submitted successfully',
      //   txt: 'Continue to the next step',
      //   type: ArtSweetAlertType.success,
      // );
      // widget.next();
    } else {
      await showAlert(msg: (result as ErrorState).msg);
    }
  }
}

class SnapID extends StatefulWidget {
  const SnapID({super.key, required this.title});
  final String title;

  @override
  State<SnapID> createState() => _SnapIDState();
}

class _SnapIDState extends State<SnapID> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title,
            style: theme.boldTxt.copyWith(color: theme.primaryColor),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        extendBodyBehindAppBar: true,
        body: FutureBuilder<List<CameraDescription>?>(
          future: availableCameras(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data == null) {
                return Align(
                    alignment: Alignment.center,
                    child: Text(
                      l10n.noCameraFound,
                      style: TextStyle(color: Colors.black),
                    ));
              }

              return CameraOverlay(snapshot.data!.first,
                  CardOverlay.byFormat(OverlayFormat.cardID2), (XFile file) {
                Navigator.of(context).pop(file);
              },
                  info: l10n.positionIdCardWithinRectangle,
                  label: l10n.scanningIdCard);
            } else {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
          },
        ));
  }
}
// "identity_no": "1234567890123",
//   "issue_country": 160,                   // number
//   "issue_state": 101,                     // number
//   "issue_city": 5012,                     // number
//   "issue_authority": "NADRA",
//   "issue_date": "2016-05-20",
//   "expiry_date": "2030-05-20",

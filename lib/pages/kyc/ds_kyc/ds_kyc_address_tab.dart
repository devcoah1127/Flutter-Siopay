import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/network/file_service.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/l10n/app_localizations.dart';

class DSKycAddressTab extends StatefulWidget {
  const DSKycAddressTab({super.key, required this.next, required this.back});
  final Function next;
  final Function back;

  @override
  State<DSKycAddressTab> createState() => _DSKycAddressTabState();
}

class _DSKycAddressTabState extends State<DSKycAddressTab> {
  List<Map<String, String>> addressTypes = [];
  String? addressType;

  late KycStatus kycStatus;
  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  List<File> _files = [];

  @override
  void initState() {
    super.initState();

    kycStatus = kycService.kycStatus;

    _getData();
  }

  _getData() async {
    if (kycStatus.address) {
      addressType = kycStatus.data['proof_of_address_type_id'].toString() == '1'
          ? 'residence_permit'
          : 'poa';

      if (kycStatus.data['proof_of_address'] != null) {
        _files = [File(kycStatus.data['proof_of_address'])];
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.sizeOf(context);

    // Initialize localized address types
    addressTypes = [
      {'id': 'residence_permit', 'name': l10n.residencePermit},
      {'id': 'poa', 'name': l10n.proofOfAddress}
    ];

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
              value: addressType,
              decoration:
                  theme.formDeco.copyWith(hintText: l10n.selectDocumentType),
              isExpanded: true,
              items: addressTypes
                  .map((e) => DropdownMenuItem<String>(
                      value: e['id']!,
                      child: SizedBox(
                        child: AutoSizeText(
                          e['name']!,
                          style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                        ),
                      )))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  addressType = v;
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
          Gap(20.h),

          ///DOC
          InkWell(
            onTap: () async {
              List<String> pictures;
              try {
                pictures =
                    await CunningDocumentScanner.getPictures(noOfPages: 1) ??
                        [];

                for (var s in pictures) {
                  _files.add(File(s));
                }
                setState(() {});
              } catch (_) {}
            },
            child: Container(
              width: _size.width,
              height: _size.height * .6,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: theme.primaryColor,
                  ),
                  color: theme.primaryColor.withOpacity(.3)),
              child: _files.isEmpty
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
                              l10n.tapToScanDocument,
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
                        _files[0],
                        fit: BoxFit.contain,
                      ),
                    ),
            ),
          ),
          Gap(30.h),

          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                if (!_formKey.currentState!.validate()) {
                  setState(() {
                    validationMode = AutovalidateMode.onUserInteraction;
                  });
                  return;
                }
                if (_files.isEmpty) {
                  await showAlert(msg: l10n.scanDocument);
                  return;
                }

                SimpleFontelicoProgressDialog pr = showPr(context);

                Map country =
                    Utils.getCountryByAlpha2(userService.userDetails.country);

                Map<String, String> data = {
                  'document_type': addressType.toString(),
                  'side': 'front',
                  'issued_country': country['alpha3']
                };

                NetworkResult result =
                    await kycService.updateKycPOA(_files[0], data);

                if (result is SuccessState) {
                  var syncResult = await _toSioApi();

                  if (syncResult is SuccessState) {
                    NetworkResult verificationResult =
                        await kycService.kycProceedVerification();

                    if (verificationResult is SuccessState) {
                      pr.hide();

                      kycStatus.info = true;

                      await showAlert(
                          msg: l10n.verificationDetailsSubmitted,
                          txt: l10n.verificationMayTakeDays,
                          type: ArtSweetAlertType.success);

                      Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const Nav()),
                          (route) => false);
                    } else {
                      pr.hide();
                      showAlert(msg: (verificationResult as ErrorState).msg);
                    }
                  } else {
                    pr.hide();
                    showAlert(msg: (syncResult as ErrorState).msg);
                  }
                } else {
                  pr.hide();
                  showAlert(msg: (result as ErrorState).msg);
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
    return await FileService().fileUploadMultipart(
      files: [
        /*{
        'key': 'proof_of_address',
        'file': _files[0]
      }*/
      ],
      field: {
        'proof_of_address_type_id': addressType.toString() == 'poa' ? '2' : '1',
      },
      urlPath: 'kyc/proof-of-address',
    );
  }
}

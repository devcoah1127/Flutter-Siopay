import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera/camera.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/res/assets.dart';
import 'package:siopay/res/strings.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/l10n/app_localizations.dart';

class DSKycFaceTab extends StatefulWidget {
  const DSKycFaceTab({super.key, required this.next, required this.back});
  final Function next;
  final Function back;

  @override
  State<DSKycFaceTab> createState() => _DSKycFaceTabState();
}

class _DSKycFaceTabState extends State<DSKycFaceTab> {
  late Size _size;
  late KycStatus kycStatus;
  dynamic _file;

  @override
  void initState() {
    super.initState();

    kycStatus = kycService.kycStatus;

    if (kycStatus.selfie && kycStatus.data['selfie'] != null) {
      _file = File(kycStatus.data['selfie']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.sizeOf(context);

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_file == null && !kycStatus.selfie)
            Column(
              children: [
                SizedBox(
                  width: _size.width * .8,
                  height: _size.width * .8,
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Image.asset(
                        Assets.imgFace,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Gap(10.h),
                Text(
                  l10n.takeSelfie,
                  style: theme.boldTxt
                      .copyWith(fontSize: 30.sp, color: theme.primaryColor),
                ),
                Gap(20.h),
                Text(
                  l10n.selfieInstructions,
                  style: theme.regularTxt,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          if (_file != null)
            Container(
              width: _size.width * .8,
              height: _size.width * .8,
              margin: EdgeInsets.symmetric(vertical: 50.h),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(_size.width * .8 / 2),
                        border: Border.all(color: theme.primaryColor, width: 4),
                        boxShadow: [
                          BoxShadow(
                              color: theme.primaryColor.withOpacity(.3),
                              blurRadius: 20.r,
                              spreadRadius: 8.r)
                        ]),
                    clipBehavior: Clip.antiAlias,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(_size.width * .8 / 2),
                      child: _file is File
                          ? Image.file(
                              _file!,
                              fit: BoxFit.cover,
                            )
                          : CachedNetworkImage(
                              imageUrl: kycStatus.data['selfie'],
                              httpHeaders: const {
                                "ds-api-token": Strings.dsApiKey
                              },
                              fit: BoxFit.cover,
                              color: Colors.grey.shade400,
                              placeholder: (_, __) => FadeShimmer.round(
                                size: _size.width * .8 / 2,
                                baseColor: theme.shimmerBaseColor,
                                highlightColor: theme.shimmerHighlight,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 20.r,
                    right: 20.r,
                    child: InkWell(
                      onTap: () {
                        _takePic(context);
                      },
                      borderRadius: BorderRadius.circular(20.r),
                      child: CircleAvatar(
                        backgroundColor: theme.primaryColor,
                        radius: 30.r,
                        child: Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 40.r,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          Gap(40.h),
          TextButton(
            onPressed: () async {
              if (_file is! File) {
                _takePic(context);
              } else {
                SimpleFontelicoProgressDialog pr = showPr(context);

                Map country =
                    Utils.getCountryByAlpha2(userService.userDetails.country);

                Map<String, String> data = {
                  'document_type': 'selfie',
                  'issued_country': country['alpha3']
                };

                NetworkResult result =
                    await kycService.updateKycSelfie(_file!, data);

                if (result is SuccessState) {
                  kycStatus.data['selfie'] = result.value;

                  var syncResult = await _toSioApi();
                  pr.hide();

                  if (syncResult is SuccessState) {
                    await showAlert(
                        msg: l10n.submittedSuccessfully,
                        txt: l10n.continueToNextStep,
                        type: ArtSweetAlertType.success);

                    kycStatus.selfie = true;
                    widget.next();
                  } else {
                    pr.hide();
                    showAlert(msg: (syncResult as ErrorState).msg);
                  }
                } else {
                  pr.hide();
                  showAlert(msg: (result as ErrorState).msg);
                }
              }
            },
            style: theme.priBtnStyle,
            child: SizedBox(
              height: theme.kBtnHeight,
              width: _size.width * .8,
              child: Center(
                child: Text(
                  _file == null ? l10n.proceed : l10n.next,
                  style: theme.semiBoldTxt.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
          Gap(10.h),
          TextButton(
            onPressed: () {
              widget.back();
            },
            child: Text(
              l10n.back,
              style: theme.mediumTxt
                  .copyWith(decoration: TextDecoration.underline),
            ),
          )
        ],
      ),
    );
  }

  _takePic(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    var permission = await Permission.camera.request();

    if (!permission.isGranted) {
      await showAlert(msg: l10n.cameraPermissionRequired);
      return;
    }

    List<CameraDescription> cameras = await availableCameras();
    try {
      var cam = cameras
          .firstWhere((c) => c.lensDirection == CameraLensDirection.front);

      var res = await pushWait(context, SelfiePage(camera: cam));

      if (res is XFile) {
        setState(() {
          _file = File(res.path);
        });
      }
    } catch (_) {
      await showAlert(msg: l10n.frontCameraRequired);
      return;
    }
  }

  Future<NetworkResult> _toSioApi() async {
    return await userService.updateKycSelfie(_file!);
  }
}

class SelfiePage extends StatefulWidget {
  const SelfiePage({super.key, required this.camera});
  final CameraDescription camera;

  @override
  State<SelfiePage> createState() => _SelfiePageState();
}

class _SelfiePageState extends State<SelfiePage> {
  late CameraController controller;

  @override
  void initState() {
    super.initState();

    controller = CameraController(widget.camera, ResolutionPreset.max);
    controller.initialize().then((_) {
      if (!mounted) {
        return;
      }
      setState(() {});
    }).catchError((Object e) {
      if (e is CameraException) {
        switch (e.code) {
          case 'CameraAccessDenied':
            // Handle access errors here.
            break;
          default:
            // Handle other errors here.
            break;
        }
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Size size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.faceVerification,
          style: theme.boldTxt
              .copyWith(color: theme.primaryColor, fontSize: 30.sp),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SizedBox(
        width: size.width,
        height: size.height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: size.width,
              height: size.width * 1.5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(controller),
                  Center(
                    child: Container(
                      width: size.width,
                      height: size.width,
                      margin: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: Colors.white, width: 3)),
                    ),
                  )
                ],
              ),
            ),
            Gap(10.h),
            TextButton(
              onPressed: () async {
                var file = await controller.takePicture();

                Navigator.of(context).pop(file);
              },
              style: theme.priBtnStyle,
              child: SizedBox(
                height: theme.kBtnHeight,
                width: size.width * .8,
                child: Center(
                  child: Text(
                    l10n.takePicture,
                    style: theme.semiBoldTxt.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

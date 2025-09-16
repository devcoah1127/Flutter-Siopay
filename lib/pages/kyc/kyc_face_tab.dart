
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

class KycFaceTab extends StatefulWidget {
  const KycFaceTab({super.key, required this.next, required this.back, required this.kycStatus});
  final KycStatus kycStatus;
  final Function next;
  final Function back;

  @override
  State<KycFaceTab> createState() => _KycFaceTabState();
}

class _KycFaceTabState extends State<KycFaceTab> {

  late Size _size;
  File? _file;


  @override
  void initState() {
    super.initState();


    if(widget.kycStatus.selfie){
      _file = File(widget.kycStatus.data['selfie']);
    }

  }

  @override
  Widget build(BuildContext context) {

    _size = MediaQuery.sizeOf(context);

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          if(_file == null && !widget.kycStatus.selfie)Column(
            children: [
              SizedBox(
                width: _size.width *.8,
                height: _size.width* .8,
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
                'Take a Selfie',
                style: theme.boldTxt.copyWith(
                    fontSize: 30.sp,
                    color: theme.primaryColor
                ),
              ),
              Gap(20.h),
              Text(
                'Ensure you take the picture in a well lit environment,'
                    '\n with your face showing clearly,'
                    ' \n with a plane background',
                style: theme.regularTxt,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          if(_file != null || widget.kycStatus.selfie)Container(
            width: _size.width*.8,
            height: _size.width *.8,
            margin: EdgeInsets.symmetric(vertical: 50.h),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_size.width*.8 /2),
                    border: Border.all(color: theme.primaryColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primaryColor.withOpacity(.3),
                        blurRadius: 20.r,
                        spreadRadius: 8.r
                      )
                    ]
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_size.width*.8 /2),
                    child: !widget.kycStatus.selfie?Image.file(
                      _file!,
                      fit: BoxFit.cover,
                    ):CachedNetworkImage(
                      imageUrl: widget.kycStatus.data['selfie'],
                      fit: BoxFit.cover,
                      color: Colors.grey.shade400,
                      placeholder: (_,__) => FadeShimmer.round(
                        size: _size.width*.8 / 2,
                        baseColor: theme.shimmerBaseColor,
                        highlightColor: theme.shimmerHighlight,
                      ),
                    ),
                  ),
                ),
                if(!widget.kycStatus.selfie)Positioned(
                  bottom: 20.r,
                  right: 20.r,
                  child: InkWell(
                    onTap: (){
                      _takePic(context);
                    },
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
              if(_file == null){

                _takePic(context);
              }else{
                if(widget.kycStatus.selfie){
                  widget.next();
                  return;
                }
                SimpleFontelicoProgressDialog pr = showPr(context);

                NetworkResult result = await userService.updateKycSelfie(_file!);
                pr.hide();

                if(result is SuccessState){

                  await showAlert(msg: 'Submitted Successfully',
                  txt: 'Continue to the next step',
                  type: ArtSweetAlertType.success);

                  widget.kycStatus.selfie = true;
                  widget.next();

                }else{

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
                  _file==null?'Proceed':'Next',
                  style: theme.semiBoldTxt.copyWith(
                      color: Colors.white
                  ),
                ),
              ),
            ),
          ),
          Gap(10.h),

          TextButton(
            onPressed: (){
              widget.back();
            },
            child: Text(
              'Back',
              style: theme.mediumTxt.copyWith(
                  decoration: TextDecoration.underline
              ),
            ),
          )
        ],
      ),
    );

  }

  _takePic(BuildContext context) async {

    var permission = await Permission.camera.request();

    if(!permission.isGranted){
      await showAlert(msg: 'This permission is required to continue');
      return;
    }

    List<CameraDescription> cameras = await availableCameras();
    try {
      var cam = cameras.firstWhere((c) => c.lensDirection==CameraLensDirection.front);

      var res = await pushWait(context, SelfiePage(camera: cam));

      if(res is XFile){

        setState(() {
          _file = File(res.path);
        });
      }

    } catch (_) {
      await showAlert(msg: 'Only a front camera can be used for this step');
      return;
    }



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

    Size size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Face Verification',
          style: theme.boldTxt.copyWith(
            color: theme.primaryColor,
            fontSize: 30.sp
          ),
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
              height: size.width*1.5,
              child:  Stack(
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
                        border: Border.all(
                          color: Colors.white,
                          width: 3
                        )
                      ),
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
                    'Take Picture',
                    style: theme.semiBoldTxt.copyWith(
                        color: Colors.white
                    ),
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


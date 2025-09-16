import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera/camera.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_camera_overlay/flutter_camera_overlay.dart';
import 'package:flutter_camera_overlay/model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/network/file_service.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';

class KycIdTab extends StatefulWidget {
  const KycIdTab({super.key, required this.next, required this.back, required this.kycStatus});
  final KycStatus kycStatus;
  final Function next;
  final Function back;

  @override
  State<KycIdTab> createState() => _KycIdTabState();
}

class _KycIdTabState extends State<KycIdTab> {

  NetworkResult docsResult = NetworkResult.loading('');
  List docTypes = [];
  int? docType;

  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  File? _front, _back;

  bool canEdit = false;


  @override
  void initState() {
    super.initState();

    _getData();
  }

  _getData() async {

    setState(() {
      docsResult = NetworkResult.loading('');
    });

    docsResult = await auth.getDocTypes();

    if(docsResult is SuccessState){
      docTypes = (docsResult as SuccessState).value as List;
    }

    if(widget.kycStatus.identity){
      canEdit = false;

      docType = widget.kycStatus.data['document_type_id'];

    }else{
      canEdit = true;
    }

    setState(() {

    });

  }

  @override
  Widget build(BuildContext context) {

    _size = MediaQuery.sizeOf(context);

    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: theme.screenPadding,
        physics: theme.bouncingPhysics,
        child: _body(context),
      ),
    );

  }

  Widget _body(BuildContext context){

    if(docsResult is LoadingState){

      return const Center(
        child: CircularProgressIndicator(),
      );

    }

    if(docsResult is ErrorState){

      return LoadingError(callback: _getData, msg: (docsResult as ErrorState).msg,);

    }

    return Form(
      key: _formKey,
      autovalidateMode: validationMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(5.h),
          const FormLabel(label: 'Document Type'),
          SizedBox(
            width: _size.width,
            child: canEdit?DropdownButtonFormField(
              value: docType,
              decoration: theme.formDeco.copyWith(
                hintText: 'Select Document type'
              ),
              isExpanded: true,
              items: docTypes.map((e) => DropdownMenuItem(
                value: e['id'],
                  child: SizedBox(
                    child: AutoSizeText(
                      e['document_name'],
                      style: theme.mediumTxt.copyWith(
                        fontSize: 16.sp
                      ),
                    ),
                  )
              )).toList(),
              onChanged: (v){
                setState(() {
                  docType = v as int?;
                });
              },
              validator: (v){

                if(v==null){
                  return 'Select Document type';
                }

                return null;
              },
            ):Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(.3),
                borderRadius: BorderRadius.circular(12.r)
              ),
              padding: EdgeInsets.all(12.r),
              child: Text(
                docTypes.firstWhere((e) => e['id'] == docType)['document_name'],
                style: theme.mediumTxt.copyWith(
                  fontSize: 16.sp
                ),
              ),
            ),
          ),
          Gap(30.h),

          ///FRONT SIDE
          InkWell(
            onTap: () async {

              if(!canEdit) return;

              var res = await pushWait(context, const SnapID(title: 'Scan Front of Card'));

              if(res is XFile){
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
                color: theme.primaryColor.withOpacity(.3)
              ),
              child: _front==null && widget.kycStatus.data['document_front']==null?Center(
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
                        'Front Side',
                        style: theme.semiBoldTxt.copyWith(
                          color: theme.primaryColor
                        ),
                      ),
                      Gap(10.h),
                      Text(
                        'Tap to scan the front side of the ID',
                        style: theme.mediumTxt.copyWith(
                          color: theme.primaryColor
                        ),
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
              ):ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: widget.kycStatus.data['document_front']==null?Image.file(
                  _front!,
                  fit: BoxFit.cover,
                ):CachedNetworkImage(
                  imageUrl: widget.kycStatus.data['document_front'],
                  fit: BoxFit.cover,
                  errorWidget: (_,__,___) => Container(color: Colors.grey.shade400),
                  placeholder: (_, __) =>FadeShimmer(
                    width: _size.width,
                    height: 200.h,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                ),
              ),
            ),
          ),
          Gap(20.h),

          ///BACK SIDE
          InkWell(
            onTap: () async {

              if(!canEdit) return;

              var res = await pushWait(context, const SnapID(title: 'Scan Back of Card'));

              if(res is XFile){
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
                color: theme.primaryColor.withOpacity(.3)
              ),
              child: _back==null && widget.kycStatus.data['document_back']==null?Center(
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
                        'Back Side',
                        style: theme.semiBoldTxt.copyWith(
                            color: theme.primaryColor
                        ),
                      ),
                      Gap(10.h),
                      Text(
                        'Tap to scan the back side of the ID',
                        style: theme.mediumTxt.copyWith(
                            color: theme.primaryColor
                        ),
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
              ):ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: widget.kycStatus.data['document_back']==null?Image.file(
                  _back!,
                  fit: BoxFit.cover,
                ):CachedNetworkImage(
                  imageUrl: widget.kycStatus.data['document_back'],
                  fit: BoxFit.cover,
                  errorWidget: (_,__,___) => Container(color: Colors.grey.shade400),
                  placeholder: (_, __) =>FadeShimmer(
                    width: _size.width,
                    height: 200.h,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                ),
              ),
            ),
          ),
          Gap(30.h),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () async {
                if(widget.kycStatus.identity){
                  widget.next();
                  return;
                }

                if(_front == null){
                  await showAlert(msg: 'Scan front side of document');
                  return;
                }
                if(_back == null){
                  await showAlert(msg: 'Scan back side of document');
                  return;
                }

                SimpleFontelicoProgressDialog pr = showPr(context);

                NetworkResult result = await FileService().fileUploadMultipart(
                  files: [{
                    'key': 'document_front',
                    'file': _front
                  },{
                    'key': 'document_back',
                    'file': _back
                  },],
                  field: {
                    'document_type_id': docType.toString(),
                  },
                  urlPath: 'kyc/document-verification',
                );
                pr.hide();

                if(result is SuccessState){

                  await showAlert(msg: 'Submitted Successfully',
                  txt: 'Continue to the next step',
                  type: ArtSweetAlertType.success);

                  widget.next();

                }else{

                  showAlert(msg: (result as ErrorState).msg);

                }
              },
              style: theme.priBtnStyle,
              child: SizedBox(
                height: theme.kBtnHeight,
                width: _size.width * .8,
                child: Center(
                  child: Text(
                    'Submit',
                    style: theme.semiBoldTxt.copyWith(
                        color: Colors.white
                    ),
                  ),
                ),
              ),
            ),
          ),
          Gap(10.h),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: (){
                widget.back();
              },
              child: Text(
                'Back',
                style: theme.mediumTxt.copyWith(
                    decoration: TextDecoration.underline
                ),
              ),
            ),
          )

        ],
      ),
    );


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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: theme.boldTxt.copyWith(
            color: theme.primaryColor
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: FutureBuilder<List<CameraDescription>?>(
        future: availableCameras(),
        builder: (context, snapshot){


        if (snapshot.hasData) {
          if (snapshot.data == null) {
            return const Align(
              alignment: Alignment.center,
              child: Text(
                'No camera found',
                style: TextStyle(color: Colors.black),
            ));
          }

          return CameraOverlay(
              snapshot.data!.first,
              CardOverlay.byFormat(OverlayFormat.cardID2),
                  (XFile file) {
                Navigator.of(context).pop(file);
                  },
              info:
              'Position your ID card within the rectangle and ensure the image is clear and readable.',
              label: 'Scanning ID Card');

        }else{

          return const Center(
            child: CircularProgressIndicator(),
          );

        }

        },

      )
    );

  }
}


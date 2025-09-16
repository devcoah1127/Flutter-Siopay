import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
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
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';

class KycAddressTab extends StatefulWidget {
  const KycAddressTab({super.key, required this.next, required this.back, required this.kycStatus});
  final KycStatus kycStatus;
  final Function next;
  final Function back;

  @override
  State<KycAddressTab> createState() => _KycAddressTabState();
}

class _KycAddressTabState extends State<KycAddressTab> {
  NetworkResult addressResult = NetworkResult.loading('');
  List addressTypes = [];
  int? addressType;

  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  List<File> _files = [];
  bool canEdit = false;


  @override
  void initState() {
    super.initState();

    _getData();
  }

  _getData() async {

    setState(() {
      addressResult = NetworkResult.loading('');
    });

    addressResult = await auth.getAddressType();

    if(addressResult is SuccessState){
      addressTypes = (addressResult as SuccessState).value as List;
    }

    if(widget.kycStatus.address){
      canEdit = false;

      addressType = widget.kycStatus.data['proof_of_address_type_id'];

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

    if(addressResult is LoadingState){

      return const Center(
        child: CircularProgressIndicator(),
      );

    }

    if(addressResult is ErrorState){

      return LoadingError(callback: _getData, msg: (addressResult as ErrorState).msg,);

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
              value: addressType,
              decoration: theme.formDeco.copyWith(
                  hintText: 'Select Document type'
              ),
              isExpanded: true,
              items: addressTypes.map((e) => DropdownMenuItem(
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
                  addressType = v as int?;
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
                addressTypes.firstWhere((e) => e['id']==addressType)['document_name'],
                style: theme.mediumTxt.copyWith(
                  fontSize: 16.sp
                ),
              ),
            ),
          ),
          Gap(20.h),

          ///DOC
          InkWell(
            onTap: () async {

              if(!canEdit) return;

              List<String> pictures;
              try {
                pictures = await CunningDocumentScanner.getPictures(noOfPages: 1) ?? [];

                if (!mounted) return;

                for(var s in pictures){
                  _files.add(File(s));
                }
                setState(() {

                });

              } catch (exception) {
                // Handle exception here
              }

            },
            child: Container(
              width: _size.width,
              height: _size.height*.6,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: theme.primaryColor,
                  ),
                  color: theme.primaryColor.withOpacity(.3)
              ),
              child: canEdit && _files.isEmpty?Center(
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
                        'Tap to scan the document',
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
                child: !canEdit?CachedNetworkImage(
                  imageUrl: widget.kycStatus.data['proof_of_address'],
                  fit: BoxFit.cover,
                  errorWidget: (_,__,___) => Container(color: Colors.grey.shade400),
                  placeholder: (_, __) =>FadeShimmer(
                    width: _size.width,
                    height: _size.height*.6,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                ):Image.file(
                  _files[0],
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Gap(30.h),

          if(canEdit)Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () async {

                if(!_formKey.currentState!.validate()){
                  setState(() {
                    validationMode = AutovalidateMode.onUserInteraction;
                  });
                  return;
                }
                if(_files.isEmpty){
                  await showAlert(msg: 'Scan document');
                  return;
                }

                SimpleFontelicoProgressDialog pr = showPr(context);

                NetworkResult result = await FileService().fileUploadMultipart(
                  files: [{
                    'key': 'proof_of_address',
                    'file': _files[0]
                  }],
                  field: {
                    'proof_of_address_type_id': addressType.toString(),
                  },
                  urlPath: 'kyc/proof-of-address',
                );
                pr.hide();

                if(result is SuccessState){

                  await showAlert(
                      msg: 'Your verification details have been submitted and it is now in review',
                    txt: 'It may take 2-3 days to verify.',
                    type: ArtSweetAlertType.success
                  );

                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const Nav()), (route) => false
                );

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

class ScanDoc extends StatefulWidget {
  const ScanDoc({super.key});

  @override
  State<ScanDoc> createState() => _ScanDocState();
}

class _ScanDocState extends State<ScanDoc> {

  List<String> _pictures = [];

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  Future<void> initPlatformState() async {}

  @override
  Widget build(BuildContext context) {

    return  Scaffold(
      appBar: AppBar(
        title: const Text('Plugin example app'),
      ),
      body: SingleChildScrollView(
          child: Column(
            children: [
              ElevatedButton(
                  onPressed: onPressed, child: const Text("Add Pictures")),
              for (var picture in _pictures) Image.file(File(picture))
            ],
          )),
    );

  }

  void onPressed() async {
    List<String> pictures;
    try {
      pictures = await CunningDocumentScanner.getPictures(noOfPages: 1) ?? [];

      if (!mounted) return;
      setState(() {
        _pictures = pictures;
      });

    } catch (exception) {
      // Handle exception here
    }
  }

}


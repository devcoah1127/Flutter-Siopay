import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/user.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/profile_pic.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? file;
  late UserDetails user;

  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;
  bool madeChanges = false;

  final nameController = TextEditingController();
  final lastnameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();
  final oldPasswordController = TextEditingController();

  bool obscured = true;
  bool changePassword = false;

  @override
  void initState() {
    super.initState();
    setForm();
  }

  setForm() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: theme.semiBoldTxt,
        ),
        centerTitle: true,
      ),
      body: SizedBox.expand(
        child: SingleChildScrollView(
          physics: theme.bouncingPhysics,
          padding: theme.screenPadding,
          child: Form(
            key: _formKey,
            autovalidateMode: validationMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Gap(30.h),
                Align(alignment: Alignment.center, child: _profilePic()),
                Gap(50.h),

                ///NAME FIELD
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FormLabel(label: 'First Name*'),
                          TextFormField(
                            controller: nameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            enableSuggestions: true,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                                prefixIcon: Icon(
                                  Icons.person,
                                  color: theme.primaryColor,
                                ),
                                hintText: 'First name'),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Enter name';
                              }

                              return null;
                            },
                          ),
                          Gap(20.h),
                        ],
                      ),
                    ),
                    Gap(15.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FormLabel(label: 'Last Name*'),
                          TextFormField(
                            controller: nameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            enableSuggestions: true,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                                prefixIcon: Icon(
                                  Icons.person,
                                  color: theme.primaryColor,
                                ),
                                hintText: 'Last name'),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Enter last name';
                              }

                              return null;
                            },
                          ),
                          Gap(20.h),
                        ],
                      ),
                    ),
                  ],
                ),

                ///EMAIL FIELD
                const FormLabel(label: 'Email'),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: false,
                  enableSuggestions: true,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  decoration: theme.formDeco.copyWith(
                      hintText: 'Email',
                      prefixIcon: Icon(
                        Icons.email,
                        color: theme.primaryColor,
                      )),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Enter email';
                    }

                    if (!Utils.isEmail(val)) {
                      return 'Invalid Email';
                    }

                    return null;
                  },
                ),
                Gap(20.h),

                ///PHONE FIELD
                const FormLabel(label: 'Phone No.'),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  enableSuggestions: true,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  decoration: theme.formDeco.copyWith(
                    hintText: '**********',
                    prefixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Gap(10.w),
                        Icon(
                          Icons.phone,
                          color: theme.primaryColor,
                        ),
                        Gap(10.w),
                        Text('+234 ', style: theme.mediumTxt),
                      ],
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Enter phone';
                    }

                    try {
                      int.parse(val.trim());
                    } catch (_) {
                      return 'Invalid Phone Number';
                    }

                    if (val.trim().length > 11 || val.trim().length < 10) {
                      return 'Invalid Phone Number';
                    }

                    if (val.trim().length == 11 && val[0] != '0') {
                      return 'Invalid Phone Number';
                    }

                    return null;
                  },
                ),
                Gap(20.h),

                ///PHONE FIELD
                const FormLabel(label: 'Address*'),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  enableSuggestions: true,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  decoration: theme.formDeco.copyWith(
                    prefixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Gap(10.w),
                        Icon(
                          Icons.location_pin,
                          color: theme.primaryColor,
                        ),
                        Gap(10.w),
                      ],
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Enter phone';
                    }

                    try {
                      int.parse(val.trim());
                    } catch (_) {
                      return 'Invalid Phone Number';
                    }

                    if (val.trim().length > 11 || val.trim().length < 10) {
                      return 'Invalid Phone Number';
                    }

                    if (val.trim().length == 11 && val[0] != '0') {
                      return 'Invalid Phone Number';
                    }

                    return null;
                  },
                ),

                ///PHONE FIELD
                const FormLabel(label: 'Nationality*'),
                TextFormField(
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  enableSuggestions: true,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  decoration: theme.formDeco.copyWith(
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
                  validator: (val) {
                    return null;
                  },
                ),
                Gap(20.h),

                const FormLabel(label: 'Place of Birth*'),
                TextFormField(
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  enableSuggestions: true,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  decoration: theme.formDeco.copyWith(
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
                  validator: (val) {
                    return null;
                  },
                ),
                Gap(20.h),

                const FormLabel(label: 'Occupation*'),
                TextFormField(
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  enableSuggestions: true,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  decoration: theme.formDeco.copyWith(
                    prefixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Gap(10.w),
                      ],
                    ),
                  ),
                  validator: (val) {
                    return null;
                  },
                ),
                Gap(20.h),

                Gap(40.h),

                TextButton(
                  onPressed: () {
                    setState(() {
                      changePassword = !changePassword;
                    });
                  },
                  style: theme.priBtnStyle.copyWith(
                      backgroundColor:
                          MaterialStatePropertyAll(Colors.grey.shade400)),
                  child: SizedBox(
                    width: double.infinity,
                    height: theme.kBtnHeight,
                    child: Center(
                      child: Text(
                        changePassword ? 'Cancel' : 'Change Password',
                        style: theme.mediumTxt.copyWith(color: Colors.black),
                      ),
                    ),
                  ),
                ),

                ///PASSWORD FIELD
                Visibility(
                  visible: changePassword,
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Colors.black)),
                    margin: EdgeInsets.symmetric(
                      vertical: 20.h,
                    ),
                    padding: EdgeInsets.all(16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FormLabel(label: 'Old Password'),
                        TextFormField(
                          controller: oldPasswordController,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          enableSuggestions: true,
                          style: theme.mediumTxt,
                          obscureText: obscured,
                          obscuringCharacter: '*',
                          decoration: theme.formDeco.copyWith(
                              prefixIcon: Icon(
                                Icons.lock,
                                color: theme.primaryColor,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscured = !obscured;
                                  });
                                },
                                icon: Icon(
                                  obscured
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: theme.primaryColor,
                                ),
                              )),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter old password';
                            }

                            return null;
                          },
                        ),
                        Gap(20.h),

                        const FormLabel(label: 'New Password'),
                        TextFormField(
                          controller: passwordController,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          enableSuggestions: true,
                          style: theme.mediumTxt,
                          obscureText: obscured,
                          obscuringCharacter: '*',
                          decoration: theme.formDeco.copyWith(
                              prefixIcon: Icon(
                                Icons.lock,
                                color: theme.primaryColor,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscured = !obscured;
                                  });
                                },
                                icon: Icon(
                                  obscured
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: theme.primaryColor,
                                ),
                              )),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter password';
                            }
                            if (val.trim().length < 6) {
                              return 'It must be at least 6 characters';
                            }

                            return null;
                          },
                        ),
                        Gap(20.h),

                        ///PASSWORD CONFIRM FIELD
                        const FormLabel(label: 'Confirm New Password'),
                        TextFormField(
                          controller: passwordConfirmController,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          enableSuggestions: true,
                          style: theme.mediumTxt,
                          obscureText: obscured,
                          obscuringCharacter: '*',
                          decoration: theme.formDeco.copyWith(
                              prefixIcon: Icon(
                                Icons.lock,
                                color: theme.primaryColor,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscured = !obscured;
                                  });
                                },
                                icon: Icon(
                                  obscured
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: theme.primaryColor,
                                ),
                              )),
                          validator: (val) {
                            if (val == null ||
                                val.trim() != passwordController.text.trim()) {
                              return 'Passwords do not match';
                            }

                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Gap(20.h),
                TextButton(
                  onPressed: () {
                    _save(context);
                  },
                  style: theme.priBtnStyle,
                  child: SizedBox(
                    width: double.infinity,
                    height: theme.kBtnHeight,
                    child: Center(
                      child: Text(
                        'Save Changes',
                        style: theme.semiBoldTxt.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                Gap(30.h),
                TextButton(
                  onPressed: () {},
                  style: theme.priBtnStyle.copyWith(
                      backgroundColor: MaterialStatePropertyAll(Colors.red)),
                  child: SizedBox(
                    width: double.infinity,
                    height: theme.kBtnHeight,
                    child: Center(
                      child: Text(
                        'Delete Account',
                        style: theme.semiBoldTxt.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _deleteAccount(BuildContext context) async {
    var proceed = await ArtSweetAlert.show(
      context: context,
      artDialogArgs: ArtDialogArgs(
          type: ArtSweetAlertType.question,
          title: "Are you sure you want to delete your account?",
          confirmButtonColor: Colors.green,
          cancelButtonColor: Colors.red,
          showCancelBtn: true,
          onConfirm: () {
            Navigator.of(context).pop(true);
          }),
    );

    if (proceed != true) return;

    await Future.delayed(const Duration(seconds: 2));
  }

  _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    SimpleFontelicoProgressDialog dialog =
        showPr(context, msg: 'Updating Profile. Please wait...');

    var req = {
      "fullname": nameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": phoneController.text.trim(),
      "old_password": changePassword ? oldPasswordController.text.trim() : null,
      "password": changePassword ? passwordController.text.trim() : null
    };

    await Future.delayed(const Duration(seconds: 1));
    await showAlert(type: ArtSweetAlertType.success, msg: 'Profile Updated');
    dialog.hide();
  }

  _updatePic(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    SimpleFontelicoProgressDialog dialog =
        showPr(context, msg: 'Updating Picture. Please wait...');

    await Future.delayed(const Duration(seconds: 2));
    dialog.hide();

    await showAlert(type: ArtSweetAlertType.success, msg: 'Profile Updated');
  }

  Widget _profilePic() {
    return SizedBox(
      width: 140.r,
      height: 140.r,
      child: Stack(
        children: [
          InkWell(
            onTap: () {
              //Utils.viewPic(context, file==null?user.pic:file!.path, isFile: file!=null);
            },
            child: ProfilePic(
              size: 140.r,
            ),
          ),
          Positioned(
            bottom: 5.h,
            right: -5,
            child: IconButton(
              onPressed: _pickImage,
              icon: Icon(
                Icons.camera_alt,
                color: Colors.black,
                size: 30.r,
              ),
            ),
          )
        ],
      ),
    );
  }

  _pickImage() async {
    XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        file = File(picked.path);
      });

      _updatePic(NavState.baseContext);
    }
  }
}

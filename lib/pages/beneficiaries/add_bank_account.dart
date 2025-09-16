import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/bank.dart';
import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/m_app_bar.dart';

class AddBankAccountPage extends StatefulWidget {
  const AddBankAccountPage({super.key, required this.beneficiary});
  final Beneficiary beneficiary;

  @override
  State<AddBankAccountPage> createState() => _AddBankAccountPageState();
}

class _AddBankAccountPageState extends State<AddBankAccountPage> {
  late Size _size;

  NetworkResult banksResult = NetworkResult.loading('');
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;
  var nameController = TextEditingController();
  var bankController = TextEditingController();
  var accountController = TextEditingController();

  List<Bank> _banks = [];
  Bank? selectedBank;

  @override
  void initState() {
    super.initState();

    nameController.text =
        '${widget.beneficiary.firstName} ${widget.beneficiary.lastName}';

    _getBanks();
  }

  _getBanks() async {
    setState(() {
      banksResult = NetworkResult.loading('');
    });

    banksResult =
        await transferService.getBanks(widget.beneficiary.countryId.toString());

    if (banksResult is SuccessState) {
      _banks = (banksResult as SuccessState).value;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(_size.width, 60.h),
        child: MAppBar(
          leading: InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: const Icon(
              Icons.arrow_back,
              color: Colors.black,
            ),
          ),
          title: 'Add Bank Account',
        ),
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (banksResult is LoadingState) {
      return SizedBox(
        width: _size.width,
        height: 200.h,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (banksResult is ErrorState) {
      return SizedBox(
        width: _size.width,
        child: Center(
          child: LoadingError(
            callback: _getBanks,
            msg: (banksResult as ErrorState).msg,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: theme.screenPadding,
      child: Form(
        key: _formKey,
        autovalidateMode: validationMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ///ACCOUNT NAME
            const FormLabel(label: 'Account Holder'),
            TextFormField(
              controller: nameController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              enableSuggestions: true,
              enabled: false,
              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              decoration: theme.formDeco.copyWith(
                  hintText: 'Enter first name',
                  suffixIcon: IconButton(
                    onPressed: () {},
                    icon: Flag.fromString(
                      widget.beneficiary.countryId.toString(),
                      width: 25.r,
                      height: 20.h,
                    ),
                  )),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter name';
                }

                return null;
              },
            ),
            Gap(20.h),

            ///BANK
            const FormLabel(label: 'Bank*'),
            CustomDropdown.search(
              hintText: 'Receiving Bank',
              hintStyle: theme.regularTxt.copyWith(color: Colors.grey.shade700),
              items: _banks.map((e) => e.name).toList(),
              listItemBuilder: (_, str) {
                return Text(
                  str,
                  style: theme.mediumTxt,
                );
              },
              controller: bankController,
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
              errorBorderSide: const BorderSide(color: Colors.red),
              fillColor: Colors.grey.withOpacity(.3),
              onChanged: (val) {
                selectedBank = _banks.firstWhere((e) => val == e.name);
              },
              selectedStyle: theme.mediumTxt,
            ),
            Gap(20.h),

            ///ACCOUNT NUMBER
            const FormLabel(label: 'Account Number'),
            TextFormField(
              controller: accountController,
              keyboardType: TextInputType.numberWithOptions(signed: true),
              textInputAction: TextInputAction.done,
              enableSuggestions: true,
              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              decoration: theme.formDeco.copyWith(
                hintText: 'Enter account number',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter account number';
                }

                return null;
              },
            ),
            Gap(40.h),

            ///BTN
            TextButton(
              onPressed: () {
                _submit(context);
              },
              style: theme.priBtnStyle,
              child: SizedBox(
                width: double.infinity,
                height: theme.kBtnHeight,
                child: Center(
                  child: Text(
                    'Proceed',
                    style: theme.semiBoldTxt.copyWith(color: Colors.white),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  _submit(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });

      return;
    }

    SimpleFontelicoProgressDialog pr =
        showPr(context, msg: 'Verifying account. Please wait');

    var req = {
      'beneficiary_id': widget.beneficiary.id,
      'beneficiary_account_name': nameController.text.trim(),
      'beneficiary_bank_name': selectedBank!.name,
      'beneficiary_bank_code': selectedBank!.code,
      'beneficiary_account_number': accountController.text.trim(),
    };

    NetworkResult result = await beneficiaryService.addBeneficiaryBank(req);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(type: ArtSweetAlertType.success, msg: 'Bank Added');

      req.addAll({'id': Utils.genIntId(5)});

      Navigator.of(context).pop(BankAccount.fromJson(req));
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
  }
}

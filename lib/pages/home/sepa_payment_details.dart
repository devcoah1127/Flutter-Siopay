import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/bank_info_detail.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class SepaPaymentDetailsPage extends StatefulWidget {
  String? accountNo;
  String? balance;
  final KycStatus? kycStatus;

  SepaPaymentDetailsPage(
      {Key? key, this.balance, this.accountNo, this.kycStatus})
      : super(key: key);

  @override
  State<SepaPaymentDetailsPage> createState() => _SepaPaymentDetailsPageState();
}

class _SepaPaymentDetailsPageState extends State<SepaPaymentDetailsPage> {
  BankModelDetail? bankDetail;
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;
  PlatformFile? selectedFile;

  @override
  void initState() {
    super.initState();
    getBankDetail();
  }

  getBankDetail() async {
    try {
      var result = await transferService.getMoneyRequest();
      if (result is SuccessState) {
        bankDetail = result.value;
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("Error fetching bank details: $e");
    }
  }

  void copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(AppLocalizations.of(context)?.copiedToClipboard ??
              'Copied to clipboard')),
    );
  }

  void copyAll(BuildContext context) {
    final all = '''
Receiver: "SIOPAY MUTISERVIZI SRL"
Bank account number (IBAN): ${bankDetail?.iban}
Payment amount: ${_amountController.text}
Bank name: ${bankDetail?.bankName}
Bank identification code (BIC/SWIFT): ${bankDetail?.bic}
Account number: ${widget.accountNo}
''';
    Clipboard.setData(ClipboardData(text: all));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(AppLocalizations.of(context)?.allDetailsCopied ??
              'All details copied')),
    );
  }

  Widget buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(color: Colors.grey[700], fontSize: 14)),
                SizedBox(height: 2),
                Text(value,
                    style:
                        TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.copy,
                color: Theme.of(context).primaryColor, size: 20),
            onPressed: () => copyToClipboard(context, value),
          ),
        ],
      ),
    );
  }

  void _submit() async {
    // ✅ Hide keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _submitting = true;
    });

    if (_amountController.text.trim().isEmpty) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)?.pleaseEnterAmount ??
                'Please enter an amount')),
      );
      return;
    }

    if (selectedFile == null) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)?.pleaseAttachPaymentProof ??
                    'Please attach payment proof')),
      );
      return;
    }

    try {
      final bytes = selectedFile!.bytes;
      if (bytes == null) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)?.couldNotReadFile ??
                  'Could not read the file')),
        );
        return;
      }

      final base64File = base64Encode(bytes);

      final result = await transferService.sendMoneyRequest(
        base64File: base64File,
        amount: _amountController.text.trim(),
        bankDetailId: bankDetail?.id.toString() ?? "",
      );

      if (result is SuccessState) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)?.moneyRequestSubmitted ??
                      'Money request submitted successfully')),
        );
      } else if (result is ErrorState) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.msg.toString())),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)?.failedToSubmitRequest ??
                      'Failed to submit request')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
                AppLocalizations.of(context)?.paymentDetails ??
                    'Payment details',
                style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white,
            foregroundColor: Colors.teal,
            elevation: 0,
            iconTheme: IconThemeData(color: Theme.of(context).primaryColor),
          ),
          body: widget.kycStatus?.completed == true
              ? GestureDetector(
                  onTap: () {
                    FocusManager.instance.primaryFocus
                        ?.unfocus(); // ✅ hide keyboard on screen tap
                  },
                  child: Form(
                    key: _formKey,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 18.0),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildDetailRow(
                                context,
                                AppLocalizations.of(context)?.receiver ??
                                    "Receiver",
                                "SIOPAY MUTISERVIZI SRL"),
                            buildDetailRow(
                                context,
                                AppLocalizations.of(context)
                                        ?.bankAccountNumber ??
                                    "Bank account number (IBAN)",
                                bankDetail?.iban ?? ""),
                            buildDetailRow(
                                context,
                                AppLocalizations.of(context)?.bankName ??
                                    "Bank name",
                                bankDetail?.bankName ?? ""),
                            buildDetailRow(
                                context,
                                AppLocalizations.of(context)
                                        ?.bankIdentificationCode ??
                                    "Bank identification code (BIC/SWIFT)",
                                bankDetail?.bic ?? ""),
                            buildDetailRow(
                                context,
                                AppLocalizations.of(context)?.accountNumber ??
                                    "Account number",
                                widget.accountNo ?? ""),
                            SizedBox(height: 20),
                            TextFormField(
                              controller: _amountController,
                              keyboardType:
                                  TextInputType.numberWithOptions(signed: true),
                              textInputAction: TextInputAction.done,
                              decoration: theme.formDeco.copyWith(
                                labelText:
                                    AppLocalizations.of(context)?.amount ??
                                        'Amount (EUR)',
                                prefixIcon: const Icon(Icons.euro),
                                filled: true,
                                fillColor: Colors.grey.withOpacity(0.1),
                              ),
                              onFieldSubmitted: (_) => FocusManager
                                  .instance.primaryFocus
                                  ?.unfocus(), // ✅ hide keyboard on submit
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () async {
                                FocusManager.instance.primaryFocus?.unfocus();

                                FilePickerResult? result =
                                    await FilePicker.platform.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: [
                                    'pdf',
                                    'doc',
                                    'docx',
                                    'jpg',
                                    'jpeg',
                                    'png'
                                  ],
                                  withData: true,
                                );
                                if (result != null) {
                                  setState(() {
                                    selectedFile = result.files.first;
                                  });
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[200],
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.attach_file,
                                      color: theme.primaryColor),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      selectedFile?.name ??
                                          (AppLocalizations.of(context)
                                                  ?.attachPaymentProof ??
                                              'Attach Payment Proof'),
                                      style: theme.regularTxt.copyWith(
                                        color: theme.primaryColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 32),
                            Center(
                                child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                minimumSize: Size(double.infinity, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _submitting
                                  ? SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2.0,
                                          color: Colors.white))
                                  : Text(
                                      AppLocalizations.of(context)?.submit ??
                                          'Submit',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                            )),
                            SizedBox(height: 16),
                            Center(
                              child: TextButton(
                                onPressed: () => copyAll(context),
                                child: Text(
                                  AppLocalizations.of(context)?.copyAll ??
                                      "Copy all",
                                  style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : LoadingError(
                  callback: () => Navigator.pop(context, false),
                  msg: AppLocalizations.of(context)?.pleaseCompleteKYC ??
                      "Please complete your KYC to proceed with payments.",
                ),
        );
      },
    );
  }
}

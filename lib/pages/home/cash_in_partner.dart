import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:siopay/common.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:siopay/network/network_result.dart';

class CashInPartnerScreen extends StatefulWidget {
  @override
  State<CashInPartnerScreen> createState() => _CashInPartnerScreenState();
}

class _CashInPartnerScreenState extends State<CashInPartnerScreen> {
  final TextEditingController amountController = TextEditingController();
  bool _isGenerating = false;

  Future<void> _generateQRCode(String amount) async {
    final l10n = AppLocalizations.of(context)!;
    if (amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseEnterAmount)),
      );
      return;
    }

    // Validate amount format
    final amountValue = double.tryParse(amount);
    if (amountValue == null || amountValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidAmount)),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final result = await transferService.generateQRCode(
        amount: amount,
        userId: 'EUR',
      );

      if (result is SuccessState) {
        final data = result.value;
        // QR code data is now handled directly in the dialog

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.qrCodeGenerated)),
        );

        // Show QR code dialog with API data
        _showQRCodeDialog(context, data);
      } else {
        // Handle error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToGenerateQR)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.failedToGenerateQR}: $e')),
      );
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  void _showQRCodeDialog(BuildContext context, Map<String, dynamic> apiData) {
    final l10n = AppLocalizations.of(context)!;
    final qrCode = apiData['qr_image'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.yourQRCode),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // QR Code Image from API (base64)
            if (qrCode != null) ...[
              SizedBox(
                width: 200,
                height: 200,
                child: Image.memory(
                  base64Decode(qrCode),
                  fit: BoxFit.contain,
                ),
              ),
            ] else ...[
              // Fallback to QR code generation
              SizedBox(
                width: 200,
                height: 200,
                child: QrImageView(
                  data: qrCode,
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),
            ],
            SizedBox(height: 16),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          )
        ],
      ),
    );
  }

  String _formatExpiryDate(String expiryDateString) {
    try {
      final date = DateTime.parse(expiryDateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return expiryDateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cashInPartner)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.amount, style: theme.mediumTxt),
            SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.numberWithOptions(signed: true),
              decoration: theme.formDeco.copyWith(
                labelText: l10n.amount,
                prefixIcon: Icon(Icons.euro, color: theme.primaryColor),
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: theme.priBtnStyle,
                onPressed: _isGenerating
                    ? null
                    : () {
                        final amount = amountController.text.trim();
                        _generateQRCode(amount);
                      },
                child: _isGenerating
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(l10n.generateQRCode,
                        style: theme.semiBoldTxt.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

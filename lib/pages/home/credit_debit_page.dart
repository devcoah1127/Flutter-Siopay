import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

import 'package:siopay/common.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:siopay/network/network_client.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/utils/utils.dart';

class CardTopUpScreen extends StatefulWidget {
  @override
  _CardTopUpScreenState createState() => _CardTopUpScreenState();
}

class _CardTopUpScreenState extends State<CardTopUpScreen> {
  final _amountController = TextEditingController();
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryMonthController = TextEditingController();
  final _expiryYearController = TextEditingController();
  final _cvvController = TextEditingController();
  bool _saveForFuture = false;
  bool _isLoading = false;

  final NetworkClient _networkClient = NetworkClient();

  @override
  void dispose() {
    _amountController.dispose();
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryMonthController.dispose();
    _expiryYearController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _processPayment() async {
    if (_amountController.text.isEmpty ||
        _cardNameController.text.isEmpty ||
        _cardNumberController.text.isEmpty ||
        _expiryMonthController.text.isEmpty ||
        _expiryYearController.text.isEmpty ||
        _cvvController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final requestBody = {
        "amount": int.parse(_amountController.text),
        "card_name": _cardNameController.text,
        "card_number": _cardNumberController.text,
        "expiry_month": int.parse(_expiryMonthController.text),
        "expiry_year": int.parse(_expiryYearController.text),
        "cvv": _cvvController.text,
        "save_for_future": _saveForFuture
      };

      final result = await Utils.tryNCatch(() async {
        return await _networkClient.request(
          requestType: RequestType.POST,
          path: 'sum-up/payments/transactions',
          body: requestBody,
        );
      });

      if (result is SuccessState) {
        // Parse the response to check if it's actually successful
        try {
          final responseData = json.decode(result.value);
          if (responseData['success'] == true) {
            print('Payment successful: ${result.value}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payment successful!'),
                backgroundColor: Colors.green,
              ),
            );
            // Clear form after successful payment
            _clearForm();
          } else {
            // Handle API success=false case
            final message = responseData['message'] ?? 'Payment failed';
            final isLimitExceeded = responseData['limit'] == false;

            print('Payment failed: $message');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isLimitExceeded
                    ? 'Transaction limit exceeded. Please try again later or contact support.'
                    : message),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 5),
              ),
            );
          }
        } catch (e) {
          // If parsing fails, treat as success (fallback)
          print('Payment successful: ${result.value}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment successful!'),
              backgroundColor: Colors.green,
            ),
          );
          _clearForm();
        }
      } else if (result is ErrorState) {
        print('Payment failed: ${result.msg}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${result.msg}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearForm() {
    _amountController.clear();
    _cardNameController.clear();
    _cardNumberController.clear();
    _expiryMonthController.clear();
    _expiryYearController.clear();
    _cvvController.clear();
    setState(() {
      _saveForFuture = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.creditDebitCardTopup ??
            'Credit/Debit Card Top-up'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Card Details', style: theme.mediumTxt),
            SizedBox(height: 20),

            // Amount Field
            Text('Amount (€)', style: theme.mediumTxt),
            SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: theme.formDeco.copyWith(
                labelText: 'Amount',
                prefixIcon: Icon(Icons.euro, color: theme.primaryColor),
                hintText: '0.00',
              ),
            ),
            SizedBox(height: 16),

            // Card Holder Name
            Text('Card Holder Name', style: theme.mediumTxt),
            SizedBox(height: 8),
            TextField(
              controller: _cardNameController,
              textCapitalization: TextCapitalization.words,
              decoration: theme.formDeco.copyWith(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person, color: theme.primaryColor),
                hintText: 'John Doe',
              ),
            ),
            SizedBox(height: 16),

            // Card Number
            Text('Card Number', style: theme.mediumTxt),
            SizedBox(height: 8),
            TextField(
              controller: _cardNumberController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(19),
              ],
              decoration: theme.formDeco.copyWith(
                labelText: 'Card Number',
                prefixIcon: Icon(Icons.credit_card, color: theme.primaryColor),
                hintText: '4111 1111 1111 1111',
              ),
            ),
            SizedBox(height: 16),

            // Expiry and CVV Row
            Row(
              children: [
                // Expiry Month
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Expiry Month', style: theme.mediumTxt),
                      SizedBox(height: 8),
                      TextField(
                        controller: _expiryMonthController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        decoration: theme.formDeco.copyWith(
                          labelText: 'MM',
                          hintText: '12',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                // Expiry Year
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Expiry Year', style: theme.mediumTxt),
                      SizedBox(height: 8),
                      TextField(
                        controller: _expiryYearController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: theme.formDeco.copyWith(
                          labelText: 'YYYY',
                          hintText: '2026',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                // CVV
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CVV', style: theme.mediumTxt),
                      SizedBox(height: 8),
                      TextField(
                        controller: _cvvController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: theme.formDeco.copyWith(
                          labelText: 'CVV',
                          hintText: '123',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Save for Future Checkbox
            Row(
              children: [
                Checkbox(
                  value: _saveForFuture,
                  onChanged: (value) {
                    setState(() {
                      _saveForFuture = value ?? false;
                    });
                  },
                  activeColor: theme.primaryColor,
                ),
                Text('Save card for future payments', style: theme.mediumTxt),
              ],
            ),
            SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: theme.priBtnStyle,
                onPressed: _isLoading ? null : _processPayment,
                child: _isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text('Process Payment',
                        style: theme.semiBoldTxt.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

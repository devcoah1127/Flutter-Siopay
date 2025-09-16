class NetworkRateRequest {
  final int countryId;
  final String paymentTransferType;
  final num amount;
  final int networkId;
  final String feeType;
  final String destinationAmount;
  final String exchangeRate;
  final String bank;

  NetworkRateRequest({
    required this.countryId,
    required this.paymentTransferType,
    required this.amount,
    required this.networkId,
    required this.feeType,
    required this.destinationAmount,
    required this.exchangeRate,
    required this.bank,
  });

  Map<String, dynamic> toJson() {
    return {
      'country_id': countryId,
      'payment_transfer_type': paymentTransferType,
      'amount': amount,
      'network_id': networkId,
      'fee_type': feeType,
      'destination_amount': destinationAmount,
      'exchange_rate': exchangeRate,
      'bank': bank,
    };
  }
}



import 'package:dart_countries/dart_countries.dart';

class TransferSettings {

  Country destinationCountry;
  List<PayoutChannel> payoutChannels;
  List<PayoutChannel> pickupChannels;

  TransferSettings({
    required this.destinationCountry,
    required this.payoutChannels,
    required this.pickupChannels
  });

}


class PayoutChannel {

  int id;
  String name;
  String sCountry;
  String rxCountry;
  double exRate;
  String calc;
  double commission;
  double minAmount;
  double maxAmount;

  PayoutChannel({
    required this.id,
    required this.name,
    required this.sCountry,
    required this.rxCountry,
    required this.exRate,
    required this.calc,
    required this.commission,
    required this.minAmount,
    required this.maxAmount
  });

  factory PayoutChannel.fromJsn(Map<String, dynamic> jsn) => PayoutChannel(
    id: jsn['id'],
    name: jsn['name'],
    sCountry: jsn['s_country'],
    rxCountry: jsn['rx_country'],
    exRate: double.parse(jsn['ex_rate'].toString()),
    calc: jsn['calc'],
    commission: double.parse(jsn['commision'].toString()),
    minAmount: double.parse(jsn['min_amt'].toString()),
    maxAmount: double.parse(jsn['max_amt'].toString())
  );

}
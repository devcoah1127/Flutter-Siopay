import 'dart:ui';

import 'package:flutter/material.dart';

enum TransactionStatus {
  pending,
  created,
  inReview,
  sent,
  success,
  successful,
  failed,
  hold,
  processing,
  paid,
  approved,
  rejected,
  released,
  cancelled;

  static TransactionStatus fromString(String val) {
    for (TransactionStatus m in TransactionStatus.values) {
      if (m.name.toLowerCase() == val.toLowerCase()) {
        return m;
      }
    }
    return TransactionStatus.pending;
  }

  String toMsg() {
    switch (index) {
      case 0:
        return 'Pending';
      case 1:
        return 'Created';
      case 2:
        return 'In Review';
      case 3:
        return 'Sent';
      case 4:
        return 'Successful';
      case 5:
        return 'Failed';
      case 6:
        return 'Cancelled';
      case 7:
        return 'Hold';
      case 8:
        return 'Processing';
      case 9:
        return 'Released';
      case 10:
        return 'Paid';
    }

    return '--';
  }
}

Color getStatusColor(TransactionStatus? status) {
  switch (status) {
    case TransactionStatus.pending:
      return const Color.fromARGB(255, 245, 205, 108);
    case TransactionStatus.created:
      return Color.fromARGB(255, 245, 205, 108);
    case TransactionStatus.inReview:
      return Colors.blueAccent;
    case TransactionStatus.failed:
      return Colors.red;
    case TransactionStatus.cancelled:
      return Colors.red;
    case TransactionStatus.sent:
      return Colors.blue.shade800;
    case TransactionStatus.success:
      return Colors.green.shade700;
    case TransactionStatus.hold:
      return Color.fromARGB(255, 245, 205, 108);
    case TransactionStatus.approved:
      return Colors.green.shade700;
    case TransactionStatus.processing:
      return Colors.blue.shade800;
    case TransactionStatus.paid:
      return Colors.blue.shade700;
    case TransactionStatus.rejected:
      return Colors.red;
    case TransactionStatus.released:
      return Color.fromARGB(255, 17, 223, 185);
    case TransactionStatus.successful:
      return Colors.green.shade700;
    case null:
      return Colors.green.shade700;
    default:
      return Colors.grey;
  }
}

enum TransferType {
  transfer,
  pickup,
  airtime,
  topup;

  static TransferType fromString(String val) {
    for (TransferType m in TransferType.values) {
      if (m.name == val) {
        return m;
      }
    }
    throw "Invalid transfer type";
  }
}

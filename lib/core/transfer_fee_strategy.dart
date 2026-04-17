abstract class TransferFeeStrategy {
  double calculateFee(double amount);
  String get feeType;
}

class CourantTransferFee implements TransferFeeStrategy {
  @override
  double calculateFee(double amount) {
    if (amount <= 5000) return 100;
    if (amount <= 50000) return 250;
    return 500;
  }

  @override
  String get feeType => 'Compte Courant';
}

class EpargneTransferFee implements TransferFeeStrategy {
  @override
  double calculateFee(double amount) {
    if (amount <= 5000) return 50;
    if (amount <= 50000) return 150;
    return 300;
  }

  @override
  String get feeType => 'Compte Épargne';
}

class VipTransferFee implements TransferFeeStrategy {
  @override
  double calculateFee(double amount) {
    return 0;
  }

  @override
  String get feeType => 'VIP';
}

class TransferFeeContext {
  TransferFeeStrategy? _strategy;

  void setStrategy(TransferFeeStrategy strategy) {
    _strategy = strategy;
  }

  double calculateFee(double amount) {
    return _strategy?.calculateFee(amount) ?? 0;
  }

  String get feeType => _strategy?.feeType ?? 'Standard';
}

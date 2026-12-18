enum RuleType {
  pctNet,       // % of net profit
  pctRemaining, // % of what is left
  fixed,        // Fixed amount
}

class ProfitRuleModel {
  final String id;
  String name;
  RuleType ruleType;
  double value;

  ProfitRuleModel({
    required this.id,
    required this.name,
    required this.ruleType,
    required this.value,
  });

  String get ruleDescription {
    switch (ruleType) {
      case RuleType.pctNet:
        return '${value.toInt()}% of net profit';
      case RuleType.pctRemaining:
        return '${value.toInt()}% of what is left';
      case RuleType.fixed:
        return 'Fixed amount';
    }
  }
}

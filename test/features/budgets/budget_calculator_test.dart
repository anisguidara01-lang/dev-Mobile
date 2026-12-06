import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/budgets/domain/budget_calculator.dart';

void main() {
  const calculator = BudgetCalculator();

  group('BudgetCalculator', () {
    test('warns at exactly 80 percent', () {
      final result = calculator.calculate(spentMilli: 80000, limitMilli: 100000);
      expect(result.ratio, 0.8);
      expect(result.warning80, isTrue);
      expect(result.exceeded, isFalse);
    });

    test('marks a budget reached at 100 percent as exceeded', () {
      final result = calculator.calculate(spentMilli: 100000, limitMilli: 100000);
      expect(result.warning80, isFalse);
      expect(result.exceeded, isTrue);
    });

    test('handles an unset limit without division by zero', () {
      final result = calculator.calculate(spentMilli: 0, limitMilli: 0);
      expect(result.ratio, 0);
      expect(result.exceeded, isFalse);
    });

    test('rejects negative amounts', () {
      expect(() => calculator.calculate(spentMilli: -1, limitMilli: 20), throwsArgumentError);
    });
  });
}

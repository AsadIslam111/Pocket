import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_app/models/transaction.dart';
import 'package:pocket_app/models/budget.dart';
import 'package:pocket_app/models/debt.dart';

void main() {
  group('Transaction Model Tests', () {
    test('Transaction can be instantiated and serialized to JSON', () {
      final now = DateTime.now();
      final tx = Transaction(
        id: 'tx-123',
        amount: 250.0,
        type: TransactionType.expense,
        title: 'Lunch',
        category: 'Food',
        account: 'Cash',
        date: now,
        notes: 'Delicious meal',
      );

      expect(tx.id, 'tx-123');
      expect(tx.amount, 250.0);
      expect(tx.type, TransactionType.expense);
      expect(tx.title, 'Lunch');
      expect(tx.category, 'Food');

      final json = tx.toJson();
      expect(json['id'], 'tx-123');
      expect(json['amount'], 250.0);
      expect(json['title'], 'Lunch');
      expect(json['category'], 'Food');

      final reconstructed = Transaction.fromJson(json);
      expect(reconstructed.id, tx.id);
      expect(reconstructed.amount, tx.amount);
      expect(reconstructed.type, tx.type);
      expect(reconstructed.title, tx.title);
      expect(reconstructed.category, tx.category);
    });

    test('Transaction copyWith updates specific fields correctly', () {
      final tx = Transaction(
        amount: 100.0,
        type: TransactionType.income,
        title: 'Salary Bonus',
        category: 'Salary',
        account: 'Bank',
        date: DateTime.now(),
      );

      final updated = tx.copyWith(amount: 150.0, title: 'Bigger Bonus');
      expect(updated.amount, 150.0);
      expect(updated.title, 'Bigger Bonus');
      expect(updated.category, 'Salary');
      expect(updated.id, tx.id);
    });
  });

  group('Budget Model Tests', () {
    test('Budget calculates remaining, progress, and overBudget correctly', () {
      final budget = Budget(
        id: 'b-1',
        category: 'Food',
        limit: 1000.0,
        spent: 600.0,
        icon: 'restaurant',
      );

      expect(budget.remaining, 400.0);
      expect(budget.progressPercentage, 60.0);
      expect(budget.isOverBudget, isFalse);

      final overBudget = budget.copyWith(spent: 1200.0);
      expect(overBudget.remaining, -200.0);
      expect(overBudget.progressPercentage, 100.0); // clamped at 100
      expect(overBudget.isOverBudget, isTrue);
    });

    test('Budget serialization round trip', () {
      final budget = Budget(
        id: 'b-2',
        category: 'Shopping',
        limit: 500.0,
        spent: 100.0,
        icon: 'shopping_bag',
      );

      final json = budget.toJson();
      final fromJson = Budget.fromJson(json);

      expect(fromJson.id, 'b-2');
      expect(fromJson.category, 'Shopping');
      expect(fromJson.limit, 500.0);
      expect(fromJson.spent, 100.0);
    });
  });

  group('Debt Model Tests', () {
    test('Debt calculates remaining amount and tracks payments', () {
      final debt = Debt(
        id: 'd-1',
        creatorId: 'user-a',
        peerName: 'Rahim',
        amount: 1000.0,
        amountPaid: 300.0,
        type: DebtType.lent,
        status: DebtStatus.active,
      );

      expect(debt.remainingAmount, 700.0);

      final json = debt.toJson();
      final fromJson = Debt.fromJson(json);

      expect(fromJson.id, 'd-1');
      expect(fromJson.amount, 1000.0);
      expect(fromJson.amountPaid, 300.0);
      expect(fromJson.remainingAmount, 700.0);
      expect(fromJson.type, DebtType.lent);
      expect(fromJson.status, DebtStatus.active);
    });
  });
}

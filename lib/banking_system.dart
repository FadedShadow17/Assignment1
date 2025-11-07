import 'dart:collection';

// INTERFACE (for accounts that earn interest)
abstract class InterestBearing {
  void calculateInterest();
}

// BASE CLASS (Abstraction)
abstract class BankAccount {
  // Private fields (Encapsulation)
  final String _accountNumber;
  String _accountHolderName;
  double _balance;
  final List<String> _transactionHistory = [];

  // Constructor
  BankAccount(this._accountNumber, this._accountHolderName, this._balance);

  // Getters
  String get accountNumber => _accountNumber;
  String get accountHolderName => _accountHolderName;
  double get balance => _balance;
  List<String> get transactionHistory =>
      UnmodifiableListView(_transactionHistory);

  // Setter (with validation)
  set accountHolderName(String name) {
    if (name.isNotEmpty) {
      _accountHolderName = name;
    }
  }

  // Abstract methods (must be implemented by child classes)
  void deposit(double amount);
  void withdraw(double amount);

  // Display account info
  void displayAccountInfo() {
    print('\nAccount No: $_accountNumber');
    print('Holder: $_accountHolderName');
    print('Balance: \$${_balance.toStringAsFixed(2)}');
    print('Transactions:');
    for (var t in _transactionHistory) {
      print(' - $t');
    }
  }

  // Helpers for subclasses
  void addTransaction(String desc) => _transactionHistory.add(desc);
  void increaseBalance(double amt) => _balance += amt;
  void decreaseBalance(double amt) => _balance -= amt;
}

// SAVINGS ACCOUNT (Inheritance + Polymorphism)
class SavingsAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 500.0;
  static const double interestRate = 0.02;
  int _withdrawCount = 0;
  static const int withdrawLimit = 3;

  SavingsAccount(String accNo, String name, double balance)
    : super(accNo, name, balance);

  @override
  void deposit(double amount) {
    increaseBalance(amount);
    addTransaction("Deposited \$${amount.toStringAsFixed(2)}");
  }

  @override
  void withdraw(double amount) {
    if (_withdrawCount >= withdrawLimit) {
      print(" Withdrawal limit reached!");
      return;
    }
    if (balance - amount < minBalance) {
      print(" Cannot go below minimum balance of \$500!");
      return;
    }
    decreaseBalance(amount);
    _withdrawCount++;
    addTransaction("Withdrew \$${amount.toStringAsFixed(2)}");
  }

  @override
  void calculateInterest() {
    double interest = balance * interestRate;
    increaseBalance(interest);
    addTransaction("Interest added: \$${interest.toStringAsFixed(2)}");
  }
}

// CHECKING ACCOUNT
class CheckingAccount extends BankAccount {
  static const double overdraftFee = 35.0;

  CheckingAccount(String accNo, String name, double balance)
    : super(accNo, name, balance);

  @override
  void deposit(double amount) {
    increaseBalance(amount);
    addTransaction("Deposited \$${amount.toStringAsFixed(2)}");
  }

  @override
  void withdraw(double amount) {
    decreaseBalance(amount);
    if (balance < 0) {
      decreaseBalance(overdraftFee);
      addTransaction("Overdraft fee of \$35 applied");
    }
    addTransaction("Withdrew \$${amount.toStringAsFixed(2)}");
  }
}

// PREMIUM ACCOUNT
class PremiumAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 10000.0;
  static const double interestRate = 0.05;

  PremiumAccount(String accNo, String name, double balance)
    : super(accNo, name, balance);

  @override
  void deposit(double amount) {
    increaseBalance(amount);
    addTransaction("Deposited \$${amount.toStringAsFixed(2)}");
  }

  @override
  void withdraw(double amount) {
    if (balance - amount < 0) {
      print(" Insufficient funds!");
      return;
    }
    decreaseBalance(amount);
    addTransaction("Withdrew \$${amount.toStringAsFixed(2)}");
  }

  @override
  void calculateInterest() {
    double interest = balance * interestRate;
    increaseBalance(interest);
    addTransaction("Interest added: \$${interest.toStringAsFixed(2)}");
  }
}

// STUDENT ACCOUNT
class StudentAccount extends BankAccount {
  static const double maxBalance = 5000.0;

  StudentAccount(String accNo, String name, double balance)
    : super(accNo, name, balance);

  @override
  void deposit(double amount) {
    if (balance + amount > maxBalance) {
      print(" Cannot exceed max balance of \$5000!");
      return;
    }
    increaseBalance(amount);
    addTransaction("Deposited \$${amount.toStringAsFixed(2)}");
  }

  @override
  void withdraw(double amount) {
    if (balance < amount) {
      print(" Insufficient funds!");
      return;
    }
    decreaseBalance(amount);
    addTransaction("Withdrew \$${amount.toStringAsFixed(2)}");
  }
}

// BANK CLASS
class Bank {
  final List<BankAccount> _accounts = [];

  void createAccount(BankAccount account) {
    _accounts.add(account);
    print(" Account ${account.accountNumber} created successfully.");
  }

  BankAccount? findAccount(String accNo) {
    for (var acc in _accounts) {
      if (acc.accountNumber == accNo) return acc;
    }
    return null;
  }

  void transfer(String fromAcc, String toAcc, double amount) {
    var from = findAccount(fromAcc);
    var to = findAccount(toAcc);

    if (from == null || to == null) {
      print(" Account not found!");
      return;
    }
    if (from.balance < amount) {
      print(" Insufficient funds in source account!");
      return;
    }

    from.withdraw(amount);
    to.deposit(amount);
    print(
      " Transferred \$${amount.toStringAsFixed(2)} from $fromAcc to $toAcc",
    );
  }

  void applyMonthlyInterest() {
    for (var acc in _accounts) {
      // Only accounts that implement InterestBearing
      if (acc is InterestBearing) {
        (acc as InterestBearing).calculateInterest();
      }
    }
  }

  void generateReport() {
    print("\n=== BANK REPORT ===");
    for (var acc in _accounts) {
      acc.displayAccountInfo();
    }
  }
}

// MAIN FUNCTION
void main() {
  var bank = Bank();

  var acc1 = SavingsAccount("S001", "Alice", 1000);
  var acc2 = CheckingAccount("C001", "Bob", 300);
  var acc3 = PremiumAccount("P001", "Charlie", 15000);
  var acc4 = StudentAccount("ST001", "David", 2000);

  bank.createAccount(acc1);
  bank.createAccount(acc2);
  bank.createAccount(acc3);
  bank.createAccount(acc4);

  acc1.withdraw(200);
  acc2.withdraw(400);
  acc3.deposit(2000);
  acc4.deposit(3500);

  bank.transfer("S001", "C001", 100);

  bank.applyMonthlyInterest();
  bank.generateReport();
}

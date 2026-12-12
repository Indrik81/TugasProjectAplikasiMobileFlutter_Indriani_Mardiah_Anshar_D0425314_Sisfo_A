enum UserRole { buyer, seller }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.buyer => 'Pembeli',
    UserRole.seller => 'Penjual',
  };
}

class DemoAccount {
  const DemoAccount({
    required this.name,
    required this.email,
    required this.role,
  });

  final String name;
  final String email;
  final UserRole role;
}

class DemoAuth {
  DemoAuth._();

  static const buyerEmail = 'demo@kopikita.com';
  static const sellerEmail = 'penjual@kopikita.com';
  static const demoPassword = 'KopiKita123';

  static final Map<String, _StoredAccount> _accounts = {
    buyerEmail: _StoredAccount(
      account: const DemoAccount(
        name: 'Demo Pembeli',
        email: buyerEmail,
        role: UserRole.buyer,
      ),
      password: demoPassword,
    ),
    sellerEmail: _StoredAccount(
      account: const DemoAccount(
        name: 'Demo Penjual',
        email: sellerEmail,
        role: UserRole.seller,
      ),
      password: demoPassword,
    ),
  };

  static DemoAccount? signIn(
    String email,
    String password,
    UserRole role,
  ) {
    final stored = _accounts[email.trim().toLowerCase()];
    if (stored == null || stored.password != password || stored.account.role != role) {
      return null;
    }
    return stored.account;
  }

  static DemoAccount? register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) return null;

    final account = DemoAccount(
      name: name.trim(),
      email: normalizedEmail,
      role: role,
    );
    _accounts[normalizedEmail] = _StoredAccount(
      account: account,
      password: password,
    );
    return account;
  }
}

class _StoredAccount {
  const _StoredAccount({required this.account, required this.password});

  final DemoAccount account;
  final String password;
}

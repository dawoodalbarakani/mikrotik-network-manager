abstract interface class RouterCredentialStore {
  Future<void> writePassword({
    required int routerId,
    required String password,
  });

  Future<String?> readPassword({required int routerId});

  Future<void> deletePassword({required int routerId});
}

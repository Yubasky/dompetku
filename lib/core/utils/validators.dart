/// Validasi input untuk form DompetKu
library;

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Email tidak boleh kosong';
  }
  final emailRegex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$');
  if (!emailRegex.hasMatch(value.trim())) {
    return 'Format email tidak valid';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Kata sandi tidak boleh kosong';
  }
  if (value.length < 8) {
    return 'Kata sandi minimal 8 karakter';
  }
  if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
    return 'Kata sandi harus mengandung huruf';
  }
  if (!RegExp(r'[0-9]').hasMatch(value)) {
    return 'Kata sandi harus mengandung angka';
  }
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) {
    return 'Konfirmasi kata sandi tidak boleh kosong';
  }
  if (value != password) {
    return 'Kata sandi tidak cocok';
  }
  return null;
}

String? validateNamaLengkap(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nama lengkap tidak boleh kosong';
  }
  return null;
}

String? validateNominal(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nominal tidak boleh kosong';
  }
  final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
  final number = double.tryParse(cleaned);
  if (number == null || number <= 0) {
    return 'Nominal harus lebih dari 0';
  }
  return null;
}

String? validateRequired(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName tidak boleh kosong';
  }
  return null;
}

import 'package:flutter/material.dart';

/// Ubah string `#RRGGBB` menjadi [Color]. Jika tidak valid, pakai [fallback].
Color colorFromHex(String hex, {Color fallback = Colors.grey}) {
  final clean = hex.replaceFirst('#', '');
  if (clean.length != 6) return fallback;
  final value = int.tryParse('FF$clean', radix: 16);
  if (value == null) return fallback;
  return Color(value);
}


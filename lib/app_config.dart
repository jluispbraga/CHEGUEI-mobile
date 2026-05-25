import 'package:flutter/material.dart';
// ─── Brand colors (matches #056793 primário do projeto web) ────────────────

// ─── API Configuration ─────────────────────────────────────────────────────
// Android emulator: 10.0.2.2 aponta para o localhost do computador host.
// iOS Simulator:    127.0.0.1 / localhost funciona diretamente.
// Device físico:    substitua pelo IP real da sua máquina na rede local.
const String kBaseUrl = 'http://10.0.2.2:8000/api';

// ─── API Endpoints ─────────────────────────────────────────────────────────
const String kEmployeeLoginUrl   = '$kBaseUrl/registration/employee/login/';
const String kBeatUrl            = '$kBaseUrl/beat/journey_record/beat/';
const String kEmployeeBeatUrl    = '$kBaseUrl/registration/employee_beat/';
const String kJourneyRecordUrl   = '$kBaseUrl/beat/journey_record/';

// ─── Session keys (flutter_secure_storage) ─────────────────────────────────
const String kSessionEmployee    = 'employee';

const Color kColorPrimary      = Color(0xFF056793);
const Color kColorPrimaryDark  = Color(0xFF034a6b);
const Color kColorPrimaryDeep  = Color(0xFF001b28);
const Color kColorAccent       = Color(0xFF0A8BC4);
const Color kColorSurface      = Color(0xFFF8FAFC);
const Color kColorCard         = Colors.white;
const Color kColorTextPrimary  = Color(0xFF1E293B);
const Color kColorTextSecond   = Color(0xFF64748B);
const Color kColorSuccess      = Color(0xFF10B981);
const Color kColorError        = Color(0xFFDC2626);

const String kFontFamily = 'Montserrat';

ThemeData buildAppTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: kFontFamily,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kColorPrimary,
    primary: kColorPrimary,
    surface: kColorSurface,
  ),
  scaffoldBackgroundColor: kColorSurface,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: kColorTextPrimary,
    elevation: 0,
    shadowColor: Color(0x10000000),
    surfaceTintColor: Colors.transparent,
    titleTextStyle: TextStyle(
      fontFamily: kFontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: kColorTextPrimary,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kColorPrimary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w700, fontSize: 16),
      elevation: 0,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF8FAFC),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kColorPrimary, width: 1.5),
    ),
    labelStyle: const TextStyle(color: kColorTextSecond),
  ),
);

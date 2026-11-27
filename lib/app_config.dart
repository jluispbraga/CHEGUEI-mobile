import 'package:flutter/material.dart';

// localhost so web and windows work; defina o endereço real no build: --dart-define=API_BASE_URL=https://<api>/api
const String kBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8000/api');

const String kEmployeeLoginUrl   = '$kBaseUrl/registration/employee/login/';
const String kBeatUrl            = '$kBaseUrl/beat/journey_record/beat/';
const String kEmployeeBeatUrl    = '$kBaseUrl/registration/employee_beat/';
const String kJourneyRecordUrl   = '$kBaseUrl/beat/journey_record/';
const String kTimeMirrorUrl      = '$kBaseUrl/beat/payroll/mirror/';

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
const Color kColorWarning      = Color(0xFFD97706);
const Color kColorBorder       = Color(0xFFE2E8F0);

const String kFontFamily = 'Montserrat';

ThemeData buildAppTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: kFontFamily,
  colorScheme: ColorScheme.fromSeed(seedColor: kColorPrimary, primary: kColorPrimary, surface: kColorSurface),
  scaffoldBackgroundColor: kColorSurface,
  appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: kColorTextPrimary, elevation: 0),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kColorPrimary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true, fillColor: const Color(0xFFF8FAFC),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
  ),
);

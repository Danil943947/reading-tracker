import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultFilter = 'all',
    this.photoPath,
  });
  final ThemeMode themeMode;
  final String defaultFilter;
  final String? photoPath;

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    themeMode: ThemeMode.values.firstWhere(
      (mode) => mode.name == json['themeMode'],
      orElse: () => ThemeMode.system,
    ),
    defaultFilter:
        const [
          'all',
          'wantToRead',
          'reading',
          'completed',
        ].contains(json['defaultFilter'])
        ? json['defaultFilter'] as String
        : 'all',
    photoPath: json['photoPath'] as String?,
  );
  Map<String, dynamic> toJson() => {
    'themeMode': themeMode.name,
    'defaultFilter': defaultFilter,
    'photoPath': photoPath,
  };
  static const Object _keep = Object();
  AppSettings copyWith({
    ThemeMode? themeMode,
    String? defaultFilter,
    Object? photoPath = _keep,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    defaultFilter: defaultFilter ?? this.defaultFilter,
    photoPath: identical(photoPath, _keep)
        ? this.photoPath
        : photoPath as String?,
  );
}

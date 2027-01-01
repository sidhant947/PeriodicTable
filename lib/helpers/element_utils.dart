import 'package:material_ui/material_ui.dart';

class CategoryColors {
  final Color primary;
  final Color background;
  final Color border;

  const CategoryColors({
    required this.primary,
    required this.background,
    required this.border,
  });

  factory CategoryColors.fromPrimary(Color primary) {
    final rgb = primary.toARGB32() & 0x00FFFFFF;
    return CategoryColors(
      primary: primary,
      background: Color(0x26000000 | rgb),
      border: Color(0x66000000 | rgb),
    );
  }
}

const elementCategories = <String>[
  'Alkali Metal',
  'Alkaline Earth Metal',
  'Transition Metal',
  'Post-Transition Metal',
  'Metalloid',
  'Reactive Non-Metal',
  'Noble Gas',
  'Lanthanide',
  'Actinide',
];

const _categoryPalette = <String, (Color, Color)>{
  'Alkali Metal': (Color(0xFFDC2626), Color(0xFFF87171)),
  'Alkaline Earth Metal': (Color(0xFFD97706), Color(0xFFFBBF24)),
  'Transition Metal': (Color(0xFF2563EB), Color(0xFF60A5FA)),
  'Post-Transition Metal': (Color(0xFF0D9488), Color(0xFF2DD4BF)),
  'Metalloid': (Color(0xFF65A30D), Color(0xFFA3E635)),
  'Reactive Non-Metal': (Color(0xFF16A34A), Color(0xFF4ADE80)),
  'Non-Metal': (Color(0xFF16A34A), Color(0xFF4ADE80)),
  'Noble Gas': (Color(0xFF7C3AED), Color(0xFFA78BFA)),
  'Lanthanide': (Color(0xFFBE185D), Color(0xFFF472B6)),
  'Actinide': (Color(0xFF9F1239), Color(0xFFFB7185)),
};

final Map<String, (CategoryColors, CategoryColors)> _cachedCategoryColors = {
  for (final entry in _categoryPalette.entries)
    entry.key: (
      CategoryColors.fromPrimary(entry.value.$1),
      CategoryColors.fromPrimary(entry.value.$2),
    ),
};

const (CategoryColors, CategoryColors) _fallbackCategoryColors = (
  CategoryColors(
    primary: Color(0xFF475569),
    background: Color(0x26475569),
    border: Color(0x66475569),
  ),
  CategoryColors(
    primary: Color(0xFF94A3B8),
    background: Color(0x2694A3B8),
    border: Color(0x6694A3B8),
  ),
);

CategoryColors getCategoryColors(String category, Brightness brightness) {
  final (light, dark) =
      _cachedCategoryColors[category] ?? _fallbackCategoryColors;
  return brightness == Brightness.dark ? dark : light;
}

Color getCategoryColor(String category, Brightness brightness) =>
    getCategoryColors(category, brightness).primary;

IconData getPhaseIcon(String phase) => switch (phase.toLowerCase()) {
  'gas' => Icons.air,
  'liquid' => Icons.water_drop_outlined,
  'solid' => Icons.terrain_outlined,
  _ => Icons.science_outlined,
};

int getElementPeriod(int number) => switch (number) {
  <= 2 => 1,
  <= 10 => 2,
  <= 18 => 3,
  <= 36 => 4,
  <= 54 => 5,
  <= 86 => 6,
  _ => 7,
};

final _nonNumericRegex = RegExp(r'[^0-9.]');

int? estimateNeutrons(int number, String atomicMass) {
  final cleaned = atomicMass.replaceAll(_nonNumericRegex, '');
  final mass = double.tryParse(cleaned);
  if (mass == null) return null;
  final neutrons = mass.round() - number;
  return neutrons >= 0 ? neutrons : null;
}

const _aufbauSubshells = <(int, int)>[
  (1, 2), (2, 2), (2, 6), (3, 2), (3, 6), (4, 2), (3, 10), (4, 6),
  (5, 2), (4, 10), (5, 6), (6, 2), (4, 14), (5, 10), (6, 6), (7, 2),
  (5, 14), (6, 10), (7, 6),
];

const _shellExceptions = <int, List<int>>{
  24: [2, 8, 13, 1],
  29: [2, 8, 18, 1],
  41: [2, 8, 18, 12, 1],
  42: [2, 8, 18, 13, 1],
  44: [2, 8, 18, 15, 1],
  45: [2, 8, 18, 16, 1],
  46: [2, 8, 18, 18],
  47: [2, 8, 18, 18, 1],
  57: [2, 8, 18, 18, 9, 2],
  58: [2, 8, 18, 19, 9, 2],
  64: [2, 8, 18, 25, 9, 2],
  78: [2, 8, 18, 32, 17, 1],
  79: [2, 8, 18, 32, 18, 1],
  89: [2, 8, 18, 32, 18, 9, 2],
  90: [2, 8, 18, 32, 18, 10, 2],
  91: [2, 8, 18, 32, 20, 9, 2],
  92: [2, 8, 18, 32, 21, 9, 2],
  93: [2, 8, 18, 32, 22, 9, 2],
  96: [2, 8, 18, 32, 25, 9, 2],
  103: [2, 8, 18, 32, 32, 8, 3],
};

String getElectronShells(int number) {
  final override = _shellExceptions[number];
  if (override != null) return override.join(', ');
  final shells = List<int>.filled(7, 0);
  var remaining = number;
  for (final (shell, capacity) in _aufbauSubshells) {
    if (remaining <= 0) break;
    final take = remaining < capacity ? remaining : capacity;
    shells[shell - 1] += take;
    remaining -= take;
  }
  return shells.where((count) => count > 0).join(', ');
}

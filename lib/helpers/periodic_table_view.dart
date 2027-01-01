import 'package:material_ui/material_ui.dart';

import '../data/elements.dart';
import 'element_utils.dart';
import '../screens/element_detail_screen.dart';

class PeriodicTableView extends StatefulWidget {
  const PeriodicTableView({super.key});

  @override
  State<PeriodicTableView> createState() => _PeriodicTableViewState();
}

class _PeriodicTableViewState extends State<PeriodicTableView> {
  static const double _tableHeight = 668;
  static const double _cellWidth = 64;
  static const double _cellHeight = 62;
  final TransformationController _transformationController =
      TransformationController();
  bool _initializedScale = false;
  double _lastMaxHeight = _tableHeight;
  String? _selectedCategory;

  static (int, int) _getCoords(int z) => switch (z) {
    1 => (0, 0),
    2 => (0, 17),
    >= 3 && <= 4 => (1, z - 3),
    >= 5 && <= 10 => (1, z + 7),
    >= 11 && <= 12 => (2, z - 11),
    >= 13 && <= 18 => (2, z - 1),
    >= 19 && <= 36 => (3, z - 19),
    >= 37 && <= 54 => (4, z - 37),
    55 => (5, 0),
    56 => (5, 1),
    >= 57 && <= 71 => (8, z - 54),
    >= 72 && <= 86 => (5, z - 69),
    87 => (6, 0),
    88 => (6, 1),
    >= 89 && <= 103 => (9, z - 86),
    _ => (6, z - 101),
  };

  static String _periodLabel(int row) => switch (row) {
    >= 0 && <= 6 => '${row + 1}',
    8 => '6*',
    9 => '7*',
    _ => '',
  };

  static final Map<(int, int), ElementData> _elementGrid = {
    for (final el in elementsData) _getCoords(el.number): el,
  };

  double _fitScale(double availableHeight) =>
      (availableHeight / _tableHeight).clamp(0.3, 1.0);

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    final scale = _fitScale(_lastMaxHeight);
    _transformationController.value = Matrix4.diagonal3Values(scale, scale, 1);
  }

  Widget _buildCategoryLegend(ThemeData theme) {
    final navBg =
        theme.navigationBarTheme.backgroundColor ??
        theme.colorScheme.surfaceContainer;
    return Material(
      color: navBg,
      child: SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          itemCount: elementCategories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (context, index) {
            final category = elementCategories[index];
            final selected = _selectedCategory == category;
            final colors = getCategoryColors(category, theme.brightness);
            return FilterChip(
              selected: selected,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              shape: const StadiumBorder(),
              backgroundColor: Colors.transparent,
              selectedColor: colors.background,
              side: BorderSide(
                color: selected ? colors.border : Colors.transparent,
              ),
              avatar: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              label: Text(
                category,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              onSelected: (_) => setState(
                () => _selectedCategory = selected ? null : category,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              _lastMaxHeight = constraints.maxHeight;
              if (!_initializedScale && constraints.maxHeight.isFinite) {
                _initializedScale = true;
                final scale = _fitScale(constraints.maxHeight);
                _transformationController.value = Matrix4.diagonal3Values(
                  scale,
                  scale,
                  1,
                );
              }

              return GestureDetector(
                onDoubleTap: _resetZoom,
                child: InteractiveViewer(
        transformationController: _transformationController,
        constrained: false,
        boundaryMargin: const EdgeInsets.all(32),
        minScale: 0.3,
        maxScale: 2.5,
      child: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const SizedBox(width: 28),
                    ...List.generate(18, (col) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: SizedBox(
                          width: _cellWidth,
                          height: 20,
                          child: Center(
                            child: Text(
                              '${col + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              ...List.generate(10, (row) {
                if (row == 7) {
                  return const SizedBox(height: 16);
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: SizedBox(
                          width: 24,
                          height: _cellHeight,
                          child: Center(
                            child: Text(
                              _periodLabel(row),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      ...List.generate(18, (col) {
                        final el = _elementGrid[(row, col)];
                        final Widget cell = switch ((row, col)) {
                          _ when el != null => _TableElementCell(
                            element: el,
                            brightness: brightness,
                            onSurfaceVariant: onSurfaceVariant,
                            largeText: largeText,
                            dimmed:
                                _selectedCategory != null &&
                                el.category != _selectedCategory,
                          ),
                          (5, 2) => _TablePlaceholderCell(
                            range: '57-71',
                            label: 'La-Lu',
                            category: 'Lanthanide',
                            targetNumber: 57,
                            brightness: brightness,
                            onSurfaceVariant: onSurfaceVariant,
                            largeText: largeText,
                            dimmed:
                                _selectedCategory != null &&
                                _selectedCategory != 'Lanthanide',
                          ),
                          (6, 2) => _TablePlaceholderCell(
                            range: '89-103',
                            label: 'Ac-Lr',
                            category: 'Actinide',
                            targetNumber: 89,
                            brightness: brightness,
                            onSurfaceVariant: onSurfaceVariant,
                            largeText: largeText,
                            dimmed:
                                _selectedCategory != null &&
                                _selectedCategory != 'Actinide',
                          ),
                          _ => const SizedBox(
                            width: _cellWidth,
                            height: _cellHeight,
                          ),
                        };

                        return Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: cell,
                        );
                      }),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    ),
    );
      },
    ),
        ),
        _buildCategoryLegend(theme),
      ],
    );
  }
}

class _TableElementCell extends StatelessWidget {
  final ElementData element;
  final Brightness brightness;
  final Color onSurfaceVariant;
  final bool largeText;
  final bool dimmed;

  const _TableElementCell({
    required this.element,
    required this.brightness,
    required this.onSurfaceVariant,
    required this.largeText,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = getCategoryColors(element.category, brightness);
    final primaryColor = dimmed
        ? colors.primary.withValues(alpha: 0.22)
        : colors.primary;
    final bgColor = dimmed
        ? colors.background.withValues(alpha: 0.04)
        : colors.background;
    final borderColor = dimmed
        ? colors.border.withValues(alpha: 0.10)
        : colors.border;
    final nameColor = dimmed
        ? onSurfaceVariant.withValues(alpha: 0.22)
        : onSurfaceVariant;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${element.number}',
          style: TextStyle(
            fontSize: 9,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: primaryColor,
          ),
        ),
        Center(
          child: Text(
            element.symbol,
            style: TextStyle(
              fontSize: 18,
              height: 1.15,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            element.name,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: nameColor,
            ),
          ),
        ),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ElementDetailScreen(element: element),
          ),
        );
      },
      child: Container(
        width: _PeriodicTableViewState._cellWidth,
        height: _PeriodicTableViewState._cellHeight,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor),
        ),
        child: largeText
            ? FittedBox(fit: BoxFit.scaleDown, child: content)
            : content,
      ),
    );
  }
}

class _TablePlaceholderCell extends StatelessWidget {
  final String range;
  final String label;
  final String category;
  final int targetNumber;
  final Brightness brightness;
  final Color onSurfaceVariant;
  final bool largeText;
  final bool dimmed;

  const _TablePlaceholderCell({
    required this.range,
    required this.label,
    required this.category,
    required this.targetNumber,
    required this.brightness,
    required this.onSurfaceVariant,
    required this.largeText,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = getCategoryColors(category, brightness);
    final primaryColor = dimmed
        ? colors.primary.withValues(alpha: 0.22)
        : colors.primary;
    final bgColor = dimmed
        ? colors.background.withValues(alpha: 0.04)
        : colors.background;
    final borderColor = dimmed
        ? colors.border.withValues(alpha: 0.10)
        : colors.border;
    final labelColor = dimmed
        ? onSurfaceVariant.withValues(alpha: 0.22)
        : onSurfaceVariant;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          range,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: labelColor,
          ),
        ),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ElementDetailScreen(element: elementsData[targetNumber - 1]),
          ),
        );
      },
      child: Container(
        width: _PeriodicTableViewState._cellWidth,
        height: _PeriodicTableViewState._cellHeight,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor),
        ),
        child: largeText
            ? FittedBox(fit: BoxFit.scaleDown, child: content)
            : content,
      ),
    );
  }
}

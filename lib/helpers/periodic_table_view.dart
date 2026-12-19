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
  static const double _tableHeight = 632;
  final TransformationController _transformationController =
      TransformationController();
  bool _initializedScale = false;
  double _lastMaxHeight = _tableHeight;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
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
                          width: 58,
                          height: 20,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${col + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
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
                          height: 58,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _periodLabel(row),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ...List.generate(18, (col) {
                        final el = _elementGrid[(row, col)];
                        final Widget cell = switch ((row, col)) {
                          _ when el != null => _TableElementCell(element: el),
                          (5, 2) => const _TablePlaceholderCell(
                            range: '57-71',
                            label: 'La-Lu',
                            category: 'Lanthanide',
                            targetNumber: 57,
                          ),
                          (6, 2) => const _TablePlaceholderCell(
                            range: '89-103',
                            label: 'Ac-Lr',
                            category: 'Actinide',
                            targetNumber: 89,
                          ),
                          _ => const SizedBox(width: 58, height: 58),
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
    );
  }
}

class _TableElementCell extends StatelessWidget {
  final ElementData element;

  const _TableElementCell({required this.element});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = getCategoryColors(element.category, theme.brightness);
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 52,
          child: Text(
            '${element.number}',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ),
        Text(
          element.symbol,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),
        SizedBox(
          width: 52,
          child: Text(
            element.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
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
        width: 58,
        height: 58,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: colors.border),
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

  const _TablePlaceholderCell({
    required this.range,
    required this.label,
    required this.category,
    required this.targetNumber,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = getCategoryColors(category, theme.brightness);
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          range,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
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
        width: 58,
        height: 58,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: colors.border),
        ),
        child: largeText
            ? FittedBox(fit: BoxFit.scaleDown, child: content)
            : content,
      ),
    );
  }
}

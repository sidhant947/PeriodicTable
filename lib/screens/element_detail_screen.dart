import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/elements.dart';
import '../helpers/element_utils.dart';

class ElementDetailScreen extends StatefulWidget {
  final ElementData element;

  const ElementDetailScreen({super.key, required this.element});

  @override
  State<ElementDetailScreen> createState() => _ElementDetailScreenState();
}

class _ElementDetailScreenState extends State<ElementDetailScreen> {
  late final PageController _pageController;
  late final ValueNotifier<int> _currentIndex;

  @override
  void initState() {
    super.initState();
    final initialIndex = elementsData.indexWhere(
      (e) => e.number == widget.element.number,
    );
    final startIndex = initialIndex >= 0 ? initialIndex : 0;
    _currentIndex = ValueNotifier<int>(startIndex);
    _pageController = PageController(initialPage: startIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index >= 0 && index < elementsData.length) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<int>(
          valueListenable: _currentIndex,
          builder: (context, index, _) => Text(elementsData[index].name),
        ),
        centerTitle: true,
        scrolledUnderElevation: 0,
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: _currentIndex,
            builder: (context, index, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Previous element',
                  onPressed: index > 0 ? () => _goTo(index - 1) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Next element',
                  onPressed: index < elementsData.length - 1
                      ? () => _goTo(index + 1)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: elementsData.length,
        onPageChanged: (index) => _currentIndex.value = index,
        itemBuilder: (context, index) =>
            _ElementDetailContent(element: elementsData[index]),
      ),
    );
  }
}

class _ElementDetailContent extends StatelessWidget {
  final ElementData element;

  const _ElementDetailContent({required this.element});

  Future<void> _openWiki() async {
    final uri = Uri.tryParse(element.wikilink);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = getCategoryColors(element.category, theme.brightness);
    final phaseIcon = getPhaseIcon(element.phase);

    final physicalProperties = [
      ('Appearance', element.appearance),
      ('Phase at STP', element.phase),
      ('Density', element.density),
      ('Melting Point', element.meltingPoint),
      ('Boiling Point', element.boilingPoint),
    ];

    final neutrons = estimateNeutrons(element.number, element.atomicMass);
    final atomicProperties = [
      ('Period', '${getElementPeriod(element.number)}'),
      ('Classification', element.classification),
      ('Category', element.category),
      ('Chemical Group', element.group),
      ('Protons', '${element.number}'),
      ('Electrons', '${element.number}'),
      ('Neutrons (avg)', neutrons == null ? '' : '$neutrons'),
      ('Electrons per Shell', getElectronShells(element.number)),
      ('Electron Configuration', element.electronConfig),
      ('Oxidation States', element.oxidationStates),
      ('Electronegativity', element.electronegativity),
      ('Ionization Energy', element.ionizationEnergy),
      ('Atomic Radius', element.atomicRadius),
      ('Orbital Block', element.block),
    ];

    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.border, width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.border),
                      ),
                      child: Text(
                        'No. ${element.number}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                      ),
                    ),
                    Text(
                      element.atomicMass,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  element.symbol,
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  element.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    element.category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QuickFactCard(
                  icon: phaseIcon,
                  title: 'State',
                  value: element.phase.isEmpty ? 'Unknown' : element.phase,
                  colors: colors,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickFactCard(
                  icon: Icons.layers_outlined,
                  title: 'Block',
                  value: element.block.isEmpty ? 'Unknown' : element.block,
                  colors: colors,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _QuickFactCard(
            icon: Icons.calendar_today_outlined,
            title: 'Discovered',
            value: element.year.isEmpty ? 'Antiquity' : element.year,
            colors: colors,
          ),
          const SizedBox(height: 8),
          _QuickFactCard(
            icon: Icons.person_outline,
            title: 'Discoverer',
            value: element.discoveredBy.isEmpty
                ? 'Unknown'
                : element.discoveredBy,
            colors: colors,
            maxLines: 3,
          ),
          if (element.summary.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionHeader(
              icon: Icons.menu_book_rounded,
              title: 'About ${element.name}',
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  element.summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _SectionHeader(
            icon: Icons.science_outlined,
            title: 'Physical Properties',
          ),
          const SizedBox(height: 8),
          _PropertyCard(properties: physicalProperties),
          const SizedBox(height: 20),
          _SectionHeader(
            icon: Icons.bubble_chart_outlined,
            title: 'Atomic & Chemical Structure',
          ),
          const SizedBox(height: 8),
          _PropertyCard(properties: atomicProperties),
          if (element.isotopes.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionHeader(icon: Icons.grain_outlined, title: 'Isotopes'),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (final isotope in element.isotopes)
                      _IsotopeRow(
                        isotope: isotope,
                        atomicNumber: element.number,
                        colors: colors,
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (element.wikilink.isNotEmpty) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _openWiki,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Read More'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _QuickFactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final CategoryColors colors;
  final int? maxLines;

  const _QuickFactCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.colors,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: maxLines,
                  overflow: maxLines != null ? TextOverflow.ellipsis : null,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _PropertyCard extends StatelessWidget {
  final List<(String, String)> properties;

  const _PropertyCard({required this.properties});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      for (final (label, value) in properties)
        if (value.isNotEmpty && !value.startsWith('---')) (label, value),
    ];
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              _PropertyRow(label: items[i].$1, value: items[i].$2),
            ],
          ],
        ),
      ),
    );
  }
}

class _PropertyRow extends StatelessWidget {
  final String label;
  final String value;

  const _PropertyRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _IsotopeRow extends StatelessWidget {
  static final _trailingZeros = RegExp(r'0*$');
  static final _trailingDot = RegExp(r'\.$');

  final IsotopeData isotope;
  final int atomicNumber;
  final CategoryColors colors;

  const _IsotopeRow({
    required this.isotope,
    required this.atomicNumber,
    required this.colors,
  });

  String _formatAbundance(double? abundance) {
    if (abundance == null) return 'Synthetic / Trace';
    final pct = abundance * 100;
    if (pct == 100.0) return '100%';
    final str = pct.toStringAsFixed(6);
    final trimmed = str
        .replaceAll(_trailingZeros, '')
        .replaceAll(_trailingDot, '');
    return '$trimmed%';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neutrons = isotope.massNumber - atomicNumber;
    final details = [
      'Neutrons: $neutrons',
      'Abundance: ${_formatAbundance(isotope.abundance)}',
      if (isotope.halfLife != null) 'Half-life: ${isotope.halfLife}',
    ].join(' • ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              '${isotope.symbol}-${isotope.massNumber}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${isotope.mass} u',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  details,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

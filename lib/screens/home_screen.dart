import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/elements.dart';
import '../main.dart';
import '../helpers/element_store.dart';
import '../helpers/element_utils.dart';
import 'element_detail_screen.dart';
import '../helpers/periodic_table_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool? _isTableView;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static final List<String> _searchIndex = [
    for (final e in elementsData)
      '${e.name}\n${e.symbol}\n${e.number}\n${e.category}\n${e.classification}\n${e.group}'
          .toLowerCase(),
  ];

  static List<ElementData> _filterElements(String query) {
    if (query.isEmpty) return elementsData;
    return [
      for (var i = 0; i < elementsData.length; i++)
        if (_searchIndex[i].contains(query)) elementsData[i],
    ];
  }

  Future<void> _launch(String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri != null) {
      await launchUrl(
        uri,
        mode: urlString.startsWith('mailto:')
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ElementStoreScope.of(context);
    final theme = Theme.of(context);
    final isTableView =
        _isTableView ?? (store.defaultView == DefaultView.table);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Periodic Table'),
        centerTitle: true,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: Icon(isTableView ? Icons.view_list : Icons.grid_on),
            tooltip: isTableView ? 'List View' : 'Table View',
            onPressed: () => setState(() => _isTableView = !isTableView),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.science,
                    size: 77,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Periodic Table',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Default View',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            RadioGroup<DefaultView>(
              groupValue: store.defaultView,
              onChanged: (val) {
                if (val != null) {
                  store.setDefaultView(val);
                  setState(() => _isTableView = val == DefaultView.table);
                }
              },
              child: const Column(
                children: [
                  RadioListTile<DefaultView>(
                    value: DefaultView.list,
                    title: Text('List View'),
                    secondary: Icon(Icons.view_list),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  RadioListTile<DefaultView>(
                    value: DefaultView.table,
                    title: Text('Table View'),
                    secondary: Icon(Icons.grid_on),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Theme',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            RadioGroup<ThemeMode>(
              groupValue: store.themeMode,
              onChanged: (val) {
                if (val != null) store.setThemeMode(val);
              },
              child: const Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text('Follow System'),
                    secondary: Icon(Icons.brightness_auto),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text('Light'),
                    secondary: Icon(Icons.light_mode),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text('Dark'),
                    secondary: Icon(Icons.dark_mode),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Source Code'),
              onTap: () =>
                  _launch('https://github.com/sidhant947/PeriodicTable'),
            ),
            ListTile(
              leading: const Icon(Icons.coffee),
              title: const Text('Buy Me a Coffee'),
              onTap: () => _launch('https://ko-fi.com/sidhant947'),
            ),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Report error/mistake'),
              onTap: () => _launch('mailto:sidhant947@proton.me'),
            ),
          ],
        ),
      ),
      body: isTableView
          ? const PeriodicTableView()
          : ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                final rawQuery = value.text.trim();
                final filtered = _filterElements(rawQuery.toLowerCase());
                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No elements matched the "$rawQuery"',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  scrollCacheExtent: const ScrollCacheExtent.pixels(500),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final el = filtered[index];
                    final colors = getCategoryColors(
                      el.category,
                      theme.brightness,
                    );

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ElementDetailScreen(element: el),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: colors.background,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: colors.border),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${el.number}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: colors.primary,
                                      ),
                                    ),
                                    Text(
                                      el.symbol,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: colors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    el.name,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${el.classification} • ${el.phase}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              el.atomicMass,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      bottomNavigationBar: isTableView
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search any element...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) => value.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _searchController.clear,
                            )
                          : const SizedBox.shrink(),
                    ),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

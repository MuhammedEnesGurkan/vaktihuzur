import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/decor.dart';
import '../core/format.dart';
import '../data/geo_api.dart';
import '../data/models.dart';
import '../state/providers.dart';

class CityScreen extends ConsumerStatefulWidget {
  const CityScreen({super.key, this.firstRun = false});
  final bool firstRun;

  @override
  ConsumerState<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends ConsumerState<CityScreen> {
  String _q = '';
  bool _locating = false;

  Future<void> _select(City c) async {
    await ref.read(cityProvider.notifier).set(c);
    if (!mounted) return;
    if (widget.firstRun) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Shell()));
    } else {
      Navigator.of(context).pop();
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _useLocation() async {
    final l = context.l;
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return _snack(l.locationOff);
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        return _snack(l.locationDenied);
      }
      // City-level accuracy is enough for prayer times and saves battery.
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)),
      ).catchError((_) async => (await Geolocator.getLastKnownPosition())!);
      final city = await ref.read(geoApiProvider).reverse(pos.latitude, pos.longitude,
          lang: ref.read(settingsProvider).locale);
      await _select(city);
    } catch (_) {
      if (mounted) _snack(l.searchError);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final search = _q.trim().length >= 2 ? ref.watch(citySearchProvider(_q)) : null;

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: HeaderBackground(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (!widget.firstRun)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    )
                  else
                    const SizedBox(height: 40),
                  const SizedBox(height: 16),
                  Text(l.citySelectTitle,
                      style: tt.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 240,
                    child: Text(l.citySelectSubtitle, style: tt.bodyMedium?.copyWith(color: Colors.white70)),
                  ),
                ]),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          sliver: SliverList.list(children: [
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: cs.surfaceContainerLow,
                    child: Icon(Icons.location_on_outlined, color: cs.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.useLocation, style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      Text(l.useLocationDesc, style: tt.bodySmall),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _locating ? null : _useLocation,
                    icon: _locating
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.near_me_outlined, size: 18),
                    label: Text(l.allow),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => _q = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.searchCity,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: cs.surfaceContainerLow,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: cs.outlineVariant)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: cs.outlineVariant)),
              ),
            ),
            const SizedBox(height: 20),
            _SectionTitle(search == null ? l.popularCities : l.searchResults),
            const SizedBox(height: 8),
            if (search == null)
              ...popularCities.map((c) => _CityTile(city: c, onTap: () => _select(c)))
            else
              ...search.when(
                loading: () => [const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))],
                error: (_, _) => [Padding(padding: const EdgeInsets.all(16), child: Text(l.searchError))],
                data: (list) => list.isEmpty
                    ? [Padding(padding: const EdgeInsets.all(16), child: Text(l.noResults))]
                    : list.map((c) => _CityTile(city: c, onTap: () => _select(c))).toList(),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 3, height: 18, decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondary, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      ]);
}

class _CityTile extends StatelessWidget {
  const _CityTile({required this.city, required this.onTap});
  final City city;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: cs.primaryContainer,
            child: Text(city.countryCode.isEmpty ? '•' : city.countryCode,
                style: TextStyle(color: cs.onPrimaryContainer, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          title: Text(city.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(city.subtitle),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}

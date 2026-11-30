import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../state/providers.dart';

String ayahShareText(BuildContext c, Ayah a, String locale) =>
    '${a.arabic}\n\n"${a.translation}"\n\n${c.l.verseRef(surahName(locale, a), a.ayah)}\n— ${c.l.appTitle}';

String hadithShareText(BuildContext c, Hadith h) =>
    '"${h.text}"\n\n${collectionName(c.l, h.collection)}, ${c.l.hadithNumber(h.number)}\n— ${c.l.appTitle}';

class VerseCard extends ConsumerWidget {
  const VerseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return ref.watch(verseProvider).when(
          loading: () => _Shell(title: l.verseOfDay, icon: Icons.menu_book_outlined, child: const _Spinner()),
          error: (_, _) => _Shell(
            title: l.verseOfDay,
            icon: Icons.menu_book_outlined,
            child: _Retry(onRetry: () => ref.invalidate(verseProvider)),
          ),
          data: (d) => AyahView(ayah: d.item, stale: d.fromPreviousDay),
        );
  }
}

class HadithCard extends ConsumerWidget {
  const HadithCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return ref.watch(hadithProvider).when(
          loading: () => _Shell(title: l.hadithOfDay, icon: Icons.auto_stories_outlined, child: const _Spinner()),
          error: (_, _) => _Shell(
            title: l.hadithOfDay,
            icon: Icons.auto_stories_outlined,
            child: _Retry(onRetry: () => ref.invalidate(hadithProvider)),
          ),
          data: (d) => HadithView(hadith: d.item, stale: d.fromPreviousDay),
        );
  }
}

class AyahView extends ConsumerWidget {
  const AyahView({super.key, required this.ayah, this.stale = false, this.title});
  final Ayah ayah;
  final bool stale;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    final locale = ref.watch(settingsProvider).locale;
    final fav = Favorite.ofAyah(ayah);
    ref.watch(favoritesProvider);
    final isFav = ref.read(favoritesProvider.notifier).contains(fav.id);
    return _Shell(
      title: title ?? l.verseOfDay,
      icon: Icons.menu_book_outlined,
      actions: [
        _FavButton(isFav: isFav, onTap: () => ref.read(favoritesProvider.notifier).toggle(fav)),
        IconButton(
          tooltip: l.share,
          icon: const Icon(Icons.share_outlined),
          onPressed: () => SharePlus.instance.share(ShareParams(text: ayahShareText(context, ayah, locale))),
        ),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (stale) _StaleNote(l.previousDayNotice),
        Text(ayah.arabic, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: arabicStyle(context, size: 24)),
        const SizedBox(height: 10),
        Text('“${ayah.translation}”',
            textAlign: TextAlign.center, style: tt.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.5)),
        const SizedBox(height: 14),
        Center(child: _RefChip(l.verseRef(surahName(locale, ayah), ayah.ayah))),
        const SizedBox(height: 8),
        Text(l.translationBy(ayah.translator), textAlign: TextAlign.center, style: tt.labelSmall),
      ]),
    );
  }
}

class HadithView extends ConsumerWidget {
  const HadithView({super.key, required this.hadith, this.stale = false, this.title});
  final Hadith hadith;
  final bool stale;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    final fav = Favorite.ofHadith(hadith);
    ref.watch(favoritesProvider);
    final isFav = ref.read(favoritesProvider.notifier).contains(fav.id);
    final sahih = hadith.collection == 'bukhari' || hadith.collection == 'muslim';
    return _Shell(
      title: title ?? l.hadithOfDay,
      icon: Icons.auto_stories_outlined,
      actions: [
        _FavButton(isFav: isFav, onTap: () => ref.read(favoritesProvider.notifier).toggle(fav)),
        IconButton(
          tooltip: l.share,
          icon: const Icon(Icons.share_outlined),
          onPressed: () => SharePlus.instance.share(ShareParams(text: hadithShareText(context, hadith))),
        ),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (stale) _StaleNote(l.previousDayNotice),
        if (hadith.arabic != null) ...[
          // Full isnad can be long; keep the card calm and let it expand on tap.
          _ExpandableArabic(text: hadith.arabic!),
          const SizedBox(height: 10),
        ],
        Text('“${hadith.text}”', style: tt.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.5)),
        const SizedBox(height: 14),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
          _RefChip('${collectionName(l, hadith.collection)}, ${l.hadithNumber(hadith.number)}'),
          if (hadith.grades.isNotEmpty)
            for (final g in hadith.grades.take(2)) _RefChip('${l.gradeLabel}: $g')
          else if (sahih)
            _RefChip(l.sahihCollection),
        ]),
        const SizedBox(height: 8),
        Text(l.hadithDataset, textAlign: TextAlign.center, style: tt.labelSmall),
      ]),
    );
  }
}

class _ExpandableArabic extends StatefulWidget {
  const _ExpandableArabic({required this.text});
  final String text;
  @override
  State<_ExpandableArabic> createState() => _ExpandableArabicState();
}

class _ExpandableArabicState extends State<_ExpandableArabic> {
  bool _open = false;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => setState(() => _open = !_open),
        borderRadius: BorderRadius.circular(8),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: Text(
            widget.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: _open ? null : 3,
            overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
            style: arabicStyle(context, size: 20),
          ),
        ),
      );
}

class _Shell extends StatelessWidget {
  const _Shell({required this.title, required this.icon, required this.child, this.actions = const []});
  final String title;
  final IconData icon;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 8, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            CircleAvatar(radius: 17, backgroundColor: cs.primaryContainer, child: Icon(icon, size: 18, color: cs.primary)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary)),
            ),
            ...actions,
          ]),
          const SizedBox(height: 8),
          Padding(padding: const EdgeInsets.only(right: 10), child: child),
        ]),
      ),
    );
  }
}

class _FavButton extends StatelessWidget {
  const _FavButton({required this.isFav, required this.onTap});
  final bool isFav;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: isFav ? context.l.unfavorite : context.l.favorite,
        onPressed: onTap,
        icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_border, color: isFav ? gold : null),
      );
}

class _RefChip extends StatelessWidget {
  const _RefChip(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(color: gold.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: Theme.of(context).textTheme.labelMedium, textAlign: TextAlign.center),
      );
}

class _StaleNote extends StatelessWidget {
  const _StaleNote(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          const Icon(Icons.cloud_off_outlined, size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
        ]),
      );
}

class _Spinner extends StatelessWidget {
  const _Spinner();
  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(children: [
          Text(context.l.contentError),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: onRetry, child: Text(context.l.retry)),
        ]),
      );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/decor.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../state/providers.dart';
import 'content_cards.dart';

class Book {
  final String title, author, description, source, url;
  final bool fullText; // true: legal online full text; false: encyclopedia article about the work
  final Color color;
  const Book(this.title, this.author, this.description, this.source, this.url, this.fullText, this.color);
}

/// Links only to official / legal sources. No files are bundled or downloaded.
const books = [
  Book("Kur'an-ı Kerim ve Meali", 'Diyanet İşleri Başkanlığı',
      "Kur'an-ı Kerim'in Arapça metni, Diyanet meali, tefsir ve dinleme imkânı.", 'Diyanet Kur\'an Platformu',
      'https://kuran.diyanet.gov.tr/', true, Color(0xFF145C46)),
  Book("Hadislerle İslam", 'Diyanet İşleri Başkanlığı',
      'Hadisleri konularına göre güncel bir dille açıklayan yedi ciltlik eser; resmî sitede ücretsiz okunur.',
      'Diyanet İşleri Başkanlığı', 'https://hadislerleislam.diyanet.gov.tr/', true, Color(0xFF7A5A2B)),
  Book("Riyâzü's-Sâlihîn", 'İmam Nevevî',
      'Günlük hayatta ihtiyaç duyulan âyet ve hadisleri bir araya getiren klasik derleme (Arapça/İngilizce).',
      'Sunnah.com', 'https://sunnah.com/riyadussalihin', true, Color(0xFF3E6B5A)),
  Book('Sahîh-i Buhârî', 'İmam Buhârî',
      "Kur'an'dan sonra en güvenilir kabul edilen sahih hadis külliyatı (Arapça/İngilizce).", 'Sunnah.com',
      'https://sunnah.com/bukhari', true, Color(0xFF2F4F6B)),
  Book('Sahîh-i Müslim', 'İmam Müslim', 'Sahih hadislerden oluşan, Buhârî ile birlikte en muteber iki eserden biri.',
      'Sunnah.com', 'https://sunnah.com/muslim', true, Color(0xFF5B3F62)),
  Book("İhyâu Ulûmi'd-Dîn", 'İmam Gazâlî', 'Ahlak, ibadet ve tasavvufu ele alan klasik eser hakkında kapsamlı madde.',
      'TDV İslâm Ansiklopedisi', 'https://islamansiklopedisi.org.tr/ihyau-ulumid-din', false, Color(0xFF6B4A2F)),
  Book('İlmihal', 'TDV İslâm Ansiklopedisi', 'Temel dinî bilgileri içeren ilmihal geleneği ve eserleri hakkında madde.',
      'TDV İslâm Ansiklopedisi', 'https://islamansiklopedisi.org.tr/ilmihal', false, Color(0xFF4A6B3E)),
  Book('Peygamberimizin Hayatı – Siyer', 'Prof. Dr. Mustafa Fayda ve diğerleri',
      'Hz. Muhammed (s.a.s.)\'in hayatını kaynaklarıyla anlatan kapsamlı ansiklopedi maddesi.',
      'TDV İslâm Ansiklopedisi', 'https://islamansiklopedisi.org.tr/muhammed', false, Color(0xFF8A6D3B)),
];

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final favCount = ref.watch(favoritesProvider).length;
    return Scaffold(
      appBar: AppBar(title: Text(l.navLibrary, style: const TextStyle(fontWeight: FontWeight.w600))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Text(l.librarySubtitle, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            leading: const Icon(Icons.bookmark, color: gold),
            title: Text(l.favorites, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text('$favCount'), const Icon(Icons.chevron_right)]),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritesScreen())),
          ),
        ),
        const SizedBox(height: 12),
        for (final b in books) Padding(padding: const EdgeInsets.only(bottom: 12), child: _BookCard(b)),
        Row(children: [
          const Icon(Icons.info_outline, size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(l.linkNote, style: Theme.of(context).textTheme.bodySmall)),
        ]),
      ]),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard(this.b);
  final Book b;

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(Uri.parse(b.url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.openFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Cover(b),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(b.title, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              Text(b.author, style: tt.bodySmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 6),
              Text(b.description, style: tt.bodySmall),
              const SizedBox(height: 6),
              Text('${b.source} · ${b.fullText ? l.fullText : l.encyclopedia}', style: tt.labelSmall),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () => _open(context),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: Text(l.reviewBook),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Generated cover (no third-party cover images -> no copyright issues).
class _Cover extends StatelessWidget {
  const _Cover(this.b);
  final Book b;
  @override
  Widget build(BuildContext context) => Container(
        width: 72,
        height: 104,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: b.color,
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(4), right: Radius.circular(10)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(2, 3))],
        ),
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: PatternPainter(gold.withValues(alpha: 0.25), cell: 24))),
          Positioned(left: 6, top: 0, bottom: 0, child: Container(width: 2, color: gold.withValues(alpha: 0.6))),
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
              child: Text(b.title,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: cream, fontSize: 10.5, fontWeight: FontWeight.w600, height: 1.2)),
            ),
          ),
        ]),
      );
}

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l.favorites)),
      body: favs.isEmpty
          ? Center(child: Text(context.l.noFavorites))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => favs[i].ayah != null
                  ? AyahView(ayah: favs[i].ayah!, title: context.l.verseRef(surahName(context.l.localeName, favs[i].ayah!), favs[i].ayah!.ayah))
                  : HadithView(hadith: favs[i].hadith!, title: collectionName(context.l, favs[i].hadith!.collection)),
            ),
    );
  }
}

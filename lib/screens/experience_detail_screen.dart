import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

/// Menampilkan seluruh field dari satu experience yang dipilih.
class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  /// Mengubah DateTime (UTC dari Django) ke tanggal lokal yang mudah dibaca.
  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return '-';
    return MaterialLocalizations.of(context).formatMediumDate(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar hanya ditampilkan kalau URL-nya tidak kosong.
            if (experience.thumbnailUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  experience.thumbnailUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 200,
                    child: Center(child: Icon(Icons.broken_image)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(experience.categoryDisplay)),
                Chip(
                  label: Text(experience.isOngoing ? 'Ongoing' : 'Completed'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Start: ${_formatDate(context, experience.startedAt)}'),
            const SizedBox(height: 8),
            Text('End: ${_formatDate(context, experience.endedAt)}'),
            const SizedBox(height: 8),
            Text('Stars: ${experience.starCount}'),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(experience.description),
          ],
        ),
      ),
    );
  }
}

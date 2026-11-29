import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _description = '';
  String _category = 'full-time';
  String _thumbnail = '';
  bool _isSubmitting = false;
  final _startDateKey = GlobalKey<FormFieldState<DateTime>>();
  final _endDateKey = GlobalKey<FormFieldState<DateTime>>();

  static const _categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  Widget _buildTextField({
    required String label,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        maxLines: maxLines,
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label tidak boleh kosong.';
          }
          if (maxLength != null && value.trim().runes.length > maxLength) {
            return '$label maksimal $maxLength karakter.';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDateField({
    required GlobalKey<FormFieldState<DateTime>> fieldKey,
    required String label,
    String? Function(DateTime?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FormField<DateTime>(
        key: fieldKey,
        validator: validator,
        builder: (field) {
          final date = field.value;

          return InkWell(
            onTap: () async {
              FocusScope.of(context).unfocus();
              final picked = await showDatePicker(
                context: context,
                initialDate: date ?? DateTime.now(),
                firstDate: DateTime(1),
                lastDate: DateTime(9999, 12, 31),
              );

              if (field.mounted && picked != null) {
                field.didChange(picked);
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.calendar_today),
                errorText: field.errorText,
                suffixIcon: date == null
                    ? null
                    : IconButton(
                        tooltip: 'Kosongkan tanggal',
                        icon: const Icon(Icons.clear),
                        onPressed: () => field.didChange(null),
                      ),
              ),
              child: Text(
                date == null
                    ? 'Pilih tanggal'
                    : MaterialLocalizations.of(context).formatShortDate(date),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _submit() async {
    // 1. Validasi form.
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    // 2. Pastikan user sudah login (kalau belum, buka LoginScreen).
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final token = context.read<AuthState>().token!;
    final newExperience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      // URL kosong dikirim sebagai null, bukan "" (URLField Django).
      thumbnail: _thumbnail.isEmpty ? null : _thumbnail,
      startedAt: _startDateKey.currentState?.value,
      endedAt: _endDateKey.currentState?.value,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      // 3. Kirim POST ke Django dengan token.
      final created = await context.read<ApiClient>().createExperience(
        newExperience,
        token: token,
      );
      if (!mounted) return;

      // 4. Berhasil (201 Created): konfirmasi + pilihan lanjut.
      final goToList = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Experience added successfully!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nama: ${created.title}'),
              Text('Kategori: ${created.categoryDisplay}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tambah Lagi'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Lihat Daftar'),
            ),
          ],
        ),
      );
      if (!mounted) return;

      if (goToList == true) {
        // Buka daftar yang baru (otomatis GET ulang, entri baru langsung muncul).
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ExperienceListScreen()),
        );
      } else {
        _formKey.currentState!.reset();
        setState(() {
          _title = '';
          _description = '';
          _category = 'full-time';
          _thumbnail = '';
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // 5a. Token tidak valid / sudah dihapus: hapus sesi, minta login ulang.
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please log in again.'),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        // 5b. Error lain (400 validasi, 403 bukan superuser, 500, dll).
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save experience (${e.statusCode}).'),
          ),
        );
      }
    } catch (e) {
      // Server mati / tidak ada koneksi.
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cannot connect to server: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Pengalaman'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField(
                  label: 'Nama Experience',
                  maxLength: 255,
                  onChanged: (value) => _title = value,
                ),
                _buildTextField(
                  label: 'Deskripsi Experience',
                  maxLines: 4,
                  onChanged: (value) => _description = value,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories.entries.map((entry) {
                      return DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _category = value);
                      }
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'URL Gambar Experience (opsional)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.url,
                    onChanged: (value) => _thumbnail = value.trim(),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      if (text.runes.length > 200) {
                        return 'URL gambar maksimal 200 karakter.';
                      }
                      final url = Uri.tryParse(text);
                      if (url == null ||
                          (url.scheme != 'http' && url.scheme != 'https') ||
                          url.host.isEmpty ||
                          RegExp(r'\s').hasMatch(text)) {
                        return 'Masukkan URL gambar yang valid.';
                      }
                      return null;
                    },
                  ),
                ),
                _buildDateField(
                  fieldKey: _startDateKey,
                  label: 'Tanggal Mulai (opsional)',
                ),
                _buildDateField(
                  fieldKey: _endDateKey,
                  label: 'Tanggal Selesai (opsional)',
                  validator: (endDate) {
                    final startDate = _startDateKey.currentState?.value;

                    if (startDate != null &&
                        endDate != null &&
                        endDate.isBefore(startDate)) {
                      return 'Tanggal selesai tidak boleh sebelum tanggal mulai.';
                    }

                    return null;
                  },
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

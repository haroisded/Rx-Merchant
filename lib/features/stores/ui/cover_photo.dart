import 'package:drift/drift.dart' show Uint8List;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/providers.dart';
import '../../../core/widgets/spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../setup/ui/form_kit.dart';
import 'store_switch.dart';

/// The open store's cover photo (Q11, Q17).
final storeImageProvider = StreamProvider.autoDispose<Uint8List?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.storeImage).watchSingleOrNull().map((row) => row?.image);
});

/// The Stores grid's cover photo, as the card shows it (16:9), with Take
/// Photo, Choose Photo and Remove Photo. Used by the wizard and Store
/// Profile.
class CoverPhotoField extends StatelessWidget {
  const CoverPhotoField({
    super.key,
    required this.image,
    required this.onChanged,
  });

  final Uint8List? image;
  final ValueChanged<Uint8List?> onChanged;

  /// JPEG, longest side 1024px: sharp on a tablet card, small in a backup.
  Future<void> _pick(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (file != null) onChanged(await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final image = this.image;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l.coverPhoto),
        if (image != null) ...[
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: StoreCover(name: '', image: image),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: () => _pick(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(l.takePhoto),
            ),
            OutlinedButton.icon(
              onPressed: () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_rounded),
              label: Text(l.choosePhoto),
            ),
            if (image != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                // D-119: a delete asks first.
                onPressed: () async {
                  if (await confirm(
                    context,
                    title: l.removePhoto,
                    body: l.removePhotoBody,
                    action: l.removePhoto,
                    destructive: true,
                  )) {
                    onChanged(null);
                  }
                },
                icon: const Icon(Icons.delete_rounded),
                label: Text(l.removePhoto),
              ),
          ],
        ),
      ],
    );
  }
}

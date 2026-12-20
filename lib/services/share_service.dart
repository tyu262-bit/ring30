import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/ringtone_item.dart';

/// Opens the system share sheet for an exported ringtone file.
///
/// On iOS the share sheet is how `.m4r` files reach GarageBand; on Android it
/// lets the user send the file to another app or device.
Future<void> shareRingtoneFile(BuildContext context, RingtoneItem item) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[
        XFile(item.filePath, mimeType: 'audio/mp4', name: item.fileName),
      ],
      subject: item.name,
      sharePositionOrigin: origin,
    ),
  );
}

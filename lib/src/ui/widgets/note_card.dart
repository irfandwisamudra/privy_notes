import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../data/models.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback? onTap;
  final VoidCallback? onArchiveToggle;
  final VoidCallback? onDelete;

  const NoteCard({
    super.key,
    required this.note,
    this.onTap,
    this.onArchiveToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dt = DateFormat('dd MMM yyyy, HH:mm').format(note.createdAt);
    final scheme = Theme.of(context).colorScheme;
    final accent = note.archived ? Colors.amber : scheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Slidable(
          key: ValueKey(note.id),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.50,
            children: [
              SlidableAction(
                flex: 1,
                onPressed: (_) => onArchiveToggle?.call(),
                backgroundColor: note.archived ? Colors.teal : Colors.amber,
                foregroundColor: Colors.white,
                icon: note.archived ? Icons.unarchive : Icons.archive,
                label: note.archived ? 'Pulihkan' : 'Arsipkan',
              ),
              SlidableAction(
                flex: 1,
                onPressed: (_) => onDelete?.call(),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: 'Hapus',
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            elevation: 2.5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: InkWell(
              onTap: onTap,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: accent, width: 4)),
                ),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (note.archived)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.amber.shade700, width: 0.6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.archive, size: 14, color: Colors.amber.shade800),
                                const SizedBox(width: 4),
                                Text('Arsip', style: TextStyle(fontSize: 12, color: Colors.amber.shade800)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(height: 1.35),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(dt, style: TextStyle(color: Colors.grey.shade700)),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

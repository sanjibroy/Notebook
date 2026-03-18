import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  String _fmt(DateTime dt) => DateFormat('dd MMM yy, HH:mm').format(dt);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2E2E4E), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _actionBtn(Icons.copy_outlined, Colors.grey, () {
                  Clipboard.setData(ClipboardData(text: note.content));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied!'), duration: Duration(seconds: 1)),
                  );
                }),
                _actionBtn(Icons.edit_outlined, const Color(0xFF7C3AED), onEdit),
                _actionBtn(Icons.delete_outline, Colors.redAccent, onDelete),
              ],
            ),
            const SizedBox(height: 6),
            SelectableText(
              note.content,
              style: const TextStyle(
                color: Color(0xFFCDD6F4),
                fontSize: 12,
                fontFamily: 'monospace',
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    note.tag,
                    style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 10),
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Created: ${_fmt(note.createdAt)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 9),
                    ),
                    if (note.updatedAt != note.createdAt)
                      Text(
                        'Modified: ${_fmt(note.updatedAt)}',
                        style: const TextStyle(color: Color(0xFF7C3AED), fontSize: 9),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

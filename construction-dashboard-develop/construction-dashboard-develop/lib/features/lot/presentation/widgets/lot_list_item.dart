import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/lot.dart';

class LotListItem extends StatelessWidget {
  final Lot lot;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAffectTasks;

  const LotListItem({
    Key? key,
    required this.lot,
    required this.onEdit,
    required this.onDelete,
    required this.onAffectTasks,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Text(
            lot.name.isNotEmpty ? lot.name[0].toUpperCase() : "L",
            style: TextStyle(
              color: Colors.blue.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          lot.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              lot.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),

          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.assignment_add),
              tooltip: 'affect_tasks'.tr,
              onPressed: onAffectTasks,
              color: Colors.green[700],
              iconSize: 22,
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'edit'.tr,
              onPressed: onEdit,
              color: Colors.blue[700],
              iconSize: 22,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'delete'.tr,
              onPressed: onDelete,
              color: Colors.red[700],
              iconSize: 22,
            ),
          ],
        ),
        children: [
          // Additional details section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(),
              if (lot.createdAt != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'created_at'.trParams({'date': lot.createdAt!}),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
              if (lot.updatedAt != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.update, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'updated_at'.trParams({'date': lot.updatedAt!}),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: onAffectTasks,
                    icon: const Icon(Icons.assignment_add),
                    label: Text('manage_tasks'.tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green[700],
                      side: BorderSide(color: Colors.green.shade300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit),
                    label: Text('edit'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

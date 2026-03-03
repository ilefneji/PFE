import 'package:flutter/material.dart';

import '../../../../config/app_colors.dart';
import '../../../../core/enums/enums.dart';

class TaskCard extends StatefulWidget {
  final String title;
  final DataStatus? state;

  const TaskCard({
    required this.title,
    required this.state,
    super.key,
  });

  @override
  _TaskCardState createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _isExpanded = true;
  DataStatus? selectedStatus;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          constraints: BoxConstraints(
            minHeight: _isExpanded ? 100 : 20, // Adjust based on content size
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(
              Radius.circular(8.0), // Example border radius
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitleContainer(),
                if (_isExpanded) ...[
                  const SizedBox(height: 8.0),
                  const Text(
                    'Document de référence',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primaryColor, // Example color
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildButton("Non traité", DataStatus.untreated),
                      _buildButton("Conforme", DataStatus.compliant),
                      _buildButton("Non conforme", DataStatus.nonCompliant),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  Widget _buildButton(String buttonText, DataStatus status) {
    final bool isSelected = widget.state == status;
    final Color color = isSelected ? _getColor(status) : Colors.grey;
    final Color bgColor = isSelected ? _getColor(status).withOpacity(0.2) : Colors.transparent;
    final Color borderColor = isSelected ? _getColor(status).withOpacity(0.9) : Colors.grey.withOpacity(0.1);

    return InkWell(
      onTap: () {
        setState(() {
          selectedStatus = isSelected ? null : status;
        });
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 2),
          borderRadius: BorderRadius.circular(16.0), // Example radius
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            buttonText,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Color _getColor(DataStatus status) {
    switch (status) {
      case DataStatus.untreated:
        return Colors.black;
      case DataStatus.compliant:
        return Colors.green;
      case DataStatus.nonCompliant:
        return Colors.red;
    }
  }

  Widget _buildTitleContainer() {
    String statusText;
    switch (widget.state) {
      case DataStatus.compliant:
        statusText = 'Conforme';
        break;
      case DataStatus.nonCompliant:
        statusText = 'Non conforme';
        break;
      case DataStatus.untreated:
        statusText = 'Non traité';
        break;
      case null:
        statusText = '';
        break;
    }

    return Container(
      height: 30,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(8.0)), // Example radius
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 6.0,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Text(
                statusText,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: Color(0xff71717A),
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            ),
          ],
        ),
      ),
    );
  }
}

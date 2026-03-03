import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class ColorPickerWidget extends StatefulWidget {
  final Function(String) onChange;

  const ColorPickerWidget({required this.onChange, super.key});

  @override
  _ColorPickerWidgetState createState() => _ColorPickerWidgetState();
}

class _ColorPickerWidgetState extends State<ColorPickerWidget> {
  late Color _selectedColor;

  final List<Color> _colorOptions = [
    AppColors.primaryColor,
    AppColors.lightBlue,
    AppColors.mediumBlue,
    AppColors.darkBlue,
    AppColors.baseGreen,
    AppColors.mediumGreen,
    AppColors.darkGreen,
    AppColors.lightYellow,
    AppColors.mediumYellow,
    AppColors.darkYellow,
    AppColors.lightRed,
    AppColors.mediumRed,
    AppColors.darkRed,
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = _colorOptions.first; // Set initial value to the first color in the list
  }

  @override
  Widget build(BuildContext context) => SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _colorOptions.length,
        itemBuilder: (context, index) => ColorOption(
            color: _colorOptions[index],
            onTap: () {
              setState(() {
                _selectedColor = _colorOptions[index];
              });
              if (widget.onChange != null) {
                widget.onChange(Helper.extractColorValue(_colorOptions[index].toString())!);
              }
            },
            isSelected: _colorOptions[index] == _selectedColor,
          ),
        separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 5),
      ),
    );
}

class ColorOption extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const ColorOption({required this.color, required this.onTap, super.key, this.isSelected = false});

  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      child: CircleAvatar(
        radius: 20,
        backgroundColor: color,
        foregroundColor: isSelected ? Colors.white : null,
        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 17,) : null,
      ),
    );
}

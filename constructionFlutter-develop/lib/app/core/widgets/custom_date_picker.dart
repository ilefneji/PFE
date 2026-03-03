import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:constructionflutter/app/config/app_images.dart';
import 'package:constructionflutter/app/config/app_raduis.dart';
import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

enum DateType {
  StartDate,
  EndDate,
}

class CustomDatePicker extends StatefulWidget {
  final DateTime? selectedDate;
  final void Function(DateTime) onDateChanged;
  final DateType dateType;
  final bool? disabled;

  const CustomDatePicker({
    super.key,
    this.selectedDate,
    required this.onDateChanged,
    required this.dateType,
    this.disabled = false,
  });

  @override
  _CustomDatePickerState createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late DateTime _selectedDate;
  late String _formattedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate ?? DateTime.now();
    _formattedDate = DateFormat('dd/MM/yyyy').format(_selectedDate);
  }

  @override
  Widget build(BuildContext context) => InkWell(
      onTap: widget.disabled ?? false
          ? null
          : () {
              Helper.openCalendarPicker(
                context,
                (selectedDate) {
                  setState(() {
                    _selectedDate = DateTime.parse(selectedDate.toString());
                    _formattedDate = DateFormat('dd/MM/yyyy').format(_selectedDate);
                  });
                  widget.onDateChanged(DateTime.parse(selectedDate.toString()));
                },
                date: _selectedDate,
              );
            },
      child: Container(
        height: 55,
        width: 150,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(
            Radius.circular(AppBorderRadius.medium),
          ),
          color: AppColors.greyCard,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.dateType == DateType.StartDate ? "Date début" : "Date fin",
                    style: AppTextStyles.dateStyle.copyWith(
                      fontSize: 14,
                    ),
                  ),

                  Text(
                    _formattedDate,
                    style: AppTextStyles.dateStyle.copyWith(
                      color: AppColors.grey700,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  )
                ],
              ),
              const Spacer(),
              SvgPicture.asset(AppImages.calendarIcon),
            ],
          ),
        ),
      ),
    );
}

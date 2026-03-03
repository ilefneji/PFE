import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class CustomCalendarWidget extends StatelessWidget {
  const CustomCalendarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      color: Colors.white,
      child: SfCalendar(
        view: CalendarView.month,
        todayHighlightColor: AppColors.primaryColor,
        backgroundColor: Colors.white,
        cellBorderColor: Colors.transparent,
        headerHeight: 0,
        appointmentTextStyle: AppTextStyles.bottomStyle.copyWith(fontSize: 10),
        monthViewSettings: const MonthViewSettings(
          appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
          dayFormat: 'EEE',
        ),
      ),
    );
  }
}

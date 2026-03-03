import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SpinKitWave(
          color: Colors.black,
          size: 20.0,
        ),
         const SizedBox(height: 8), // Adding some space between the spinner and text
        Text('Veuillez patienter...', // Corrected French text
            style: AppTextStyles.appBarStyle.copyWith(fontSize: 10, fontWeight: FontWeight.w300, color: Colors.black)),
      ],
    );
}

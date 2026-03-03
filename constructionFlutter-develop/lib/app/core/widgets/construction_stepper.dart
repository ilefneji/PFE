import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:stepper_a/stepper_a.dart';

import '../../config/config.dart';
import '../core.dart';

class CustomStepper extends StatelessWidget {
  final List<CustomStepWidget> steps;
  final VoidCallback? onFinish;
  final RxBool isLoading;
  // final String successMessage;
  // final String redirectRoute;
  // final RxBool isComplete;

  const CustomStepper({
    required this.steps,
    required this.isLoading,
    // required this.successMessage,
    // required this.redirectRoute,
    // required this.isComplete,
    super.key,
    this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final StepperAController stepperController = StepperAController();

   // return Obx(() {
      // if (isComplete.value) {
      //   return FinalStepWidget(
      //     title: successMessage,
      //     redirectRoute: redirectRoute,
      //   );
      // } else {
        return Material(
          color: Colors.white,
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
              child: StepperA(
                stepperAController: stepperController,
                stepperSize: Size.zero,
                stepHeight: 0,
                stepBorder: false,
                pageSwipe: false,
                padding: EdgeInsets.zero,
                previousButton: (int index) => StepperAButton(
                  width: 40,
                  height: 40,
                  onTap: (int currentIndex) {},
                  boxDecoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.all(Radius.circular(AppBorderRadius.small)),
                  ),
                  buttonWidget: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                ),
                forwardButton: (index) => StepperAButton(
                    onComplete: () {
                      // Check if this is the last step
                      if (index == steps.length - 1 && onFinish != null) {
                        // Validate form if only one step or the final step
                        if (steps[index].formKey?.currentState?.validate() ?? true) {
                          // Trigger onFinish if not loading
                          if (!isLoading.value) {
                            onFinish!();
                          }
                        } else {
                          // Form is not valid, do not trigger onFinish
                          return;
                        }
                      }
                    },
                    width: index == 0 ? MediaQuery.of(context).size.width - 12 : 250,
                  height: 40,
                  onTap: (int currentIndex) {
                    if (steps[index].formKey?.currentState!.validate() ?? false) {
                    } else {
                      stepperController.back(onTap: (i) {});
                    }
                  },
                  boxDecoration: const BoxDecoration(color: AppColors.primaryColor, borderRadius: BorderRadius.all(Radius.circular(AppBorderRadius.small))),
                  buttonWidget: Obx(
                    () => isLoading.value
                        ? _buildLoadingIndicator()
                        : const Text(
                            'Créer',
                            style: AppTextStyles.textStyleButton,
                          ),
                  ),
                ),
                step: const StepA(
                  currentStepColor: Colors.transparent,
                  completeStepColor: Colors.transparent,
                  inactiveStepColor: Colors.transparent,
                  margin: EdgeInsets.zero,
                ),
                stepperBodyWidget: steps,
              ),
            ),
          ),
        );
      }
 //   });
  //}

  Widget _buildLoadingIndicator() => Center(
        child: SpinKitFadingCircle(
          color: Colors.white,
          size: 20.0,
        ),
      );
}

// class FinalStepWidget extends StatelessWidget {
//   final String title;
//   final String redirectRoute;
//
//   const FinalStepWidget({
//     required this.title,
//     required this.redirectRoute,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) => Padding(
//         padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 8.0.h),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               title,
//               style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 18.sp),
//             ),
//             CustomButton(
//               title: LanguageGlobalVar.FINISH.tr,
//               width: MediaQuery.of(context).size.width,
//               onPressed: () {
//                 Get.toNamed(redirectRoute);
//               },
//             ),
//           ],
//         ),
//       );
// }

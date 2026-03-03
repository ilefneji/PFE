import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../data/models/planning.dart';
import '../../home.dart';

class AddPlanningWidget extends StatefulWidget {
  AddPlanningWidget({
    required this.plannings,
    required this.onTap, // Add this line

    super.key,
    this.id,
    this.isAnnexe = false,
  });

  final int? id;
  final bool isAnnexe;
  RxList<Planning> plannings;
  final Function(Planning) onTap; // Define the callback function signature

  @override
  AddPlanningWidgetState createState() => AddPlanningWidgetState();
}

class AddPlanningWidgetState extends State<AddPlanningWidget> {
  Planning? _selectedPlanning;

  @override
  Widget build(BuildContext context) => Obx(() {
    final filteredPlannings = widget.id == null ? widget.plannings.where((planning) => planning.parentId == null).toList() : widget.plannings.where((planning) => planning.parentId == widget.id).toList();

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.421),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            if (filteredPlannings.isNotEmpty)
               ListView.separated(
                  shrinkWrap: true,
                  itemCount: filteredPlannings.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final plan = filteredPlannings[index];
                    return widget.isAnnexe ? AnnexePlanTile(plan: plan,key: UniqueKey(),) : buildPlanTile(plan);
                  },
                ),
          ],
        ),
      ),
    );
  });

  Widget buildAddButton() => SizedBox(
    height: 30,
    width: MediaQuery.of(context).size.width - 32,
    child: DottedBorder(
      padding: const EdgeInsets.all(5),
      radius: const Radius.circular(AppBorderRadius.large),
      color: AppColors.primaryColor,
      child: InkWell(
        onTap: () {},
        child: const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add,
                size: 20,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 8),
              Text(
                'Ajouter',
                style: AppTextStyles.uploadText,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget buildPlanTile(Planning plan) => Obx(
        () => Container(
      height: 65,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: AppColors.greyCard,
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
      ),
      child: ListTile(
        onTap: () {
          Get.toNamed(
            AppRoutes.ADD_PLANNING,
            arguments: plan, // Pass the XFile object as arguments
          );
        },
        leading: Radio<Planning>(
          activeColor: AppColors.primaryColor,
          value: plan,
          groupValue: _selectedPlanning,
          onChanged: (value) {
            // Call the onTap callback and pass the selected planning and its children
            setState(() {
              _selectedPlanning = value;
            });
            widget.onTap(_selectedPlanning!);
          },
        ),
        title: Text(
          'Programme de base',
          style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
            fontSize: 14,
            color: AppColors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${widget.plannings.where((element) => element.parentId == plan.id).length} Annexes',
          style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
            fontSize: 12,
            color: AppColors.black,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.greyColor400,
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => Get.find<HomeController>().deletePlanning(plan.id!),
              child: const Icon(
                Icons.delete,
                size: 20,
                color: AppColors.greyColor400,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AnnexePlanTile extends StatefulWidget {
  final Planning plan;

  const AnnexePlanTile({super.key, required this.plan});

  @override
  _AnnexePlanTileState createState() => _AnnexePlanTileState();
}

class _AnnexePlanTileState extends State<AnnexePlanTile> {
  late bool isEditing;
  late TextEditingController textEditingController;

  @override
  void initState() {
    super.initState();
    isEditing = false;
    textEditingController = TextEditingController(text: widget.plan.name);
  }

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 45,
    width: MediaQuery.of(context).size.width,
    decoration: BoxDecoration(
      color: AppColors.greyCard,
      borderRadius: BorderRadius.circular(AppBorderRadius.medium),
    ),
    child: !isEditing
        ? ListTile(
      title: Text(
        widget.plan.name ?? '',
        style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
          fontSize: 14,
          color: AppColors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                isEditing = !isEditing;
                if (!isEditing) {
                  // Save action when editing is done
                  widget.plan.name = textEditingController.text;
                }
              });
            },
            child: const Icon(
              Icons.edit,
              size: 20,
              color: AppColors.greyColor400,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => Get.find<HomeController>().deletePlanning(widget.plan.id!),
            child: const Icon(
              Icons.delete,
              size: 20,
              color: AppColors.greyColor400,
            ),
          ),
        ],
      ),
    )
        : Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          Expanded(
            child: CustomInputField(
              backgroundColor: Colors.white,
              controller: textEditingController,
              hintText: '',
            ),
          ),
          const SizedBox(
            width: 5,
          ),
          GestureDetector(
            onTap: () => setState(
                  () {
                isEditing = !isEditing;
              },
            ),
            child: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.danger,
              ),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(
            width: 5,
          ),
          GestureDetector(
            onTap: () => {
              widget.plan.name = textEditingController.text,
              Get.find<HomeController>().updatePlanning(widget.plan, context),
              setState(
                    () {
                  isEditing = !isEditing;
                },
              ),
            },
            child: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.success,
              ),
              child: const Icon(
                Icons.done,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

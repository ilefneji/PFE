import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:get/get.dart';

import '../../config/config.dart';
import '../../features/home/home.dart';
import '../../features/login/data/models/user.dart';
import '../enums/enums.dart';
import '../helpers/helpers.dart';
import 'custom_avatar_widget.dart';

class AutoCompleteInput extends StatefulWidget {
  final List<User> users;
  final String? hintText;
  final IconData? icon;
  final ValueChanged<User>? onSelect;
  final TextEditingController? controller;
  final TextStyle hintStyle;
  final Color backgroundColor;
  final String? suffixText;
  final IconData? suffixIcon;
  final String? label;
  final double width;
  final double height;

  const AutoCompleteInput({
    required this.users,
    super.key,
    this.hintText,
    this.icon,
    this.onSelect,
    this.controller,
    this.hintStyle = AppTextStyles.inputTextStyle,
    this.backgroundColor = AppColors.whiteColor400,
    this.suffixText,
    this.suffixIcon,
    this.label,
    this.width = double.infinity,
    this.height = 40.0,
  });

  @override
  _AutocompleteInputState createState() => _AutocompleteInputState();
}

class _AutocompleteInputState extends State<AutoCompleteInput> {
  User? selectedOption;
  bool _isOptionFound = true;
  String mail = '';
  String fullName = '';
  late TextEditingController textEditingController;

  @override
  void initState() {
    super.initState();
    textEditingController = widget.controller ?? TextEditingController();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Text(
              widget.label!,
              style: AppTextStyles.inputTextStyle.copyWith(
                color: Colors.black,
              ),
            )
          else
            const SizedBox(),
          Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: const BorderRadius.all(Radius.circular(AppBorderRadius.small)),
            ),
            child: Autocomplete<User>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  setState(() {
                    selectedOption = null;
                    _isOptionFound = true;
                  });
                  return const Iterable<User>.empty();
                }
                
                final String searchText = textEditingValue.text.toLowerCase();
                final matches = widget.users.where((User option) {
                  final email = option.email?.toLowerCase() ?? '';
                  final firstname = option.firstname?.toLowerCase() ?? '';
                  final lastname = option.lastname?.toLowerCase() ?? '';
                  final fullname = '${option.firstname ?? ''} ${option.lastname ?? ''}'.toLowerCase();
                  
                  return email.contains(searchText) ||
                         firstname.contains(searchText) ||
                         lastname.contains(searchText) ||
                         fullname.contains(searchText);
                });
                
                setState(() {
                  mail = textEditingValue.text;
                  _isOptionFound = matches.isNotEmpty;
                });
                
                return matches;
              },
              onSelected: (User selection) {
                setState(() {
                  selectedOption = selection;
                  mail = selection.email ?? '';
                  textEditingController.text = selection.email ?? '';
                });
                if (widget.onSelect != null) {
                  widget.onSelect!(selection);
                }
                // The autocomplete dropdown will automatically close when an item is selected
                // Clear focus to dismiss keyboard
                FocusScope.of(context).unfocus();
              },
              fieldViewBuilder: (BuildContext context, TextEditingController controller, FocusNode focusNode, VoidCallback onFieldSubmitted) {
                textEditingController = controller;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: (value) {
                      setState(() {
                        mail = value;
                        if (value.isEmpty) {
                          selectedOption = null;
                          _isOptionFound = true;
                        }
                      });
                    },
                    decoration: InputDecoration(
                      hintText: widget.hintText ?? 'Rechercher par email ou nom',
                      hintStyle: widget.hintStyle.copyWith(color: Colors.grey.shade600, fontSize: 14),
                      border: InputBorder.none,
                      prefixIcon: selectedOption != null
                          ? Padding(
                              padding: const EdgeInsets.only(top: 7, left: 5, right: 0, bottom: 7),
                              child: CustomAvatar(
                                firstname: selectedOption?.firstname,
                                lastname: selectedOption?.lastname,
                                path: selectedOption?.image?.path,
                                radius: MediaQuery.of(context).size.width * .01,
                                textColor: AppColors.primaryColor,
                                borderColor: Colors.white,
                                isActive: selectedOption?.isActive ?? false,
                              ))
                          : null,
                    ),
                  ),
                );
              },
              optionsViewBuilder: (BuildContext context, AutocompleteOnSelected<User> onSelected, Iterable<User> options) => Material(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isOptionFound)
                      SizedBox(
                        height: 150,
                        child: ListView.separated(
                          itemCount: options.length,
                          itemBuilder: (BuildContext context, int index) {
                            final User option = options.elementAt(index);
                            return Container(
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.greyCard,
                                borderRadius: BorderRadius.circular(AppBorderRadius.small),
                              ),
                              child: ListTile(
                                leading: SizedBox(
                                    height: 40,
                                    width: 40,
                                    child: CustomAvatar(
                                      firstname: option.firstname,
                                      lastname: option.lastname,
                                      path: option.image?.path,
                                      radius: MediaQuery.of(context).size.width * .02,
                                      textColor: AppColors.primaryColor,
                                      borderColor: Colors.white,
                                      isActive: option.isActive ?? false,
                                    )),
                                title: Text('${option.firstname ?? ''} ${option.lastname ?? ''}'),
                                subtitle: Text(option.email ?? ''),
                                titleTextStyle: AppTextStyles.autoCompletStyle.copyWith(fontSize: 14),
                                subtitleTextStyle: AppTextStyles.autoCompletStyle.copyWith(fontSize: 12),
                                onTap: () {
                                  onSelected(option);
                                },
                              ),
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (!_isOptionFound && mail.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.greyCard,
                    borderRadius: BorderRadius.circular(AppBorderRadius.small),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Center(
                    child: Text(
                      'Utilisateur introuvable.',
                      style: AppTextStyles.stepWidgetStyle.copyWith(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.greyCard,
                    borderRadius: BorderRadius.circular(AppBorderRadius.small),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5.0),
                  child: ListTile(
                    leading: const AdvancedAvatar(
                      decoration: BoxDecoration(color: AppColors.primaryColor, shape: BoxShape.circle),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(
                      'Ajoutez un utilisateur',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: AppColors.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      mail, // Ensure mail is being passed here
                      style: AppTextStyles.stepWidgetStyle.copyWith(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w400),
                    ),
                    onTap: () async {
                      // Validate email format
                      if (mail.isNotEmpty) {
                        final bool isValidEmail = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(mail);
                        if (!isValidEmail) {
                          Helper.showSnackBar('Email invalide. Veuillez entrer un email valide.', context, SnackBarType.error);
                          return;
                        }
                      } else {
                        Helper.showSnackBar('Veuillez entrer un email.', context, SnackBarType.error);
                        return;
                      }

                      try {
                        await Get.find<UserController>().addUser(context, mail);
                        final newUser = Get.find<UserController>().user;
                        
                        if (newUser != null) {
                          setState(() {
                            selectedOption = newUser;
                            textEditingController.text = newUser.email ?? '';
                            _isOptionFound = true;
                          });

                            widget.onSelect!(newUser);

                        }
                        
                        FocusScope.of(context).requestFocus(FocusNode());
                      } catch (e) {
                        Helper.showSnackBar("Une erreur s'est produite lors de l'ajout de l'utilisateur.", context, SnackBarType.error);
                      }
                    },
                  ),
                ),
              ],
            ),
        ],
      );
}

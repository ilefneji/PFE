import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';

import '../../config/config.dart';
import '../../features/login/data/models/user.dart';
import '../core.dart';
class UserListWithCheckBox extends StatefulWidget {
  final List<User?> userList; // Full user list
  final List<User?> preSelectedUsers; // Pre-selected users
  final Function(List<User?>) onSelectionChanged; // Callback to return selected users

  const UserListWithCheckBox({
    required this.userList,
    required this.onSelectionChanged, this.preSelectedUsers = const [],
    super.key,
  });

  @override
  _UserListWithCheckBoxState createState() => _UserListWithCheckBoxState();
}

class _UserListWithCheckBoxState extends State<UserListWithCheckBox> {
  late List<User?> selectedUsers;
  late User? currentUser;

  @override
  void initState() {
    super.initState();

    currentUser = injector<HiveHelper>().getUser(); // Get the current user

    // Initialize selected users with pre-selected users and the current user
    selectedUsers = widget.preSelectedUsers.toList(); // Avoid modifying the original list
    if (currentUser != null && !selectedUsers.any((user) => user?.id == currentUser?.id)) {
      selectedUsers.add(currentUser);
    }
  }

  @override
  Widget build(BuildContext context) => ListView.separated(
    itemCount: widget.userList.length,
    itemBuilder: (context, index) {
      final user = widget.userList[index];
      return user != null ? _buildUserCard(user) : const SizedBox.shrink();
    },
    separatorBuilder: (BuildContext context, int index) => const SizedBox(
      height: 4,
    ),
  );

  Widget _buildUserCard(User user) => InkWell(
    onTap: () {
      setState(() {
        if (user.id == currentUser?.id) return; // Prevent deselection of current user

        if (selectedUsers.any((selectedUser) => selectedUser?.id == user.id)) {
          selectedUsers.removeWhere((selectedUser) => selectedUser?.id == user.id);
        } else {
          selectedUsers.add(user);
        }

        widget.onSelectionChanged(selectedUsers);
      });
    },
    child: Container(
      height: 60,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: AppColors.greyCard,
        borderRadius: BorderRadius.circular(AppBorderRadius.small),
      ),
      child: ListTile(
        minVerticalPadding: 0,
        minLeadingWidth: 10,
        horizontalTitleGap: 10,
        contentPadding: EdgeInsets.zero,
        leading: CustomCheckBox(
          value: selectedUsers.any((selectedUser) => selectedUser?.id == user.id), // Check if the user is selected
          onChanged: (value) {
            setState(() {
              if (user.id == currentUser?.id) return; // Prevent deselection of current user

              if (value ?? false) {
                selectedUsers.add(user);
              } else {
                selectedUsers.removeWhere((selectedUser) => selectedUser?.id == user.id);
              }

              widget.onSelectionChanged(selectedUsers);
            });
          },
        ),
        title: Align(
          alignment: const Alignment(-1.2, 0),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 2.0),
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: user.image?.path != null
                      ? CachedNetworkImage(
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 50,
                      backgroundImage: imageProvider,
                    ),
                    fit: BoxFit.cover,
                    imageUrl: '${BaseUrlConfig.getBaseUrl}/${user.image?.path ?? ''}',
                    placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 1),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  )
                      : AdvancedAvatar(
                    style: const TextStyle(fontSize: 13),
                    statusSize: 13,
                    size: 30,
                    name: '${user.firstname} ${user.lastname}',
                    decoration: const BoxDecoration(color: AppColors.primaryColor, shape: BoxShape.circle),
                  ),
                ),
              ),
              const SizedBox(width: 10), // Add spacing between image and name
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center, // Center vertically
                children: [
                  Text(
                    user.firstname ?? '',
                    style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    user.email ?? 'Propriétaire du projet',
                    style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}


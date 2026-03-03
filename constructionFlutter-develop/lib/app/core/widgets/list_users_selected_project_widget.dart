import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/config.dart';
import '../../features/login/data/models/user.dart';
import 'custom_avatar_widget.dart';

class UserListSelected extends StatefulWidget {
  final List<User?> userList;
  final Function(List<User?>) onSelectionChanged;

  const UserListSelected({
    required this.userList,
    required this.onSelectionChanged,
    super.key,
  });

  @override
  _UserListSelectedState createState() => _UserListSelectedState();
}

class _UserListSelectedState extends State<UserListSelected> {
  List<User> selectedUsers = [];

  @override
  Widget build(BuildContext context) => Obx(() => Expanded(
        child: ListView.separated(
          itemCount: widget.userList.length,
          itemBuilder: (context, index) {
            final user = widget.userList[index]!;
            return _buildUserCard(user);
          },
          separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 4),
        ),
      ));

  Widget _buildUserCard(User user) => InkWell(
        onTap: () {
          setState(() {
            if (selectedUsers.contains(user)) {
              selectedUsers.remove(user);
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
            title: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 2.0, left: 8),
                  child: SizedBox(
                      width: 40,
                      height: 40,
                      child: CustomAvatar(
                        firstname: user.firstname,
                        lastname: user.lastname,
                        path: user.image?.path,
                        radius: MediaQuery.of(context).size.width * .02,
                        textColor:   AppColors.primaryColor,
                        borderColor: Colors.white ,
                        isActive: user?.isActive ?? false,

                      )),
                ),
                const SizedBox(width: 8),
                Container(
                  width: MediaQuery.of(context).size.width * 0.50,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        (user.firstname?.isNotEmpty ?? false) && (user.lastname?.isNotEmpty ?? false) ? '${user.firstname} ${user.lastname}' : user.email ?? '',
                        style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          overflow: TextOverflow.visible,

                        ),
                      ),
                      Text(
                        user.function ?? 'Propriétaire du projet',
                        style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (user.isActive == false)
                  Container(
                    height: 24,
                    width: 70,
                    decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.4), borderRadius: BorderRadius.circular(5)),
                    child: const Center(
                        child: Text(
                      'En Attente',
                      style: TextStyle(
                        fontFamily: 'Helvetica',
                        color: AppColors.danger,
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                    )),
                  ),
                const SizedBox(
                  width: 20,
                ),
                _buildIconButtons(),
              ],
            ),
          ),
        ),
      );

  Widget _buildIconButtons() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          CupertinoButton(
            minSize: double.minPositive,
            padding: EdgeInsets.zero,
            child: const Icon(Icons.close, color: AppColors.greyColor400, size: 14),
            onPressed: () {},
          ),
          const SizedBox(
            width: 10,
          )
        ],
      );
}

/**
 *user.image?.path != null
    ? CachedNetworkImage(
    imageBuilder: (context, imageProvider) => CircleAvatar(
    radius: 50,
    backgroundImage: imageProvider,
    ),
    fit: BoxFit.cover,
    imageUrl: '${BaseUrlConfig.getBaseUrl}/${user.image?.path ?? ''}',
    placeholder: (context, url) => const CircularProgressIndicator(
    strokeWidth: 1,
    ),
    errorWidget: (context, url, error) => const Icon(Icons.error),
    )
    : AdvancedAvatar(
    decoration: BoxDecoration(
    boxShadow: [
    BoxShadow(
    color: Colors.grey.withOpacity(0.5),
    spreadRadius: 3,
    blurRadius: 4,
    offset: const Offset(0, 3),
    ),
    ],
    color: Colors.white,
    shape: BoxShape.circle,
    ),
    style: const TextStyle(fontSize: 14, color: AppColors.primaryColor),
    statusSize: 4,
    name: '${user.firstname} ${user.lastname}',
    ),
 */

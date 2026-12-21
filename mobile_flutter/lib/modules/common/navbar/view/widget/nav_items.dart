import 'package:flutter/widgets.dart';
import 'package:lingua_play/core/constants/app_icons.dart';

import 'package:lingua_play/core/constants/app_strings.dart';

typedef NavItem = ({IconData icon, IconData active, String label});

/// The four main tabs, shared by the bottom bar and the side rail.
const List<NavItem> navItems = [
  (
    icon: AppIcons.bookOpenText,
    active: AppIcons.bookOpenTextFill,
    label: AppStrings.navRead,
  ),
  (
    icon: AppIcons.monitorPlay,
    active: AppIcons.monitorPlayFill,
    label: AppStrings.navWatch,
  ),
  (
    icon: AppIcons.exam,
    active: AppIcons.examFill,
    label: AppStrings.navTests,
  ),
  (
    icon: AppIcons.userCircle,
    active: AppIcons.userCircleFill,
    label: AppStrings.navProfile,
  ),
];

/// The profile tab shows how many words are due for review.
const int profileTab = 3;

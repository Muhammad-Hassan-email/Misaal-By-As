// import 'package:flutter/material.dart';
// import 'package:misaalbyas/data/model/menu_model.dart';

// class TopMenuBar extends StatelessWidget {
//   final List<MenuItemModel> menuItems;

//   const TopMenuBar({super.key, required this.menuItems});

//   @override
//   Widget build(BuildContext context) {
//     final Map<int, List<MenuItemModel>> hierarchy = _buildMenuHierarchy(menuItems);
//     final List<MenuItemModel> topLevelItems = hierarchy[0] ?? [];

//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children: topLevelItems.map((item) {
//           final children = hierarchy[item.id];
//           final hasChildren = children != null && children.isNotEmpty;

//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             child: hasChildren
//                 ? PopupMenuButton<MenuItemModel>(
//                     child: Text(item.title, style: TextStyle(fontSize: 16)),
//                     onSelected: (subItem) {
//                       _navigateToUrl(context, subItem.url);
//                     },
//                     itemBuilder: (context) => children
//                         .map((subItem) => PopupMenuItem<MenuItemModel>(
//                               value: subItem,
//                               child: Text(subItem.title),
//                             ))
//                         .toList(),
//                   )
//                 : GestureDetector(
//                     onTap: () => _navigateToUrl(context, item.url),
//                     child: Text(item.title, style: TextStyle(fontSize: 16)),
//                   ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   /// 🔹 Step 2: Build parent-child hierarchy from flat list
//   Map<int, List<MenuItemModel>> _buildMenuHierarchy(List<MenuItemModel> items) {
//     Map<int, List<MenuItemModel>> childrenMap = {};
//     for (var item in items) {
//       childrenMap.putIfAbsent(item.parent, () => []).add(item);
//     }
//     return childrenMap;
//   }

//   void _navigateToUrl(BuildContext context, String url) {
//     // Use url_launcher or navigation logic here
//     print('Navigating to: $url');
//   }
// }

// import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:misaalbyas/data/model/menu_model.dart';

class HorizontalMenuBar extends StatelessWidget {
  final List<MenuItemModel> menuItems;
  final Function(MenuItemModel item)? onItemTap;
  final MenuItemModel? selectedItem;

  const HorizontalMenuBar({
    super.key,
    required this.menuItems,
    this.onItemTap,
    this.selectedItem,
  });

  @override
  Widget build(BuildContext context) {
    if (menuItems.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: menuItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = menuItems[index];
          final isSelected = selectedItem?.objectId == item.objectId;

          return GestureDetector(
            onTap: () => onItemTap?.call(item),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.black : Colors.grey[300]!,
                ),
              ),
              child: Text(
                item.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:misaalbyas/data/model/menu_model.dart';

// class HorizontalMenuBar extends StatelessWidget {
//   final List<MenuItemModel> menuItems;
//   final Function(MenuItemModel item)? onItemTap;

//   const HorizontalMenuBar({
//     super.key,
//     required this.menuItems,
//     this.onItemTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (menuItems.isEmpty) return const SizedBox.shrink();

//     return Container(
//       height: 44,
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         itemCount: menuItems.length,
//         separatorBuilder: (_, __) => const SizedBox(width: 10),
//         itemBuilder: (context, index) {
//           final item = menuItems[index];
//           return GestureDetector(
//             onTap: () => onItemTap?.call(item),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//               decoration: BoxDecoration(
//                 color: Colors.grey[200],
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: Colors.grey[400]!),
//               ),
//               child: Text(
//                 item.title,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.black87,
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(20),
    child: Text(
      'Учебный проект. Данные: dummyjson.com',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.muted, fontSize: 13),
    ),
  );
}

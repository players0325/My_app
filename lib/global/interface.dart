import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/global/global.dart';

//Drawer
class PageDrawer extends StatelessWidget {
  const PageDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    return pageDrawer(context);
  }
}

//Setting Sheet
// Setting Sheet
class SettingSheet extends StatelessWidget {
  const SettingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    // 💡 透過 Provider 從當前 context 動態取得 AccountData 實例
    final accountData = Provider.of<AccountData>(context, listen: false);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: settingSheetBody(context, accountData),
      ),
    );
  }
}

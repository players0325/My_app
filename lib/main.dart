import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_app/global/global.dart';
import 'package:my_app/global/pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  // 💡 2. 初始化 Hive (保留你原本的全域變數初始化)
  await accountData.initHive();

  // 💡 3. 使用 ChangeNotifierProvider 包裹 MyApp，讓全程式都能拿到 accountData
  runApp(
    ChangeNotifierProvider.value(
      value: accountData, // 將全域的 accountData 提供給整棵 Widget 樹
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,

      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        Locale('zh', 'TW'),
        Locale('en', 'US'),
      ],
      locale: Locale('zh', 'TW'),

      home: BookkeepingPage(),
    );
  }
}

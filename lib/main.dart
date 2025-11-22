import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:shivathuli/Bottom_navigation.dart';
import 'package:shivathuli/splash_screen.dart';
import 'services/my_audio_handler.dart';
import 'package:provider/provider.dart';
import 'package:shivathuli/services/FontSizeProvider.dart';
const Color primaryColor = Color(0xFFF47C20);
const Color backgroundColor = Color(0xFFFEF6F0);
void main() async {
WidgetsFlutterBinding.ensureInitialized();
SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
statusBarColor: primaryColor,
statusBarIconBrightness: Brightness.light,
));
final audioHandler = await AudioService.init(
builder: () => MyAudioHandler(),
config: const AudioServiceConfig(
androidNotificationChannelId: 'com.horizontamil.shivathuli.channel.audio',
androidNotificationChannelName: 'Shivathuli playback',
androidNotificationOngoing: true,
),
);
runApp(
ChangeNotifierProvider(
create: (_) => FontSizeProvider(),
child: MyApp(audioHandler: audioHandler),
),
);
}
class MyApp extends StatelessWidget {
final MyAudioHandler audioHandler;
const MyApp({super.key, required this.audioHandler});
@override
Widget build(BuildContext context) {

final textScale = context.watch<FontSizeProvider>().textScale;

return MaterialApp(
  title: 'Shivathuli',
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    fontFamily: 'Dheeran',
    primaryColor: primaryColor,
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      elevation: 0,
      foregroundColor: Colors.white,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    colorScheme: ColorScheme.fromSwatch().copyWith(
      primary: primaryColor,
      secondary: primaryColor,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: primaryColor,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
    ),
  ),
  builder: (context, child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: textScale),
      child: child!,
    );
  },
  // ✅ 2. Change the home to be the SplashScreen
  home: SplashScreen(audioHandler: audioHandler),
);
}
}
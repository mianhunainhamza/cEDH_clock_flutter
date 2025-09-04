import 'package:cedh_chess_timer/screens/host_game_screen.dart';
import 'package:cedh_chess_timer/screens/join_game_screen.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import '../screens/game_play_screen.dart';
import '../screens/main_screen.dart';
import '../screens/game_lobby_screen.dart';

class AppRoutes {
  static const main = '/';
  static const lobby = '/lobby';
  static const gameplay = '/gameplay';
  static const host = '/host';
  static const join = '/join';

  static final pages = [
    GetPage(
      name: main,
      page: () => const MainScreen(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: host,
      page: () => const HostGameScreen(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: join,
      page: () => const JoinGameScreen(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.lobby,
      page: () => const GameLobbyScreen(),
      transition: Transition.cupertino,
      binding: BindingsBuilder(() {
        Get.put(GameController());
      }),
    ),
    GetPage(
      name: gameplay,
      page: () => const GameplayScreen(),
      transition: Transition.cupertino,
    ),
  ];
}

import 'package:flutter/material.dart';
import '../pages/splash_screen.dart';
import '../pages/login_screen.dart';
import '../pages/signup_screen.dart';
import '../pages/home_screen.dart';
import '../pages/library_screen.dart';
import '../pages/create_quiz_screen.dart';
import '../pages/quiz_builder_screen.dart';
import '../pages/launch_quiz_screen.dart';
import '../pages/quiz_launched_screen.dart';
import '../pages/space_race_screen.dart';
import '../pages/exit_ticket_screen.dart';
import '../pages/reports_screen.dart';
import '../pages/profile_screen.dart';
import '../pages/student_join_screen.dart';
import '../pages/student_quiz_screen.dart';
import '../pages/live_chat_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String library = '/library';
  static const String createQuiz = '/create-quiz';
  static const String quizBuilder = '/quiz-builder';
  static const String launchQuiz = '/launch-quiz';
  static const String quizLaunched = '/quiz-launched';
  static const String spaceRace = '/space-race';
  static const String exitTicket = '/exit-ticket';
  static const String reports = '/reports';
  static const String profile = '/profile';
  static const String studentJoin = '/student-join';
  static const String studentQuiz = '/student-quiz';
  static const String liveChat = '/live-chat';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fadeRoute(const SplashScreen(), settings);
      case login:
        return _slideRoute(const LoginScreen(), settings);
      case signup:
        return _slideRoute(const SignupScreen(), settings);
      case home:
        return _fadeRoute(const HomeScreen(), settings);
      case library:
        return _slideRoute(const LibraryScreen(), settings);
      case createQuiz:
        return _slideRoute(const CreateQuizScreen(), settings);
      case quizBuilder:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(QuizBuilderScreen(args: args ?? {}), settings);
      case launchQuiz:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(LaunchQuizScreen(args: args ?? {}), settings);
      case quizLaunched:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(QuizLaunchedScreen(args: args ?? {}), settings);
      case spaceRace:
        return _slideRoute(const SpaceRaceScreen(), settings);
      case exitTicket:
        return _slideRoute(const ExitTicketScreen(), settings);
      case reports:
        return _slideRoute(const ReportsScreen(), settings);
      case profile:
        return _slideRoute(const ProfileScreen(), settings);
      case studentJoin:
        return _slideRoute(const StudentJoinScreen(), settings);
      case studentQuiz:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(StudentQuizScreen(args: args ?? {}), settings);
      case liveChat:
        return _slideRoute(const LiveChatScreen(), settings);
      default:
        return _fadeRoute(const SplashScreen(), settings);
    }
  }

  static PageRoute _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRoute _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: Curves.easeInOut),
        );
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

abstract final class Routes {
  static const String home = '/';
  static const String instruments = '/instruments';
  static const String transactions = '/transactions';
  static const String chart = '/chart';

  static String instrument(String symbol) => '$instruments/$symbol';
}

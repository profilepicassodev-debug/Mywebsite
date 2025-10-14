import 'package:flutter/foundation.dart';

class SystemConfigProvider extends ChangeNotifier {
  String whatsappTemplate = 'Hi {name}, your payment is due on {date}.';
  String spiviDeepLink = 'spivi://open';
  int absenteeDays = 3;

  void updateWhatsappTemplate(String v) {
    whatsappTemplate = v;
    notifyListeners();
  }

  void updateSpiviLink(String v) {
    spiviDeepLink = v;
    notifyListeners();
  }

  void updateAbsenteeDays(int v) {
    absenteeDays = v;
    notifyListeners();
  }
}



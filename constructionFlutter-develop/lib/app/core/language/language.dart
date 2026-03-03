import 'package:get/get.dart';

import 'en_language.dart';
import 'fr_language.dart';
class Languages extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'fr_FR': FRLanguage().frLanguage,
    'en_US': EnLanguage().enLanguage,
  };
}
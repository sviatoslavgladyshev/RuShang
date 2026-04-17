import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:expandly/core/http_json.dart';

class TranslationService {
  static String? _googleApiKey;
  static final Map<String, String> _translationCache = {};

  static void setApiKey(String apiKey) {
    _googleApiKey = apiKey;
  }

  static void clearCache() {
    _translationCache.clear();
  }

  static String _generateCacheKey(String text, String targetLanguage) {
    return '${text}_$targetLanguage';
  }

  static String detectSourceLanguage(String text) {
    if (text.isEmpty) return 'en';

    int chineseChars = 0;
    int russianChars = 0;
    int latinChars = 0;

    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);

      if ((code >= 0x4E00 && code <= 0x9FFF) ||
          (code >= 0x3400 && code <= 0x4DBF) ||
          (code >= 0x20000 && code <= 0x2A6DF)) {
        chineseChars++;
      } else if ((code >= 0x0400 && code <= 0x04FF) ||
          (code >= 0x0500 && code <= 0x052F)) {
        russianChars++;
      } else if ((code >= 0x0041 && code <= 0x005A) ||
          (code >= 0x0061 && code <= 0x007A)) {
        latinChars++;
      }
    }

    if (chineseChars > russianChars && chineseChars > latinChars) {
      return 'zh';
    } else if (russianChars > chineseChars && russianChars > latinChars) {
      return 'ru';
    }
    return 'en';
    }
    
  static Future<Map<String, String>> batchTranslate(
    List<String> texts,
    String targetLanguage, {
    String sourceLanguage = 'en',
  }) async {
    if (texts.isEmpty) return {};
    if (targetLanguage == 'en' || targetLanguage == sourceLanguage) {
      return Map.fromIterables(texts, texts);
    }

    final results = <String, String>{};
    final textsToTranslate = <String>[];
    
    for (final text in texts) {
      final cacheKey = _generateCacheKey(text, targetLanguage);
      if (_translationCache.containsKey(cacheKey)) {
        results[text] = _translationCache[cacheKey]!;
      } else {
        final localTranslation = _getLocalTranslation(text, targetLanguage);
        if (localTranslation != null) {
          results[text] = localTranslation;
          _translationCache[cacheKey] = localTranslation;
        } else {
          textsToTranslate.add(text);
    }
      }
    }

    if (textsToTranslate.isEmpty) {
      return results;
    }

    if (_googleApiKey != null && _googleApiKey!.isNotEmpty) {
      try {
        final apiResults = await _googleBatchTranslate(
          textsToTranslate,
          targetLanguage,
          sourceLanguage,
        );

        for (int i = 0; i < textsToTranslate.length; i++) {
          final original = textsToTranslate[i];
          final translated = apiResults[i];
          results[original] = translated;
          final cacheKey = _generateCacheKey(original, targetLanguage);
          _translationCache[cacheKey] = translated;
        }
        return results;
      } catch (_) {}
    }

    for (final text in textsToTranslate) {
      final localTranslation = _getLocalTranslation(text, targetLanguage);
      results[text] = localTranslation ?? text;
      if (localTranslation != null) {
        final cacheKey = _generateCacheKey(text, targetLanguage);
        _translationCache[cacheKey] = localTranslation;
      }
    }
    
    return results;
  }

  static Future<List<String>> _googleBatchTranslate(
    List<String> texts,
    String targetLanguage,
    String sourceLanguage,
  ) async {
    final url = Uri.parse(
      'https://translation.googleapis.com/language/translate/v2?key=$_googleApiKey',
    );

    final body = jsonEncode({
      'q': texts,
      'source': sourceLanguage,
      'target': targetLanguage,
      'format': 'text',
    });

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = HttpJson.decode(
        response.body,
        context: 'Google Translate API',
      );
      final translations = data['data']['translations'] as List;
      return translations.map((t) => t['translatedText'] as String).toList();
    } else {
      throw Exception('API error: ${response.statusCode}');
    }
  }
  
  static String translateCity(String cityName, String targetLanguage) {
    if (targetLanguage == 'en') return cityName;

    final cacheKey = _generateCacheKey(cityName, targetLanguage);
    if (_translationCache.containsKey(cacheKey)) {
      return _translationCache[cacheKey]!;
    }

    final translations = _cityTranslations[cityName];
    if (translations != null && translations.containsKey(targetLanguage)) {
      final result = translations[targetLanguage]!;
      _translationCache[cacheKey] = result;
    return result;
  }
  
    return cityName;
  }

  static String translateCountry(String countryName, String targetLanguage) {
    if (targetLanguage == 'en') return countryName;

    final cacheKey = _generateCacheKey(countryName, targetLanguage);
    if (_translationCache.containsKey(cacheKey)) {
      return _translationCache[cacheKey]!;
    }

    final translations = _countryTranslations[countryName];
    if (translations != null && translations.containsKey(targetLanguage)) {
      final result = translations[targetLanguage]!;
      _translationCache[cacheKey] = result;
      return result;
    }

    return countryName;
  }

  static String? _getLocalTranslation(String text, String targetLanguage) {
    final cityTranslation = _cityTranslations[text];
    if (cityTranslation != null &&
        cityTranslation.containsKey(targetLanguage)) {
      return cityTranslation[targetLanguage];
    }

    final countryTranslation = _countryTranslations[text];
    if (countryTranslation != null &&
        countryTranslation.containsKey(targetLanguage)) {
      return countryTranslation[targetLanguage];
    }

    return null;
  }

  static Future<String> translateWithProperNames(
    String text,
    String sourceLanguage,
    String targetLanguage, {
    List<String>? explicitProperNames,
  }) async {
    try {
      final cacheKey =
          '${text}_${sourceLanguage}_${targetLanguage}_${explicitProperNames?.join(',') ?? ''}';
      if (_translationCache.containsKey(cacheKey)) {
        return _translationCache[cacheKey]!;
      }

      final extracted =
          _extractProperNames(text, explicitProperNames: explicitProperNames);
      final textToTranslate = extracted['text']!;
      final placeholdersJson = extracted['placeholders']!;
      final placeholders = Map<String, String>.from(
        jsonDecode(placeholdersJson) as Map,
      );
      
      String translatedText;

      if (_googleApiKey != null && _googleApiKey!.isNotEmpty) {
        try {
          final results = await _googleBatchTranslate(
              [textToTranslate], targetLanguage, sourceLanguage);
          translatedText = results.first;
        } catch (_) {
          translatedText = await _myMemoryTranslate(
              textToTranslate, sourceLanguage, targetLanguage);
        }
      } else {
        translatedText = await _myMemoryTranslate(
            textToTranslate, sourceLanguage, targetLanguage);
      }

      final restored = _restoreProperNames(translatedText, placeholders);
      _translationCache[cacheKey] = restored;

      return restored;
    } catch (_) {
      return text;
    }
  }

  static Map<String, String> _extractProperNames(String text,
      {List<String>? explicitProperNames}) {
    final placeholders = <String, String>{};
    var processedText = text;
    var placeholderIndex = 0;

    if (explicitProperNames != null) {
      for (final name in explicitProperNames) {
        if (name.isNotEmpty && processedText.contains(name)) {
          final placeholder = '__PROPERNAME_${placeholderIndex}__';
          processedText = processedText.replaceAll(name, placeholder);
          placeholders[placeholder] = name;
          placeholderIndex++;
        }
      }
    }

    final properNounPattern =
        RegExp(r'\b[A-Z][a-zA-Z]*(?:\s+[A-Z][a-zA-Z]*)*\b');
    final matches = properNounPattern.allMatches(processedText).toList();

    for (var i = matches.length - 1; i >= 0; i--) {
      final match = matches[i];
      final name = match.group(0)!;

      if (_skipWords.contains(name) ||
          name.length <= 1 ||
          placeholders.values.contains(name)) {
        continue;
      }

      final placeholder = '__PROPERNAME_${placeholderIndex}__';
      processedText =
          processedText.replaceRange(match.start, match.end, placeholder);
      placeholders[placeholder] = name;
      placeholderIndex++;
    }

    return {
      'text': processedText,
      'placeholders': jsonEncode(placeholders),
    };
  }

  static String _restoreProperNames(
      String translatedText, Map<String, String> placeholders) {
    var result = translatedText;

    final sortedPlaceholders = placeholders.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    for (final entry in sortedPlaceholders) {
      final placeholder = entry.key;
      final originalName = entry.value;

      final variations = [
        placeholder,
        placeholder.replaceAll('__', '__ ').replaceAll('  ', ' ').trim(),
        placeholder.replaceAll('_', ' ').trim(),
        '__ ${placeholder.replaceAll('__', '').replaceAll('_', ' ').trim()} __',
        placeholder.replaceAll('__PROPERNAME_', '').replaceAll('__', ''),
      ];

      for (final variation in variations) {
        if (result.contains(variation)) {
          result = result.replaceAll(variation, originalName);
          break;
        }
      }

      final lowerResult = result.toLowerCase();
      final lowerPlaceholder = placeholder.toLowerCase();
      if (lowerResult.contains(lowerPlaceholder)) {
        final index = lowerResult.indexOf(lowerPlaceholder);
        result =
            result.replaceRange(index, index + placeholder.length, originalName);
      }
    }

    return result;
  }

  static Future<String> _myMemoryTranslate(
    String text,
    String sourceLanguage,
    String targetLanguage,
  ) async {
      final url = Uri.parse(
      'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$sourceLanguage|$targetLanguage',
      );
      
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = HttpJson.decode(
          response.body,
          context: 'MyMemory translate API',
        );
      final responseStatus = data['responseStatus'] as int?;

      if (responseStatus == 200 && data['responseData'] != null) {
        return data['responseData']['translatedText'] as String;
      } else {
        throw Exception('API error: status $responseStatus');
      }
    } else {
      throw Exception('HTTP error ${response.statusCode}');
      }
  }

  static Future<String> translateSimple(
    String text,
    String sourceLanguage,
    String targetLanguage,
  ) async {
    if (text.isEmpty) return text;
    if (sourceLanguage == targetLanguage) return text;

    final cacheKey = 'simple_${text}_${sourceLanguage}_$targetLanguage';
    if (_translationCache.containsKey(cacheKey)) {
      return _translationCache[cacheKey]!;
    }

    try {
      String translatedText;

      if (_googleApiKey != null && _googleApiKey!.isNotEmpty) {
        final results =
            await _googleBatchTranslate([text], targetLanguage, sourceLanguage);
        translatedText = results.first;
      } else {
        translatedText =
            await _myMemoryTranslate(text, sourceLanguage, targetLanguage);
      }

      _translationCache[cacheKey] = translatedText;
      return translatedText;
    } catch (_) {
      return text;
    }
  }

  static const Set<String> _skipWords = {
    'The', 'A', 'An', 'This', 'That', 'These', 'Those', 'It', 'Is', 'Are',
    'Was', 'Were', 'Be', 'Been', 'Being', 'Have', 'Has', 'Had', 'Do', 'Does',
    'Did', 'Will', 'Would', 'Could', 'Should', 'May', 'Might', 'Must', 'Shall',
    'Can', 'Need', 'Dare', 'Ought', 'Used', 'To', 'Of', 'In', 'For', 'On',
    'With', 'At', 'By', 'From', 'As', 'Into', 'Through', 'During', 'Before',
    'After', 'Above', 'Below', 'Between', 'Under', 'Again', 'Further', 'Then',
    'Once', 'Here', 'There', 'When', 'Where', 'Why', 'How', 'All', 'Each',
    'Few', 'More', 'Most', 'Other', 'Some', 'Such', 'No', 'Nor', 'Not', 'Only',
    'Own', 'Same', 'So', 'Than', 'Too', 'Very', 'Just', 'But', 'And', 'Or',
    'If', 'Because', 'Until', 'While', 'Although', 'Though', 'Since', 'Unless',
    'However', 'Therefore', 'Thus', 'Hence', 'Also', 'Besides', 'Moreover',
    'Furthermore', 'Meanwhile', 'Nevertheless', 'Nonetheless', 'Otherwise',
    'Instead', 'Accordingly', 'Consequently', 'Finally', 'Indeed', 'Certainly',
    'Definitely', 'Probably', 'Perhaps', 'Maybe', 'Possibly',
  };

  static const Map<String, Map<String, String>> _cityTranslations = {
    'Shanghai': {'zh': '上海', 'ru': 'Шанхай'},
    'Beijing': {'zh': '北京', 'ru': 'Пекин'},
    'Shenzhen': {'zh': '深圳', 'ru': 'Шэньчжэнь'},
    'Guangzhou': {'zh': '广州', 'ru': 'Гуанчжоу'},
    'Chengdu': {'zh': '成都', 'ru': 'Чэнду'},
    'Hangzhou': {'zh': '杭州', 'ru': 'Ханчжоу'},
    'Nanjing': {'zh': '南京', 'ru': 'Нанкин'},
    'Wuhan': {'zh': '武汉', 'ru': 'Ухань'},
    "Xi'an": {'zh': '西安', 'ru': 'Сиань'},
    'Tianjin': {'zh': '天津', 'ru': 'Тяньцзинь'},
    'Hong Kong': {'zh': '香港', 'ru': 'Гонконг'},
    'New York': {'zh': '纽约', 'ru': 'Нью-Йорк'},
    'Los Angeles': {'zh': '洛杉矶', 'ru': 'Лос-Анджелес'},
    'Chicago': {'zh': '芝加哥', 'ru': 'Чикаго'},
    'Houston': {'zh': '休斯顿', 'ru': 'Хьюстон'},
    'Phoenix': {'zh': '凤凰城', 'ru': 'Финикс'},
    'Philadelphia': {'zh': '费城', 'ru': 'Филадельфия'},
    'San Antonio': {'zh': '圣安东尼奥', 'ru': 'Сан-Антонио'},
    'San Diego': {'zh': '圣迭戈', 'ru': 'Сан-Диего'},
    'Dallas': {'zh': '达拉斯', 'ru': 'Даллас'},
    'San Jose': {'zh': '圣何塞', 'ru': 'Сан-Хосе'},
    'San Francisco': {'zh': '旧金山', 'ru': 'Сан-Франциско'},
    'Seattle': {'zh': '西雅图', 'ru': 'Сиэтл'},
    'Boston': {'zh': '波士顿', 'ru': 'Бостон'},
    'Miami': {'zh': '迈阿密', 'ru': 'Майами'},
    'Las Vegas': {'zh': '拉斯维加斯', 'ru': 'Лас-Вегас'},
    'London': {'zh': '伦敦', 'ru': 'Лондон'},
    'Manchester': {'zh': '曼彻斯特', 'ru': 'Манчестер'},
    'Birmingham': {'zh': '伯明翰', 'ru': 'Бирмингем'},
    'Glasgow': {'zh': '格拉斯哥', 'ru': 'Глазго'},
    'Liverpool': {'zh': '利物浦', 'ru': 'Ливерпуль'},
    'Leeds': {'zh': '利兹', 'ru': 'Лидс'},
    'Edinburgh': {'zh': '爱丁堡', 'ru': 'Эдинбург'},
    'Moscow': {'zh': '莫斯科', 'ru': 'Москва'},
    'Saint Petersburg': {'zh': '圣彼得堡', 'ru': 'Санкт-Петербург'},
    'Novosibirsk': {'zh': '新西伯利亚', 'ru': 'Новосибирск'},
    'Yekaterinburg': {'zh': '叶卡捷琳堡', 'ru': 'Екатеринбург'},
    'Kazan': {'zh': '喀山', 'ru': 'Казань'},
    'Nizhny Novgorod': {'zh': '下诺夫哥罗德', 'ru': 'Нижний Новгород'},
    'Cherepovets': {'zh': '切列波韦茨', 'ru': 'Череповец'},
    'Paris': {'zh': '巴黎', 'ru': 'Париж'},
    'Berlin': {'zh': '柏林', 'ru': 'Берлин'},
    'Madrid': {'zh': '马德里', 'ru': 'Мадрид'},
    'Rome': {'zh': '罗马', 'ru': 'Рим'},
    'Amsterdam': {'zh': '阿姆斯特丹', 'ru': 'Амстердам'},
    'Vienna': {'zh': '维也纳', 'ru': 'Вена'},
    'Brussels': {'zh': '布鲁塞尔', 'ru': 'Брюссель'},
    'Zurich': {'zh': '苏黎世', 'ru': 'Цюрих'},
    'Munich': {'zh': '慕尼黑', 'ru': 'Мюнхен'},
    'Barcelona': {'zh': '巴塞罗那', 'ru': 'Барселона'},
    'Milan': {'zh': '米兰', 'ru': 'Милан'},
    'Prague': {'zh': '布拉格', 'ru': 'Прага'},
    'Warsaw': {'zh': '华沙', 'ru': 'Варшава'},
    'Tokyo': {'zh': '东京', 'ru': 'Токио'},
    'Seoul': {'zh': '首尔', 'ru': 'Сеул'},
    'Singapore': {'zh': '新加坡', 'ru': 'Сингапур'},
    'Bangkok': {'zh': '曼谷', 'ru': 'Бангкок'},
    'Jakarta': {'zh': '雅加达', 'ru': 'Джакарта'},
    'Manila': {'zh': '马尼拉', 'ru': 'Манила'},
    'Ho Chi Minh City': {'zh': '胡志明市', 'ru': 'Хошимин'},
    'Kuala Lumpur': {'zh': '吉隆坡', 'ru': 'Куала-Лумпур'},
    'Mumbai': {'zh': '孟买', 'ru': 'Мумбаи'},
    'Delhi': {'zh': '德里', 'ru': 'Дели'},
    'Bangalore': {'zh': '班加罗尔', 'ru': 'Бангалор'},
    'Dubai': {'zh': '迪拜', 'ru': 'Дубай'},
    'Tel Aviv': {'zh': '特拉维夫', 'ru': 'Тель-Авив'},
    'Riyadh': {'zh': '利雅得', 'ru': 'Эр-Рияд'},
    'Sydney': {'zh': '悉尼', 'ru': 'Сидней'},
    'Melbourne': {'zh': '墨尔本', 'ru': 'Мельбурн'},
    'Auckland': {'zh': '奥克兰', 'ru': 'Окленд'},
    'São Paulo': {'zh': '圣保罗', 'ru': 'Сан-Паулу'},
    'Rio de Janeiro': {'zh': '里约热内卢', 'ru': 'Рио-де-Жанейро'},
    'Buenos Aires': {'zh': '布宜诺斯艾利斯', 'ru': 'Буэнос-Айрес'},
    'Lima': {'zh': '利马', 'ru': 'Лима'},
    'Bogotá': {'zh': '波哥大', 'ru': 'Богота'},
    'Mexico City': {'zh': '墨西哥城', 'ru': 'Мехико'},
    'Toronto': {'zh': '多伦多', 'ru': 'Торонто'},
    'Vancouver': {'zh': '温哥华', 'ru': 'Ванкувер'},
    'Cairo': {'zh': '开罗', 'ru': 'Каир'},
    'Lagos': {'zh': '拉各斯', 'ru': 'Лагос'},
    'Johannesburg': {'zh': '约翰内斯堡', 'ru': 'Йоханнесбург'},
    'Nairobi': {'zh': '内罗毕', 'ru': 'Найроби'},
    'Cape Town': {'zh': '开普敦', 'ru': 'Кейптаун'},
  };

  static const Map<String, Map<String, String>> _countryTranslations = {
    'China': {'zh': '中国', 'ru': 'Китай'},
    'United States': {'zh': '美国', 'ru': 'США'},
    'United Kingdom': {'zh': '英国', 'ru': 'Великобритания'},
    'Russia': {'zh': '俄罗斯', 'ru': 'Россия'},
    'France': {'zh': '法国', 'ru': 'Франция'},
    'Germany': {'zh': '德国', 'ru': 'Германия'},
    'Spain': {'zh': '西班牙', 'ru': 'Испания'},
    'Italy': {'zh': '意大利', 'ru': 'Италия'},
    'Netherlands': {'zh': '荷兰', 'ru': 'Нидерланды'},
    'Austria': {'zh': '奥地利', 'ru': 'Австрия'},
    'Belgium': {'zh': '比利时', 'ru': 'Бельгия'},
    'Switzerland': {'zh': '瑞士', 'ru': 'Швейцария'},
    'Japan': {'zh': '日本', 'ru': 'Япония'},
    'South Korea': {'zh': '韩国', 'ru': 'Южная Корея'},
    'Singapore': {'zh': '新加坡', 'ru': 'Сингапур'},
    'Thailand': {'zh': '泰国', 'ru': 'Таиланд'},
    'Indonesia': {'zh': '印度尼西亚', 'ru': 'Индонезия'},
    'Philippines': {'zh': '菲律宾', 'ru': 'Филиппины'},
    'Vietnam': {'zh': '越南', 'ru': 'Вьетнам'},
    'Malaysia': {'zh': '马来西亚', 'ru': 'Малайзия'},
    'India': {'zh': '印度', 'ru': 'Индия'},
    'United Arab Emirates': {'zh': '阿联酋', 'ru': 'ОАЭ'},
    'Saudi Arabia': {'zh': '沙特阿拉伯', 'ru': 'Саудовская Аравия'},
    'Israel': {'zh': '以色列', 'ru': 'Израиль'},
    'Australia': {'zh': '澳大利亚', 'ru': 'Австралия'},
    'New Zealand': {'zh': '新西兰', 'ru': 'Новая Зеландия'},
    'Brazil': {'zh': '巴西', 'ru': 'Бразилия'},
    'Argentina': {'zh': '阿根廷', 'ru': 'Аргентина'},
    'Peru': {'zh': '秘鲁', 'ru': 'Перу'},
    'Colombia': {'zh': '哥伦比亚', 'ru': 'Колумбия'},
    'Mexico': {'zh': '墨西哥', 'ru': 'Мексика'},
    'Canada': {'zh': '加拿大', 'ru': 'Канада'},
    'Egypt': {'zh': '埃及', 'ru': 'Египет'},
    'Nigeria': {'zh': '尼日利亚', 'ru': 'Нигерия'},
    'South Africa': {'zh': '南非', 'ru': 'ЮАР'},
    'Kenya': {'zh': '肯尼亚', 'ru': 'Кения'},
    'Czech Republic': {'zh': '捷克', 'ru': 'Чехия'},
    'Poland': {'zh': '波兰', 'ru': 'Польша'},
    'Portugal': {'zh': '葡萄牙', 'ru': 'Португалия'},
    'Greece': {'zh': '希腊', 'ru': 'Греция'},
    'Turkey': {'zh': '土耳其', 'ru': 'Турция'},
    'Sweden': {'zh': '瑞典', 'ru': 'Швеция'},
    'Norway': {'zh': '挪威', 'ru': 'Норвегия'},
    'Denmark': {'zh': '丹麦', 'ru': 'Дания'},
    'Finland': {'zh': '芬兰', 'ru': 'Финляндия'},
    'Ireland': {'zh': '爱尔兰', 'ru': 'Ирландия'},
  };
}

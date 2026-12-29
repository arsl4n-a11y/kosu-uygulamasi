import 'package:flutter/widgets.dart';

const _keys = 'app|start|pause|resume|finish|coffee|theme|language|system|sun|sounds|countdown|drop|badge|shutter|water|slow|km|stretch';

const _data = <String, String>{
  'en': 'Stride & Smile|Start|Pause|Resume|Finish|Buy the developer a coffee|Theme|Language|System|Sun mode|Test sounds|Countdown|Water drop|Badge|Shutter|Time for water, don\'t forget a few sips|Your pace is very high, slow down and steady your breath|You completed {n} kilometres|Time to stretch',
  'tr': 'Adım & Neşe|Başlat|Duraklat|Devam|Bitir|Geliştiriciye kahve ısmarla|Tema|Dil|Sistem|Güneş modu|Sesleri dene|Geri sayım|Su damlası|Rozet|Deklanşör|Su içme zamanı, birkaç yudum su içmeyi unutma|Tempon çok yükseldi, nefesini düzenlemek için biraz yavaşla|{n} kilometre tamamlandı|Esneme zamanı',
  'es': 'Paso y Sonrisa|Iniciar|Pausar|Seguir|Terminar|Invita un café al desarrollador|Tema|Idioma|Sistema|Modo sol|Probar sonidos|Cuenta atrás|Gota de agua|Insignia|Obturador|Hora de beber agua, toma unos sorbos|Vas muy rápido, baja el ritmo y controla la respiración|Has completado {n} kilómetros|Hora de estirar',
  'de': 'Schritt & Freude|Start|Pause|Weiter|Beenden|Spendiere dem Entwickler einen Kaffee|Design|Sprache|System|Sonnenmodus|Töne testen|Countdown|Wassertropfen|Abzeichen|Auslöser|Zeit zu trinken, nimm ein paar Schlucke|Dein Tempo ist sehr hoch, werde langsamer und atme ruhig|Du hast {n} Kilometer geschafft|Zeit zum Dehnen',
  'fr': 'Pas & Sourire|Démarrer|Pause|Reprendre|Terminer|Offrir un café au développeur|Thème|Langue|Système|Mode soleil|Tester les sons|Décompte|Goutte d\'eau|Badge|Obturateur|C\'est l\'heure de boire quelques gorgées d\'eau|Ton allure est très élevée, ralentis et reprends ton souffle|Tu as parcouru {n} kilomètres|C\'est l\'heure des étirements',
  'pt': 'Passo & Sorriso|Iniciar|Pausar|Retomar|Terminar|Pague um café ao desenvolvedor|Tema|Idioma|Sistema|Modo sol|Testar sons|Contagem|Gota d\'água|Medalha|Obturador|Hora de beber água, tome alguns goles|Seu ritmo está muito alto, desacelere e controle a respiração|Você completou {n} quilômetros|Hora de alongar',
  'ru': 'Шаг и радость|Старт|Пауза|Дальше|Финиш|Угостить разработчика кофе|Тема|Язык|Системный|Режим солнца|Проверить звуки|Отсчёт|Капля воды|Значок|Затвор|Пора попить воды, сделайте несколько глотков|Темп слишком высокий, сбавьте и выровняйте дыхание|Пройдено километров: {n}|Время растяжки',
  'ar': 'خطوة وبسمة|ابدأ|إيقاف مؤقت|استئناف|إنهاء|اشترِ قهوة للمطور|المظهر|اللغة|لغة النظام|وضع الشمس|تجربة الأصوات|العد التنازلي|قطرة ماء|شارة|صوت الكاميرا|حان وقت شرب الماء، خذ بضع رشفات|سرعتك عالية جدًا، تمهل ونظم تنفسك|المسافة المقطوعة بالكيلومتر: {n}|حان وقت التمدد',
  'hi': 'कदम और मुस्कान|शुरू करें|रोकें|जारी रखें|समाप्त|डेवलपर को कॉफ़ी पिलाएँ|थीम|भाषा|सिस्टम|धूप मोड|ध्वनि जाँचें|उलटी गिनती|पानी की बूँद|बैज|शटर|पानी पीने का समय, कुछ घूँट पीना न भूलें|आपकी गति बहुत तेज़ है, धीमे हों और साँस संभालें|आपने {n} किलोमीटर पूरे किए|स्ट्रेचिंग का समय',
  'zh': '步步欢笑|开始|暂停|继续|结束|请开发者喝咖啡|主题|语言|跟随系统|阳光模式|试听音效|倒计时|水滴|徽章|快门|该喝水了，别忘了喝几口|配速太快了，放慢一点，调整呼吸|你已完成{n}公里|该拉伸了',
  'ja': '歩いて笑顔|スタート|一時停止|再開|終了|開発者にコーヒーをおごる|テーマ|言語|システム|日差しモード|音を試す|カウントダウン|水滴|バッジ|シャッター|水分補給の時間です。少し水を飲みましょう|ペースが速すぎます。少し落として呼吸を整えましょう|{n}キロ達成しました|ストレッチの時間です',
  'ko': '걸음과 미소|시작|일시정지|계속|종료|개발자에게 커피 사주기|테마|언어|시스템|햇빛 모드|소리 테스트|카운트다운|물방울|배지|셔터|물 마실 시간이에요. 몇 모금 마셔요|페이스가 너무 빨라요. 천천히 호흡을 고르세요|{n}킬로미터를 완주했어요|스트레칭 시간이에요',
  'it': 'Passo e Sorriso|Avvia|Pausa|Riprendi|Termina|Offri un caffè allo sviluppatore|Tema|Lingua|Sistema|Modalità sole|Prova i suoni|Conto alla rovescia|Goccia d\'acqua|Distintivo|Otturatore|È ora di bere, non dimenticare qualche sorso|Il ritmo è molto alto, rallenta e regola il respiro|Hai completato {n} chilometri|È ora di fare stretching',
};

const languageNames = {
  'en': 'English', 'tr': 'Türkçe', 'es': 'Español', 'de': 'Deutsch', 'fr': 'Français',
  'pt': 'Português', 'ru': 'Русский', 'ar': 'العربية', 'hi': 'हिन्दी', 'zh': '简体中文',
  'ja': '日本語', 'ko': '한국어', 'it': 'Italiano',
};

// 'en' is first, so it is the fallback for unsupported phone languages.
final supportedLocales = [for (final c in _data.keys) Locale(c)];

bool translationsComplete() =>
    _data.values.every((v) => v.split('|').length == _keys.split('|').length);

String tr(String code, String key, {Object? n}) {
  final i = _keys.split('|').indexOf(key);
  final text = (_data[code] ?? _data['en']!).split('|')[i];
  return n == null ? text : text.replaceAll('{n}', '$n');
}

extension L10n on BuildContext {
  String t(String key, {Object? n}) =>
      tr(Localizations.localeOf(this).languageCode, key, n: n);
}

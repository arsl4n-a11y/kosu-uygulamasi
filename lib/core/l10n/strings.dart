import 'package:flutter/widgets.dart';

const _keys = 'app|start|pause|resume|finish|coffee|theme|language|system|sun|sounds|countdown|drop|badge|shutter|water|slow|km|stretch|distance|pace|autoPaused|vehicle|needGps|noVoice|report|shoe|save|replace|export|import|badFile|drunk|change|activeDays|drank';

const _data = <String, String>{
  'en': 'Stride & Smile|Start|Pause|Resume|Finish|Buy the developer a coffee|Theme|Language|System|Sun mode|Test sounds|Countdown|Water drop|Badge|Shutter|Quick water break! Take a few sips.|Easy there, slow down a little and breathe.|Great job, {n} kilometres done!|Let\'s stretch it out.|Distance|Pace|Auto-paused|Vehicle speed detected|Turn on location and allow access|Install this language\'s voice in your phone\'s text-to-speech settings|Weekly report|Shoe|Save|Time for new shoes|Back up|Restore|Invalid backup file|Water drunk|Vs last week|Active days|I drank',
  'tr': 'Adım & Neşe|Başlat|Duraklat|Devam|Bitir|Geliştiriciye kahve ısmarla|Tema|Dil|Sistem|Güneş modu|Sesleri dene|Geri sayım|Su damlası|Rozet|Deklanşör|Küçük bir su molası! Birkaç yudum iç.|Biraz yavaşla ve derin bir nefes al.|Harikasın, {n} kilometre tamam!|Hadi şimdi güzelce esneyelim.|Mesafe|Tempo|Otomatik duraklatıldı|Araç hızı algılandı|Konumu açıp izin verin|Telefonun metin okuma ayarından bu dilin ses paketini yükleyin|Haftalık karne|Ayakkabı|Kaydet|Ayakkabını yenileme zamanı|Yedekle|Geri yükle|Geçersiz yedek dosyası|İçilen su|Geçen haftaya göre|Aktif günler|İçtim',
  'es': 'Paso y Sonrisa|Iniciar|Pausar|Seguir|Terminar|Invita un café al desarrollador|Tema|Idioma|Sistema|Modo sol|Probar sonidos|Cuenta atrás|Gota de agua|Insignia|Obturador|¡Pausa de agua! Toma unos sorbos.|Tranquilo, baja un poco el ritmo y respira.|¡Genial, ya llevas {n} kilómetros!|Vamos a estirar.|Distancia|Ritmo|Pausa automática|Velocidad de vehículo detectada|Activa la ubicación y da permiso|Instala la voz de este idioma en los ajustes de texto a voz|Informe semanal|Zapatillas|Guardar|Toca cambiar de zapatillas|Exportar|Importar|Archivo no válido|Agua bebida|Vs. semana anterior|Días activos|Ya bebí',
  'de': 'Schritt & Freude|Start|Pause|Weiter|Beenden|Spendiere dem Entwickler einen Kaffee|Design|Sprache|System|Sonnenmodus|Töne testen|Countdown|Wassertropfen|Abzeichen|Auslöser|Kurze Trinkpause! Nimm ein paar Schlucke.|Ganz ruhig, etwas langsamer und tief atmen.|Super, {n} Kilometer geschafft!|Jetzt schön dehnen.|Distanz|Tempo|Automatisch pausiert|Fahrzeugtempo erkannt|Standort einschalten und erlauben|Installiere die Stimme dieser Sprache in den Sprachausgabe-Einstellungen|Wochenbericht|Schuh|Speichern|Zeit für neue Schuhe|Sichern|Wiederherstellen|Ungültige Datei|Getrunken|Zur Vorwoche|Aktive Tage|Getrunken!',
  'fr': 'Pas & Sourire|Démarrer|Pause|Reprendre|Terminer|Offrir un café au développeur|Thème|Langue|Système|Mode soleil|Tester les sons|Décompte|Goutte d\'eau|Badge|Obturateur|Petite pause : bois quelques gorgées.|Doucement, ralentis un peu et respire.|Bravo, {n} kilomètres au compteur !|Allez, on s\'étire.|Distance|Allure|Pause automatique|Vitesse de véhicule détectée|Active la localisation et autorise l\'accès|Installe la voix de cette langue dans la synthèse vocale|Bilan de la semaine|Chaussures|Enregistrer|Il faut changer de chaussures|Sauvegarder|Restaurer|Fichier non valide|Eau bue|Vs semaine passée|Jours actifs|J\'ai bu',
  'pt': 'Passo & Sorriso|Iniciar|Pausar|Retomar|Terminar|Pague um café ao desenvolvedor|Tema|Idioma|Sistema|Modo sol|Testar sons|Contagem|Gota d\'água|Medalha|Obturador|Pausa para a água! Tome uns goles.|Calma, diminua um pouco e respire.|Mandou bem, {n} quilômetros!|Vamos alongar.|Distância|Ritmo|Pausa automática|Velocidade de veículo detectada|Ative a localização e permita o acesso|Instale a voz deste idioma nas configurações de conversão de texto em voz|Resumo semanal|Tênis|Salvar|Hora de trocar o tênis|Exportar|Importar|Arquivo inválido|Água ingerida|Vs semana passada|Dias ativos|Bebi',
  'ru': 'Шаг и радость|Старт|Пауза|Дальше|Финиш|Угостить разработчика кофе|Тема|Язык|Системный|Режим солнца|Проверить звуки|Отсчёт|Капля воды|Значок|Затвор|Пора сделать пару глотков воды.|Чуть помедленнее, выровняйте дыхание.|Отлично! Километров позади: {n}.|А теперь потянемся.|Дистанция|Темп|Автопауза|Обнаружена скорость транспорта|Включите геолокацию и разрешите доступ|Установите голос этого языка в настройках синтеза речи|Итоги недели|Обувь|Сохранить|Пора сменить кроссовки|Экспорт|Импорт|Неверный файл|Выпито воды|К прошлой неделе|Активные дни|Выпито',
  'ja': '歩いて笑顔|スタート|一時停止|再開|終了|開発者にコーヒーをおごる|テーマ|言語|システム|日差しモード|音を試す|カウントダウン|水滴|バッジ|シャッター|水分補給しましょう。少し飲んでくださいね。|少しペースを落として、深呼吸しましょう。|いいですね、{n}キロ達成です！|ストレッチしましょう。|距離|ペース|自動一時停止|乗り物の速度を検出しました|位置情報をオンにして許可してください|音声合成の設定でこの言語の音声をインストールしてください|週間レポート|シューズ|保存|シューズの替え時です|バックアップ|復元|無効なファイルです|飲んだ水|先週比|活動日数|飲んだ',
  'ko': '걸음과 미소|시작|일시정지|계속|종료|개발자에게 커피 사주기|테마|언어|시스템|햇빛 모드|소리 테스트|카운트다운|물방울|배지|셔터|물 한 모금 마시고 가요.|조금 천천히, 숨을 고르세요.|잘했어요, {n}킬로미터 달성!|이제 스트레칭해요.|거리|페이스|자동 일시정지|차량 속도가 감지됐어요|위치를 켜고 권한을 허용하세요|TTS 설정에서 이 언어의 음성을 설치하세요|주간 리포트|러닝화|저장|러닝화를 바꿀 때예요|백업|복원|잘못된 파일이에요|마신 물|지난주 대비|활동일|마셨어요',
  'it': 'Passo e Sorriso|Avvia|Pausa|Riprendi|Termina|Offri un caffè allo sviluppatore|Tema|Lingua|Sistema|Modalità sole|Prova i suoni|Conto alla rovescia|Goccia d\'acqua|Distintivo|Otturatore|Pausa acqua! Bevi qualche sorso.|Con calma, rallenta un po\' e respira.|Grande, {n} chilometri fatti!|Ora un po\' di stretching.|Distanza|Passo|Pausa automatica|Rilevata velocità di un veicolo|Attiva la posizione e consenti l\'accesso|Installa la voce di questa lingua nelle impostazioni di sintesi vocale|Riepilogo settimanale|Scarpe|Salva|È ora di cambiare scarpe|Esporta|Importa|File non valido|Acqua bevuta|Rispetto a scorsa settimana|Giorni attivi|Ho bevuto',
};

const languageNames = {
  'en': 'English', 'tr': 'Türkçe', 'es': 'Español', 'de': 'Deutsch', 'fr': 'Français',
  'pt': 'Português', 'ru': 'Русский', 'ja': '日本語', 'ko': '한국어', 'it': 'Italiano',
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

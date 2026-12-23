import '../models/models.dart';

/// Local, offline content library for LUNARA V1 (English + Hindi).
/// Content is kept separate from UI code.
class ContentLibrary {
  static const String bgMidnight = 'assets/ui/backgrounds/midnight-dreamscape.svg';
  static const String bgForest = 'assets/ui/backgrounds/moonlit-forest.svg';
  static const String bgRain = 'assets/ui/backgrounds/gentle-rain.svg';
  static const String bgOcean = 'assets/ui/backgrounds/calm-ocean.svg';
  static const String bgMisty = 'assets/ui/backgrounds/misty-mountains.svg';
  static const String bgSunrise = 'assets/ui/backgrounds/sunrise-horizon.svg';

  static const String ambRain = 'assets/audio/rain.wav';
  static const String ambOcean = 'assets/audio/ocean.wav';
  static const String ambForest = 'assets/audio/forest.wav';

  static const String musicCalm = 'assets/audio/music_calm.wav';
  static const String musicNight = 'assets/audio/music_night.wav';
  static const String musicDawn = 'assets/audio/music_dawn.wav';

  static const List<({String id, String labelKey})> categories = [
    (id: 'all', labelKey: 'catAll'),
    (id: 'meditation', labelKey: 'catMeditation'),
    (id: 'mindfulness', labelKey: 'catMindfulness'),
    (id: 'breathing', labelKey: 'catBreathing'),
    (id: 'stress', labelKey: 'catStressRelief'),
    (id: 'relaxation', labelKey: 'catRelaxation'),
    (id: 'sleep', labelKey: 'catSleep'),
    (id: 'visualization', labelKey: 'catVisualization'),
    (id: 'manifestation', labelKey: 'catManifestation'),
    (id: 'affirmations', labelKey: 'catAffirmations'),
    (id: 'gratitude', labelKey: 'catGratitude'),
  ];

  static const List<MoodItem> moods = [
    MoodItem(id: 'happy', glyph: '✦', labelKey: 'moodHappy', category: 'gratitude'),
    MoodItem(id: 'calm', glyph: '◐', labelKey: 'moodCalm', category: 'mindfulness'),
    MoodItem(id: 'anxious', glyph: '〰', labelKey: 'moodAnxious', category: 'breathing'),
    MoodItem(id: 'low', glyph: '✧', labelKey: 'moodLow', category: 'gratitude'),
    MoodItem(id: 'stressed', glyph: '≈', labelKey: 'moodStressed', category: 'stress'),
    MoodItem(id: 'tired', glyph: '☾', labelKey: 'moodTired', category: 'sleep'),
  ];

  static const String defaultScript = '''[SOUND: rain]
[SPEED: slow]
Welcome to this quiet pause. Let your eyes rest softly.
[BREATHE: 4s]
Notice the weight of your hands, and allow your jaw to unclench.
[PAUSE: 10s]
Imagine a calm horizon at midnight, wide and unhurried.
[REPEAT: 2]
Breathe in stillness. Breathe out urgency.
[WAIT: 20s]
When you are ready, carry this quietness gently back into your evening.''';

  static const List<ContentSession> sessions = [
    ContentSession(
      id: 'midnight-lake-drift',
      titleEn: 'Midnight Lake Drift',
      titleHi: 'मध्यरात्रि झील विश्राम',
      descriptionEn: 'Release the weight of the day beside still waters under a quiet crescent moon.',
      descriptionHi: 'शांत अर्धचंद्र के नीचे स्थिर जल के पास दिन का भार छोड़ें।',
      category: 'sleep',
      durationMin: 14,
      background: bgMidnight,
      ambienceAsset: ambOcean,
      musicAsset: musicNight,
      ambienceEn: 'Quiet Lake & Night Breeze',
      ambienceHi: 'शांत झील और रात्रि हवा',
      tags: ['sleep', 'lake', 'night'],
      linesEn: [
        'Settle your shoulders away from your ears, and let the night hold you.',
        'Imagine a mirror-still lake reflecting distant starlight.',
        'With every slow exhale, allow unfinished thoughts to drift across the water.',
        'You have nowhere to be right now. The water is calm, and so are you.',
        'Let your breath become as soft as the space between two waves.',
        'Rest here, held by stillness under a wide and gentle sky.',
      ],
      linesHi: [
        'अपने कंधों को कानों से दूर करें, और रात को आपको सहारा देने दें।',
        'दूर तारों की चमक दिखाती शीशे जैसी शांत झील की कल्पना करें।',
        'हर धीमे साँस छोड़ने के साथ अधूरे विचारों को पानी पर बहने दें।',
        'अभी आपको कहीं जाने की ज़रूरत नहीं है। पानी शांत है, और आप भी।',
        'अपनी साँस को दो लहरों के बीच के अंतर जितनी कोमल होने दें।',
        'यहीं विश्राम करें, चौड़े और कोमल आकाश के नीचे शांति के सहारे।',
      ],
    ),
    ContentSession(
      id: 'moonlit-forest-grounding',
      titleEn: 'Moonlit Forest Grounding',
      titleHi: 'चाँदनी वन स्थिरता',
      descriptionEn: 'Anchor your awareness in slow breath and the steady quiet of ancient pines.',
      descriptionHi: 'धीमी साँस और प्राचीन देवदारों की स्थिर शांति में अपनी चेतना को स्थिर करें।',
      category: 'meditation',
      durationMin: 10,
      background: bgForest,
      ambienceAsset: ambForest,
      musicAsset: musicCalm,
      ambienceEn: 'Pine Canopy & Crickets',
      ambienceHi: 'देवदार की छाया और झींगुर',
      tags: ['forest', 'grounding', 'meditation'],
      linesEn: [
        'Notice the weight of your body supported beneath you.',
        'Breathe in cool night air; breathe out tension.',
        'Feel the earth steady beneath every part of you that touches it.',
        'Let the forest breathe with you, slow and unhurried.',
        'You are exactly where you need to be in this moment.',
      ],
      linesHi: [
        'अपने शरीर का भार महसूस करें, जो आपके नीचे सहारा बनकर है।',
        'ठंडी रात्री हवा अंदर लें; तनाव बाहर छोड़ें।',
        'जहाँ भी आप धरती से जुड़े हैं, वहाँ उसकी स्थिरता महसूस करें।',
        'वन को अपने साथ धीमे-धीमे साँस लेने दें।',
        'इस क्षण में आप ठीक वहीं हैं जहाँ होना चाहिए।',
      ],
    ),
    ContentSession(
      id: 'gentle-rain-release',
      titleEn: 'Gentle Rain Stress Release',
      titleHi: 'हल्की बारिश तनाव मुक्ति',
      descriptionEn: 'Wash away mental noise with rhythmic 4-6 breathing and soft rainfall.',
      descriptionHi: 'लयबद्ध 4-6 श्वास और कोमल वर्षा के साथ मन के शोर को बहा दें।',
      category: 'stress',
      durationMin: 4,
      background: bgRain,
      ambienceAsset: ambRain,
      musicAsset: musicCalm,
      ambienceEn: 'Soft Rooftop Rain',
      ambienceHi: 'छत पर हल्की वर्षा',
      tags: ['rain', 'stress', 'breathing'],
      linesEn: [
        'Listen to the steady rhythm of rain without needing to change anything.',
        'Inhale for four counts... and exhale gently for six.',
        'Let each drop carry a little tension away from your shoulders.',
        'You do not have to solve anything right now. Just breathe.',
      ],
      linesHi: [
        'बारिश की स्थिर लय सुनें, कुछ भी बदलने की ज़रूरत नहीं है।',
        'चार गिनती तक साँस अंदर लें... और छह तक कोमलता से छोड़ें।',
        'हर बूँद को कंधों का थोड़ा तनाव बहा ले जाने दें।',
        'अभी कुछ भी सुलझाने की ज़रूरत नहीं है। बस साँस लें।',
      ],
    ),
    ContentSession(
      id: 'calm-ocean-presence',
      titleEn: 'Calm Ocean Mindfulness',
      titleHi: 'शांत सागर सजगता',
      descriptionEn: 'Observe thoughts rise and dissolve like slow waves on an unhurried shore.',
      descriptionHi: 'विचारों को धीमी लहरों की तरह उठते और विलीन होते देखें।',
      category: 'mindfulness',
      durationMin: 12,
      background: bgOcean,
      ambienceAsset: ambOcean,
      musicAsset: musicNight,
      ambienceEn: 'Distant Horizon Waves',
      ambienceHi: 'दूर क्षितिज की लहरें',
      tags: ['ocean', 'mindfulness', 'waves'],
      linesEn: [
        'You do not need to stop the waves; simply watch them from the shore.',
        'Return softly to the sensation of your breath.',
        'Each thought arrives, and each thought passes. You remain.',
        'Let your attention rest on the far horizon, wide and open.',
        'There is nothing to fix. Only this breath, only this wave.',
      ],
      linesHi: [
        'लहरों को रोकने की ज़रूरत नहीं है; बस किनारे से उन्हें देखें।',
        'कोमलता से अपनी साँस की अनुभूति पर लौटें।',
        'हर विचार आता है और चला जाता है। आप बने रहते हैं।',
        'अपना ध्यान दूर के चौड़े और खुले क्षितिज पर रहने दें।',
        'कुछ ठीक करने की ज़रूरत नहीं। केवल यह साँस, केवल यह लहर।',
      ],
    ),
    ContentSession(
      id: 'misty-peaks-clarity',
      titleEn: 'Misty Peaks Clarity',
      titleHi: 'धुंधले शिखर स्पष्टता',
      descriptionEn: 'Step above daily urgency into wide, open mountain stillness.',
      descriptionHi: 'दिन की जल्दबाज़ी से ऊपर उठकर पहाड़ों की खुली शांति में जाएँ।',
      category: 'relaxation',
      durationMin: 11,
      background: bgMisty,
      ambienceAsset: ambForest,
      musicAsset: musicCalm,
      ambienceEn: 'Highland Wind',
      ambienceHi: 'पहाड़ी हवा',
      tags: ['mountain', 'clarity', 'relaxation'],
      linesEn: [
        'Picture mist parting slowly over quiet peaks.',
        'Your mind has room to breathe.',
        'Let your thoughts settle like snow on a still ridge.',
        'From up here, the small worries look small indeed.',
        'Carry this clear mountain air back into your day.',
      ],
      linesHi: [
        'शांत शिखरों पर धीरे-धीरे छँटती धुंध की कल्पना करें।',
        'आपके मन के पास साँस लेने की जगह है।',
        'विचारों को शांत चोटी पर बर्फ की तरह बैठने दें।',
        'यहाँ से छोटी चिंताएँ सचमुच छोटी दिखती हैं।',
        'यह साफ़ पहाड़ी हवा अपने दिन में साथ ले जाएँ।',
      ],
    ),
    ContentSession(
      id: 'dawn-gratitude-reset',
      titleEn: 'Soft Dawn Gratitude',
      titleHi: 'प्रभात कृतज्ञता',
      descriptionEn: 'Begin gently by noticing three quiet gifts already present in your life.',
      descriptionHi: 'अपने जीवन में पहले से मौजूद तीन शांत उपहारों को देखकर कोमल शुरुआत करें।',
      category: 'gratitude',
      durationMin: 6,
      background: bgSunrise,
      ambienceAsset: ambForest,
      musicAsset: musicDawn,
      ambienceEn: 'Morning Horizon',
      ambienceHi: 'सुबह का क्षितिज',
      tags: ['gratitude', 'morning', 'dawn'],
      linesEn: [
        'Place a warm hand over your heart.',
        'Recall one small moment from yesterday that brought ease.',
        'Now notice something simple your body does for you every day.',
        'And one person or place that makes you feel safe.',
        'Let gratitude warm you without asking for anything back.',
      ],
      linesHi: [
        'अपने हृदय पर एक गर्म हाथ रखें।',
        'कल के एक छोटे क्षण को याद करें जो सहजता लाया।',
        'अब किसी सरल चीज़ पर ध्यान दें जो आपका शरीर रोज़ आपके लिए करता है।',
        'और एक व्यक्ति या स्थान जो आपको सुरक्षित महसूस कराता है।',
        'कृतज्ञता को बिना कुछ माँगे आपको गर्म करने दें।',
      ],
    ),
    ContentSession(
      id: 'box-breath-anchor',
      titleEn: 'Four-Count Breath Anchor',
      titleHi: 'चार गिनती श्वास आधार',
      descriptionEn: 'A short balanced breath to steady the body before a busy moment.',
      descriptionHi: 'व्यस्त क्षण से पहले शरीर को स्थिर करने वाली छोटी संतुलित श्वास।',
      category: 'breathing',
      durationMin: 4,
      background: bgOcean,
      ambienceAsset: ambOcean,
      musicAsset: musicCalm,
      ambienceEn: 'Distant Horizon Waves',
      ambienceHi: 'दूर क्षितिज की लहरें',
      tags: ['breathing', 'breath'],
      linesEn: [
        'Breathe in gently for four counts.',
        'Hold softly for four.',
        'Breathe out slowly for six.',
        'And rest in the empty space before the next breath.',
      ],
      linesHi: [
        'चार गिनती तक कोमलता से साँस अंदर लें।',
        'चार गिनती तक धीरे से रोकें।',
        'छह गिनती तक धीरे-धीरे साँस छोड़ें।',
        'और अगली साँस से पहले खाली स्थान में विश्राम करें।',
      ],
    ),
    ContentSession(
      id: 'body-scan-release',
      titleEn: 'Body Scan Rain Release',
      titleHi: 'शरीर स्कैन वर्षा विमुक्ति',
      descriptionEn: 'Move gentle attention from head to feet while rain softens the room.',
      descriptionHi: 'कमरे में गिरती वर्षा के बीच सिर से पैरों तक कोमल ध्यान ले जाएँ।',
      category: 'relaxation',
      durationMin: 12,
      background: bgRain,
      ambienceAsset: ambRain,
      musicAsset: musicNight,
      ambienceEn: 'Soft Rooftop Rain',
      ambienceHi: 'छत पर हल्की वर्षा',
      tags: ['body scan', 'rain', 'sleep'],
      linesEn: [
        'Bring your attention to the crown of your head.',
        'Soften your forehead, your eyes, and your jaw.',
        'Let your shoulders drop with the next exhale.',
        'Feel your hands grow heavy and warm.',
        'Release your belly and let it rise with your breath.',
        'Now let your legs and feet rest completely.',
      ],
      linesHi: [
        'अपना ध्यान सिर के ऊपरी भाग पर लाएँ।',
        'माथा, आँखें और जबड़ा कोमल करें।',
        'अगली साँस छोड़ते हुए कंधों को नीचे आने दें।',
        'हाथों को भारी और गर्म महसूस करें।',
        'पेट को ढीला छोड़ें और उसे साँस के साथ उठने दें।',
        'अब पैरों को पूरी तरह विश्राम करने दें।',
      ],
    ),
    ContentSession(
      id: 'sleep-cloud-descent',
      titleEn: 'Cloud Descent into Sleep',
      titleHi: 'नींद की ओर बादलों का उतरना',
      descriptionEn: 'A slow, soft descent designed for the last minutes before sleep.',
      descriptionHi: 'नींद से पहले के आखिरी मिनटों के लिए धीमी और कोमल यात्रा।',
      category: 'sleep',
      durationMin: 15,
      background: bgMidnight,
      ambienceAsset: ambOcean,
      musicAsset: musicNight,
      ambienceEn: 'Quiet Lake & Night Breeze',
      ambienceHi: 'शांत झील और रात्रि हवा',
      tags: ['sleep', 'night', 'clouds'],
      linesEn: [
        'Let your body sink into a soft cloud of midnight blue.',
        'Each breath out lets the cloud carry you lower.',
        'Let the day grow distant and quiet behind you.',
        'Your thoughts are stars, slowly fading into dawn.',
        'You are safe. You are warm. You can rest now.',
      ],
      linesHi: [
        'अपने शरीर को मध्यरात्रि नीले रंग के कोमल बादल में डूबने दें।',
        'हर साँस छोड़ने के साथ बादल आपको और नीचे ले जाए।',
        'दिन को पीछे धीरे-धीरे दूर और शांत होने दें।',
        'आपके विचार तारे हैं, जो धीरे-धीरे भोर में विलीन हो रहे हैं।',
        'आप सुरक्षित हैं। आप गर्म हैं। अब आप विश्राम कर सकते हैं।',
      ],
    ),
    ContentSession(
      id: 'morning-intention',
      titleEn: 'Morning Intention Seed',
      titleHi: 'प्रातःकाल संकल्प बीज',
      descriptionEn: 'Plant one clear, gentle intention for the day ahead.',
      descriptionHi: 'आने वाले दिन के लिए एक स्पष्ट और कोमल संकल्प बोएँ।',
      category: 'manifestation',
      durationMin: 7,
      background: bgSunrise,
      ambienceAsset: ambForest,
      musicAsset: musicDawn,
      ambienceEn: 'Morning Horizon',
      ambienceHi: 'सुबह का क्षितिज',
      tags: ['manifestation', 'morning', 'intention'],
      linesEn: [
        'Take a slow breath and feel the new morning around you.',
        'Ask yourself: how do I want this day to feel?',
        'Choose one word, such as calm, courage, or kindness.',
        'Picture yourself moving through today carrying that word softly.',
        'The seed is planted. Let it grow at its own pace.',
      ],
      linesHi: [
        'एक धीमी साँस लें और अपने चारों ओर नई सुबह को महसूस करें।',
        'स्वयं से पूछें: मैं चाहता हूँ कि आज का दिन कैसा महसूस हो?',
        'एक शब्द चुनें, जैसे शांति, साहस या दयालुता।',
        'कल्पना करें कि आप आज उस शब्द को कोमलता से साथ लेकर चल रहे हैं।',
        'बीज बो दिया गया है। उसे अपनी गति से बढ़ने दें।',
      ],
    ),
    ContentSession(
      id: 'slow-breath-reset',
      titleEn: 'Slow Breath Reset',
      titleHi: 'धीमी श्वास पुनःस्थापन',
      descriptionEn: 'A quick four-minute reset with long, unhurried exhales.',
      descriptionHi: 'लंबी, धीमी साँस छोड़ने के साथ चार मिनट का त्वरित विश्राम।',
      category: 'stress',
      durationMin: 4,
      background: bgMisty,
      ambienceAsset: ambForest,
      musicAsset: musicCalm,
      ambienceEn: 'Highland Wind',
      ambienceHi: 'पहाड़ी हवा',
      tags: ['stress', 'breath', 'quick'],
      linesEn: [
        'Let your next exhale be longer than your inhale.',
        'Drop your shoulders and unclench your hands.',
        'There is enough time for this one breath.',
        'And now, enough time for this one too.',
      ],
      linesHi: [
        'अगली साँस छोड़ने को साँस लेने से लंबा होने दें।',
        'कंधों को नीचे लाएँ और हाथों की मुट्ठी खोलें।',
        'इस एक साँस के लिए पर्याप्त समय है।',
        'और अब, इस एक के लिए भी पर्याप्त समय है।',
      ],
    ),
    ContentSession(
      id: 'silent-stillness',
      titleEn: 'Silent Stillness',
      titleHi: 'मौन शांति',
      descriptionEn: 'A lightly guided sit that leaves most of the time in quiet stillness.',
      descriptionHi: 'हल्के मार्गदर्शन वाला ध्यान, जिसमें ज़्यादातर समय मौन शांति में बीतता है।',
      category: 'meditation',
      durationMin: 10,
      background: bgForest,
      ambienceAsset: ambForest,
      musicAsset: '',
      ambienceEn: 'Pine Canopy & Crickets',
      ambienceHi: 'देवदार की छाया और झींगुर',
      tags: ['meditation', 'silence', 'stillness'],
      linesEn: [
        'Sit comfortably and let your eyes close or soften downward.',
        'There is nothing to achieve here. Simply be present.',
        'Rest in the quiet. When the mind wanders, return gently.',
        'Open your awareness to the sounds around you.',
      ],
      linesHi: [
        'आराम से बैठें और आँखें बंद करें या नरमी से नीचे झुकाएँ।',
        'यहाँ कुछ हासिल करने की ज़रूरत नहीं। बस उपस्थित रहें।',
        'शांति में विश्राम करें। मन भटके तो कोमलता से लौटें।',
        'अपने आसपास की ध्वनियों के प्रति सजगता खोलें।',
      ],
    ),
    ContentSession(
      id: 'i-am-safe-tonight',
      titleEn: 'I Am Safe Tonight',
      titleHi: 'आज रात मैं सुरक्षित हूँ',
      descriptionEn: 'Gentle affirmations repeated slowly to soften an uneasy evening.',
      descriptionHi: 'बेचैन शाम को शांत करने के लिए धीरे-धीरे दोहराए गए कोमल विचार।',
      category: 'affirmations',
      durationMin: 6,
      background: bgMidnight,
      ambienceAsset: ambOcean,
      musicAsset: musicNight,
      ambienceEn: 'Quiet Lake & Night Breeze',
      ambienceHi: 'शांत झील और रात्रि हवा',
      tags: ['affirmations', 'sleep', 'safety'],
      linesEn: [
        'I am safe in this moment.',
        'My breath is slow and steady.',
        'I release what I cannot control tonight.',
        'I am allowed to rest.',
        'Tomorrow can wait until morning.',
      ],
      linesHi: [
        'मैं इस क्षण में सुरक्षित हूँ।',
        'मेरी साँस धीमी और स्थिर है।',
        'जिसे मैं आज रात नियंत्रित नहीं कर सकता, उसे छोड़ता हूँ।',
        'मुझे विश्राम करने की अनुमति है।',
        'कल सुबह तक प्रतीक्षा कर सकता है।',
      ],
    ),
    ContentSession(
      id: 'root-and-rise',
      titleEn: 'Root and Rise',
      titleHi: 'जड़ से ऊपर उठें',
      descriptionEn: 'Visualize a steady root beneath you and a clear intention above.',
      descriptionHi: 'अपने नीचे स्थिर जड़ और ऊपर स्पष्ट संकल्प की कल्पना करें।',
      category: 'manifestation',
      durationMin: 9,
      background: bgMisty,
      ambienceAsset: ambForest,
      musicAsset: musicDawn,
      ambienceEn: 'Highland Wind',
      ambienceHi: 'पहाड़ी हवा',
      tags: ['manifestation', 'grounding'],
      linesEn: [
        'Feel a warm, steady root grounding you from below.',
        'Now picture the life you are quietly growing toward.',
        'See one small step you can take this week.',
        'Let it feel already possible inside your body.',
        'Hold this quiet confidence as you open your eyes.',
      ],
      linesHi: [
        'नीचे से आपको स्थिर करती एक गर्म, मज़बूत जड़ महसूस करें।',
        'अब उस जीवन की कल्पना करें जिसकी ओर आप शांति से बढ़ रहे हैं।',
        'इस सप्ताह उठाया जा सकने वाला एक छोटा कदम देखें।',
        'उसे शरीर के भीतर पहले से संभव महसूस होने दें।',
        'आँखें खोलते समय इस शांत आत्मविश्वास को थामे रखें।',
      ],
    ),
    ContentSession(
      id: 'morning-affirmation-glow',
      titleEn: 'Morning Affirmation Glow',
      titleHi: 'प्रातः विचार आभा',
      descriptionEn: 'Begin the morning with warm, kind words toward yourself.',
      descriptionHi: 'स्वयं के प्रति गर्म और दयालु शब्दों के साथ सुबह की शुरुआत करें।',
      category: 'affirmations',
      durationMin: 5,
      background: bgSunrise,
      ambienceAsset: ambForest,
      musicAsset: musicDawn,
      ambienceEn: 'Morning Horizon',
      ambienceHi: 'सुबह का क्षितिज',
      tags: ['affirmations', 'morning'],
      linesEn: [
        'Today I meet myself with kindness.',
        'I have enough time for what matters most.',
        'My calm is my strength.',
        'Good things are gently making their way to me.',
      ],
      linesHi: [
        'आज मैं स्वयं से दयालुता से मिलता हूँ।',
        'जो सबसे ज़रूरी है, उसके लिए मेरे पास पर्याप्त समय है।',
        'मेरी शांति ही मेरी शक्ति है।',
        'अच्छी चीज़ें कोमलता से मेरी ओर आ रही हैं।',
      ],
    ),
    ContentSession(
      id: 'mindful-evening-walk',
      titleEn: 'Mindful Evening Pause',
      titleHi: 'सजग संध्या विराम',
      descriptionEn: 'Notice the small textures and sounds of an ordinary evening.',
      descriptionHi: 'साधारण शाम की छोटी अनुभूतियों और ध्वनियों पर ध्यान दें।',
      category: 'mindfulness',
      durationMin: 8,
      background: bgForest,
      ambienceAsset: ambForest,
      musicAsset: musicCalm,
      ambienceEn: 'Pine Canopy & Crickets',
      ambienceHi: 'देवदार की छाया और झींगुर',
      tags: ['mindfulness', 'evening'],
      linesEn: [
        'Notice the temperature of the air on your skin.',
        'Listen for one sound you had not noticed before.',
        'Feel your feet meeting the ground.',
        'Let the ordinary evening become quietly interesting.',
      ],
      linesHi: [
        'अपनी त्वचा पर हवा का तापमान महसूस करें।',
        'एक आवाज़ सुनें जिस पर पहले ध्यान नहीं गया।',
        'अपने पैरों को ज़मीन से मिलते महसूस करें।',
        'साधारण शाम को धीरे-धीरे रोचक होने दें।',
      ],
    ),
  ];

  static const List<VisualizationItem> visualizations = [
    VisualizationItem(
      id: 'future-self-letters',
      typeKey: 'typeFutureSelf',
      titleEn: 'Meeting Your Calm Future Self',
      titleHi: 'अपने शांत भविष्य-स्वयं से मिलना',
      durationMin: 12,
      background: bgSunrise,
      illustration: 'assets/ui/illustrations/future-visualization.svg',
      promptEn: 'Picture yourself one year from today, moving through a morning without hurry.',
      promptHi: 'आज से एक साल बाद स्वयं की कल्पना करें, एक सुबह बिना जल्दबाज़ी के बीतती हुई।',
      linesEn: [
        'Picture yourself one year from today, moving through a morning without hurry.',
        'Notice how this future self breathes, speaks, and holds their shoulders.',
        'Ask this self what they are grateful for now.',
        'Stay with the feeling as if it is already quietly true.',
      ],
      linesHi: [
        'आज से एक साल बाद स्वयं की कल्पना करें, एक सुबह बिना जल्दबाज़ी के बीतती हुई।',
        'ध्यान दें कि यह भविष्य-स्वयं कैसे साँस लेता है, बोलता है और कंधे रखता है।',
        'इस स्वयं से पूछें कि वह अभी किसके लिए आभारी है।',
        'इस अनुभूति के साथ रहें मानो यह पहले से चुपचाप सच हो।',
      ],
    ),
    VisualizationItem(
      id: 'goal-clarity-horizon',
      typeKey: 'typeGoal',
      titleEn: 'Quiet Alignment with Your Goal',
      titleHi: 'अपने लक्ष्य के साथ शांत तालमेल',
      durationMin: 9,
      background: bgMisty,
      illustration: 'assets/ui/illustrations/manifest-constellation.svg',
      promptEn: 'See the next honest step clearly, free from pressure or comparison.',
      promptHi: 'अगले ईमानदार कदम को स्पष्ट देखें, बिना दबाव या तुलना के।',
      linesEn: [
        'See the next honest step clearly, free from pressure or comparison.',
        'Imagine completing that step with ease and presence.',
        'Notice the quiet confidence in your chest.',
        'Let the path reveal itself one calm step at a time.',
      ],
      linesHi: [
        'अगले ईमानदार कदम को स्पष्ट देखें, बिना दबाव या तुलना के।',
        'उस कदम को सहजता और उपस्थिति के साथ पूरा करने की कल्पना करें।',
        'अपने सीने में शांत आत्मविश्वास को महसूस करें।',
        'रास्ते को एक-एक शांत कदम से खुद को दिखाने दें।',
      ],
    ),
    VisualizationItem(
      id: 'dream-life-sanctuary',
      typeKey: 'typeDreamLife',
      titleEn: 'The Life You Are Growing Into',
      titleHi: 'जिस जीवन की ओर आप बढ़ रहे हैं',
      durationMin: 15,
      background: bgMidnight,
      illustration: 'assets/ui/illustrations/stillness-meditation.svg',
      promptEn: 'Notice the colours, light, and unhurried pace of your ideal everyday space.',
      promptHi: 'अपने आदर्श रोज़मर्रा के स्थान के रंग, रोशनी और धीमी गति पर ध्यान दें।',
      linesEn: [
        'Notice the colours, light, and unhurried pace of your ideal everyday space.',
        'Walk slowly through this space in your imagination.',
        'Who is here with you, and how does the air feel?',
        'This life is not far away. It begins in ordinary moments like this.',
      ],
      linesHi: [
        'अपने आदर्श रोज़मर्रा के स्थान के रंग, रोशनी और धीमी गति पर ध्यान दें।',
        'कल्पना में इस स्थान से धीरे-धीरे चलें।',
        'यहाँ आपके साथ कौन है, और हवा कैसी महसूस होती है?',
        'यह जीवन दूर नहीं है। यह इसी तरह के साधारण क्षणों से शुरू होता है।',
      ],
    ),
    VisualizationItem(
      id: 'guided-imagery-shore',
      typeKey: 'typeGuidedImagery',
      titleEn: 'Lanterns on Still Water',
      titleHi: 'स्थिर जल पर दीप',
      durationMin: 10,
      background: bgOcean,
      illustration: 'assets/ui/illustrations/future-visualization.svg',
      promptEn: 'Place one intention into a warm lantern and watch it glow across the bay.',
      promptHi: 'एक संकल्प को गर्म दीप में रखें और उसे खाड़ी में चमकते देखें।',
      linesEn: [
        'Place one intention into a warm lantern and watch it glow across the bay.',
        'The water is still, and the night is kind.',
        'Breathe with the slow rhythm of the tide.',
        'Let the lantern carry your wish gently forward.',
      ],
      linesHi: [
        'एक संकल्प को गर्म दीप में रखें और उसे खाड़ी में चमकते देखें।',
        'पानी स्थिर है, और रात दयालु है।',
        'ज्वार की धीमी लय के साथ साँस लें।',
        'दीप को आपकी इच्छा कोमलता से आगे ले जाने दें।',
      ],
    ),
  ];

  static const List<AffirmationItem> affirmations = [
    AffirmationItem(
      id: 'aff-1',
      collectionKey: 'collectionInnerPeace',
      en: 'I do not need to rush to arrive where I am meant to be.',
      hi: 'जहाँ मुझे पहुँचना है, वहाँ पहुँचने के लिए मुझे जल्दबाज़ी करने की ज़रूरत नहीं है।',
    ),
    AffirmationItem(
      id: 'aff-2',
      collectionKey: 'collectionManifestation',
      en: 'What I nurture with calm consistency is already finding its way to me.',
      hi: 'जिसे मैं शांत निरंतरता से सींचता हूँ, वह पहले से मेरी ओर आ रहा है।',
    ),
    AffirmationItem(
      id: 'aff-3',
      collectionKey: 'collectionSelfTrust',
      en: 'My quietness is a source of clarity, not hesitation.',
      hi: 'मेरी शांति संकोच नहीं, बल्कि स्पष्टता का स्रोत है।',
    ),
    AffirmationItem(
      id: 'aff-4',
      collectionKey: 'collectionGratitude',
      en: 'I honour how far I have come, even in small unseen steps.',
      hi: 'मैं अपनी अब तक की यात्रा का सम्मान करता हूँ, चाहे वे छोटे अनदेखे कदम ही क्यों न हों।',
    ),
    AffirmationItem(
      id: 'aff-5',
      collectionKey: 'collectionCalm',
      en: 'This breath is enough. This moment is enough.',
      hi: 'यह साँस काफ़ी है। यह क्षण काफ़ी है।',
    ),
    AffirmationItem(
      id: 'aff-6',
      collectionKey: 'collectionSleep',
      en: 'I release today with kindness and allow rest to hold me.',
      hi: 'मैं आज को दयालुता से छोड़ता हूँ और विश्राम को खुद को सँभालने देता हूँ।',
    ),
  ];

  static const List<BreathingPreset> breathingPresets = [
    BreathingPreset(
      id: 'calm-446',
      titleEn: '4 · 4 · 6 Calm Breath',
      titleHi: '4 · 4 · 6 शांत श्वास',
      descEn: 'Inhale for 4 seconds, hold gently for 4, and exhale slowly for 6.',
      descHi: '4 सेकंड साँस अंदर लें, 4 सेकंड कोमलता से रोकें और 6 सेकंड धीरे-धीरे छोड़ें।',
      inhale: 4,
      hold: 4,
      exhale: 6,
      cycles: 8,
      ambienceAsset: ambOcean,
    ),
    BreathingPreset(
      id: 'box-444',
      titleEn: '4 · 4 · 6 Steady Breath',
      titleHi: '4 · 4 · 6 स्थिर श्वास',
      descEn: 'A balanced breath to steady the body before a busy moment.',
      descHi: 'व्यस्त क्षण से पहले शरीर को स्थिर करने वाली संतुलित श्वास।',
      inhale: 4,
      hold: 2,
      exhale: 6,
      cycles: 10,
      ambienceAsset: ambForest,
    ),
    BreathingPreset(
      id: 'sleep-478',
      titleEn: '4 · 7 · 8 Sleep Breath',
      titleHi: '4 · 7 · 8 नींद श्वास',
      descEn: 'A longer exhale to help the body settle toward sleep.',
      descHi: 'शरीर को नींद की ओर ले जाने वाली लंबी साँस छोड़ना।',
      inhale: 4,
      hold: 7,
      exhale: 8,
      cycles: 8,
      ambienceAsset: ambOcean,
    ),
  ];

  static ContentSession? sessionById(String id) {
    for (final s in sessions) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Builds a cue-rich script from narration lines.
  static String scriptForLines(List<String> lines, {String pause = '7s'}) {
    final buffer = StringBuffer();
    for (int i = 0; i < lines.length; i++) {
      buffer.writeln(lines[i]);
      if (i != lines.length - 1) buffer.writeln('[PAUSE: $pause]');
    }
    return buffer.toString();
  }

  /// Recommendations for the Home screen that follow the selected mood.
  static List<ContentSession> recommendedForMood(String? moodId) {
    final mood = moods.where((m) => m.id == moodId).firstOrNull;
    if (mood == null) {
      return sessions.where((s) => s.id == 'midnight-lake-drift').toList();
    }
    final matched = sessions.where((s) => s.category == mood.category).toList();
    return matched.isEmpty ? [sessions.first] : matched;
  }

  static const Map<String, String> ambienceLabels = {
    '': 'ambienceNone',
    ambOcean: 'ambienceOcean',
    ambRain: 'ambienceRain',
    ambForest: 'ambienceForest',
  };

  static const List<({String labelKey, String asset})> ambienceOptions = [
    (labelKey: 'ambienceNone', asset: ''),
    (labelKey: 'ambienceRain', asset: ambRain),
    (labelKey: 'ambienceOcean', asset: ambOcean),
    (labelKey: 'ambienceForest', asset: ambForest),
  ];

  static const List<({String labelKey, String asset})> musicOptions = [
    (labelKey: 'musicNone', asset: ''),
    (labelKey: 'musicCalm', asset: musicCalm),
    (labelKey: 'musicNight', asset: musicNight),
    (labelKey: 'musicDawn', asset: musicDawn),
  ];
}

class BreathingPreset {
  const BreathingPreset({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.descEn,
    required this.descHi,
    required this.inhale,
    required this.hold,
    required this.exhale,
    required this.cycles,
    required this.ambienceAsset,
  });

  final String id;
  final String titleEn;
  final String titleHi;
  final String descEn;
  final String descHi;
  final int inhale;
  final int hold;
  final int exhale;
  final int cycles;
  final String ambienceAsset;

  String title(bool hindi) => hindi ? titleHi : titleEn;
  String desc(bool hindi) => hindi ? descHi : descEn;
}

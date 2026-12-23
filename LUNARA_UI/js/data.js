/* ==========================================================================
   LUNARA Sample Data & Bilingual (EN / HI) Content Registry
   ========================================================================== */

window.LUNARA_DATA = {
  i18n: {
    en: {
      greetingMorning: "Good morning, Ananya",
      greetingAfternoon: "Peaceful afternoon, Ananya",
      greetingEvening: "Quiet evening, Ananya",
      greetingSubtitle: "Take a slow breath. Your space is ready.",
      navHome: "Home",
      navExplore: "Explore",
      navCreate: "Create",
      navSaved: "Saved",
      navProfile: "Profile",
      moodPrompt: "How does your mind feel right now?",
      recommendedLabel: "Recommended for tonight",
      continueLabel: "Continue listening",
      dailyAffirmationLabel: "Daily affirmation",
      quickBreatheLabel: "Quick calm · 2 min breath",
      exploreTitle: "Explore",
      createTitle: "Script Studio",
      savedTitle: "Saved",
      profileTitle: "Profile & Settings"
    },
    hi: {
      greetingMorning: "सुप्रभात, अनन्या",
      greetingAfternoon: "शुभ दोपहर, अनन्या",
      greetingEvening: "शांत संध्या, अनन्या",
      greetingSubtitle: "एक गहरी साँस लें। आपका शांत स्थान तैयार है।",
      navHome: "होम",
      navExplore: "खोजें",
      navCreate: "बनाएं",
      navSaved: "सहेजा गया",
      navProfile: "प्रोफ़ाइल",
      moodPrompt: "अभी आपका मन कैसा महसूस कर रहा है?",
      recommendedLabel: "आज रात के लिए विशेष",
      continueLabel: "जहाँ आपने छोड़ा था",
      dailyAffirmationLabel: "आज का सकारात्मक विचार",
      quickBreatheLabel: "त्वरित श्वास अभ्यास · 2 मिनट",
      exploreTitle: "खोजें",
      createTitle: "स्क्रिप्ट स्टूडियो",
      savedTitle: "सहेजा गया",
      profileTitle: "प्रोफ़ाइल और सेटिंग्स"
    }
  },

  moods: [
    { id: "calm", glyph: "◐", en: "Calm", hi: "शांत" },
    { id: "tired", glyph: "☾", en: "Tired", hi: "थका" },
    { id: "anxious", glyph: "〰", en: "Restless", hi: "बेचैन" },
    { id: "hopeful", glyph: "✦", en: "Hopeful", hi: "आशावान" },
    { id: "grateful", glyph: "✧", en: "Grateful", hi: "कृतज्ञ" }
  ],

  categories: [
    { id: "all", en: "All", hi: "सभी" },
    { id: "Meditation", en: "Meditation", hi: "ध्यान" },
    { id: "Mindfulness", en: "Mindfulness", hi: "सजगता" },
    { id: "Breathing", en: "Breathing", hi: "श्वास" },
    { id: "Stress Relief", en: "Stress Relief", hi: "तनाव मुक्ति" },
    { id: "Relaxation", en: "Relaxation", hi: "विश्राम" },
    { id: "Sleep", en: "Sleep", hi: "नींद" },
    { id: "Visualization", en: "Visualization", hi: "कल्पना" },
    { id: "Manifestation", en: "Manifestation", hi: "संकल्प" },
    { id: "Affirmations", en: "Affirmations", hi: "सकारात्मक विचार" },
    { id: "Gratitude", en: "Gratitude", hi: "कृतज्ञता" }
  ],

  sessions: [
    {
      id: "midnight-lake-drift",
      title: "Midnight Lake Drift",
      titleHi: "मध्यरात्रि झील विश्राम",
      category: "Sleep",
      durationMin: 14,
      progressPct: 45,
      bg: "assets/backgrounds/midnight-dreamscape.svg",
      ambience: "Quiet Lake & Night Breeze",
      voice: "Aanya · Soft & Gentle",
      description: "Release the weight of the day beside still waters under a quiet crescent moon.",
      narrationLines: [
        "Settle your shoulders away from your ears, and let the night hold you.",
        "Imagine a mirror-still lake reflecting distant starlight.",
        "With every slow exhale, allow unfinished thoughts to drift across the water."
      ]
    },
    {
      id: "moonlit-forest-grounding",
      title: "Moonlit Forest Grounding",
      titleHi: "चाँदनी वन स्थिरता",
      category: "Meditation",
      durationMin: 10,
      progressPct: 0,
      bg: "assets/backgrounds/moonlit-forest.svg",
      ambience: "Pine Canopy & Crickets",
      voice: "Meera · Warm & Comforting",
      description: "Anchor your awareness in slow breath and the steady quiet of ancient pines.",
      narrationLines: [
        "Notice the weight of your body supported beneath you.",
        "Breathe in cool night air; breathe out tension."
      ]
    },
    {
      id: "gentle-rain-release",
      title: "Gentle Rain Stress Release",
      titleHi: "हल्की बारिश तनाव मुक्ति",
      category: "Stress Relief",
      durationMin: 8,
      progressPct: 0,
      bg: "assets/backgrounds/gentle-rain.svg",
      ambience: "Soft Rooftop Rain",
      voice: "Kabir · Calm & Soothing",
      description: "Wash away mental noise with rhythmic 4-6 breathing and soft rainfall.",
      narrationLines: [
        "Listen to the steady rhythm of rain without needing to change anything.",
        "Inhale for four counts... exhale gently for six."
      ]
    },
    {
      id: "calm-ocean-presence",
      title: "Calm Ocean Mindfulness",
      titleHi: "शांत सागर सजगता",
      category: "Mindfulness",
      durationMin: 12,
      progressPct: 20,
      bg: "assets/backgrounds/calm-ocean.svg",
      ambience: "Distant Horizon Waves",
      voice: "Aanya · Soft & Gentle",
      description: "Observe thoughts rise and dissolve like slow waves on an unhurried shore.",
      narrationLines: [
        "You do not need to stop the waves; simply watch them from the shore.",
        "Return softly to the sensation of your breath."
      ]
    },
    {
      id: "misty-peaks-clarity",
      title: "Misty Peaks Clarity",
      titleHi: "धुंधले शिखर स्पष्टता",
      category: "Relaxation",
      durationMin: 11,
      progressPct: 0,
      bg: "assets/backgrounds/misty-mountains.svg",
      ambience: "Highland Wind",
      voice: "Dev · Neutral & Clear",
      description: "Step above daily urgency into wide, open mountain stillness.",
      narrationLines: [
        "Picture mist parting slowly over quiet peaks.",
        "Your mind has room to breathe."
      ]
    },
    {
      id: "dawn-gratitude-reset",
      title: "Soft Dawn Gratitude",
      titleHi: "प्रभात कृतज्ञता",
      category: "Gratitude",
      durationMin: 6,
      progressPct: 0,
      bg: "assets/backgrounds/sunrise-horizon.svg",
      ambience: "Morning Horizon",
      voice: "Meera · Warm & Comforting",
      description: "Begin gently by noticing three quiet gifts already present in your life.",
      narrationLines: [
        "Place a warm hand over your heart.",
        "Recall one small moment from yesterday that brought ease."
      ]
    }
  ],

  visualizations: [
    {
      id: "future-self-letters",
      type: "Future-Self Visualization",
      title: "Meeting Your Calm Future Self",
      durationMin: 12,
      bg: "assets/backgrounds/sunrise-horizon.svg",
      illustration: "assets/illustrations/future-visualization.svg",
      prompt: "Picture yourself one year from today, moving through a morning without hurry."
    },
    {
      id: "goal-clarity-horizon",
      type: "Goal Visualization",
      title: "Quiet Alignment with Your Goal",
      durationMin: 9,
      bg: "assets/backgrounds/misty-mountains.svg",
      illustration: "assets/illustrations/manifest-constellation.svg",
      prompt: "See the next honest step clearly, free from pressure or comparison."
    },
    {
      id: "dream-life-sanctuary",
      type: "Dream-Life Visualization",
      title: "The Life You Are Growing Into",
      durationMin: 15,
      bg: "assets/backgrounds/midnight-dreamscape.svg",
      illustration: "assets/illustrations/stillness-meditation.svg",
      prompt: "Notice the colours, light, and unhurried pace of your ideal everyday space."
    },
    {
      id: "guided-imagery-shore",
      type: "Guided Imagery",
      title: "Lanterns on Still Water",
      durationMin: 10,
      bg: "assets/backgrounds/calm-ocean.svg",
      illustration: "assets/illustrations/future-visualization.svg",
      prompt: "Place one intention into a warm lantern and watch it glow across the bay."
    }
  ],

  affirmations: [
    {
      id: "aff-1",
      collection: "Inner Peace",
      en: "I do not need to rush to arrive where I am meant to be.",
      hi: "जहाँ मुझे पहुँचना है, वहाँ पहुँचने के लिए मुझे जल्दबाज़ी करने की ज़रूरत नहीं है।"
    },
    {
      id: "aff-2",
      collection: "Manifestation",
      en: "What I nurture with calm consistency is already finding its way to me.",
      hi: "जिसे मैं शांत निरंतरता से सींचता हूँ, वह पहले से मेरी ओर आ रहा है।"
    },
    {
      id: "aff-3",
      collection: "Self-Trust",
      en: "My quietness is a source of clarity, not hesitation.",
      hi: "मेरी शांति संकोच नहीं, बल्कि स्पष्टता का स्रोत है।"
    },
    {
      id: "aff-4",
      collection: "Gratitude",
      en: "I honour how far I have come, even in small unseen steps.",
      hi: "मैं अपनी अब तक की यात्रा का सम्मान करता हूँ, चाहे वे छोटे ही कदम क्यों न हों।"
    }
  ],

  voices: [
    {
      id: "v-system-en",
      name: "Android System TTS (English)",
      provider: "Device Built-in",
      language: "English",
      style: "Neutral",
      size: "Built-in",
      offline: true,
      downloaded: true,
      sample: "Take a slow breath in, and let your shoulders soften."
    },
    {
      id: "v-aanya-en",
      name: "Aanya",
      provider: "LUNARA Voice Pack",
      language: "English",
      style: "Soft and gentle",
      size: "38 MB",
      offline: true,
      downloaded: true,
      sample: "Welcome back to your quiet space under the night sky."
    },
    {
      id: "v-meera-hi",
      name: "मीरा (Meera)",
      provider: "LUNARA Voice Pack",
      language: "Hindi",
      style: "Warm and comforting",
      size: "42 MB",
      offline: true,
      downloaded: false,
      sample: "अपनी आँखें कोमलता से बंद करें और शांत श्वास पर ध्यान दें।"
    },
    {
      id: "v-kabir-en",
      name: "Kabir",
      provider: "Natural AI Voice (Free Tier)",
      language: "English",
      style: "Calm and soothing",
      size: "54 MB",
      offline: false,
      downloaded: false,
      sample: "Let each exhale carry away the noise of the day."
    },
    {
      id: "v-aarav-hi",
      name: "आरव (Aarav)",
      provider: "Android System TTS (Hindi)",
      language: "Hindi",
      style: "Neutral",
      size: "Built-in",
      offline: true,
      downloaded: true,
      sample: "धीरे से साँस अंदर लें और मन को शांत होने दें।"
    }
  ],

  sampleScript: `[SOUND: rain]
[SPEED: slow]
Welcome to this quiet pause. Let your eyes rest softly.
[BREATHE: 4s]
Notice the weight of your hands, and allow your jaw to unclench.
[PAUSE: 10s]
Imagine a calm horizon at midnight, wide and unhurried.
[REPEAT: 3]
Breathe in stillness. Breathe out urgency.
[WAIT: 30s]
When you are ready, carry this quietness gently back into your evening.`
};

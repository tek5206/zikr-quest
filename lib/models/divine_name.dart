import 'dhikr.dart';

/// One of the 99 Names of Allah (Al-Asma al-Husna).
class DivineName {
  final int number;
  final String arabic;
  final String transliteration;
  final String meaning;

  /// A short (1-2 sentence) explanation of what this name signifies.
  final String description;

  /// The traditional "niyet" (intention) for reciting this name — what the
  /// reciter asks of Allah through it.
  final String intention;

  /// The name's classical Abjad (ebced) numerical value — the sum of its
  /// Arabic letters' standard numeric values.
  final int abjadValue;

  const DivineName({
    required this.number,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.description,
    required this.intention,
    required this.abjadValue,
  });

  /// Turns this name into a recitable [Dhikr], with its Abjad value as the
  /// default (and only) target count.
  Dhikr toDhikr() => Dhikr(
        id: 'esma_$number',
        arabic: arabic,
        transliteration: transliteration,
        meaning: meaning,
        description: description,
        intention: intention,
        targetPresets: [abjadValue],
        defaultTarget: abjadValue,
      );
}

/// The 99 Names of Allah, in the classical (Tirmidhi) order, with their
/// Abjad (ebced) numerical values.
const List<DivineName> divineNames = [
  DivineName(number: 1, arabic: 'الله', transliteration: 'Allah', meaning: 'The One True God', description: 'The personal name of God, encompassing every attribute of perfection; every other name describes one facet of Him.', intention: "For every wish and prayer to be accepted.", abjadValue: 66),
  DivineName(number: 2, arabic: 'الرحمن', transliteration: 'Ar-Rahman', meaning: 'The Most Compassionate', description: 'His mercy embraces all of creation without exception, believer and non-believer alike, in this life.', intention: "To earn Allah's love, in this world and the next.", abjadValue: 298),
  DivineName(number: 3, arabic: 'الرحيم', transliteration: 'Ar-Rahim', meaning: 'The Most Merciful', description: 'His special mercy reserved for the believers, especially in the Hereafter.', intention: "To attain abundant provision, both worldly and spiritual.", abjadValue: 258),
  DivineName(number: 4, arabic: 'الملك', transliteration: 'Al-Malik', meaning: 'The King, The Sovereign', description: 'The true King who owns and controls everything that exists, without needing anyone.', intention: "To gain strength, to be heard and respected, and to hold authority.", abjadValue: 90),
  DivineName(number: 5, arabic: 'القدوس', transliteration: 'Al-Quddus', meaning: 'The Most Holy', description: 'Utterly free from any flaw, imperfection, or resemblance to His creation.', intention: "For complete purification of body and heart, and relief from psychological distress.", abjadValue: 170),
  DivineName(number: 6, arabic: 'السلام', transliteration: 'As-Salam', meaning: 'The Source of Peace', description: 'The source of all peace and safety, Himself free from every defect.', intention: "To be safe from everything feared, and to reach peace and safety.", abjadValue: 131),
  DivineName(number: 7, arabic: 'المؤمن', transliteration: 'Al-Mu\'min', meaning: 'The Giver of Faith and Security', description: 'He who grants security and confirms the truth of His promises and messengers.', intention: "To feel secure, to become trustworthy, and to be protected from serious illness.", abjadValue: 136),
  DivineName(number: 8, arabic: 'المهيمن', transliteration: 'Al-Muhaymin', meaning: 'The Guardian, The Protector', description: 'The One who watches over, oversees, and safeguards all of creation.', intention: "To be protected from people, and to understand their intentions.", abjadValue: 145),
  DivineName(number: 9, arabic: 'العزيز', transliteration: 'Al-Aziz', meaning: 'The Almighty, The Mighty', description: 'The One whose might can never be overcome or opposed.', intention: "To prevail over one's enemies.", abjadValue: 94),
  DivineName(number: 10, arabic: 'الجبار', transliteration: 'Al-Jabbar', meaning: 'The Compeller, The Irresistible', description: 'He who mends what is broken and compels all things by His irresistible power.', intention: "For wishes to be fulfilled, and safety from the harm of people and jinn.", abjadValue: 206),
  DivineName(number: 11, arabic: 'المتكبر', transliteration: 'Al-Mutakabbir', meaning: 'The Supreme, The Majestic', description: 'He alone is entitled to greatness, rightly regarding Himself above every imperfection.', intention: "To attain honor, prosperity, true greatness, and to be loved by others.", abjadValue: 662),
  DivineName(number: 12, arabic: 'الخالق', transliteration: 'Al-Khaliq', meaning: 'The Creator', description: 'The One who brings every created thing into existence out of nothing.', intention: "To be freed from worry and distress in one's affairs, and to succeed.", abjadValue: 731),
  DivineName(number: 13, arabic: 'البارئ', transliteration: 'Al-Bari\'', meaning: 'The Evolver, The Maker', description: 'He who creates each thing in a sound, well-proportioned form, free of defect.', intention: "To succeed in one's work, and be freed from hardship, material and spiritual.", abjadValue: 213),
  DivineName(number: 14, arabic: 'المصور', transliteration: 'Al-Musawwir', meaning: 'The Fashioner, The Shaper', description: 'He who gives every creature its own unique shape and form.', intention: "To reach one's goal and express it clearly, mastering even the hardest tasks.", abjadValue: 336),
  DivineName(number: 15, arabic: 'الغفار', transliteration: 'Al-Ghaffar', meaning: 'The Ever-Forgiving', description: 'He who forgives sins again and again, no matter how often they are repeated.', intention: "To be forgiven, and protected from sin.", abjadValue: 1281),
  DivineName(number: 16, arabic: 'القهار', transliteration: 'Al-Qahhar', meaning: 'The Subduer, The All-Dominant', description: 'He who subdues and holds absolute power over all things and all beings.', intention: "To be saved from the oppression of tyrants and enemies of faith.", abjadValue: 306),
  DivineName(number: 17, arabic: 'الوهاب', transliteration: 'Al-Wahhab', meaning: 'The Supreme Bestower', description: 'He who gives abundantly and freely, without ever expecting anything in return.', intention: "For a comfortable, trouble-free material life.", abjadValue: 14),
  DivineName(number: 18, arabic: 'الرزاق', transliteration: 'Ar-Razzaq', meaning: 'The Provider', description: 'He who provides sustenance and provision for every single creature.', intention: "For a lifetime of abundant provision.", abjadValue: 308),
  DivineName(number: 19, arabic: 'الفتاح', transliteration: 'Al-Fattah', meaning: 'The Opener, The Judge', description: 'He who opens doors of mercy and provision, and judges rightly between truth and falsehood.', intention: "For doors of goodness to open, and for success in trade.", abjadValue: 489),
  DivineName(number: 20, arabic: 'العليم', transliteration: 'Al-Alim', meaning: 'The All-Knowing', description: 'He who knows all things, seen and unseen, in complete detail.', intention: "For richness and depth of knowledge.", abjadValue: 150),
  DivineName(number: 21, arabic: 'القابض', transliteration: 'Al-Qabid', meaning: 'The Withholder, The Constrictor', description: 'He who withholds or tightens provision, and takes souls, as He wills.', intention: "To be saved from a tyrant's oppression.", abjadValue: 903),
  DivineName(number: 22, arabic: 'الباسط', transliteration: 'Al-Basit', meaning: 'The Extender, The Expander', description: 'He who expands provision and widens hearts for whomever He wills.', intention: "For one's provision to expand and blessing to increase.", abjadValue: 72),
  DivineName(number: 23, arabic: 'الخافض', transliteration: 'Al-Khafid', meaning: 'The Abaser', description: 'He who lowers and humbles whomever He wills, bringing down the arrogant.', intention: "To be protected from evil, evil people, and calamity.", abjadValue: 1481),
  DivineName(number: 24, arabic: 'الرافع', transliteration: 'Ar-Rafi\'', meaning: 'The Exalter', description: 'He who raises in rank, honor, and station whomever He wills.', intention: "To rise in standing and in one's work, while remaining humble.", abjadValue: 351),
  DivineName(number: 25, arabic: 'المعز', transliteration: 'Al-Mu\'izz', meaning: 'The Honourer, The Bestower of Honour', description: 'He who grants honor and strength to whomever He chooses.', intention: "To be freed from poverty and humiliation.", abjadValue: 117),
  DivineName(number: 26, arabic: 'المذل', transliteration: 'Al-Muzill', meaning: 'The Dishonourer, The Humiliator', description: 'He who removes honor and brings low whomever He wills.', intention: "To humble one's enemies.", abjadValue: 770),
  DivineName(number: 27, arabic: 'السميع', transliteration: 'As-Sami\'', meaning: 'The All-Hearing', description: 'He who hears every sound, spoken or silent, without any exception.', intention: "For one's prayers to be accepted.", abjadValue: 180),
  DivineName(number: 28, arabic: 'البصير', transliteration: 'Al-Basir', meaning: 'The All-Seeing', description: 'He who sees everything, however hidden, distant, or small.', intention: "To overcome helplessness and gain insight.", abjadValue: 302),
  DivineName(number: 29, arabic: 'الحكم', transliteration: 'Al-Hakam', meaning: 'The Judge, The Arbitrator', description: 'The ultimate Judge whose ruling over all disputes is final and perfectly fair.', intention: "To win a rightful case, and to judge fairly between people.", abjadValue: 68),
  DivineName(number: 30, arabic: 'العدل', transliteration: 'Al-Adl', meaning: 'The Utterly Just', description: 'He who is utterly just, never wronging anyone in the slightest.', intention: "To be just, and to win a rightful case.", abjadValue: 104),
  DivineName(number: 31, arabic: 'اللطيف', transliteration: 'Al-Latif', meaning: 'The Subtle, The Most Gentle', description: 'He who is subtly aware of the finest details and gentle with His creation.', intention: "For wishes to be granted, and fortune and provision to increase.", abjadValue: 129),
  DivineName(number: 32, arabic: 'الخبير', transliteration: 'Al-Khabir', meaning: 'The All-Aware', description: 'He who is fully acquainted with the inner reality and hidden truth of all things.', intention: "For memory and understanding to expand.", abjadValue: 812),
  DivineName(number: 33, arabic: 'الحليم', transliteration: 'Al-Halim', meaning: 'The Forbearing', description: 'He who is forbearing, delaying punishment and showing patience with His creation.', intention: "For good character and gentleness, and to overcome anger.", abjadValue: 88),
  DivineName(number: 34, arabic: 'العظيم', transliteration: 'Al-Azim', meaning: 'The Magnificent, The Supreme', description: 'He whose greatness is beyond comparison or limit.', intention: "For one's words to carry weight and be heeded.", abjadValue: 1020),
  DivineName(number: 35, arabic: 'الغفور', transliteration: 'Al-Ghafur', meaning: 'The Great Forgiver', description: 'He whose forgiveness is vast, covering sins completely once repented of.', intention: "For sins to be forgiven, and protection from bad character.", abjadValue: 1286),
  DivineName(number: 36, arabic: 'الشكور', transliteration: 'Ash-Shakur', meaning: 'The Most Appreciative', description: 'He who rewards good deeds abundantly, even for the smallest sincere effort.', intention: "For good fortune, gratitude for one's blessings, and abundant provision.", abjadValue: 526),
  DivineName(number: 37, arabic: 'العلي', transliteration: 'Al-Aliyy', meaning: 'The Most High', description: 'He whose rank is above all creation, in status, power, and being.', intention: "To be freed from humiliation, and for knowledge and rank to rise.", abjadValue: 110),
  DivineName(number: 38, arabic: 'الكبير', transliteration: 'Al-Kabir', meaning: 'The Greatest', description: 'He whose greatness surpasses everything else that could be called great.', intention: "For greatness, material and spiritual, and to be held in respect.", abjadValue: 232),
  DivineName(number: 39, arabic: 'الحفيظ', transliteration: 'Al-Hafiz', meaning: 'The Preserver', description: 'He who preserves and protects His creation, their deeds, and their destinies.', intention: "For the protection of oneself and one's possessions.", abjadValue: 998),
  DivineName(number: 40, arabic: 'المقيت', transliteration: 'Al-Muqit', meaning: 'The Sustainer, The Nourisher', description: 'He who sustains every being and supplies the strength needed for life.', intention: "To obtain what one needs, and for provision.", abjadValue: 550),
  DivineName(number: 41, arabic: 'الحسيب', transliteration: 'Al-Hasib', meaning: 'The Reckoner', description: 'He who is sufficient for His servants and takes precise account of every deed.', intention: "To be open and honest before everyone.", abjadValue: 80),
  DivineName(number: 42, arabic: 'الجليل', transliteration: 'Al-Jalil', meaning: 'The Majestic', description: 'He who possesses majesty, greatness, and glory beyond full description.', intention: "To attain true greatness, and to humble a tyrant or oppressor.", abjadValue: 73),
  DivineName(number: 43, arabic: 'الكريم', transliteration: 'Al-Karim', meaning: 'The Most Generous', description: 'He who is supremely generous, giving freely even before He is asked.', intention: "For abundant provision, generosity, and ease.", abjadValue: 270),
  DivineName(number: 44, arabic: 'الرقيب', transliteration: 'Ar-Raqib', meaning: 'The Watchful', description: 'He who watches over every soul and every deed, never unaware for a moment.', intention: "To feel Allah's protection in every matter, and for memory to strengthen.", abjadValue: 312),
  DivineName(number: 45, arabic: 'المجيب', transliteration: 'Al-Mujib', meaning: 'The Responsive, The Answerer', description: 'He who answers the call of whoever sincerely turns to Him in prayer.', intention: "For one's prayers to be answered.", abjadValue: 55),
  DivineName(number: 46, arabic: 'الواسع', transliteration: 'Al-Wasi\'', meaning: 'The All-Encompassing, The Vast', description: 'He whose mercy, knowledge, and provision encompass everything without limit.', intention: "For a long life, good health, and abundant provision.", abjadValue: 137),
  DivineName(number: 47, arabic: 'الحكيم', transliteration: 'Al-Hakim', meaning: 'The All-Wise', description: 'He whose every decree and act carries perfect wisdom, down to the smallest detail.', intention: "For knowledge and wisdom, foresight, and wise action.", abjadValue: 78),
  DivineName(number: 48, arabic: 'الودود', transliteration: 'Al-Wadud', meaning: 'The Most Loving', description: 'He who loves His righteous servants, and who is beloved by their hearts.', intention: "To earn the love of others.", abjadValue: 20),
  DivineName(number: 49, arabic: 'المجيد', transliteration: 'Al-Majid', meaning: 'The All-Glorious', description: 'He whose glory, nobility, and generosity are perfect and complete.', intention: "For honor and dignity to increase.", abjadValue: 57),
  DivineName(number: 50, arabic: 'الباعث', transliteration: 'Al-Ba\'ith', meaning: 'The Resurrector', description: 'He who will resurrect the dead and raise them for judgment.', intention: "For strong willpower, and to recover what is owed.", abjadValue: 573),
  DivineName(number: 51, arabic: 'الشهيد', transliteration: 'Ash-Shahid', meaning: 'The Witness', description: 'He who witnesses everything directly, present and aware at every moment.', intention: "To attain martyrdom and dignity, and to be loved among people.", abjadValue: 319),
  DivineName(number: 52, arabic: 'الحق', transliteration: 'Al-Haqq', meaning: 'The Absolute Truth', description: 'He whose existence is the one undeniable, absolute truth, unlike anything imagined.', intention: "For firm faith and a correct life of worship, and to see one's efforts through.", abjadValue: 108),
  DivineName(number: 53, arabic: 'الوكيل', transliteration: 'Al-Wakil', meaning: 'The Trustee, The Advocate', description: 'He who is sufficient to rely on, perfectly managing the affairs of those who trust Him.', intention: "To receive Allah's help in every matter.", abjadValue: 66),
  DivineName(number: 54, arabic: 'القوي', transliteration: 'Al-Qawiyy', meaning: 'The All-Strong', description: 'He whose strength is complete and absolute, never weakening or tiring.', intention: "For strength and vitality, and to accomplish hard tasks with ease.", abjadValue: 116),
  DivineName(number: 55, arabic: 'المتين', transliteration: 'Al-Matin', meaning: 'The Firm, The Steadfast', description: 'He whose power is firm, resolute, and utterly unshakeable.', intention: "For resilience, material and spiritual, firm will, and recovery from illness.", abjadValue: 500),
  DivineName(number: 56, arabic: 'الولي', transliteration: 'Al-Waliyy', meaning: 'The Protecting Friend', description: 'He who is the true protecting friend and helper of the believers.', intention: "To seek and receive Allah's help in every matter.", abjadValue: 46),
  DivineName(number: 57, arabic: 'الحميد', transliteration: 'Al-Hamid', meaning: 'The Praiseworthy', description: 'He who is praiseworthy in every one of His actions and attributes, by nature.', intention: "For one's income to grow, and help in praising Allah abundantly.", abjadValue: 62),
  DivineName(number: 58, arabic: 'المحصي', transliteration: 'Al-Muhsi', meaning: 'The Accounter, The Reckoner', description: 'He who precisely counts and knows the exact number of all things.', intention: "For a sharp, capable mind.", abjadValue: 148),
  DivineName(number: 59, arabic: 'المبدئ', transliteration: 'Al-Mubdi\'', meaning: 'The Originator', description: 'He who originates all creation from nothing, without any prior model.', intention: "For success in every matter, and help arriving from unexpected places.", abjadValue: 56),
  DivineName(number: 60, arabic: 'المعيد', transliteration: 'Al-Mu\'id', meaning: 'The Restorer, The Reinstater', description: 'He who will bring creation back to life after death, just as He first created it.', intention: "To recover what was lost, and to be reminded of the truth of resurrection.", abjadValue: 124),
  DivineName(number: 61, arabic: 'المحيي', transliteration: 'Al-Muhyi', meaning: 'The Giver of Life', description: 'He who gives life to the lifeless, in this world and the next.', intention: "For success in one's affairs, and recovery from illness.", abjadValue: 68),
  DivineName(number: 62, arabic: 'المميت', transliteration: 'Al-Mumit', meaning: 'The Bringer of Death', description: 'He who causes death to come to every living being, at its appointed time.', intention: "To turn away from what is forbidden, give up wrongdoing, and always remember the Hereafter.", abjadValue: 490),
  DivineName(number: 63, arabic: 'الحي', transliteration: 'Al-Hayy', meaning: 'The Ever-Living', description: 'He who is perfectly alive, with a life that never began and will never end.', intention: "For one's words to carry weight and be heeded.", abjadValue: 18),
  DivineName(number: 64, arabic: 'القيوم', transliteration: 'Al-Qayyum', meaning: 'The Self-Subsisting, Sustainer of All', description: 'He who sustains and upholds all existence by Himself, needing nothing from anyone.', intention: "To seek Allah's help in all matters, for wishes to be fulfilled, and provision to be constant.", abjadValue: 156),
  DivineName(number: 65, arabic: 'الواجد', transliteration: 'Al-Wajid', meaning: 'The Finder, The All-Perceiving', description: 'He who lacks nothing and finds and perceives whatever He wills without any difficulty.', intention: "To find what one is searching for or has lost.", abjadValue: 14),
  DivineName(number: 66, arabic: 'الماجد', transliteration: 'Al-Majid', meaning: 'The Noble, The Illustrious', description: 'He who is noble and generous in the highest, most honorable sense.', intention: "For abundant earnings and an honorable life.", abjadValue: 48),
  DivineName(number: 67, arabic: 'الواحد', transliteration: 'Al-Wahid', meaning: 'The One, The Unique', description: 'He who is one without any partner, equal, or opposite whatsoever.', intention: "For wakefulness of heart, and for wishes to come true.", abjadValue: 19),
  DivineName(number: 68, arabic: 'الصمد', transliteration: 'As-Samad', meaning: 'The Eternal, The Self-Sufficient', description: 'He upon whom all creation depends for everything, while He depends on nothing.', intention: "To need no one but Allah.", abjadValue: 134),
  DivineName(number: 69, arabic: 'القادر', transliteration: 'Al-Qadir', meaning: 'The All-Powerful', description: 'He who has full power over everything, with no limitation at all.', intention: "To have the power to do what one wishes.", abjadValue: 305),
  DivineName(number: 70, arabic: 'المقتدر', transliteration: 'Al-Muqtadir', meaning: 'The All-Able, The Determiner', description: 'He whose power is absolute, dominating over every other power that exists.', intention: "For success in every endeavor.", abjadValue: 744),
  DivineName(number: 71, arabic: 'المقدم', transliteration: 'Al-Muqaddim', meaning: 'The Expediter, The Promoter', description: 'He who brings forward whomever or whatever He wills, in rank or in time.', intention: "To keep rising continually.", abjadValue: 184),
  DivineName(number: 72, arabic: 'المؤخر', transliteration: 'Al-Mu\'akhkhir', meaning: 'The Delayer', description: 'He who delays or holds back whomever or whatever He wills.', intention: "To distance oneself from a troublesome person or matter.", abjadValue: 847),
  DivineName(number: 73, arabic: 'الأول', transliteration: 'Al-Awwal', meaning: 'The First', description: 'He who existed before everything else, without any beginning.', intention: "To be first in every good deed.", abjadValue: 37),
  DivineName(number: 74, arabic: 'الآخر', transliteration: 'Al-Akhir', meaning: 'The Last', description: 'He who remains after everything else ends, without any end.', intention: "For a long life.", abjadValue: 801),
  DivineName(number: 75, arabic: 'الظاهر', transliteration: 'Az-Zahir', meaning: 'The Manifest, The Evident', description: 'He whose existence is made evident through the countless signs seen in all creation.', intention: "For every matter to become clear and evident, with nothing hidden.", abjadValue: 1106),
  DivineName(number: 76, arabic: 'الباطن', transliteration: 'Al-Batin', meaning: 'The Hidden', description: 'He who is hidden from direct sight, yet closer to every creature than anything visible.', intention: "For inner contentment, an open heart, and peace of mind.", abjadValue: 62),
  DivineName(number: 77, arabic: 'الوالي', transliteration: 'Al-Wali', meaning: 'The Governor, The Patron', description: 'He who governs and manages the affairs of all His creation with care.', intention: "For one's words to carry weight, and to be loved by others.", abjadValue: 47),
  DivineName(number: 78, arabic: 'المتعالي', transliteration: 'Al-Muta\'ali', meaning: 'The Self-Exalted', description: 'He who is exalted far above any imperfection creation could ever imagine.', intention: "To rise to a sought-after position, and attain true loftiness.", abjadValue: 551),
  DivineName(number: 79, arabic: 'البر', transliteration: 'Al-Barr', meaning: 'The Source of All Goodness', description: 'He who treats His creation with kindness and overflowing goodness.', intention: "To find goodness in every circumstance.", abjadValue: 202),
  DivineName(number: 80, arabic: 'التواب', transliteration: 'At-Tawwab', meaning: 'The Ever-Relenting, Acceptor of Repentance', description: 'He who repeatedly turns to accept the sincere repentance of His servants.', intention: "For one's repentance to be accepted.", abjadValue: 409),
  DivineName(number: 81, arabic: 'المنتقم', transliteration: 'Al-Muntaqim', meaning: 'The Avenger', description: 'He who justly punishes persistent wrongdoing, after giving ample chance to repent.', intention: "To be protected from oppression and wrongdoing.", abjadValue: 630),
  DivineName(number: 82, arabic: 'العفو', transliteration: 'Al-Afuww', meaning: 'The Pardoner', description: 'He who pardons and erases sins entirely, as though they never happened.', intention: "For abundant provision, peace of heart, and forgiveness.", abjadValue: 156),
  DivineName(number: 83, arabic: 'الرؤوف', transliteration: 'Ar-Ra\'uf', meaning: 'The Most Kind', description: 'He who is extremely kind and tender toward His creation.', intention: "For increased compassion, and protection from harm by any creature.", abjadValue: 286),
  DivineName(number: 84, arabic: 'مالك الملك', transliteration: 'Malik-ul-Mulk', meaning: 'The Owner of All Sovereignty', description: 'He who owns all dominion and grants kingship to whomever He wills.', intention: "To protect one's wealth and gains, and to rise in rank, material and spiritual.", abjadValue: 212),
  DivineName(number: 85, arabic: 'ذو الجلال والإكرام', transliteration: 'Dhu-l-Jalali wa-l-Ikram', meaning: 'Lord of Majesty and Generosity', description: 'He who possesses majestic greatness and generous honor at the same time.', intention: "For affairs to proceed with ease, and to be loved by others.", abjadValue: 1100),
  DivineName(number: 86, arabic: 'المقسط', transliteration: 'Al-Muqsit', meaning: 'The Equitable', description: 'He who establishes perfect justice and fairness between all His creation.', intention: "To reconcile spouses, and to be just.", abjadValue: 209),
  DivineName(number: 87, arabic: 'الجامع', transliteration: 'Al-Jami\'', meaning: 'The Gatherer', description: 'He who will gather all of creation together on the Day of Judgment.', intention: "To reconcile estranged parties, and for blessings to gather and multiply.", abjadValue: 114),
  DivineName(number: 88, arabic: 'الغني', transliteration: 'Al-Ghaniyy', meaning: 'The Self-Sufficient, The Rich', description: 'He who is completely self-sufficient, needing absolutely nothing from anyone.', intention: "For true wealth, abundant provision, and to be loved by others.", abjadValue: 1060),
  DivineName(number: 89, arabic: 'المغني', transliteration: 'Al-Mughni', meaning: 'The Enricher', description: 'He who enriches and satisfies the needs of whomever He wills.', intention: "For ease of livelihood, abundant provision, and wealth.", abjadValue: 1100),
  DivineName(number: 90, arabic: 'المانع', transliteration: 'Al-Mani\'', meaning: 'The Preventer, The Withholder', description: 'He who withholds and prevents harm or loss from reaching whomever He wills.', intention: "To be safe from accidents and calamity.", abjadValue: 161),
  DivineName(number: 91, arabic: 'الضار', transliteration: 'Ad-Darr', meaning: 'The One Who Allows Harm (in His wisdom)', description: 'He who, in His wisdom, permits harm or hardship to occur as a trial or consequence.', intention: "To be safe from harmful people, entrusting them to Allah.", abjadValue: 1001),
  DivineName(number: 92, arabic: 'النافع', transliteration: 'An-Nafi\'', meaning: 'The Benefactor', description: 'He who brings benefit and good to whomever He wills.', intention: "To be protected from illness, to find healing, and stay far from harm.", abjadValue: 201),
  DivineName(number: 93, arabic: 'النور', transliteration: 'An-Nur', meaning: 'The Light', description: 'He who is the light of the heavens and the earth, the source of all guidance.', intention: "To see right from wrong, and have a heart filled with light.", abjadValue: 256),
  DivineName(number: 94, arabic: 'الهادي', transliteration: 'Al-Hadi', meaning: 'The Guide', description: 'He who guides hearts to the truth and shows the right way.', intention: "To find the right path, and for one's children not to go astray.", abjadValue: 20),
  DivineName(number: 95, arabic: 'البديع', transliteration: 'Al-Badi\'', meaning: 'The Incomparable Originator', description: 'He who creates in entirely new, unprecedented ways, without copying any model.', intention: "To receive Allah's help, and for beauty, material and spiritual.", abjadValue: 86),
  DivineName(number: 96, arabic: 'الباقي', transliteration: 'Al-Baqi', meaning: 'The Everlasting', description: 'He who remains forever, after everything else ceases to exist.', intention: "For a long, healthy life.", abjadValue: 113),
  DivineName(number: 97, arabic: 'الوارث', transliteration: 'Al-Warith', meaning: 'The Inheritor of All', description: 'He to whom everything returns and belongs after all else perishes.', intention: "For a long life, abundant wealth, honor, and provision.", abjadValue: 707),
  DivineName(number: 98, arabic: 'الرشيد', transliteration: 'Ar-Rashid', meaning: 'The Guide to the Right Path', description: 'He who guides all affairs to their right and proper conclusion.', intention: "For good character, and protection from bad habits.", abjadValue: 514),
  DivineName(number: 99, arabic: 'الصبور', transliteration: 'As-Sabur', meaning: 'The Most Patient', description: 'He who is patient, delaying consequence without ever being unjust or forgetful.', intention: "To finish what one starts with ease, to master one's temper, and to remain patient.", abjadValue: 298),
];

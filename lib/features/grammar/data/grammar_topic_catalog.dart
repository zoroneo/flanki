/// Central repository of canonical grammar section titles and academic topic descriptions.
abstract final class GrammarTopicCatalog {
  static const Map<String, String> titles = {
    'irregularVerbsGuide':
        'Bảng Động từ Bất quy tắc (Irregular Verbs — 9 trang)',
    'gerundsInfinitivesGuide':
        'Bảng Gerunds & Infinitives (V-ing / To-V / O + To-V)',
    'nounVerbDualListGuide': 'List Từ vựng kiêm Động từ & Danh từ trong TOEIC',
    'adjAdvDualListGuide': 'List Từ vựng kiêm Tính từ & Trạng từ trong TOEIC',
    'part1ActionVsState':
        'Công thức Phân biệt Hành động vs. Trạng thái (Part 1)',
    'part2QuestionTypes': 'Phân loại Câu hỏi & Chiến lược Đáp án (Part 2)',
    'presentSimpleForm': 'Công thức thì Hiện tại đơn (Present Simple)',
    'presentSimpleFutureTimeClause':
        'Mệnh đề thời gian chỉ tương lai với Hiện tại đơn',
    'presentContinuousForm':
        'Công thức thì Hiện tại tiếp diễn (Present Continuous)',
    'presentPerfectForm': 'Công thức thì Hiện tại hoàn thành (Present Perfect)',
    'presentPerfectSince': 'Cấu trúc phối thì với Since',
    'presentPerfectContinuousForm': 'Công thức thì Hiện tại hoàn thành tiếp diễn (Present Perfect Continuous)',
    'pastSimpleForm': 'Công thức thì Quá khứ đơn (Past Simple)',
    'pastContinuousForm': 'Công thức thì Quá khứ tiếp diễn (Past Continuous)',
    'pastContinuousInterruption': 'Sơ đồ nối câu When / While trong quá khứ',
    'pastPerfectForm': 'Công thức thì Quá khứ hoàn thành (Past Perfect)',
    'pastPerfectByTheTime': 'Cấu trúc By the time với Quá khứ hoàn thành',
    'pastPerfectContinuousForm':
        'Công thức thì Quá khứ hoàn thành tiếp diễn (Past Perfect Continuous)',
    'futureSimpleForm': 'Công thức thì Tương lai đơn (Future Simple)',
    'futureContinuousForm':
        'Công thức thì Tương lai tiếp diễn (Future Continuous)',
    'futurePerfectForm': 'Công thức thì Tương lai hoàn thành (Future Perfect)',
    'futurePerfectByTheTime': 'Cấu trúc By the time với Tương lai hoàn thành',
    'futurePerfectContinuousForm': 'Công thức thì Tương lai hoàn thành tiếp diễn (Future Perfect Continuous)',
    'passiveSimple': 'Công thức chung Bị động thì Đơn',
    'passiveContinuous': 'Công thức chung Bị động thì Tiếp diễn',
    'passiveFollowers': 'Thành phần theo sau động từ bị động',
    'passivePresentSimple': 'Bị động Hiện tại đơn',
    'passivePresentPerfect': 'Bị động Hiện tại hoàn thành',
    'passivePastSimple': 'Bị động Quá khứ đơn',
    'passivePastPerfect': 'Bị động Quá khứ hoàn thành',
    'passiveFutureSimple': 'Bị động Tương lai đơn',
    'passiveFuturePerfect': 'Bị động Tương lai hoàn thành',
    'passivePresentContinuous': 'Bị động Hiện tại tiếp diễn',
    'passivePresentPerfectContinuous': 'Bị động Hiện tại hoàn thành tiếp diễn',
    'passivePastContinuous': 'Bị động Quá khứ tiếp diễn',
    'passivePastPerfectContinuous': 'Bị động Quá khứ hoàn thành tiếp diễn',
    'passiveFutureContinuous': 'Bị động Tương lai tiếp diễn',
    'passiveFuturePerfectContinuous': 'Bị động Tương lai hoàn thành tiếp diễn',
    'singularNounDeterminers':
        'Từ hạn định & lượng từ đi với Danh từ số ít (N ít)',
    'pluralNounDeterminers':
        'Từ hạn định & lượng từ đi với Danh từ số nhiều (N nhiều)',
    'uncountableNounDeterminers':
        'Từ hạn định & lượng từ đi với Danh từ không đếm được (N kđđ)',
    'sharedQuantifiersAgreement': 'Lượng từ dùng chung & Quy tắc chia động từ',
    'demonstrativePronouns': 'Hòa hợp số ít / số nhiều với Đại từ chỉ định',
    'thoseWhoWhich': 'Cấu trúc đặc biệt Those who / Those which',
    'indefiniteEverPronouns': 'Đại từ bất định & Từ nối mở rộng (-ever)',
    'possessiveAdjVsPronoun':
        'Quy tắc phân biệt Tính từ sở hữu và Đại từ sở hữu',
    'possessiveOwn': 'Công thức nhấn mạnh sở hữu riêng với \'own\'',
    'reflexiveBy': 'Công thức \'tự mình\' với Đại từ phản thân',
    'quantifierSingularNoun':
        'Lượng từ & Từ hạn định đi với Danh từ số ít (N_ÍT)',
    'quantifierPluralNoun':
        'Lượng từ & Từ hạn định đi với Danh từ số nhiều (N_NHIỀU)',
    'quantifierUncountableNoun':
        'Lượng từ & Từ hạn định đi với Danh từ không đếm được (N_KĐĐ)',
    'quantifierSpecialMoreMostNone': 'Trường hợp đặc biệt: More, Most, None',
    'quantifierSpecialAnyHalf': 'Trường hợp đặc biệt: Any, Half',
    'relativePronounSubject': 'Đại từ quan hệ làm Chủ ngữ (Subject)',
    'relativePronounObject': 'Đại từ quan hệ làm Tân ngữ (Object)',
    'noThatRules': '2 trường hợp không dùng THAT',
    'preferThatRules': '2 trường hợp ưu tiên dùng THAT',
    'whoseFormula': 'Cấu trúc đại từ sở hữu WHOSE',
    'reducedRelativeClause': 'Mệnh đề quan hệ rút gọn (Chủ động và Bị động)',
    'relativeAdverbs': 'Trạng từ quan hệ WHY, WHEN, WHERE',
    'gerundPattern': 'Công thức động từ và giới từ theo sau bằng V-ing',
    'infinitivePattern': 'Công thức To-V và O + To-V',
    'bareInfinitivePattern': 'Công thức động từ nguyên mẫu không to (V bare)',
    'causativePattern':
        'Thể sai khiến chủ động và bị động (have / get / make / let)',
    'svaSubjectPrepositionPhrase': 'Hòa hợp chủ-vị khi có cụm giới từ bổ nghĩa',
    'verbRecognitionSuffixes':
        'Đuôi nhận biết Động từ & chức năng đuôi -ed / -ing',
    'bePlusVerbOrAdjForms':
        'Chia dạng từ sau động từ Be (Chủ động, Bị động & Trạng thái)',
    'advBetweenAuxAndParticiple': 'Trạng từ kẹp giữa trợ động từ và phân từ',
    'transitiveVerbAndPrepVing':
        'Ngoại động từ + Tân ngữ & Giới từ + V-ing + Tân ngữ',
    'nounSuffixesPerson': 'Đuôi nhận biết Danh từ chỉ người',
    'nounSuffixesThing': 'Đuôi nhận biết Danh từ chỉ vật / khái niệm',
    'nounPositionDeterminers':
        '3 dấu hiệu vị trí đứng trước Danh từ (Sở hữu cách, ĐTSL, Mạo từ)',
    'nounPositionSyntax':
        'Vị trí Danh từ trong câu (Chủ ngữ, Sau Tính từ, Tân ngữ)',
    'nounCompoundVsAdv': 'Danh từ ghép (Noun + Noun) vs Cụm Danh từ + Trạng từ',
    'prepositionNounVsVing': 'Sau Giới từ: Danh từ thuần vs V-ing + Tân ngữ',
    'bePlusBaseAdj': 'Động từ Be + Tính từ gốc',
    'bePlusVingOrVed': 'Động từ Be + V-ing (chủ động) hoặc V-ed (bị động)',
    'verbPlusNoun': 'Ngoại động từ + Danh từ làm tân ngữ',
    'advPlusVerb': 'Trạng từ đứng trước bổ nghĩa cho Động từ / Phân từ',
    'adjPriorityRule': 'Nguyên tắc ưu tiên chọn Tính từ gốc trước -ing/-ed',
    'adjInNounPhrase': 'Vị trí 1: (Mạo từ) + Tính từ + Danh từ',
    'advPlusAdj': 'Vị trí 2: Trạng từ + Tính từ',
    'linkingVerbsPlusAdj': 'Vị trí 3: 12 Động từ trạng thái (V thái) + Tính từ',
    'makeFindKeepObjectAdj': 'Cấu trúc make / find / keep + Tân ngữ + Tính từ',
    'tenAdverbsRule': 'Phân biệt chọn ADV hay ADJ sau 10 trạng từ đặc biệt',
    'advToAdj': 'Suy luận Tính từ gốc từ Trạng từ',
    'tenAdvRule': 'Quy tắc 10 Trạng từ đặc biệt (so, too, how, more, most, very, as, less, still, quite)',
    'linkingVerbAdjVsAdv': 'Động từ trạng thái (V thái) với Tính từ & Trạng từ',
    'comparativeAdj': 'Công thức Tính từ so sánh hơn',
    'superlativeAdj': 'Công thức Tính từ so sánh nhất',
    'qtyAmong': 'Giới từ mang nghĩa "trong số"',
    'qtyUpToAtLeast': 'Giới từ chỉ giới hạn tối đa / tối thiểu',
    'timeAsOfEffective': 'Thời điểm bắt đầu có hiệu lực',
    'timeAheadPriorInTime': 'Giới từ chỉ thời gian trước hạn & kịp lúc',
    'timeDurationGroup':
        'Nhóm giới từ đi với khoảng thời gian (và khoảng cách)',
    'timePointGroup': 'Nhóm giới từ đi với mốc thời gian',
    'timeUponWhen': 'Cấu trúc tương đương Upon và When',
    'placeSynonymGroups': 'Các cụm giới từ chỉ vị trí đồng nghĩa',
    'placeByFourMeanings': '4 cách dùng trọng tâm của BY',
    'placeThroughoutThrough': 'Phân biệt Throughout và Through',
    'prepAlongWith': 'Cách dùng Along và Along with',
    'prepInsteadOf': 'Phân biệt Instead of, Rather than và Instead',
    'prepExceptGroup': 'Nhóm giới từ mang nghĩa "ngoại trừ"',
    'prepBehalfRegardingRegardless':
        'Cụm giới từ đại diện, liên quan và bất chấp',
    'prepPositionContraryAlikeToward':
        'Phân biệt Giới từ và Trạng từ theo vị trí câu',
    'besideVsBesides': 'Phân biệt Beside và Besides',
    'correlativeConjunctions':
        'Các cặp từ nối cố định (Correlative Conjunctions)',
    'ifType1Inversion': 'IF Loại 1 & Đảo ngữ với SHOULD',
    'ifType2Inversion': 'IF Loại 2 & Đảo ngữ với WERE',
    'ifType3Inversion': 'IF Loại 3 & Đảo ngữ với HAD',
    'ifEquivalents': 'Liên từ thay thế IF & UNLESS',
    'concessionGroup': 'Nhóm chỉ sự nhượng bộ (Mặc dù)',
    'reasonGroup': 'Nhóm chỉ nguyên nhân (Bởi vì)',
    'contrastHowever': 'Nhóm Tuy nhiên & Cấu trúc However + Adj/Adv',
    'resultTherefore': 'Nhóm Kết quả (Vì vậy)',
    'soAndSoThat': 'SO (vì vậy) & SO THAT (để) + Modal Verb',
    'additionGroup': 'Nhóm Bổ sung (Hơn thế nữa / Ngoài ra)',
    'purposeAndConditionAdvanced': 'Từ nối nâng cao: Điều kiện & Mục đích',
    'soSuchTooEnough': 'Cấu trúc mức độ: So/Such...that, Too...to, Enough',
    'whileMeanwhileWhereas': 'While / Meanwhile / Whereas (Trong khi)',
    'sequenceAndComparisonAdvanced':
        'Từ nối trình tự, trích dẫn, tương đồng & đối lập',
    'ifType1': 'IF Loại 1 & Đảo ngữ với SHOULD',
    'ifType2': 'IF Loại 2 & Đảo ngữ với WERE',
    'ifType3': 'IF Loại 3 & Đảo ngữ với HAD',
    'modalBaseForms': 'Cấu trúc chuẩn Modal Verb (Chủ động & Bị động)',
    'obligationAndAbility': 'Nghĩa vụ, Cấm đoán & Khả năng thực chiến',
    'modalPerfectDeduction':
        'Suy đoán quá khứ có căn cứ (Modal Perfect Deduction)',
    'modalPerfectEvaluation': 'Đánh giá, Tiếc nuối & Việc thừa thãi quá khứ',
    'aVsAnSoundRule': 'Quy tắc A / An theo ÂM ĐỌC (Không nhìn mặt chữ)',
    'theIdentificationTriggers': '4 Dấu hiệu bắt buộc chọn THE trong Part 5/6',
    'zeroArticlePatterns': 'Các trường hợp KHÔNG dùng mạo từ (Zero Article)',
    'singularCountableLock': 'Khóa sống còn: Danh từ đếm được số ít & Số lượng',
    'nounClausePositions': '4 vị trí cú pháp của Mệnh đề danh ngữ',
    'whatVsThatRule': 'Quy tắc đếm thành phần: What vs. That',
    'whetherVsIfRule': '4 vị trí BẮT BUỘC dùng Whether (loại If)',
    'wordOrderAndAgreement': 'Trật tự trần thuật & Hòa hợp Chủ - Vị',
    'directVsIndirectOrder': 'Trật tự từ: Câu hỏi Trực tiếp vs. Gián tiếp',
    'subjectVsObjectQuestions': 'Câu hỏi Chủ ngữ vs. Câu hỏi Tân ngữ',
    'standardTagQuestion': 'Câu hỏi đuôi chuẩn & Nhóm bán phủ định',
    'specialTagExceptions': 'Bảng ngoại lệ Câu hỏi đuôi TOEIC kinh điển',
    'fanboysParity': 'Song song với Liên từ đẳng lập (FANBOYS)',
    'correlativeSymmetry': 'Đối xứng với Cặp liên từ tương quan',
    'comparativeParallelism': 'Song song trong So sánh & Đối chiếu',
    'prepositionAndVoiceParity': 'Bảo toàn Giới từ & Thể (Active/Passive)',
    'activeBareInfinitive': 'Nhóm chủ động + V_bare (Have / Make / Let)',
    'activeToInfinitive': 'Nhóm chủ động + to-V (Get / Help)',
    'passiveCausative': 'Cầu khiến bị động (Have / Get + Vật + V3/ed)',
    'passiveMakeAndLet': 'Bị động của Make & Let trong đề TOEIC',
    'mandativeSubjunctive':
        'Giả định thức mệnh lệnh (Sau Động từ / Tính từ / Danh từ yêu cầu)',
    'wishAndIfOnly': 'Câu ước & Giả định trái thực tế (Wish / If only)',
    'wouldRatherAndTime':
        'Cấu trúc Would rather (2 chủ ngữ) & It is (high/about) time',
    'asIfAndAsThough': 'Giả định như thể là (As if / As though)',
    'negativeAdverbsInversion':
        'Đảo ngữ với Trạng từ Phủ định (Never, Seldom, Rarely, Little)',
    'correlativeNegativeInversion': 'Đảo ngữ 2 Mệnh đề Tương hỗ (No sooner... than, Hardly... when, Not only... but also)',
    'onlyAndNotUntilInversion':
        'Đảo ngữ Trễ ở Mệnh đề Chính (Not until, Only after / when / by / if)',
    'cleftSentences': 'Câu chẻ Nhấn mạnh (It-Cleft, Wh-Cleft & All-Cleft)',
    'participleModifiersAndReduction':
        'Phân từ bổ nghĩa & Rút gọn mệnh đề (V-ing vs. V3/V-ed)',
    'phrasalVerbPlacement':
        'Vị trí tân ngữ Cụm động từ (Tách rời vs. Không tách rời)',
    'toPrepositionCollocations':
        'Cụm 3 thành phần & Cụm giới từ "to" + V-ing / Danh từ',
    'coreToeicVerbCollocations':
        'Bộ Collocations & Cụm giới từ ăn điểm nhanh TOEIC Part 5/6',
  };
}

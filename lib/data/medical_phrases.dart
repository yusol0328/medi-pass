// [담당: 김가현] 기능 ① 오프라인 비상 의료 카드 - 미리 번역된 문장 데이터
//
// 핵심 아이디어: 인터넷 번역기는 오프라인에서 못 쓰므로,
// 사용자는 항목을 "선택"하고, 앱은 미리 번역·저장된 문장을 보여 주고 읽어 준다.
// 지원 언어: ko(표시용), en, ja, zh, vi, th

typedef Tr = Map<String, String>;

class MedicalPhrases {
  static const List<String> languages = ['en', 'ja', 'zh', 'vi', 'th'];

  static const Map<String, String> ttsLocale = {
    'en': 'en-US',
    'ja': 'ja-JP',
    'zh': 'zh-CN',
    'vi': 'vi-VN',
    'th': 'th-TH',
  };

  static const Map<String, String> langNameKo = {
    'en': '영어',
    'ja': '일본어',
    'zh': '중국어',
    'vi': '베트남어',
    'th': '태국어',
  };

  // ── 카드 공통 문구 ─────────────────────────────
  static const Tr intro = {
    'ko': '저는 한국에서 온 여행자입니다. 의료 도움이 필요합니다. 아래 제 의료 정보를 읽어 주세요.',
    'en':
        'I am a traveler from Korea. I need medical help. Please read my medical information below.',
    'ja': '私は韓国からの旅行者です。医療の助けが必要です。下の医療情報を読んでください。',
    'zh': '我是来自韩国的游客。我需要医疗帮助。请阅读下面的医疗信息。',
    'vi':
        'Tôi là khách du lịch đến từ Hàn Quốc. Tôi cần được giúp đỡ y tế. Vui lòng đọc thông tin y tế của tôi bên dưới.',
    'th':
        'ฉันเป็นนักท่องเที่ยวจากเกาหลี ฉันต้องการความช่วยเหลือทางการแพทย์ กรุณาอ่านข้อมูลทางการแพทย์ของฉันด้านล่าง',
  };

  static const Tr bloodType = {
    'ko': '혈액형',
    'en': 'Blood type',
    'ja': '血液型',
    'zh': '血型',
    'vi': 'Nhóm máu',
    'th': 'กรุ๊ปเลือด',
  };
  static const Tr conditionsTitle = {
    'ko': '기저질환',
    'en': 'Medical conditions',
    'ja': '持病',
    'zh': '基础疾病',
    'vi': 'Bệnh nền',
    'th': 'โรคประจำตัว',
  };
  static const Tr allergiesTitle = {
    'ko': '알레르기',
    'en': 'Allergies',
    'ja': 'アレルギー',
    'zh': '过敏',
    'vi': 'Dị ứng',
    'th': 'อาการแพ้',
  };
  static const Tr medicationsTitle = {
    'ko': '복용 약물',
    'en': 'Current medications',
    'ja': '服用中の薬',
    'zh': '正在服用的药物',
    'vi': 'Thuốc đang dùng',
    'th': 'ยาที่ใช้อยู่',
  };
  static const Tr emergencyContact = {
    'ko': '비상 연락처',
    'en': 'Emergency contact',
    'ja': '緊急連絡先',
    'zh': '紧急联系人',
    'vi': 'Liên hệ khẩn cấp',
    'th': 'ผู้ติดต่อฉุกเฉิน',
  };
  static const Tr none = {
    'ko': '없음',
    'en': 'None',
    'ja': 'なし',
    'zh': '无',
    'vi': 'Không có',
    'th': 'ไม่มี',
  };
  static const Tr unknown = {
    'ko': '모름',
    'en': 'Unknown',
    'ja': '不明',
    'zh': '不详',
    'vi': 'Không rõ',
    'th': 'ไม่ทราบ',
  };
  static const Tr callAmbulance = {
    'ko': '구급차를 불러 주세요.',
    'en': 'Please call an ambulance.',
    'ja': '救急車を呼んでください。',
    'zh': '请叫救护车。',
    'vi': 'Làm ơn gọi xe cấp cứu.',
    'th': 'กรุณาเรียกรถพยาบาล',
  };

    static const Tr moreOnScreen = {
    'ko': '추가 정보는 화면을 봐 주세요.',
    'en': 'Please see the screen for additional information.',
    'ja': '追加の情報は画面をご覧ください。',
    'zh': '更多信息请看屏幕。',
    'vi': 'Vui lòng xem màn hình để biết thêm thông tin.',
    'th': 'กรุณาดูข้อมูลเพิ่มเติมบนหน้าจอ',
  };

  static const Tr enteredByTraveler = {
    'ko': '* 여행자가 직접 입력한 항목입니다 (번역되지 않음)',
    'en': '* Written by the traveler (not translated)',
    'ja': '※ 旅行者が入力した項目です（翻訳なし）',
    'zh': '※ 旅客自行填写的内容（未翻译）',
    'vi': '* Do du khách tự nhập (chưa dịch)',
    'th': '* ผู้เดินทางกรอกเอง (ไม่ได้แปล)',
  };

  // ── 선택형 항목 (④ 체크리스트에서 선택) ─────────────
  static const Map<String, Tr> conditions = {
    'hypertension': {
      'ko': '고혈압',
      'en': 'Hypertension',
      'ja': '高血圧',
      'zh': '高血压',
      'vi': 'Tăng huyết áp',
      'th': 'ความดันโลหิตสูง'
    },
    'diabetes': {
      'ko': '당뇨병',
      'en': 'Diabetes',
      'ja': '糖尿病',
      'zh': '糖尿病',
      'vi': 'Tiểu đường',
      'th': 'เบาหวาน'
    },
    'asthma': {
      'ko': '천식',
      'en': 'Asthma',
      'ja': '喘息',
      'zh': '哮喘',
      'vi': 'Hen suyễn',
      'th': 'หอบหืด'
    },
    'heart': {
      'ko': '심장질환',
      'en': 'Heart disease',
      'ja': '心臓病',
      'zh': '心脏病',
      'vi': 'Bệnh tim',
      'th': 'โรคหัวใจ'
    },
    'epilepsy': {
      'ko': '뇌전증',
      'en': 'Epilepsy',
      'ja': 'てんかん',
      'zh': '癫痫',
      'vi': 'Động kinh',
      'th': 'โรคลมชัก'
    },
    'kidney': {
      'ko': '신장질환',
      'en': 'Kidney disease',
      'ja': '腎臓病',
      'zh': '肾病',
      'vi': 'Bệnh thận',
      'th': 'โรคไต'
    },
  };

  static const Map<String, Tr> allergies = {
    'penicillin': {
      'ko': '페니실린',
      'en': 'Penicillin',
      'ja': 'ペニシリン',
      'zh': '青霉素',
      'vi': 'Penicillin',
      'th': 'เพนิซิลลิน'
    },
    'aspirin': {
      'ko': '아스피린',
      'en': 'Aspirin',
      'ja': 'アスピリン',
      'zh': '阿司匹林',
      'vi': 'Aspirin',
      'th': 'แอสไพริน'
    },
    'peanut': {
      'ko': '땅콩',
      'en': 'Peanuts',
      'ja': 'ピーナッツ',
      'zh': '花生',
      'vi': 'Đậu phộng',
      'th': 'ถั่วลิสง'
    },
    'shellfish': {
      'ko': '갑각류(새우·게)',
      'en': 'Shellfish (shrimp, crab)',
      'ja': '甲殻類（エビ・カニ）',
      'zh': '甲壳类（虾、蟹）',
      'vi': 'Hải sản có vỏ (tôm, cua)',
      'th': 'สัตว์มีเปลือก (กุ้ง ปู)'
    },
    'egg': {
      'ko': '달걀',
      'en': 'Eggs',
      'ja': '卵',
      'zh': '鸡蛋',
      'vi': 'Trứng',
      'th': 'ไข่'
    },
    'milk': {
      'ko': '우유',
      'en': 'Milk',
      'ja': '牛乳',
      'zh': '牛奶',
      'vi': 'Sữa',
      'th': 'นม'
    },
  };

  static const Map<String, Tr> medications = {
    'bp_med': {
      'ko': '혈압약',
      'en': 'Blood pressure medication',
      'ja': '降圧薬',
      'zh': '降压药',
      'vi': 'Thuốc huyết áp',
      'th': 'ยาลดความดันโลหิต'
    },
    'insulin': {
      'ko': '인슐린',
      'en': 'Insulin',
      'ja': 'インスリン',
      'zh': '胰岛素',
      'vi': 'Insulin',
      'th': 'อินซูลิน'
    },
    'oral_diabetes': {
      'ko': '당뇨약(먹는 약)',
      'en': 'Oral diabetes medication',
      'ja': '糖尿病の飲み薬',
      'zh': '口服降糖药',
      'vi': 'Thuốc tiểu đường dạng uống',
      'th': 'ยาเบาหวานชนิดรับประทาน'
    },
    'anticoagulant': {
      'ko': '항응고제(피 묽게 하는 약)',
      'en': 'Anticoagulant (blood thinner)',
      'ja': '抗凝固薬',
      'zh': '抗凝血药',
      'vi': 'Thuốc chống đông máu',
      'th': 'ยาต้านการแข็งตัวของเลือด'
    },
    'inhaler': {
      'ko': '천식 흡입기',
      'en': 'Asthma inhaler',
      'ja': '喘息用吸入薬',
      'zh': '哮喘吸入剂',
      'vi': 'Thuốc hít hen suyễn',
      'th': 'ยาพ่นหอบหืด'
    },
    'anticonvulsant': {
      'ko': '항경련제',
      'en': 'Anticonvulsant',
      'ja': '抗てんかん薬',
      'zh': '抗癫痫药',
      'vi': 'Thuốc chống động kinh',
      'th': 'ยากันชัก'
    },
  };

  static const Map<String, Tr> companions = {
    'elderly': {'ko': '노약자(65세 이상)', 'en': 'Elderly (65+)'},
    'infant': {'ko': '영유아', 'en': 'Infant / toddler'},
    'pregnant': {'ko': '임산부', 'en': 'Pregnant woman'},
  };


  // ── 응급 탭: 증상 문장 (03 심화 - 증상을 현지 언어 음성으로) ─────
  // [피드백 반영 - 김가현] 8개 → 16개 (신체 부위·증상 추가)
  // 순서 = 화면 순서. 위험 증상(redFlagSymptoms) 4개를 맨 앞에 둔다.
  // ⚠️ 새로 추가한 8개 문장은 발표 전 원어민·번역 검수 필요
  static const Map<String, Tr> symptoms = {
<<<<<<< HEAD
    'chest': {'ko': '가슴이 아파요', 'en': 'I have chest pain.', 'ja': '胸が痛いです。', 'zh': '我胸口疼。', 'vi': 'Tôi bị đau ngực.', 'th': 'ฉันเจ็บหน้าอก'},
    'breath': {'ko': '숨쉬기 힘들어요', 'en': 'I have difficulty breathing.', 'ja': '息が苦しいです。', 'zh': '我呼吸困难。', 'vi': 'Tôi khó thở.', 'th': 'ฉันหายใจลำบาก'},
    'bleeding': {'ko': '피가 많이 나요', 'en': 'I am bleeding heavily.', 'ja': '出血がひどいです。', 'zh': '我出血很严重。', 'vi': 'Tôi bị chảy máu nhiều.', 'th': 'ฉันเลือดออกมาก'},
    'faint': {'ko': '일행이 쓰러졌어요', 'en': 'My companion has collapsed and is unconscious.', 'ja': '同行者が倒れて意識がありません。', 'zh': '我的同伴晕倒了，失去了意识。', 'vi': 'Người đi cùng tôi bị ngất và bất tỉnh.', 'th': 'เพื่อนร่วมทางของฉันล้มลงและหมดสติ'},
    'fever': {'ko': '열이 높아요', 'en': 'I have a high fever.', 'ja': '高熱があります。', 'zh': '我发高烧。', 'vi': 'Tôi bị sốt cao.', 'th': 'ฉันมีไข้สูง'},
    'headache': {'ko': '머리가 아파요', 'en': 'I have a headache.', 'ja': '頭が痛いです。', 'zh': '我头疼。', 'vi': 'Tôi bị đau đầu.', 'th': 'ฉันปวดหัว'},
    'dizzy': {'ko': '어지러워요', 'en': 'I feel dizzy.', 'ja': 'めまいがします。', 'zh': '我头晕。', 'vi': 'Tôi bị chóng mặt.', 'th': 'ฉันเวียนหัว'},
    'stomach': {'ko': '배가 아파요', 'en': 'I have a stomach ache.', 'ja': 'お腹が痛いです。', 'zh': '我肚子疼。', 'vi': 'Tôi bị đau bụng.', 'th': 'ฉันปวดท้อง'},
    'diarrhea': {'ko': '설사를 해요', 'en': 'I have diarrhea.', 'ja': '下痢をしています。', 'zh': '我拉肚子。', 'vi': 'Tôi bị tiêu chảy.', 'th': 'ฉันท้องเสีย'},
    'vomit': {'ko': '구토를 해요', 'en': 'I am vomiting.', 'ja': '吐いています。', 'zh': '我呕吐。', 'vi': 'Tôi bị nôn.', 'th': 'ฉันอาเจียน'},
    'allergic': {'ko': '알레르기 반응이 있어요', 'en': 'I am having an allergic reaction.', 'ja': 'アレルギー反応が出ています。', 'zh': '我出现了过敏反应。', 'vi': 'Tôi bị phản ứng dị ứng.', 'th': 'ฉันมีอาการแพ้'},
    'rash': {'ko': '피부에 두드러기가 났어요', 'en': 'I have a skin rash.', 'ja': '皮膚に発疹が出ました。', 'zh': '我皮肤起了疹子。', 'vi': 'Tôi bị phát ban trên da.', 'th': 'ฉันมีผื่นขึ้นที่ผิวหนัง'},
    'burn': {'ko': '화상을 입었어요', 'en': 'I have a burn.', 'ja': 'やけどをしました。', 'zh': '我烧伤了。', 'vi': 'Tôi bị bỏng.', 'th': 'ฉันมีแผลไฟไหม้'},
    'injury': {'ko': '다쳤어요', 'en': 'I am injured.', 'ja': 'けがをしました。', 'zh': '我受伤了。', 'vi': 'Tôi bị thương.', 'th': 'ฉันได้รับบาดเจ็บ'},
    'leg': {'ko': '다리가 아파요', 'en': 'My leg hurts.', 'ja': '足が痛いです。', 'zh': '我腿疼。', 'vi': 'Tôi bị đau chân.', 'th': 'ฉันปวดขา'},
    'toothache': {'ko': '이가 아파요', 'en': 'I have a toothache.', 'ja': '歯が痛いです。', 'zh': '我牙疼。', 'vi': 'Tôi bị đau răng.', 'th': 'ฉันปวดฟัน'},
  };

  static const Map<String, String> symptomIcons = {
    'chest': '💔', 'breath': '😮‍💨', 'bleeding': '🩸', 'faint': '🚨',
    'fever': '🌡️', 'headache': '🤕', 'dizzy': '😵‍💫', 'stomach': '🤢',
    'diarrhea': '🚽', 'vomit': '🤮', 'allergic': '⚠️', 'rash': '🔴',
    'burn': '🔥', 'injury': '🩹', 'leg': '🦵', 'toothache': '🦷',
=======
    'stomach': {
      'ko': '배가 아파요',
      'en': 'I have a stomach ache.',
      'ja': 'お腹が痛いです。',
      'zh': '我肚子疼。',
      'vi': 'Tôi bị đau bụng.',
      'th': 'ฉันปวดท้อง'
    },
    'diarrhea': {
      'ko': '설사를 해요',
      'en': 'I have diarrhea.',
      'ja': '下痢をしています。',
      'zh': '我拉肚子。',
      'vi': 'Tôi bị tiêu chảy.',
      'th': 'ฉันท้องเสีย'
    },
    'vomit': {
      'ko': '구토를 해요',
      'en': 'I am vomiting.',
      'ja': '吐いています。',
      'zh': '我呕吐。',
      'vi': 'Tôi bị nôn.',
      'th': 'ฉันอาเจียน'
    },
    'fever': {
      'ko': '열이 높아요',
      'en': 'I have a high fever.',
      'ja': '高熱があります。',
      'zh': '我发高烧。',
      'vi': 'Tôi bị sốt cao.',
      'th': 'ฉันมีไข้สูง'
    },
    'headache': {
      'ko': '머리가 아파요',
      'en': 'I have a headache.',
      'ja': '頭が痛いです。',
      'zh': '我头疼。',
      'vi': 'Tôi bị đau đầu.',
      'th': 'ฉันปวดหัว'
    },
    'chest': {
      'ko': '가슴이 아파요',
      'en': 'I have chest pain.',
      'ja': '胸が痛いです。',
      'zh': '我胸口疼。',
      'vi': 'Tôi bị đau ngực.',
      'th': 'ฉันเจ็บหน้าอก'
    },
    'breath': {
      'ko': '숨쉬기 힘들어요',
      'en': 'I have difficulty breathing.',
      'ja': '息が苦しいです。',
      'zh': '我呼吸困难。',
      'vi': 'Tôi khó thở.',
      'th': 'ฉันหายใจลำบาก'
    },
    'injury': {
      'ko': '다쳤어요',
      'en': 'I am injured.',
      'ja': 'けがをしました。',
      'zh': '我受伤了。',
      'vi': 'Tôi bị thương.',
      'th': 'ฉันได้รับบาดเจ็บ'
    },
  };

  static const Map<String, String> symptomIcons = {
    'stomach': '🤢',
    'diarrhea': '🚽',
    'vomit': '🤮',
    'fever': '🌡️',
    'headache': '🤕',
    'chest': '💔',
    'breath': '😮‍💨',
    'injury': '🩹',
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
  };

  /// 위험 증상: 누르면 문장과 함께 "구급차 바로 부르기"를 크게 보여 준다.
  /// 앱이 진단하는 것이 아니라, 정해진 목록에 따라 똑같이 안내할 뿐이다.
  static const Set<String> redFlagSymptoms = {'chest', 'breath', 'bleeding', 'faint'};

  /// 선택된 id 목록을 해당 언어 문자열 목록으로 변환
  static List<String> translateAll(
      Map<String, Tr> table, List<String> ids, String lang) {
    return ids
        .where(table.containsKey)
        .map((id) => table[id]![lang] ?? table[id]!['en']!)
        .toList();
  }

  /// 복용 약 선택 팝업에서 보여 줄 분류
  static const Map<String, List<String>> medicationGroups = {
    '혈압·심장': ['bp_med', 'anticoagulant'],
    '당뇨': ['insulin', 'oral_diabetes'],
    '호흡기': ['inhaler'],
    '신경계': ['anticonvulsant'],
  };
}

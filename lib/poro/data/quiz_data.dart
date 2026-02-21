import '../models/quiz_model.dart';

// Questions
final List<Question> questions = [
  Question(
    text: '주로 어디서 싸우는 것을 좋아하나요?',
    answers: [
      Answer(text: '혼자서 상대와 1:1로 맞붙고 싶어', scores: {'Top': 3, 'Mid': 2, 'Solo': 3}),
      Answer(text: '맵 전체를 돌아다니며 돕고 싶어', scores: {'Jungle': 3, 'Support': 1, 'Team': 2}),
      Answer(text: '팀원과 함께 라인에 서고 싶어', scores: {'Bot': 3, 'Support': 3, 'Team': 3}),
    ],
  ),
  Question(
    text: '어떤 방식의 전투를 선호하나요?',
    answers: [
      Answer(text: '가까이 붙어서 때리는 근거리', scores: {'Melee': 3, 'Tank': 1}),
      Answer(text: '멀리서 안전하게 공격하는 원거리', scores: {'Ranged': 3, 'Mage': 1, 'ADC': 2}),
    ],
  ),
  Question(
    text: '게임에서 당신의 역할은?',
    answers: [
      Answer(text: '내가 주인공이야! 강력한 데미지', scores: {'Damage': 3, 'Carry': 3}),
      Answer(text: '팀을 지키고 판을 만드는 플레이', scores: {'Tank': 3, 'Utility': 3, 'Support': 2}),
    ],
  ),
  Question(
    text: '조작 난이도는 어떤 게 좋나요?',
    answers: [
      Answer(text: '쉽고 강력한 스킬셋', scores: {'Simple': 3}),
      Answer(text: '화려하고 복잡한 피지컬', scores: {'Complex': 3}),
    ],
  ),
];

// Champions
final List<Champion> champions = [
  Champion(
    name: '가렌 (Garen)',
    role: 'Top',
    description: '데마시아의 힘! 쉽고 강력한 근접 전사입니다. 단단하고 셉니다.',
    imageUrl: 'assets/garen.png',
    attributes: {'Top': 3, 'Melee': 3, 'Tank': 2, 'Damage': 2, 'Simple': 3, 'Solo': 2},
  ),
  Champion(
    name: '아리 (Ahri)',
    role: 'Mid',
    description: '매혹적인 구미호 마법사입니다. 기동성이 좋고 스킬 연계가 중요합니다.',
    imageUrl: 'assets/ahri.png',
    attributes: {'Mid': 3, 'Ranged': 3, 'Mage': 3, 'Damage': 3, 'Complex': 1, 'Solo': 2},
  ),
  Champion(
    name: '마스터 이 (Master Yi)',
    role: 'Jungle',
    description: '우주류 검술의 달인. 빠르게 적을 베어버리는 암살자형 정글러입니다.',
    imageUrl: 'assets/yi.png',
    attributes: {'Jungle': 3, 'Melee': 3, 'Damage': 3, 'Carry': 3, 'Simple': 2, 'Team': 1},
  ),
  Champion(
    name: '징크스 (Jinx)',
    role: 'Bot (ADC)',
    description: '난장판을 좋아하는 원거리 딜러. 후반 캐리력이 엄청납니다.',
    imageUrl: 'assets/jinx.png',
    attributes: {'Bot': 3, 'Ranged': 3, 'ADC': 3, 'Damage': 3, 'Carry': 3, 'Simple': 1, 'Team': 2},
  ),
  Champion(
    name: '레오나 (Leona)',
    role: 'Support',
    description: '태양의 화신. 단단한 몸으로 적을 묶고 아군을 보호합니다.',
    imageUrl: 'assets/leona.png',
    attributes: {'Support': 3, 'Melee': 3, 'Tank': 3, 'Utility': 2, 'Simple': 2, 'Team': 3},
  ),
  Champion(
    name: '야스오 (Yasuo)',
    role: 'Mid/Top',
    description: '바람의 검객. 화려한 플레이가 가능하지만 숙련도가 필요합니다.',
    imageUrl: 'assets/yasuo.png',
    attributes: {'Mid': 2, 'Top': 2, 'Melee': 3, 'Damage': 3, 'Complex': 3, 'Solo': 2},
  ),
  Champion(
    name: '쓰레쉬 (Thresh)',
    role: 'Support',
    description: '지옥의 간수. 다재다능한 스킬로 변수를 창출하는 서포터입니다.',
    imageUrl: 'assets/thresh.png',
    attributes: {'Support': 3, 'Ranged': 1, 'Utility': 3, 'Complex': 3, 'Team': 3},
  ),
];

Champion getRecommendation(List<Answer> selectedAnswers) {
  // Calculate total score for each attribute based on answers
  Map<String, int> userProfile = {};

  for (var answer in selectedAnswers) {
    answer.scores.forEach((key, value) {
      userProfile[key] = (userProfile[key] ?? 0) + value;
    });
  }

  // Find the champion with the highest similarity score
  Champion? bestMatch;
  int highestScore = -1;

  for (var champion in champions) {
    int currentScore = 0;
    champion.attributes.forEach((key, value) {
      if (userProfile.containsKey(key)) {
        currentScore += (userProfile[key]! * value);
      }
    });

    if (currentScore > highestScore) {
      highestScore = currentScore;
      bestMatch = champion;
    }
  }

  return bestMatch ?? champions[0]; // Fallback to Garen
}

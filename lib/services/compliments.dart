
import 'dart:math';

class ComplimentService {
  static final _random = Random();

  static const List<String> excellentCompliments = [
    "Textbook perfection! That was a world-class delivery.",
    "Unbelievable form! That's how the pros do it.",
    "Absolutely flawless. A joy to watch!",
    "Your technique is impeccable. Keep it up!",
    "That was a masterclass in bowling. Outstanding!",
    "Picture-perfect execution. You're a natural!",
    "Exceptional work! You've clearly mastered the art.",
    "That's the kind of form that wins matches. Brilliant!",
    "Stunning! Your consistency is remarkable.",
    "You're in a league of your own. That was superb."
  ];

  static const List<String> goodCompliments = [
    "Great effort! Your form is looking very solid.",
    "That's a strong delivery. Just a few minor tweaks needed.",
    "Excellent work! You're getting better with every ball.",
    "Very impressive! Your technique is really coming along.",
    "Good, solid action. Keep practicing and you'll be unstoppable.",
    "You're on the right track. That was a quality delivery.",
    "Nice one! The fundamentals are all there.",
    "You're showing great potential. Keep up the hard work.",
    "A very respectable delivery. Well done!",
    "That's the spirit! Your form is looking sharp."
  ];

  static const List<String> averageCompliments = [
    "A decent start. Let's work on refining your technique.",
    "Not bad at all. There's room for improvement, but the effort is there.",
    "A solid attempt. Let's focus on consistency.",
    "You're getting there. Keep your focus on the key movements.",
    "A good foundation to build upon. Let's keep practicing.",
    "Okay, let's analyze that. We can make a few adjustments.",
    "That's a learning opportunity. Let's see what we can improve.",
    "The intent was good. Now let's polish the execution.",
    "Keep your head up. Every ball is a chance to get better.",
    "Don't worry about the result, focus on the process."
  ];

  static String getCompliment(double score) {
    if (score >= 90) {
      return excellentCompliments[_random.nextInt(excellentCompliments.length)];
    } else if (score >= 70) {
      return goodCompliments[_random.nextInt(goodCompliments.length)];
    } else {
      return averageCompliments[_random.nextInt(averageCompliments.length)];
    }
  }
}

import 'dart:math';

class Game {
  static const int min = 1;
  static const int max = 100;
  late int guessNumber;

  Game() {
    guessNumber = Random().nextInt(max) +
        min; // Rasgele sayıyı min ile max arasında alın.
  }

  Result nextMove(int userInput) {
    //kullanıcı girişinin geçerli olup olmadığını kontrol edin
    if (userInput < min || userInput > max) {
      return Result.INVALID_INPUT;
    }

    //kullanıcı girişini tahmin edilen sayı ile karşılaştırın
    //ve eşleşmemişse ipucunu sağlayın.
    if (userInput == guessNumber) {
      return Result.CORRECT;
    } else {
      if (userInput > guessNumber) {
        return Result.HIGHER;
      } else {
        return Result.LOWER;
      }
    }
  }
}

//sonucun durumu ile ilgili bilgi veren kod
enum Result { CORRECT, HIGHER, LOWER, INVALID_INPUT, NO_MOVES }
//DOĞRU, YÜKSEK, ALT, GEÇERSİZ GİRİŞ, HAREKET YOK


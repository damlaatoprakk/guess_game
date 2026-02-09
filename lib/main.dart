import 'package:flutter/material.dart';
import 'dart:math';
//Düzgün bir şekilde Random sınıfını içe aktarmak için,
//dart:math kütüphanesini içe aktarmalıyız.

import 'package:confetti/confetti.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: GameWidget(),
  ));
}

class GameWidget extends StatefulWidget {
  const GameWidget({super.key});

  @override
  State<GameWidget> createState() => _GameWidgetState();
}

class _GameWidgetState extends State<GameWidget> {
  Color upArrowColor = Colors.grey; // Varsayılan olarak gri yukarı ok rengi
  Color downArrowColor = Colors.grey; // Varsayılan olarak gri aşağı ok rengi
  TextEditingController userInputController = TextEditingController();

  String message =
      ""; //message değişkenini ekledim ve başlangıç değerini atadım

  //1 ile 100 arasında tam sayıları rastgele bir şekilde üretecektir.
  int randomNumber = Random().nextInt(100) + 1;

  bool guessCorrect = false;
  bool isGameStarted = false; //oyun başlamadı şuan
  bool isGameWon = false; // Oyunun kazanılıp kazanılmadığını izler

  static const int totalMoves = 15; // Belirli hamle sayısı
  int remainingMoves = totalMoves; // Kalan hamle sayısı
  int moveCount = 0; // Hamle sayısını başlangıçta 0 olarak ayarladım

  GameStatus gameStatus = GameStatus.notStarted;

  late ConfettiController _controllerCenter; //konfetiyi tanımladık.

  void initState() {
    super.initState();
    _controllerCenter =
        ConfettiController(duration: const Duration(seconds: 10));
  }

  @override
  void dispose() {
    _controllerCenter.dispose();
    super.dispose();
  }

  /// A custom Path to paint stars.
  Path drawStar(Size size) {
    // Method to convert degree to radians
    double degToRad(double deg) => deg * (pi / 180.0);

    const numberOfPoints = 5;
    final halfWidth = size.width / 2;
    final externalRadius = halfWidth;
    final internalRadius = halfWidth / 2.5;
    final degreesPerStep = degToRad(360 / numberOfPoints);
    final halfDegreesPerStep = degreesPerStep / 2;
    final path = Path();
    final fullAngle = degToRad(360);
    path.moveTo(size.width, halfWidth);

    for (double step = 0; step < fullAngle; step += degreesPerStep) {
      path.lineTo(halfWidth + externalRadius * cos(step),
          halfWidth + externalRadius * sin(step));
      path.lineTo(halfWidth + internalRadius * cos(step + halfDegreesPerStep),
          halfWidth + internalRadius * sin(step + halfDegreesPerStep));
    }
    path.close();
    return path;
  }

  void compareNumbers(int userNumber) {
    if (!guessCorrect) {
      moveCount++; // Her tahminde hamle sayısını artır
      remainingMoves--; // Her tahminde kalan hamle sayısını azalt
      if (userNumber < randomNumber) {
        setState(() {
          upArrowColor = Colors
              .green; // Kullanıcının girdiği sayı rastgele sayıdan küçükse yukarı ok rengini kırmızı yap
          downArrowColor = Colors.grey; // Aşağı oku gri yap
          message = "Daha büyük bir sayı tahmin edin.";
          userInputController
              .clear(); // Tahmin yanlış olduğunda metin kutusunu temizle
          guessCorrect = false;
        });
      } else if (userNumber > randomNumber) {
        setState(() {
          upArrowColor = Colors.grey; // Yukarı oku gri yap
          downArrowColor = Colors
              .red; // Kullanıcının girdiği sayı rastgele sayıdan büyükse aşağı ok rengini kırmızı yap
          message = "Daha küçük bir sayı tahmin edin.";
          userInputController
              .clear(); // Tahmin yanlış olduğunda metin kutusunu temizle
          guessCorrect = false;
        });
      } else {// Eşitlik durumu eklenmiştir.        
        setState(() {
          upArrowColor = Colors.grey; // Yukarı oku gri yap
          downArrowColor = Colors.grey; // Aşağı oku gri yap
          guessCorrect =
              true; // Tahmin doğru olduğunda kullanıcının yeni tahmin yapmasına izin ver
          isGameWon = true; // Oyun kazanıldığında isGameWon'u true yap
          showResultDialog(context);
        });
      }
      if (remainingMoves == 0 && !isGameWon) {
        showResultDialog(context);
      }
    }
  }

  void showInvalidInputAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Geçersiz Giriş"),
          content: Text("Lütfen 1 ile 100 arasında bir sayı girin."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Uyarıyı kapat
              },
              child: Text("Tamam"),
            ),
          ],
        );
      },
    );
  }

  void handleCheckIconPressed() {
    if (!guessCorrect) {
      int? userNumber = int.tryParse(userInputController.text);
      if (userNumber != null && userNumber >= 1 && userNumber <= 100) {
        compareNumbers(userNumber);
      } else {
        showInvalidInputAlert(context);
      }
    }
  }

  void _showResultDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isGameWon ? "Tebrikler!" : "Üzgünüz!"),
          content: Text(
            isGameWon
                ? "$moveCount Hamlede bildiniz."
                : "Oyunu kaybettiniz. Doğru cevap $randomNumber idi.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                resetGame();
                Navigator.of(context).pop();
              },
              child: Text("Tekrar Oyna"),
            ),
          ],
        );
      },
    ).then((_) {
      if (isGameWon) {
        // Oyun kazanıldığında Confetti animasyonunu başlatın
        _controllerCenter.play();
      }
    });
  }

  void showResultDialog(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => GameOverPage(
        isGameWon: isGameWon,
        moveCount: moveCount,
        randomNumber: randomNumber,
      ),
    ));
  }

  void resetGame() {
    setState(() {
      upArrowColor = Colors.grey;
      downArrowColor = Colors.grey;
      message = "";
      randomNumber = Random().nextInt(100) + 1;
      guessCorrect = false;
      isGameStarted = false;
      remainingMoves = totalMoves;
      moveCount = 0;
      isGameWon = false; //Oyunun kazanma durumunu sıfırla
    });
  }

  void startGame() {
    setState(() {
      isGameStarted = true;
      gameStatus = GameStatus.inProgress; // Oyun başladığında durumu güncelle
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tahmin Et"),
        backgroundColor: Colors.amber,
      ),
      body: gameStatus == GameStatus.notStarted
          ? Container(
              alignment: Alignment.center,
              color: Colors.amber[100],
              padding: EdgeInsets.all(15),
              child: Center(
                child: ElevatedButton(
                  onPressed: startGame,
                  child: Text('Play'),
                ),
              ),
            )
          : Container(
              alignment: Alignment.center,
              color: Colors.amber[100],
              padding: EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 70),
                              hintText: "1 ile 100 arasında bir sayı girin."),
                          onSubmitted: (String? input) {
                            if (!guessCorrect) {
                              int? userNumber = int.tryParse(input ?? "");
                              if (userNumber != null &&
                                  userNumber >= 1 &&
                                  userNumber <= 100) {
                                compareNumbers(userNumber);
                              } else {
                                //geçersiz giriş uyarını göster
                                showInvalidInputAlert(context);
                              }
                            }
                          },
                          controller:
                              userInputController, // TextField için bir controller ekleyin
                          keyboardType: TextInputType
                              .number, // Klavyenin yalnızca sayı girmesine izin ver
                        ),
                      ),
                      InkWell(
                        // onTap olayını kullanmak için InkWell kullandım
                        onTap: handleCheckIconPressed,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle, // Daire şeklini kullanın
                            color: Colors.amber,
                          ),
                          child: Center(
                            child: ClipOval(
                              child: Icon(
                                Icons.check,
                                size: 30, // İkonun boyutu
                                color: Colors.white, // İkon rengi
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 25),
                  Text(
                      "Hamle Sayısı: $moveCount"), // Hamle sayısını görüntüleyin

                  // Yukarı ve aşağı okları ekleyin
                  SizedBox(height: 25),
                  Container(
                    child: Icon(
                      Icons.arrow_upward,
                      color: upArrowColor,
                      size: 36,
                    ),
                  ),
                  SizedBox(height: 25),
                  Container(
                    child: Icon(
                      Icons.arrow_downward,
                      color: downArrowColor,
                      size: 36,
                    ),
                  ),
                  SizedBox(height: 25),
                  Stack(
                    children: <Widget>[
                      Align(
                        alignment: Alignment.center,
                        child: ConfettiWidget(
                          confettiController: _controllerCenter,
                          blastDirectionality: BlastDirectionality
                              .explosive, // yön belirtme, rastgele patlat
                          shouldLoop:
                              false, // Animasyon biter bitmez yeniden başla
                          colors: const [
                            Colors.green,
                            Colors.blue,
                            Colors.pink,
                            Colors.orange,
                            Colors.purple
                          ], // kullanılacak renkleri manuel olarak belirtin
                          createParticlePath:
                              drawStar, // özel bir şekil,yol tanımladık.
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class GameOverPage extends StatelessWidget {
  final bool isGameWon;
  final int moveCount;
  final int randomNumber;

  GameOverPage(
      {required this.isGameWon,
      required this.moveCount,
      required this.randomNumber});

  void _handleReplayButtonPressed(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => GameWidget()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isGameWon ? "Tebrikler!" : "Üzgünüz!"),
        backgroundColor: Colors.amber,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isGameWon
                  ? "Tebrikler! $moveCount Hamlede bildiniz."
                  : "Oyunu kaybettiniz. Doğru cevap $randomNumber idi.",
              style: TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _handleReplayButtonPressed(context),
              child: Text('Tekrar Oyna'),
            ),
          ],
        ),
      ),
    );
  }
}

enum GameStatus {
  notStarted, // Oyun henüz başlamadı
  inProgress, // Oyun devam ediyor
  won, // Oyun kazanıldı
  lost, // Oyun kaybedildi
}

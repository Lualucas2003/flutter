# Sakura Dash 🌸

Jogo de plataforma 2D em estilo anime, feito em Flutter para iPhone.

Você controla a **Hana**, uma estudante de cabelo rosa, por três fases:

| Fase | Cenário |
| --- | --- |
| 1. Colinas de Sakura | dia, cerejeiras e Monte com neve |
| 2. Vila das Lanternas | pôr do sol, pontes de madeira |
| 3. Santuário ao Luar | noite estrelada, blocos de pedra |

- Pegue as **flores de sakura** (pontos) e os **corações** (vida extra).
- Pule em cima dos **mochi-oni** e dos **espíritos de fogo** para derrotá-los; encostar de lado machuca.
- Cuidado com os **espinhos** e os buracos.
- As **lanternas de pedra** acendem e viram ponto de retorno.
- Chegue ao **portal torii** vermelho para terminar a fase.

Toda a arte é desenhada em código (`lib/game/sprites.dart`), sem imagens externas.

## Controles

- iPhone: setas à esquerda para andar, botão rosa à direita para pular
  (segurar o botão faz um pulo mais alto).
- Teclado (versão web): setas ou A/D para andar, espaço/W/↑ para pular, P/Esc para pausar.

## Como instalar no iPhone

### Com um Mac (recomendado)

1. Instale o [Xcode](https://apps.apple.com/app/xcode/id497799835) e o
   [Flutter](https://docs.flutter.dev/get-started/install/macos).
2. Clone este repositório e rode `flutter pub get`.
3. Abra `ios/Runner.xcworkspace` no Xcode, vá em *Runner → Signing & Capabilities*
   e escolha seu *Team* (sua Apple ID grátis serve).
4. Conecte o iPhone por cabo, ative o *Modo de Desenvolvedor* no iPhone
   (Ajustes → Privacidade e Segurança) e rode `flutter run --release`.
5. Na primeira vez, confie no desenvolvedor em
   Ajustes → Geral → VPN e Gerenciamento de Dispositivos.

Com Apple ID grátis o app funciona por 7 dias; depois é só instalar de novo.
Com a conta paga de desenvolvedor (US$ 99/ano) dá para usar o TestFlight ou publicar na App Store.

### Sem Mac

1. No GitHub, abra a aba **Actions → Build iOS → Run workflow**.
2. Quando terminar, baixe o artefato `SakuraDash-ios` (um `.ipa` sem assinatura).
3. Instale no iPhone com [Sideloadly](https://sideloadly.io) ou
   [AltStore](https://altstore.io), que assinam o `.ipa` com sua Apple ID.

### Jogar no navegador

`flutter build web --release` gera uma versão web em `build/web`. No Safari do
iPhone, use *Compartilhar → Adicionar à Tela de Início* para abrir em tela cheia.

## Desenvolvimento

```sh
flutter pub get
flutter test test/          # testes de física e das fases
flutter run -d chrome       # testar no computador
flutter test tool/make_icon_test.dart  # gera build/icon_1024.png (ícone do app)
```

Estrutura:

- `lib/game/level.dart` – blocos, inimigos e o montador de fases
- `lib/game/levels.dart` – as três fases
- `lib/game/game.dart` – física, colisões, inimigos e pontuação
- `lib/game/sprites.dart` – desenho da Hana, inimigos e itens
- `lib/game/painter.dart` – cenário com paralaxe e blocos
- `lib/screens/` – menu, tela do jogo, controles de toque e HUD

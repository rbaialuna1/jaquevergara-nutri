# Landing page · Jaqueline Vergara (Flutter PWA, mobile)

Rodar em desenvolvimento:

    flutter run -d chrome

Gerar a versão final (fica em build/web):

    flutter build web --release --no-web-resources-cdn

## Identidade
- Terracota #A85F46 · Verde #656B56 · Verde escuro #3B4233
- Beges: #FBF8F2 · #F3ECE0 · #E9DECC · rosado #F4E6DD · sálvia #E9EADF
- Títulos: Cormorant Garamond · Textos: Montserrat
- Logos com fundo transparente: assets/img/

## Próxima etapa
Ligar o botão ao WhatsApp no método `_agendar()` de lib/main.dart.

## Publicação
https://rbaialuna1.github.io/jaquevergara-nutri/ (GitHub Pages, branch gh-pages)

    flutter build web --release --no-web-resources-cdn --base-href /jaquevergara-nutri/

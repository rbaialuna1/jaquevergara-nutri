import 'dart:js_interop';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

@JS('window.open')
external void abrirUrl(String url, String destino);

const _mensagem =
    'Olá, Jaqueline! Vim pelo seu perfil e gostaria de agendar uma consulta.';
final whatsappUrl =
    'https://wa.me/5511972139483?text=${Uri.encodeComponent(_mensagem)}';

void main() {
  runApp(const App());
  SemanticsBinding.instance.ensureSemantics();
}

/// Identidade: verde e terracota do logo + beges pastéis.
abstract final class C {
  static const terracota = Color(0xFFA85F46);
  static const verde = Color(0xFF656B56);
  static const verdeEscuro = Color(0xFF3B4233);
  static const creme = Color(0xFFFBF8F2);
  static const bege = Color(0xFFF3ECE0);
  static const areia = Color(0xFFE9DECC);
  static const rosado = Color(0xFFF4E6DD);
  static const salvia = Color(0xFFE9EADF);
}

TextStyle serif(double size, {Color color = C.verdeEscuro, double wght = 600}) =>
    TextStyle(
      fontFamily: 'Cormorant',
      fontSize: size,
      height: 1.08,
      color: color,
      fontVariations: [FontVariation('wght', wght)],
      fontFeatures: const [FontFeature.liningFigures()],
    );

TextStyle sans(double size,
        {Color color = C.verdeEscuro, double wght = 400, double height = 1.55}) =>
    TextStyle(
      fontFamily: 'Montserrat',
      fontSize: size,
      height: height,
      color: color,
      fontVariations: [FontVariation('wght', wght)],
    );

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Jaqueline Vergara · Nutricionista',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Montserrat',
          scaffoldBackgroundColor: C.areia,
          colorScheme: ColorScheme.fromSeed(seedColor: C.verde),
        ),
        home: const LandingPage(),
      );
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mobile only: em telas largas a página vira uma coluna de celular.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Scaffold(
          backgroundColor: C.creme,
          body: Stack(
            children: [
              ScrollScope(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Abertura(),
                      Sobre(),
                      Areas(),
                      Jornada(),
                      Valores(),
                      Onde(),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (_, __) {
                    var p = 0.0;
                    if (_scroll.hasClients &&
                        _scroll.position.hasContentDimensions &&
                        _scroll.position.maxScrollExtent > 0) {
                      p = (_scroll.offset / _scroll.position.maxScrollExtent)
                          .clamp(0.0, 1.0);
                    }
                    return FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: p,
                      child: Container(height: 3, color: C.terracota),
                    );
                  },
                ),
              ),
            ],
          ),
          bottomNavigationBar: const CtaBar(),
        ),
      ),
    );
  }
}

// ───────────────────────── Interações de rolagem ─────────────────────────

class ScrollScope extends InheritedWidget {
  const ScrollScope({super.key, required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScrollScope>()!.controller;

  @override
  bool updateShouldNotify(ScrollScope old) => controller != old.controller;
}

/// Surge suavemente quando entra na tela.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = 0, this.dx = 0});

  final Widget child;
  final int delay;
  final double dx;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650));
  ScrollController? _scroll;
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_check);
    _scroll = ScrollScope.of(context)..addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_shown || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height - 110) {
      _shown = true;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        Future.delayed(Duration(milliseconds: widget.delay), () {
          if (mounted) _c.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: a,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: a.value,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(widget.dx * (1 - a.value),
              widget.dx == 0 ? 28 * (1 - a.value) : 0),
          child: child,
        ),
      ),
    );
  }
}

class Titulo extends StatelessWidget {
  const Titulo(this.sobre, this.titulo, {super.key});

  final String sobre, titulo;

  @override
  Widget build(BuildContext context) => Reveal(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sobre.toUpperCase(),
                style: sans(11, color: C.terracota, wght: 600)
                    .copyWith(letterSpacing: 2.4)),
            const SizedBox(height: 8),
            Semantics(header: true, child: Text(titulo, style: serif(36))),
          ],
        ),
      );
}

// ───────────────────────── Seções ─────────────────────────

class Abertura extends StatelessWidget {
  const Abertura({super.key});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height - CtaBar.height;
    return Container(
      constraints: BoxConstraints(minHeight: math.max(h, 600)),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [C.creme, C.bege],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Broto(height: 146),
          const SizedBox(height: 16),
          Reveal(
            delay: 300,
            child: Image.asset('assets/img/nome.png',
                width: 208,
                semanticLabel: 'Jaqueline Vergara, nutricionista'),
          ),
          const SizedBox(height: 34),
          Reveal(
            delay: 500,
            child: Text.rich(
              TextSpan(children: [
                const TextSpan(text: 'Entenda o que está por trás dos seus '),
                TextSpan(
                    text: 'sintomas.',
                    style: serif(42, color: C.terracota)),
              ]),
              textAlign: TextAlign.center,
              style: serif(42),
            ),
          ),
          const SizedBox(height: 16),
          Reveal(
            delay: 700,
            child: Text(
              'Nutrição integrativa e individualizada.\nEm Jundiaí/SP ou online, em todo o Brasil.',
              textAlign: TextAlign.center,
              style: sans(14, color: C.verde),
            ),
          ),
          const SizedBox(height: 22),
          const SetaRolagem(),
        ],
      ),
    );
  }
}

class Sobre extends StatelessWidget {
  const Sobre({super.key});

  @override
  Widget build(BuildContext context) => Container(
        color: C.bege,
        padding: const EdgeInsets.fromLTRB(28, 48, 28, 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: C.terracota.withValues(alpha: .5)),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(140), bottom: Radius.circular(20)),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(132), bottom: Radius.circular(14)),
                    child: Image.asset('assets/img/jaque.jpg',
                        width: 230,
                        height: 284,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.high,
                        semanticLabel: 'Foto de Jaqueline Vergara'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 34),
            const Titulo('Quem vai te atender', 'Jaqueline Vergara'),
            const SizedBox(height: 4),
            Reveal(
              child: Text('Nutricionista Clínica Integrativa · CRN 60659',
                  style: sans(12.5, color: C.verde, wght: 500)),
            ),
            const SizedBox(height: 18),
            Reveal(
              child: Text(
                'Há 8 anos na nutrição clínica. Uno sua história, exames, alimentação e hábitos para criar um tratamento feito para você.',
                style: sans(14.5),
              ),
            ),
            const SizedBox(height: 20),
            const Etiquetas(
              ['Nutrição gastrointestinal', 'Saúde da mulher', 'Nutrição funcional'],
              fundo: C.creme,
            ),
          ],
        ),
      );
}

class Etiquetas extends StatelessWidget {
  const Etiquetas(this.itens, {super.key, this.fundo = Colors.white});

  final List<String> itens;
  final Color fundo;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < itens.length; i++)
            Reveal(
              delay: 50 * i,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: fundo,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Text(itens[i], style: sans(12, wght: 500, height: 1.3)),
              ),
            ),
        ],
      );
}

class Areas extends StatelessWidget {
  const Areas({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(20, 56, 20, 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Titulo('Áreas de cuidado', 'Como posso te ajudar?'),
            ),
            SizedBox(height: 24),
            AreaCard(
              titulo: 'Intestino e digestão',
              fundo: C.salvia,
              arte: Arte.intestino,
              itens: [
                'Barriga inchada', 'Gases', 'Constipação', 'Diarreia',
                'Má digestão', 'Refluxo', 'Gastrite', 'Intolerâncias',
                'Disbiose', 'Intestino irritável', 'SIBO/IMO',
              ],
            ),
            SizedBox(height: 14),
            AreaCard(
              titulo: 'Saúde da mulher',
              fundo: C.rosado,
              arte: Arte.ciclo,
              itens: [
                'TPM', 'SOP', 'Endometriose', 'Perimenopausa', 'Menopausa',
              ],
            ),
            SizedBox(height: 14),
            AreaCard(
              titulo: 'Saúde metabólica',
              fundo: C.bege,
              arte: Arte.pulso,
              itens: [
                'Resistência à insulina', 'Colesterol', 'Glicemia',
                'Tireoide', 'Composição corporal',
              ],
            ),
          ],
        ),
      );
}

class AreaCard extends StatelessWidget {
  const AreaCard({
    super.key,
    required this.titulo,
    required this.fundo,
    required this.arte,
    required this.itens,
  });

  final String titulo;
  final Color fundo;
  final Arte arte;
  final List<String> itens;

  @override
  Widget build(BuildContext context) => Reveal(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: fundo, borderRadius: BorderRadius.circular(24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Ilustracao(arte),
                  const SizedBox(width: 14),
                  Expanded(child: Text(titulo, style: serif(26))),
                ],
              ),
              const SizedBox(height: 16),
              Etiquetas(itens),
            ],
          ),
        ),
      );
}

class Jornada extends StatelessWidget {
  const Jornada({super.key});

  static const passos = [
    ('Antes da consulta', 'Você responde questionários sobre saúde, sintomas e necessidades.'),
    ('Avaliação clínica', 'Escuta aprofundada do seu histórico, sintomas e hábitos.'),
    ('Exames', 'Análise dos seus exames e, se preciso, pedido de complementares.'),
    ('Composição corporal', 'Bioimpedância no atendimento presencial.'),
    ('Sua estratégia', 'Plano alimentar para sua rotina e preferências, com suplementos ou fórmulas quando indicados.'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        color: C.verdeEscuro,
        padding: const EdgeInsets.fromLTRB(28, 56, 28, 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PASSO A PASSO',
                      style: sans(11, color: C.areia, wght: 600)
                          .copyWith(letterSpacing: 2.4)),
                  const SizedBox(height: 8),
                  Text('Como funciona', style: serif(36, color: C.creme)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            for (var i = 0; i < passos.length; i++)
              Passo(i + 1, passos[i].$1, passos[i].$2,
                  ultimo: i == passos.length - 1),
            const SizedBox(height: 24),
            Reveal(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: C.creme, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    Text('48h', style: serif(40, color: C.terracota)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                          'Seu planejamento alimentar chega em até 48 horas após a consulta.',
                          style: sans(13, wght: 500)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class Passo extends StatelessWidget {
  const Passo(this.n, this.titulo, this.texto, {super.key, required this.ultimo});

  final int n;
  final String titulo, texto;
  final bool ultimo;

  @override
  Widget build(BuildContext context) => Reveal(
        dx: 36,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: C.terracota, shape: BoxShape.circle),
                    child: Text('$n',
                        style: sans(13,
                            color: Colors.white, wght: 600, height: 1)),
                  ),
                  if (!ultimo)
                    Expanded(
                      child: Container(
                          width: 1, color: C.areia.withValues(alpha: .35)),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: serif(23, color: C.creme)),
                      const SizedBox(height: 4),
                      Text(texto, style: sans(13, color: C.areia)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class Valores extends StatelessWidget {
  const Valores({super.key});

  @override
  Widget build(BuildContext context) => Container(
        color: C.bege,
        padding: const EdgeInsets.fromLTRB(20, 56, 20, 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Titulo('Investimento', 'Modalidades e valores'),
            ),
            const SizedBox(height: 24),
            Reveal(
              child: _cartao(children: [
                Text('Consulta avulsa', style: serif(27)),
                const SizedBox(height: 4),
                Text('1 consulta de aproximadamente 1h30', style: sans(13)),
                const SizedBox(height: 16),
                Text('R\$ 400', style: serif(46, color: C.terracota)),
                Text('Pix ou dinheiro', style: sans(12, color: C.verde)),
              ]),
            ),
            const SizedBox(height: 14),
            Reveal(
              child: _cartao(destaque: true, children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: C.rosado, borderRadius: BorderRadius.circular(20)),
                  child: Text('COM ACOMPANHAMENTO',
                      style: sans(10, color: C.terracota, wght: 700)
                          .copyWith(letterSpacing: 1.4)),
                ),
                const SizedBox(height: 12),
                Text('Plano de 2 consultas', style: serif(27)),
                const SizedBox(height: 4),
                Text('Para iniciar o tratamento e ajustar conforme sua resposta.',
                    style: sans(13)),
                const SizedBox(height: 14),
                for (final t in const [
                  'Cerca de 45 dias entre as consultas',
                  'Suporte via WhatsApp no intervalo',
                  'Reavaliação clínica e ajustes',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.check_rounded,
                            size: 18, color: C.verde),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t, style: sans(13))),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text('R\$ 720', style: serif(46, color: C.terracota)),
                Text('à vista, no Pix ou dinheiro',
                    style: sans(12, color: C.verde)),
                const SizedBox(height: 8),
                Text('ou 2x de R\$ 382 por link de pagamento\n(total R\$ 764)',
                    style: sans(12, color: C.verde)),
              ]),
            ),
            const SizedBox(height: 14),
            Reveal(
              child: Text('Pagamento no momento da contratação.',
                  textAlign: TextAlign.center,
                  style: sans(11.5, color: C.verde)),
            ),
          ],
        ),
      );

  Widget _cartao({required List<Widget> children, bool destaque = false}) =>
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: C.creme,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: destaque ? C.terracota : C.areia,
              width: destaque ? 1.5 : 1),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class Onde extends StatelessWidget {
  const Onde({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 56, 28, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Titulo('Onde atendo', 'Presencial ou online'),
            const SizedBox(height: 22),
            _linha(Icons.place_outlined, 'Espaço Lev Prana',
                'R. Profa. Escolástica de Toledo Pontes, 166 · Jundiaí/SP'),
            _linha(Icons.videocam_outlined, 'Online', 'Para todo o Brasil'),
            _linha(Icons.chat_bubble_outline_rounded, 'WhatsApp',
                '(11) 97213-9483'),
            _linha(Icons.camera_alt_outlined, 'Instagram',
                '@jaquevergaranutri'),
            _linha(Icons.mail_outline_rounded, 'E-mail',
                'jaquevergaranutri@gmail.com'),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Image.asset('assets/img/simbolo.png', height: 54),
                  const SizedBox(height: 10),
                  Text('Jaqueline Vergara · CRN 60659',
                      style: sans(11, color: C.verde)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _linha(IconData icone, String titulo, String texto) => Reveal(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                    color: C.salvia, shape: BoxShape.circle),
                child: Icon(icone, size: 19, color: C.verde),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: sans(13.5, wght: 600)),
                    Text(texto, style: sans(12.5, color: C.verde)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

// ───────────────────────── CTA fixo ─────────────────────────

class CtaBar extends StatefulWidget {
  const CtaBar({super.key});

  static const height = 84.0;

  @override
  State<CtaBar> createState() => _CtaBarState();
}

class _CtaBarState extends State<CtaBar> {
  bool _down = false;

  // Mesma aba: navegadores dentro de redes sociais costumam bloquear pop-ups.
  void _agendar() => abrirUrl(whatsappUrl, '_self');

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: C.creme,
          boxShadow: [
            BoxShadow(
                color: C.verdeEscuro.withValues(alpha: .10),
                blurRadius: 18,
                offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Listener(
              onPointerDown: (_) => setState(() => _down = true),
              onPointerUp: (_) => setState(() => _down = false),
              onPointerCancel: (_) => setState(() => _down = false),
              child: AnimatedScale(
                scale: _down ? .97 : 1,
                duration: const Duration(milliseconds: 120),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _agendar,
                    style: FilledButton.styleFrom(
                      backgroundColor: C.terracota,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: Text('Agende sua consulta',
                        style: sans(15, color: Colors.white, wght: 600)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

// ───────────────────────── Ilustrações ─────────────────────────

/// Animação em loop, parada quando o sistema pede menos movimento.
class Loop extends StatefulWidget {
  const Loop({super.key, required this.builder, this.seconds = 4});

  final Widget Function(double t) builder;
  final int seconds;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: Duration(seconds: widget.seconds));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
            animation: _c, builder: (_, __) => widget.builder(_c.value)),
      );
}

class SetaRolagem extends StatelessWidget {
  const SetaRolagem({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Loop(
          seconds: 2,
          builder: (t) => Transform.translate(
            offset: Offset(0, 5 * math.sin(t * 2 * math.pi)),
            child: const Icon(Icons.keyboard_arrow_down_rounded,
                color: C.terracota, size: 30),
          ),
        ),
      );
}

/// O símbolo do logo se desenhando e depois balançando de leve.
class Broto extends StatelessWidget {
  const Broto({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          builder: (_, p, __) => Loop(
            seconds: 6,
            builder: (t) => Transform.rotate(
              angle: .035 * math.sin(t * 2 * math.pi),
              alignment: Alignment.bottomCenter,
              child: CustomPaint(
                size: Size(height * 300 / 535, height),
                painter: BrotoPainter(p),
              ),
            ),
          ),
        ),
      );
}

class BrotoPainter extends CustomPainter {
  BrotoPainter(this.p);

  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / 535);
    final traco = Paint()
      ..color = C.verde
      ..style = PaintingStyle.stroke
      ..strokeWidth = 25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final caminhos = [
      Path()
        ..moveTo(150, 510)
        ..lineTo(150, 145)
        ..cubicTo(150, 78, 205, 22, 275, 22)
        ..lineTo(275, 280)
        ..cubicTo(275, 350, 219, 407, 150, 407),
      Path()
        ..moveTo(150, 407)
        ..cubicTo(82, 407, 26, 350, 26, 280)
        ..lineTo(26, 197)
        ..cubicTo(95, 197, 150, 252, 150, 320),
    ];
    for (final c in caminhos) {
      for (final m in c.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * p), traco);
      }
    }

    final folha = ((p - .65) / .35).clamp(0.0, 1.0);
    canvas.translate(117, 183);
    canvas.scale(folha);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-50, -8, -83, -52, -83, -115)
        ..cubicTo(-33, -98, 4, -60, 0, 0),
      Paint()..color = C.verde,
    );
  }

  @override
  bool shouldRepaint(BrotoPainter old) => old.p != p;
}

enum Arte { intestino, ciclo, pulso }

class Ilustracao extends StatelessWidget {
  const Ilustracao(this.arte, {super.key});

  final Arte arte;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: 60,
          height: 60,
          decoration:
              const BoxDecoration(color: C.creme, shape: BoxShape.circle),
          child: Loop(
            builder: (t) => CustomPaint(painter: ArtePainter(arte, t)),
          ),
        ),
      );
}

class ArtePainter extends CustomPainter {
  ArtePainter(this.arte, this.t);

  final Arte arte;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    Paint traco(Color c, [double w = 2.4]) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final terra = Paint()..color = C.terracota;
    const c = Offset(30, 30);

    switch (arte) {
      case Arte.intestino:
        // Curvas do intestino com um ponto percorrendo o caminho.
        final path = Path()
          ..moveTo(16, 18)
          ..lineTo(39, 18)
          ..arcToPoint(const Offset(39, 30), radius: const Radius.circular(6))
          ..lineTo(21, 30)
          ..arcToPoint(const Offset(21, 42),
              radius: const Radius.circular(6), clockwise: false)
          ..lineTo(44, 42);
        canvas.drawPath(path, traco(C.verde, 3));
        final m = path.computeMetrics().first;
        canvas.drawCircle(
            m.getTangentForOffset(m.length * t)!.position, 4, terra);
      case Arte.ciclo:
        // Fases do ciclo girando.
        canvas.drawCircle(c, 17, traco(C.verde.withValues(alpha: .35), 1.6));
        canvas.drawCircle(c, 6 + 1.5 * math.sin(t * 2 * math.pi), terra);
        for (var i = 0; i < 4; i++) {
          final a = (t + i / 4) * 2 * math.pi;
          canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * 17,
              i == 0 ? 4 : 2.6, Paint()..color = C.verde);
        }
      case Arte.pulso:
        final path = Path()
          ..moveTo(11, 32)
          ..lineTo(20, 32)
          ..lineTo(26, 18)
          ..lineTo(33, 43)
          ..lineTo(39, 27)
          ..lineTo(42, 32)
          ..lineTo(49, 32);
        canvas.drawPath(path, traco(C.verde.withValues(alpha: .28)));
        final m = path.computeMetrics().first;
        final end = m.length * (t * 1.4);
        canvas.drawPath(
            m.extractPath(math.max(0, end - 34), math.min(end, m.length)),
            traco(C.terracota, 3));
    }
  }

  @override
  bool shouldRepaint(ArtePainter old) => old.t != t || old.arte != arte;
}

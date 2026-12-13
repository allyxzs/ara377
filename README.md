# ARA 377 — Teoria dos politopos em Lean 4

![logo](assets/logo.svg)

**Dobrar o papel, contar as faces**

![demo](assets/demo.gif)

Um agente de teoria dos politopos escrito em **Lean 4** (só o núcleo da
linguagem — sem Mathlib e sem nenhum pacote externo; build com Lake).
Ele conta vértices, arestas e faces dos sólidos platônicos e das três
famílias clássicas em qualquer dimensão, calcula envoltórios convexos,
aplica os teoremas de Pick e de Ehrhart a polígonos de rede, estuda os
politopos cíclicos da curva momento e verifica as relações de
Dehn–Sommerville. E, como Lean é também um assistente de provas, parte
dos resultados é **provada**: o verificador de tipos confere cada
teorema a cada compilação. Se uma prova quebrasse, o programa nem
compilaria.

A identidade visual é a da folha de origami: papel creme, vincos de
montanha em tracejado vermelho, vincos de vale em traço-ponto azul,
canto dobrado e a rede do cubo pronta para recortar e dobrar — os
centros das faces são os vértices do octaedro dual.

![print](assets/print.png)

## O que ele calcula

| Pergunta | Resposta do ARA 377 |
|---|---|
| Quantos sólidos platônicos existem? | Cinco: tetraedro (4, 6, 4), cubo (8, 12, 6), octaedro (6, 12, 8), dodecaedro (20, 30, 12) e icosaedro (12, 30, 20) em (V, E, F). Todos com V − E + F = 2 (Euler) — provado em Lean. |
| Quem é dual de quem? | Cubo ↔ octaedro, dodecaedro ↔ icosaedro, tetraedro ↔ ele mesmo. O dual lê o f-vetor de trás para frente. |
| E em 4 dimensões? | Simplex [5, 10, 10, 5], hipercubo [16, 32, 24, 8] e cross-polytope [8, 24, 32, 16] (dual do hipercubo). Em d=5: [6, 15, 20, 15, 6], [32, 80, 80, 40, 10] e [10, 40, 80, 80, 32]. |
| Qual o envoltório de uma nuvem de pontos? | Dos 10 pontos do exemplo, 5 vértices: (0,0) → (2,0) → (3,1) → (3,3) → (0,3), área 17/2 (monotone chain de Andrew). |
| Área contando pontos? | Pick: no trapézio (0,0) (4,0) (4,3) (1,3), A = 21/2, B = 11 pontos na borda, I = 6 dentro; 6 + 11/2 − 1 = 21/2. |
| E se o polígono dilatar? | Ehrhart: o trapézio dilatado por t tem L(t) = (21/2)t² + (11/2)t + 1 pontos de rede — L(1)=17, L(2)=54, L(3)=112, L(4)=191, conferido contando um a um. |
| Qual politopo tem mais faces? | O cíclico C(n, d) da curva momento (t, t², …, tᵈ) é ⌊d/2⌋-vizinho: C(8,4) tem f = [8, 28, 40, 20] — toda dupla de vértices é aresta (C(8,2) = 28). É o extremo do Upper Bound Theorem. |
| Que relações os fₖ obedecem? | Dehn–Sommerville: o h-vetor é simétrico. h(octaedro) = [1, 3, 3, 1], h(icosaedro) = [1, 9, 9, 1], h(C(8,4)) = [1, 4, 10, 4, 1]. |

![gráfico](assets/grafico.svg)

## Como rodar

Pré-requisito: Lean 4 com Lake, instalado pelo
[elan](https://lean-lang.org/install/) (a toolchain fica fixada em
`lean-toolchain`: `leanprover/lean4:v4.36.0`). O lançador também aceita
uma instalação local em `~/lean-ara377` (elan com `ELAN_HOME` apontando
para lá, sem instalar nada no sistema), `~/.elan/bin` ou o caminho em
`$LAKE`. Não há dependências: nada é baixado além da toolchain.

```sh
chmod +x bin/ara377
./bin/ara377 demo        # compila na primeira execução (lake build)
make test                # 86 verificações
make serve               # folha de origami em http://127.0.0.1:3770/
```

Linguagem principal: Lean.

## Comandos

```text
$ ./bin/ara377 --version
ARA 377 1.0.0
```

```text
$ ./bin/ara377 demo
ARA 377 — Teoria dos politopos em Lean 4
Dobrar o papel, contar as faces

[1] Platônicos: tetraedro (4,6,4), cubo (8,12,6), octaedro
    (6,12,8), dodecaedro (20,30,12), icosaedro (12,30,20)
    V - E + F = 2 nos cinco (Euler) — provado em Lean

[2] Famílias em d=4: simplex [5, 10, 10, 5], cubo
    [16, 32, 24, 8], cross [8, 24, 32, 16] (dual do cubo)

[3] Envoltório convexo: 10 pontos → 5 vértices
    (0,0) → (2,0) → (3,1) → (3,3) → (0,3), área 17/2

[4] Pick no trapézio (0,0) (4,0) (4,3) (1,3):
    A = 21/2, B = 11, I = 6;  I + B/2 - 1 = 21/2

[5] Ehrhart do trapézio: L(1)=17, L(2)=54, L(3)=112
    (conferido contando pontos de rede um a um)

[6] Cíclico C(8,4): f = [8, 28, 40, 20] — 2-vizinho,
    toda dupla de vértices é aresta (C(8,2) = 28)

[7] Dehn–Sommerville: h(octaedro) = [1, 3, 3, 1],
    h(C(8,4)) = [1, 4, 10, 4, 1] — simétrico, como deve ser

Tudo isso é calculado — e em parte provado — em Lean 4.
```

Outros comandos: `platonicos`, `familias`, `dualidade`, `envoltoria`,
`pick`, `ehrhart`, `ciclicos`, `dehn`, `provas`, `grafico` (SVG no
stdout), `pagina` (HTML no stdout), `api <nome> [parâmetros]` (JSON)
e `ajuda`.

```text
$ ./bin/ara377 pick
Teorema de Pick: A = I + B/2 - 1 (I dentro, B na borda)

  trapézio (0,0) (4,0) (4,3) (1,3): A = 21/2, B = 11, I = 6  (confere: I + B/2 - 1 = 6 + 11/2 - 1 = 21/2)
  triângulo (0,0) (3,0) (0,3)     : A = 9/2, B = 9, I = 1  (confere: I + B/2 - 1 = 1 + 9/2 - 1 = 9/2)
  pentágono (0,0) (2,0) (3,2) (1,3) (0,2): A = 13/2, B = 7, I = 4  (confere: I + B/2 - 1 = 4 + 7/2 - 1 = 13/2)

B sai somando mdc(|Δx|, |Δy|) sobre as arestas; I sai de Pick.
É o teorema que transforma área em contagem de pontos de rede —
a ponte para Ehrhart.
```

```text
$ ./bin/ara377 ciclicos
Politopos cíclicos C(n, d): envoltório de (t, t², …, tᵈ)

  C(5,3) f = [5, 9, 6]
  C(6,3) f = [6, 12, 8]
  C(7,3) f = [7, 15, 10]
  C(8,3) f = [8, 18, 12]
  C(9,3) f = [9, 21, 14]
  C(10,3) f = [10, 24, 16]
  C(6,4) f = [6, 15, 18, 9]
  C(7,4) f = [7, 21, 28, 14]
  C(8,4) f = [8, 28, 40, 20]
  C(9,4) f = [9, 36, 54, 27]
  C(10,4) f = [10, 45, 70, 35]
```

## As provas

`src/Politopos.lean` termina com teoremas de verdade, conferidos pelo
verificador de tipos a cada compilação:

- `euler_tetraedro`, `euler_cubo`, `euler_octaedro`,
  `euler_dodecaedro`, `euler_icosaedro` e `euler_platonicos` —
  V − E + F = 2 nos cinco sólidos;
- `incidencias_platonicos` — contagem dupla: V·grau = 2E e F·lados = 2E;
- `dual_cubo_octaedro`, `dual_dodeca_icosa`, `dualidade_familias_3/4`
  e `simplex_autodual_3/4/5` — dualidade e autodualidade;
- `euler_familias` — Euler–Poincaré (f₀ − f₁ + f₂ − … = 1 − (−1)ᵈ)
  nas três famílias, d = 2..6;
- `dehn_sommerville_casos` — h-vetor simétrico no simplex, no cross
  (d = 3, 4, 5) e em C(8,4);
- `pick_trapezio` e `pick_outros` — Pick nos três polígonos;
- `ehrhart_trapezio_bruto` — a fórmula de Ehrhart igual à contagem
  bruta de pontos de rede em t = 1, 2, 3;
- `envoltoria_nuvem` — o envoltório da nuvem tem exatamente os
  5 vértices esperados;
- `ciclico_8_4_vizinho` — f(C(8,4)) = [8, 28, 40, 20];
- `binom_pascal` — C(n+1, k+1) = C(n, k) + C(n, k+1) para todo n, k;
- `vertices_cubo_dobram` — o número de vértices do cubo dobra a cada
  dimensão, para todo d.

Os casos finitos fecham por `rfl`/`decide` (os dois lados calculam
para o mesmo valor — é a força de uma linguagem com tipos dependentes:
calcular é provar); os dois últimos são gerais, um por definição
recursiva do binômio e outro por simplificação algébrica.

## Web e API

`make serve` sobe um despachante HTTP em Python (só stdlib,
`src/servidor.py`) que escuta **só em 127.0.0.1:3770** e repassa tudo
ao núcleo Lean: a página-folha de origami e o JSON são gerados pelo
`Main.lean`, o Python só transporta.

| Rota | Resposta |
|---|---|
| `GET /` | página-folha de origami (HTML do núcleo) |
| `GET /api/resumo` | projeto, slogan, C(8,4), Pick do trapézio |
| `GET /api/platonicos` | os cinco sólidos com V, E, F, Euler, grau, lados |
| `GET /api/familias?d=4` | f-vetores de simplex/cubo/cross (d em 2..6) |
| `GET /api/pick?poligono=trapezio` | área, B, I e Ehrhart (trapezio, triangulo, pentagono) |
| `GET /api/ciclico?n=8&d=4` | f-vetor, vizinhança, h-vetor, Dehn–Sommerville |
| `GET /api/envoltoria` | vértices do envoltório e área |
| `GET /api/dehn` | h-vetores simétricos |

Parâmetro inválido → 400, rota desconhecida → 404, método ≠ GET → 405.

```text
$ ./bin/ara377 api ciclico 8 4
{"n":8,"d":4,"f":[8,28,40,20],"vizinhanca":2,"h":[1,4,10,4,1],"dehnSommerville":true}

$ ./bin/ara377 api pick trapezio
{"poligono":"trapezio","area":"21/2","areaDobro":21,"borda":11,"interior":6,"ehrhart":[17,54,112,191]}
```

## Testes

```sh
make test   # 86/86 testes passaram
```

O harness (`tests/testes.sh`, sh puro) roda o binário e confere trechos
exatos da saída. As âncoras numéricas foram conferidas antes em Python,
independentemente do Lean: f-vetores das famílias por fórmula, facetas
de C(n,4) por enumeração de subconjuntos com sinal de determinante
(regra de Gale), Pick/Ehrhart por contagem bruta de pontos de rede e
h-vetores pela definição. O teste também exige que `grafico` seja byte
a byte igual a `assets/grafico.svg` e que a demo seja determinística.

## Estrutura

```text
ara377/
├── bin/ara377            lançador (acha o Lake, compila se preciso)
├── src/
│   ├── Politopos.lean    núcleo: f-vetores, envoltório, Pick,
│   │                     Ehrhart, cíclicos, Dehn–Sommerville, provas
│   ├── Main.lean         CLI, página-folha, gráfico SVG, API JSON
│   └── servidor.py       despachante HTTP (só stdlib, 127.0.0.1:3770)
├── tests/testes.sh       86 verificações contra âncoras em Python
├── tools/make_gifs.py    gera demo.gif/print.png da saída real (PIL)
├── assets/               logo.svg, grafico.svg, demo.gif, print.png
├── lakefile.lean         pacote Lake (sem dependências)
├── lean-toolchain        leanprover/lean4:v4.36.0
├── Makefile              build / test / demo / grafico / serve / clean
└── .github/workflows/ci.yml
```

## Ressalvas

- É um agente combinatório: os politopos entram pelos f-vetores e
  fórmulas fechadas (famílias, cíclicos em d = 3 e d = 4), não por
  enumeração geral de faces a partir de vértices/desigualdades. O
  envoltório convexo é 2D (monotone chain); Pick/Ehrhart são para
  polígonos de rede, com Ehrhart do cubo e do simplex em 3D.
- Dehn–Sommerville é verificado nos casos simpliciais (simplex,
  cross, icosaedro, C(8,4)); para politopos simples como o cubo usa-se
  o dual, que é simplicial — é assim que a teoria manda.
- As provas cobrem os casos finitos exibidos e dois fatos gerais
  (Pascal e a duplicação dos vértices do cubo); não é uma formalização
  completa da teoria (Euler geral, Pick geral e o Upper Bound Theorem
  ficam como matemática citada, não provada aqui).
- A primeira execução compila com `lake build` (alguns segundos);
  depois o executável em `.lake/build/bin/ara377` é reutilizado.
  `make clean` apaga `.lake/`.
- O servidor é um despachante local de demonstração: só localhost,
  sem TLS nem autenticação — não exponha a porta.

## Licença

MIT — veja [LICENSE](LICENSE). Copyright (c) 2026 allyxzs.

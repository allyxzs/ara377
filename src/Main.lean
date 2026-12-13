/-
  Main.lean — CLI, página e API do ARA 377 (teoria dos politopos).
  Toda a matemática vem de Politopos.lean; aqui só formatamos.
  Identidade visual: origami — folha de papel creme, vincos de
  montanha (tracejado vermelho) e de vale (traço-ponto azul),
  rede do cubo pronta para dobrar.
-/

import Politopos

open Politopos

/-- "[8, 12, 6]" a partir de uma lista de naturais. -/
def fmtNats (xs : List Nat) : String :=
  "[" ++ String.intercalate ", " (xs.map toString) ++ "]"

/-- "[1, 3, 3, 1]" a partir de uma lista de inteiros. -/
def fmtInts (xs : List Int) : String :=
  "[" ++ String.intercalate ", " (xs.map toString) ++ "]"

/-- "[8,12,6]" para JSON. -/
def jsonNats (xs : List Nat) : String :=
  "[" ++ String.intercalate "," (xs.map toString) ++ "]"

def jsonInts (xs : List Int) : String :=
  "[" ++ String.intercalate "," (xs.map toString) ++ "]"

/-- Fração reduzida como texto: "21/2", ou "8" se o denominador é 1. -/
def fmtFracao (num den : Nat) : String :=
  let g := Nat.gcd num den
  if den / g = 1 then toString (num / g)
  else s!"{num / g}/{den / g}"

def simNao (b : Bool) : String := if b then "sim" else "não"

/-- Linha de um sólido platônico para a tabela. -/
def linhaSolido (s : Solido) : String :=
  s!"  {s.nome}  V={s.v}  E={s.e}  F={s.f}  V-E+F={euler s}  " ++
  s!"grau {s.grau}, faces de {s.lados} lados"

def textoPlatonicos : String :=
  "Os cinco sólidos platônicos (e só cinco: a soma dos ângulos\n" ++
  "em cada vértice tem de ficar abaixo de 360°)\n\n" ++
  String.intercalate "\n" (platonicos.map linhaSolido) ++ "\n\n" ++
  "Euler: V - E + F = 2 nos cinco. Contagem dupla das incidências:\n" ++
  "V·grau = 2E e F·lados = 2E (cada aresta tem 2 pontas e separa\n" ++
  "2 faces) — conferido nos cinco sólidos.\n" ++
  "Dualidade: cubo ↔ octaedro (8,12,6) ↔ (6,12,8);\n" ++
  "dodecaedro ↔ icosaedro (20,30,12) ↔ (12,30,20);\n" ++
  "o tetraedro é dual de si mesmo."

def textoFamilias : String :=
  "Três famílias em qualquer dimensão (f-vetor [f0, f1, …, f(d-1)])\n\n" ++
  String.intercalate "\n"
    ([2, 3, 4, 5].map (fun d =>
      s!"  d={d}  simplex {fmtNats (fSimplex d)}  cubo {fmtNats (fCubo d)}  " ++
      s!"cross {fmtNats (fCross d)}")) ++
  "\n\nfórmulas: simplex f_k = C(d+1, k+1); cubo f_k = 2^(d-k)·C(d, k);\n" ++
  "cross f_k = 2^(k+1)·C(d, k+1). Cubo e cross são duais (f-vetor\n" ++
  "invertido); o simplex é autodual. Euler–Poincaré:\n" ++
  "f0 - f1 + f2 - … = 1 - (-1)^d (2 em d ímpar, 0 em d par),\n" ++
  "verificado nas três famílias para d = 2..6.\n" ++
  s!"Volumes: simplex padrão 1/d! (d=3: {fmtFracao 1 (fatorial 3)}; " ++
  s!"d=4: {fmtFracao 1 (fatorial 4)}); cross de raio 1: 2^d/d! " ++
  s!"(d=3: {fmtFracao (volumeCross 3).1 (volumeCross 3).2}; " ++
  s!"d=4: {fmtFracao (volumeCross 4).1 (volumeCross 4).2}); " ++
  "cubo [-1,1]^d: 2^d (d=3: 8; d=4: 16)."

def textoDualidade : String :=
  "Dualidade: trocar vértices por faces (o f-vetor de trás p/ frente)\n\n" ++
  s!"  cubo {fmtNats (fCubo 3)} ↔ octaedro {fmtNats (fCross 3)}\n" ++
  s!"  dodecaedro [20, 30, 12] ↔ icosaedro [12, 30, 20]\n" ++
  s!"  tetraedro {fmtNats (fSimplex 3)} ↔ ele mesmo\n" ++
  s!"  hipercubo (d=4) {fmtNats (fCubo 4)} ↔ cross 4D {fmtNats (fCross 4)}\n" ++
  s!"  simplex 4D {fmtNats (fSimplex 4)} ↔ ele mesmo\n\n" ++
  "Na folha de origami é literal: os centros das faces do cubo são\n" ++
  "os vértices do octaedro. Dobrar a rede do cubo e marcar os\n" ++
  "centros desenha o dual dentro dele."

def textoEnvoltoria : String :=
  let casca := envoltoria nuvem
  "Envoltório convexo 2D (monotone chain de Andrew, O(n log n))\n\n" ++
  s!"  nuvem de {nuvem.length} pontos: " ++
  String.intercalate " " (nuvem.map (fun p => s!"({p.1},{p.2})")) ++ "\n" ++
  s!"  envoltório ({casca.length} vértices, anti-horário): " ++
  String.intercalate " → " (casca.map (fun p => s!"({p.1},{p.2})")) ++ "\n" ++
  s!"  área do envoltório: {fmtFracao (areaDobro casca) 2} " ++
  s!"(2A = {areaDobro casca} pelo cadarço/shoelace)\n\n" ++
  "Os 5 pontos interiores ou de borda colinear ficam de fora:\n" ++
  "o algoritmo ordena por x, varre empilhando e desempilha sempre\n" ++
  "que a curva não é à esquerda (produto vetorial ≤ 0)."

def linhaPick (nome : String) (p : List Ponto) : String :=
  s!"  {nome}: A = {fmtFracao (areaDobro p) 2}, B = {pontosBorda p}, " ++
  s!"I = {pontosInterior p}  (confere: I + B/2 - 1 = " ++
  s!"{pontosInterior p} + {fmtFracao (pontosBorda p) 2} - 1 = " ++
  s!"{fmtFracao (areaDobro p) 2})"

def textoPick : String :=
  "Teorema de Pick: A = I + B/2 - 1 (I dentro, B na borda)\n\n" ++
  linhaPick "trapézio (0,0) (4,0) (4,3) (1,3)" trapezio ++ "\n" ++
  linhaPick "triângulo (0,0) (3,0) (0,3)     " trianguloRede ++ "\n" ++
  linhaPick "pentágono (0,0) (2,0) (3,2) (1,3) (0,2)" pentagonoRede ++
  "\n\nB sai somando mdc(|Δx|, |Δy|) sobre as arestas; I sai de Pick.\n" ++
  "É o teorema que transforma área em contagem de pontos de rede —\n" ++
  "a ponte para Ehrhart."

def textoEhrhart : String :=
  "Ehrhart: quantos pontos de rede tem t·P quando o politopo dilata\n\n" ++
  s!"  trapézio: L(t) = (21/2)t² + (11/2)t + 1; " ++
  s!"L(1)={ehrhartPoligono trapezio 1}, L(2)={ehrhartPoligono trapezio 2}, " ++
  s!"L(3)={ehrhartPoligono trapezio 3}, L(4)={ehrhartPoligono trapezio 4}\n" ++
  s!"  triângulo: L(t) = (9/2)t² + (9/2)t + 1; " ++
  s!"L(1)={ehrhartPoligono trianguloRede 1}, " ++
  s!"L(2)={ehrhartPoligono trianguloRede 2}, " ++
  s!"L(3)={ehrhartPoligono trianguloRede 3}\n" ++
  s!"  cubo [0,1]³: L(t) = (t+1)³; L(1)={ehrhartCubo 3 1}, " ++
  s!"L(2)={ehrhartCubo 3 2}, L(3)={ehrhartCubo 3 3}, L(4)={ehrhartCubo 3 4}\n" ++
  s!"  simplex 3D: L(t) = C(t+3, 3); L(1)={ehrhartSimplex 3 1}, " ++
  s!"L(2)={ehrhartSimplex 3 2}, L(3)={ehrhartSimplex 3 3}, " ++
  s!"L(4)={ehrhartSimplex 3 4}\n\n" ++
  "Para polígonos, L(t) = A·t² + (B/2)·t + 1 é Pick dilatado.\n" ++
  s!"Conferido por força bruta: t·trapézio tem " ++
  s!"{contaRedeBruto trapezio 1}, {contaRedeBruto trapezio 2} e " ++
  s!"{contaRedeBruto trapezio 3} pontos em t = 1, 2, 3 — igual à fórmula.\n" ++
  "O coeficiente líder de L é o volume: contar pontos mede volume."

def textoCiclicos : String :=
  "Politopos cíclicos C(n, d): envoltório de (t, t², …, tᵈ)\n\n" ++
  String.intercalate "\n"
    ([5, 6, 7, 8, 9, 10].map (fun n =>
      s!"  C({n},3) f = {fmtNats (fCiclico3 n)}")) ++ "\n" ++
  String.intercalate "\n"
    ([6, 7, 8, 9, 10].map (fun n =>
      s!"  C({n},4) f = {fmtNats (fCiclico4 n)}")) ++
  "\n\nC(n,d) é ⌊d/2⌋-vizinho: todo conjunto de até ⌊d/2⌋ vértices é\n" ++
  s!"face. Em d=4 (vizinhança {vizinhanca 4}) toda dupla é aresta: " ++
  s!"C(8,4) tem C(8,2) = {binom 8 2} arestas para 8 vértices —\n" ++
  "o máximo possível, e é isso que refuta a conjectura de que\n" ++
  "f-vetores seriam sempre os do simplex (Upper Bound Theorem:\n" ++
  "o cíclico é o extremo, provado por McMullen)."

def textoDehn : String :=
  "Dehn–Sommerville: o h-vetor de um politopo simplicial é simétrico\n\n" ++
  s!"  simplex 3D  f={fmtNats (fSimplex 3)}  h={fmtInts (hVetor 3 (fSimplex 3))}\n" ++
  s!"  octaedro    f={fmtNats (fCross 3)}  h={fmtInts (hVetor 3 (fCross 3))}\n" ++
  s!"  icosaedro   f=[12, 30, 20]  h={fmtInts (hVetor 3 [12, 30, 20])}\n" ++
  s!"  cross 4D    f={fmtNats (fCross 4)}  h={fmtInts (hVetor 4 (fCross 4))}\n" ++
  s!"  C(8,4)      f={fmtNats (fCiclico4 8)}  h={fmtInts (hVetor 4 (fCiclico4 8))}\n" ++
  s!"  cross 5D    f={fmtNats (fCross 5)}  h={fmtInts (hVetor 5 (fCross 5))}\n\n" ++
  "hₖ = Σ (-1)^(k-i)·C(d-i, d-k)·f(i-1), com f(-1) = 1. A simetria\n" ++
  "hₖ = h(d-k) resume todas as relações lineares entre os fₖ:\n" ++
  "em d=3 ela é Euler (V-E+F=2) mais 3F=2E nos simpliciais.\n" ++
  s!"Verificado: simplex/cross d=3..5 e C(8,4): " ++
  s!"{simNao (dehnSommerville 4 (fCiclico4 8) && dehnSommerville 5 (fCross 5))}."

def textoProvas : String :=
  "Provas em Lean 4 (conferidas pelo verificador de tipos a cada\n" ++
  "compilação; se uma quebrasse, o programa nem compilaria)\n\n" ++
  "  euler_tetraedro / euler_cubo / euler_octaedro /\n" ++
  "  euler_dodecaedro / euler_icosaedro — V-E+F=2, um por sólido\n" ++
  "  euler_platonicos — os cinco de uma vez\n" ++
  "  incidencias_platonicos — V·grau = 2E e F·lados = 2E\n" ++
  "  dual_cubo_octaedro, dual_dodeca_icosa — dualidade platônica\n" ++
  "  dualidade_familias_3/4 — cubo e cross duais (f invertido)\n" ++
  "  simplex_autodual_3/4/5 — o simplex é dual de si mesmo\n" ++
  "  euler_familias — Euler–Poincaré d=2..6 nas três famílias\n" ++
  "  dehn_sommerville_casos — h simétrico (simplex, cross, C(8,4))\n" ++
  "  pick_trapezio, pick_outros — Pick nos três polígonos\n" ++
  "  ehrhart_trapezio_bruto — fórmula = força bruta em t=1,2,3\n" ++
  "  envoltoria_nuvem — o envoltório tem os 5 vértices esperados\n" ++
  "  ciclico_8_4_vizinho — f(C(8,4)) = [8, 28, 40, 20]\n" ++
  "  binom_pascal — C(n+1,k+1) = C(n,k) + C(n,k+1), para todo n,k\n" ++
  "  vertices_cubo_dobram — f0 do cubo dobra a cada dimensão"

def textoDemo : String :=
  "ARA 377 — Teoria dos politopos em Lean 4\n" ++
  "Dobrar o papel, contar as faces\n\n" ++
  "[1] Platônicos: tetraedro (4,6,4), cubo (8,12,6), octaedro\n" ++
  "    (6,12,8), dodecaedro (20,30,12), icosaedro (12,30,20)\n" ++
  "    V - E + F = 2 nos cinco (Euler) — provado em Lean\n\n" ++
  "[2] Famílias em d=4: simplex [5, 10, 10, 5], cubo\n" ++
  "    [16, 32, 24, 8], cross [8, 24, 32, 16] (dual do cubo)\n\n" ++
  "[3] Envoltório convexo: 10 pontos → 5 vértices\n" ++
  "    (0,0) → (2,0) → (3,1) → (3,3) → (0,3), área 17/2\n\n" ++
  "[4] Pick no trapézio (0,0) (4,0) (4,3) (1,3):\n" ++
  "    A = 21/2, B = 11, I = 6;  I + B/2 - 1 = 21/2\n\n" ++
  "[5] Ehrhart do trapézio: L(1)=17, L(2)=54, L(3)=112\n" ++
  "    (conferido contando pontos de rede um a um)\n\n" ++
  "[6] Cíclico C(8,4): f = [8, 28, 40, 20] — 2-vizinho,\n" ++
  "    toda dupla de vértices é aresta (C(8,2) = 28)\n\n" ++
  "[7] Dehn–Sommerville: h(octaedro) = [1, 3, 3, 1],\n" ++
  "    h(C(8,4)) = [1, 4, 10, 4, 1] — simétrico, como deve ser\n\n" ++
  "Tudo isso é calculado — e em parte provado — em Lean 4."

/-! ## Gráfico SVG: folha de origami com a rede do cubo

  Gerado pelo núcleo (comando `grafico`), byte a byte igual a
  assets/grafico.svg. Vincos de montanha em tracejado vermelho,
  vincos de vale em traço-ponto azul, como nos diagramas de origami. -/

/-- Barra do gráfico de f-vetores (altura proporcional ao valor). -/
def barra (x valor : Nat) (cor rotulo : String) : String :=
  let h := valor * 11
  s!"<rect x=\"{x}\" y=\"{392 - h}\" width=\"34\" height=\"{h}\" " ++
  s!"fill=\"{cor}\" stroke=\"#4a4038\" stroke-width=\"1.5\"/>" ++
  s!"<text x=\"{x + 17}\" y=\"{384 - h}\" font-size=\"15\" " ++
  s!"text-anchor=\"middle\" fill=\"#33302b\">{valor}</text>" ++
  s!"<text x=\"{x + 17}\" y=\"414\" font-size=\"13\" " ++
  s!"text-anchor=\"middle\" fill=\"#33302b\">{rotulo}</text>"

def textoGrafico : String :=
  let cuboF := fCubo 3
  let octaF := fCross 3
  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" ++
  "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"820\" height=\"460\" " ++
  "viewBox=\"0 0 820 460\">\n" ++
  "<rect width=\"820\" height=\"460\" fill=\"#f6efdd\"/>\n" ++
  -- vincos diagonais da folha
  "<line x1=\"0\" y1=\"460\" x2=\"460\" y2=\"0\" stroke=\"#c9b896\" " ++
  "stroke-width=\"1\" stroke-dasharray=\"7 5\"/>\n" ++
  "<line x1=\"820\" y1=\"460\" x2=\"360\" y2=\"0\" stroke=\"#c9b896\" " ++
  "stroke-width=\"1\" stroke-dasharray=\"12 4 2 4\"/>\n" ++
  "<text x=\"36\" y=\"48\" font-family=\"Georgia, serif\" font-size=\"26\" " ++
  "fill=\"#33302b\">Rede do cubo e f-vetores duais</text>\n" ++
  "<text x=\"36\" y=\"74\" font-family=\"Georgia, serif\" font-size=\"15\" " ++
  "fill=\"#6b5f4c\">vinco de montanha - - - · vinco de vale -·-·- · " ++
  "dobre nas linhas</text>\n" ++
  -- rede do cubo (cruz de 6 quadrados), quadrado de 62px
  "<g fill=\"#fdf8ea\" stroke=\"#4a4038\" stroke-width=\"2\">\n" ++
  "<rect x=\"98\" y=\"104\" width=\"62\" height=\"62\"/>\n" ++
  "<rect x=\"36\" y=\"166\" width=\"62\" height=\"62\"/>\n" ++
  "<rect x=\"98\" y=\"166\" width=\"62\" height=\"62\" fill=\"#f3e3c2\"/>\n" ++
  "<rect x=\"160\" y=\"166\" width=\"62\" height=\"62\"/>\n" ++
  "<rect x=\"222\" y=\"166\" width=\"62\" height=\"62\"/>\n" ++
  "<rect x=\"98\" y=\"228\" width=\"62\" height=\"62\"/>\n</g>\n" ++
  -- vincos internos da rede
  "<g stroke=\"#b3402e\" stroke-width=\"1.6\" stroke-dasharray=\"7 5\">\n" ++
  "<line x1=\"98\" y1=\"166\" x2=\"160\" y2=\"166\"/>\n" ++
  "<line x1=\"98\" y1=\"228\" x2=\"160\" y2=\"228\"/>\n" ++
  "<line x1=\"98\" y1=\"166\" x2=\"98\" y2=\"228\"/>\n" ++
  "<line x1=\"160\" y1=\"166\" x2=\"160\" y2=\"228\"/></g>\n" ++
  "<g stroke=\"#2e5aa8\" stroke-width=\"1.6\" stroke-dasharray=\"12 4 2 4\">\n" ++
  "<line x1=\"222\" y1=\"166\" x2=\"222\" y2=\"228\"/></g>\n" ++
  -- centros das faces = vértices do octaedro dual
  "<g fill=\"#b3402e\">\n" ++
  "<circle cx=\"129\" cy=\"135\" r=\"4\"/><circle cx=\"67\" cy=\"197\" r=\"4\"/>\n" ++
  "<circle cx=\"129\" cy=\"197\" r=\"4\"/><circle cx=\"191\" cy=\"197\" r=\"4\"/>\n" ++
  "<circle cx=\"253\" cy=\"197\" r=\"4\"/><circle cx=\"129\" cy=\"259\" r=\"4\"/>\n</g>\n" ++
  "<text x=\"36\" y=\"322\" font-family=\"Georgia, serif\" font-size=\"15\" " ++
  "fill=\"#33302b\">cubo: V=8, E=12, F=6</text>\n" ++
  "<text x=\"36\" y=\"344\" font-family=\"Georgia, serif\" font-size=\"14\" " ++
  "fill=\"#6b5f4c\">os 6 pontos vermelhos (centros das faces)</text>\n" ++
  "<text x=\"36\" y=\"364\" font-family=\"Georgia, serif\" font-size=\"14\" " ++
  "fill=\"#6b5f4c\">são os vértices do octaedro dual</text>\n" ++
  -- barras f cubo x octaedro
  "<line x1=\"420\" y1=\"392\" x2=\"790\" y2=\"392\" stroke=\"#4a4038\" " ++
  "stroke-width=\"2\"/>\n" ++
  barra 452 (cuboF[0]!) "#e8b34b" "V cubo" ++ "\n" ++
  barra 502 (octaF[0]!) "#7fa6c9" "V octa" ++ "\n" ++
  barra 572 (cuboF[1]!) "#e8b34b" "E cubo" ++ "\n" ++
  barra 622 (octaF[1]!) "#7fa6c9" "E octa" ++ "\n" ++
  barra 692 (cuboF[2]!) "#e8b34b" "F cubo" ++ "\n" ++
  barra 742 (octaF[2]!) "#7fa6c9" "F octa" ++ "\n" ++
  "<text x=\"605\" y=\"442\" font-family=\"Georgia, serif\" font-size=\"14\" " ++
  "text-anchor=\"middle\" fill=\"#6b5f4c\">dualidade: V e F trocam, " ++
  "E fica (12)</text>\n</svg>"

/-! ## Página web (folha de origami) -/

def linhaTabela (s : Solido) : String :=
  s!"<tr><td>{s.nome}</td><td>{s.v}</td><td>{s.e}</td><td>{s.f}</td>" ++
  s!"<td>{euler s}</td><td>{s.grau}</td><td>{s.lados}</td></tr>"

def textoPagina : String :=
  "<!DOCTYPE html>\n<html lang=\"pt-BR\">\n<head>\n<meta charset=\"utf-8\">\n" ++
  "<title>ARA 377 — Teoria dos politopos</title>\n<style>\n" ++
  "body{background:#e9dfc8;margin:0;padding:28px;" ++
  "font-family:Georgia,'Times New Roman',serif;color:#33302b}\n" ++
  ".folha{max-width:760px;margin:0 auto;background:#f6efdd;" ++
  "border:1px solid #c9b896;padding:34px 42px 40px;position:relative;" ++
  "box-shadow:3px 4px 0 rgba(74,64,56,.18)}\n" ++
  ".folha:before{content:'';position:absolute;top:0;right:0;" ++
  "border-style:solid;border-width:0 44px 44px 0;" ++
  "border-color:#e9dfc8 #e9dfc8 #e2d3ac #e2d3ac}\n" ++
  "h1{font-size:30px;margin:0 0 2px;font-weight:normal}\n" ++
  ".slogan{font-style:italic;color:#6b5f4c;margin:0 0 18px}\n" ++
  ".vinco{border:0;border-top:2px dashed #b3402e;margin:20px 0}\n" ++
  ".vinco-vale{border-top:2px dotted #2e5aa8}\n" ++
  "table{border-collapse:collapse;margin:10px 0}\n" ++
  "th,td{border:1px solid #c9b896;padding:5px 12px;text-align:center}\n" ++
  "th{background:#f3e3c2;font-weight:normal}\n" ++
  "td:first-child{text-align:left}\n" ++
  "code,pre{font-family:'DejaVu Sans Mono',monospace;font-size:14px}\n" ++
  "pre{background:#fdf8ea;border:1px solid #c9b896;padding:12px 16px;" ++
  "overflow-x:auto}\n" ++
  "label{font-size:15px} select,input,button{font-family:inherit;" ++
  "font-size:15px;padding:4px 8px;background:#fdf8ea;" ++
  "border:1px solid #8a7a5c;color:#33302b}\n" ++
  "button{cursor:pointer;background:#f3e3c2}\n" ++
  ".rodape{color:#6b5f4c;font-size:14px}\n</style>\n</head>\n<body>\n" ++
  "<div class=\"folha\">\n" ++
  "<h1>ARA 377 — Teoria dos politopos</h1>\n" ++
  "<p class=\"slogan\">Dobrar o papel, contar as faces</p>\n" ++
  "<p>Folha de origami: vinco de montanha em tracejado vermelho, " ++
  "vinco de vale em pontilhado azul. Dobre a rede do cubo e os " ++
  "centros das faces viram os vértices do octaedro dual.</p>\n" ++
  "<hr class=\"vinco\">\n<h2>Os cinco platônicos</h2>\n<table>\n" ++
  "<tr><th>sólido</th><th>V</th><th>E</th><th>F</th><th>V-E+F</th>" ++
  "<th>grau</th><th>lados</th></tr>\n" ++
  String.intercalate "\n" (platonicos.map linhaTabela) ++
  "\n</table>\n<hr class=\"vinco vinco-vale\">\n" ++
  "<h2>Pick e Ehrhart no trapézio</h2>\n" ++
  s!"<p>Trapézio (0,0) (4,0) (4,3) (1,3): A = {fmtFracao (areaDobro trapezio) 2}, " ++
  s!"B = {pontosBorda trapezio}, I = {pontosInterior trapezio}. " ++
  s!"Ehrhart: L(1)={ehrhartPoligono trapezio 1}, " ++
  s!"L(2)={ehrhartPoligono trapezio 2}, L(3)={ehrhartPoligono trapezio 3}.</p>\n" ++
  s!"<p>Cíclico C(8,4): f = {fmtNats (fCiclico4 8)} — 2-vizinho, " ++
  s!"toda dupla é aresta. h(C(8,4)) = {fmtInts (hVetor 4 (fCiclico4 8))} " ++
  "(Dehn–Sommerville).</p>\n" ++
  "<hr class=\"vinco\">\n<h2>Consultar a API</h2>\n" ++
  "<form action=\"/api/familias\" method=\"get\">\n" ++
  "<label>dimensão d <input name=\"d\" value=\"4\" size=\"3\"></label> " ++
  "<button type=\"submit\">f-vetores (JSON)</button>\n</form>\n" ++
  "<form action=\"/api/pick\" method=\"get\" style=\"margin-top:10px\">\n" ++
  "<label>polígono <select name=\"poligono\">" ++
  "<option value=\"trapezio\">trapézio</option>" ++
  "<option value=\"triangulo\">triângulo</option>" ++
  "<option value=\"pentagono\">pentágono</option></select></label> " ++
  "<button type=\"submit\">Pick (JSON)</button>\n</form>\n" ++
  "<form action=\"/api/ciclico\" method=\"get\" style=\"margin-top:10px\">\n" ++
  "<label>n <input name=\"n\" value=\"8\" size=\"3\"></label> " ++
  "<label>d <input name=\"d\" value=\"4\" size=\"3\"></label> " ++
  "<button type=\"submit\">cíclico (JSON)</button>\n</form>\n" ++
  "<pre>GET /api/resumo\nGET /api/platonicos\n" ++
  "GET /api/familias?d=4\nGET /api/pick?poligono=trapezio\n" ++
  "GET /api/ciclico?n=8&amp;d=4\nGET /api/envoltoria\nGET /api/dehn</pre>\n" ++
  "<p class=\"rodape\">Núcleo em Lean 4 (só core, sem Mathlib), " ++
  "servidor despachante em Python, só em 127.0.0.1:3770.</p>\n" ++
  "</div>\n</body>\n</html>"

/-! ## API JSON -/

def jsonSolido (s : Solido) : String :=
  s!"\{\"nome\":\"{s.nome}\",\"v\":{s.v},\"e\":{s.e},\"f\":{s.f}," ++
  s!"\"euler\":{euler s},\"grau\":{s.grau},\"lados\":{s.lados}}"

def apiResumo : String :=
  "{\"projeto\":\"ARA 377\",\"tema\":\"teoria dos politopos\"," ++
  "\"linguagem\":\"Lean 4\",\"porta\":3770," ++
  "\"slogan\":\"Dobrar o papel, contar as faces\"," ++
  s!"\"platonicos\":{platonicos.length}," ++
  s!"\"ciclico84\":{jsonNats (fCiclico4 8)}," ++
  s!"\"pickTrapezio\":\{\"area\":\"{fmtFracao (areaDobro trapezio) 2}\"," ++
  s!"\"borda\":{pontosBorda trapezio},\"interior\":{pontosInterior trapezio}}}"

def apiPlatonicos : String :=
  "{\"platonicos\":[" ++
  String.intercalate "," (platonicos.map jsonSolido) ++ "]}"

def apiFamilias (d : Nat) : String :=
  s!"\{\"d\":{d},\"simplex\":{jsonNats (fSimplex d)}," ++
  s!"\"cubo\":{jsonNats (fCubo d)},\"cross\":{jsonNats (fCross d)}," ++
  s!"\"euler\":{somaAlternada (fCubo d)}}}"

def apiPick (nome : String) (p : List Ponto) : String :=
  s!"\{\"poligono\":\"{nome}\",\"area\":\"{fmtFracao (areaDobro p) 2}\"," ++
  s!"\"areaDobro\":{areaDobro p},\"borda\":{pontosBorda p}," ++
  s!"\"interior\":{pontosInterior p}," ++
  s!"\"ehrhart\":[{ehrhartPoligono p 1},{ehrhartPoligono p 2}," ++
  s!"{ehrhartPoligono p 3},{ehrhartPoligono p 4}]}}"

def apiCiclico (n d : Nat) : String :=
  let f := if d = 3 then fCiclico3 n else fCiclico4 n
  s!"\{\"n\":{n},\"d\":{d},\"f\":{jsonNats f}," ++
  s!"\"vizinhanca\":{vizinhanca d},\"h\":{jsonInts (hVetor d f)}," ++
  s!"\"dehnSommerville\":{dehnSommerville d f}}"

def apiEnvoltoria : String :=
  let casca := envoltoria nuvem
  s!"\{\"pontos\":{nuvem.length},\"vertices\":{casca.length}," ++
  "\"envoltoria\":[" ++
  String.intercalate ","
    (casca.map (fun p => s!"[{p.1},{p.2}]")) ++
  s!"],\"area\":\"{fmtFracao (areaDobro casca) 2}\"}}"

def apiDehn : String :=
  s!"\{\"octaedro\":{jsonInts (hVetor 3 (fCross 3))}," ++
  s!"\"icosaedro\":{jsonInts (hVetor 3 [12, 30, 20])}," ++
  s!"\"cross4\":{jsonInts (hVetor 4 (fCross 4))}," ++
  s!"\"ciclico84\":{jsonInts (hVetor 4 (fCiclico4 8))}," ++
  s!"\"simetrico\":{dehnSommerville 4 (fCiclico4 8)}}}"

def textoAjuda : String :=
  "Uso: ara377 <comando>\n\n" ++
  "  demo         resumo determinístico do agente\n" ++
  "  platonicos   os cinco sólidos e Euler V-E+F=2\n" ++
  "  familias     simplex, cubo e cross em d=2..5\n" ++
  "  dualidade    cubo ↔ octaedro e companhia\n" ++
  "  envoltoria   envoltório convexo 2D (monotone chain)\n" ++
  "  pick         teorema de Pick em três polígonos de rede\n" ++
  "  ehrhart      pontos de rede de t·P (fórmula × força bruta)\n" ++
  "  ciclicos     politopos cíclicos C(n,3) e C(n,4)\n" ++
  "  dehn         Dehn–Sommerville e o h-vetor\n" ++
  "  provas       teoremas Lean conferidos na compilação\n" ++
  "  grafico      SVG da folha de origami (stdout)\n" ++
  "  pagina       página HTML da folha (stdout)\n" ++
  "  api <nome> [parâmetros]   JSON (resumo, platonicos,\n" ++
  "               familias <d>, pick <polígono>,\n" ++
  "               ciclico <n> <d>, envoltoria, dehn)\n" ++
  "  ajuda        esta ajuda\n" ++
  "  --version    ARA 377 1.0.0"

/-- Erro de parâmetro: JSON no stdout e código de saída 2. -/
def erroParametro (msg : String) : IO UInt32 := do
  IO.println s!"\{\"erro\":\"{msg}\"}"
  return 2

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--version"] => IO.println "ARA 377 1.0.0"; return 0
  | ["demo"] => IO.println textoDemo; return 0
  | ["platonicos"] => IO.println textoPlatonicos; return 0
  | ["familias"] => IO.println textoFamilias; return 0
  | ["dualidade"] => IO.println textoDualidade; return 0
  | ["envoltoria"] => IO.println textoEnvoltoria; return 0
  | ["pick"] => IO.println textoPick; return 0
  | ["ehrhart"] => IO.println textoEhrhart; return 0
  | ["ciclicos"] => IO.println textoCiclicos; return 0
  | ["dehn"] => IO.println textoDehn; return 0
  | ["provas"] => IO.println textoProvas; return 0
  | ["grafico"] => IO.println textoGrafico; return 0
  | ["pagina"] => IO.println textoPagina; return 0
  | ["ajuda"] => IO.println textoAjuda; return 0
  | ["api", "resumo"] => IO.println apiResumo; return 0
  | ["api", "platonicos"] => IO.println apiPlatonicos; return 0
  | ["api", "envoltoria"] => IO.println apiEnvoltoria; return 0
  | ["api", "dehn"] => IO.println apiDehn; return 0
  | ["api", "familias", dStr] =>
      match dStr.toNat? with
      | some d =>
          if 2 <= d && d <= 6 then
            IO.println (apiFamilias d); return 0
          else erroParametro "d fora do intervalo 2..6"
      | none => erroParametro "d deve ser um inteiro"
  | ["api", "pick", nome] =>
      match nome with
      | "trapezio" => IO.println (apiPick nome trapezio); return 0
      | "triangulo" => IO.println (apiPick nome trianguloRede); return 0
      | "pentagono" => IO.println (apiPick nome pentagonoRede); return 0
      | _ => erroParametro "poligono deve ser trapezio, triangulo ou pentagono"
  | ["api", "ciclico", nStr, dStr] =>
      match nStr.toNat?, dStr.toNat? with
      | some n, some d =>
          if (d = 3 && 4 <= n && n <= 12) || (d = 4 && 5 <= n && n <= 12) then
            IO.println (apiCiclico n d); return 0
          else erroParametro "use d=3 com n em 4..12 ou d=4 com n em 5..12"
      | _, _ => erroParametro "n e d devem ser inteiros"
  | "api" :: _ =>
      IO.println "{\"erro\":\"rota de API desconhecida\"}"
      return 3
  | _ =>
      IO.eprintln textoAjuda
      return 1

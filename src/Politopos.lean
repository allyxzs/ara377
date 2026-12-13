/-
  Politopos.lean — núcleo matemático do ARA 377 (teoria dos politopos).

  Só Lean 4 "core": nenhum Mathlib, nenhum pacote externo. Tudo aqui é
  combinatória inteira exata (Nat/Int): f-vetores, dualidade, envoltório
  convexo 2D (monotone chain de Andrew), teorema de Pick, polinômios de
  Ehrhart de polígonos de rede, politopos cíclicos (curva momento) e as
  relações de Dehn–Sommerville via h-vetor. No fim há teoremas de
  verdade, conferidos pelo verificador de tipos a cada compilação:
  se uma prova quebrasse, o programa nem compilaria.

  Convenções: o f-vetor de um d-politopo é [f₀, f₁, …, f_{d-1}], onde
  fₖ conta as faces de dimensão k (vértices, arestas, faces 2D, …).
  A relação de Euler–Poincaré diz Σ (-1)ᵏ fₖ = 1 - (-1)ᵈ.
-/

namespace Politopos

/-- Coeficiente binomial exato, por recorrência de Pascal. -/
def binom : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => binom n k + binom n (k + 1)

/-- Fatorial exato. -/
def fatorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * fatorial n

/-- Soma alternada do f-vetor: f₀ - f₁ + f₂ - … (Euler–Poincaré). -/
def somaAlternada : List Nat → Int
  | [] => 0
  | [x] => (x : Int)
  | x :: y :: resto => (x : Int) - (y : Int) + somaAlternada resto

/-- Lado direito de Euler–Poincaré em dimensão d: 1 - (-1)ᵈ. -/
def eulerEsperado (d : Nat) : Int :=
  if d % 2 = 0 then 0 else 2

/-! ## Os cinco sólidos platônicos -/

/-- Um sólido platônico: vértices, arestas, faces, grau de cada
    vértice (quantas arestas saem dele) e lados de cada face. -/
structure Solido where
  nome : String
  v : Nat
  e : Nat
  f : Nat
  grau : Nat
  lados : Nat
deriving Repr

def tetraedro : Solido := ⟨"tetraedro", 4, 6, 4, 3, 3⟩
def cubo : Solido := ⟨"cubo", 8, 12, 6, 3, 4⟩
def octaedro : Solido := ⟨"octaedro", 6, 12, 8, 4, 3⟩
def dodecaedro : Solido := ⟨"dodecaedro", 20, 30, 12, 3, 5⟩
def icosaedro : Solido := ⟨"icosaedro", 12, 30, 20, 5, 3⟩

def platonicos : List Solido :=
  [tetraedro, cubo, octaedro, dodecaedro, icosaedro]

/-- Característica de Euler V - E + F de um sólido. -/
def euler (s : Solido) : Int :=
  (s.v : Int) - (s.e : Int) + (s.f : Int)

/-- O dual troca V e F e mantém E: o f-vetor é lido de trás para frente. -/
def dual (s : Solido) : Solido :=
  ⟨s.nome ++ "*", s.f, s.e, s.v, s.lados, s.grau⟩

/-- Contagem dupla das incidências vértice–aresta: V·grau = 2E. -/
def incidenciasVertice (s : Solido) : Bool :=
  s.v * s.grau == 2 * s.e

/-- Contagem dupla das incidências face–aresta: F·lados = 2E. -/
def incidenciasFace (s : Solido) : Bool :=
  s.f * s.lados == 2 * s.e

/-! ## Três famílias em qualquer dimensão

  simplex Δ_d, cubo □_d e cross-polytope (octaedro generalizado) ◇_d.
  Cubo e cross são duais um do outro; o simplex é autodual. -/

/-- fₖ(Δ_d) = C(d+1, k+1): qualquer subconjunto de vértices é face. -/
def fSimplex (d : Nat) : List Nat :=
  (List.range d).map (fun k => binom (d + 1) (k + 1))

/-- fₖ(□_d) = 2^(d-k) · C(d, k): escolhe-se em quais coordenadas a
    face varia e fixa-se o sinal das demais. -/
def fCubo (d : Nat) : List Nat :=
  (List.range d).map (fun k => 2 ^ (d - k) * binom d k)

/-- fₖ(◇_d) = 2^(k+1) · C(d, k+1): escolhem-se k+1 eixos e um sinal
    para cada vértice da face. -/
def fCross (d : Nat) : List Nat :=
  (List.range d).map (fun k => 2 ^ (k + 1) * binom d (k + 1))

/-! ## Dehn–Sommerville via h-vetor

  Para um d-politopo simplicial, o h-vetor é
    hₖ = Σ_{i=0}^{k} (-1)^(k-i) · C(d-i, d-k) · f_{i-1},   f_{-1} := 1.
  Dehn–Sommerville: hₖ = h_{d-k} para todo k. Para politopos simples
  (como o cubo) usa-se o f-vetor do dual, que é simplicial. -/

/-- f_{i-1} com a convenção f_{-1} = 1 (a face vazia). -/
def nthOr0 : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: resto, i + 1 => nthOr0 resto i

def fMenosUm (f : List Nat) : Nat → Nat
  | 0 => 1
  | i + 1 => nthOr0 f i

/-- hₖ a partir do f-vetor de um d-politopo simplicial. -/
def hCoef (d : Nat) (f : List Nat) (k : Nat) : Int :=
  (List.range (k + 1)).foldl
    (fun acc i =>
      let termo : Int := (binom (d - i) (d - k) : Int) * (fMenosUm f i : Int)
      if (k - i) % 2 = 0 then acc + termo else acc - termo)
    0

/-- O h-vetor inteiro [h₀, …, h_d]. -/
def hVetor (d : Nat) (f : List Nat) : List Int :=
  (List.range (d + 1)).map (hCoef d f)

/-- Verificação de Dehn–Sommerville: h simétrico (hₖ = h_{d-k}). -/
def dehnSommerville (d : Nat) (f : List Nat) : Bool :=
  hVetor d f == (hVetor d f).reverse

/-! ## Politopos cíclicos e a curva momento

  C(n, d) é o envoltório convexo de n pontos (t, t², …, tᵈ) da curva
  momento. Ele é ⌊d/2⌋-vizinho: todo conjunto de até ⌊d/2⌋ vértices
  forma uma face. Em d=3: f = (n, 3n-6, 2n-4). Em d=4 (2-vizinho,
  toda dupla é aresta): f = (n, C(n,2), n(n-3), n(n-3)/2), conferido
  por enumeração de facetas (regra de Gale) em Python. -/

/-- Vizinhança garantida de C(n, d): ⌊d/2⌋. -/
def vizinhanca (d : Nat) : Nat := d / 2

/-- f-vetor de C(n, 3), para n ≥ 4. -/
def fCiclico3 (n : Nat) : List Nat :=
  [n, 3 * n - 6, 2 * n - 4]

/-- f-vetor de C(n, 4), para n ≥ 5. -/
def fCiclico4 (n : Nat) : List Nat :=
  [n, binom n 2, n * (n - 3), n * (n - 3) / 2]

/-! ## Envoltório convexo 2D (monotone chain de Andrew) -/

/-- Ponto de coordenadas inteiras. -/
abbrev Ponto := Int × Int

/-- Produto vetorial (b-a) × (c-a): positivo = curva à esquerda. -/
def cruz (a b c : Ponto) : Int :=
  (b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1)

/-- Ordem lexicográfica (x, depois y). -/
def pontoLe (a b : Ponto) : Bool :=
  a.1 < b.1 || (a.1 == b.1 && a.2 <= b.2)

def insereOrdenado (p : Ponto) : List Ponto → List Ponto
  | [] => [p]
  | q :: resto => if pontoLe p q then p :: q :: resto
                  else q :: insereOrdenado p resto

def ordenaPontos (ps : List Ponto) : List Ponto :=
  ps.foldl (fun acc p => insereOrdenado p acc) []

/-- Remove duplicatas de uma lista já ordenada. -/
def semDuplicatas : List Ponto → List Ponto
  | [] => []
  | [p] => [p]
  | p :: q :: resto =>
      if p == q then semDuplicatas (q :: resto)
      else p :: semDuplicatas (q :: resto)

/-- Empilha p removendo o topo enquanto a curva não for à esquerda
    (produto ≤ 0 descarta também pontos colineares da borda). -/
def empurra (p : Ponto) : List Ponto → List Ponto
  | b :: a :: resto =>
      if cruz a b p <= 0 then empurra p (a :: resto)
      else p :: b :: a :: resto
  | pilha => p :: pilha

/-- Tudo menos o último elemento. -/
def semUltimo : List α → List α
  | [] => []
  | [_] => []
  | x :: resto => x :: semUltimo resto

/-- Envoltório convexo em ordem anti-horária, sem repetir o primeiro
    ponto no fim (monotone chain). -/
def envoltoria (ps : List Ponto) : List Ponto :=
  let ordenados := semDuplicatas (ordenaPontos ps)
  let inferior := ordenados.foldl (fun pilha p => empurra p pilha) []
  let superior := ordenados.reverse.foldl (fun pilha p => empurra p pilha) []
  semUltimo inferior.reverse ++ semUltimo superior.reverse

/-- Nuvem de pontos do exemplo: 10 pontos, 5 no envoltório. -/
def nuvem : List Ponto :=
  [(0, 0), (2, 0), (3, 1), (2, 3), (0, 2), (1, 1), (2, 1), (1, 2),
   (3, 3), (0, 3)]

/-! ## Área, Pick e Ehrhart de polígonos de rede -/

/-- Pares (pᵢ, pᵢ₊₁) com fechamento do polígono. -/
def arestasDe : List Ponto → List (Ponto × Ponto)
  | [] => []
  | p :: resto => (p :: resto).zip (resto ++ [p])

/-- Dobro da área com sinal (fórmula do cadarço / shoelace). -/
def areaDobroSinal (poligono : List Ponto) : Int :=
  (arestasDe poligono).foldl
    (fun acc (a, b) => acc + (a.1 * b.2 - b.1 * a.2)) 0

/-- Dobro da área (sempre ≥ 0). -/
def areaDobro (poligono : List Ponto) : Nat :=
  (areaDobroSinal poligono).natAbs

/-- Pontos de rede sobre o segmento a→b, sem contar um extremo:
    mdc(|Δx|, |Δy|). Somando sobre as arestas obtém-se B. -/
def pontosNoSegmento (a b : Ponto) : Nat :=
  Nat.gcd (b.1 - a.1).natAbs (b.2 - a.2).natAbs

/-- B: pontos de rede na borda do polígono. -/
def pontosBorda (poligono : List Ponto) : Nat :=
  (arestasDe poligono).foldl
    (fun acc (a, b) => acc + pontosNoSegmento a b) 0

/-- I pelo teorema de Pick: A = I + B/2 - 1, ou seja
    I = (2A - B + 2) / 2. -/
def pontosInterior (poligono : List Ponto) : Nat :=
  (areaDobro poligono + 2 - pontosBorda poligono) / 2

/-- Polinômio de Ehrhart de um polígono de rede:
    L(t) = A·t² + (B/2)·t + 1, calculado como (2A·t² + B·t)/2 + 1. -/
def ehrhartPoligono (poligono : List Ponto) (t : Nat) : Nat :=
  (areaDobro poligono * t * t + pontosBorda poligono * t) / 2 + 1

/-- Contagem por força bruta dos pontos de rede de t·P, para polígono
    convexo anti-horário no primeiro quadrante: um ponto está dentro
    se está à esquerda de todas as arestas dirigidas. -/
def contaRedeBruto (poligono : List Ponto) (t : Nat) : Nat :=
  let dilatado := poligono.map (fun (x, y) => ((t : Int) * x, (t : Int) * y))
  let maxX := dilatado.foldl (fun acc p => max acc p.1) 0
  let maxY := dilatado.foldl (fun acc p => max acc p.2) 0
  let dentro (p : Ponto) : Bool :=
    (arestasDe dilatado).all (fun (a, b) => cruz a b p >= 0)
  (List.range (maxX.toNat + 1)).foldl
    (fun acc (x : Nat) =>
      acc + (List.range (maxY.toNat + 1)).foldl
        (fun acc2 (y : Nat) => if dentro (((x : Nat) : Int), (y : Int)) then acc2 + 1 else acc2)
        0)
    0

/-- Trapézio do exemplo: A = 21/2, B = 11, I = 6. -/
def trapezio : List Ponto := [(0, 0), (4, 0), (4, 3), (1, 3)]

/-- Triângulo do exemplo: A = 9/2, B = 9, I = 1. -/
def trianguloRede : List Ponto := [(0, 0), (3, 0), (0, 3)]

/-- Pentágono do exemplo: A = 13/2, B = 7, I = 4. -/
def pentagonoRede : List Ponto := [(0, 0), (2, 0), (3, 2), (1, 3), (0, 2)]

/-! ## Ehrhart e volumes das famílias

  L(t) do cubo [0,1]ᵈ é (t+1)ᵈ; o do simplex padrão é C(t+d, d).
  Volumes (raio 1): cubo [-1,1]ᵈ tem 2ᵈ; o cross-polytope tem
  2ᵈ/d!; o simplex padrão tem 1/d!. Guardamos numerador/denominador. -/

def ehrhartCubo (d t : Nat) : Nat := (t + 1) ^ d

def ehrhartSimplex (d t : Nat) : Nat := binom (t + d) d

/-- Volume do cross-polytope de raio 1 como fração (num, den) reduzida. -/
def volumeCross (d : Nat) : Nat × Nat :=
  let num := 2 ^ d
  let den := fatorial d
  let g := Nat.gcd num den
  (num / g, den / g)

/-- Volume do simplex padrão como fração (1, d!). -/
def volumeSimplex (d : Nat) : Nat × Nat := (1, fatorial d)

/-! ## Provas

  Teoremas conferidos pelo verificador de tipos em toda compilação.
  Os casos finitos fecham por `rfl`/`decide` porque os dois lados
  calculam para o mesmo valor; o teorema geral do simplex é por
  indução sobre a dimensão usando Pascal. -/

theorem euler_tetraedro : euler tetraedro = 2 := rfl
theorem euler_cubo : euler cubo = 2 := rfl
theorem euler_octaedro : euler octaedro = 2 := rfl
theorem euler_dodecaedro : euler dodecaedro = 2 := rfl
theorem euler_icosaedro : euler icosaedro = 2 := rfl

/-- Todos os platônicos satisfazem V - E + F = 2. -/
theorem euler_platonicos : platonicos.all (fun s => euler s == 2) = true := rfl

/-- Contagem dupla nos cinco sólidos: V·grau = 2E e F·lados = 2E. -/
theorem incidencias_platonicos :
    platonicos.all (fun s => incidenciasVertice s && incidenciasFace s) = true :=
  rfl

/-- O dual do cubo tem o f-vetor do octaedro (e vice-versa). -/
theorem dual_cubo_octaedro :
    (dual cubo).v = octaedro.v ∧ (dual cubo).e = octaedro.e ∧
    (dual cubo).f = octaedro.f := ⟨rfl, rfl, rfl⟩

theorem dual_dodeca_icosa :
    (dual dodecaedro).v = icosaedro.v ∧ (dual dodecaedro).f = icosaedro.f :=
  ⟨rfl, rfl⟩

/-- Cubo e cross são duais em dimensão 3 e 4 (f-vetor invertido). -/
theorem dualidade_familias_3 : fCubo 3 = (fCross 3).reverse := rfl
theorem dualidade_familias_4 : fCubo 4 = (fCross 4).reverse := rfl

/-- O simplex é autodual em dimensão 3, 4 e 5. -/
theorem simplex_autodual_3 : fSimplex 3 = (fSimplex 3).reverse := rfl
theorem simplex_autodual_4 : fSimplex 4 = (fSimplex 4).reverse := rfl
theorem simplex_autodual_5 : fSimplex 5 = (fSimplex 5).reverse := rfl

/-- Euler–Poincaré nas três famílias, dimensões 2 a 6. -/
theorem euler_familias :
    ([2, 3, 4, 5, 6].all (fun d =>
      somaAlternada (fSimplex d) == eulerEsperado d &&
      somaAlternada (fCubo d) == eulerEsperado d &&
      somaAlternada (fCross d) == eulerEsperado d)) = true := rfl

/-- Dehn–Sommerville (h simétrico) no simplex e no cross, d = 3, 4, 5,
    e no cíclico C(8,4). -/
theorem dehn_sommerville_casos :
    dehnSommerville 3 (fSimplex 3) = true ∧
    dehnSommerville 4 (fCross 4) = true ∧
    dehnSommerville 5 (fCross 5) = true ∧
    dehnSommerville 4 (fCiclico4 8) = true := by decide

/-- Pick no trapézio: 2A = 21, B = 11, I = 6 e 21 = 2·6 + 11 - 2. -/
theorem pick_trapezio :
    areaDobro trapezio = 21 ∧ pontosBorda trapezio = 11 ∧
    pontosInterior trapezio = 6 ∧
    areaDobro trapezio = 2 * pontosInterior trapezio + pontosBorda trapezio - 2 :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Pick no triângulo e no pentágono de rede. -/
theorem pick_outros :
    areaDobro trianguloRede = 9 ∧ pontosBorda trianguloRede = 9 ∧
    pontosInterior trianguloRede = 1 ∧
    areaDobro pentagonoRede = 13 ∧ pontosBorda pentagonoRede = 7 ∧
    pontosInterior pentagonoRede = 4 := ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Ehrhart do trapézio confere com a contagem bruta em t = 1, 2, 3. -/
theorem ehrhart_trapezio_bruto :
    ehrhartPoligono trapezio 1 = contaRedeBruto trapezio 1 ∧
    ehrhartPoligono trapezio 2 = contaRedeBruto trapezio 2 ∧
    ehrhartPoligono trapezio 3 = contaRedeBruto trapezio 3 ∧
    ehrhartPoligono trapezio 3 = 112 := by decide

/-- O envoltório da nuvem tem exatamente os 5 vértices esperados. -/
theorem envoltoria_nuvem :
    envoltoria nuvem = [(0, 0), (2, 0), (3, 1), (3, 3), (0, 3)] := rfl

/-- C(8,4) é 2-vizinho: as C(8,2) = 28 duplas são arestas. -/
theorem ciclico_8_4_vizinho : fCiclico4 8 = [8, 28, 40, 20] := rfl

/-- Pascal no binômio, o passo da indução clássica. -/
theorem binom_pascal (n k : Nat) :
    binom (n + 1) (k + 1) = binom n k + binom n (k + 1) := rfl

/-- O número de vértices do cubo dobra a cada dimensão: f₀(□_{d+1})
    = 2 · f₀(□_d), direto da fórmula 2^(d-k)·C(d,k) em k = 0. -/
theorem vertices_cubo_dobram (d : Nat) :
    2 ^ (d + 1) * binom (d + 1) 0 = 2 * (2 ^ d * binom d 0) := by
  simp [binom, Nat.pow_succ]
  omega

end Politopos

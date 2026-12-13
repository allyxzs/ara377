# Changelog

## 1.0.0 — 2026-12-13

- Lançamento do ARA 377: teoria dos politopos em Lean 4
  (só o núcleo/core da linguagem, sem Mathlib e sem pacotes externos;
  build com Lake, toolchain fixada em `lean-toolchain`).
- Os cinco sólidos platônicos com Euler V-E+F=2, contagem dupla de
  incidências e dualidade (cubo ↔ octaedro, dodecaedro ↔ icosaedro).
- Famílias simplex, cubo e cross-polytope em qualquer dimensão:
  f-vetores por fórmula fechada, Euler–Poincaré e volumes.
- Envoltório convexo 2D por monotone chain (Andrew), teorema de Pick
  e polinômios de Ehrhart de polígonos de rede conferidos por força
  bruta; Ehrhart do cubo e do simplex.
- Politopos cíclicos C(n,3) e C(n,4) da curva momento, vizinhança
  ⌊d/2⌋ e relações de Dehn–Sommerville via h-vetor simétrico.
- Provas em Lean conferidas pelo verificador de tipos: Euler nos
  platônicos, dualidade/autodualidade, Pick, Ehrhart × força bruta,
  envoltório da nuvem, Dehn–Sommerville em casos, Pascal e a
  duplicação dos vértices do cubo.
- CLI com comandos, demo determinística, página-folha de origami e
  API JSON geradas pelo núcleo; servidor despachante em Python só em
  127.0.0.1:3770.

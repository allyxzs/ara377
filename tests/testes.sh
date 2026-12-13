#!/bin/sh
# testes.sh — harness do ARA 377 (sh puro, sem framework).
# Cada verificação roda o binário Lean e confere um trecho exato da
# saída (âncoras numéricas conferidas antes em Python: f-vetores das
# famílias, facetas de C(n,4) por enumeração/Gale, Pick e Ehrhart por
# contagem bruta de pontos de rede, h-vetores).
# Sai com 0 se tudo passar, 1 se algo falhar.
set -u
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR" || exit 1
BIN=./bin/ara377
TOTAL=0
FALHAS=0

confere() {
  nome=$1; trecho=$2; shift 2
  TOTAL=$((TOTAL + 1))
  saida=$("$@" 2>/dev/null)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    echo "FALHOU: $nome (código $codigo)"
    FALHAS=$((FALHAS + 1))
    return
  fi
  case "$saida" in
    *"$trecho"*) ;;
    *)
      echo "FALHOU: $nome (não achei: $trecho)"
      FALHAS=$((FALHAS + 1))
      ;;
  esac
}

confere_codigo() {
  nome=$1; esperado=$2; shift 2
  TOTAL=$((TOTAL + 1))
  "$@" >/dev/null 2>&1
  codigo=$?
  if [ "$codigo" -ne "$esperado" ]; then
    echo "FALHOU: $nome (código $codigo, esperado $esperado)"
    FALHAS=$((FALHAS + 1))
  fi
}

# versão e demo
confere "versão" "ARA 377 1.0.0" $BIN --version
TOTAL=$((TOTAL + 1))
if [ "$($BIN demo)" != "$($BIN demo)" ]; then
  echo "FALHOU: demo determinística"
  FALHAS=$((FALHAS + 1))
fi
confere "demo título" "Teoria dos politopos em Lean 4" $BIN demo
confere "demo slogan" "Dobrar o papel, contar as faces" $BIN demo
confere "demo platônicos" "dodecaedro (20,30,12), icosaedro (12,30,20)" $BIN demo
confere "demo euler" "V - E + F = 2 nos cinco" $BIN demo
confere "demo famílias d4" "simplex [5, 10, 10, 5], cubo" $BIN demo
confere "demo cubo d4" "[16, 32, 24, 8], cross [8, 24, 32, 16]" $BIN demo
confere "demo envoltório" "(0,0) → (2,0) → (3,1) → (3,3) → (0,3), área 17/2" $BIN demo
confere "demo pick" "A = 21/2, B = 11, I = 6" $BIN demo
confere "demo ehrhart" "L(1)=17, L(2)=54, L(3)=112" $BIN demo
confere "demo cíclico" "C(8,4): f = [8, 28, 40, 20]" $BIN demo
confere "demo dehn" "h(C(8,4)) = [1, 4, 10, 4, 1]" $BIN demo

# platônicos
confere "tetraedro" "tetraedro  V=4  E=6  F=4  V-E+F=2" $BIN platonicos
confere "cubo" "cubo  V=8  E=12  F=6  V-E+F=2  grau 3, faces de 4 lados" $BIN platonicos
confere "octaedro" "octaedro  V=6  E=12  F=8  V-E+F=2  grau 4" $BIN platonicos
confere "dodecaedro" "dodecaedro  V=20  E=30  F=12" $BIN platonicos
confere "icosaedro" "icosaedro  V=12  E=30  F=20  V-E+F=2  grau 5" $BIN platonicos
confere "contagem dupla" "V·grau = 2E e F·lados = 2E" $BIN platonicos
confere "dualidade platônica" "cubo ↔ octaedro (8,12,6) ↔ (6,12,8)" $BIN platonicos

# famílias e dualidade
confere "famílias d2" "d=2  simplex [3, 3]  cubo [4, 4]  cross [4, 4]" $BIN familias
confere "famílias d3" "d=3  simplex [4, 6, 4]  cubo [8, 12, 6]  cross [6, 12, 8]" $BIN familias
confere "famílias d5" "d=5  simplex [6, 15, 20, 15, 6]  cubo [32, 80, 80, 40, 10]  cross [10, 40, 80, 80, 32]" $BIN familias
confere "volumes" "cross de raio 1: 2^d/d! (d=3: 4/3; d=4: 2/3)" $BIN familias
confere "volume simplex" "simplex padrão 1/d! (d=3: 1/6; d=4: 1/24)" $BIN familias
confere "dual hipercubo" "hipercubo (d=4) [16, 32, 24, 8] ↔ cross 4D [8, 24, 32, 16]" $BIN dualidade
confere "dual tetraedro" "tetraedro [4, 6, 4] ↔ ele mesmo" $BIN dualidade

# envoltório
confere "envoltório vértices" "envoltório (5 vértices, anti-horário)" $BIN envoltoria
confere "envoltório área" "área do envoltório: 17/2 (2A = 17" $BIN envoltoria
confere "envoltório nuvem" "nuvem de 10 pontos" $BIN envoltoria

# pick e ehrhart
confere "pick trapézio" "A = 21/2, B = 11, I = 6" $BIN pick
confere "pick triângulo" "A = 9/2, B = 9, I = 1" $BIN pick
confere "pick pentágono" "A = 13/2, B = 7, I = 4" $BIN pick
confere "ehrhart trapézio" "L(1)=17, L(2)=54, L(3)=112, L(4)=191" $BIN ehrhart
confere "ehrhart triângulo" "L(1)=10, L(2)=28, L(3)=55" $BIN ehrhart
confere "ehrhart cubo" "L(1)=8, L(2)=27, L(3)=64, L(4)=125" $BIN ehrhart
confere "ehrhart simplex" "L(1)=4, L(2)=10, L(3)=20, L(4)=35" $BIN ehrhart
confere "ehrhart força bruta" "tem 17, 54 e 112 pontos em t = 1, 2, 3" $BIN ehrhart

# cíclicos
confere "cíclico 7,3" "C(7,3) f = [7, 15, 10]" $BIN ciclicos
confere "cíclico 10,3" "C(10,3) f = [10, 24, 16]" $BIN ciclicos
confere "cíclico 6,4" "C(6,4) f = [6, 15, 18, 9]" $BIN ciclicos
confere "cíclico 8,4" "C(8,4) f = [8, 28, 40, 20]" $BIN ciclicos
confere "cíclico 10,4" "C(10,4) f = [10, 45, 70, 35]" $BIN ciclicos
confere "vizinhança" "toda dupla é aresta" $BIN ciclicos

# dehn-sommerville
confere "h simplex" "h=[1, 1, 1, 1]" $BIN dehn
confere "h octaedro" "h=[1, 3, 3, 1]" $BIN dehn
confere "h icosaedro" "h=[1, 9, 9, 1]" $BIN dehn
confere "h cross4" "h=[1, 4, 6, 4, 1]" $BIN dehn
confere "h cíclico84" "h=[1, 4, 10, 4, 1]" $BIN dehn
confere "h cross5" "h=[1, 5, 10, 10, 5, 1]" $BIN dehn

# provas
confere "provas euler" "euler_platonicos" $BIN provas
confere "provas pick" "pick_trapezio" $BIN provas
confere "provas ehrhart" "ehrhart_trapezio_bruto" $BIN provas
confere "provas envoltório" "envoltoria_nuvem" $BIN provas
confere "provas pascal" "binom_pascal" $BIN provas
confere "provas cubo dobra" "vertices_cubo_dobram" $BIN provas

# gráfico e página
TOTAL=$((TOTAL + 1))
if [ "$($BIN grafico)" != "$(cat assets/grafico.svg)" ]; then
  echo "FALHOU: grafico byte a byte com assets/grafico.svg"
  FALHAS=$((FALHAS + 1))
fi
confere "grafico svg" "<svg xmlns=" $BIN grafico
confere "grafico título" "Rede do cubo e f-vetores duais" $BIN grafico
confere "grafico vinco" "vinco de montanha" $BIN grafico
confere "grafico cubo" "cubo: V=8, E=12, F=6" $BIN grafico
confere "página título" "ARA 377 — Teoria dos politopos" $BIN pagina
confere "página slogan" "Dobrar o papel, contar as faces" $BIN pagina
confere "página tabela" "<td>dodecaedro</td><td>20</td><td>30</td><td>12</td>" $BIN pagina
confere "página formulário" "action=\"/api/familias\"" $BIN pagina
confere "página pick" "A = 21/2, B = 11, I = 6" $BIN pagina

# API JSON
confere "api resumo" "\"projeto\":\"ARA 377\"" $BIN api resumo
confere "api resumo porta" "\"porta\":3770" $BIN api resumo
confere "api resumo cíclico" "\"ciclico84\":[8,28,40,20]" $BIN api resumo
confere "api platônicos" "\"nome\":\"icosaedro\",\"v\":12,\"e\":30,\"f\":20" $BIN api platonicos
confere "api famílias d4" "\"cubo\":[16,32,24,8],\"cross\":[8,24,32,16],\"euler\":0" $BIN api familias 4
confere "api famílias d3" "\"simplex\":[4,6,4],\"cubo\":[8,12,6],\"cross\":[6,12,8],\"euler\":2" $BIN api familias 3
confere "api pick trapézio" "\"area\":\"21/2\",\"areaDobro\":21,\"borda\":11,\"interior\":6,\"ehrhart\":[17,54,112,191]" $BIN api pick trapezio
confere "api pick triângulo" "\"borda\":9,\"interior\":1,\"ehrhart\":[10,28,55,91]" $BIN api pick triangulo
confere "api pick pentágono" "\"borda\":7,\"interior\":4,\"ehrhart\":[11,34,70,119]" $BIN api pick pentagono
confere "api cíclico 8,4" "\"f\":[8,28,40,20],\"vizinhanca\":2,\"h\":[1,4,10,4,1],\"dehnSommerville\":true" $BIN api ciclico 8 4
confere "api cíclico 7,3" "\"f\":[7,15,10],\"vizinhanca\":1,\"h\":[1,4,4,1]" $BIN api ciclico 7 3
confere "api envoltoria" "\"pontos\":10,\"vertices\":5,\"envoltoria\":[[0,0],[2,0],[3,1],[3,3],[0,3]],\"area\":\"17/2\"" $BIN api envoltoria
confere "api dehn" "\"ciclico84\":[1,4,10,4,1],\"simetrico\":true" $BIN api dehn
confere_codigo "api d inválido sai 2" 2 $BIN api familias 9
confere_codigo "api d texto sai 2" 2 $BIN api familias x
confere_codigo "api polígono inválido sai 2" 2 $BIN api pick circulo
confere_codigo "api cíclico inválido sai 2" 2 $BIN api ciclico 4 4
confere_codigo "api rota desconhecida sai 3" 3 $BIN api nada
confere_codigo "comando desconhecido sai 1" 1 $BIN voar
confere "ajuda" "Uso: ara377 <comando>" $BIN ajuda

echo "$((TOTAL - FALHAS))/$TOTAL testes passaram"
[ "$FALHAS" -eq 0 ]

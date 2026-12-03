#!/usr/bin/env bash
# scripts/run_all.sh
# Compila y ejecuta los testbenches del proyecto MIPS con Icarus Verilog.
# Funciona desde cualquier carpeta: el script se ubica solo en la raíz del repo
# (necesario porque las rutas mem/*.hex son relativas a la raíz).
#
# Uso:
#   ./scripts/run_all.sh                    corre todos los testbenches
#   ./scripts/run_all.sh next_pc_logic      corre solo uno
#   ./scripts/run_all.sh pc_imem --wave     corre uno y abre GTKWave
#   ./scripts/run_all.sh --list             lista los testbenches registrados
#   ./scripts/run_all.sh -h                 ayuda
#
# Código de salida: 0 si todo pasó, 1 si algún testbench falló o no compiló.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1

BUILD="build"
mkdir -p "$BUILD"

# ------------------------------------------------------------------
# Registro de testbenches: "nombre|testbench|archivos fuente (separados por espacio)"
# Agregar aquí cada testbench nuevo. Si falta algún archivo, se omite (SKIP).
# ------------------------------------------------------------------
# Fuentes de las pruebas que usan el testbench base: todo src/ mas tb/tb_base.v
TOP_SRCS="src/*.v tb/tb_base.v"

TESTS=(
  "pc_imem|tb/tb_pc_imem.v|src/pc.v src/instruction_memory.v"
  "next_pc_logic|tb/tb_next_pc_logic.v|src/next_pc_logic.v"
  "control_unit|tb/tb_control_unit.v|src/control_unit.v"
  "data_memory|tb/tb_data_memory.v|src/data_memory.v"
  "control_dmem|tb/tb_control_dmem.v|src/control_unit.v src/data_memory.v"
  "alu|tb/tb_alu.v|src/alu.v"
  "alu_control|tb/tb_alu_control.v|src/alu_control.v"
  "alu_path|tb/tb_alu_path.v|src/control_unit.v src/alu_control.v src/alu.v"
  "register_file|tb/tb_register_file.v|src/register_file.v"
  "sign_ext|tb/tb_sign_ext.v|src/sign_ext.v"
  "mux2|tb/tb_mux2.v|src/mux2.v"
  "exec_path|tb/tb_exec_path.v|src/control_unit.v src/register_file.v src/sign_ext.v src/mux2.v src/alu_control.v src/alu.v src/data_memory.v"
  "mips_top|tb/tb_mips_top.v|src/*.v"
  "ejemplo_base|tb/tb_ejemplo_base.v|$TOP_SRCS"
<<<<<<< HEAD
  "humo|tb/tb_humo.v|$TOP_SRCS"
  "addsub|tb/tb_addsub.v|$TOP_SRCS"
  "andor|tb/tb_andor.v|$TOP_SRCS"
  "slt|tb/tb_slt.v|$TOP_SRCS"
  "j|tb/tb_j.v|$TOP_SRCS"
=======
  "addi_slti|tb/tb_addi_slti.v|$TOP_SRCS"
  "andi_ori|tb/tb_andi_ori.v|$TOP_SRCS"
  "lw_sw|tb/tb_lw_sw.v|$TOP_SRCS"
  "beq|tb/tb_beq.v|$TOP_SRCS"
>>>>>>> origin/main
)

# ------------------------------------------------------------------
# Colores (solo si la salida es una terminal)
# ------------------------------------------------------------------
if [[ -t 1 ]]; then
  GREEN=$'\e[32m'; RED=$'\e[31m'; YELLOW=$'\e[33m'; BOLD=$'\e[1m'; RESET=$'\e[0m'
else
  GREEN=""; RED=""; YELLOW=""; BOLD=""; RESET=""
fi

usage() {
  sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

list_tests() {
  echo "Testbenches registrados:"
  local entry name tb srcs
  for entry in "${TESTS[@]}"; do
    IFS='|' read -r name tb srcs <<< "$entry"
    printf "  %-16s %s  (fuentes: %s)\n" "$name" "$tb" "$srcs"
  done
}

# ------------------------------------------------------------------
# Argumentos
# ------------------------------------------------------------------
TARGET="all"
WAVE=0
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    --list)    list_tests; exit 0 ;;
    --wave)    WAVE=1 ;;
    -*)        echo "Opción desconocida: $arg"; usage; exit 1 ;;
    *)         TARGET="$arg" ;;
  esac
done

if [[ $WAVE -eq 1 && "$TARGET" == "all" ]]; then
  echo "${YELLOW}--wave requiere indicar un testbench concreto (ver --list).${RESET}"
  exit 1
fi

# ------------------------------------------------------------------
# Dependencias
# ------------------------------------------------------------------
for tool in iverilog vvp; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "${RED}Falta '$tool'.${RESET} En CachyOS/Arch: sudo pacman -S iverilog gtkwave"
    exit 1
  fi
done
echo "${BOLD}$(iverilog -V 2>/dev/null | head -n 1)${RESET}"
echo "Raíz del proyecto: $ROOT"
echo

PASSED=0; FAILED=0; SKIPPED=0

# ------------------------------------------------------------------
# Ejecuta un testbench: compila, simula y evalúa la salida
# ------------------------------------------------------------------
run_test() {
  local name="$1" tb="$2" srcs="$3"
  local f missing=""

  # Expande comodines (por ejemplo src/*.v) y verifica que existan los archivos
  local files=()
  for f in $srcs; do
    [[ -e "$f" ]] || { missing="$f"; break; }
    files+=("$f")
  done
  [[ -z "$missing" && ! -f "$tb" ]] && missing="$tb"

  if [[ -n "$missing" ]]; then
    echo "${YELLOW}SKIP${RESET}  $name (falta $missing)"
    SKIPPED=$((SKIPPED + 1))
    return
  fi

  local vvp_file="$BUILD/sim_${name}.vvp"
  local log="$BUILD/${name}.log"

  echo "${BOLD}=== $name ===${RESET}"

  if ! iverilog -g2005 -o "$vvp_file" "${files[@]}" "$tb" 2> "$BUILD/${name}.compile.log"; then
    echo "${RED}ERROR DE COMPILACIÓN${RESET}"
    cat "$BUILD/${name}.compile.log"
    FAILED=$((FAILED + 1))
    return
  fi
  # Advertencias de compilación (si las hay)
  [[ -s "$BUILD/${name}.compile.log" ]] && cat "$BUILD/${name}.compile.log"

  vvp "$vvp_file" > "$log" 2>&1
  cat "$log"

  # Los .vcd se generan en la raíz (los testbenches usan rutas relativas): se mueven a build/
  mv -f ./*.vcd "$BUILD"/ 2>/dev/null || true

  if grep -q "TODAS LAS PRUEBAS PASARON" "$log" && ! grep -qE "^FAIL|TIMEOUT" "$log"; then
    echo "${GREEN}>>> $name: OK${RESET}"
    PASSED=$((PASSED + 1))
  else
    echo "${RED}>>> $name: FALLÓ${RESET}"
    FAILED=$((FAILED + 1))
  fi
  echo
}

# ------------------------------------------------------------------
# Selección y ejecución
# ------------------------------------------------------------------
FOUND=0
SELECTED_TB=""
for entry in "${TESTS[@]}"; do
  IFS='|' read -r name tb srcs <<< "$entry"
  if [[ "$TARGET" == "all" || "$TARGET" == "$name" ]]; then
    FOUND=1
    SELECTED_TB="$tb"
    run_test "$name" "$tb" "$srcs"
  fi
done

if [[ $FOUND -eq 0 ]]; then
  echo "${RED}No existe el testbench '$TARGET'.${RESET}"
  list_tests
  exit 1
fi

echo "${BOLD}Resumen:${RESET} ${GREEN}$PASSED OK${RESET}, ${RED}$FAILED con fallos${RESET}, ${YELLOW}$SKIPPED omitidos${RESET}"

# ------------------------------------------------------------------
# GTKWave (opcional)
# ------------------------------------------------------------------
if [[ $WAVE -eq 1 ]]; then
  VCD="$BUILD/$(basename "$SELECTED_TB" .v).vcd"
  if [[ ! -f "$VCD" ]]; then
    echo "${YELLOW}No se encontró $VCD (¿el testbench definió \$dumpfile?).${RESET}"
  elif ! command -v gtkwave >/dev/null 2>&1; then
    echo "${YELLOW}GTKWave no está instalado: sudo pacman -S gtkwave${RESET}"
  else
    echo "Abriendo $VCD en GTKWave..."
    # GTK3 usa Wayland o XWayland automáticamente en Hyprland.
    # Si falla o se ve mal: GDK_BACKEND=x11 ./scripts/run_all.sh <test> --wave
    # Si existe waves/<nombre>.gtkw, se abre con las señales ya acomodadas
    SAVE="waves/$(basename "$SELECTED_TB" .v | sed 's/^tb_//').gtkw"
    if [[ -f "$SAVE" ]]; then
      gtkwave "$VCD" "$SAVE" >/dev/null 2>&1 &
    else
      gtkwave "$VCD" >/dev/null 2>&1 &
    fi
  fi
fi

[[ $FAILED -eq 0 ]] && exit 0 || exit 1

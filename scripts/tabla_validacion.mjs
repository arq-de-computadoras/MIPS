// scripts/tabla_validacion.mjs
// Genera docs/Tabla de validacion.md a partir de web/src/data/pruebas.js (issue #25).
// La página web y el Markdown salen de los mismos datos, así no se desincronizan.
//
// Uso (desde la raíz del repo):   node scripts/tabla_validacion.mjs
//
// Para agregar o corregir una fila se edita web/src/data/pruebas.js y se vuelve
// a correr este script.

import { writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const { validacion } = await import(pathToFileURL(join(root, 'web/src/data/pruebas.js')).href)

const celda = (v) => (v ? String(v).replace(/\|/g, '\\|') : '—')
const codigo = (v) => (v ? '`' + String(v).replace(/\|/g, '\\|') + '`' : '—')
const textoResultado = { pasa: 'PASA', falla: 'FALLA', pendiente: 'Pendiente' }

const obligatorias = ['add', 'sub', 'slt', 'or', 'and', 'addi', 'slti', 'andi', 'ori', 'sw', 'lw', 'beq', 'j']
const cubiertas = obligatorias.filter((i) => validacion.some((v) => v.instr === i && v.resultado === 'pasa'))
const pasan = validacion.filter((v) => v.resultado === 'pasa').length
const fallan = validacion.filter((v) => v.resultado === 'falla').length
const pendientes = validacion.length - pasan - fallan

const lineas = [
  '# Tabla de validación',
  '',
  '<!-- Archivo generado por scripts/tabla_validacion.mjs a partir de web/src/data/pruebas.js. No editar a mano. -->',
  '',
  'Una fila por caso de prueba, ejecutado en el procesador completo (`mips_top`) con el testbench base (`tb/tb_base.v`).',
  'Los controles van en el orden RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp; `x` = no importa (en la simulación vale 0).',
  '',
  `**Resumen:** ${pasan} casos pasan, ${fallan} fallan, ${pendientes} pendientes. ` +
    `Instrucciones obligatorias con al menos un caso que pasa: ${cubiertas.length} de 13` +
    (cubiertas.length < 13 ? ` (faltan: ${obligatorias.filter((i) => !cubiertas.includes(i)).join(', ')}).` : '.'),
  '',
  '| # | Instr. | Caso | Ensamblador | Código máquina | PC y estado inicial | Controles esperados | Esperado | Observado | Resultado |',
  '|---|---|---|---|---|---|---|---|---|---|',
  ...validacion.map((v, k) =>
    `| ${k + 1} | \`${v.instr}\` | ${celda(v.caso)} | ${codigo(v.ensamblador)} | ${codigo(v.codigo)} | ${celda(v.estadoInicial)} | ` +
    `${codigo(v.controles)} | ${celda(v.esperado)} | ${celda(v.observado)} | ${textoResultado[v.resultado] ?? v.resultado} |`
  ),
  '',
]

const destino = join(root, 'docs', 'Tabla de validacion.md')
writeFileSync(destino, lineas.join('\n'))
console.log(`Escrito ${destino} (${validacion.length} filas: ${pasan} pasan, ${pendientes} pendientes)`)

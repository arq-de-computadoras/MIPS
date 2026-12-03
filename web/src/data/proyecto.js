// Datos generales del proyecto. Editar aquí nombres, roles y enlaces.

export const repo = {
  url: 'https://github.com/arq-de-computadoras/MIPS',
  nombre: 'arq-de-computadoras/MIPS',
  contrato: 'https://github.com/arq-de-computadoras/MIPS/blob/main/docs/Interfaces.md',
}

export const curso = {
  materia: 'Arquitectura de Computadoras',
  escuela: 'CUCEI, Universidad de Guadalajara',
  ciclo: '2026B',
}

// Roles según el backlog del proyecto (GitHub Projects). Ajustarlos si cambian.
export const integrantes = [
  {
    nombre: 'Daniel Atilano Romero',
    usuario: 'danilemon',
    modulos: 'ALU, control de la ALU, banco de registros, extensor de inmediato, multiplexores, integración del top y sitio web',
    pruebas: 'add, sub, and, or, slt, escritura en $zero y j',
    conclusion: 'Este proyecto me pareció muy difícil porque fueron pocas horas de clase y, a mi parecer, en cada clase tenía que avanzar en ese momento. Al salir de clase y trabajar en casa, las cosas se complicaban mucho, sobre todo porque es un proyecto largo y complejo que requiere entender todos los módulos. Por otra parte, el programa de la materia, que fue la base del proyecto, me hizo entender cómo funcionan los procesadores al más bajo nivel. Antes no sabía que existía Verilog y pensaba que la única opción para hacer estos proyectos era con lenguaje ensamblador en programadores de circuitos. Además, definitivamente aprendí a usar GitHub, ya que no había usado issues ni colaborado de esa forma.',
  },
  {
    nombre: 'Adriel Bigvai Andrade Borrayo',
    usuario: 'Cubos27',
    modulos: 'PC, memoria de instrucciones, memoria de datos, unidad de control, lógica de siguiente PC, testbench base y diagrama',
    pruebas: 'addi, slti, andi, ori, lw, sw y beq',
    conclusion: 'Esta práctica, aunque me resultó extremadamente difícil por la organización del tiempo de desarrollo, me ayudó a entender mejor como funcionan algunos procesadores al mandar una instrucción en un lenguaje de programación de alto nivel, cosas que daba por hecho o que no me había preguntado, fueron respondidas tanto en clase como al momento de realizar el proyecto final.',
  },
]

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
  },
  {
    nombre: null, // TODO: nombre completo de Cubos27
    usuario: 'Cubos27',
    modulos: 'PC, memoria de instrucciones, memoria de datos, unidad de control, lógica de siguiente PC, testbench base y diagrama',
    pruebas: 'addi, slti, andi, ori, lw, sw y beq',
  },
]

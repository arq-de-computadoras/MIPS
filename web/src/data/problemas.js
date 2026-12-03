// Problemas encontrados y cómo se resolvieron. Agregar los nuevos al final.

export const problemas = [
  {
    titulo: 'ALUOp de 2 bits no alcanza para andi, ori y slti',
    detalle: 'La tabla de control de clase solo distingue tipo R, lw/sw y beq. Las tres instrucciones inmediatas necesitan su propia operación de ALU.',
    solucion: 'ALUOp pasó a 3 bits con una codificación nueva (sección 6.1 del contrato).',
  },
  {
    titulo: 'andi y ori necesitan extensión con ceros',
    detalle: 'El diagrama de referencia solo tiene extensión con signo; con un inmediato cuyo bit 15 vale 1, andi y ori darían un resultado incorrecto.',
    solucion: 'Se agregó la señal ExtOp: 0 extiende con signo y 1 con ceros.',
  },
  {
    titulo: 'El manual MIPS32 del curso marca addi como eliminada',
    detalle: 'El manual MD00086 corresponde a la Release 6, donde el opcode 001000 se reutiliza.',
    solucion: 'Se usa la codificación clásica de Patterson y Hennessy (addi = 001000).',
  },
  {
    titulo: 'La instrucción 0 se ejecutaba durante el reset',
    detalle: 'En un monociclo, mientras el reset está activo la primera instrucción ya escribe registros y memoria. Una prueba con addi $t0, $t0, 1 terminaba con un valor de más.',
    solucion: 'El testbench base vuelve a cargar registros y memorias desde los archivos después del reset.',
  },
  {
    titulo: 'Archivo de precarga en la carpeta equivocada',
    detalle: 'dmem_tb.hex quedó en mem/ en lugar de mem/tests/; la memoria no encontraba su estado inicial y 7 de 15 pruebas fallaban.',
    solucion: 'Se movió el archivo a mem/tests/, que es la ruta que usa el testbench.',
  },  {
    titulo: 'Los finales de línea de Windows rompieron run_all.sh',
    detalle: 'Un commit hecho desde Windows guardó los scripts con CRLF. Bash leía el retorno de carro como parte de cada línea y run_all.sh dejó de correr en Linux y macOS.',
    solucion: 'Se agregó .gitattributes: Git guarda todo con LF y los .sh siempre se escriben con LF, también en Windows.',
  },
  {
    titulo: 'Icarus no guarda los registros ni la memoria en el .vcd',
    detalle: 'El banco de registros y las memorias son arreglos, e Icarus no los incluye en el archivo de formas de onda, así que no aparecían en GTKWave.',
    solucion: 'Cada testbench declara copias de los registros y palabras de memoria que revisa (reg_t0, mem_020…), que sí se guardan y se pueden graficar.',
  },
  {
    titulo: 'No todo el equipo puede usar ModelSim',
    detalle: 'Las capturas de unas pruebas se hicieron en ModelSim, pero un integrante no puede instalarlo.',
    solucion: 'Se usan dos simuladores sobre los mismos archivos: ModelSim con sim/<prueba>.do, e Icarus con GTKWave mediante run_all. run_all decide si todas las pruebas pasan.',
  },
  {
    titulo: 'Un merge se subió con conflictos sin resolver',
    detalle: 'Al unir las dos ramas de pruebas quedaron marcas de conflicto en run_all.sh, run_all.ps1 y pruebas.js. La página dejó de compilar y run_all.sh perdió su permiso de ejecución.',
    solucion: 'Se resolvió el merge conservando las pruebas de las dos ramas. Antes de hacer commit de un merge se revisa con git diff --cached --check.',
  },
]

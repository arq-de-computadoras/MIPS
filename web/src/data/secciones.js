// Secciones del reporte (las pide el documento del proyecto).
// estado: 'listo' | 'borrador' | 'pendiente'. Actualizarlo conforme avance cada sección.

export const grupos = [
  {
    titulo: 'Proyecto',
    secciones: [
      { id: 'integrantes',   titulo: 'Integrantes',                 estado: 'borrador' },
      { id: 'objetivo',      titulo: 'Objetivo',                    estado: 'listo' },
      { id: 'diagrama',      titulo: 'Diagrama',                    estado: 'pendiente' },
      { id: 'modulos',       titulo: 'Módulos y controles',         estado: 'borrador' },
      { id: 'instrucciones', titulo: 'Instrucciones implementadas', estado: 'listo' },
      { id: 'memorias',      titulo: 'Organización de memorias',    estado: 'listo' },
    ],
  },
  {
    titulo: 'Evidencias',
    secciones: [
      { id: 'pruebas',   titulo: 'Pruebas y evidencias',  estado: 'borrador' },
      { id: 'problemas', titulo: 'Problemas y soluciones', estado: 'borrador' },
    ],
  },
  {
    titulo: 'Cierre',
    secciones: [
      { id: 'conclusiones', titulo: 'Conclusiones individuales', estado: 'pendiente' },
      { id: 'ia',           titulo: 'Declaración de uso de IA',  estado: 'borrador' },
      { id: 'referencias',  titulo: 'Referencias',               estado: 'listo' },
      { id: 'repositorio',  titulo: 'Repositorio',               estado: 'listo' },
    ],
  },
]

export const secciones = grupos.flatMap((g) => g.secciones)

export const etiquetaEstado = { listo: 'Listo', borrador: 'Borrador', pendiente: 'Pendiente' }

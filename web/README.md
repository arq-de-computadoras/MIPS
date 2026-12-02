# Reporte web del datapath MIPS

Sitio del reporte técnico, hecho con React y Vite, con estilo de escritorio retro.
Se publica en GitHub Pages: https://arq-de-computadoras.github.io/MIPS/

## Correrlo en tu computadora

Requiere Node.js 20.19 o superior.

```
cd web
npm install
npm run dev
```

Abre http://localhost:5173. Los cambios se ven al guardar.

Para generar la versión final: `npm run build` (queda en `web/dist/`, que no se sube al repo).

## Dónde se edita cada cosa

| Qué | Dónde |
|---|---|
| Integrantes, roles y enlaces | `src/data/proyecto.js` |
| Estado de cada sección (listo, borrador, pendiente) | `src/data/secciones.js` |
| Resultados de los testbenches y tabla de validación | `src/data/pruebas.js` |
| Problemas y soluciones | `src/data/problemas.js` |
| Las 13 instrucciones | `src/data/instrucciones.js` |
| Textos de cada sección | `src/report/ReportContent.jsx` |
| Contrato de interfaces | `docs/Interfaces.md` (el sitio lo lee directo; las secciones de módulos, controles y memorias salen de ahí) |
| Diagrama de la implementación | Guardarlo como `docs/assets/diagrama.png` o `.svg`: aparece solo en la sección Diagrama |
| Capturas de formas de onda | `docs/assets/waveforms/*.png`: aparecen solas en Pruebas y evidencias; el nombre del archivo es el pie de foto (por ejemplo `tipo_R_add.png`) |

## Publicación

El workflow `.github/workflows/web.yml` compila y publica el sitio cada vez que se hace
push a `main` con cambios en `web/` o `docs/`. También se puede correr a mano desde la
pestaña Actions.

Hay que activarlo una sola vez: **Settings > Pages > Build and deployment > Source: GitHub Actions**.

## Créditos

- [XP.css](https://github.com/botoxparty/XP.css) (Adam Hammad y Jordan Scales, licencia MIT): estilos de ventanas y controles.
- React, Vite, react-markdown y remark-gfm.
- Iconos y dibujo del escritorio: originales de este proyecto.

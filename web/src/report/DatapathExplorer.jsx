import { useEffect, useRef, useState } from 'react'
import svgRaw from '../../../docs/assets/diagrama.svg?raw'
import { instrucciones } from '../data/instrucciones.js'
import { caminos, resaltado } from '../data/caminos.js'
import { decodPorMnem, senales, operacionAlu } from '../data/control.js'

// El diagrama se inserta en línea (no como <img>) para poder resaltar sus cables
// (data-net) y bloques (data-blk). Se quitan width/height para que escale con el ancho.
const svgEnLinea = svgRaw.replace(/<svg([^>]*?)\swidth="\d+"\sheight="\d+"/, '<svg$1')

const grupos = ['R', 'I', 'J'].map((f) => ({ formato: f, items: instrucciones.filter((i) => i.formato === f) }))

function Valor({ v }) {
  if (v === 'x' || v === 'xxx') return <span className="dc" title="No importa; en el RTL vale 0">x</span>
  return <span className={v === 1 ? 'v1' : undefined}>{v}</span>
}

export default function DatapathExplorer() {
  const [sel, setSel] = useState('add')
  const ref = useRef(null)
  const camino = caminos[sel]
  const d = decodPorMnem[sel]
  const instr = instrucciones.find((i) => i.mnem === sel)

  useEffect(() => {
    const root = ref.current
    if (!root) return
    const { nets, blks } = resaltado(sel)
    root.querySelectorAll('[data-net]').forEach((el) => el.classList.toggle('on', nets.has(el.getAttribute('data-net'))))
    root.querySelectorAll('[data-blk]').forEach((el) => el.classList.toggle('on', blks.has(el.getAttribute('data-blk'))))
  }, [sel])

  return (
    <div className="explorer">
      <div className="instr-picker" role="group" aria-label="Instrucción a recorrer">
        {grupos.map((g) => (
          <div key={g.formato} className="picker-group">
            <span className={`fmt fmt-${g.formato}`} title={`Tipo ${g.formato}`}>{g.formato}</span>
            {g.items.map((i) => (
              <button key={i.mnem} type="button" aria-pressed={sel === i.mnem} onClick={() => setSel(i.mnem)}>
                {i.mnem}
              </button>
            ))}
          </div>
        ))}
      </div>

      <div
        ref={ref}
        className="dp-live"
        role="img"
        aria-label={`Datapath con el camino de ${sel} resaltado`}
        dangerouslySetInnerHTML={{ __html: svgEnLinea }}
      />
      <p className="dp-key">
        <span className="key key-data" /> datos que usa <code>{sel}</code>
        <span className="key key-ctrl" /> controles en 1 y ALUOp
        <span className="key key-off" /> lo que no interviene
      </p>

      <div className="explorer-detail">
        <div>
          <p className="explorer-title">
            <code>{instr.sintaxis}</code> <span className="muted">→ {camino.resultado}</span>
          </p>
          <ol className="stages">
            {camino.pasos.map((p) => (
              <li key={p.etapa}><strong>{p.etapa}.</strong> {p.texto}</li>
            ))}
          </ol>
        </div>
        <div className="table-wrap ctrl-values">
          <table>
            <thead><tr><th>Señal</th><th>Valor</th></tr></thead>
            <tbody>
              {senales.map((s) => (
                <tr key={s}><td>{s}</td><td><Valor v={d.c[s]} /></td></tr>
              ))}
              <tr><td>ALUOp</td><td><Valor v={d.ALUOp} /></td></tr>
              <tr>
                <td>ALUCtrl</td>
                <td>
                  <Valor v={d.ALUCtrl} />
                  {operacionAlu[d.ALUCtrl] && d.ALUOp !== 'xxx' && <span className="muted"> {operacionAlu[d.ALUCtrl]}</span>}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  )
}

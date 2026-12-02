import { useEffect, useRef, useState } from 'react'
import ReportContent, { Badge } from './ReportContent.jsx'
import { grupos, secciones } from '../data/secciones.js'
import { repo } from '../data/proyecto.js'

const reduceMotion = () => {
  try { return window.matchMedia('(prefers-reduced-motion: reduce)').matches } catch { return true }
}

// Cuerpo de la ventana del reporte: barra de herramientas, panel de secciones,
// contenido con desplazamiento y barra de estado.
export default function ReportWindow({ target, onOpenInterfaces }) {
  const contentRef = useRef(null)
  const [current, setCurrent] = useState(secciones[0].id)

  function goTo(id) {
    const root = contentRef.current
    const el = root?.querySelector(`#${id}`)
    if (!el) return
    root.scrollTo({ top: el.offsetTop - 12, behavior: reduceMotion() ? 'auto' : 'smooth' })
    setCurrent(id)
  }

  useEffect(() => {
    if (target) goTo(target.id)
  }, [target])

  // Marca en el panel la sección que se está leyendo
  useEffect(() => {
    const root = contentRef.current
    if (!root) return
    const obs = new IntersectionObserver(
      (entries) => {
        const visible = entries.filter((e) => e.isIntersecting).sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top)
        if (visible[0]) setCurrent(visible[0].target.id)
      },
      { root, rootMargin: '0px 0px -65% 0px' },
    )
    root.querySelectorAll('.report-section').forEach((s) => obs.observe(s))
    return () => obs.disconnect()
  }, [])

  const actual = secciones.find((s) => s.id === current)
  const cuenta = (e) => secciones.filter((s) => s.estado === e).length

  return (
    <div className="report">
      <div className="report-toolbar">
        <button type="button" onClick={() => window.print()}>Imprimir</button>
        <button type="button" onClick={onOpenInterfaces}>Interfaces.md</button>
        <button type="button" onClick={() => window.open(repo.url, '_blank', 'noreferrer')}>Repositorio</button>
        <label className="address">
          <span>Dirección</span>
          <span className="address-field">MIPS-32 \ Reporte \ {actual?.titulo}</span>
        </label>
        <select className="section-select" aria-label="Ir a la sección" value={current} onChange={(e) => goTo(e.target.value)}>
          {secciones.map((s) => <option key={s.id} value={s.id}>{s.titulo}</option>)}
        </select>
      </div>

      <div className="report-main">
        <nav className="taskpane" aria-label="Secciones del reporte">
          {grupos.map((g) => (
            <div key={g.titulo} className="taskpane-group">
              <h2 className="taskpane-title">{g.titulo}</h2>
              <ul>
                {g.secciones.map((s) => (
                  <li key={s.id}>
                    <a
                      href={`#${s.id}`}
                      className={s.id === current ? 'is-current' : undefined}
                      aria-current={s.id === current ? 'location' : undefined}
                      onClick={(e) => { e.preventDefault(); goTo(s.id) }}
                    >
                      <span>{s.titulo}</span>
                      <Badge estado={s.estado} />
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </nav>

        <article className="report-content" ref={contentRef} tabIndex={-1}>
          <ReportContent onOpenInterfaces={onOpenInterfaces} />
        </article>
      </div>

      <div className="status-bar">
        <p className="status-bar-field">{actual?.titulo}</p>
        <p className="status-bar-field">
          {secciones.length} secciones: {cuenta('listo')} listas, {cuenta('borrador')} en borrador, {cuenta('pendiente')} pendientes
        </p>
      </div>
    </div>
  )
}

import interfacesMd from '../../../docs/Interfaces.md?raw'
import Markdown from '../components/Markdown.jsx'
import { repo } from '../data/proyecto.js'

// Visor del contrato completo (docs/Interfaces.md), leído al compilar el sitio.
export default function InterfacesWindow() {
  const lineas = interfacesMd.split('\n').length
  return (
    <div className="viewer">
      <div className="report-toolbar">
        <button type="button" onClick={() => window.open(repo.contrato, '_blank', 'noreferrer')}>Abrir en GitHub</button>
        <label className="address">
          <span>Dirección</span>
          <span className="address-field">MIPS-32 \ docs \ Interfaces.md</span>
        </label>
      </div>
      <article className="viewer-content report-content" tabIndex={-1}>
        <Markdown>{interfacesMd}</Markdown>
      </article>
      <div className="status-bar">
        <p className="status-bar-field">docs/Interfaces.md</p>
        <p className="status-bar-field">{lineas} líneas</p>
      </div>
    </div>
  )
}

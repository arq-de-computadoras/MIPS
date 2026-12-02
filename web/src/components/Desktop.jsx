import { useEffect, useRef, useState } from 'react'
import { ChipIcon } from './Icons.jsx'
import { grupos } from '../data/secciones.js'
import { repo, integrantes } from '../data/proyecto.js'

// Icono del escritorio: clic para seleccionar, doble clic o Enter para abrir.
// En pantallas táctiles se abre con un toque.
export function DesktopIcon({ icon, label, selected, onSelect, onOpen, href }) {
  const props = {
    className: `desktop-icon${selected ? ' is-selected' : ''}`,
    onClick: (e) => {
      onSelect()
      if (e.nativeEvent.pointerType === 'touch' && !href) onOpen()
    },
    onDoubleClick: href ? undefined : onOpen,
    onKeyDown: (e) => { if (e.key === 'Enter' && !href) onOpen() },
  }
  const content = (
    <>
      <span className="desktop-icon-img">{icon}</span>
      <span className="desktop-icon-label">{label}</span>
    </>
  )
  return href ? (
    <a {...props} href={href} target="_blank" rel="noreferrer">{content}</a>
  ) : (
    <button type="button" {...props}>{content}</button>
  )
}

function Clock() {
  const fmt = () => new Date().toLocaleTimeString('es-MX', { hour: '2-digit', minute: '2-digit' })
  const [time, setTime] = useState(fmt)
  useEffect(() => {
    const t = setInterval(() => setTime(fmt()), 15000)
    return () => clearInterval(t)
  }, [])
  return <span className="tray-clock">{time}</span>
}

export function Taskbar({ windows, activeId, icons, startOpen, onToggleStart, onTaskClick }) {
  const open = windows.filter((w) => w.open)
  return (
    <footer className="taskbar">
      <button
        type="button"
        className={`start-button${startOpen ? ' is-pressed' : ''}`}
        aria-expanded={startOpen}
        aria-haspopup="menu"
        onClick={onToggleStart}
      >
        <ChipIcon size={18} />
        <span>MIPS</span>
      </button>
      <nav className="task-list" aria-label="Ventanas abiertas">
        {open.map((w) => (
          <button
            type="button"
            key={w.id}
            className={`task-button${w.id === activeId && !w.minimized ? ' is-active' : ''}`}
            onClick={() => onTaskClick(w.id)}
          >
            <span className="task-icon">{icons[w.id]}</span>
            <span className="task-title">{w.short}</span>
          </button>
        ))}
      </nav>
      <div className="tray">
        <Clock />
      </div>
    </footer>
  )
}

export function StartMenu({ onClose, onSection, onOpen }) {
  const ref = useRef(null)

  useEffect(() => {
    const first = ref.current?.querySelector('button, a')
    first?.focus()
    function onKey(e) { if (e.key === 'Escape') onClose() }
    function onDown(e) {
      if (!ref.current?.contains(e.target) && !e.target.closest('.start-button')) onClose()
    }
    document.addEventListener('keydown', onKey)
    document.addEventListener('pointerdown', onDown)
    return () => {
      document.removeEventListener('keydown', onKey)
      document.removeEventListener('pointerdown', onDown)
    }
  }, [onClose])

  return (
    <div className="start-menu" ref={ref} role="menu" aria-label="Menú MIPS">
      <div className="start-menu-header">
        <ChipIcon size={40} />
        <div>
          <strong>Datapath MIPS-32</strong>
          <span>{integrantes.map((i) => i.nombre ?? i.usuario).join(' y ')}</span>
        </div>
      </div>
      <div className="start-menu-body">
        <div className="start-menu-col">
          {grupos.map((g) => (
            <div key={g.titulo} className="start-menu-group">
              <span className="start-menu-group-title">{g.titulo}</span>
              {g.secciones.map((s) => (
                <button type="button" role="menuitem" key={s.id} onClick={() => onSection(s.id)}>
                  {s.titulo}
                </button>
              ))}
            </div>
          ))}
        </div>
        <div className="start-menu-col start-menu-side">
          <button type="button" role="menuitem" onClick={() => onOpen('reporte')}>Reporte técnico</button>
          <button type="button" role="menuitem" onClick={() => onOpen('interfaces')}>Interfaces.md</button>
          <a role="menuitem" href={repo.url} target="_blank" rel="noreferrer">Repositorio en GitHub</a>
        </div>
      </div>
    </div>
  )
}

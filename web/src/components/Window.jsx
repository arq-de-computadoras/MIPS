import { useRef } from 'react'

// Ventana movible con barra de título, minimizar, maximizar y cerrar.
export default function Window({ win, active, icon, onFocus, onClose, onMinimize, onToggleMax, onMove, children }) {
  const drag = useRef(null)

  function startDrag(e) {
    if (e.button !== 0 || win.maximized || e.target.closest('button')) return
    drag.current = { px: e.clientX, py: e.clientY, x: win.x, y: win.y }
    e.currentTarget.setPointerCapture(e.pointerId)
  }

  function moveDrag(e) {
    const d = drag.current
    if (d) onMove(d.x + e.clientX - d.px, d.y + e.clientY - d.py)
  }

  function endDrag() {
    drag.current = null
  }

  const box = win.maximized ? {} : { left: win.x, top: win.y, width: win.w, height: win.h }

  return (
    <section
      className={`window app-window${win.maximized ? ' is-max' : ''}${active ? ' is-active' : ' is-inactive'}`}
      style={{ ...box, zIndex: win.z }}
      aria-label={win.title}
      hidden={win.minimized}
      onPointerDown={onFocus}
    >
      <div
        className="title-bar"
        onPointerDown={startDrag}
        onPointerMove={moveDrag}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        onDoubleClick={(e) => { if (!e.target.closest('button')) onToggleMax() }}
      >
        <div className="title-bar-text">
          <span className="title-icon">{icon}</span>
          <span className="title-text">{win.title}</span>
        </div>
        <div className="title-bar-controls">
          <button aria-label="Minimize" title="Minimizar" onClick={onMinimize} />
          <button aria-label={win.maximized ? 'Restore' : 'Maximize'} title={win.maximized ? 'Restaurar' : 'Maximizar'} onClick={onToggleMax} />
          <button aria-label="Close" title="Cerrar" onClick={onClose} />
        </div>
      </div>
      <div className="window-body app-window-body">{children}</div>
    </section>
  )
}

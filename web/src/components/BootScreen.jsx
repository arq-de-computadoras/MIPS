import { useEffect } from 'react'
import { ChipIcon } from './Icons.jsx'

const KEY = 'mips-boot-visto'

// Pantalla de arranque: una vez por sesión, se salta con clic o tecla,
// y no aparece si el sistema pide reducir el movimiento.
export function shouldBoot() {
  try {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return false
    return sessionStorage.getItem(KEY) !== '1'
  } catch {
    return false
  }
}

export default function BootScreen({ onDone }) {
  useEffect(() => {
    try { sessionStorage.setItem(KEY, '1') } catch { /* sin almacenamiento: no pasa nada */ }
    const t = setTimeout(onDone, 1600)
    const skip = () => onDone()
    window.addEventListener('keydown', skip)
    return () => {
      clearTimeout(t)
      window.removeEventListener('keydown', skip)
    }
  }, [onDone])

  return (
    <div className="boot" onClick={onDone} role="status" aria-live="polite">
      <div className="boot-logo">
        <ChipIcon size={72} />
        <div>
          <div className="boot-name">MIPS-32</div>
          <div className="boot-sub">Datapath monociclo</div>
        </div>
      </div>
      <div className="boot-bar" aria-hidden="true">
        <span /><span /><span />
      </div>
      <p className="boot-msg">Cargando datapath…</p>
      <p className="boot-skip">Haz clic para continuar</p>
    </div>
  )
}

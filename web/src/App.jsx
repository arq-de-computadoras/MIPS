import { useCallback, useRef, useState } from 'react'
import Window from './components/Window.jsx'
import BootScreen, { shouldBoot } from './components/BootScreen.jsx'
import { DesktopIcon, Taskbar, StartMenu } from './components/Desktop.jsx'
import { ReportIcon, DocIcon, TestIcon, GlobeIcon } from './components/Icons.jsx'
import ReportWindow from './report/ReportWindow.jsx'
import InterfacesWindow from './report/InterfacesWindow.jsx'
import { repo } from './data/proyecto.js'

const TASKBAR = 30
const ICONS = { reporte: <ReportIcon />, interfaces: <DocIcon /> }

function initialWindows() {
  const vw = window.innerWidth
  const vh = window.innerHeight - TASKBAR
  const w = Math.min(1120, vw - 136)
  const h = Math.max(420, vh - 40)
  return [
    {
      id: 'reporte', title: 'Reporte técnico: datapath monociclo MIPS', short: 'Reporte técnico',
      open: true, minimized: false, maximized: false,
      x: Math.max(116, Math.round((vw - w) / 2) + 40), y: 16, w, h, z: 2,
    },
    {
      id: 'interfaces', title: 'Interfaces.md: contrato de interfaces', short: 'Interfaces.md',
      open: false, minimized: false, maximized: false,
      x: Math.max(150, Math.round(vw * 0.22)), y: 44,
      w: Math.min(920, vw - 190), h: Math.max(400, vh - 100), z: 1,
    },
  ]
}

export default function App() {
  const [booting, setBooting] = useState(shouldBoot)
  const [windows, setWindows] = useState(initialWindows)
  const [activeId, setActiveId] = useState('reporte')
  const [startOpen, setStartOpen] = useState(false)
  const [selected, setSelected] = useState(null)
  const [reportTarget, setReportTarget] = useState(null)
  const zTop = useRef(2)

  const update = (id, change) =>
    setWindows((ws) => ws.map((w) => (w.id === id ? { ...w, ...(typeof change === 'function' ? change(w) : change) } : w)))

  const focus = (id) => {
    zTop.current += 1
    update(id, { z: zTop.current, minimized: false })
    setActiveId(id)
  }

  const openWindow = (id) => {
    update(id, { open: true })
    focus(id)
    setStartOpen(false)
  }

  const goSection = (id) => {
    openWindow('reporte')
    setReportTarget({ id, n: Date.now() })
  }

  const onTaskClick = (id) => {
    const w = windows.find((x) => x.id === id)
    if (w.id === activeId && !w.minimized) update(id, { minimized: true })
    else focus(id)
  }

  const move = (id, x, y) => {
    const vw = window.innerWidth
    const vh = window.innerHeight - TASKBAR
    update(id, (w) => ({
      x: Math.min(Math.max(x, 80 - w.w), vw - 80),
      y: Math.min(Math.max(y, 0), vh - 28),
    }))
  }

  const endBoot = useCallback(() => setBooting(false), [])

  return (
    <div className="desktop">
      <div
        className="desktop-surface"
        onPointerDown={(e) => { if (e.target === e.currentTarget) setSelected(null) }}
      >
        <div className="desktop-icons">
          <DesktopIcon icon={<ReportIcon />} label="Reporte técnico" selected={selected === 'reporte'}
            onSelect={() => setSelected('reporte')} onOpen={() => openWindow('reporte')} />
          <DesktopIcon icon={<DocIcon />} label="Interfaces.md" selected={selected === 'interfaces'}
            onSelect={() => setSelected('interfaces')} onOpen={() => openWindow('interfaces')} />
          <DesktopIcon icon={<TestIcon />} label="Pruebas" selected={selected === 'pruebas'}
            onSelect={() => setSelected('pruebas')} onOpen={() => goSection('pruebas')} />
          <DesktopIcon icon={<GlobeIcon />} label="Repositorio" selected={selected === 'repo'}
            onSelect={() => setSelected('repo')} href={repo.url} />
        </div>

        {windows.filter((w) => w.open).map((w) => (
          <Window
            key={w.id}
            win={w}
            icon={ICONS[w.id]}
            active={w.id === activeId}
            onFocus={() => { if (w.id !== activeId || w.z !== zTop.current) focus(w.id) }}
            onClose={() => update(w.id, { open: false })}
            onMinimize={() => update(w.id, { minimized: true })}
            onToggleMax={() => update(w.id, (x) => ({ maximized: !x.maximized }))}
            onMove={(x, y) => move(w.id, x, y)}
          >
            {w.id === 'reporte'
              ? <ReportWindow target={reportTarget} onOpenInterfaces={() => openWindow('interfaces')} />
              : <InterfacesWindow />}
          </Window>
        ))}
      </div>

      {startOpen && (
        <StartMenu onClose={() => setStartOpen(false)} onSection={goSection} onOpen={openWindow} />
      )}

      <Taskbar
        windows={windows}
        activeId={activeId}
        icons={ICONS}
        startOpen={startOpen}
        onToggleStart={() => setStartOpen((o) => !o)}
        onTaskClick={onTaskClick}
      />

      {booting && <BootScreen onDone={endBoot} />}
    </div>
  )
}

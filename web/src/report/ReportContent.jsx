import { lazy, Suspense } from 'react'
import interfacesMd from '../../../docs/Interfaces.md?raw'
import Markdown from '../components/Markdown.jsx'
import { mdSection } from '../lib/markdown.js'
import { secciones, etiquetaEstado } from '../data/secciones.js'
import { repo, curso, integrantes } from '../data/proyecto.js'
import { instrucciones, formatos } from '../data/instrucciones.js'
import { testbenches, validacion } from '../data/pruebas.js'
import { problemas } from '../data/problemas.js'
import { modulos } from '../data/modulos.js'
import { decodificacion, senales, operacionAlu } from '../data/control.js'
import { usos } from '../data/caminos.js'
import { explicacionOndas } from '../data/ondas.js'
import { recorridos } from '../data/recorridos.js'

// Imágenes que el equipo deja en docs/assets/ aparecen solas en el reporte.
const diagramas = Object.values(import.meta.glob('../../../docs/assets/diagrama.{png,svg,jpg,jpeg}', { eager: true, query: '?url', import: 'default' }))
const ordenOndas = Object.keys(explicacionOndas)
const posicionOnda = (base) => (ordenOndas.includes(base) ? ordenOndas.indexOf(base) : ordenOndas.length)
const ondas = Object.entries(import.meta.glob('../../../docs/assets/waveforms/*.{png,jpg,jpeg,gif,svg}', { eager: true, query: '?url', import: 'default' }))
  .map(([path, url]) => {
    const base = path.split('/').pop().replace(/\.[^.]+$/, '')
    return { url, base, nombre: base.replace(/[_-]+/g, ' '), explicacion: explicacionOndas[base] }
  })
  .sort((a, b) => posicionOnda(a.base) - posicionOnda(b.base) || a.base.localeCompare(b.base))

const contrato = (prefijo) => mdSection(interfacesMd, prefijo)

// Trae el diagrama en línea (unos 40 KB) en un archivo aparte
const DatapathExplorer = lazy(() => import('./DatapathExplorer.jsx'))

export function Badge({ estado }) {
  return <span className={`badge badge-${estado}`}>{etiquetaEstado[estado] ?? estado}</span>
}

function Section({ id, children }) {
  const s = secciones.find((x) => x.id === id)
  return (
    <section id={id} className="report-section" aria-labelledby={`${id}-titulo`}>
      <header className="section-head">
        <h2 id={`${id}-titulo`}>{s.titulo}</h2>
        <Badge estado={s.estado} />
      </header>
      {children}
    </section>
  )
}

function Pending({ children }) {
  return (
    <div className="pending-box">
      <strong>Pendiente</strong>
      <p>{children}</p>
    </div>
  )
}

function FormatStrip({ tipo }) {
  let bit = 32
  return (
    <div className="format-row">
      <span className="format-name">Tipo {tipo}</span>
      <div className="format-fields">
        {formatos[tipo].map(([campo, ancho]) => {
          const hi = bit - 1
          bit -= ancho
          return (
            <div key={campo} className={`field field-${campo}`} style={{ flexGrow: ancho }}>
              <span className="field-bits">[{hi}:{bit}]</span>
              <span className="field-name">{campo}</span>
              <span className="field-width">{ancho}</span>
            </div>
          )
        })}
      </div>
    </div>
  )
}

function Bit({ v }) {
  if (v === 'x' || v === 'xxx') return <span className="dc" title="No importa; en el RTL vale 0">x</span>
  return <span className={v === 1 ? 'v1' : undefined}>{v}</span>
}

const estadoPrueba = { pasa: 'listo', falla: 'falla', omitida: 'borrador', pendiente: 'pendiente' }
const textoPrueba = { pasa: 'Pasa', falla: 'Falla', omitida: 'Omitida', pendiente: 'Pendiente' }

export default function ReportContent({ onOpenInterfaces }) {
  const listas = secciones.filter((s) => s.estado === 'listo').length

  return (
    <>
      <header className="report-hero">
        <h1>Datapath monociclo MIPS de 32 bits</h1>
        <p className="lead">
          Reporte técnico del proyecto final de {curso.materia}. {curso.escuela}, ciclo {curso.ciclo}.
        </p>
        <div className="report-progress">
          <span>Avance del reporte</span>
          <div className="xp-progress" role="progressbar" aria-valuemin={0} aria-valuemax={secciones.length} aria-valuenow={listas}>
            <div style={{ width: `${(listas / secciones.length) * 100}%` }} />
          </div>
          <span>{listas} de {secciones.length} secciones listas</span>
        </div>
      </header>

      <Section id="integrantes">
        <div className="table-wrap">
          <table>
            <thead>
              <tr><th>Integrante</th><th>GitHub</th><th>Módulos</th><th>Pruebas</th></tr>
            </thead>
            <tbody>
              {integrantes.map((i) => (
                <tr key={i.usuario}>
                  <td>{i.nombre ?? <em className="muted">Por confirmar</em>}</td>
                  <td><a href={`https://github.com/${i.usuario}`} target="_blank" rel="noreferrer">@{i.usuario}</a></td>
                  <td>{i.modulos}</td>
                  <td>{i.pruebas}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Section>

      <Section id="objetivo">
        <p>
          Implementar en Verilog el datapath monociclo MIPS de 32 bits trabajado en clase y demostrar, mediante
          simulación, la ejecución de las 13 instrucciones obligatorias, el recorrido de los datos y las señales de control.
        </p>
        <p>
          Cada instrucción se valida por separado: se prepara un estado inicial, se ejecuta la instrucción codificada
          y se comprueba el estado resultante.
        </p>
        <dl className="facts">
          <dt>Componentes</dt>
          <dd>PC, memoria de instrucciones, banco de 32 registros de 32 bits, ALU, unidad de control, control de la ALU, memoria de datos, multiplexores, extensor de inmediato y lógica de siguiente PC.</dd>
          <dt>Modelo</dt>
          <dd>Monociclo: cada instrucción se completa en un ciclo de reloj. Los saltos son inmediatos, sin ranura de retardo.</dd>
          <dt>Simulación</dt>
          <dd>Icarus Verilog. Los scripts del repositorio compilan y ejecutan todos los testbenches con un solo comando.</dd>
        </dl>
      </Section>

      <Section id="diagrama">
        {diagramas.length > 0 ? (
          <figure className="figure">
            <a href={diagramas[0]} target="_blank" rel="noreferrer" title="Abrir el diagrama en tamaño completo">
              <img src={diagramas[0]} alt="Diagrama del datapath monociclo implementado, con módulos, anchos de buses y señales de control" />
            </a>
            <figcaption>
              Figura 1. Datapath monociclo implementado: módulos, instancias, anchos de buses y señales de control.
              Haz clic en la imagen para verla en tamaño completo.
            </figcaption>
          </figure>
        ) : (
          <Pending>Diagrama de la implementación con nombres de módulos, anchos de buses y señales de control.</Pending>
        )}
        <h3>Conexiones entre módulos</h3>
        <p>Cada señal interna del top, con su ancho, el módulo que la produce y los que la reciben.</p>
        <Markdown shift={1}>{contrato('8.')}</Markdown>
      </Section>

      <Section id="modulos">
        <p>
          El procesador se divide en módulos con los nombres y puertos acordados en el contrato de interfaces. En el
          modelo monociclo cada instrucción recorre todo el datapath en un solo ciclo de reloj: la búsqueda, la
          decodificación, la ALU y las lecturas son combinacionales, y solo tres cosas guardan estado y cambian en el
          flanco de subida: el PC, el banco de registros y la memoria de datos.
        </p>

        <h3>Qué hace cada módulo</h3>
        <div className="modules">
          {modulos.map((m) => (
            <fieldset key={m.nombre}>
              <legend><code>{m.nombre}</code> <span className="muted">{m.instancia}</span></legend>
              <p className="module-meta"><code>{m.archivo}</code> · {m.tipo}</p>
              <p>{m.hace}</p>
              <dl className="module-io">
                <dt>Entradas</dt><dd><code>{m.entradas}</code></dd>
                <dt>Salidas</dt><dd><code>{m.salidas}</code></dd>
              </dl>
            </fieldset>
          ))}
        </div>

        <h3>De opcode y funct a las señales de control</h3>
        <p>
          La decodificación tiene dos niveles. <code>control_unit</code> solo ve el opcode y genera las señales de 1 bit
          y ALUOp. Después <code>alu_control</code> combina ALUOp con el campo funct: para las tipo R (ALUOp = 010) funct
          decide la operación; para las demás, ALUOp ya la indica y funct se ignora.
        </p>
        <p>
          Frente al diagrama de clase hay dos cambios: ALUOp pasa a 3 bits para que andi, ori y slti tengan su propia
          operación, y ExtOp elige entre extensión con signo y con ceros. Los valores de la tabla salen de simular{' '}
          <code>control_unit.v</code> y <code>alu_control.v</code>.
        </p>
        <div className="table-wrap">
          <table className="decode">
            <thead>
              <tr>
                <th>Instrucción</th><th>opcode</th><th>funct</th>
                {senales.map((s) => <th key={s}>{s}</th>)}
                <th>ALUOp</th><th>ALUCtrl</th>
              </tr>
            </thead>
            <tbody>
              {decodificacion.map((d) => (
                <tr key={d.mnem}>
                  <td><code>{d.mnem}</code></td>
                  <td><code>{d.opcode}</code></td>
                  <td><code>{d.funct ?? '—'}</code></td>
                  {senales.map((s) => <td key={s}><Bit v={d.c[s]} /></td>)}
                  <td><code><Bit v={d.ALUOp} /></code></td>
                  <td><code><Bit v={d.ALUCtrl} /></code>{d.ALUOp !== 'xxx' && <span className="muted"> {operacionAlu[d.ALUCtrl]}</span>}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <p className="muted">
          x = no importa: esa señal no cambia el resultado de la instrucción. En el RTL todas las x valen 0, para que no
          aparezcan valores X en las formas de onda. Un opcode no soportado pone todas las señales en 0.
        </p>

        <h3>Camino de cada instrucción</h3>
        <p>
          Elige una instrucción para ver por dónde pasa: se resaltan los cables y bloques que usa, y abajo aparece el
          recorrido por etapas con sus señales de control.
        </p>
        <Suspense fallback={<p className="muted">Cargando el diagrama…</p>}>
          <DatapathExplorer />
        </Suspense>

        <h3>Resumen: qué partes usa cada instrucción</h3>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Instrucción</th><th>Lee registros</th><th>Extensor</th><th>ALU</th>
                <th>Memoria de datos</th><th>Escribe registro</th><th>Siguiente PC</th>
              </tr>
            </thead>
            <tbody>
              {decodificacion.map((d) => {
                const u = usos(d.mnem)
                return (
                  <tr key={d.mnem}>
                    <td><code>{d.mnem}</code></td>
                    <td>{u.leeRegistros ?? '—'}</td>
                    <td>{u.extensor ? `con ${u.extensor}` : '—'}</td>
                    <td>{u.alu ?? '—'}</td>
                    <td>{u.memoria ?? '—'}</td>
                    <td>{u.escribe ?? '—'}</td>
                    <td>{u.siguientePc}</td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        </div>

        <h3>Multiplexores</h3>
        <Markdown shift={1}>{contrato('5.')}</Markdown>
        <p><button type="button" onClick={onOpenInterfaces}>Ver el contrato completo</button></p>
      </Section>

      <Section id="instrucciones">
        <p>Las 13 instrucciones usan tres formatos de 32 bits. Los números de abajo son el ancho de cada campo.</p>
        <div className="formats">
          {['R', 'I', 'J'].map((t) => <FormatStrip key={t} tipo={t} />)}
        </div>
        <div className="table-wrap">
          <table>
            <thead>
              <tr><th>Instrucción</th><th>Formato</th><th>opcode</th><th>funct</th><th>Sintaxis</th><th>Operación</th></tr>
            </thead>
            <tbody>
              {instrucciones.map((i) => (
                <tr key={i.mnem}>
                  <td><code>{i.mnem}</code></td>
                  <td><span className={`fmt fmt-${i.formato}`}>{i.formato}</span></td>
                  <td><code>{i.opcode}</code></td>
                  <td><code>{i.funct ?? '—'}</code></td>
                  <td><code>{i.sintaxis}</code></td>
                  <td>{i.operacion}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Section>

      <Section id="memorias">
        <p>
          Las dos memorias guardan palabras de 32 bits: 256 palabras, 1 KB cada una. El PC y las direcciones de lw y sw
          son direcciones de byte alineadas a 4, así que el índice de la palabra es la dirección entre 4, es decir, los
          bits <code>addr[9:2]</code>.
        </p>
        <div className="table-wrap narrow">
          <table>
            <thead><tr><th>Dirección de byte</th><th>Palabra</th><th>Nota</th></tr></thead>
            <tbody>
              <tr><td><code>0x000</code></td><td>0</td><td>Primera palabra</td></tr>
              <tr><td><code>0x004</code></td><td>1</td><td>Siguiente instrucción (PC + 4)</td></tr>
              <tr><td><code>0x3FC</code></td><td>255</td><td>Última palabra</td></tr>
              <tr><td><code>0x400</code></td><td>0</td><td>Fuera de rango: se enrolla</td></tr>
            </tbody>
          </table>
        </div>
        <p>
          Precarga: al iniciar la simulación todas las posiciones valen 0 y después se leen archivos <code>.hex</code> con
          <code> $readmemh</code>, una palabra por línea. Cada prueba usa sus propios archivos en <code>mem/tests/</code>, y el
          testbench base los vuelve a cargar después del reset para que todas las pruebas arranquen del mismo estado.
        </p>
        <h3>Archivos de precarga</h3>
        <p>
          <code>mips_top</code> elige los archivos con tres parámetros. Sin cambiarlos se ejecuta el programa del equipo;
          cada testbench pasa los suyos.
        </p>
        <div className="table-wrap">
          <table>
            <thead><tr><th>Memoria</th><th>Parámetro</th><th>Archivo por defecto</th><th>Contenido</th></tr></thead>
            <tbody>
              <tr>
                <td><code>instruction_memory</code></td><td><code>IMEM_FILE</code></td><td><code>mem/program.hex</code></td>
                <td>Programa de 4 instrucciones: <code>addi $t0, $zero, 5</code>, <code>addi $t1, $zero, 3</code>, <code>add $t2, $t0, $t1</code>, <code>sub $t3, $t0, $t1</code>.</td>
              </tr>
              <tr>
                <td><code>data_memory</code></td><td><code>DMEM_FILE</code></td><td><code>mem/dmem_init.hex</code></td>
                <td>Todo en 0.</td>
              </tr>
              <tr>
                <td><code>register_file</code></td><td><code>REGS_FILE</code></td><td><code>mem/regs_init.hex</code></td>
                <td>Todo en 0. La línea N es el registro N; la línea 0 se ignora porque <code>$zero</code> siempre vale 0.</td>
              </tr>
            </tbody>
          </table>
        </div>
        <h3>Cuándo cambia cada una</h3>
        <dl className="facts">
          <dt>Instrucciones</dt>
          <dd>Solo lectura. La instrucción aparece en cuanto cambia el PC (lectura combinacional).</dd>
          <dt>Datos</dt>
          <dd>
            lw lee de forma combinacional cuando MemRead = 1; con MemRead = 0 la salida vale 0. sw escribe en el flanco
            de subida cuando MemWrite = 1, así que el dato nuevo se ve desde el ciclo siguiente.
          </dd>
          <dt>Registros</dt>
          <dd>Las dos lecturas son combinacionales y la escritura ocurre en el flanco de subida cuando RegWrite = 1.</dd>
        </dl>

        <h3>Memoria de instrucciones</h3>
        <Markdown shift={1}>{contrato('4.3')}</Markdown>
        <h3>Memoria de datos</h3>
        <Markdown shift={1}>{contrato('4.9')}</Markdown>
      </Section>

      <Section id="pruebas">
        <h3>Cómo reproducir las pruebas</h3>
        <p>Desde la raíz del repositorio, con Icarus Verilog instalado:</p>
        <pre className="console">{`# Linux / macOS
./scripts/run_all.sh

# Windows (PowerShell)
.\\scripts\\run_all.ps1

# Una sola prueba y sus formas de onda
./scripts/run_all.sh control_unit --wave

# En ModelSim (ventana Transcript, desde la raíz del repo)
do sim/humo.do`}</pre>

        <h3>Testbenches</h3>
        <div className="table-wrap">
          <table>
            <thead><tr><th>Testbench</th><th>Qué comprueba</th><th>Resultado</th></tr></thead>
            <tbody>
              {testbenches.map((t) => (
                <tr key={t.nombre}>
                  <td><code>{t.nombre}</code></td>
                  <td>{t.cubre}{t.nota && <span className="muted"> ({t.nota})</span>}</td>
                  <td className="nowrap">
                    <span className={`badge badge-${estadoPrueba[t.estado]}`}>{textoPrueba[t.estado]}</span>
                    {t.resultado !== '—' && <span className="count"> {t.resultado}</span>}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <h3>Tabla de validación</h3>
        <p>Una fila por caso: instrucción codificada, estado inicial, controles esperados y resultado observado.</p>
        <div className="table-wrap">
          <table className="validation">
            <thead>
              <tr>
                <th>Instrucción</th><th>Caso</th><th>Ensamblador</th><th>Código máquina</th>
                <th>PC y estado inicial</th><th>Controles</th><th>Esperado</th><th>Observado</th><th>Resultado</th>
              </tr>
            </thead>
            <tbody>
              {validacion.map((v, k) => (
                <tr key={k}>
                  <td><code>{v.instr}</code></td>
                  <td>{v.caso}</td>
                  <td><code>{v.ensamblador || '—'}</code></td>
                  <td><code>{v.codigo || '—'}</code></td>
                  <td>{v.estadoInicial || '—'}</td>
                  <td><code>{v.controles || '—'}</code></td>
                  <td>{v.esperado || '—'}</td>
                  <td>{v.observado || '—'}</td>
                  <td><span className={`badge badge-${estadoPrueba[v.resultado] ?? 'pendiente'}`}>{textoPrueba[v.resultado] ?? v.resultado}</span></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <h3>Formas de onda</h3>
        {ondas.length > 0 ? (
          <>
          <div className="waves">
            {ondas.map((o) => (
              <figure key={o.url} className="figure">
                <a href={o.url} target="_blank" rel="noreferrer" title="Abrir en tamaño completo">
                  <img src={o.url} alt={`Forma de onda: ${o.explicacion?.titulo ?? o.nombre}`} loading="lazy" />
                </a>
                <figcaption>
                  <strong>{o.explicacion?.titulo ?? o.nombre}</strong>
                  {o.explicacion && (
                    <ul>{o.explicacion.puntos.map((p) => <li key={p}>{p}</li>)}</ul>
                  )}
                </figcaption>
              </figure>
            ))}
          </div>
          <p className="muted">Haz clic en una captura para verla en tamaño completo.</p>
          </>
        ) : (
          <Pending>Capturas de las formas de onda con su explicación: al menos un recorrido completo de una instrucción tipo R, una tipo I y una tipo J.</Pending>
        )}

        <h3>Recorridos completos: R, I y J</h3>
        <p>
          Una instrucción de cada formato seguida por todo el datapath, sobre su captura: qué hace cada etapa,
          por qué cada señal de control vale lo que vale y qué se esperaba contra lo que se obtuvo.
          Los valores son los de la simulación a la mitad del ciclo, cuando el testbench hace sus revisiones.
        </p>
        {recorridos.map((r) => {
          const onda = ondas.find((o) => o.base === r.captura)
          return (
            <div key={r.id} className="walk">
              <h4><span className="walk-fmt">{r.formato}</span> {r.titulo}</h4>
              <p className="muted">
                Prueba <code>{r.prueba}</code> (issue {r.issue}) · {r.herramienta}. {r.instante}
              </p>
              {onda && (
                <figure className="figure walk-fig">
                  <a href={onda.url} target="_blank" rel="noreferrer" title="Abrir en tamaño completo">
                    <img src={onda.url} alt={`Forma de onda del recorrido: ${r.titulo}`} loading="lazy" />
                  </a>
                  <figcaption>Captura: {onda.explicacion?.titulo ?? onda.nombre}</figcaption>
                </figure>
              )}
              <p><strong>Instrucción:</strong> <code>{r.ensamblador}</code> = <code>{r.codigo}</code>. <strong>Estado inicial:</strong> {r.estadoInicial}.</p>
              <div className="table-wrap narrow">
                <table>
                  <thead><tr><th>Campo</th><th>Bits</th><th>Significado</th></tr></thead>
                  <tbody>
                    {r.campos.map((c) => (
                      <tr key={c.campo}><td>{c.campo}</td><td><code>{c.bits}</code></td><td>{c.valor}</td></tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <ol className="walk-steps">
                {r.etapas.map((e) => <li key={e.etapa}><strong>{e.etapa}.</strong> {e.texto}</li>)}
              </ol>
              <div className="table-wrap">
                <table>
                  <thead><tr><th>Señal</th><th>Valor</th><th>Por qué</th><th>En la captura</th></tr></thead>
                  <tbody>
                    {r.controles.map((c) => (
                      <tr key={c.senal}>
                        <td><code>{c.senal}</code></td>
                        <td><code>{c.valor}</code></td>
                        <td>{c.porque}</td>
                        <td className="nowrap">{c.captura ? 'Sí' : <span className="muted">No (la revisa el testbench)</span>}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              <div className="table-wrap">
                <table>
                  <thead><tr><th>Qué</th><th>Esperado</th><th>Obtenido</th><th>Resultado</th></tr></thead>
                  <tbody>
                    {r.comparacion.map((c) => (
                      <tr key={c.que}>
                        <td>{c.que}</td><td>{c.esperado}</td><td>{c.obtenido}</td>
                        <td><span className={`badge badge-${estadoPrueba.pasa}`}>{textoPrueba.pasa}</span></td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )
        })}
      </Section>

      <Section id="problemas">
        <div className="problems">
          {problemas.map((p) => (
            <fieldset key={p.titulo}>
              <legend>{p.titulo}</legend>
              <p>{p.detalle}</p>
              <p><strong>Solución:</strong> {p.solucion}</p>
            </fieldset>
          ))}
        </div>
      </Section>

      <Section id="conclusiones">
        {integrantes.map((i) => (
          <fieldset key={i.usuario}>
            <legend>{i.nombre ?? `@${i.usuario}`}</legend>
            <p className="muted">Pendiente.</p>
          </fieldset>
        ))}
      </Section>

      <Section id="ia">
        <p>Herramientas de IA utilizadas, para qué, qué se incorporó al proyecto y cómo se validó.</p>
        <div className="table-wrap">
          <table>
            <thead><tr><th>Herramienta</th><th>Propósito</th><th>Aportes incorporados</th><th>Validación</th></tr></thead>
            <tbody>
              <tr>
                <td>Claude (Anthropic)</td>
                <td>Planeación</td>
                <td>Backlog de issues, división de tareas y borrador del contrato de interfaces.</td>
                <td>El equipo revisó y ajustó el contrato antes de programar.</td>
              </tr>
              <tr>
                <td>Claude (Anthropic)</td>
                <td>Código Verilog</td>
                <td>data_memory.v, control_unit.v y sus testbenches; testbenches adicionales de PC, memoria de instrucciones, siguiente PC e integración; testbench base.</td>
                <td>Simulación con Icarus Verilog: todas las pruebas pasan, y los testbenches detectan errores insertados a propósito.</td>
              </tr>
              <tr>
                <td>Claude (Anthropic)</td>
                <td>Sitio web</td>
                <td>Estructura inicial de esta página (React y Vite).</td>
                <td>Compilación y revisión visual.</td>
              </tr>
            </tbody>
          </table>
        </div>
      </Section>

      <Section id="referencias">
        <ol className="refs">
          <li>D. A. Patterson y J. L. Hennessy, <cite>Computer Organization and Design: The Hardware/Software Interface</cite>, 5.ª ed., edición MIPS. Morgan Kaufmann, 2013. Capítulo 4.</li>
          <li>MIPS Technologies, <cite>MIPS Architecture for Programmers, Volume II-A: The MIPS32 Instruction Set Manual</cite>, documento MD00086, revisión 6.06.</li>
          <li>Material del curso {curso.materia}, {curso.escuela}. Diapositivas; Figura 1, datapath monociclo (diapositiva 17).</li>
          <li>Icarus Verilog, herramienta de simulación. <a href="https://steveicarus.github.io/iverilog/" target="_blank" rel="noreferrer">steveicarus.github.io/iverilog</a></li>
          <li>Código externo de este sitio: React, Vite, react-markdown y XP.css (A. Hammad y J. Scales, licencia MIT).</li>
        </ol>
      </Section>

      <Section id="repositorio">
        <p>
          Código fuente, testbenches, archivos de inicialización y documentación:{' '}
          <a href={repo.url} target="_blank" rel="noreferrer">{repo.nombre}</a>
        </p>
        <pre className="console">{`git clone ${repo.url}.git
cd MIPS
./scripts/run_all.sh`}</pre>
        <dl className="facts">
          <dt><code>src/</code></dt><dd>Módulos del datapath, uno por archivo.</dd>
          <dt><code>tb/</code></dt><dd>Testbenches y testbench base.</dd>
          <dt><code>mem/</code></dt><dd>Programas y estados iniciales (<code>.hex</code>) de cada prueba.</dd>
          <dt><code>scripts/</code></dt><dd>Compilan y ejecutan todas las pruebas.</dd>
          <dt><code>docs/</code></dt><dd>Contrato de interfaces, diagrama y capturas.</dd>
          <dt><code>web/</code></dt><dd>Este reporte (React y Vite).</dd>
        </dl>
      </Section>
    </>
  )
}

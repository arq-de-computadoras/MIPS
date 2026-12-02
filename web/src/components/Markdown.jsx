import ReactMarkdown from 'react-markdown'
import remarkGfm from 'remark-gfm'

// Muestra Markdown con tablas (GFM). `shift` baja el nivel de los encabezados
// para que encajen dentro de una sección del reporte.
export default function Markdown({ children, shift = 0 }) {
  const heading = (level) => {
    const Tag = `h${Math.min(6, level + shift)}`
    return ({ node, ...props }) => <Tag {...props} />
  }
  return (
    <div className="md">
      <ReactMarkdown
        remarkPlugins={[remarkGfm]}
        components={{
          h1: heading(1), h2: heading(2), h3: heading(3), h4: heading(4),
          table: ({ node, ...props }) => (
            <div className="table-wrap"><table {...props} /></div>
          ),
          a: ({ node, ...props }) => <a {...props} target="_blank" rel="noreferrer" />,
        }}
      >
        {children}
      </ReactMarkdown>
    </div>
  )
}

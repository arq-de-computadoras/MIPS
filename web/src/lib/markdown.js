// Extrae de un Markdown la sección cuyo encabezado empieza con `prefijo`
// (por ejemplo "7." o "4.9"), hasta el siguiente encabezado del mismo nivel o superior.
export function mdSection(md, prefijo) {
  const lines = md.replace(/\r\n/g, '\n').split('\n')
  const start = lines.findIndex((l) => {
    const m = l.match(/^(#{1,6})\s+(.*)$/)
    return m && m[2].trim().startsWith(prefijo)
  })
  if (start === -1) return ''
  const level = lines[start].match(/^(#+)/)[1].length
  let end = lines.length
  for (let i = start + 1; i < lines.length; i++) {
    const m = lines[i].match(/^(#{1,6})\s/)
    if (m && m[1].length <= level) { end = i; break }
  }
  // Sin el encabezado: cada sección del reporte pone su propio título
  return lines.slice(start + 1, end).join('\n').replace(/\n---\s*$/, '').trim()
}

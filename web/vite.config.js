import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// base './': el sitio funciona igual en GitHub Pages (/MIPS/) que abriendo dist/ en local.
// fs.allow: en desarrollo, permite leer ../docs (Interfaces.md, diagrama y capturas de ondas).
export default defineConfig({
  plugins: [react()],
  base: './',
  server: { fs: { allow: ['..'] } },
  // XP.css trae un selector inválido (progress:...:before:not(...)); se omite esa regla en vez de fallar.
  css: { lightningcss: { errorRecovery: true } },
})

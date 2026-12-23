<p align="center">
  <img src="imagenes/logo-300.png" alt="Signar Energy" width="120">
</p>

<h1 align="center">Signar Energy · Mesa de Ayuda</h1>

<p align="center">
  Extensión para <b>Microsoft Edge</b> para reportar problemas, pedir equipamiento y seguir tus tickets de la Mesa de Ayuda de Signar Energy sin entrar al portal.
</p>

<p align="center">
  <img alt="Versión" src="https://img.shields.io/badge/versión-1.0.3-d2263a">
  <img alt="Navegador" src="https://img.shields.io/badge/Microsoft%20Edge-Manifest%20V3-ffbf47">
  <img alt="Ingreso" src="https://img.shields.io/badge/ingreso-SSO%20Microsoft-555">
</p>

---

<p align="center">
  <img src="imagenes/captura-1-inicio.png" alt="Pantalla de inicio" width="32%">
  <img src="imagenes/captura-2-formulario.png" alt="Formulario de pedido" width="32%">
  <img src="imagenes/captura-3-mis-tickets.png" alt="Mis tickets" width="32%">
</p>

## Qué podés hacer

| | |
|---|---|
| 🛠️ **Algo no funciona** | Reportá un problema y se crea el incidente en la Mesa de Ayuda. |
| 📦 **Necesito algo** | Equipamiento, notebook, PC de escritorio, telefonía móvil, SharePoint y carpetas compartidas, y otros pedidos. |
| 📋 **Mis pedidos y reclamos** | Tus incidentes y pedidos abiertos, con su estado y el link al portal. |
| 📎 **Adjuntos** | Elegí archivos, arrastralos, pegá una imagen con Ctrl+V o sacá una captura de la pestaña. |
| ✅ **OA obligatoria** | Si el pedido requiere la aprobación (OA) de tu superior inmediato, no deja enviarlo sin adjuntarla. |
| 🪟 **Ventana aparte** | Abrila en su propia ventana para que no se cierre al hacer clic afuera. |

¿No encontrás lo que necesitás? Llamá a la Mesa de Ayuda al **0800-222-1443** o entrá al [Portal de Servicios](https://signarenergy.service-now.com/sp).

## Ingreso y privacidad

- Cada persona entra con **su propia cuenta corporativa** (SSO de Microsoft), igual que en el portal.
- La extensión **no guarda contraseñas ni tokens**: usa la sesión del navegador en `signarenergy.service-now.com`.
- Solo tiene acceso a `signarenergy.service-now.com` y `login.microsoftonline.com`.
- No envía datos a ningún otro servidor.

📄 [Política de privacidad](https://itsignar.github.io/signar-energy-extension/)

## Instalación

La instala el área de IT en los equipos de Signar Energy por política, con SCCM, y queda anclada en la barra de Edge. Los usuarios no tienen que hacer nada, y se actualiza sola.

IT la puede dar de baja cuando quiera, en un equipo o en todos, y Edge la quita solo. Los tickets no se ven afectados, porque están en ServiceNow.

| Dato | Valor |
|---|---|
| ID | `injajdjomdpeglpdhikmgpalmimkghga` |
| URL de actualización | `https://itsignar.github.io/signar-energy-extension/update.xml` |

## Contenido del repositorio

| Archivo | Para qué es |
|---|---|
| `index.html` | Política de privacidad (publicada en GitHub Pages) |
| `update.xml` | Indica a Edge cuál es la última versión |
| `instalar.ps1` / `desinstalar.ps1` | Cargan y quitan la política de Edge en un equipo de la compañía (requieren administrador) |
| `signar-energy-X.Y.Z.crx` | Extensión firmada de cada versión |
| `imagenes/` | Logo y capturas |

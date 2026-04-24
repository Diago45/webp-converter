# Changelog

Todos los cambios notables de este proyecto se documentarán en este archivo.

## [1.3.0] - 2026-04-24

### Fixed
- Eliminar step redundante "Subir resultados"
- Usar mktemp para archivos temporales (evita colisiones)
- Agregar trap para limpiar temporales en caso de interrupción
- Ofuscar WP_URL en logs (ya no se imprime en texto plano)
- Agregar timeout configurable al workflow (default 30 min)

### Changed
- Workflow ahora acepta input `timeout_minutes` en workflow_dispatch

## [1.2.0] - 2026-04-24

### Fixed
- Actualizar `::set-output` a `$GITHUB_OUTPUT` (sintaxis deprecated de GHA)
- Mostrar errores de heif-convert y cwebp en logs en lugar de ocultarlos

## [1.1.0] - 2026-04-24

### Added
- Test de integración con validación de archivos WebP
- Validación de conexión WordPress antes de subir
- Logs detallados (INFO/DEBUG/ERROR/WARNING) en workflow
- Conteo de uploads exitosos y fallidos en resumen
- Verificación de directorio antes de upload artifact
- Output `has_files` para control condicional de steps

### Changed
- Artifact naming con número de run (`imagenes-webp-${{ github.run_number }}`)
- Step de WordPress tolerante a errores parciales (no falla workflow completo)
- Reintento implícito vía validación previa de conexión

## [1.0.0] - 2026-04-24

### Added
- README.md con documentación completa
- Estructura de directorios: docs/, examples/, config/, tests/
- Tests básicos en tests/run.sh
- Documentación de algoritmo en docs/algorithm.md
- Configuración en config/settings.md
- Ejemplos en examples/usage.md

### Changed
- AGENTS.md ahora solo contiene instrucciones de uso

### Security
- Advertencia sobre token en opencode.json (pendiente mover a secretos)
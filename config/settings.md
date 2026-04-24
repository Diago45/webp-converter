# Configuración

## Variables del Script

Editar `scripts/convertir.sh`:

```bash
# Límite de tamaño en bytes (100KB = 100000)
SIZE_LIMIT_BYTES=100000

# Dimensiones máximas (ancho alto)
RESIZE_DIMENSIONS="810 1080"

# Calidad máxima de búsqueda (0-100)
MAX_QUALITY_SEARCH=100
```

## GitHub Secrets

Para GitHub Actions, configurar en Settings > Secrets:

| Secret | Descripción |
|--------|-------------|
| `WP_URL` | URL de WordPress (ej: https://ejemplo.com) |
| `WP_USERNAME` | Usuario de WordPress |
| `WP_APP_PASSWORD` | App Password generado en WordPress |
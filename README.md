# WebP Converter

[![Convertir a WebP](https://github.com/diego45/webp-converter/actions/workflows/convert.yml/badge.svg)](https://github.com/diego45/webp-converter/actions/workflows/convert.yml)

Conversor automático de imágenes a formato WebP con optimización de calidad usando búsqueda binaria.

## Características

- **Conversión automática**: JPG, JPEG, PNG, HEIC → WebP
- **Optimización inteligente**: Búsqueda binaria para mantener calidad máxima bajo 100KB
- **Orientación automática**: Corrige orientación de imágenes EXIF
- **GitHub Actions**: Pipeline CI/CD para conversión y subida a WordPress
- **Soporte HEIC**: Decodifica archivos HEIC de iOS

## Requisitos

```bash
sudo apt install webp imagemagick libheif-examples
```

Para HEIC en Ubuntu 24.04:
```bash
sudo apt install libheif-plugin-libde265 libheif-plugin-aomdec
```

## Uso

### Conversión local

```bash
# 1. Colocar imágenes en input/ (jpg, jpeg, png, heic)
# 2. Ejecutar conversión
cd input && bash ../scripts/convertir.sh

# 3. Verificar resultados
ls input/webp_output/
```

### GitHub Actions

1. Subir imágenes a la rama `main`
2. Ejecutar workflow `convert.yml` manualmente
3. Descargar artifact `imagenes-webp.zip`

## Configuración

Editar variables en `scripts/convertir.sh`:

| Variable | Default | Descripción |
|----------|---------|-------------|
| `SIZE_LIMIT_BYTES` | 100000 | Tamaño máximo objetivo |
| `RESIZE_DIMENSIONS` | 810x1080 | Dimensiones máximas |
| `MAX_QUALITY_SEARCH` | 100 | Calidad máxima (0-100) |

## Estructura

```
webp-converter/
├── .github/workflows/    # CI/CD pipelines
├── scripts/              # Automatización
├── input/                # Imágenes entrada
├── docs/                 # Documentación
├── config/               # Configuraciones
└── examples/             # Ejemplos
```

## Desarrollo

### Tests

```bash
# Ejecutar tests unitarios
bash tests/run.sh
```

## Licencia

MIT
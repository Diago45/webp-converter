# AGENTS.md

## Setup
```bash
sudo apt install webp imagemagick libheif-examples
```

## Uso
```bash
# 1. Put images in input/ (jpg, jpeg, png, heic)
# 2. Run conversion
cd input && bash ../scripts/convertir.sh
```

## Notas
- Script usa búsqueda binaria para optimizar calidad (objetivo: <100KB)
- Soporta HEIC, JPG, PNG
- Requiere plugin libheif-plugin-libde265 para HEIC
- Directorio `input/webp_output/` está en .gitignore (no committings)
# Troubleshooting HEIC

## Problemas Comunes

### Error: "No se pudo decodificar el HEIC"

**Causa:** Falta el plugin de decodificación HEVC.

**Solución en Ubuntu 24.04:**
```bash
sudo apt install libheif-plugin-libde265 libheif-plugin-aomdec
```

Si el paquete no existe, probar:
```bash
sudo apt install libheif-tools
```

### Error: "Plugin not found" o "Unsupported format"

**Causa:** HEIC codificado con códec no soportado (HVEC/H.265).

**Solución:**
- Usar herramienta externa para convertir antes de subir:
  ```bash
  # macOS
  sips -s format jpeg imagen.heic --out imagen.jpg
  ```
- O usar Shortery para automatizar enmacOS

### HEIC no se convierte en GitHub Actions

**Verificar:**
1. Plugins instalados en workflow:
   ```bash
   sudo apt-get install -y webp imagemagick libheif-examples libheif-plugin-libde265 libheif-plugin-aomdec
   ```
2. El archivo tiene extensión `.heic` (no `.heif`)

## Verificar Decodificador

```bash
# Listar plugins disponibles
heif-convert --help 2>&1 | head -20

# Probar decodificación
heif-convert input.heic test.png
```

## Formatos Soportados

| Formato | Extensión | Soporte |
|---------|-----------|---------|
| HEVC | .heic, .heif | Requiere plugin |
| AVC | .heic | Requiere plugin |
| JPEG | .jpg, .jpeg | Nativo |
| PNG | .png | Nativo |
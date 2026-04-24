# Ejemplos de Uso

## Ejemplo 1: Conversión básica

```bash
# Copiar imagen a input/
cp foto.jpg input/

# Ejecutar conversión
cd input && bash ../scripts/convertir.sh

# Ver resultado
ls input/webp_output/
```

## Ejemplo 2: GitHub Actions

```bash
# Subir imagen
git add input/foto.jpg
git commit -m "Añadir imagen para convertir"
git push

# Ejecutar workflow manualmente
gh workflow run convert.yml
```

## Ejemplo 3: Ajustar límite de tamaño

```bash
# Editar script
nano scripts/convertir.sh

# Cambiar línea 5
SIZE_LIMIT_BYTES=50000  # 50KB en lugar de 100KB
```
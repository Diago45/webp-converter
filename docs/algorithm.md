# Documentación

## Algoritmo de Búsqueda Binaria

El script `convertir.sh` usa búsqueda binaria para encontrar la calidad óptima de WebP que cumple con el límite de tamaño.

### Pseudocódigo

```
low = 0
high = 100
best_q = -1

while low <= high:
    mid = (low + high) / 2
    crear_imagen(mid)
    
    if tamano <= 100KB:
        best_q = mid
        low = mid + 1
    else:
        high = mid - 1
```

### Complejidad

- **Tiempo**: O(log n) donde n = 100 (calidad max)
- **Operaciones**: Máximo 7 iteraciones por imagen

## Formatos Soportados

| Formato | Extensiones | Requisito |
|---------|-------------|-----------|
| JPEG | .jpg, .jpeg | webp |
| PNG | .png | webp |
| HEIC | .heic | libheif-examples |

## Variables de Entorno (Workflow)

- `WP_URL`: URL de WordPress
- `WP_USER`: Usuario de WordPress
- `WP_APP_PASSWORD`: App Password
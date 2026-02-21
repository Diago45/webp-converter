#!/bin/bash

OUTPUT_DIR="webp_output"
SIZE_LIMIT_BYTES=100000
RESIZE_DIMENSIONS="810 1080"
MAX_QUALITY_SEARCH=100
SUCCESS_LIST="../converted_success.txt" # Lista para el YAML

mkdir -p "$OUTPUT_DIR"

echo "Iniciando proceso robusto..."

# 1. Normalización con manejo de espacios (-print0)
find . -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.heic" \) -print0 | while IFS= read -r -d '' norm_img; do
    echo "Normalizando: $norm_img"
    mogrify -auto-orient "$norm_img"
done

# 2. Bucle de conversión principal
find . -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.heic" \) -print0 | while IFS= read -r -d '' img_path; do
    
    img_file=$(basename "$img_path")
    output_webp_file="${OUTPUT_DIR}/${img_file%.*}.webp"
    input_for_cwebp="$img_path"
    temp_heic_img=""

    echo "Procesando: \"$img_file\""

    # --- Manejo HEIC Mejorado ---
    if [[ "${img_file,,}" == *.heic ]]; then
        temp_heic_img="${img_path%.*}.tmp.png"
        # Intentamos con heif-convert (más ligero en RAM)
        if ! heif-convert "$img_path" "$temp_heic_img" &> /dev/null; then
             # Plan B: ImageMagick
             if ! convert "$img_path" "$temp_heic_img" &> /dev/null; then
                 echo "  ❌ ERROR: No se pudo decodificar HEIC (posible falta de memoria o codec)."
                 continue
             fi
        fi
        input_for_cwebp="$temp_heic_img"
    fi

    # --- Búsqueda Binaria ---
    low=0
    high=$MAX_QUALITY_SEARCH
    best_q=-1
    temp_work="temp_$$.webp"

    while [[ "$low" -le "$high" ]]; do
        mid=$(( (low + high) / 2 ))
        if cwebp -q "$mid" -m 6 -resize $RESIZE_DIMENSIONS "$input_for_cwebp" -o "$temp_work" &> /dev/null; then
            actual_size=$(stat -c %s "$temp_work")
            if [[ "$actual_size" -le "$SIZE_LIMIT_BYTES" ]]; then
                best_q=$mid
                low=$((mid + 1))
            else
                high=$((mid - 1))
            fi
        else
            break
        fi
    done

    # --- Resultado Final ---
    if [[ "$best_q" -ge 0 ]]; then
        cwebp -q "$best_q" -m 6 -resize $RESIZE_DIMENSIONS "$input_for_cwebp" -o "$output_webp_file" &> /dev/null
        echo "  ✔ ÉXITO: ${best_q}q - $(stat -c %s "$output_webp_file") bytes"
        # ANOTAMOS EL ÉXITO PARA EL YAML
        echo "$img_file" >> "$SUCCESS_LIST"
    else
        echo "  ⚠ FALLO: No se pudo ajustar a 100KB"
    fi

    # Limpieza
    rm -f "$temp_work"
    [[ -f "$temp_heic_img" ]] && rm -f "$temp_heic_img"
    echo "---"
done

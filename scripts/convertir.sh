#!/bin/bash

OUTPUT_DIR="webp_output"
SIZE_LIMIT_BYTES=100000
RESIZE_DIMENSIONS="810 1080"
MAX_QUALITY_SEARCH=100
SUCCESS_LIST="../converted_success.txt"

mkdir -p "$OUTPUT_DIR"
> "$SUCCESS_LIST"

# Procesar archivos usando -print0 para nombres con espacios
find . -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.heic" \) -print0 | while IFS= read -r -d '' img_path; do
    
    img_file=$(basename "$img_path")
    output_webp_file="${OUTPUT_DIR}/${img_file%.*}.webp"
    input_for_cwebp="$img_path"
    temp_img=""

    echo "Procesando: \"$img_file\""

    # --- Lógica específica para formatos ---
    if [[ "${img_file,,}" == *.heic ]]; then
        temp_img="${img_path%.*}.tmp.png"
        # Convertimos HEIC a PNG primero sin tocar el original
        if heif-convert "$img_path" "$temp_img" &> /dev/null; then
            input_for_cwebp="$temp_img"
            # Ahora sí orientamos el temporal
            mogrify -auto-orient "$input_for_cwebp"
        else
            echo "  ❌ Error: No se pudo decodificar HEIC."
            continue
        fi
    else
        # Para JPG/PNG, auto-orientamos una copia para no dañar el original por si falla cwebp
        temp_img="${img_path%.*}.oriented.tmp"
        cp "$img_path" "$temp_img"
        mogrify -auto-orient "$temp_img"
        input_for_cwebp="$temp_img"
    fi

    # --- Búsqueda Binaria de Calidad ---
    low=0
    high=$MAX_QUALITY_SEARCH
    best_q=-1
    temp_work="work_$$.webp"

    while [[ "$low" -le "$high" ]]; do
        mid=$(( (low + high) / 2 ))
        if cwebp -q "$mid" -m 6 -resize $RESIZE_DIMENSIONS "$input_for_cwebp" -o "$temp_work" &> /dev/null; then
            if [[ $(stat -c %s "$temp_work") -le "$SIZE_LIMIT_BYTES" ]]; then
                best_q=$mid
                low=$((mid + 1))
            else
                high=$((mid - 1))
            fi
        else
            break
        fi
    done

    # --- Guardado Final ---
    if [[ "$best_q" -ge 0 ]]; then
        cwebp -q "$best_q" -m 6 -resize $RESIZE_DIMENSIONS "$input_for_cwebp" -o "$output_webp_file" &> /dev/null
        echo "  ✔ ÉXITO: ${best_q}q - $(stat -c %s "$output_webp_file") bytes"
        echo "$img_file" >> "$SUCCESS_LIST"
    else
        echo "  ⚠ No se pudo ajustar al límite de 100KB."
    fi

    # Limpieza de temporales
    rm -f "$temp_work" "${img_path%.*}.oriented.tmp"
    [[ -f "$temp_img" ]] && rm -f "$temp_img"
done

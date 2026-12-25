#!/bin/bash

OUTPUT_DIR="webp_output"
SIZE_LIMIT_BYTES=100000
RESIZE_DIMENSIONS="810x1080"
MIN_QUALITY=50
MAX_QUALITY_SEARCH=100
SUCCESS_LIST="../converted_success.txt"

mkdir -p "$OUTPUT_DIR"
> "$SUCCESS_LIST"

# Procesamos los archivos usando -print0 para que los espacios y acentos no rompan el bucle
find . -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.heic" -o -iname "*.webp" \) -print0 | while IFS= read -r -d '' img_path; do

    img_file=$(basename "$img_path")
    output_webp_file="${OUTPUT_DIR}/${img_file%.*}.webp"
    input_for_cwebp="$img_path"
    temp_img=""

    echo "Procesando: \"$img_file\""

    # --- Manejo de Formatos y Orientación ---
    if [[ "${img_file,,}" == *.heic ]]; then
        temp_img="${img_path%.*}.tmp.png"
        if heif-convert "$img_path" "$temp_img" 2>&1; then
            input_for_cwebp="$temp_img"
            mogrify -auto-orient "$input_for_cwebp" 2>&1
        else
            echo "  ❌ Error: No se pudo decodificar el HEIC. (Falta plugin de265)"
            continue
        fi
    else
        # Temporal con extensión conocida (.png) para que mogrify pueda escribirlo
        temp_img="${img_path%.*}.oriented.png"
        convert "$img_path" -auto-orient "$temp_img" 2>&1
        input_for_cwebp="$temp_img"
    fi

    # --- Ajuste sin deformar: encaja en 810x1080 y rellena con blanco ---
    mogrify -resize "$RESIZE_DIMENSIONS" \
        -background white -alpha remove -alpha off \
        -gravity center -extent "$RESIZE_DIMENSIONS" \
        "$input_for_cwebp" 2>&1

    # --- Búsqueda Binaria de Calidad (mínimo $MIN_QUALITY) ---
    low=$MIN_QUALITY
    high=$MAX_QUALITY_SEARCH
    best_q=-1
    temp_work=$(mktemp "work_XXXXXX.webp")
    trap "rm -f '$temp_work'" EXIT

    while [[ "$low" -le "$high" ]]; do
        mid=$(( (low + high) / 2 ))
        if cwebp -q "$mid" -m 6 "$input_for_cwebp" -o "$temp_work" 2>/tmp/cwebp_err.log; then
            if [[ $(stat -c %s "$temp_work") -le "$SIZE_LIMIT_BYTES" ]]; then
                best_q=$mid
                low=$((mid + 1))
            else
                high=$((mid - 1))
            fi
        else
            echo "  ⚠ Error en cwebp: $(cat /tmp/cwebp_err.log)"
            rm -f /tmp/cwebp_err.log
            break
        fi
    done

    # --- Guardado Final ---
    if [[ "$best_q" -ge 0 ]]; then
        if cwebp -q "$best_q" -m 6 "$input_for_cwebp" -o "$output_webp_file" &> /dev/null; then
            echo "  ✔ ÉXITO: ${best_q}q - $(stat -c %s "$output_webp_file") bytes"
            echo "$img_file" >> "$SUCCESS_LIST"
        fi
    else
        echo "  ⚠ No se pudo comprimir a menos de 100KB con calidad mínima $MIN_QUALITY."
    fi

    # Limpieza de archivos temporales
    rm -f "$temp_work"
    [[ -f "$temp_img" ]] && rm -f "$temp_img"
    echo "---"
done
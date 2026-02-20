#!/bin/bash

# Define la carpeta de salida para los resultados
OUTPUT_DIR="webp_output"

# --- Configuración (Variables Ajustables) ---
SIZE_LIMIT_BYTES=100000 # Límite de tamaño en bytes (100000 para 100KB, 102400 para 100KiB)
RESIZE_DIMENSIONS="810 1080" # Dimensiones de redimensionamiento (ancho alto)
MAX_QUALITY_SEARCH=100 # Calidad máxima a probar (el rango de cwebp es 0-100)

# --- Verificación de Dependencias ---
if ! command -v cwebp &> /dev/null
then
    echo "Error: El comando 'cwebp' (libwebp) no se encuentra instalado."
    echo "Por favor, instale el paquete webp ejecutando: sudo apt install webp"
    exit 1
fi

# --- Preparación ---
mkdir -p "$OUTPUT_DIR" || { echo "Error: No se pudo crear el directorio de salida '$OUTPUT_DIR'."; exit 1; }

echo "Iniciando la conversión de imágenes JPG/JPEG a WebP (Max ${SIZE_LIMIT_BYTES} bytes, ${RESIZE_DIMENSIONS}px)..."
echo "Usando búsqueda binaria para encontrar la mejor calidad <= ${SIZE_LIMIT_BYTES} bytes."

# --- Procesamiento de Archivos (Secuencial con Búsqueda Binaria) ---
# Usar salida de find por defecto (separada por nueva línea).
# No es robusto si los nombres de archivo contienen caracteres de nueva línea.

# --- Normalización de Orientación (Soluciona giros no deseados) ---
echo "Normalizando orientación EXIF para todas las imágenes..."
# El comando -auto-orient gira y luego elimina el flag de orientación EXIF.
# Esto asegura que cwebp tome la imagen tal como está.
find . -maxdepth 1 -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.heic" | while IFS= read -r norm_img; do
    if [ -n "$norm_img" ]; then
        # Usamos 'mogrify' para modificar la imagen original en el lugar
        # Quitamos '-quiet' si queremos ver el output
        mogrify -auto-orient "$norm_img"
    fi
done
echo "Normalización completada."
# ----------------------------------------------------------------

find . -maxdepth 1 -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.heic" | while IFS= read -r img_path; do

    if [ -z "$img_path" ]; then
        continue
    fi
    img_file=$(basename "$img_path")
    output_webp_file="${OUTPUT_DIR}/${img_file%.*}.webp"

    echo "Procesando \"$img_file\"..."

    # --- Manejo específico para HEIC (Corregido) ---
    input_for_cwebp="$img_path"
    temp_heic_img=""

    # Convertimos la extensión a minúsculas para comparar
    extension="${img_path##*.}"
    if [[ "${extension,,}" == "heic" ]]; then
        echo "  Formato HEIC detectado. Creando PNG intermedio..."
        temp_heic_img="${img_path%.*}.tmp.png"
        
        # IMPORTANTE: Las comillas en "$img_path" y "$temp_heic_img" son obligatorias
        if ! heif-convert "$img_path" "$temp_heic_img" &> /dev/null; then
             # Si falla heif-convert, intentamos con ImageMagick como plan B
             echo "  heif-convert falló, intentando con ImageMagick..."
             if ! convert "$img_path" "$temp_heic_img" &> /dev/null; then
                 echo "  Error crítico: No se pudo decodificar el HEIC con ninguna herramienta."
                 continue
             fi
        fi
        input_for_cwebp="$temp_heic_img"
    fi
    # ------------------------------------------

    # --- Búsqueda Binaria para encontrar la Calidad Óptima ---
    low=0
    high=$MAX_QUALITY_SEARCH
    best_quality_found=-1
    temp_output_file="${output_webp_file}.tmp.$$" # Usar un nombre temporal único para cada intento

    # Limpiar el archivo temporal si existe de una ejecución anterior fallida
    rm -f "$temp_output_file"

    echo "  Buscando calidad óptima en rango [0, $MAX_QUALITY_SEARCH]"

    while [[ "$low" -le "$high" ]]; do
        mid=$(( (low + high) / 2 ))

        # Avoid processing quality 0 repeatedly if it's the only option
        if [[ "$mid" -eq 0 && "$best_quality_found" -eq 0 && "$low" -eq 0 ]]; then
             break # Already found quality 0, no need to re-test if low hasn't moved
        fi
         if [[ "$mid" -lt 0 ]]; then mid=0; fi # Ensure mid is not negative after division

        echo "  Probando calidad: $mid"

        # Convertir con la calidad 'mid' a un archivo temporal
        if cwebp -q "$mid" -m 6 -resize $RESIZE_DIMENSIONS "$input_for_cwebp" -o "$temp_output_file" &> /dev/null; then

            if [ -f "$temp_output_file" ]; then
                tamano=$(stat -c %s "$temp_output_file")

                if [[ "$tamano" -le "$SIZE_LIMIT_BYTES" ]]; then
                    # Calidad 'mid' funciona y cumple el tamaño. Podría haber una calidad mayor.
                    # Guardamos 'mid' como la mejor encontrada hasta ahora que funciona.
                    best_quality_found="$mid"
                    # Intentamos buscar en el rango superior (calidades mayores)
                    low=$((mid + 1))
                    echo "    ✔ Tamaño ok ($tamano bytes <= $SIZE_LIMIT_BYTES bytes). Buscando calidad > $mid."
                    # Limpiar el intento temporal exitoso (el bueno se creará al final)
                    rm -f "$temp_output_file"
                else
                    # Calidad 'mid' es demasiado alta.
                    # Buscamos en el rango inferior (calidades menores)
                    high=$((mid - 1))
                    echo "    ❌ Tamaño muy grande ($tamano bytes > $SIZE_LIMIT_BYTES bytes). Buscando calidad < $mid."
                    # Limpiar el intento temporal fallido
                    rm -f "$temp_output_file"
                fi
            else
                # cwebp reportó éxito pero el archivo no existe
                 echo "  Error (interno): cwebp reportó éxito, pero el archivo temporal no se encontró después de intentar con calidad $mid."
                 # Salir del bucle binario para esta imagen
                 best_quality_found=-2 # Usar un valor para indicar error interno
                 break
            fi
        else
            # cwebp falló explícitamente
            echo "  Error: cwebp falló al procesar \"$img_file\" con calidad $mid. Código de salida: $?."
            rm -f "$temp_output_file" # Limpiar por si acaso dejó algo
            best_quality_found=-2 # Indicar error
            break # Salir del bucle binario
        fi
    done # Fin del bucle de búsqueda binaria

    # --- Realizar la conversión final con la mejor calidad encontrada ---
    if [[ "$best_quality_found" -ge 0 ]]; then
        echo "  Calidad óptima encontrada: $best_quality_found. Realizando conversión final."
        # Realizar la conversión final con la calidad determinada
        # Ya sabemos que esta calidad debe resultar en un tamaño <= SIZE_LIMIT_BYTES (a menos que algo cambie externamente)
        if cwebp -q "$best_quality_found" -m 6 -resize $RESIZE_DIMENSIONS "$input_for_cwebp" -o "$output_webp_file" &> /dev/null; then
             if [ -f "$output_webp_file" ]; then
                 tamano=$(stat -c %s "$output_webp_file")
                 echo "  ✔ Conversión final exitosa para \"$img_file\" (Calidad: $best_quality_found, Tamaño: $tamano bytes)."
             else
                 echo "  Error (final): cwebp reportó éxito para la calidad final $best_quality_found, pero el archivo \"$output_webp_file\" no se encontró."
                 rm -f "$output_webp_file" # Eliminar si quedó algo
             fi
        else
             echo "  Error (final): cwebp falló al realizar la conversión final para \"$img_file\" con calidad $best_quality_found. Código de salida: $?."
             rm -f "$output_webp_file" # Eliminar si quedó algo
        fi

    elif [[ "$best_quality_found" -eq -1 ]]; then
        # Esto ocurre si el bucle de búsqueda binaria termina y best_quality_found nunca fue >= 0.
        # Esto solo debería pasar si la calidad 0 aún es demasiado grande, o si high < low inicialmente (no debería pasar).
         echo "  Advertencia: No se encontró ninguna calidad (incluso 0) que cumpla el límite de tamaño (${SIZE_LIMIT_BYTES} bytes) para \"$img_file\"."
         # No hay archivo de salida que cumpla el requisito.
    # else (best_quality_found == -2) - el error interno ya se imprimió dentro del bucle binario
    fi

    # Limpiar el archivo temporal final por si acaso
    rm -f "$temp_output_file"

    # --- NUEVO: Limpiar el PNG intermedio de los HEIC ---
    if [[ -n "$temp_heic_img" && -f "$temp_heic_img" ]]; then
        rm -f "$temp_heic_img"
    fi
    # ----------------------------------------------------

    echo "---" # Separador entre imágenes

done # Fin del bucle find | while

echo "Proceso de conversión secuencial finalizado."

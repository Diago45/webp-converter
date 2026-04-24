#!/bin/bash

# Tests para convertir.sh
# Requiere: webp, imagemagick

TEST_PASSED=0
TEST_FAILED=0

echo "=== WebP Converter Tests ==="
echo

# Test 1: Verificar dependencias
echo "[1] Verificando dependencias..."
if command -v cwebp &> /dev/null && command -v mogrify &> /dev/null; then
    echo "  ✓ Dependencias instaladas"
    ((TEST_PASSED++))
else
    echo "  ✗ Faltan dependencias (webp, imagemagick)"
    ((TEST_FAILED++))
fi

# Test 2: Verificar estructura de directorios
echo "[2] Verificando estructura..."
if [[ -d "input" ]] && [[ -d "scripts" ]]; then
    echo "  ✓ Directorios correctos"
    ((TEST_PASSED++))
else
    echo "  ✗ Faltan directorios"
    ((TEST_FAILED++))
fi

# Test 3: Verificar script ejecutable
echo "[3] Verificando script..."
if [[ -x "scripts/convertir.sh" ]]; then
    echo "  ✓ Script ejecutable"
    ((TEST_PASSED++))
else
    echo "  ✗ Script no es ejecutable"
    ((TEST_FAILED++))
fi

# Test 4: Verificar variables requeridas
echo "[4] Verificando variables..."
if grep -q "SIZE_LIMIT_BYTES=" scripts/convertir.sh && \
   grep -q "RESIZE_DIMENSIONS=" scripts/convertir.sh; then
    echo "  ✓ Variables configuradas"
    ((TEST_PASSED++))
else
    echo "  ✗ Faltan variables"
    ((TEST_FAILED++))
fi

# Resumen
echo
echo "=== Resultados ==="
echo "Pasados: $TEST_PASSED"
echo "Fallidos: $TEST_FAILED"
echo

if [[ $TEST_FAILED -eq 0 ]]; then
    echo "✓ Todos los tests pasaron"
    exit 0
else
    echo "✗ Algunos tests fallaron"
    exit 1
fi
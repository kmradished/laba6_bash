#!/bin/bash

if [ "$#" -lt 3 ]; then
    echo "Мало аргументов. Надо: $0 <папка> <результат> <диск>"
    exit 1
fi

TARGET_DIR="$1"
RESULT_FILE="$2"
FS_PATH="$3"

BLOCK_SIZE=$(stat -f -c "%s" "$FS_PATH" 2>/dev/null)

if [ -z "$BLOCK_SIZE" ]; then
    BLOCK_SIZE=4096
else
    echo "Блок ФС: $BLOCK_SIZE байт"
fi

> "$RESULT_FILE"
CURRENT_SIZE=0

echo "Сортировка файлов..."

find "$TARGET_DIR" -maxdepth 1 -type f ! -name "$(basename "$RESULT_FILE")" -printf "%s %p\n" | sort -n | while read -r size filepath; do
    
    NEXT_SIZE=$((CURRENT_SIZE + size))
    
    if [ $NEXT_SIZE -gt $BLOCK_SIZE ]; then
        echo "Стоп. Следующий файл не влезет в блок."
        break
    fi
    
    cat "$filepath" >> "$RESULT_FILE"
    CURRENT_SIZE=$NEXT_SIZE
    echo "Добавлен: $(basename "$filepath")"
    
done

echo "Готово. Итоговый размер: $(stat -c "%s" "$RESULT_FILE") байт."

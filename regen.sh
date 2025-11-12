#!/bin/bash
set -e

REPO_URL="https://github.com/XTLS/Xray-core.git"
TMP_DIR="$(mktemp -d)"
OUT_DIR="."  # биндинги кладём прямо в корень проекта

echo ">>> Качаю свежий Xray-core..."
git clone --depth=1 "$REPO_URL" "$TMP_DIR" >/dev/null

echo ">>> Пересоздаю Python gRPC биндинги из Xray-core..."

# Чистим старые биндинги
rm -rf app common core proxy transport dist build *.egg-info
mkdir -p app common core proxy transport

# Добавляем __init__.py во все каталоги, чтоб Python не орал
find "$TMP_DIR" -type d -exec touch "{}/__init__.py" \;

# Генерим gRPC биндинги
uv run --with grpcio-tools python3 -m grpc_tools.protoc \
  -I "$TMP_DIR" \
  --python_out="$OUT_DIR" \
  --grpc_python_out="$OUT_DIR" \
  $(cd "$TMP_DIR" && find app common core proxy transport -name '*.proto')

echo ">>> Всё, братан, биндинги собраны в $OUT_DIR"
echo ">>> Исходники Xray-core удаляются..."
rm -rf "$TMP_DIR"

echo ">>> Собираю пакет через uv build..."
uv build

# Проверка на существование dist
if [ ! -d "dist" ] || [ -z "$(ls -A dist)" ]; then
  echo "!!! Ошибка: dist пустой, билд не удался."
  exit 1
fi

# Проверка наличия twine
if ! uv pip show twine >/dev/null 2>&1; then
  echo ">>> Устанавливаю twine..."
  uv add --dev twine >/dev/null
fi

echo ">>> Публикую пакет на PyPI..."
if uv run twine upload dist/*; then
  echo ">>> Всё залилось, красавчик!"
else
  echo "!!! Залить не удалось. Проверь токен или конфиг ~/.pypirc"
  exit 1
fi

echo ">>> Готово. Всё чисто, всё по красоте."

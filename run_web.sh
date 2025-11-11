#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# 1) Tạo venv nếu chưa có
if [ ! -d ".venv" ]; then
  echo "Tao moi truong .venv..."
  python3 -m venv .venv
fi

# 2) Kích hoạt venv
source ./.venv/bin/activate

# 3) Cài thư viện
pip install --upgrade pip
pip install -r requirements.txt

# 4) Chạy web
export FLASK_APP=app/app.py
echo "Mo trang: http://127.0.0.1:5000"
flask run

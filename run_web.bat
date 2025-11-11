@echo off
setlocal
cd /d %~dp0

REM 1) Tạo venv nếu chưa có
if not exist .venv (
  echo Tao moi truong .venv...
  python -m venv .venv
)

REM 2) Kich hoat venv
call .venv\Scripts\activate

REM 3) Cai thu vien (neu chua co)
pip install --upgrade pip
pip install -r requirements.txt

REM 4) Chay web
set FLASK_APP=app/app.py
echo Mo trang: http://127.0.0.1:5000
flask run

@echo off
setlocal
cd /d %~dp0
if not exist .venv (
  python -m venv .venv
)
call .venv\Scripts\activate
pip install --upgrade pip
pip install -r requirements.txt
python -c "from app.fetch_xosothantai import main; main()"
set FLASK_APP=app/app.py
flask run

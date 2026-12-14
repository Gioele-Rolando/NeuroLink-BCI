@echo off
cd /d "%~dp0"
echo Starting NeuroLink Pro v7.0 Scientific Workbench (http://127.0.0.1:8765)...
start "" http://127.0.0.1:8765/
python -m uvicorn neurolink_pro.server:app --host 127.0.0.1 --port 8765
pause

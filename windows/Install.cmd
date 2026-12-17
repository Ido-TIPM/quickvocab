@echo off
rem Adds QuickVocab to the Desktop and Start menu, then starts it. Keep this folder where it is afterwards.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"

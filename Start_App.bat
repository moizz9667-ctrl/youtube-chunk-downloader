@echo off
title YouTube Chunk Downloader
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0YouTubeChunker.ps1"

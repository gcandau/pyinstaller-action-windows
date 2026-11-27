"""Smoke-test application for the pyinstaller-action-windows image."""

import platform
import zoneinfo

import win32api

print(f"Hello from Python {platform.python_version()} on {platform.system()}")
print("Europe/Paris:", zoneinfo.ZoneInfo("Europe/Paris"))
print("Computer name:", win32api.GetComputerName())

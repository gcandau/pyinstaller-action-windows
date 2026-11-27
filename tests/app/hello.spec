# -*- mode: python ; coding: utf-8 -*-

a = Analysis(
    ["hello.py"],
    hiddenimports=["tzdata"],
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name="hello",
    console=True,
)

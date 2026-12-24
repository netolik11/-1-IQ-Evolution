#!/usr/bin/env bash
# Run from IQ3. Default rebuild uses the user-edited .blend file.
set -eu
if [ "${1:-}" = "--regenerate" ]; then
    rojo build -o base.rbxlx
    lune run blender/seed
    blender -b --python-exit-code 1 -P blender/campus.py
    blender -b ../IQ-Campus.blend --python-exit-code 1 -P blender/sky.py
    blender -b ../IQ-Campus.blend --python-exit-code 1 -P blender/film.py -P blender/discovery.py -P blender/next.py -P blender/university.py -P blender/classroom.py -P blender/skyline.py -P blender/fellows.py -P blender/final_exam.py -P blender/classmates.py
fi
blender -b ../IQ-Campus.blend --python-exit-code 1 -P blender/export.py
lune run blender/import
rojo build -o base.rbxlx
lune run bake export-map
rojo build -o base.rbxlx
lune run bake

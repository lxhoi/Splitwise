# Hình minh hoạ của app

Dựng bằng Blender (Python, `bpy` 4.5), xuất thành PNG và JPG trong `ios/SplitConcept/Assets.xcassets/Art`.

| File | Nội dung |
|---|---|
| `lib.py` | Vật liệu, khối cơ bản, ánh sáng, máy ảnh |
| `icons.py`, `more.py` | 32 icon: khối tròn đầy đặn, màu chuyển bằng hạt, sáng từ trên trái |
| `scenes.py` | 6 cảnh lớn: vật thể nổi, kính mờ, nền chuyển màu |
| `export.py` | Thu nhỏ và ghi vào asset catalog |

```
uv venv -p 3.11 v && uv pip install -p v/bin/python bpy==4.5.18 pillow
v/bin/python icons.py out 640 48        # trip dùng 960
v/bin/python more.py out 640 48
v/bin/python scenes.py out 1100 56 welcome,pay,trip,one,why,done
cd ../../ios/SplitConcept/Assets.xcassets/Art && python3 <đường dẫn>/export.py <đường dẫn>/out
```

Hình của nhóm được cắt ngay trong app (`CutArt` trong `Art.swift`), nên chỉ cần một hình nguyên.

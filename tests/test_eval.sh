# 讓系統優先查找你 Conda 環境下的庫
export LD_LIBRARY_PATH=/inspire/ssd/project/robot3d/hudongnan-253108020044/miniconda3/envs/habitat/lib:$LD_LIBRARY_PATH

# 告訴 EGL Loader 去哪裡找我們寫的 JSON
export __EGL_VENDOR_LIBRARY_FILENAMES=$HOME/.config/glvnd/egl_vendor.d/10_nvidia.json

# 關閉 GLVND 補丁（在某些無頭服務器環境下能增加穩定性）
export __GLVND_DISALLOW_PATCHING=1

# 現在執行你的程序
python scripts/eval/eval.py --config scripts/eval/configs/habitat_s2_cfg.py
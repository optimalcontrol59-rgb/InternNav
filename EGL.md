针对在运行 Habitat-Sim 或 InternNav 时出现的 EGL 加载失败、Renderer 初始化错误或 `AssertionError: ESP_CHECK failed`（通常与驱动/环境库缺失有关）的问题，以下是**手动修复 Conda 环境中缺失 EGL 驱动库**的完整解决方案。

---

## 🛠 Habitat-Sim 缺失 EGL 驱动环境修复方案

当你在无显示器的服务器（Headless Server）上运行 Habitat，且 Conda 环境无法调用系统显卡驱动时，需要手动将 NVIDIA 驱动库引入环境并配置 GLVND。

### 第一步：提取 NVIDIA 驱动库
首先，从与系统版本一致的 NVIDIA 驱动安装包中提取必要的 `.so` 文件。

```bash
# 1. 进入下载目录并赋予执行权限
cd ~/Downloads
chmod +x NVIDIA-Linux-x86_64-550.163.01.run

# 2. 解压驱动包（不安装，仅解压文件）
./NVIDIA-Linux-x86_64-550.163.01.run -x
cd NVIDIA-Linux-x86_64-550.163.01
```

### 第二步：复制库文件到 Conda 环境
将核心渲染库复制到你的特定 Conda 环境中，以便 Habitat-Sim 优先调用。

```bash
# 1. 定义环境路径（请根据你的实际路径修改）
export TARGET_LIB=/inspire/ssd/project/robot3d/hudongnan-253108020044/miniconda3/envs/habitat/lib

# 2. 复制核心 EGL 和 GL 库文件
cp libEGL_nvidia.so.550.163.01 $TARGET_LIB/
cp libnvidia-eglcore.so.550.163.01 $TARGET_LIB/
cp libnvidia-glcore.so.550.163.01 $TARGET_LIB/
cp libnvidia-glsi.so.550.163.01 $TARGET_LIB/

# 3. 进入环境目录建立软链接
cd $TARGET_LIB
ln -sf libEGL_nvidia.so.550.163.01 libEGL_nvidia.so.0
ln -sf libEGL_nvidia.so.550.163.01 libEGL_nvidia.so
```

### 第三步：配置 GLVND 供应商文件
GLVND（OpenGL Vendor-Neutral Dispatcher）需要一个 JSON 配置文件来识别并加载 NVIDIA 的 EGL 驱动。

```bash
# 1. 创建配置目录
mkdir -p ~/.config/glvnd/egl_vendor.d/

# 2. 写入供应商配置文件
# 注意：library_path 指向我们刚刚在 TARGET_LIB 中建立的软链接名
cat <<EOF > ~/.config/glvnd/egl_vendor.d/10_nvidia.json
{
    "file_format_version" : "1.0.0",
    "ICD" : {
        "library_path" : "libEGL_nvidia.so.0"
    }
}
EOF
```

### 第四步：设置环境变量
在运行测试脚本前，确保系统优先查找 Conda 环境下的库文件。

```bash
# 在终端执行或加入 .bashrc
export LD_LIBRARY_PATH=/inspire/ssd/project/robot3d/hudongnan-253108020044/miniconda3/envs/habitat/lib:$LD_LIBRARY_PATH
```

---

### 💡 验证解决情况
完成上述步骤后，再次运行你的评估脚本：
```bash
bash /inspire/ssd/project/robot3d/hudongnan-253108020044/InternNav/tests/test_eval.sh
```
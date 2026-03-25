import magnum.platform.egl as egl
from magnum.platform.egl import WindowlessApplication

# 1. 尝试初始化 EGL 上下文
app = WindowlessApplication(WindowlessApplication.Configuration())
# 2. 获取并打印所有可用的 EGL 设备信息
display = egl.Context.current().display
print(f"Detected EGL Devices: {display}")
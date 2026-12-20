# Minimal 2D-only GL Compatibility Android release build profile for Fappy Bird.
# Copied into the Godot source root as `custom.py` by build_minimal_godot_android.bat.

# Size optimization & LTO
optimize = "size"
lto = "full"
debug_symbols = "no"
deprecated = "no"
disable_exceptions = "yes"
accesskit = "no"
brotli = "no"

# Rendering: OpenGL ES 3 (GL Compatibility) only; strip Vulkan + RenderingDevice
rendering_device = "no"
forward_plus_renderer = "no"
forward_mobile_renderer = "no"
vulkan = "no"
use_volk = "no"
opengl3 = "yes"
swappy = "yes"

# Strip unused engine subsystems (Fappy Bird uses only Node2D/Sprite2D/Camera2D/AudioStreamPlayer)
disable_3d = "yes"
disable_physics_2d = "yes"
disable_physics_3d = "yes"
disable_navigation_2d = "yes"
disable_navigation_3d = "yes"
disable_xr = "yes"
disable_advanced_gui = "yes"

# Disable every module by default so future Godot upgrades never pull in new bloat
modules_enabled_by_default = "no"

# Only modules required by Fappy Bird:
# - gdscript: game logic
# - text_server_fb: minimal fallback text server (required when text_server_adv is disabled)
# - webp: Godot 4.x lossless .ctex textures use WEBPVP8L internally
module_gdscript_enabled = "yes"
module_text_server_fb_enabled = "yes"
module_webp_enabled = "yes"

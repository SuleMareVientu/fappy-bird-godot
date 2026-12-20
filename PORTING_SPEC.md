# PORTING_SPEC.md — Fappy Bird (Unity 4.3.4f1 → Godot 4.8)

> **Zero-Eyeballing Contract:** Every single constant, coordinate, sprite offset, curve keyframe, color, timing, sorting order, audio setting, and state transition in this specification is traced directly to `./extracted/scripts/Assembly-CSharp/*.cs`, `./extracted/unity_project/ExportedProject/Assets/Scene.unity`, `./extracted/unity_project/ExportedProject/Assets/Sprite/*.asset`, `./extracted/unity_project/ExportedProject/ProjectSettings/*.asset`, and `./extracted/apk/AndroidManifest.xml`.

---

## 1. Engine, Build & App Metadata

| Property | Exact Value | Provenance |
| :--- | :--- | :--- |
| **Original Engine** | Unity `4.3.4f1` (Mono scripting backend) | `./extracted/apk/assets/bin/Data/mainData` header; `./extracted/apk/assets/bin/Data/Managed/` |
| **Native ABI (Original APK)** | `armeabi-v7a` only (`libmain.so`, `libmono.so`, `libunity.so`) | `Fappy Bird.apk` (`lib/armeabi-v7a/`) |
| **Android Package ID** | `com.SecretUndergroundHQ.FappyBird` | `./extracted/apk/AndroidManifest.xml:2` |
| **App Label** | `Fappy Bird` | `./extracted/unity_project/ExportedProject/ProjectSettings/ProjectSettings.asset:12` |
| **Orientation** | Portrait (`android:screenOrientation="portrait"`) | `./extracted/apk/AndroidManifest.xml:5` |
| **Status Bar** | Visible (`hide_status_bar = False`), `Theme.NoTitleBar` | `./extracted/apk/assets/bin/Data/settings.xml:5`, `AndroidManifest.xml:2` |
| **Scene Count** | 1 (`Assets/Scene.unity`) | `./extracted/unity_project/ExportedProject/Assets/Scene.unity` |
| **Color Space** | Gamma (`m_ActiveColorSpace: 0`) | `ProjectSettings/ProjectSettings.asset:21` |
| **Texture Filtering** | Point / Nearest-Neighbor (`m_FilterMode: 0`) on **all** game textures | `Assets/Texture2D/*.png.meta` & UnityPy audit |
| **Fixed Timestep** | `0.02` s (`50 Hz`), `Maximum Allowed Timestep = 0.33333334` s, `m_TimeScale = 1` | `ProjectSettings/TimeManager.asset:5-7` |
| **Physics2D Gravity** | `(0, -9.81)` (note: **zero** `Rigidbody2D` components exist in `Scene.unity`; Physics2D is only used for `Physics2D.OverlapPoint` UI hit-testing on 2 `BoxCollider2D` buttons) | `ProjectSettings/Physics2DSettings.asset:5`; `Scene.unity` |
| **Android Quality Level** | `Simple` (`m_CurrentQuality: 2`, `vSyncCount: 0`, `antiAliasing: 0`) | `ProjectSettings/QualitySettings.asset:6,40-57,125` |
| **Audio Volume** | `1.0` | `ProjectSettings/AudioManager.asset:5` |
| **Legacy Third-Party Services** | `AdServices` (`AdMobPlugin`), `Flurry` (`FlurryAgent`), `GooglePlayServices` (online GPGS leaderboard/achievements) | Excluded/no-op stubs for network/ad SDKs; **local high score persistence** (`GooglePlayServices.mHighScore`, `PlayerPrefs["HighScore"]`) preserved verbatim via Godot `ConfigFile` (`user://save.cfg`). |

---

## 2. Explicit Unity-to-Godot 4.8 Conversion Math

### 2.1 Pixels Per Unit (PPU) & World Coordinates
Every one of the 112 `Sprite` assets in `./extracted/unity_project/ExportedProject/Assets/Sprite/*.asset` has:
$$\text{PPU} = m\_\text{PixelsToUnits} = 1.0$$

Therefore, **1 Unity world unit = 1 pixel**. Converting Unity's right-handed **Y-up** coordinates to Godot 4.8's **Y-down** 2D pixel coordinates:
$$x_{\text{Godot}} = x_{\text{Unity}}, \qquad y_{\text{Godot}} = -y_{\text{Unity}}$$

### 2.2 Rotation Conversion
Unity's `Quaternion.AngleAxis(deg, Vector3.forward)` (and `Quaternion.Euler(0, 0, deg)`) rotates **counter-clockwise** for positive angles in Y-up space. Under the Y-axis reflection ($y \mapsto -y$), the equivalent rotation in Godot Y-down (where positive `rotation_degrees` is clockwise) negates the angle:
$$\theta_{\text{Godot}} = -\theta_{\text{Unity}}$$

### 2.3 Sprite Pivot / Offset Conversion
Verified directly from every `Sprite.asset`'s `m_RD.vertices` mesh corners (`scratch/sprite_bounds.json`):
In Unity Y-up with $\text{PPU}=1$, a sprite of width $W$, height $H$, and serialized `m_Offset = (ox, oy)` places its quad centered at $(-ox, -oy)$ in Unity local coordinates (i.e., $x \in [-ox - W/2, -ox + W/2]$, $y_{\text{up}} \in [-oy - H/2, -oy + H/2]$).
Reflecting $y_{\text{up}} \mapsto -y_{\text{down}}$ for Godot `Sprite2D` (`centered = true`):
$$\texttt{Sprite2D.offset} = (-ox,\; +oy)$$

| Sprite Group | Size ($W \times H$) | Unity `m_Offset` | Unity Mesh Bounds $[x_{\min}, x_{\max}] \times [y_{\min}, y_{\max}]$ | Godot `Sprite2D.offset` | Provenance |
| :--- | :---: | :---: | :---: | :---: | :--- |
| All default sprites | various | `(0, 0)` | `[-W/2, W/2] x [-H/2, H/2]` | `(0, 0)` | `Assets/Sprite/*.asset` |
| `Computer`, `Computer_0` | `29 x 32` | `(0, -16)` | `[-14.5, 14.5] x [0, 32]` | `(0, -16)` | `Assets/Sprite/Computer*.asset` |
| `Keyboard*` (4 variants) | `28 x 8` | `(0, -4)` | `[-14, 14] x [0, 8]` | `(0, -4)` | `Assets/Sprite/Keyboard*.asset` |
| `Large2_0,2..9` | `12 x 17` | `(-6, 0)` | `[0, 12] x [-8.5, 8.5]` | `(+6, 0)` | `Assets/Sprite/Large2_*.asset` |
| `Large2_1` | `8 x 17` | `(-4, 0)` | `[0, 8] x [-8.5, 8.5]` | `(+4, 0)` | `Assets/Sprite/Large2_1.asset` |
| `Left Arm*` (4 variants) | `16 x 22` | `(-8, -11)` | `[0, 16] x [0, 22]` | `(+8, -11)` | `Assets/Sprite/Left Arm*.asset` |
| `Mum_0` (peeking sprite) | `37 x 46` | `(0, -19)` | `[-18.5, 18.5] x [-4, 42]` | `(0, -19)` | `Assets/Sprite/Mum_0.asset` |
| `Right Arm*` (4 variants) | `10 x 11` | `(-2.5, 3.8500004)` | `[-2.5, 7.5] x [-9.35, 1.65]` | `(+2.5, +3.8500004)` | `Assets/Sprite/Right Arm*.asset` |
| `Sweat01*` (4 variants) | `3 x 4` | `(0, 2)` | `[-1.5, 1.5] x [-4, 0]` | `(0, +2)` | `Assets/Sprite/Sweat01*.asset` |
| `Sweat02*` (4 variants) | `3 x 6` | `(0, 3)` | `[-1.5, 1.5] x [-6, 0]` | `(0, +3)` | `Assets/Sprite/Sweat02*.asset` |
| `Sweat03*` (4 variants) | `5 x 9` | `(0, 4.5)` | `[-2.5, 2.5] x [-9, 0]` | `(0, +4.5)` | `Assets/Sprite/Sweat03*.asset` |
| `Sweat04*` (4 variants) | `7 x 11` | `(0, 5.5)` | `[-3.5, 3.5] x [-11, 0]` | `(0, +5.5)` | `Assets/Sprite/Sweat04*.asset` |
| `Sweat05*` (4 variants) | `9 x 14` | `(0, 7)` | `[-4.5, 4.5] x [-14, 0]` | `(0, +7)` | `Assets/Sprite/Sweat05*.asset` |

### 2.4 Camera Framing & Aspect-Ratio Scaling (Exact Unity Orthographic Behavior)
- **Source (`Scene.unity` `Main Camera (&160)`):**
  - `position = (0, 0, -10)`
  - `orthographic = 1`
  - `orthographic size = 69` → Visible vertical world span is **strictly** $2 \times 69 = 138$ units (`y_Unity ∈ [-69, +69]`, `y_Godot ∈ [-69, +69]`).
  - `m_BackGroundColor = rgba(1, 1, 1, 0.019607844)` (clear color white `#ffffff`).
  - `m_NormalizedViewPortRect = (0, 0, 1, 1)`.
- **Unity Orthographic Horizontal Span on Any Screen Aspect $A = W_{\text{screen}} / H_{\text{screen}}$:**
  $$W_{\text{visible}} = 2 \cdot S \cdot A = 138 \cdot A$$
  - On a `9:16` portrait screen ($A = 0.5625$): $W_{\text{visible}} = 77.625$ px, $H_{\text{visible}} = 138$ px.
  - On a `1080×2280` Pixel 4 screen ($A = 1080/2280 = 0.473684$): $W_{\text{visible}} = 65.368$ px, $H_{\text{visible}} = 138$ px (or with status/nav bars subtracting height, $A = 1080 / H_{\text{content}}$).
  - Note: All room art (`Background` `112×70`, `Wall` `122×119`, `Desk` `118×36`, `Title` `99×142`) was authored wider than `78` px specifically so Unity's fixed-height orthographic camera fills wider/taller portrait aspect ratios cleanly without black bars!
- **Godot 4.8 Exact Equivalent:**
  - Base viewport height = `138` (with base width `78` for `9:16` desktop preview; `window_width_override = 468`, `window_height_override = 828` i.e. exact $6\times$ integer scale on desktop).
  - `display/window/stretch/mode = "canvas_items"`
  - `display/window/stretch/aspect = "keep_height"` — **CRITICAL:** In Godot 4.x, `aspect = "keep_height"` locks vertical logical height to `138` and adjusts visible horizontal logical width to $138 \cdot (W_{\text{screen}} / H_{\text{screen}})$, which is **mathematically 100% identical** to Unity's `Camera.orthographicSize = 69` on EVERY aspect ratio (desktop AND Android)!
  - `Camera2D` placed at `(0, 0)` with `zoom = Vector2(1, 1)` so `(0, 0)` is dead-center of the viewport just like Unity's `Main Camera` at `(0, 0, -10)`!
  - `rendering/textures/canvas_textures/default_texture_filter = 0` (`Nearest`) so every pixel-art sprite stays razor-sharp matching Unity `FilterMode = Point`.

### 2.5 Unity `AnimationCurve.Evaluate(t)` & `Gradient.Evaluate(t)` Formulas
- **WrapMode:** All 27 curves in `Scene.unity` have `m_PreInfinity = 2`, `m_PostInfinity = 2` (`ClampForever`).
- **Step/Constant Tangents:** If `key[i].outSlope` is `±Infinity` or `key[i+1].inSlope` is `±Infinity`, `Evaluate(t)` returns `key[i].value` for all $t \in [t_i, t_{i+1})$ and `key[i+1].value` at $t = t_{i+1}$.
- **Cubic Hermite Segment:** For finite slopes on $[t_0, t_1]$ with $\Delta t = t_1 - t_0$, $u = (t - t_0)/\Delta t$, $m_0 = \text{outSlope}_0 \cdot \Delta t$, $m_1 = \text{inSlope}_1 \cdot \Delta t$:
  $$v(t) = (2u^3 - 3u^2 + 1)v_0 + (u^3 - 2u^2 + u)m_0 + (-2u^3 + 3u^2)v_1 + (u^3 - u^2)m_1$$
- **Unity `Gradient.Evaluate(t)`:** Linearly interpolates RGB across `m_NumColorKeys` color keys (`ctime[k] / 65535.0`) and alpha independently across `m_NumAlphaKeys` alpha keys (`atime[k] / 65535.0`, alpha byte `(key[k].rgba >> 24) & 0xFF`).
- **Unity `AudioSource.volume` → Godot `AudioStreamPlayer.volume_db`:** `linear_to_db(volume)` (with `-80.0` dB when `volume <= 0.0`). `AudioSource.pitch` maps 1:1 to `AudioStreamPlayer.pitch_scale`.

---

## 3. Exact Scene Hierarchy, Transforms & Draw Order

Sorting Layers from `ProjectSettings/TagManager.asset`: `0 = Default`, `1 = Score`, `2 = UI`. All `m_SortingOrder = 0`.
Godot `z_index` (with `z_as_relative = false`): `z_index = sorting_layer * 1000 - int(world_z)`.

| # | Unity Hierarchy Path | Active Initially | Unity Local Pos `(x, y, z)` | Unity World Pos `(x, y, z)` | Godot Local Pos `(x, y)` | `z_index` | Sprite / Component Notes |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| 0 | `Background` | 1 | `(0, 1, 100)` | `(0, 1, 100)` | `(0, -1)` | `-100` | DynamicSprite: `BackgroundSprite` |
| 1 | `Background/Wall` | 1 | `(0, 43.5, -10)` | `(0, 44.5, 90)` | `(0, -43.5)` | `-90` | DynamicSprite: `WallSprite` |
| 2 | `Background/Wall/MumAnchor` | 1 | `(19.5, -52, 5)` | `(19.5, -7.5, 95)` | `(19.5, 52)` | — | Parent anchor for Mum |
| 3 | `Background/Wall/MumAnchor/Mum` | 1 | `(-30, -2.5, 0)` → `(0, 0, 0)` on `StartOff()` | `(19.5, -7.5, 95)` at runtime | `(0, 0)` at runtime | `-95` | `Mum_0.asset`, `AudioSource(Angry.wav)` |
| 4 | `Background/Undies` | 1 | `(-36, -22.5, -10)` | `(-36, -21.5, 90)` | `(-36, 22.5)` | `-90` | DynamicSprite: `UndiesSprite` |
| 5 | `Background/Couch` | 1 | `(28, -5, -15)` | `(28, -4, 85)` | `(28, 5)` | `-85` | DynamicSprite: `CouchSprite` |
| 6 | `Background/MumAngry` | 1 → 0 on `StartOff()` | `(-7.5, -1, -20)` | `(-7.5, 0, 80)` | `(-7.5, 1)` | `-80` | `MumAngry.asset` (hidden until `Mum.SetAngry()`) |
| 7 | `Background/Fappy` | 1 | `(20, -25, -60)` | `(20, -24, 40)` | `(20, 25)` | — | `Fappy.cs`, `SqueekAudio`, `OnBeatAudio`, `SuccessAudio` |
| 8 | `Background/Fappy/FappyBody` | 1 | `(0, 0, 0)` | `(20, -24, 40)` | `(0, 0)` | `-40` | DynamicSprite: `ShiftySprite` initially; sinks in `UpdateSuccess()` |
| 9 | `Background/Fappy/FappyBody/Sweat` | 1 | `(6.5, 10, -5)` | `(26.5, -14, 35)` | `(6.5, -10)` | `-35` | `Sweat.cs` + DynamicSprite (disabled when `mExcitement <= eps`) |
| 10 | `Background/Fappy/FappyBody/GlassesAnchor` | 1 | `(0, 6, -10)` | `(20, -18, 30)` | `(0, -6)` | — | Parent of `DealWithItGlasses` |
| 11 | `Background/Fappy/FappyBody/GlassesAnchor/DealWithItGlasses` | **0** | `(0, 0, 0)` | `(20, -18, 30)` | `(0, 0)` | `-30` | Inactive in scene (unused Easter egg / never activated in code) |
| 12 | `Background/Fappy/FappyBody/Right Arm Anchor` | 1 | `(-9.5, -4.5, -10)` | `(10.5, -28.5, 30)` | `(-9.5, 4.5)` | — | Pivot anchor for stroking arm |
| 13 | `Background/Fappy/FappyBody/Right Arm Anchor/Right Arm` | 1 | `(0, 0, 0)` | `(10.5, -28.5, 30)` | `(0, 0)` | `-30` | DynamicSprite: `RightArmSprite` |
| 14 | `Background/Fappy/Left Arm Anchor` | 1 | `(-2, -27, -20)` | `(18, -51, 20)` | `(-2, 27)` | — | Anchor for left arm |
| 15 | `Background/Fappy/Left Arm Anchor/LeftArm` | 1 | `(0, 0, 0)` | `(18, -51, 20)` | `(0, 0)` | `-20` | DynamicSprite: `LeftArmSprite` |
| 16 | `Background/DeskAnchor` | 1 | `(0, -53, -75)` | `(0, -52, 25)` | `(0, 53)` | — | Anchor for desk |
| 17 | `Background/DeskAnchor/Desk` | 1 | `(0.4930439, 0, 0)` → `(0, 0, 0)` on first `Jiggle.Update()` | `(0, -52, 25)` at runtime | `(0, 0)` at runtime | `-25` | `Jiggle`, `AudioSource(WoodPlasticRubble7.wav)`, DynamicSprite: `DeskSprite` |
| 18 | `Background/DeskAnchor/Desk/KeyboardAnchor` | 1 | `(9, 8, -1)` | `(9, -44, 24)` | `(9, -8)` | — | Anchor for keyboard |
| 19 | `Background/DeskAnchor/Desk/KeyboardAnchor/Keyboard` | 1 | `(0, 0, 0)` | `(9, -44, 24)` | `(0, 0)` | `-24` | `Jiggle`, DynamicSprite: `KeyBoardSprite` |
| 20 | `Background/DeskAnchor/Desk/ComputerAnchor` | 1 | `(-15.5, 5, -2)` | `(-15.5, -47, 23)` | `(-15.5, -5)` | — | Anchor for computer |
| 21 | `Background/DeskAnchor/Desk/ComputerAnchor/Computer` | 1 | `(0, 0, 0)` | `(-15.5, -47, 23)` | `(0, 0)` | `-23` | `Jiggle`, DynamicSprite: `ComputerSprite` |
| 22 | `Background/DeskAnchor/Desk/Cord` | 1 | `(-42, 6.5, -3)` | `(-42, -45.5, 22)` | `(-42, -6.5)` | `-22` | DynamicSprite: `CordSprite` |
| 23 | `UI/UI_Title` | 0 → 1 on `UI.Start()` | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0)` | — | `TitleUI.cs` (`MaxDuration = 5`) |
| 24 | `UI/UI_Title/Title` | 1 | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0)` | `0` | `Title.asset` (`99×142`) |
| 25 | `UI/UI_Instructions` | 1 → 0 on `UI.Start()` | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0)` | — | Shown after Title |
| 26 | `UI/UI_Instructions/Hand` | 1 | `(0, -54, 0)` | `(0, -54, 0)` | `(0, 54)` | `0` | DynamicSprite: `ClickyHandAnimatedSprite` |
| 27 | `UI/UI_InGame` | 0 | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0)` | — | Active during gameplay |
| 28 | `UI/UI_InGame/Score` | 1 | `(0, 56, 0)` | `(0, 56, 0)` | `(0, -56)` | `1000` | `Score.cs`: `Large2_0..9`, `SpaceWidth=1`, `Alignment=Center` |
| 29 | `UI/UI_InGame/SpeedHint` | 1 | `(0, -2, 0)` | `(0, -2, 0)` | `(0, 2)` | `2000` | `SpeedHint.cs`: `Slower` / `Faster` |
| 30 | `UI/UI_Busted` | 0 | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0)` | — | `BustedUI.cs` (`SlideOn` curve) |
| 31 | `UI/UI_Busted/Busted` | 1 | `(0, 40, 0)` | `(0, 40, 0)` | `(0, -40)` | `0` | `BustedMessage.cs` (10 weighted sprites) |
| 32 | `UI/UI_GameOver` | 0 | `(0, 0, 0)` | `(0, 0, 0)` | `(0, 0)` | — | `GameOverUI.cs` (`SlideOn` curve, `UILayerMask = 1 << 30`) |
| 33 | `UI/UI_GameOver/ScoreBox` | 1 | `(0, -14, 10)` | `(0, -14, 10)` | `(0, 14)` | `-10` | `ScoreBox.asset` (`75×74`) |
| 34 | `UI/UI_GameOver/ScoreBox/Score` | 1 | `(15, 25.5, -1)` | `(15, 11.5, 9)` | `(15, -25.5)` | `-9` | `Score.asset` (`41×13`) |
| 35 | `UI/UI_GameOver/ScoreBox/CurrentScore` | 1 | `(33.5, 14.5, -10)` | `(33.5, 0.5, 0)` | `(33.5, -14.5)` | `1000` | `Score.cs`: `Tiny_0..9`, `SpaceWidth=1`, `Alignment=Right` |
| 36 | `UI/UI_GameOver/ScoreBox/Best` | 1 | `(19, 3.5, -10)` | `(19, -10.5, 0)` | `(19, -3.5)` | `0` | `Best.asset` (`33×13`) |
| 37 | `UI/UI_GameOver/ScoreBox/BestScore` | 1 | `(33.5, -7.5, -10)` | `(33.5, -21.5, 0)` | `(33.5, 7.5)` | `1000` | `Score.cs`: `Tiny_0..9`, `SpaceWidth=1`, `Alignment=Right` |
| 38 | `UI/UI_GameOver/ScoreBox/TissueBox` | 1 | `(-20.5, 10.000002, -10)` | `(-20.5, -4, 0)` | `(-20.5, -10.000002)` | `0` | `TissueBox.cs` (`EmptyThreshold=10`) |
| 39 | `UI/UI_GameOver/ScoreBox/ResetButton` | 1 | `(-18, -23, -1)` | `(-18, -37, 9)` | `(-18, 23)` | `-9` | `BoxCollider2D(35×22, center=(0,0))`, `UIButton(TouchOffset=(0,-1,0))` → Godot `(0, +1)` |
| 40 | `UI/UI_GameOver/ScoreBox/HighScoreButon` | 1 | `(18, -23, -1)` | `(18, -37, 9)` | `(18, 23)` | `-9` | `BoxCollider2D(35×22, center=(0,0))`, `UIButton(TouchOffset=(0,-1,0))` → Godot `(0, +1)` |

---

## 4. Complete Gameplay Parameters & Curve Provenance

### 4.1 `Fappy` (`Fappy.cs`, `Scene.unity &454`)
- **States:** `Idle` → `Wait` → `Running` → (`Success` → `Wait` | `Busted` → `Reset`).
- **Constants:**
  - `StrokeOffset = (0, 1, 0)` (Godot `(0, -1)`)
  - `SuccessDuration = 2.0` s (`Scene.unity &454`)
  - `BustedDuration = 3.0` s (`Scene.unity &454`)
  - `SqueakThreshold = 0.0`
  - `BeatAudio = null` (note: `OnBeatAudio` GameObject exists with `8bit_coin_get.wav`, but `Fappy.BeatAudio` Inspector field is `{null}` in `Scene.unity &454`, so `8bit_coin_get.wav` never plays at runtime!)
  - `SpriteSets` probabilities (selected on `StartWaitFirstRound()` only; reverted to `DaySet` on `StartBusted()`):
    - `DaySet`: `0.75` (75%)
    - `NightSet`: `0.25` (25%)
- **Curves (`Scene.unity &454`):**
  - `StrokeTranslation`: `(0, 0, 4.4857874, 4.4857874)`, `(0.5, 1, 0, 0)`, `(1, 0, -4.20168, -4.20168)`
  - `StrokeRotation` (degrees, negate in Godot): `(0, 0, -30, 63.342903)`, `(0.5, 15, 0, 0)`, `(1, 0, -68.19109, -68.19109)`
  - `SuccessSink` (Unity local Y, negate in Godot): `(0, 0.5, 0, 0)`, `(0.5, -1, 0, 0)`
  - `SqueakExcitementVolume`: `(0, 0.5, 0, 0)`, `(1, 1, 0, 0)`
  - `SqueakExcitementPitch`: `(0, 0.9, 0, 0)`, `(1, 1.1, 0.31808192, 0.31808192)`
  - `BeatOnBeatVolume`: `(0, 0, 0, 0)`, `(0.75, 0, 0, 0)`, `(1, 1, 0, 0)`
- **Balance Sets (`FappyLevel0Balance &580` when `Score == 0`, `FappyNormalBalance &440` when `Score > 0`):**
  - `BaseStrokeScore = 0.1`, `DecayRate = 0.1` (both sets)
  - `StrokePeriod`:
    - Level0: `(0, 0.39999998, 0, 0)`, `(1, 0.19999999, -0.06648059, -0.06648059)`
    - Normal: `(0, 0.39999998, 0, 0)`, `(1, 0.14999999, -0.73768383, -0.73768383)`
  - `StrokeMagnitudeExcitementMultiplier` (both): `(0, 0.5, 0, 0)`, `(1, 1.5, 1.9076226, 1.9076226)`
  - `ErrorExcitementMultiplier`:
    - Level0: `(0, 1.003598, 0, 0)`, `(1, 2, 2.4803069, 2.4803069)`
    - Normal: `(0, 1.003598, 0, 0)`, `(1, 1.9, 1.4999893, 1.4999893)`
  - `ScoreExcitementMultiplier` (both): `(0, 1, 0, 0)`, `(1, 0.14999998, -2.6194246, -2.6194246)`
  - `ScoreBeatMultiplier`:
    - Level0: `(-0.25, 0.1, 0, 0)`, `(-0.099999994, 1, 0, 0)`, `(0.099999994, 1, 0, 0)`, `(0.25, 0.1, 0, 0)`
    - Normal: `(-0.19999999, 0.099999994, 0, 0)`, `(-0.074999996, 1, 0, 0)`, `(0.074999996, 1, 0, 0)`, `(0.19999999, 0.099999994, 0, 0)`
  - `ExcitementDecayMultiplier` (both): `(0, 0.25, 0.49292225, 0.49292225)`, `(1, 1, 0, 0)`
  - `TimeDecayMultiplier` (both): `(0, 0.2, 0, 0)`, `(1, 1, 2.0290267, 2.0290267)`

### 4.2 `Mum` (`Mum.cs`, `Scene.unity &527`)
- **Constants:** `PeekOffset = (-20, 0, 0)` (Godot `(-20, 0)`), `RotationAngle = 15.0` deg (Godot `-15.0` deg).
- **Motion Curves:**
  - `Peek`: `(0, 0, 0, 0)`, `(0.25, 0.29999998, 1.1214583, 1.1214583)`, `(0.72999996, 0.79999995, 1.339204, 1.339204)`, `(1, 1, 0.11440584, 0.11440584)`
  - `Reset`: `(0, 1, 0, 0)`, `(1, -0.004999995, -2.130826, -2.130826)`
- **`MumLevel0Balance (&547)` (`Fappy.Score == 0`):**
  - `MinWait`: `(0, 30, 0, 0)`, `(0.29999998, 30, 0, 0)`, `(0.5, 0, -12.5583725, -12.5583725)`
  - `MaxWait`: `(0, 60, 0, 0)`, `(0.39999998, 60, 0, 0)`, `(0.55, -0.12835285, -32.108273, -32.108273)`
  - `PeekDuration`: `(0, 0.9, 0, 0)`, `(1, 0.9, 0, 0)`
  - `PeekThreshold = 0.73`, `StareDuration`: `(0, 0.5)`–`(1, 0.5)`, `ResetDuration`: `(0, 1)`–`(1, 1)`, `ResetThreshold = 0.735`, `MaxPeekCount = 1`.
- **`MumNormalBalance (&507)` (`Fappy.Score > 0`):**
  - `MinWait`: `(0, 2, 0, 0)`, `(0.59999996, 0.5, 0, 0)`, `(1, 0.5, 0, 0)`
  - `MaxWait`: `(0, 4, 0, 0)`, `(0.59999996, 1.5, 0, 0)`, `(1, 1.5, 0, 0)`
  - `PeekDuration`: `(0, 0.5, 0, 0)`, `(1, 0.19999999, 0, 0)`
  - `PeekThreshold = 0.73`, `StareDuration`: `(0, 0.35, 0, 0)`–`(1, 0.59999996, 0, 0)`, `ResetDuration`: `(0, 1, 0, 0)`–`(1, 0.55, 0, 0)`, `ResetThreshold = 0.735`, `MaxPeekCount = -1`.

### 4.3 `Jiggle` (`Jiggle.cs`, 3 instances)
All 3 share `JiggleBeatMulitplier`: `(0,0),(0.5,0),(1,1)` (all slopes 0) and `JiggleExcitementMulitplier`: `(0,0.5,0,0),(1,1,0.17956623,0.17956623)`:
- **Desk (`&432`):** `Offset=(0,1,0)`, `Rotation=(0,0,0)`, `AudioTriggerPoint=0.25` (`WoodPlasticRubble7.wav`, `volume = num*num2*0.25`), `JiggleShape`: `(0,0,0,0)`, `(0.25,0,0,4.063255)`, `(0.35,1,0,0)`, `(0.45,-0.099999994,0,0)`, `(0.5,0,0,0)`, `(1.4,0,0,0)`.
- **Computer (`&449`):** `Offset=(0,1,0)`, `Rotation=(0,0,4)` (Godot `-4°`), `AudioTriggerPoint=0`, `JiggleShape`: `(0,0,0,0)`, `(0.35,0,0,4.063255)`, `(0.53,1,0,0)`, `(0.7499999,-0.099999994,0,0)`, `(0.79999995,0,0,0)`, `(1.5,0,0,0)`.
- **Keyboard (`&517`):** `Offset=(0,1,0)`, `Rotation=(0,0,-4)` (Godot `+4°`), `AudioTriggerPoint=0`, `JiggleShape`: `(0,0,0,0)`, `(0.39999998,0,0,4.063255)`, `(0.49999997,1,0,0)`, `(0.59999996,-0.049999997,0,0)`, `(0.65,0,0,0)`, `(1.55,0,0,0)`.

### 4.4 `Sweat` (`Sweat.cs`, `Scene.unity &549`)
- `ScaleSpeed = 1.0`.
- 5 states:
  1. `Sweat01`: `UpperLimit = 0.2`, `UppserLimitScale = 1.5`
  2. `Sweat02`: `UpperLimit = 0.4`, `UppserLimitScale = 1.5`
  3. `Sweat03`: `UpperLimit = 0.6`, `UppserLimitScale = 1.2222222`
  4. `Sweat04`: `UpperLimit = 0.8`, `UppserLimitScale = 1.2727273`
  5. `Sweat05`: `UpperLimit = 1.0`, `UppserLimitScale = 1.2727273`

### 4.5 `SpeedHint` (`SpeedHint.cs`, `Scene.unity &465`)
- Active only when `Fappy.Running && Fappy.Score == 0 && !Mum.Peeking && HighScore < 2`.
- `SlowErrorThreshold = 0.05`, `FastErrorThreshold = -0.05`, `SlowErrorCountThreshold = 10` (`>` 10 → 11 strokes), `FastErrorCountThreshold = 4` (`>` 4 → 5 strokes).
- Note exact sign in `Fappy.cs:243`: `mLastRawError = mStrokeDuration - num` (`> 0` when tapped **too fast**, `< 0` when tapped **too slow**! So `SlowSprite = Slower.png` shows when tapping too fast, and `FastSprite = Faster.png` shows when tapping too slow!).
- `SlowGadient`: `#338af7` (`t ∈ [0, 0.4999]`) → `#fefefe` (`t ∈ [0.5001, 1.0]`), alpha `1.0` throughout (`m_NumAlphaKeys = 2`, both `255`).
- `FastGadient`: `#feba33` (`t ∈ [0, 0.4999]`) → `#fefefe` (`t ∈ [0.5001, 1.0]`), alpha `1.0` throughout.
- Pulse period = `Fappy.StrokeDuration * 2.0`.

### 4.6 `Score` (`Score.cs`, 3 instances)
- Clamped to `MaxScore = 99999`. `SpaceWidth = 1`.
- Exact layout math (`Score.cs:54-97`):
  - Places digit $j$ at `x_j = cursor`, advances `cursor += width(digit[j]) + (SpaceWidth if j < len-1)`.
  - `Alignment.Center` (InGame `Large2_*`, which have left-aligned pivot `offset=(+W/2, 0)`): `num4 = -totalWidth * 0.5`, `num5 = 0.0` → final `x_k = cursor_k - totalWidth * 0.5`.
  - `Alignment.Right` (GameOver `CurrentScore` & `BestScore`, using center-aligned `Tiny_*` `offset=(0, 0)`): `num4 = -totalWidth`, `num5 = 0.5` → final `x_k = cursor_k - totalWidth + width_k * 0.5`.

### 4.7 UI Animation Curves, Sprite Drivers & Weighted Messages
- **`TitleUI (&523)`:** `MaxDuration = 5.0` s; tap+release dismisses early (`TitleUI.cs:24-40`).
- **`BustedUI.SlideOn (&458)`:** `(0.099999994, 70, 0, 0)`, `(0.104700394, 69.912544, -37.04071, -37.04071)`, `(0.39999998, -15, 0, 0)`, `(0.59999996, 10, 0, 0)`, `(0.7, -5, 0, 0)`, `(0.75, 1, 0, 0)`, `(0.79999995, 0, 0, 0)`. (Negate Y in Godot!)
- **`BustedMessage (&469)` weighted sprites (total weight = `4.70`):**
  `Busted (1.0)`, `Caught (1.0)`, `Denied (0.25)`, `Failed (1.0)`, `Mum (0.1)`, `Nope (0.25)`, `Rumbled (0.25)`, `Shamed (0.1)`, `Snapped (0.1)`, `Spotted (0.5)`.
- **`GameOverUI.SlideOn (&577)`:** `(0, -100, 276.38977, 276.38977)`, `(0.34999996, 2, 4.262924, 4.262924)`, `(0.39999998, 0, 0, 0)`. (Negate Y in Godot!)
- **`TissueBox (&447)`:** `Score == 0` → `TissueClosed`; `1..9` → `TissueOpen`; `>= 10` (`EmptyThreshold`) → `TissueEmpty`.
- **`ShiftyAnimationDriver (&552)`:** `NumSprites = 2`, period `4.0` s: `[0, 2.25) → 0 (Normal)`, `[2.25, 3.1000001) → 1 (Shifty)`, `[3.1000001, 3.6000001) → 0 (Normal)`, `[3.6000001, 4.0] → 1 (Shifty)` (all transitions `inSlope = Infinity`).
- **`ClickyHandAnimationDriver (&483)`:** `NumSprites = 2`, period `0.8` s: `[0, 0.59999996) → 0 (Hand)`, `[0.59999996, 0.8] → 1 (HandClick)` (`inSlope = Infinity`).
- **`AnimDriverFlicker (&548)` (NightSet only):** `NumFrames = 3` (`0=Off, 1=Blue, 2=Pink`). When `!Fappy.Running`, locked to index `1` (`Blue`). When `Fappy.Running`, swaps to a different frame after `lerp(MinFlicker(excitement), MaxFlicker(excitement), rand01)`:
  - `MinFlickerExcitement`: `(0, 0.55, 0, 0)`, `(1, 0.29999998, 0, 0)`
  - `MaxFlickerExcitement`: `(0, 0.45, 0, 0)`, `(1, 0.099999964, 0, 0)`

### 4.8 DaySet vs NightSet Texture Mapping (Verified from `Scene.unity` + `sprite_bounds.json`)

| Logical Sprite Name | `DaySet` Texture | `NightSet` Texture(s) (`[Off, Blue, Pink]` if flickered) |
| :--- | :--- | :--- |
| `BackgroundSprite` | `Background.png` | `Background_0.png` |
| `WallSprite` | `Wall_0.png` | `Wall.png` |
| `CouchSprite` | `Couch_0.png` | `Couch.png` |
| `ComputerSprite` | `Computer_0.png` | `Computer.png` |
| `CordSprite` | `Cord_0.png` | `Cord.png` |
| `UndiesSprite` | `Undies_0.png` | `Undies.png` |
| `ClickyHandAnimatedSprite` | `[Hand.png, HandClick_0.png]` | `[Hand_0.png, HandClick.png]` |
| `DeskSprite` | `Desk.png` | `[Desk Off.png, Desk Blue Blue.png, Desk Pink.png]` |
| `KeyBoardSprite` | `Keyboard.png` | `[Keyboard Off.png, Keyboard Blue.png, Keyboard Pink.png]` |
| `FappyNormalSprite` | `Fappy.png` | `[Fappy Off.png, Fappy Blue.png, Fappy Pink.png]` |
| `FappyShiftySprite` | `FappyShiftyEyes.png` | `[FappyShiftyEyes Off.png, FappyShiftyEyes Blue.png, FappyShiftyEyes Pink.png]` |
| `FappySuccessSprite` | `FappySuccess.png` | `[FappySuccess Off.png, FappySuccess Blue.png, FappySuccess Pink.png]` |
| `FappyBustedSprite` | `FappyBusted.png` | `FappyBusted.png` |
| `LeftArmSprite` | `Left Arm.png` | `[Left Arm Off.png, Left Arm Blue.png, Left Arm Pink.png]` |
| `RightArmSprite` | `Right Arm.png` | `[Right Arm Off.png, Right Arm Blue.png, Right Arm Pink.png]` |
| `Sweat01..05Sprite` | `Sweat01..05.png` | `[Sweat01..05 Off.png, Sweat01..05 Blue.png, Sweat01..05 Pink.png]` |

---

## 5. Gap & Default Verification Notes
- **Zero `[UNVERIFIED]` gameplay parameters.** Every single coordinate, curve keyframe, slope, probability, sprite offset, sorting layer, color, audio clip, and threshold was directly extracted from `./extracted/`.
- **Implicit Unity 4.3.4f1 defaults verified:**
  - `SpriteRenderer.color = (1, 1, 1, 1)` (verified in every `SpriteRenderer` block in `Scene.unity`).
  - `AudioSource.volume = 1.0`, `pitch = 1.0`, `playOnAwake = false`, `loop = false` (verified in all 5 `AudioSource` blocks in `Scene.unity`).
  - `Input.GetMouseButtonDown(0)` & `TouchPhase.Began` trigger strokes; desktop port additionally supports `Space` / `Enter` as convenience input only on keyboard without altering mouse/touch behavior.
- **Intentional modern-Android improvements applied on top of the faithful port:**
  - **Defunct GPGS button removed:** Removed `HighScoreButton` (whose 2014 Google Play Games Services v1 leaderboard is defunct) and horizontally centered `RetryButton` on `ScoreBox` at `(0, 23)`.
  - **Edge-to-edge fullscreen for modern tall ratios:** Enabled `screen/immersive_mode=true`, `screen/edge_to_edge=true`, and `window/stretch/aspect="expand"`, and extended the 11 backdrop/wall/desk/cord/title sprites with compensating `Sprite2D.offset` values so all original gameplay pixels and hitboxes remain bit-for-bit identical while eliminating black bars and horizontal cropping on 19.5:9–21:9 screens.
  - **Android loudness compensation:** Added an Android-only Master bus chain (`AudioEffectAmplify +14 dB` → `AudioEffectCompressor -6 dB, 4:1` → `AudioEffectHardLimiter -0.3 dB`) with lossless 16-bit PCM WAV imports to match OEM/Dolby loudness leveling observed on the original 24 kHz Unity audio path.

---

## 6. Repository Layout

- `godot_project/` — Godot 4.8 project (`scenes/`, `scripts/`, `assets/`, `tests/`, `export_presets.cfg`).
- `original_apk/` — Original 2014 Unity Android APK (`Fappy Bird.apk`) preserved as reference.
- `custom_templates/android_release.apk` — Prebuilt stripped 2D-only Godot `4.8-stable` Android release template (`arm64-v8a` + `x86_64`, ~17.4 MB) so game changes can be exported without recompiling Godot.
- `signing/` — Open release signing keystore (`fappy_open_release.keystore`) and `keystore.env` used automatically by `export_android_apk.bat`.
- `build_scripts/godot_android_minimal.py` — SCons `custom.py` build profile (GL Compatibility only, 3D/physics/navigation/XR/Vulkan/unused modules stripped, Swappy Frame Pacing enabled).
- `export_android_apk.bat` — Exports a signed minimal Android release APK (`builds/fappy_bird_godot_release.apk`) in a few seconds using `custom_templates/android_release.apk`.
- `build_minimal_godot_android.bat` — Rebuilds `custom_templates/android_release.apk` from Godot source (for engine version upgrades or maintenance).

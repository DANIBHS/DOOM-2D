# DOOM 2D — HORDE MODE 🎮🔥

Un juego de shooter 2D top-down inspirado en DOOM clásico, con modo HORDA DE SUPERVIVENCIA. ¡Resiste 10/20/40 minutos contra oleadas infinitas de demonios!

## 🆕 **NUEVO EN VERSIÓN 2.0 - HORDE MODE**

### **Modo Horda:**
- **Nivel 1**: Sobrevive 10 minutos
- **Nivel 2**: Sobrevive 20 minutos  
- **Nivel 3**: Sobrevive 40 minutos (¡EXTREMO!)

### **Enemigos se generan constantemente:**
- Los enemigos aparecen desde los bordes del mapa
- La dificultad aumenta progresivamente
- Hasta 30 enemigos simultáneos en pantalla
- Más tiempo sobrevivas = más enemigos y más difíciles

### **Nuevas Armas:**
✨ **Chaingun** - Ametralladora rápida (10 disparos/seg)  
🚀 **Rocket Launcher** - Cohetes con daño explosivo  
⚡ **BFG 9000** - Arma definitiva con explosión masiva

### **Nuevos Enemigos:**
👹 **Baron of Hell** - Tanque con 300 HP y alto daño  
🔥 **Archvile** - ¡Puede resucitar enemigos muertos!

### **Sistema de Audio Completo:**
🎵 Música de fondo para menú y juego  
🔊 Efectos de sonido para todas las armas  
💥 Sonidos de explosiones y muerte de enemigos

---

## 🎮 **Características**

- **Vista top-down 2D** con sprites procedurales
- **5 tipos de enemigos** con IA mejorada
- **6 armas** con diferentes características
- **Modo HORDA** con generación procedural de enemigos
- **Sistema de audio completo** con música y efectos
- **Controles táctiles optimizados**
- **Efectos visuales mejorados**: explosiones, partículas
- **Sistema de colisiones con daño en área**

---

## 📋 **Requisitos Previos**

1. **Flutter SDK** (versión 3.0+)
   - Instalar desde: [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)
2. **Android Studio** (para emulador Android) o un dispositivo Android/iOS físico
3. **Git** (para clonar el proyecto)

---

## 🚀 **Instalación y Ejecución**

### **1. Solucionar errores de imports en VS Code:**

Si ves líneas rojas en los imports, ejecuta:

```bash
cd doom_2d
flutter clean
flutter pub get
```

Luego cierra y abre VS Code.

### **2. Agregar archivos de audio:**

El juego necesita archivos de audio. Crea la carpeta `assets/audio/` y agrega los siguientes archivos:

#### **Música (archivos MP3):**
- `menu_music.mp3` - Música del menú principal
- `game_music.mp3` - Música durante el juego
- `boss_music.mp3` - Música para momentos intensos (opcional)

#### **Efectos de sonido (archivos MP3 o WAV):**
- `shoot.mp3` - Pistola
- `shotgun.mp3` - Escopeta
- `chaingun.mp3` - Ametralladora
- `plasma.mp3` - Rifle de plasma
- `rocket.mp3` - Lanzacohetes
- `bfg.mp3` - BFG 9000
- `explosion.mp3` - Explosiones
- `enemy_hit.mp3` - Enemigo golpeado
- `enemy_death.mp3` - Enemigo muerto
- `player_hurt.mp3` - Jugador recibe daño
- `pickup.mp3` - Recoger item
- `door.mp3` - Abrir puerta
- `wave_complete.mp3` - Onda completada
- `level_complete.mp3` - Nivel completado
- `game_over.mp3` - Game Over

**📌 NOTA:** Si no tienes archivos de audio, el juego funcionará igual pero sin sonido. Puedes descargar efectos gratis de:
- [Freesound.org](https://freesound.org/)
- [OpenGameArt.org](https://opengameart.org/)
- [ZapSplat.com](https://www.zapsplat.com/)

Busca términos como: "8-bit shoot", "retro explosion", "doom sound effect"

### **3. Verificar estructura de carpetas:**

Tu proyecto debe verse así:

```
doom_2d/
├── assets/
│   └── audio/
│       ├── menu_music.mp3
│       ├── game_music.mp3
│       ├── shoot.mp3
│       └── ... (otros archivos)
├── lib/
│   ├── game/
│   ├── rendering/
│   ├── ui/
│   ├── utils/
│   └── main.dart
├── pubspec.yaml
└── README.md
```

### **4. Ejecutar el juego:**

```bash
# Verificar que Flutter esté configurado
flutter doctor

# Ejecutar en modo debug
flutter run

# O compilar APK para Android
flutter build apk --release
```

---

## 📱 **Controles**

| Control | Acción |
|---------|--------|
| **Joystick izquierdo** | Mover al jugador |
| **Botón rojo (derecha)** | Disparar (mantener presionado) |
| **Botón naranja (derecha)** | Cambiar arma |

---

## 🎯 **Cómo Jugar - MODO HORDA**

1. **Sobrevive el tiempo indicado** en cada nivel
2. Los **enemigos aparecen constantemente** desde los bordes
3. Recoge **vida** (+) y **munición** (A) para sobrevivir
4. Encuentra **armas nuevas** (S, C, R, P, B) para más poder de fuego
5. ¡Mata al **Archvile** primero! Puede resucitar enemigos muertos
6. **Cohetes y BFG** hacen daño en área - úsalos contra grupos
7. ¡Completa los 3 niveles para ganar!

---

## 🗂 **Estructura del Proyecto**

```
lib/
├── main.dart                    # Entry point con audio
├── game/
│   ├── game_engine.dart         # Motor con modo horda
│   ├── player.dart              # 6 armas
│   ├── enemy.dart               # Clase base
│   ├── enemy_types.dart         # 5 tipos: Imp, Demon, Caco, Baron, Archvile
│   ├── projectile.dart          # Balas, cohetes, BFG
│   ├── weapon.dart              # Sistema de 6 armas
│   ├── pickup.dart              # Items + nuevas armas
│   ├── game_map.dart            # Mapa procedural
│   ├── levels.dart              # 3 arenas de horda
│   └── collision.dart           # Colisiones + explosiones
├── rendering/
│   ├── game_renderer.dart       # Renderizado con explosiones
│   ├── sprite_painter.dart      # Sprites de nuevos enemigos
│   └── effects.dart             # Partículas mejoradas
├── ui/
│   ├── hud.dart                 # HUD con timer de horda
│   ├── touch_controls.dart      # Controles táctiles
│   ├── main_menu.dart           # Menú con audio
│   ├── wave_complete_screen.dart # Pantalla entre niveles
│   └── game_over_screen.dart    # Game Over / Victoria
└── utils/
    ├── constants.dart           # Constantes expandidas
    └── audio_manager.dart       # Sistema de audio completo
```

---

## ⚙️ **Ajustes del Juego**

Puedes modificar la dificultad en `lib/utils/constants.dart`:

```dart
// Duración de niveles (en segundos)
static const double level1Duration = 600.0;  // 10 minutos
static const double level2Duration = 1200.0; // 20 minutos
static const double level3Duration = 2400.0; // 40 minutos

// Enemigos en pantalla
static const int maxEnemiesOnScreen = 30;

// Velocidad de generación
static const double baseSpawnRate = 0.5; // enemigos por segundo
```

---

## 🎨 **Características Técnicas**

- **Motor de juego optimizado** con delta time
- **Sistema de partículas** para efectos visuales
- **Colisiones círculo-rectángulo** precisas
- **Daño en área** para explosiones
- **IA de enemigos** con estados y comportamientos
- **Generación procedural** de enemigos
- **Sistema de audio multicapa** (música + efectos)
- **60 FPS** en la mayoría de dispositivos

---

## 🐛 **Solución de Problemas**

### **Problema: Errores en imports**
```bash
flutter clean
flutter pub get
```
Reinicia VS Code.

### **Problema: No se escucha audio**
1. Verifica que los archivos estén en `assets/audio/`
2. Verifica que `pubspec.yaml` tenga:
   ```yaml
   flutter:
     assets:
       - assets/audio/
   ```
3. Ejecuta `flutter pub get`

### **Problema: Juego muy difícil**
Reduce la velocidad de spawn en `constants.dart`:
```dart
static const double baseSpawnRate = 0.3; // más lento
static const int maxEnemiesOnScreen = 20; // menos enemigos
```

### **Problema: Juego muy fácil**
Aumenta dificultad:
```dart
static const double baseSpawnRate = 0.8; // más rápido
static const int maxEnemiesOnScreen = 50; // más enemigos
```

---

## 📝 **Licencia**

Proyecto educativo. Inspirado en el DOOM original de id Software (1993).

---

## 🎮 **¡DISFRUTA DEL JUEGO!**

**DOOM 2D - Horde Mode v2.0**  
*¡Rip and Tear!* 🔥

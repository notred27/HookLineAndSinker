# Hook, Line and Sinker

A third-person 3D movement prototype I'm building in Godot 4. You play a sailor on the deck of a cargo ship, running, sliding and jumping between shipping containers, with an anchor on a rope that you can throw to tether yourself to the level.

![Gameplay: running between containers, throwing the anchor and sliding](docs/gameplay.gif)

| | |
|---|---|
| ![Running between shipping containers](docs/running.png) | ![Throwing the anchor](docs/anchor-throw.png) |
| ![Sliding](docs/slide.png) | ![Attacking with the anchor](docs/attack.png) |

## Features

- **State-machine character controller.** Idle, walk, run, jump, air, slide, dive, ledge hang and several attack states each live in their own script in [`player/states`](player/states).
- **Platformer feel.** Coyote time and jump buffering, separate rising and falling gravity, a slide with a speed boost, and a fast fall.
- **Anchor and rope.** The anchor is thrown in an arc and stops where it lands. While it is down, the rope keeps you within its length, which you can shorten or lengthen as you play, and you pick the anchor back up by walking over it.
- **Follow camera.** A spring-arm camera that follows the player smoothly and widens its field of view at speed. It works with a mouse or a controller.
- **HUD.** The current movement state, speed, a countdown timer and the controls are shown on screen while I'm tuning the movement.

## Controls

| Action | Keyboard and mouse | Controller |
|---|---|---|
| Move | W A S D | Left stick |
| Look | Mouse | Right stick |
| Jump | Space | X / Square |
| Sprint | Shift | A / Cross |
| Dash or slide (fast fall in the air) | Ctrl | Left trigger |
| Throw anchor | Right mouse button | Right trigger |
| Attack | Left mouse button | Right bumper |
| Rope length | Mouse wheel | D-pad up and down |

## Running it

1. Install [Godot 4.4](https://godotengine.org/download) (the standard version is fine; the project doesn't use C#).
2. Clone this repository and open `project.godot` in Godot.
3. Press **F5** to play. The main scene is `main.tscn`.

To make a Windows build, use **Project → Export** with the included *Windows Desktop* preset. Builds go to `build/`, which is ignored by Git.

## Project layout

```
player/          player scene, model, movement script and camera
  states/        one script per movement or attack state
anchor/          the throwable anchor and its model
Enemy/           a simple target that reacts to hits
main.tscn        the ship level
shipping_container.tscn
```

## Status

This is a work-in-progress prototype. The movement and anchor are playable, while the enemies, level select and level design are still early.

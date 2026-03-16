# Rope Runner Swing (Godot 4.6 MVP)

A 2D mobile endless swing prototype focused on responsive rope extension and smooth momentum-based swinging.

## Run

1. Open the project folder in Godot 4.6+
2. Press Play (F5)
3. Start from Main Menu -> Play -> City -> Player -> Rope -> Start Run

## Controls

- `Touch / Left Mouse Press`:
  - While free: start rope extension
  - While swinging: release rope and keep momentum
- `Touch / Left Mouse Release`:
  - If rope is still extending and not attached: retract rope

## Core Scripts

- `scripts/autoload/GameManager.gd`: selection data + scene routing
- `scripts/gameplay/PlayerController.gd`: auto-run, gravity, swing transitions
- `scripts/gameplay/RopeController.gd`: hold-to-extend, hook detection, rope visuals
- `scripts/gameplay/SwingController.gd`: stable pendulum integration + release velocity
- `scripts/gameplay/HookSpawner.gd`: endless hook generation and cleanup
- `scripts/gameplay/CameraFollow.gd`: smooth camera follow
- `scripts/gameplay/ScoreSystem.gd`: distance tracking
- `scripts/ui/UIManager.gd`: distance HUD + game over UI

## Scene Flow

- `MainMenuScene` -> `CitySelectionScene` -> `PlayerSelectionScene` -> `RopeSelectionScene` -> `GameScene`

## Notes

- Placeholder visuals are used intentionally; feel and responsiveness are prioritized.
- Locked options are visually marked and blocked in selection flow.

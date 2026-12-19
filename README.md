# Musical Chair Havoc - Combat System Prototype

Musical Chair Havoc (MCH) is an unreleased multiplayer combat project built in Roblox Studio. The game revolves around musical chairs, with combat being used to control opponents rather than eliminate them.

This repository serves as a technical showcase of selected systems developed for the project.

## Demonstration

[MCH | Combat Prototype Showcase](https://youtu.be/LYyMB_AqjZQ)

## Features

- Modular fighting styles and types
- Data-driven attack and ability configs
- State-based combo management
- Animation-driven hit execution
- Server-side hit validation
- Defensive interaction resolution (implemented, not included in the demonstration)

## Architecture

One of my main goals when developing the combat system was to avoid duping functionality across fighting styles.
Fighting styles define their available attacks, abilities and properties through config tables, while shared modules handle their execution.
This allows different styles to reuse existing functionality, while maintaing their own behavior and being able to override default logic.

## Hit registration

Hit registration is separated into triggers, conditions and execution modes.
This allows both regular attacks and abilities to register hits through a shared system, regardless of how or when their hitboxes are activated.

[View HitRegController](./src/Client/HitRegController)
[View HitResolver](./src/Server/HitResolver.luau)

## Hit resolution

Hit resolution determines the outcome of a validated hit based on the attack's interaction properties and the target's defensive state.
The resolver is separated from hit reactions and hit effects, keeping outcome determination independent from the actual application of effects.

## Project status

Musical Chair Havoc is an unreleased prototype that is no longer in active development.

This repository contains selected source code for demonstration purposes rather than the complete game. Some modules depend on internal project systems that are not included here.
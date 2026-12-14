# DeskFigure
A small stick figure on your desktop

<img width="1220" height="904" alt="DeskFigure" src="https://github.com/user-attachments/assets/5fe6fd0c-f5b8-4792-b6ff-0f313e9f3220" />

## The Idea
Use the Accessibility API to determine all interactable and decorational UI elements on a page. Use this to make a platformer.

DeskFigure works best on non-fullscreen Finder windows and files on the Desktop.

## Currently supported features
- Multiple screens
- Turning Finder into a platformer
- Enable/disable via menu bar accessory

## How to install
1. Download `DeskFigure.zip` from [the releases page](https://github.com/KaiTheRedNinja/DeskFigure/releases)
2. Unzip it inside of `/Applications` or `~/Applications`. This should produce `DeskFigure.app`
3. Right-click -> Open
4. If you get an unidentified developer error, do the following:
    a. Open System Settings
    b. Go to Privacy & Security -> Security (near the bottom)
    c. In the message saying "DeskFigure was blocked [....]", click Open Anyway
5. When you first open the app, follow the instructions to grant Accessibility access.

## Security Concerns
DeskFigure does not record, store, or transmit any of your data and can run entirely offline.

## Todo
- [x] Copy over the Swift Accessibility API wrapper
- [x] Test using the Accessibility API
  - [x] Granting access
  - [x] Determining hitboxes
  - [x] Displaying hitboxes
- [x] Platformer stuff
  - [x] Importing shown ui elements as hitboxes, making sure they update live
  - [x] Movement
    - [x] Left/right
    - [x] Jump and floor collisions (mario-style, so you can jump up through a floor)
    - [x] Climbing (hold space while on the left/right edge of a hitbox)
- [ ] Polish
  - [x] Lazy loading
  - [x] Menu bar app instead of window-based app
  - [ ] Stickman able to click stuff
  - [ ] Interacting with apps other than Finder
  - [ ] Change colour of stickman
  - [ ] Multiple stickmen?

## Credits
`DeskFigureKit` is derived from [Vosh](https://github.com/Choominator/Vosh), which is the amazing work of [João Santos](https://github.com/Choominator). This is the code that interfaces with the macOS Accessibility API in a Swift-friendly manner.
The idea for this app comes from [Alan Becker's](https://www.youtube.com/@alanbecker) "[Animator vs. Animation](https://www.youtube.com/show/VLPL7z8SQeih5AfL0gwMqD80TwO79TvosRHR?sbp=KgtRYjFWdlVmMjFMNEAB)" YouTube series.

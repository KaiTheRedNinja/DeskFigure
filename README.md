# DeskFigure
A small stick figure on your desktop

## The Idea
Use the Accessibility API to determine all interactable and decorational UI elements on a page. Use this to make a platformer.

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

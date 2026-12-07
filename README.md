# DeskFigure
A small stick figure on your desktop

## The Idea
Use the Accessibility API to determine all interactable and decorational UI elements on a page. Use this to make a platformer.

## Todo
- [ ] Copy over the Swift Accessibility API wrapper
- [ ] Test using the Accessibility API
  - [ ] Granting access
  - [ ] Determining hitboxes
  - [ ] Displaying hitboxes
- [ ] Platformer stuff
  - [ ] Importing shown ui elements as hitboxes, making sure they update live
  - [ ] Movement
    - [ ] Left/right
    - [ ] Jump and floor collisions (mario-style, so you can jump up through a floor)
    - [ ] Climbing (hold space while on the left/right edge of a hitbox)

## Credits
`DeskFigureKit` is derived from [Vosh](https://github.com/Choominator/Vosh), which is the amazing work of [João Santos](https://github.com/Choominator). This is the code that interfaces with the macOS Accessibility API in a Swift-friendly manner.

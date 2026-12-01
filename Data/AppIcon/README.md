# The app's icon

`AppIcon.icns` is the icon Finder and the Dock show. `./build.sh` copies it into the app
(`Resources/AppIcon.icns`).

It is not an original file. It is made from the demo's end picture (`MAIN/DATA` of the released demo,
exported as `artwork/original/17-end-picture.png`: the two nuts with FUTURE and CREW on them) as the
app's Modern look draws it: the released picture through Super-xBR, shown 4:3. No AI upscaling and no
retouching.

`tools/app_icon.sh` makes it again (it needs a built app and Apple's Command Line Tools only):

1. the app's video export saves picture 32,310 of Play Demo (8:58.5, the end picture fully shown) at
   2880x2160;
2. `tools/app_icon.swift` fits the nuts into Apple's standard macOS icon shape (an 824-point rounded
   square on a 1024 canvas, with a soft shadow), over a very dark blue gradient so the icon keeps its
   outline on a dark Dock;
3. `sips` and `iconutil` make the ten sizes macOS asks for and pack them into the `.icns` file.

The same steps give the same file. SHA-256 of `AppIcon.icns`:
4ae7939f527466717759fce16a2fedcf91026ca559e5ea9b61bdba23a9f27744.

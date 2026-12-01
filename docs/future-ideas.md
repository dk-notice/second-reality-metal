# What may come next

The demo itself is finished: every part is a scene in both looks, Play Demo runs the whole of it on the
original music's cues, it can be exported as a video, and `./build.sh release` makes a signed, notarised
copy that opens on other Macs without a warning. Nothing more is planned. Two things could be added:

- **An Intel build.** The app is built for Apple silicon only. Swift can build both kinds into one app
  (a "universal" build), and libopenmpt would need the same; it could not be tested without an Intel Mac.
- **Video export from a menu.** The export is a command-line feature because it hands its pictures and
  sound to ffmpeg. A menu item would need Apple's own video encoder instead, working from the same
  picture-making code.

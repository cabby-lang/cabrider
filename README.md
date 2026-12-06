# CabRider

A file browser for [Cabpatch](https://github.com/cabby-lang/cabpatch), written in
[Cabby](https://github.com/cabby-lang/cabby), in the same look as
[cabbar](https://github.com/cabby-lang/cabbar).

- **Cards, not a window frame.** The path bar, the places, the files, the
  preview and what's selected are each a card, with the desktop showing
  between them. It runs tiled, borderless, as Cabpatch places it.
- **Back and forward, and a path bar** of the folders you're in, each one
  a click away.
- **Folders first, then files, alphabetical**, as a person reads them:
  `lesson 2` before `lesson 10`, capitals left aside.
- **Search everything below where you are**, by typing: letters in order
  find it (`less12` finds `lesson-12-take-3.wav`), the letters that
  matched lit, best first, shown as they're found.
- **Network drives behind one icon**, in a card that floats over the rest.
- **No close button and no preferences dialog.** Cabpatch closes it, and
  it's set up by how it's used.

## Using it

| | |
|---|---|
| Click | picks a thing; **Ctrl**+click adds to what's picked, **Shift**+click picks a run |
| Double-click, **Enter** | opens it: a folder is gone into, a file opened with its program |
| Typing | searches below here; **Backspace** takes a letter off, **Escape** goes back to the folder |
| **Backspace** | up a folder |
| **Alt+Left**, **Alt+Right**, **Alt+Up** | back, forward, up |
| Arrows, **Home**, **End**, **Page Up**, **Page Down** | move around the files |
| **Delete** | to the trash (in the trash: delete for good, asked once) |
| **Ctrl+C**, **Ctrl+X**, then **Ctrl+V** | copy or move, into the folder you're in when you paste |
| **Ctrl+A** | picks everything |
| **Ctrl+H** | shows hidden files, or hides them |
| **Space** | plays or pauses a sound picked (WAV, MP3, FLAC, Ogg) |

The buttons below the files do the same: **Open**, **Copy**, **Move** and
**Delete**; with a search, **Show where** goes to the folder a thing is in.

The trash is the one other file managers use (`~/.local/share/Trash`),
so what CabRider deletes can be put back from them, and theirs from it.
In the trash, **Put back** puts things back where they came from.

Network drives are connected with GIO (`gio mount`), as GNOME's file
managers do it, so a drive connected in one is connected in the others.
Type an address (`smb://nas/Shared`, `sftp://me@server/home`) into the
drives card and press Enter; it's kept there for next time. A drive that
needs a password connects if the password is in your keyring; asking for
one is still to come.

## Building it

```sh
make            # cabrider
make test       # its tests (Cabpatch's part only if cabpatch is installed)
sudo make install   # (sudo make uninstall takes it out again)
```

It needs Cabby 1.83.0 or newer. For Cabpatch to tile it with no border,
add this to Cabpatch's config:

```cabby
cabpatch.rule "cabrider", "borderless"
```

## Still to come

Renaming and new folders, dragging, asking for a network drive's
password, thumbnails in the grid, and a waveform for sounds.

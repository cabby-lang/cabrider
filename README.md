# CabRider

A file browser for [Cabpatch](https://github.com/cabby-lang/cabpatch), written in
[Cabby](https://github.com/cabby-lang/cabby), in the same look as
[cabbar](https://github.com/cabby-lang/cabbar).

- **Cards, not a window frame.** The path bar, the places, the files and
  the preview are each a card, with the desktop showing between them; at
  the foot of the preview, a small card says what's selected, and what's
  held to paste (floating at the foot of the files when the window's too
  narrow for the preview). It runs tiled, borderless, as Cabpatch places
  it.
- **A right click's menu** on a thing: **Open with** the program that
  opens its kind (the one you chose last for that kind, else the
  desktop's; Enter and a double click use it too), and **Another
  program…**: those whose .desktop files say they open it, with **Not
  listed?** for every program. The one you choose is kept for that kind, Cut, Copy, Paste into a folder, Rename, Copy the path,
  Move to the trash. On the folder itself: Paste, New folder, Select all,
  Show hidden files, and Icons from the theme. The **menu key** (or
  **Shift+F10**) opens it from the keyboard; the arrows, **Enter** and
  **Escape** work it.
- **Drag and drop**: things dragged onto a folder, a place on the left
  or a folder in the path bar are moved there (**Ctrl** held when they're
  let go: copied); onto the trash, to the trash. Files dropped on it from
  another program are copied in. Dragged out past the window's edge,
  they're handed to the desktop, for another program to take: Firefox, a
  chat, Cabemu, or another CabRider, which moves them as a drag inside one
  window does (**Ctrl** held: copies them). Wayland only,
  with Cabby 1.91.0; Cabpatch needs its drag and drop too.
- **Icons from the theme**: the icon theme Cabby or GTK is set to
  (Papirus, say), or the system's own (Adwaita, say) if none is chosen,
  for files by their kind, folders and places, and programs in the menu.
  With no theme at all (a phone), CabRider's own. Turned off in the
  folder's menu, if you'd rather have its own, and kept.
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
| Drag on empty space | a box: picks what it touches (**Ctrl** held: added to what's picked) |
| Double-click, **Enter** | opens it: a folder is gone into, a file opened with its program |
| Typing | searches below here; **Backspace** takes a letter off, **Escape** goes back to the folder |
| **Backspace** | up a folder |
| **Alt+Left**, **Alt+Right**, **Alt+Up** | back, forward, up |
| Arrows, **Home**, **End**, **Page Up**, **Page Down** | move around the files; with **Shift**, picking all the way |
| Dragging one of several picked | drags them all (let go without dragging: it's the only one picked) |
| **Delete** | to the trash (in the trash: delete for good, asked once) |
| **Ctrl+C**, **Ctrl+X**, then **Ctrl+V** | copy or move, into the folder you're in when you paste: in another CabRider window too, or another file browser (they're put on the clipboard as a file browser puts them) |
| **Ctrl+A** | picks everything |
| **Ctrl+H** (on a Mac, **Cmd+Shift+.**, as in Finder) | shows hidden files, or hides them |
| **Ctrl+N** | a new window, in the folder you're in (a folder's menu: **Open in a new window**) |
| **Space** | plays or pauses a sound picked (WAV, MP3, FLAC, Ogg) |
| **F2** | changes the name of what's picked, in place: **Enter** keeps it, **Escape** doesn't |
| **Ctrl+Shift+N** | a new folder, its name given at once |
| The **menu key**, **Shift+F10** | the right click's menu |

With a search, the menu's **Show where it is** goes to the folder a thing
is in.

The trash is the one other file managers use (`~/.local/share/Trash`),
so what CabRider deletes can be put back from them, and theirs from it.
In the trash, **Put back** puts things back where they came from. On a
Mac it's the Mac's own Trash (`~/.Trash`), and CabRider notes where each
thing it deletes came from, so it can put back what it deleted (Finder's
own notes are Finder's). macOS lets a program look inside the Trash only
with Full Disk Access (System Settings, Privacy & Security); without it,
deleting still works, and the Trash says so.

The places down the side have their names beside them when the window's
wide enough, and their icons alone when it isn't.

Network drives are connected with GIO (`gio mount`), as GNOME's file
managers do it, so a drive connected in one is connected in the others.
Under **Add a drive** in the drives card, type an address
(`smb://nas/Shared`, `sftp://me@server/home`; `nas/Shared` is taken as
SMB's) and press Connect (or Enter); it's kept there for next time. The
Name and Password fields under it are for a drive that asks who you are
(Tab between the fields): fill them in first, or the card asks when the
drive does. They're given to gio as it asks for them, and the password
is kept nowhere (your keyring's is used if it has one). When a
drive can't be reached, the card says why, in gio's words. It needs gio
and gvfs (`gvfs-backends` on Debian, `gvfs-smb` on Arch for SMB). The system's own network drives (NFS, SMB, SSHFS or WebDAV in
`/etc/fstab`, and any mounted now) are in the card too, by the folder
they're mounted on: a click goes there, or, if it isn't mounted, mounts
it (if its fstab line has `user`, so you may). Only yours: a line that
says whose it is (`uid=`, as a CIFS share's files are owned by, or
`username=`, the account it signs in as) shows only for that user, and a
mounted one only if you can open its folder; a line that doesn't say is
everyone's.

**Its settings** are kept in `~/.config/cabrider/settings` and shown on
Cabsettings' Programs page too (`make install` puts its description in
`share/cabby/settings`): the folder it opens in, hidden files (Ctrl+H keeps
it), the zoom, and whose icons. Its icon theme is every Cabby program's,
chosen there (Cabby's own), else GTK's or GNOME's.

**Zoom:** Ctrl and the mouse wheel, or Ctrl+plus and Ctrl+minus, make the
tiles, their icons and their names bigger or smaller (75% to 250%); Ctrl+0 puts them
back. It's kept for next time.


## Choosing files for other programs

`cabrider --choose` is a file chooser: what's chosen is printed, a path a
line, and it closes (nothing printed, and exit 1, if it's cancelled).
Cabpatch's desktop portal (`cabpatch-portal`) runs it when any program
(Firefox, GTK's, Qt's, a Flatpak) asks for a file to open or where to
save one, so every program's file dialog is CabRider.

| | |
|---|---|
| `--multiple` | several files |
| `--folder` | a folder, not a file |
| `--save` | where to save: here, with the name typed (`--name NAME` to begin with) |
| `--in FOLDER` | the folder it opens in |
| `--title TITLE` | its title: what the program asked |

Double-click a file (or Enter) to choose it, or pick and press Open;
Escape or Cancel chooses nothing. Saving, what's typed is the name.

## Files shown as they look

A file's icon shows what's in it, where it can:

- a picture shrunk (PNG, JPEG, GIF, BMP, SVG);
- a PDF's first page;
- an office document's own picture of itself (LibreOffice's documents, spreadsheets and presentations keep one inside, as Microsoft Office's do when "Save preview picture" is on);
- the start of a text file, or a program's source;
- a picture from a video, a little way in, with a play mark on it (MP4, MOV, MKV, WebM, AVI, 3GP), the right way up on a phone;
- a sound's waveform (WAV, MP3, FLAC, Ogg Vorbis): how loud it is through it, the loudest moment the tallest.

They're made a few at a time, on a thread of their own, as their tiles come into view. Each one is kept in `~/.cache/cabrider/thumbnails`, so it's only read the next time. A file that's changed gets a new one. The preview card shows a PDF's first page, an office document's picture, or a video's picture, too, and a sound's player has its waveform across it.

Files in network drives keep their icons, since each one would have to come over the network. The folder's menu (a right click on empty space) has **Files shown as they look**, to turn them off and on.

PDFs need Poppler: on Debian, `libpoppler-glib8t64`; on Arch, `poppler-glib`. Videos need Cabby built with its videos library, which needs FFmpeg's libraries (`libavformat-dev libavcodec-dev libswscale-dev libswresample-dev` on Debian, `ffmpeg` on Arch, `brew install ffmpeg` on a Mac): without them, CabRider still builds, and videos keep their icons. On a phone, the phone reads them itself.

## Its look

It's drawn with the desktop's look (Cabby's, `~/.config/cabby/look`, which
Cabpatch writes): in Cabpatch's Cabby style, cards apart and round, the
desktop showing between them; in its minimal style, one window, square and
plain. A change to the look (in Cabsettings, or `cabpatch.look` in
config.cby) shows within a couple of seconds.

## Building it

```sh
make            # cabrider
make test       # its tests (Cabpatch's part only if cabpatch is installed)
sudo make install   # (sudo make uninstall takes it out again)
```

It needs Cabby 1.122.0 or newer (its boxes are Cabby's own text box; a photo opened on a phone lends those beside it to the viewer). For Cabpatch to tile it with no border,
add this to Cabpatch's config:

```cabby
cabpatch.rule "cabrider", "borderless"
```

## On a phone

`make apk` makes `cabrider.apk`: CabRider on Android. It needs Cabby 1.125.0 or newer, built for Android (Cabby's `android/README.md`).

- **The phone's own files.** The first time it starts, Android asks in its settings whether CabRider may see every file. Once you say yes, it opens in the phone's storage, with its folders down the side: Download, Documents, Music, Pictures, DCIM and Movies.
- **Network drives, built in.** A phone can't mount a drive, so CabRider reaches SMB shares (a NAS, Windows, Samba) directly. The drives card at the foot of the side connects to `smb://nas/Music`, or to `smb://nas` to show the server's shares as folders. A NAS's own name works (`smb://nas/Music`, or `nas.local`), found on the network as a computer would; if it isn't found, the card says to try its address. A drive that asks for a name and password says so, and they're kept in the phone's keystore for next time. Its folders are browsed like the phone's own.
- **Copying both ways.** Copy (or cut) on the phone and paste on a drive, or the other way round, a folder and all. The copying goes on in the background, saying how far it's got. A file on a drive opens by being copied down first. Renaming, new folders and Delete work on a drive too. A drive has no trash, so Delete there asks twice.
- **Fingers.** A tap opens a file, or goes into a folder. A long press picks one and starts picking: each tap then picks another (or lets it go), and a bar at the foot says how many, with Copy, Move, Rename, Delete and More (the rest of the menu), All, and ✕ to let them all go. Copy or Move, then go where they're to go and press Copy here (or Move here). A long press on empty space is the folder's menu (Paste, New folder...). The phone's Back lets go of what's picked, or goes up a folder; the folder you came up out of is lit softly (a faint edge), not picked, so the next tap opens as usual.
- **Typing.** The phone's keyboard comes up for the drives card's fields (the card moves to the top, above it), the search, and a name being changed.
- **Installing apps: CabInstall.** Play Protect blocks a sideloaded app that sees every file and may install apps, so CabRider doesn't ask to. `make installer-apk` makes `cabinstall.apk`, CabInstall: a small app of its own that may install an `.apk` and nothing else (no network, and only the one file it's handed). With it on the phone, tapping an `.apk` in CabRider hands it over: it says what the app is, whether it's new, an update, older than yours, or signed by someone else (which Android won't put over the one you have), and Install hands it to Android's installer, which asks too (and, the first time, whether CabInstall may install apps). Without it, tapping an `.apk` opens its folder in the phone's Files app (My Files on a Samsung), where a tap installs it.

On a computer, network drives go through GIO as before (mounted, so other programs see them too). `CABRIDER_DIRECT=1` reaches them directly instead, as a phone does.

## Still to come

Videos played in the preview card.

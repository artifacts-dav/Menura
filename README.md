# Menura

Hi-fi music player for Linux, written in [Blood](https://github.com/anomalyco/blood). It reads WAV, FLAC and Ogg Vorbis,
hands the samples to ALSA untouched, and shows what happens to the signal all the way to the card.

## Usage

```sh
./run.sh            # builds if needed and opens the player
./run.sh --build    # rebuilds first
```

The first time, the settings screen opens: type the path of a folder or use "Browse…" (needs `zenity`).
The language is chosen there too; with "Automatic" the system one is used (`LC_ALL`, `LC_MESSAGES` or `LANG`) and,
if it isn't available, English.

| Key | Action |
|---|---|
| Space | Play or pause |
| ← → | Skip 5 seconds |
| ↑ ↓, Page Up, Page Down | Move the selection |
| Enter or double click | Play the selection |
| Esc | Close the notice, the signal window or the settings; in the search box, clear it |

### Outputs

- **System**: goes through PipeWire or PulseAudio. It plays alongside other programs, but may resample.
- **Direct**: opens the card exclusively at the file's sample rate. If another program is using it, you are told.

The box in the right panel says whether playback is *bit-perfect* and, if not, why. The volume is
digital: only at 100 % are the samples left intact.

### If you hear clicks

In the panel, "Audio thread" should say "Real time". If it says "Normal priority", `rtkit` or
`busctl` is missing, and any program that uses the CPU can cause dropouts. A direct output doesn't depend
on this. If the window also uses a lot of CPU, it is being drawn without the graphics card: check
its driver (after updating the NVIDIA one you have to reboot).

### Saved data

- `~/.config/menura/settings.json`: folders, output, volume, shuffle and repeat.
- `~/.local/share/menura/library.json`: songs and metadata. It can be deleted: it is rebuilt on the next scan.

`XDG_CONFIG_HOME` and `XDG_DATA_HOME` are honored. It never writes to the music files.

## Development

```sh
tools/blood.sh test     # tests
tools/blood.sh check    # types
tools/blood.sh build --dev -o bin/menura
```

`tools/blood.sh` builds in a Docker container with the required headers. To build without Docker,
install them on the system (Ubuntu 24.04 or derivatives) with `sudo sh tools/install-deps.sh`.

### Layout

| Folder | Contents |
|---|---|
| `src/audio` | Format readers (`codec`), output (`alsa`, `kernel`, `realtime`), engine (`engine`), spectrum and signal verdict (`chain`) |
| `src/library` | Songs, tags, covers, scanning and data files |
| `src/app` | Application state and the messages that change it |
| `src/view` | Drawing; it changes nothing, it only sends messages |
| `src/i18n` | Interface texts: one file per language |
| `src/queue.blood` | Playback order |
| `src/jobs.blood` | Background work |
| `src/main.blood` | Startup: threads, channels and window |

### Adding a format

1. Write a reader in `src/audio/` with `open`, `read` and `seek`, like `wav.blood`. It delivers interleaved,
   left-aligned `i32` samples.
2. Add it to `Codec` and `Decoder` in `codec.blood`. The compiler points out every missing `match`.
3. Add tag reading in `src/library/tags.blood`.

### Adding a language

1. Copy `src/i18n/en.blood` to `src/i18n/xx.blood` (with the ISO 639-1 code), rename `en` and `en_locale` and translate.
2. In `src/i18n/text.blood`, add the language to `Lang` and `LANGS`, and a branch in `Lang.locale` and `Lang.tr`.
3. `blood check` points out any untranslated text.

New texts are added to `Text` in `text.blood`; the compiler then asks for the translation in every language.
Views don't write sentences: they ask for `a.t(.SomeText)`.

# Changelog

## 2026-12-30: Winter update. Mac 1.0.5, Android 1.0.8, iPhone and iPad 1.0.6

### iPhone and iPad
- **Blur Faces, Read QR and Extract Text work again** on devices where the camera models couldn't start, falling back to the processor.
- **Extract** is here: zip, tar, tar.gz and gz archives unpack in the app.
- **PDF to Images and Extract show every file they make**, so each page or file can be previewed, shared or saved to Photos, instead of one folder you couldn't open.
- Remove Metadata is only offered for files the phone can clean (photos and Apple's own video and audio).

### Android
- **Blur Faces, Read QR and Extract Text work in the Play Store version.** The release build had been stripping the on-device models they need.

### Mac
- OGG audio works again with recent ffmpeg builds, which dropped the Vorbis library.

## 2026-11-23: Mac 1.0.4, Windows 1.0.4, Android 1.0.7, iPhone and iPad 1.0.5

### Everywhere
- **PowerPoint and Excel.** Presentations (PPTX, PPSX, POTX, ODP) convert to PDF, DOCX, ODT, RTF, HTML, Markdown or text, each slide's text under its own heading. Spreadsheets (XLSX, XLSM, ODS) convert to CSV, TSV or JSON (the first sheet) or to PDF (every sheet).
- **Pictures.** A new tool saves every picture inside a presentation, spreadsheet, DOCX or ODT into a folder next to it.
- **Safer with files from elsewhere.** ffmpeg only reads local files, so a crafted playlist can't make it fetch from the web. HTML documents no longer load images, styles or frames from the web while converting. Remove Metadata keeps only the picture and sound. Names that other apps hand Morph can't place results outside the folder, and an existing file or link at an output's name is never overwritten. Zips leave out links to files elsewhere, and Undo leaves alone any result you've changed since.
- The website moved to [morphconverter.online](https://www.morphconverter.online).

### Mac and Windows
- **With LibreOffice installed**, Keynote, Numbers, Pages and the old PPT, PPS and XLS files open too, and PDFs of slides and sheets keep their real layout. Not in the Mac App Store version, which can't run other apps.

### Windows
- Images are opened by their real format only, so a script renamed to .jpg is refused rather than run, and ImageMagick's script, network and file-include readers are off.
- Another user on the same PC can't send files to your Morph.

## 2026-11-16: Mac 1.0.2, Windows 1.0.2, Android 1.0.5, iPhone and iPad 1.0.3

### Everywhere
- The Diwali look is gone, and the app icon is Morph's own white drops on teal again everywhere.
- **SVG in and out.** Drop an SVG to get PNG, JPG, WEBP, HEIC, PDF or any other image format. It renders at its own size (at least 1024 px on the long side, so icons come out usable), or exactly at Max size when one is set. PDFs from SVGs stay vectors on the Mac, iPhone and Android.
- **Image to SVG.** The new SVG action traces a PNG, JPG or any other image into real vector shapes: a small palette, specks cleaned up, outlines smoothed into curves with sharp corners kept. Logos, icons and screenshots come out clean and usually smaller than the PNG. Compression level sets the detail (light keeps more colors and finer edges, strong makes the smallest files); the CLI's `--colors` picks the palette size.
- Nothing goes online: images an SVG links to on the web are skipped.
- **SVG and PDF come first** on the Convert wheel, right after the common photo formats, so they share its first page.
- **Exact photo size for forms.** Settings → Photo size makes Resize produce exactly the size a form asks for: passport and visa (600 × 600, 35 × 45 mm, China visa), exams (3.5 × 4.5 cm, bank exams 200 × 230), signatures (140 × 60, 280 × 120), social and web sizes, or any width × height. The photo is cropped to fill, keeping the face area, saved as a JPG without location data, and fitted under the size limit when one is set. Optionally the name and the date the photo was taken are printed in a strip under it, for exam forms. The CLI has `--size 600x600` and `--caption "Name"`.
- Text, CSV and subtitle files in older encodings (Windows-1252, Latin-1, UTF-16) open, CSVs with old Mac line endings parse, and duplicate column names no longer stop a JSON export. Zip copes with two files of the same name, and empty videos and PDFs give a clear error.

### Mac
- **Version 1.0.2. Sizes on the wheel.** Rest on Compress (with photos) or Resize and its sizes fan out in a second ring around the wheel: every size limit from 20 KB to 5 MB, or every passport, exam, signature and social photo size, plus Custom… to type your own. Click a size, or drop the file on it, and that's the size for this job; clicking the petal itself still uses the size in Settings. Up arrow goes into the ring, down comes back.
- VoiceOver can read and press every petal on the wheel.
- tar.gz archives a folder whose name starts with a dash; it used to be read as an option, and Morph reported an archive that was never written.
- A watch folder no longer rescans every few seconds while it holds a file its action can't use.
- **Mac App Store version.** The menu bar app, sandboxed. Results go to Downloads until you allow saving next to the originals, once, in Settings → Output or the welcome guide; the wheel never stops to ask. Homebrew extras (MP3, WebM, FLAC; WebP) and the command-line tool stay in the download from the website.
- The download from the website is signed with a Developer ID and notarized by Apple, so it opens without a warning.
- Undo works after a relaunch in the App Store version.
- The wheel takes clicks and drops again in the App Store version. With Liquid Glass, a click or drop on a petal went to the window behind it, and a dragged file couldn't be read until it was dropped on Morph ("isn't a readable image").
- The download from the website now uses Liquid Glass on macOS 26 too, like the App Store version.

### iPhone and iPad
- **Version 1.0.3. Morph in the share sheet.** Share a photo, video or file from Photos, Files or any app and choose Morph: its actions open in the share card over that app, the shared photo shown above them. Photos and videos it makes go straight back to your photo library, so Morph itself never opens.
- A damaged or cut-off DOCX or ODT is refused instead of closing the app.
- The Diwali crackers stop animating once the sparks have fallen, instead of redrawing for as long as the result stays open.
- **DOCX and ODT**, in and out, like the Mac and Windows apps.
- With Reduce Motion on, a finished job fades in instead of popping and bouncing.
- Opening two files with the same name works (the second becomes "name 2"), and copies of imported files are cleared at launch.

### Windows
- **Version 1.0.2. Sizes on the wheel,** as on the Mac: rest on Compress or Resize for a ring of sizes around the wheel, with Custom… for your own.
- Narrator can read and press every petal and size on the wheel, and reads out the highlighted one as the arrow keys move. The tray panel's icon buttons have names.
- ffmpeg is no longer looked for in `C:\ffmpeg\bin`, a folder any user of a shared PC can create.
- Version 1.0.1, for the Microsoft Store update and the installers.

### Android
- **Version 1.0.5.** No more Diwali look, and the app icon is Morph's own again. Built with Android Gradle plugin 9, with R8's optimized resource shrinking. Version 1.0.4 (not released on its own): Sharing a file to Morph from another app opens just the actions sheet, floating over that app, and closing it goes straight back there. Photos and videos Morph makes now land in your gallery (Pictures › Morph and Movies › Morph); everything else still goes to Downloads › Morph. Deleting a job's results asks first, and the Share and Delete buttons are easier to hit. A file too large for the phone's memory fails on its own instead of closing the app, and one unreadable file no longer cancels a whole share. The themes no longer set the status and navigation bar colours Android 15 deprecates.
- TalkBack reads each action as a button ("Convert to PNG") and says which size is selected. With animations turned off, the actions sheet no longer springs, pops or spins.
- **Version 1.0.3.** TIFF files open: Android has no TIFF decoder, so every action offered for a TIFF used to fail with "invalid input". Morph now reads TIFFs itself (uncompressed, LZW, Deflate and PackBits; grey, RGB and RGBA at 8 or 16 bits). The app icon is the new gold-on-teal icon from the App Store.
- **Diwali, version 1.0.2.** From 5 to 15 November the home screen's card turns saffron and maroon, wishes you a happy Diwali, and lights a diya with twinkling sparkles (held still when animations are off). The rest of the year it's Morph's usual teal.
- **Every Mac action, version 1.0.1.** HEIC, TIFF, GIF and BMP; camera RAW (DNG and others developed by Android, CR3 and the rest from their full-size preview); MOV and GIF from video; WAV, AIFF, FLAC, OGG and OPUS; documents (DOCX, ODT, RTF, HTML, Markdown, TXT, PDF), subtitles and data tables; PDF text, merge, split and compress; Blur Faces, Hide Personal Info and Read QR; Snapshots, Normalize Loudness and Trim Silence; Remove Metadata for video and audio; Extract for zip and tar archives. Everything still runs on the phone, with no internet permission.
- The APKs on GitHub come one per phone CPU (arm64 for most phones, armv7 for older ones), since the on-device ML Kit models are native code.
- Recent jobs and settings stay out of Google's cloud backup.
- A result that can't be written to Downloads is reported instead of leaving an empty or hidden file.

### Website
- The demo on the homepage shows Morph itself: its four wheels and their keys (⇧ ⌘ ⌃ ⌥, or Shift, Ctrl, Ctrl+Shift and Alt on Windows), the real actions for each file, and a Mac desktop.

## 1.0.0 (2026-10-22)

### Everywhere
- **Teal Ink.** A new look: one flat brand color on cool neutrals, in place of the tangerine aura gradients and glows. The app icon is redrawn with Morph's own seven-drop mark; the old icon used an SF Symbol, which Apple's license doesn't allow in app icons.
- **Pick your color.** Settings offers Teal Ink, Ultramarine, Green, Magenta and Yellow, and the whole app recolors at once. Every option keeps labels readable (WCAG AA) in light and dark mode. The app icon stays Teal Ink.
- **A fuller first-launch guide.** New pages show where Morph works (on iPhone: the share sheet, Shortcuts and Siri, the icon's quick actions; on Android: the share sheet and photo picker) and let you choose a color, a size limit and a compression level before you start. The guide recolors as you pick.
- **Faster Compress.** Qualities are now tried on a 1024-pixel sample of full-resolution patches from across the photo, several at once, and the photo is encoded once at the winner. Same results as before, about 3× faster: a 2.3 MB photo takes 0.4 s instead of 1.5 s.
- **Size limit for Compress.** Choose no limit, a size from 20 KB to 5 MB, or type any size. With a limit, photos come out as JPG under it at the best quality that fits, ready for exam forms and job portals; a JPG that's already small enough is left alone. Videos fit too: the Mac uses ffmpeg when it's installed, iPhone steps down through export sizes, and Android picks a bitrate from the video's length.

### iPhone and iPad
- **Ready for the App Store:** a privacy manifest, the export-compliance flag, an opaque 1024 px icon, and Privacy and Help links in Settings.
- Compress Files in Shortcuts takes an optional size limit in KB.

### Android
- **Ready for Google Play:** a signed release bundle, the listing, graphics and policy answers. Morph has no internet access at all; the network permissions ML Kit would bring in are removed, and text recognition still works offline.
- Privacy and Help links in Settings, and menus and dialogs in Morph's colors instead of Material's default tones.

### Windows
- **First Windows app.** Morph sits in the taskbar corner. While dragging files from File Explorer or the desktop, tap Shift, Ctrl, Ctrl+Shift or Alt to open the Convert, Tools, Recipes or Actions wheel under the cursor, then drop on an action. The tray panel takes files too, and File Explorer's right-click menu gets **Open in Morph**.
- Settings, the welcome guide, colors, the size limit and compression levels match the Mac. The Actions wheel shares through Windows' share sheet, copies files or paths, moves or copies them, and opens Windows Terminal there.
- Ships as an installer for GitHub releases (x64 and Arm64, no admin prompt) and an MSIX bundle for the Microsoft Store. Windows 10 1809 or later.

### Website
- Privacy policy and support pages, linked from the footer and from the iPhone app.

## 0.2.0 (2026-10-14)

### Mac
- **New wheel.** Actions are glass petals around a glass hub, with a bar below for switching wheels that shows each wheel's keys. The highlighted petal lifts outward and fills with Morph's aura colors, and a soft aura glows through the gaps.
- **Tap-to-open drag shortcuts.** While dragging files, tapping a wheel's keys opens it; the wheel stays open after the keys are released. Tap another wheel's keys to switch, or press Esc to close. A wheel opens only for its exact keys, so holding ⇧⌘ never opens ⇧'s wheel.
- **Key combinations.** Each wheel can use a single key (⇧, ⌘, ⌥, ⌃ or Tab) or any combination of modifiers. Keys set in an earlier version carry over.
- **Actions wheel (⌥).** AirDrop, Messages, Mail, Copy, Copy Path, Move To…, Copy To… and Terminal. These act on the files themselves and are not recorded in history.
- **Motion and sound.** The wheel springs out of a drop when it opens and melts back into it when it closes. Moving between petals plays a short click, and running jobs show a liquid loader.
- **Welcome guide.** "How it works" plays through each wheel with its key lit up.
- **Liquid Glass** on buttons, pickers and the wheel on macOS 26, following the system's Clear or Tinted setting.
- The DMG is now named by version (`Morph-0.2.0.dmg`).

### iPhone and iPad
- **Shortcuts, Siri, Spotlight and the Action button.** Convert Images, Compress Files, Remove Metadata, Extract Text, Read QR Codes and Barcodes, Merge PDFs, Run Morph Action and Open in Morph.
- **Home-screen quick actions:** Convert Photos and Choose Files.
- **Liquid Glass** buttons, pickers and sheets on iOS 26.
- **New look.** A launch animation where a drop splits into the Morph mark, a drifting aura behind the home card (iOS 18 and later), a liquid loader while working and an aura check when done.

### Engine
- **Smarter compression.** Images are re-encoded at a range of qualities and the smallest version that still looks the same (by SSIM against the original) is kept; Light, Balanced and Strong set how strict "looks the same" is. JPEGs are written progressive. If a file can't get at least 5% smaller without looking worse, nothing is written and Morph says so instead of handing back a near-identical copy. Every result shows before → after sizes ("171 KB → 144 KB, 16% smaller") on the Mac, iPhone and command line.
- New `file` action group for app-supplied file actions, and a public `Action` initializer so apps can define their own.

## 0.1.0 (2026-10-09)

First release: menu bar app with a drag wheel, `morph` CLI, iOS and Android apps.

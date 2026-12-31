BloodNote VERSION for Linux

A quiet, minimal Markdown notes app. This is an early preview.

To start: unpack the whole folder and run ./bloodnote. Keep the fonts and lib
folders beside it.

To put it in your app menu, run ./install.sh. It installs for you alone, in
~/.local, and asks for no password. After that you can delete this folder.
"./install.sh remove" takes the app away again.

- It needs a 64-bit Intel or AMD processor with AVX2 (roughly 2013 or newer).
- It needs glibc 2.38 or newer: Ubuntu 24.04, Debian 13, Fedora 39, or an
  up-to-date Arch Linux or Omarchy.
- To copy and paste pictures, it needs wl-clipboard, or xclip on X11.

Your notes are plain .md files in the Notes folder in your home folder. To
update, unpack the new version and run its ./install.sh. Your notes and
settings stay, also when you remove BloodNote.

Keys, help and source code: https://github.com/akimess/BloodNote

# Own samples

Put one folder per sound here. The folder name is the Tidal sound name:

```
samples/
  bassslide/   01.wav  02.wav  03.wav
  vox/         hey.wav
```

```haskell
d1 $ s "bassslide:0 ~ bassslide:2 ~"
```

SuperDirt loads them at boot (`supercollider/startup.scd`). Audio files are git-ignored by default
because they get big. Use `git add -f samples/<name>` to version a small folder anyway.

# ZsmCompress

Converts a `.ZSM` file into the compressed ZSMComp format, which is played by the [ZSM Tinier](../../Libraries/ZsmPlayer) player.

The output only works when loaded at the bank and address it was compressed for, so these must match the player's settings.

For a track with PCM, use `ZsmCompressor.Compress()` in your `bmasm` file instead, as that also produces the code that plays each instrument. This tool doesn't output it.

```
zsmcompress -i AUDIO.ZSM -o AUDIO.ZSMCOMP.BIN [-b bank] [-a address]
```

| Option | Description |
| --- | --- |
| `-i`, `--input` | Input ZSM filename (required). |
| `-o`, `--output` | Output ZSMComp filename (required). |
| `-b`, `--bank` | Bank where the ZSMComp will be loaded (default: 1). |
| `-a`, `--address` | Address where the ZSMComp will be loaded (default: 40960, $A000). |

## Installing as a .NET global tool

Requires the .NET 10 SDK. From this folder:

```
dotnet pack -c Release
dotnet tool install --global --add-source ./nupkg ZsmCompress
```

`zsmcompress` is then available from any terminal.

## Updating

If you have bumped `<Version>` in `ZsmCompress.csproj`:

```
dotnet pack -c Release
dotnet tool update --global --add-source ./nupkg ZsmCompress
```

If the version hasn't changed, `update` does nothing, so uninstall and reinstall instead:

```
dotnet pack -c Release
dotnet tool uninstall --global ZsmCompress
dotnet tool install --global --add-source ./nupkg ZsmCompress
```

## Uninstalling

```
dotnet tool uninstall --global ZsmCompress
```

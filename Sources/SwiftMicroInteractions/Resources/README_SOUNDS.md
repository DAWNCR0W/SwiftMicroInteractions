# Sound Resources

SwiftMicroInteractions uses iOS system sounds by default, so custom sound files are **optional**.

## Default System Sounds

The library automatically maps interactions to appropriate iOS system sounds:

- `tap` / `click` → Keyboard tap sound (SystemSoundID: 1104)
- `pop` → SMS received sound (SystemSoundID: 1306)  
- `success` → Begin recording sound (SystemSoundID: 1111)
- `error` / `failure` → SMS sent sound (SystemSoundID: 1053)
- `warning` → Keyboard delete sound (SystemSoundID: 1106)
- `whoosh` → Mail sent sound (SystemSoundID: 1303)

## Adding Custom Sounds (Optional)

To use custom sounds instead of system sounds:

1. Add `.caf` format sound files to this Resources directory
2. Use the same filenames as listed above (e.g., `tap.caf`, `success.caf`)
3. The library will automatically use your custom sounds when available

### Creating CAF Files

Convert audio files to CAF format using Terminal:
```bash
afconvert -f caff -d LEI16 input.wav output.caf
```

### Recommended Sound Sources

1. **GarageBand**: Create simple custom sounds
2. **Free Sound Libraries**: 
   - Freesound.org
   - Zapsplat.com (free with account)
   - SoundBible.com
3. **System Sound Recorder**: Record iOS system sounds for consistency

## Note

The library works perfectly without any custom sound files. Only add custom sounds if you need specific audio feedback different from the iOS system sounds.
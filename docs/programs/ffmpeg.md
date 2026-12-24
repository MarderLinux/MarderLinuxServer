# ffmpeg

Plays, records and converts almost every video and sound.

```sh
sudo emperor install ffmpeg
```

```sh
ffprobe video.mkv                          # what is inside
ffmpeg -i video.mkv -c copy video.mp4      # other container, same quality
ffmpeg -i video.mp4 -vn -c:a libopus sound.opus
ffmpeg -ss 00:01:00 -t 30 -i video.mp4 -c copy part.mp4
```

The third command keeps only the sound. The last one cuts out 30 seconds after the first minute. It begins at the nearest place where cutting is possible.

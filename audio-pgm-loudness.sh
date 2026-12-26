#!/bin/bash
# v. 20261226.182818 - backup conflict default moves the old backup aside and backs up the current file
# v. 20261226.182629 - finish the normalize progress bar at 100% before printing OK
# v. 20261226.180400 - empty-audio question offers the printed suggestions; f processes answers already given and stops asking
# v. 20261226.160720 - yes/no questions use the arrow menu; Up/Down and the typed key both work
# v. 20261222.162357 - always keep a backup while normalizing; remove a temporary backup after the result is checked and accepted
# v. 20261220.075619 - empty-audio questions list every answer; f processes files already answered yes
# v. 20261220.073932 - ask about empty audio tracks file by file, in batches, and reprint that file's scan box
# v. 20261219.234851 - suggest and remove empty audio tracks after a full silence recheck; box files that have track notes when boxes is installed
# v. 20261206.173936 - early exit (ffmpeg missing) must not call cleanup helpers that are not defined yet
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261116.224800 - no blank line between question/prompt and arrow menu
# v. 20261116.154200 - fix progress ETA awk (missing printf arg broke left/at display)
# v. 20261116.160000 - multi-choice prompts use shared script_arrow_menu (Up/Down)
# v. 20261116.143700 - highlight (default) via shared script_echo_option; sync SCRIPT_USE_COLORS
# v. 20261116.135500 - yn prompts: [1]=Yes [2]=No alongside Y/N; colors menu shows 1/2
# v. 20261115.200000 - SUMMARY: Family-A chrome + Script/Version at top
# v. 20261111.210000 - normalize: live progress bar (ffmpeg -progress) like video-pgm-timelapse
# v. 20261016.090000 - a non-default NORMAL or TOO QUIET track is offered for loudnorm; the perfect default stays
# v. 20261016.084500 - when the default audio track is very quiet, suggest --default on a normal or loud track
# v. 20261016.084200 - GoPro timecode group is not a second copy of the audio tracks
# v. 20261016.083500 - a listed track with no loudness reading is NO DATA, not ERROR
# v. 20261016.081400 - suggest audio-pgm-swap-audio.sh when track 1 is very quiet and track 2 is not
# v. 20261016.080400 - measure every audio track; warn when a track is present but empty
# v. 20260928.180359 - originals move to name.ext.original-backup.ext and are skipped
# v. 20260928.144348 - rollback script: one key, no Enter (Y restore, N skip, Q stop)
# v. 20260928.143252 - FFmpeg 9 ffprobe: one value per stream so GoPro pass 2 does not map 0:aac
# v. 20260928.140213 - skip exclude prompt when a mask is given; write audio-pgm-loudness-rollback script
# v. 20260928.114410 - operands may be files, folders or masks; add --exclude
# v. 20260916.133341 - always print === Run settings === after the wizard, with Equivalent CLI
# v. 20260811.095711 - --history uses shared print_script_history from _script_header.sh
# v. 20260810.225413 - --history: paged changelog from header (more? default Y, 200s, q quits)
# v. 20260808.081906 - skip MP4 mp4s/Systems tracks (Tag mp4s incompatible with codec id 0)
# v. 20260806.204438 - per-file prompt: status/dB before filename; Selected: echo after answers
# v. 20260802.225739 - revert normalize when the result measures quieter than the original
# v. 20260802.224401 - fix aac "Unsupported channel layout 6 channels" (pin unspecified layouts)
# v. 20260801.162132 - GoPro order: swap trak boxes in moov (ffmpeg cannot copy or reorder tmcd)
# v. 20260801.161802 - fix pass3 handler metadata quoting (GoPro TCD was parsed as output file)
# v. 20260801.161343 - GoPro: pass2 MET-only then pass3 swap data streams for TCD/MET orde
# v. 20260801.161139 - GoPro pass2: MOV intermediate (tmcd copies to MOV, then remux MP4)
# v. 20260801.160914 - GoPro: two-pass remux with handler TCD map + ffprobe order verify
# v. 20260801.160042 - GoPro: single-pass tmcd+MET (-tag:d tmcd); drop broken two-pass remux
# v. 20260801.155625 - GoPro pass2: tmcd from pass1 write_tmcd, MET from source (fixes tag/order)
# v. 20260801.154820 - GoPro pass2: map TCD before MET (-tag:d gpmd); -write_tmcd 0 stops order swap
# v. 20260801.154133 - GoPro pass2: skip tmcd (cannot stream-copy to MP4); copy gpmd by index only
# v. 20260801.152430 - fix nameref circular ref in pass2 append (pass map_args name not map_ref)
# v. 20260801.152210 - GoPro two-pass remux: preserve data stream order (TCD then MET)
# v. 20260801.151801 - fix nameref circular ref; GoPro H21 firmware; always two-pass GoPro MP4
# v. 20260801.151444 - GoPro MP4: two-pass loudnorm + remux gpmd from source (single-pass drops MET)
# v. 20260801.150708 - GoPro MP4: map gpmd/MET by stream index (not handler_name); skip tmcd
# v. 20260801.145659 - fix stream probe (ffprobe flat keys); MP4 always uses safe/gopro mux
# v. 20260801.145558 - YouTube PERFECT prompt defaults to no [y/N/q]
# v. 20260801.145313 - fix MP4/GoPro mux when src is *.backup.deleteme (use dest ext for container)
# v. 20260801.144826 - GoPro MP4: preserve all data streams via handler map and -copy_unknown
# v. 20260801.144550 - normalize: map streams individually; skip MP4-unmappable timecode (tmcd) only
# v. 20260716.163224 - versioning format v. YYYYMMDD.HH24MISS

# 2026.12.26 - v. 0.5.73 - When a kept original backup is already there, the default answer moves that old backup aside under a dated name, moves the current file to the backup name, and normalizes it. y still deletes the old backup. k still keeps the old backup and normalizes in place. s still skips the file. A dated aside copy is left out of later scans.
# 2026.12.26 - v. 0.5.72 - While a file is normalized, the progress bar stays on one line and reaches 100% before OK is printed. The next line is not drawn until that bar has finished. A later file no longer prints the GoPro two-pass note left over from an earlier GoPro MP4.
# 2026.12.26 - v. 0.5.71 - The empty-audio question lists the suggestions printed for that file. Suggestion 1 rechecks and removes audio that is still empty. When the scan suggested a swap, the next suggestion runs audio-pgm-swap-audio.sh --order 2,1 --subtitles no. When the scan suggested a better default, the next suggestion runs --default N --subtitles no --languages all. The original is kept as the swap backup. n leaves the file. a does suggestion 1 for this file and the rest of the batch. f processes files already answered with suggestion 1, leaves this file and the files not answered yet, and stops asking. q processes those same answered files and quits. --drop-empty still removes every track that stays empty, without asking.
# 2026.12.26 - v. 0.5.70 - Yes/no questions use the shared arrow menu. Up/Down move the highlight,
#   Enter or Space accepts, and y, n, or q still answers at once. A read timeout still takes the default.
# 2026.12.22 - v. 0.5.69 - Before normalizing, always move the original aside so it can be restored. If originals are not kept with --save-original, that copy is temporary: name.ext.loudness-temp-backup.PID.ext. It is removed after the normalized result has been measured and accepted. A result that is quieter than the original, or that cannot be measured, is restored from the backup. A failed or interrupted normalization is restored too. If a quieter result cannot be restored, the file is counted as failed. Backups kept with --save-original stay after a successful normalization.
# 2026.12.20 - v. 0.5.68 - Each empty-audio question lists every answer on its own line. Y rechecks this file and removes audio that is still empty. n leaves the file. a does the same as Y for this file and the rest of the batch. f rechecks and removes files already answered yes in this batch, then asks the current file again. q stops after rechecking files already answered yes. --drop-empty still removes every track that stays empty, without asking. --scan-only only prints the suggestion. A non-interactive run without --drop-empty leaves empty tracks in place.
# 2026.12.20 - v. 0.5.67 - After the scan, an interactive run asks about empty audio one file at a time, in the same batches as normalization. Each question reprints that file's scan block. Y rechecks that file and removes tracks that are still empty. n leaves the file. a does the same as Y for this file and the rest of the batch. q stops; files already accepted in the batch are still rechecked. --drop-empty still removes every track that stays empty, without asking. --scan-only only prints the suggestion. A non-interactive run without --drop-empty leaves empty tracks in place.
# 2026.12.19 - v. 0.5.66 - An empty audio track is suggested for removal. The scan prints that suggestion under the file and leaves out the repeated WARNING line. When boxes is installed, a file with track lines or a suggestion is drawn in a box. After the scan, empty tracks are removed only when a full remeasure still finds peak and average at or below -70 dB. A file whose audio is entirely silent keeps the picture and loses the audio. --drop-empty does that without asking. --scan-only only prints the suggestion.
# 2026.12.06 - v. 0.5.65 - leaving before the loudness helpers exist (for example ffmpeg was declined) no longer prints "command not found" from the exit trap
# 2026.11.16 - v. 0.5.64 - Scan scope, normalize mode, colors, batch choices, and backup conflict menus use shared script_arrow_menu (Up/Down + Enter).
# 2026.11.16 - v. 0.5.63 - On Y/n prompts, [1]=Yes and [2]=No (same as Y/N); colors menu shows both.
# 2026.11.11 - v. 0.5.62 - While loudnorm runs, show a live progress bar on a TTY (percent, elapsed/total, speed, ETA) via ffmpeg -progress, same idea as video-pgm-timelapse; GoPro two-pass labels pass 1/2 and 2/2; non-TTY stays quiet
# 2026.10.16 - v. 0.5.61 - the file row follows the default track, so a PERFECT default hid a NORMAL second track from loudnorm. That second track is now offered on its own, and the default track is not filtered. Answering no to every file no longer aborts with an unbound variable
# 2026.10.16 - v. 0.5.60 - when the default audio track is empty or very quiet and another track is normal or loud, suggest audio-pgm-swap-audio.sh --default N (order unchanged, other streams stay)
# 2026.10.16 - v. 0.5.59 - ffprobe prints GoPro audio twice (timecode track group, then the streams). Count each stream index once, so a two-track file is not shown as four tracks
# 2026.10.16 - v. 0.5.58 - a track ffprobe lists, but ffmpeg returns no peak for, is NO DATA (in the file, nothing decoded), not ERROR. ERROR stays for an ffmpeg crash
# 2026.10.16 - v. 0.5.57 - when audio track 1 is empty or very quiet and audio track 2 is normal or loud, suggest audio-pgm-swap-audio.sh --order 2,1 --subtitles no (other streams, including GoPro telemetry, stay in order)
# 2026.10.16 - v. 0.5.56 - each audio track is measured; a track at or below -70 dB peak and average is EMPTY (present but silent) and is not loudnorm-filtered. The file row stays the default track, or the loudest track that is not empty
# 2026.09.28 - v. 0.5.55 - original is moved to name.ext.original-backup.ext (still opens on double-click); those files are left out of scan and normalize
# 2026.09.28 - v. 0.5.54 - rollback script waits for one key and does not need Enter: Y restores, N skips, Q stops; any other key is no
# 2026.09.28 - v. 0.5.53 - FFmpeg 9 ffprobe also prints timecode track-reference streams; keep one value per field so GoPro pass 2 maps numeric indexes only (not 0:aac)
# 2026.09.28 - v. 0.5.52 - a command-line mask skips the exclude question; a successful --save-original run writes audio-pgm-loudness-rollback-YYYYMMDD.HHMMSS.sh (one file per run, batch headings inside) to put backups back one file at a time
# 2026.09.28 - v. 0.5.51 - positional arguments may be files, folders, or masks (quote a mask so the shell does not expand it); --exclude MASK / LOUDNESS_EXCLUDE drops matches afterwards; interactive exclude prompt when none was given; --scan-only keeps those operands
# 2026.09.16 - v. 0.5.50 - startup: always print "=== Run settings ===" once the wizard is done — each option as given / env / prompted (with the selected value), plus an "Equivalent CLI:" line that reproduces the run non-interactively (rename.sh style); --print-cli-only keeps its own equivalent-command section
# 2026.07.04 - v. 0.5.49 - no media files: do not invent empty path (printf on empty array); exit cleanly
# 2026.06.26 - v. 0.5.48 - scan-percent prompt: one-line 1–100 help above [q/e]
# 2026.06.26 - v. 0.5.47 - scan STATUS NO_PROCESS when mean volume below --mean-skip-db (default -60 dB)
# 2026.06.26 - v. 0.5.46 - skip normalize when mean volume below threshold (default -60 dB); --force overrides
# 2026.06.26 - v. 0.5.45 - line-input prompts (scan %, batch size): q or e quits
# 2026.06.26 - v. 0.5.44 - prompts: timestamp only; script version stays in window title (not in prompt prefix)
# 2026.06.26 - v. 0.5.43 - fix nounset crash on colors prompt (string compare, not (( yes/no )))
# 2026.06.26 - v. 0.5.42 - interactive questions: dark green when --colors yes (prompts and menu headers)
# 2026.06.26 - v. 0.5.41 - MPEG-TS: no seek/-map on volumedetect; retry simple/full path if ffmpeg crashes
# 2026.06.26 - v. 0.5.40 - .ts: deeper ffprobe; ffmpeg -map 0:a:0; probe crash → ERROR not NO AUDIO
# 2026.06.24 - v. 0.5.39 - scan: optional middle-window sample % for files > 200 MiB (default 100% = full)
# 2026.06.23 - v. 0.5.38 - interactive prompts: default no timeout (wait forever); --timeout / LOUDNESS_READ_TIMEOUT
# 2026.06.23 - v. 0.5.37 - startup: print ffmpeg path and version
# 2026.06.18 - v. 0.5.36 - PuTTY/window title: script version at front of title ba
# 2026.06.18 - v. 0.5.35 - interactive prompts: include script version in timestamp prefix (PuTTY)
# 2026.06.18 - v. 0.5.34 - run summary: no [timestamp] prefix on summary lines
# 2026.06.18 - v. 0.5.33 - end-of-run and Ctrl-C summary (timing, scan/normalize stats)
# 2026.06.18 - v. 0.5.32 - batch NORMALIZING line: prefix with [YYYY.MM.DD HH:MM:SS]
# 2026.06.16 - v. 0.5.31 - before normalize: estimate disk need (+15%), show free space, warn if low
# 2026.06.18 - v. 0.5.30 - after scan: rephrase normalize offer (proceed with loudnorm, not meta “after scan”)
# 2026.06.18 - v. 0.5.29 - normalize progress: 3-line layout (Normalizing: / path / OK)
# 2026.06.18 - v. 0.5.28 - normalize OK label green when --colors yes
# 2026.06.18 - v. 0.5.27 - Y/n prompt hint: UP/DOWN instead of Unicode arrows
# 2026.06.18 - v. 0.5.26 - do not abort scan flow for NO AUDIO files (still offer normalize)
# 2026.06.17 - v. 0.5.25 - scan table: center column headers (FILE, MAX_VOLUME, …)
# 2026.06.17 - v. 0.5.24 - Y/n prompts: arrow up=yes, arrow down=no (↑ yes, ↓ no hint)
# 2026.06.17 - v. 0.5.23 - Files to scan: show count by extension (mp4, avi, ...)
# 2026.06.17 - v. 0.5.22 - offer-normalize prompt moved to after scan (with summary visible)
# 2026.06.17 - v. 0.5.21 - legend: do not color PERFECT label (scan table rows still green)
# 2026.06.17 - v. 0.5.20 - fix terminal colors: use ANSI bytes, not \\e in printf %b
# 2026.06.17 - v. 0.5.19 - prompt menus: default option letter uppercase only
# 2026.06.17 - v. 0.5.18 - terminal colors option (--colors); PERFECT rows green in scan table
# 2026.06.17 - v. 0.5.17 - dB: print 0.0 not -0.0; classes prompt no timeout; per-file default Y/N by class
# 2026.06.17 - v. 0.5.16 - print elapsed time after each normalize (ffmpeg)
# 2026.06.17 - v. 0.5.15 - fix nounset: quote yes/no in batch_selected array appends
# 2026.06.17 - v. 0.5.14 - batch prompt summary: align counter columns
# 2026.06.17 - v. 0.5.13 - fix batch-size prompt false failure (exit status 1 when not --print-cli-only)
# 2026.06.17 - v. 0.5.12 - fix empty normalize queue after sort; guard batch loop on total=0
# 2026.06.17 - v. 0.5.11 - --classes filter for normalize candidates (n/t/p abbreviations)
# 2026.06.17 - v. 0.5.10 - trim extra blank lines between interactive prompts and scan table
# 2026.06.17 - v. 0.5.9 - scan table: Unicode display-width columns (terminal-safe)
# 2026.06.17 - v. 0.5.8 - scan table: column dash gaps; fixed-width dB alignment
# 2026.06.17 - v. 0.5.7 - batch normalize prompts (like ffmpeg-voice): ask N, then process
# 2026.06.17 - v. 0.5.6 - prompt brackets: default letter capital; read timeout 10 min
# 2026.06.17 - v. 0.5.5 - scan scope: current directory or subdirectories (--scope)
# 2026.06.17 - v. 0.5.4 - interactive normalize prompt defaults to YouTube
# 2026.06.17 - v. 0.5.3 - --scan-only: measure cwd non-interactively, no normalize
# 2026.06.17 - v. 0.5.2 - CLI flags skip startup/wizard prompts on a TTY (-y batch)
# 2026.06.17 - v. 0.5.1 - Ctrl-C: remove temp output, restore *.backup.deleteme if moved aside
# 2026.06.17 - v. 0.5.0 - --print-cli-only; window title [cwd] script argv; prompt timestamps
# 2026.06.17 - v. 0.4.5 - normalize queue processed in alphabetical orde
# 2026.06.17 - v. 0.4.4 - interactive backup conflict: replace, keep, or skip
# 2026.06.16 - v. 0.4.3 - per-file [D] normalize rest of directory (was [R] rest of batch)
# 2026.06.16 - v. 0.4.2 - prompt timestamps in square brackets for readability
# 2026.06.16 - v. 0.4.1 - backup: move original to *.backup.deleteme (not timestamped copy)
# 2026.06.16 - v. 0.4.0 - YouTube mode: optional include PERFECT; [R] normalize rest in batch
# 2026.06.16 - v. 0.3.12 - fix normalize temp path: name.tmp.PID.ext (ffmpeg muxer detection)
# 2026.06.16 - v. 0.3.11 - backup originals as name_YYYYMMDD_HHMMSS.ext (not name.ext_timestamp)
# 2026.06.16 - v. 0.3.10 - interactive backup prompt defaults to yes
# 2026.06.16 - v. 0.3.9 - optional backup originals as name.ext_YYYYMMDD_HHMMSS before normalize
# 2026.06.16 - v. 0.3.8 - normalize all audio tracks; copy video, subtitles, metadata, other streams
# 2026.06.16 - v. 0.3.7 - fix MP4 normalize: map streams, re-encode audio (aac); show ffmpeg errors
# 2026.06.16 - v. 0.3.6 - offer normalize for NORMAL and TOO_QUIET; skip only PERFECT
# 2026.06.16 - v. 0.3.5 - after normalize: print max/mean volume before and afte
# 2026.06.16 - v. 0.3.4 - FILE column capped at 150 chars (shorter when names are shorter)
# 2026.06.16 - v. 0.3.3 - startup “offer normalize after scan?” defaults to yes
# 2026.06.16 - v. 0.3.2 - scan table: right-align MAX/MEAN dB columns (decimal aligned, not minus)
# 2026.06.16 - v. 0.3.1 - normalize prompts default N; [Q] quit on normalize-related prompts
# 2026.06.16 - v. 0.3.0 - no CLI flags: interactive startup; stream scan rows one-by-one (no hang)
# 2026.06.16 - v. 0.2.2 - legend: indent PERFECT dB range one column (leading minus on other rows)
# 2026.06.16 - v. 0.2.1 - align classification legend columns (label / dB / description)
# 2026.06.16 - v. 0.2 - dB cheat-sheet categories; optional loudnorm (standard / youtube-style); preserve mtime
# 2026.06.16 - v. 0.1 - initial release: scan cwd for audio/video; ffmpeg volumedetect; flag too-silent files
#
# audio-pgm-loudness.sh
#
# Scan media loudness (ffmpeg volumedetect) and optionally loudnorm-normalize.
# --history (via _script_header.sh) prints the header changelog.
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [--history] [--no_startup_delay]
       [-n standard|youtube|none] [-y] [--colors yes|no] [--scope current|subdirs]
       [--exclude MASK] [--batch-size N] [--classes SPEC] [--timeout SEC]
       [--scan-only] [--drop-empty] [--scan-percent N] [--scan-percent-min-mb N]
       [--mean-skip-db DB|off] [--force] [--print-cli-only]
       [-- FILE|DIR|MASK ...]

Scan for audio and video files and measure loudness with ffmpeg volumedetect
(video is ignored for speed). Each file is classified by peak level (max_volume):

  PERFECT (0.0 to -2.0 dB)     Already near digital maximum — do not normalize.
  NORMAL  (-2.0 to -6.0 dB)    Usually fine; normalize only if you want louder mix.
  TOO QUIET (-6.0 dB or lower) Prime candidates for loudnorm (quiet dialogue).
  NO_PROCESS (mean below --mean-skip-db, default -60 dB)
                       Very low average level — not normalized unless you
                       answer Yes per file, or pass --force (with -y on CLI).
  EMPTY (per track)  Peak and average both at or below -70 dB. The track
                       exists but has no usable signal. Listed under the file
                       when there is more than one audio track, and not
                       loudnorm-filtered. The file row uses the default track,
                       or the loudest track that is not empty.

Optionally normalize selected classification groups in place (original
modification time kept). By default NORMAL and TOO QUIET are candidates;
PERFECT is optional (YouTube mode or --classes / --include-perfect).
NO_PROCESS files are excluded unless --force is set.

Supported extensions (case-insensitive):
  Video: .avi .mp4 .mkv .mov .wmv .mpeg .mpg .m4v .webm .ts
  Audio: .mp3 .flac .wav .m4a .aac .ogg .opus .wma

Arguments that are not options choose what is scanned. Each one is:

  an existing file     Included when it has a supported media extension.
                       Other files are skipped, with one summary note.
  an existing folder   Media files in that folder. --scope subdirs also
                       enters its subfolders; otherwise only the folder itself.
  a mask (* ? or [)    Used when that argument is not an existing file o
                       folder (quote it so the shell does not expand it).
                       Matched case-insensitively. Without "/", the mask
                       matches the file name at any depth in the scope;
                       with "/", it matches the relative path (* matches
                       across "/").
  anything else        Error: not found.

Several arguments are combined (a file is taken if it matches any of them).
Without them, every supported media file is discovered in the working
directory — current folder only by default, or the whole tree with --scope
subdirs (interactive default: subdirs).

--exclude is applied last, including to files you named. It does not turn
off the interactive wizard. In interactive mode, when no file mask and no
--exclude mask was given, the script asks for an exclude mask after the
file list is known (Enter keeps them all; if the mask matches every file,
it asks again). A mask already on the command line skips that question.

When no command-line options are given (FILE, DIR, and MASK arguments, and
--exclude / --timeout, do not count as options), the script runs in
interactive mode: it asks about terminal colors and scan scope (skipped when
you named only files, because scope does not apply), how much
of each large file to scan (middle window, default 100%), whether to scan, and
(after results are shown) whether to offer normalization. Each result row is
printed as soon as that file is measured. With --colors yes, PERFECT rows are
green in the scan table. After each interactive answer a timestamped
"Selected:" line records the resolved choice. Per-file normalize prompts put
status/max/mean before the filename for easier scanning.

Normalization (non-PERFECT by default; PERFECT is never offered for standard mode):
  standard   ffmpeg loudnorm (default filter parameters)
  youtube    loudnorm=I=-16:TP=-1.0:LRA=11  (YouTube-style targets; can include PERFECT)

Video files: loudnorm on every audio track; video, subtitles, chapters, metadata,
and other non-audio streams are copied. Audio is re-encoded (AAC for MP4/MKV, etc.).
Audio tracks with an unspecified channel layout are pinned to the default layout fo
their channel count; the native aac encoder rejects layouts like "6 channels".
If the normalized file measures a lower mean than the original, the change is pointless
and gets reverted from the backup and counted as "reverted".
Before normalizing, the original is always moved aside. With --save-original, it stays
as name.ext.original-backup.ext. Otherwise it is a temporary backup,
name.ext.loudness-temp-backup.PID.ext, removed after the result has been measured
and accepted. A result that cannot be measured is restored from the backup.
A failed normalization restores the original from the backup.
MP4: streams are mapped by index; unmappable data (tmcd, MPEG-4 Systems mp4s, othe
codec-id-0 bin_data) is skipped so the muxer does not fail with tag errors.
GoPro MP4: pass1 loudnorm v/a; pass2 remuxes MET from source and lets ffmpeg rebuild the
timecode track; a final moov trak swap restores TCD at #2 and MET at #3.
After a successful in-place replace, the output file gets the original timestamps
(mtime/atime) back via touch -r.

Optionally keep each original after normalizing (delete *.original-backup.<ext> when satisfied):
  e.g. clip.mp4 -> clip.mp4.original-backup.mp4   (same directory; double-click still opens it)
  Without that choice, the original is still kept in a temporary backup while the
  result is produced and checked, and that temporary backup is removed afterwards.
  If that backup path already exists, interactive mode explains the conflict and
  offers to replace the old backup, keep it and normalize in place, or skip.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
                       When stdout is a TTY, shows one screen at a time;
                       More? [Y/n/q] (default Yes, 200s timeout, q quits;
                       answer is read from /dev/tty). Piped stdout: full dump.
  -n, --normalize MODE none|standard|youtube
                       Normalize eligible files (default: ask when interactive,
                       skip when not interactive unless -n is set).
  -y, --yes            Do not ask per file; normalize every eligible file when
                       -n standard or -n youtube is selected (except files
                       with mean volume below --mean-skip-db unless --force).
                       With any CLI option, startup wizard prompts are also skipped
                       (--timeout and --exclude do not count).
  --force              With -y or non-interactive normalize, also process files
                       whose mean volume is below --mean-skip-db. Interactive
                       per-file prompts still default to [N] for those files.
  --save-original      Keep each original as name.ext.original-backup.ext after
                       normalizing (skip the interactive backup question).
                       Without this option, a temporary backup is still made
                       and is removed after the result is checked and accepted.
                       Each file that stays normalized is appended to
                       audio-pgm-loudness-rollback-YYYYMMDD.HHMMSS.sh in the
                       start directory (one script per run, grouped by batch).
                       Run that script later to put backups back, one file
                       at a time. It asks only when both the modified file
                       and the backup are still there. One key, no Enter:
                       Y restores, N skips, Q stops (any other key skips).
  --replace-backup     When *.original-backup.<ext> already exists, remove it and move
                       the current file aside (non-interactive; no prompt).
  --print-cli-only     Interactive dry-run: answer the usual prompts but do not
                       scan, normalize, or modify any file. Prints an equivalent
                       non-interactive command at the end.
  --scan-only          Measure loudness only; no prompts and no normalization
                       (exit 0 when scan completes). FILE, DIR, and MASK
                       arguments still limit what is measured.
  --drop-empty         After the scan, remove audio tracks that are still empty
                       on a full remeasure. Without this option, an interactive
                       run reprints each file that has an empty track and asks
                       about that file, in batches. Each question lists the
                       suggestions printed for that file. 1 rechecks the file
                       and removes tracks that are still empty. When the scan
                       suggested a swap or a better default, the next numbers
                       run that audio-pgm-swap-audio.sh command for this file
                       and keep the original as the swap backup. n leaves the
                       file. a does suggestion 1 for this file and the rest of
                       the batch. f processes files already answered with
                       suggestion 1, leaves this file and the files not answered
                       yet, and stops asking. q processes those answered files
                       and quits. --scan-only never removes tracks. A
                       non-interactive run without --drop-empty leaves empty
                       tracks in place.
  --scan-percent N     Fraction of each large file to measure (1–100; default 100).
                       Values below 100 scan the middle portion only (e.g. 50 scans
                       from 25% to 75% of duration). Applies only to files large
                       than --scan-percent-min-mb; smaller files are always full.
  --scan-percent-min-mb N
                       Size threshold in MiB for partial scan (default 200).
  --mean-skip-db DB|off
                       Skip normalization when mean_volume is below DB dB
                       (default -60). Use off to disable. Interactive prompts
                       default to [N]; --force overrides skip on CLI / -y runs.
  --scope current|subdirs
                       current = files in cwd only; subdirs = cwd and all
                       subfolders (skip the interactive scope question).
                       Also applies to folder and mask arguments. Ignored
                       when every operand is an existing file.
  --exclude MASK       Skip files matching MASK (repeatable). Same matching
                       rules as a mask argument. Applied after files, folders,
                       and masks are collected, so it can also drop a file you
                       named. Does not turn off the startup wizard.
                       LOUDNESS_EXCLUDE is the same, with masks separated by
                       ";". --exclude overrides LOUDNESS_EXCLUDE.
  --batch-size N       Per-file normalize prompts: ask N files at a time before
                       processing (default 50; skip the interactive batch question).
  --colors yes|no      Use terminal colors (skip the interactive colors question).
                       When enabled, PERFECT rows in the scan table are green.
  --timeout SEC        Seconds to wait for an interactive answer before using the
                       shown default (0 = wait forever; default 0). Same as
                       LOUDNESS_READ_TIMEOUT. Alias: --read-timeout.
  --classes SPEC       Normalization candidates by class (scan still measures all).
                       SPEC is comma-separated and/or concatenated letters:
                       n=normal, t or q=too-quiet, p=perfect, a or all=all three.
                       Default: n,t (NORMAL + TOO QUIET). Examples: --classes t
                       --classes n,t,p  LOUDNESS_CLASSES=n,q
  --include-perfect    Include PERFECT in candidate classes (same as adding p to
                       --classes; with -n youtube; skipped when -n standard).
  --no_startup_delay   Skip random startup delay when run non-interactively
                       (see _script_header.sh).
  -- FILE|DIR|MASK     Operands (use when a name starts with -).

Interactive normalization prompts (per file, in batches like ffmpeg-voice.sh):
  Ask about up to N files (batch size, default 50), then normalize only the
  files you selected in that batch before the next batch of prompts.
  On a TTY, each loudnorm ffmpeg run shows a live progress bar (percent,
  elapsed/total, speed, ETA); GoPro two-pass files label pass 1/2 and 2/2.
  Per-file line: (STATUS, max … dB, mean … dB) Normalize: path? — status and
  levels come before the filename. After each answer a "Selected:" line with
  timestamp records the choice. Default Y for NORMAL/TOO QUIET, N for PERFECT
  or NO_PROCESS:
  [Y]/[n] yes/no, [d] rest of directory, [a] all remaining in batch,
  [f] finish batch (normalize selected; stop asking), [g] normalize selected and
  skip all further prompts, [q] quit.
  Backup conflict: [m] move the old backup aside, back up the current file,
  then normalize (default), [y] delete the old backup and move the current
  file aside, [k] keep the old backup and normalize in place, [s] skip file,
  [q] quit.
  Yes/no prompts also accept UP arrow (yes) and DOWN arrow (no); Enter uses
  the default shown in brackets.

Environment:
  LOUDNESS_NORMALIZE        Same as -n / --normalize (CLI overrides).
  LOUDNESS_SAVE_ORIGINAL    1 = move originals to name.ext.original-backup.ext (same as --save-original).
  LOUDNESS_INCLUDE_PERFECT  1 = with youtube mode, include PERFECT files (same as
                              --include-perfect).
  LOUDNESS_REPLACE_BACKUP   1 = remove existing *.original-backup.<ext> before moving
                              aside (same as --replace-backup).
  LOUDNESS_BACKUP_ON_CONFLICT  Non-interactive when backup exists: replace, keep
                              (normalize in place; default), or skip.
  LOUDNESS_SCAN_SCOPE       current or subdirs (same as --scope).
  LOUDNESS_EXCLUDE          Exclude masks separated by ";" (same as repeating
                              --exclude). Overridden when --exclude is passed.
  LOUDNESS_BATCH_SIZE       Batch size for per-file normalize prompts (same as
                              --batch-size; default 50).
  LOUDNESS_CLASSES          Candidate classes for normalization (same as --classes).
                              n/normal, t or q/too-quiet, p/perfect; default n,t.
  LOUDNESS_READ_TIMEOUT     Seconds to wait for an interactive prompt before using
                              the shown default (same as --timeout; default 0 =
                              wait forever).
  LOUDNESS_SCAN_PERCENT     Scan sample size 1–100 (same as --scan-percent; default 100).
  LOUDNESS_SCAN_PERCENT_MIN_MB
                              Partial-scan size threshold in MiB (same as
                              --scan-percent-min-mb; default 200).
  LOUDNESS_MEAN_SKIP_DB       Mean-volume skip threshold in dB (same as
                              --mean-skip-db; default -60; off/empty disables).
  LOUDNESS_FORCE              1 = same as --force (CLI overrides).
  LOUDNESS_USE_COLORS       yes or no (same as --colors). Interactive default: yes.

Exit status:
  0  Scan OK and (if requested) normalization finished without failures.
  1  Errors, or eligible files remain after a scan-only run (no normalize),
     except with --scan-only (always 0 after a successful scan).

Examples:
  cd /path/to/clips && $(script_live_basename)
  cd /path/to/clips && $(script_live_basename) --scan-only
  cd /path/to/tree && $(script_live_basename) --scan-only --scope subdirs --scan-percent 50
  $(script_live_basename) -n youtube -y --save-original --colors yes
  $(script_live_basename) --print-cli-only
  $(script_live_basename) -n standard -- quiet_interview.mkv
  $(script_live_basename) clip1.mp4 clip2.mkv
  $(script_live_basename) --scope subdirs '*GoPro*' --scan-only
  $(script_live_basename) wywiady/ --exclude '*Proxy*'
  $(script_live_basename) --scope subdirs --exclude '*_old*' --exclude 'backup/*'
  bash audio-pgm-loudness-rollback-20260928.135912.sh
  $(script_live_basename) --history --no_startup_delay
EOF
}

LOUDNESS_INVOCATION_CWD="$(pwd -P 2>/dev/null || pwd)"
LOUDNESS_ORIGINAL_ARGV=( "$0" "$@" )
LOUDNESS_WINDOW_TITLE_PUSHED=0

NORMALIZE_MODE="${LOUDNESS_NORMALIZE:-}"
NORMALIZE_MODE_CLI=0
AUTO_YES=0
LOUDNESS_FORCE="${LOUDNESS_FORCE:-0}"
LOUDNESS_FORCE_CLI=0
LOUDNESS_MEAN_SKIP_DB="${LOUDNESS_MEAN_SKIP_DB:--60}"
LOUDNESS_MEAN_SKIP_DB_CLI=0
CLI_FILES=()
CLI_FILE_OPERANDS=()
CLI_DIR_OPERANDS=()
CLI_MASK_OPERANDS=()
LOUDNESS_EXCLUDE_MASKS=()
LOUDNESS_EXCLUDE_CLI=0
LOUDNESS_EXCLUDE_FROM_ENV=0
LOUDNESS_EXCLUDE_PROMPTED=0
LOUDNESS_SKIPPED_NONMEDIA=0
LOUDNESS_SKIPPED_ORIGINAL_BACKUP=0
LOUDNESS_MATCHED_BEFORE_EXCLUDE=0
LOUDNESS_EXCLUDED_COUNT=0
LOUDNESS_ROLLBACK_PATH=""
LOUDNESS_ROLLBACK_BATCH=0
LOUDNESS_ROLLBACK_BATCH_WRITTEN=0
LOUDNESS_ROLLBACK_COUNT=0
ANY_CLI_OPTIONS=0
PRINT_CLI_ONLY=0
SCAN_ONLY=0
LOUDNESS_DROP_EMPTY=0
LOUDNESS_DROP_EMPTY_CLI=0
LOUDNESS_USE_BOXES=0
LOUDNESS_BLOCK_EXTRA=0
LOUDNESS_BLOCK_LINES=()
LOUDNESS_SCAN_SCOPE="${LOUDNESS_SCAN_SCOPE:-}"
LOUDNESS_SCAN_SCOPE_CLI=0
LOUDNESS_SCAN_PERCENT="${LOUDNESS_SCAN_PERCENT:-100}"
LOUDNESS_SCAN_PERCENT_CLI=0
LOUDNESS_SCAN_PERCENT_MIN_MB="${LOUDNESS_SCAN_PERCENT_MIN_MB:-200}"
LOUDNESS_SCAN_PERCENT_MIN_MB_CLI=0
LOUDNESS_SCAN_PERCENT_MIN_BYTES=0
LOUDNESS_SCAN_PARTIAL_MIN_SEC="${LOUDNESS_SCAN_PARTIAL_MIN_SEC:-1}"
LOUDNESS_BATCH_SIZE="${LOUDNESS_BATCH_SIZE:-}"
LOUDNESS_BATCH_SIZE_CLI=0
BATCH_SIZE=50
LOUDNESS_CLASSES="${LOUDNESS_CLASSES:-}"
LOUDNESS_CLASSES_CLI=0
LOUDNESS_CLASSES_RESOLVED=0
LOUDNESS_CLASS_NORMAL=0
LOUDNESS_CLASS_TOO_QUIET=0
LOUDNESS_CLASS_PERFECT=0
LOUDNESS_USE_COLORS="${LOUDNESS_USE_COLORS:-}"
LOUDNESS_COLORS_CLI=0
LOUDNESS_READ_TIMEOUT_CLI=0
LOUDNESS_BATCH_CHOICE_DECISION=""
LOUDNESS_BATCH_CHOICE_ACTION=""
LOUDNESS_SAVE_ORIGINAL="${LOUDNESS_SAVE_ORIGINAL:-0}"
LOUDNESS_SAVE_ORIGINAL_CLI=0
LOUDNESS_SAVE_ORIGINAL_ASKED=0
LOUDNESS_INCLUDE_PERFECT="${LOUDNESS_INCLUDE_PERFECT:-0}"
LOUDNESS_INCLUDE_PERFECT_CLI=0
LOUDNESS_REPLACE_BACKUP="${LOUDNESS_REPLACE_BACKUP:-0}"
LOUDNESS_REPLACE_BACKUP_CLI=0
LOUDNESS_BACKUP_ON_CONFLICT="${LOUDNESS_BACKUP_ON_CONFLICT:-}"
NORMALIZE_DIR=""
declare -a CLI_SELECTED_FILES=()
CLI_BUILD_ALL_YES=1
CLI_BUILD_NOTES=()

# --- parse options (header sourced first so -v can call print_version_banner) ---
HEADER_EXTRA_ARGS=()
for _apl_a in "$@"; do
  [[ "$_apl_a" == --no_startup_delay ]] && HEADER_EXTRA_ARGS+=(NO_STARTUP_DELAY)
done
. "${profile_location_dir:-$HOME}/bin/_script_header.sh" "${HEADER_EXTRA_ARGS[@]}"

while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help)
      show_help
      exit 0
      ;;
    -v|--version)
      print_version_banner
      exit 0
      ;;
    --history)
      print_script_history
      exit 0
      ;;
    --no_startup_delay)
      ANY_CLI_OPTIONS=1
      shift
      ;;
    -n|--normalize)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --normalize" >&2; exit 1; }
      NORMALIZE_MODE="$2"
      NORMALIZE_MODE_CLI=1
      shift 2
      ;;
    -y|--yes)
      ANY_CLI_OPTIONS=1
      AUTO_YES=1
      shift
      ;;
    --save-original)
      ANY_CLI_OPTIONS=1
      LOUDNESS_SAVE_ORIGINAL=1
      LOUDNESS_SAVE_ORIGINAL_CLI=1
      shift
      ;;
    --include-perfect)
      ANY_CLI_OPTIONS=1
      LOUDNESS_INCLUDE_PERFECT=1
      LOUDNESS_INCLUDE_PERFECT_CLI=1
      shift
      ;;
    --replace-backup)
      ANY_CLI_OPTIONS=1
      LOUDNESS_REPLACE_BACKUP=1
      LOUDNESS_REPLACE_BACKUP_CLI=1
      shift
      ;;
    --print-cli-only)
      ANY_CLI_OPTIONS=1
      PRINT_CLI_ONLY=1
      shift
      ;;
    --scan-only)
      ANY_CLI_OPTIONS=1
      SCAN_ONLY=1
      shift
      ;;
    --drop-empty)
      ANY_CLI_OPTIONS=1
      LOUDNESS_DROP_EMPTY=1
      LOUDNESS_DROP_EMPTY_CLI=1
      shift
      ;;
    --scan-percent)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --scan-percent" >&2; exit 1; }
      LOUDNESS_SCAN_PERCENT="$2"
      LOUDNESS_SCAN_PERCENT_CLI=1
      shift 2
      ;;
    --scan-percent-min-mb)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --scan-percent-min-mb" >&2; exit 1; }
      LOUDNESS_SCAN_PERCENT_MIN_MB="$2"
      LOUDNESS_SCAN_PERCENT_MIN_MB_CLI=1
      shift 2
      ;;
    --mean-skip-db)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --mean-skip-db" >&2; exit 1; }
      case "${2,,}" in
        off|no|none|disable|disabled) LOUDNESS_MEAN_SKIP_DB="" ;;
        *) LOUDNESS_MEAN_SKIP_DB="$2" ;;
      esac
      LOUDNESS_MEAN_SKIP_DB_CLI=1
      shift 2
      ;;
    --force)
      ANY_CLI_OPTIONS=1
      LOUDNESS_FORCE=1
      LOUDNESS_FORCE_CLI=1
      shift
      ;;
    --exclude)
      # Passive modifier: do NOT set ANY_CLI_OPTIONS so the interactive wizard stays on.
      [[ $# -ge 2 ]] || { echo "Missing value for --exclude" >&2; exit 1; }
      if [[ -z "${2//[[:space:]]/}" ]]; then
        echo "Empty value for --exclude" >&2
        exit 1
      fi
      LOUDNESS_EXCLUDE_MASKS+=( "$2" )
      LOUDNESS_EXCLUDE_CLI=1
      shift 2
      ;;
    --scope)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --scope" >&2; exit 1; }
      case "${2,,}" in
        current|c) LOUDNESS_SCAN_SCOPE=current ;;
        subdirs|s) LOUDNESS_SCAN_SCOPE=subdirs ;;
        *)
          echo "Invalid value for --scope: $2 (use current or subdirs)" >&2
          exit 1
          ;;
      esac
      LOUDNESS_SCAN_SCOPE_CLI=1
      shift 2
      ;;
    --batch-size)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --batch-size" >&2; exit 1; }
      case "$2" in
        *[!0-9]*|'') echo "Invalid value for --batch-size: $2 (use a positive integer)" >&2; exit 1 ;;
        0*) echo "Invalid value for --batch-size: $2 (use a positive integer)" >&2; exit 1 ;;
        *) LOUDNESS_BATCH_SIZE="$2" ;;
      esac
      LOUDNESS_BATCH_SIZE_CLI=1
      BATCH_SIZE="$LOUDNESS_BATCH_SIZE"
      shift 2
      ;;
    --timeout|--read-timeout)
      # Passive modifier: do NOT set ANY_CLI_OPTIONS so interactive wizard stays on.
      [[ $# -ge 2 ]] || { echo "Missing value for --timeout" >&2; exit 1; }
      case "$2" in
        ''|*[!0-9]*) echo "Invalid value for --timeout: $2 (use a non-negative integer; 0 = wait forever)" >&2; exit 1 ;;
      esac
      LOUDNESS_READ_TIMEOUT="$2"
      LOUDNESS_READ_TIMEOUT_CLI=1
      shift 2
      ;;
    --classes)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --classes" >&2; exit 1; }
      LOUDNESS_CLASSES="$2"
      LOUDNESS_CLASSES_CLI=1
      shift 2
      ;;
    --colors)
      ANY_CLI_OPTIONS=1
      [[ $# -ge 2 ]] || { echo "Missing value for --colors" >&2; exit 1; }
      case "${2,,}" in
        yes|y|1|true) LOUDNESS_USE_COLORS=yes ;;
        no|n|0|false) LOUDNESS_USE_COLORS=no ;;
        *)
          echo "Invalid value for --colors: $2 (use yes or no)" >&2
          exit 1
          ;;
      esac
      LOUDNESS_COLORS_CLI=1
      shift 2
      ;;
    --)
      shift
      CLI_FILES+=( "$@" )
      break
      ;;
    -*)
      echo "Unknown argument: $1" >&2
      echo "Try: $(script_live_basename) --help" >&2
      exit 1
      ;;
    *)
      CLI_FILES+=( "$1" )
      shift
      ;;
  esac
done

case "${NORMALIZE_MODE,,}" in
  ''|none|standard|youtube) ;;
  *)
    echo "Invalid --normalize / LOUDNESS_NORMALIZE: ${NORMALIZE_MODE}" >&2
    echo "Use: none, standard, or youtube" >&2
    exit 1
    ;;
esac
NORMALIZE_MODE="${NORMALIZE_MODE,,}"

case "${LOUDNESS_SAVE_ORIGINAL,,}" in
  1|yes|true|y) LOUDNESS_SAVE_ORIGINAL=1 ;;
  *)          LOUDNESS_SAVE_ORIGINAL=0 ;;
esac

case "${LOUDNESS_INCLUDE_PERFECT,,}" in
  1|yes|true|y) LOUDNESS_INCLUDE_PERFECT=1 ;;
  *)          LOUDNESS_INCLUDE_PERFECT=0 ;;
esac

case "${LOUDNESS_REPLACE_BACKUP,,}" in
  1|yes|true|y) LOUDNESS_REPLACE_BACKUP=1 ;;
  *)          LOUDNESS_REPLACE_BACKUP=0 ;;
esac

case "${LOUDNESS_FORCE,,}" in
  1|yes|true|y) LOUDNESS_FORCE=1 ;;
  *)          LOUDNESS_FORCE=0 ;;
esac

if (( SCAN_ONLY && PRINT_CLI_ONLY )); then
  echo 'ERROR: --scan-only and --print-cli-only cannot be used together.' >&2
  exit 1
fi

if (( SCAN_ONLY )); then
  if [[ -n "$NORMALIZE_MODE" && "$NORMALIZE_MODE" != none ]]; then
    echo "NOTE: --scan-only ignores -n ${NORMALIZE_MODE} (no normalization)." >&2
  fi
  NORMALIZE_MODE=none
fi

# No "real" flags (FILE/DIR/MASK operands, --exclude, and --timeout are OK):
# presume interactive prompts and streaming scan.
PRESUME_INTERACTIVE=0
(( ! ANY_CLI_OPTIONS )) && PRESUME_INTERACTIVE=1
(( PRINT_CLI_ONLY )) && PRESUME_INTERACTIVE=1

loudness_prompt_ts() {
  printf '[%s]' "$(date '+%Y.%m.%d %H:%M:%S')"
}

# Echo a short, timestamped confirmation of what the user just chose.
loudness_print_selected() {
  printf '%s Selected: %s\n' "$(loudness_prompt_ts)" "$*"
}

if [[ -f "${BASH_SOURCE[0]}" ]]; then
  chmod 700 "${BASH_SOURCE[0]}" 2>/dev/null || true
fi

# Default: 0 = wait forever (no timeout). Override with --timeout SEC or LOUDNESS_READ_TIMEOUT.
LOUDNESS_READ_TIMEOUT="${LOUDNESS_READ_TIMEOUT:-0}"

audio_pgm_loudness_cleanup() {
  # The EXIT trap is installed before these helpers. An early exit (ffmpeg declined)
  # must not report "command not found".
  if declare -F loudness_interrupt_restore_in_progress_file >/dev/null 2>&1; then
    loudness_interrupt_restore_in_progress_file
  fi
  [[ -n "${LOUDNESS_TMP_FILE:-}" && -f "${LOUDNESS_TMP_FILE}" ]] && rm -f -- "${LOUDNESS_TMP_FILE}"
  if declare -F loudness_print_run_summary_once >/dev/null 2>&1; then
    loudness_print_run_summary_once
  fi
  if declare -F loudness_window_title_restore >/dev/null 2>&1; then
    loudness_window_title_restore
  fi
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
}
trap audio_pgm_loudness_cleanup EXIT

check_if_installed ffmpeg || true
if ! command -v ffmpeg >/dev/null 2>&1; then
  if (( PRINT_CLI_ONLY )); then
    echo "NOTE: ffmpeg not found — OK for --print-cli-only (no scan/normalize will run)."
  else
    echo "ERROR: ffmpeg is required but was not found in PATH." >&2
    echo "Try: ffmpeg-install.sh   or install the ffmpeg package." >&2
    return_code=1
    exit 1
  fi
fi

shopt -s nullglob nocaseglob

MEDIA_EXTENSIONS=(
  avi mp4 mkv mov wmv mpeg mpg m4v webm ts
  mp3 flac wav m4a aac ogg opus wma
)

LOUDNESS_TMP_FILE=""
LOUDNESS_INTERRUPT_RESTORE_DEST=""
LOUDNESS_INTERRUPT_RESTORE_BACKUP=""
LOUDNESS_INTERRUPT_CLEANUP_DONE=0
LOUDNESS_SESSION_START_SEC=""
LOUDNESS_SESSION_START_EPOCH=""
LOUDNESS_SCAN_PROC_SEC=0
LOUDNESS_NORM_PROC_SEC=0
LOUDNESS_PROMPT_WAIT_SEC=0
LOUDNESS_PROMPT_WAIT_MARK=0
LOUDNESS_SCAN_RAN=0
LOUDNESS_NORMALIZE_RAN=0
LOUDNESS_STATS_NORM_OK=0
LOUDNESS_STATS_NORM_SKIP=0
LOUDNESS_STATS_NORM_FAIL=0
LOUDNESS_STATS_NORM_BACKUP_SKIP=0
LOUDNESS_STATS_NORM_REVERT=0
LOUDNESS_SUMMARY_DONE=no
LOUDNESS_STOPPED_BY_USER=no
LOUDNESS_INTERRUPTED=no
RED=''
GREEN=''
DARK_GREEN=''
CYAN=''
YELLOW=''
BOLD=''
RESET=''

loudness_colors_enabled() {
  [[ "$LOUDNESS_USE_COLORS" == yes ]]
}

loudness_init_colors() {
  if loudness_colors_enabled; then
    RED=$'\033[31m'
    GREEN=$'\033[32m'
    DARK_GREEN=$'\033[32m'
    CYAN=$'\033[36m'
    YELLOW=$'\033[33m'
    BOLD=$'\033[1m'
    RESET=$'\033[0m'
  else
    RED=''
    GREEN=''
    DARK_GREEN=''
    CYAN=''
    YELLOW=''
    BOLD=''
    RESET=''
  fi
  if declare -F script_colors_init >/dev/null 2>&1; then
    if loudness_colors_enabled; then
      SCRIPT_USE_COLORS=1
    else
      SCRIPT_USE_COLORS=0
    fi
    script_colors_init
  fi
}

loudness_print_question() {
  if loudness_colors_enabled; then
    printf '%b%s%b\n' "$DARK_GREEN" "$*" "$RESET"
  else
    printf '%s\n' "$*"
  fi
}

loudness_printf_prompt() {
  if loudness_colors_enabled; then
    printf '%b' "$DARK_GREEN"
    printf "$@"
    printf '%b' "$RESET"
  else
    printf "$@"
  fi
}

loudness_normalize_use_colors_token() {
  case "${LOUDNESS_USE_COLORS,,}" in
    yes|y|1|true) LOUDNESS_USE_COLORS=yes ;;
    no|n|0|false) LOUDNESS_USE_COLORS=no ;;
    '')
      return 1
      ;;
    *)
      echo "Invalid LOUDNESS_USE_COLORS / --colors: ${LOUDNESS_USE_COLORS}" >&2
      exit 1
      ;;
  esac
}

prompt_use_colors() {
  local colors_uncertain=0

  (( PRINT_CLI_ONLY )) && loudness_print_cli_only_section 'Terminal colors'
  if [[ -z "$LOUDNESS_USE_COLORS" ]]; then
    colors_uncertain=1
    LOUDNESS_USE_COLORS=yes
    loudness_init_colors
  fi
  loudness_print_question 'Use colors in the terminal?'
  loudness_init_colors
  loudness_arrow_menu y \
    "y|Yes (default)" \
    "n|No" \
    "q|Quit"
  case "$(loudness_choice "$REPLY")" in
    q) loudness_quit_now ;;
    n) LOUDNESS_USE_COLORS=no ;;
    *) LOUDNESS_USE_COLORS=yes ;;
  esac
  if [[ "$LOUDNESS_USE_COLORS" == yes ]]; then
    loudness_print_selected 'yes (use colors)'
  else
    loudness_print_selected 'no (colors off)'
  fi
  if (( colors_uncertain )) && [[ "$LOUDNESS_USE_COLORS" == no ]]; then
    loudness_init_colors
  fi
  if [[ "$LOUDNESS_USE_COLORS" == no ]]; then
    cli_equiv_note 'CLI: --colors no'
  fi
  if declare -F script_colors_init >/dev/null 2>&1; then
    if [[ "$LOUDNESS_USE_COLORS" == yes ]]; then
      SCRIPT_USE_COLORS=1
    else
      SCRIPT_USE_COLORS=0
    fi
    script_colors_init
  fi
}

loudness_resolve_use_colors() {
  if ! loudness_normalize_use_colors_token; then
    if loudness_wants_wizard_prompts || (( PRINT_CLI_ONLY )); then
      prompt_use_colors
    else
      LOUDNESS_USE_COLORS=no
    fi
  fi
  loudness_init_colors
}

loudness_begin_file_normalize() {
  local dest="$1" backup="$2" src="$3"
  LOUDNESS_INTERRUPT_RESTORE_DEST="$dest"
  if [[ -n "$backup" && "$src" == "$backup" ]]; then
    LOUDNESS_INTERRUPT_RESTORE_BACKUP="$backup"
  else
    LOUDNESS_INTERRUPT_RESTORE_BACKUP=""
  fi
}

loudness_end_file_normalize() {
  LOUDNESS_INTERRUPT_RESTORE_DEST=""
  LOUDNESS_INTERRUPT_RESTORE_BACKUP=""
}

loudness_interrupt_restore_in_progress_file() {
  local dest="$LOUDNESS_INTERRUPT_RESTORE_DEST" backup="$LOUDNESS_INTERRUPT_RESTORE_BACKUP"

  (( LOUDNESS_INTERRUPT_CLEANUP_DONE )) && return 0
  LOUDNESS_INTERRUPT_CLEANUP_DONE=1

  [[ -n "${LOUDNESS_TMP_FILE:-}" && -f "${LOUDNESS_TMP_FILE}" ]] && rm -f -- "${LOUDNESS_TMP_FILE}"
  LOUDNESS_TMP_FILE=""

  [[ -n "$dest" && -n "$backup" && -f "$backup" ]] || return 0

  echo "Interrupted during normalize of ${dest}."
  if [[ -f "$dest" ]]; then
    echo "Removing partial output: ${dest}"
    rm -f -- "$dest"
  fi
  if [[ ! -e "$dest" ]]; then
    echo "Restoring original from backup: ${backup}"
    restore_original_from_backup "$backup" "$dest" || \
      echo "WARNING: could not restore ${dest} from ${backup}" >&2
  fi
  loudness_end_file_normalize
}

loudness_on_interrupt() {
  loudness_arrow_menu_restore_tty
  echo
  echo '** Trapped CTRL-C — cleaning up....'
  LOUDNESS_INTERRUPTED=yes
  if [[ -n "${LOUDNESS_FFMPEG_PID:-}" ]]; then
    kill "$LOUDNESS_FFMPEG_PID" 2>/dev/null || true
    wait "$LOUDNESS_FFMPEG_PID" 2>/dev/null || true
    LOUDNESS_FFMPEG_PID=""
  fi
  loudness_interrupt_restore_in_progress_file
  if [[ -n "${STY:-}" ]]; then
    echo -ne "${tcScrTitleStart}${0}${tcScrTitleEnd}"
  fi
  loudness_window_title_restore
  return_code=130
  exit 130
}

trap loudness_on_interrupt INT

loudness_is_interactive() {
  (( PRESUME_INTERACTIVE )) && return 0
  (( script_is_run_interactively )) && return 0
  return 1
}

# Startup / mode / backup wizard (no CLI flags, or --print-cli-only).
loudness_wants_wizard_prompts() {
  (( PRINT_CLI_ONLY )) && return 0
  (( ! ANY_CLI_OPTIONS )) && return 0
  return 1
}

# Per-file normalize prompts (TTY ok when -n set but -y not set).
loudness_wants_per_file_prompts() {
  (( AUTO_YES )) && return 1
  (( PRESUME_INTERACTIVE )) && return 0
  (( script_is_run_interactively )) && return 0
  return 1
}

loudness_quit_now() {
  LOUDNESS_STOPPED_BY_USER=yes
  loudness_print_selected 'quit'
  return_code=0
  exit 0
}

# True when a read-line answer is exactly q/Q/e/E (whitespace trimmed).
loudness_line_input_is_quit() {
  local v="${1%$'\r'}"
  v="${v#"${v%%[![:space:]]*}"}"
  v="${v%"${v##*[![:space:]]}"}"
  case "$v" in
    [QqEe]) return 0 ;;
  esac
  return 1
}

flush_stdin() {
  local discard drained=0
  while (( drained < 256 )) && IFS= read -r -t 0.02 -n 1 discard; do
    (( ++drained ))
  done
}

loudness_choice() {
  local c="${1,,}"
  c="${c//$'\r'/}"
  c="${c//$'\n'/}"
  printf '%s' "$c"
}

loudness_arrow_menu_restore_tty() {
  if declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  fi
}

loudness_arrow_menu() {
  loudness_init_colors
  if declare -F script_arrow_menu >/dev/null 2>&1; then
    script_arrow_menu "$@"
    return $?
  fi
  echo "$(loudness_ts) script_arrow_menu missing — update _script_header.sh." >&2
  REPLY="$(loudness_choice "${1:-}")"
  return 1
}

loudness_read_tty_byte() {
  local timeout="${1:-}" byte="" use_timeout=0 track_wait=0

  if [[ "$timeout" =~ ^[0-9]+$ ]] && (( timeout > 0 )); then
    use_timeout=1
  fi
  if loudness_is_interactive; then
    LOUDNESS_PROMPT_WAIT_MARK=$SECONDS
    track_wait=1
  fi
  if [[ -r /dev/tty ]] 2>/dev/null; then
    if (( use_timeout )); then
      IFS= read -r -t "$timeout" -n 1 byte < /dev/tty 2>/dev/null || byte=""
    else
      IFS= read -r -n 1 byte < /dev/tty 2>/dev/null || byte=""
    fi
  elif (( use_timeout )); then
    IFS= read -r -t "$timeout" -n 1 byte || byte=""
  else
    IFS= read -r -n 1 byte || byte=""
  fi
  if (( track_wait )); then
    loudness_prompt_wait_end
  fi
  printf '%s' "$byte"
}

loudness_prompt_add_yn_arrow_hint() {
  local prompt="$1"

  [[ "$prompt" == *"(UP yes, DOWN no)"* ]] && {
    printf '%s' "$prompt"
    return 0
  }
  if [[ "$prompt" == *': ' ]]; then
    prompt="${prompt%: }"
    printf '%s (UP yes, DOWN no): ' "$prompt"
  elif [[ "$prompt" == *':' ]]; then
    prompt="${prompt%:}"
    printf '%s (UP yes, DOWN no): ' "$prompt"
  else
    printf '%s (UP yes, DOWN no): ' "$prompt"
  fi
}

loudness_read_arrow_yn_byte() {
  local timeout="${1:-}" answer="" c2 c3

  answer="$(loudness_read_tty_byte "$timeout")"
  if [[ "$answer" == $'\033' ]]; then
    c2="$(loudness_read_tty_byte 0.05)"
    if [[ "$c2" == '[' ]]; then
      c3="$(loudness_read_tty_byte 0.05)"
      case "$c3" in
        A) printf 'Y'; return 0 ;;
        B) printf 'N'; return 0 ;;
      esac
    elif [[ "$c2" == 'O' ]]; then
      c3="$(loudness_read_tty_byte 0.05)"
      case "$c3" in
        A) printf 'Y'; return 0 ;;
        B) printf 'N'; return 0 ;;
      esac
    fi
    printf ''
    return 0
  fi
  printf '%s' "$answer"
}

loudness_read_key() {
  local prompt="$1" default="${2:-N}" timeout="${3:-$LOUDNESS_READ_TIMEOUT}"
  local answer=""

  if ! loudness_is_interactive; then
    REPLY="$default"
    return 0
  fi

  if [[ "$prompt" != \[* ]]; then
    prompt="$(loudness_prompt_ts) ${prompt}"
  fi

  loudness_printf_prompt '%s' "$prompt"
  flush_stdin
  answer="$(loudness_read_tty_byte "$timeout")"
  echo
  if [[ -z "$answer" ]]; then
    REPLY="$default"
  else
    REPLY="$answer"
  fi
}

loudness_read_yn_key() {
  local prompt="$1" default="${2:-N}" timeout="${3:-$LOUDNESS_READ_TIMEOUT}"
  local display_prompt answer="" question def_key

  if ! loudness_is_interactive; then
    REPLY="$default"
    return 0
  fi

  if declare -F script_arrow_menu >/dev/null 2>&1; then
    question="$prompt"
    question="${question% \[y/N/q\]: }"
    question="${question% \[Y/n/q\]: }"
    question="${question% \[y/N/q\]}"
    question="${question% \[Y/n/q\]}"
    if [[ "$prompt" != \[* ]]; then
      question="$(loudness_prompt_ts) ${question}"
    fi
    echo "$question"
    def_key="${default,,}"
    if [[ "$timeout" =~ ^[0-9]+$ ]] && (( timeout > 0 )); then
      SCRIPT_ARROW_MENU_TIMEOUT="$timeout"
    fi
    loudness_arrow_menu "$def_key" \
      "y|Yes" \
      "n|No" \
      "q|Quit"
    unset SCRIPT_ARROW_MENU_TIMEOUT
    case "${REPLY,,}" in
      y) REPLY=Y ;;
      n) REPLY=N ;;
      q) REPLY=Q ;;
      *) REPLY="$default" ;;
    esac
    return 0
  fi

  display_prompt="$(loudness_prompt_add_yn_arrow_hint "$prompt")"
  if [[ "$prompt" != \[* ]]; then
    display_prompt="$(loudness_prompt_ts) ${display_prompt}"
  fi

  loudness_printf_prompt '%s' "$display_prompt"
  flush_stdin
  answer="$(loudness_read_arrow_yn_byte "$timeout")"
  echo
  if [[ -z "$answer" ]]; then
    REPLY="$default"
  else
    case "${answer}" in
      1) REPLY=Y ;;
      2) REPLY=N ;;
      *) REPLY="$answer" ;;
    esac
  fi
}

# Read a full line into the named variable, honoring LOUDNESS_READ_TIMEOUT
# (0 / empty / non-numeric = wait forever). Returns read's exit status.
loudness_read_line_timed() {
  local __dest="$1" __input="" __rc=0
  if [[ "${LOUDNESS_READ_TIMEOUT:-0}" =~ ^[0-9]+$ ]] && (( LOUDNESS_READ_TIMEOUT > 0 )); then
    IFS= read -r -t "$LOUDNESS_READ_TIMEOUT" __input || __rc=$?
  else
    IFS= read -r __input || __rc=$?
  fi
  printf -v "$__dest" '%s' "$__input"
  return "$__rc"
}

loudness_window_title_restore() {
  (( LOUDNESS_WINDOW_TITLE_PUSHED == 1 )) || return 0
  if [[ -w /dev/tty ]] 2>/dev/null; then
    printf '\033[23t' >/dev/tty 2>/dev/null || true
  fi
  LOUDNESS_WINDOW_TITLE_PUSHED=0
}

loudness_window_title_apply() {
  local title="" a i script0 max_len=400 cwd_bracket="" version_prefix=""
  (( ${#LOUDNESS_ORIGINAL_ARGV[@]} > 0 )) || return 0
  [[ -w /dev/tty ]] 2>/dev/null || return 0

  version_prefix="$(script_version_title_prefix)"
  script0="${LOUDNESS_ORIGINAL_ARGV[0]}"
  if [[ -e "$script0" ]]; then
    if command -v realpath >/dev/null 2>&1; then
      title="$(realpath "$script0" 2>/dev/null)" || title="$script0"
    else
      title="$(cd "$(dirname -- "$script0")" 2>/dev/null && pwd -P)/$(basename -- "$script0")" 2>/dev/null || title="$script0"
    fi
  else
    title="$script0"
  fi
  for (( i = 1; i < ${#LOUDNESS_ORIGINAL_ARGV[@]}; i++ )); do
    a="${LOUDNESS_ORIGINAL_ARGV[$i]}"
    a="${a//$'\r'/}"
    a="${a//$'\n'/ }"
    a="${a//$'\t'/ }"
    title+=" $a"
  done
  cwd_bracket="[ ${LOUDNESS_INVOCATION_CWD} ] "
  title="${version_prefix}${cwd_bracket}${title}"
  if (( ${#title} > max_len )); then
    title="${title:0:$(( max_len - 3 ))}..."
  fi
  if [[ -n "${STY:-}" || -n "${TMUX:-}" ]]; then
    printf '\033k%s\033\\' "$title" >/dev/tty 2>/dev/null || true
  fi
  printf '\033[22t' >/dev/tty 2>/dev/null || true
  printf '\033]0;%s\033\\' "$title" >/dev/tty 2>/dev/null || printf '\033]0;%s\a' "$title" >/dev/tty 2>/dev/null || true
  printf '\033]2;%s\033\\' "$title" >/dev/tty 2>/dev/null || printf '\033]2;%s\a' "$title" >/dev/tty 2>/dev/null || true
  LOUDNESS_WINDOW_TITLE_PUSHED=1
}

loudness_print_cli_only_banner() {
  echo
  echo '════════════════════════════════════════════════════════════════════'
  echo '  PRINT-CLI-ONLY — no scan, no normalize, no files will be modified'
  echo '  Answer the prompts; an equivalent command line is built at the end.'
  echo '════════════════════════════════════════════════════════════════════'
  echo
}

loudness_print_cli_only_section() {
  echo
  echo "── ${1} (--print-cli-only: recording answers only, no action) ──"
}

cli_equiv_note() {
  local note="$1"
  (( PRINT_CLI_ONLY )) || return 0
  echo "    → ${note}"
}

cli_record_selected_file() {
  local file="$1"
  CLI_SELECTED_FILES+=( "$file" )
}

cli_setup_print_cli_normalize_queue() {
  local f
  NORMALIZE_FILES=()
  NORMALIZE_MAX=()
  NORMALIZE_MEAN=()
  NORMALIZE_STATUS=()
  for f in "${MEDIA_FILES[@]}"; do
    NORMALIZE_FILES+=( "$f" )
    NORMALIZE_MAX+=( '—' )
    NORMALIZE_MEAN+=( '—' )
    NORMALIZE_STATUS+=( '?' )
  done
  sort_normalize_files_queue
}

cli_print_built_command() {
  local -a parts=() script_path f quoted note
  local use_y=0 file_count=0 list_selected=0 m

  script_path="${LOUDNESS_ORIGINAL_ARGV[0]}"
  if [[ -e "$script_path" ]]; then
    if command -v realpath >/dev/null 2>&1; then
      script_path="$(realpath "$script_path" 2>/dev/null)" || true
    fi
  fi
  parts+=( "$script_path" )

  if [[ -n "$NORMALIZE_MODE" && "$NORMALIZE_MODE" != none ]]; then
    parts+=( -n "$NORMALIZE_MODE" )
  fi
  if ! loudness_classes_is_default; then
    parts+=( --classes "$(loudness_classes_cli_spec)" )
  elif (( LOUDNESS_INCLUDE_PERFECT )); then
    parts+=( --include-perfect )
  fi
  (( LOUDNESS_SAVE_ORIGINAL )) && parts+=( --save-original )
  (( LOUDNESS_REPLACE_BACKUP )) && parts+=( --replace-backup )
  if [[ -n "$LOUDNESS_BATCH_SIZE" && "$LOUDNESS_BATCH_SIZE" != 50 ]]; then
    parts+=( --batch-size "$LOUDNESS_BATCH_SIZE" )
  fi
  if [[ -n "$LOUDNESS_SCAN_PERCENT" && "$LOUDNESS_SCAN_PERCENT" != 100 ]]; then
    parts+=( --scan-percent "$LOUDNESS_SCAN_PERCENT" )
  fi
  if [[ -n "$LOUDNESS_SCAN_PERCENT_MIN_MB" && "$LOUDNESS_SCAN_PERCENT_MIN_MB" != 200 ]]; then
    parts+=( --scan-percent-min-mb "$LOUDNESS_SCAN_PERCENT_MIN_MB" )
  fi
  if [[ -n "$LOUDNESS_MEAN_SKIP_DB" && "$LOUDNESS_MEAN_SKIP_DB" != -60 ]]; then
    parts+=( --mean-skip-db "$LOUDNESS_MEAN_SKIP_DB" )
  elif [[ -z "$LOUDNESS_MEAN_SKIP_DB" && "$LOUDNESS_MEAN_SKIP_DB_CLI" -eq 1 ]]; then
    parts+=( --mean-skip-db off )
  fi
  (( LOUDNESS_FORCE )) && parts+=( --force )
  if [[ "$LOUDNESS_USE_COLORS" == no ]]; then
    parts+=( --colors no )
  elif (( LOUDNESS_COLORS_CLI )) && [[ "$LOUDNESS_USE_COLORS" == yes ]]; then
    parts+=( --colors yes )
  fi
  for m in "${LOUDNESS_EXCLUDE_MASKS[@]}"; do
    parts+=( --exclude "$m" )
  done

  file_count="${#CLI_SELECTED_FILES[@]}"
  if (( file_count > 1 )); then
    mapfile -t CLI_SELECTED_FILES < <(printf '%s\n' "${CLI_SELECTED_FILES[@]}" | LC_ALL=C sort -u)
    file_count="${#CLI_SELECTED_FILES[@]}"
  fi
  if (( file_count == 0 )); then
    :
  elif (( CLI_BUILD_ALL_YES && file_count == ${#NORMALIZE_FILES[@]} )); then
    use_y=1
    parts+=( -y )
  else
    list_selected=1
  fi

  # Scope and the original operands reproduce discovery. An explicit per-file
  # selection already names the paths, so scope and the original masks are not added.
  if (( ! list_selected )) && loudness_operands_need_scope && [[ -n "$LOUDNESS_SCAN_SCOPE" ]]; then
    parts+=( --scope "$LOUDNESS_SCAN_SCOPE" )
  fi
  if (( list_selected )); then
    parts+=( -- )
    for f in "${CLI_SELECTED_FILES[@]}"; do
      parts+=( "$f" )
    done
  elif (( ${#CLI_FILES[@]} > 0 )); then
    parts+=( -- )
    for f in "${CLI_FILES[@]}"; do
      parts+=( "$f" )
    done
  fi

  echo
  echo '════════════════════════════════════════════════════════════════════'
  echo '  Equivalent command (copy and run without --print-cli-only):'
  echo
  printf '  cd %q && \\\n' "$LOUDNESS_INVOCATION_CWD"
  printf '  '
  for f in "${parts[@]}"; do
    printf '%s ' "$(loudness_shell_quote "$f")"
  done
  echo
  echo
  if (( ${#CLI_BUILD_NOTES[@]} > 0 )); then
    echo '  Notes:'
    for note in "${CLI_BUILD_NOTES[@]}"; do
      echo "    - ${note}"
    done
    echo
  fi
  if (( ! LOUDNESS_OFFER_NORMALIZE )); then
    echo '  Scan-only intent: run without -n (or with -n none) after measuring;'
    echo '  this script exits 1 when eligible files remain un-normalized.'
    echo
  fi
  if (( use_y == 0 && file_count > 0 && file_count < ${#NORMALIZE_FILES[@]} )); then
    echo '  Per-file choices are listed as explicit FILE operands (no -y).'
    echo '  [D] rest-of-directory has no single flag — use -y or name files.'
    echo
  elif (( use_y )); then
    echo '  With -n and -y (and other flags shown), the script runs without'
    echo '  startup or per-file prompts when executed from the cd directory above.'
    echo
  fi
  echo '  No files were scanned or modified in this --print-cli-only session.'
  echo '════════════════════════════════════════════════════════════════════'
  echo
}

collect_normalize_choices_cli_only() {
  local rc=0
  NORMALIZE_DIR=""
  echo 'Per-file prompts run in batches (like ffmpeg-voice.sh): ask about each file,'
  echo 'then record selections for the batch before moving on.'
  echo 'Levels were not measured — status shows as ? for every file.'
  normalize_run_batch_prompt_loop 1 || rc=$?
  return "$rc"
}

run_print_cli_only_session() {
  local rc=0

  loudness_print_cli_only_banne

  if (( ${#MEDIA_FILES[@]} == 0 )); then
    loudness_print_no_media_message
    return_code=0
    exit 0
  fi

  loudness_print_cli_only_section 'Startup'
  prompt_startup_interactive
  resolve_scan_percent_settings || exit 1

  loudness_print_cli_only_section 'Normalize offer'
  prompt_offer_normalize_after_scan

  if (( LOUDNESS_OFFER_NORMALIZE )); then
    loudness_print_cli_only_section 'Normalization classes'
    prompt_normalize_classes
    loudness_rebuild_normalize_queue_from_scan
  fi

  if [[ -z "$NORMALIZE_MODE" ]]; then
    if (( LOUDNESS_OFFER_NORMALIZE )); then
      loudness_print_cli_only_section 'Normalization mode'
      NORMALIZE_FILES=()
      prompt_normalize_mode
    else
      NORMALIZE_MODE=none
      CLI_BUILD_NOTES+=( 'Normalize offer declined — built command is scan-only' )
    fi
  fi

  if [[ "$NORMALIZE_MODE" == none || -z "$NORMALIZE_MODE" ]]; then
    cli_print_built_command
    return_code=0
    exit 0
  fi

  if [[ "$NORMALIZE_MODE" == youtube ]]; then
    loudness_print_cli_only_section 'YouTube PERFECT files'
    if (( LOUDNESS_CLASS_PERFECT )); then
      LOUDNESS_INCLUDE_PERFECT=1
    elif (( LOUDNESS_INCLUDE_PERFECT_CLI || LOUDNESS_INCLUDE_PERFECT )); then
      LOUDNESS_INCLUDE_PERFECT=1
      LOUDNESS_CLASS_PERFECT=1
      loudness_rebuild_normalize_queue_from_scan
    else
      prompt_youtube_include_perfect_print_cli
      if (( LOUDNESS_INCLUDE_PERFECT )); then
        LOUDNESS_CLASS_PERFECT=1
        loudness_rebuild_normalize_queue_from_scan
      fi
    fi
    if (( LOUDNESS_INCLUDE_PERFECT )) && loudness_classes_is_default; then
      cli_equiv_note 'CLI: --include-perfect'
    fi
  fi

  cli_setup_print_cli_normalize_queue

  if (( ! LOUDNESS_SAVE_ORIGINAL && ! LOUDNESS_SAVE_ORIGINAL_CLI && ! LOUDNESS_SAVE_ORIGINAL_ASKED )); then
    loudness_print_cli_only_section 'Backup originals'
    prompt_save_original_aside
  elif (( LOUDNESS_SAVE_ORIGINAL )); then
    cli_equiv_note 'CLI: --save-original'
  fi

  loudness_print_cli_only_section 'Per-file normalize'
  collect_normalize_choices_cli_only || rc=$?
  if (( rc == 2 )); then
    return_code=130
    exit 130
  fi

  cli_print_built_command
  return_code=0
  exit 0
}

prompt_youtube_include_perfect_print_cli() {
  echo
  echo "YouTube-style loudnorm targets -16 LUFS. Loudness was not measured in"
  echo "--print-cli-only; you may include files that would scan as PERFECT."
  loudness_read_yn_key 'Include PERFECT-level files in YouTube normalize? [y/N/q]: ' N
  case "${REPLY^^}" in
    Q) loudness_quit_now ;;
    N) LOUDNESS_INCLUDE_PERFECT=0 ;;
    *) LOUDNESS_INCLUDE_PERFECT=1 ;;
  esac
  if (( LOUDNESS_INCLUDE_PERFECT )); then
    loudness_print_selected 'yes (include PERFECT)'
  else
    loudness_print_selected 'no (leave PERFECT out)'
  fi
  echo
}

# Collect unique paths (sorted) from cwd or CLI operands.
normalize_loudness_scan_scope() {
  case "${LOUDNESS_SCAN_SCOPE,,}" in
    current|c) LOUDNESS_SCAN_SCOPE=current ;;
    subdirs|s|recursive|tree) LOUDNESS_SCAN_SCOPE=subdirs ;;
    *)
      echo "Invalid LOUDNESS_SCAN_SCOPE / --scope: ${LOUDNESS_SCAN_SCOPE}" >&2
      echo "Use: current or subdirs" >&2
      return 1
      ;;
  esac
}

loudness_scan_scope_label() {
  case "$LOUDNESS_SCAN_SCOPE" in
    subdirs) printf '%s' 'current directory and subdirectories' ;;
    *)       printf '%s' 'current directory only' ;;
  esac
}

# Command line that reproduces this run: flags given plus the wizard answers.
# Per-file choices are not included (those are what --print-cli-only records).
loudness_print_run_settings_equivalent_cli() {
  local cmd="" out="" p q_di
  local -a parts=()

  if declare -F script_live_basename >/dev/null 2>&1; then
    cmd="$(script_live_basename)"
  elif [[ -n "${SCRIPT_SELF_LIVE_PATH:-}" ]]; then
    cmd="$(basename -- "${SCRIPT_SELF_LIVE_PATH}")"
  else
    cmd="$(basename -- "${BASH_SOURCE[0]:-$0}")"
  fi
  [[ -n "$cmd" ]] || cmd="audio-pgm-loudness.sh"

  if [[ -n "$NORMALIZE_MODE" && "$NORMALIZE_MODE" != none ]]; then
    parts+=("-n" "$NORMALIZE_MODE")
  fi
  (( AUTO_YES )) && parts+=("-y")
  (( SCAN_ONLY )) && parts+=("--scan-only")
  (( LOUDNESS_DROP_EMPTY_CLI )) && parts+=("--drop-empty")
  if (( LOUDNESS_CLASSES_RESOLVED )) && ! loudness_classes_is_default; then
    parts+=("--classes" "$(loudness_classes_cli_spec)")
  elif (( LOUDNESS_INCLUDE_PERFECT )); then
    parts+=("--include-perfect")
  fi
  (( LOUDNESS_SAVE_ORIGINAL )) && parts+=("--save-original")
  (( LOUDNESS_REPLACE_BACKUP )) && parts+=("--replace-backup")
  (( LOUDNESS_FORCE )) && parts+=("--force")
  if loudness_operands_need_scope && [[ -n "$LOUDNESS_SCAN_SCOPE" ]]; then
    parts+=("--scope" "$LOUDNESS_SCAN_SCOPE")
  fi
  for p in "${LOUDNESS_EXCLUDE_MASKS[@]}"; do
    parts+=("--exclude" "$p")
  done
  if [[ -n "$LOUDNESS_BATCH_SIZE" && "$LOUDNESS_BATCH_SIZE" != 50 ]]; then
    parts+=("--batch-size" "$LOUDNESS_BATCH_SIZE")
  fi
  [[ "$LOUDNESS_SCAN_PERCENT" != 100 ]] && parts+=("--scan-percent" "$LOUDNESS_SCAN_PERCENT")
  if [[ "$LOUDNESS_SCAN_PERCENT_MIN_MB" != 200 ]]; then
    parts+=("--scan-percent-min-mb" "$LOUDNESS_SCAN_PERCENT_MIN_MB")
  fi
  if [[ -z "$LOUDNESS_MEAN_SKIP_DB" ]]; then
    parts+=("--mean-skip-db" "off")
  elif [[ "$LOUDNESS_MEAN_SKIP_DB" != "-60" ]]; then
    parts+=("--mean-skip-db" "$LOUDNESS_MEAN_SKIP_DB")
  fi
  [[ -n "$LOUDNESS_USE_COLORS" ]] && parts+=("--colors" "$LOUDNESS_USE_COLORS")
  (( LOUDNESS_READ_TIMEOUT_CLI )) && parts+=("--timeout" "$LOUDNESS_READ_TIMEOUT")
  if ((${#CLI_FILES[@]} > 0)); then
    parts+=("--")
    parts+=("${CLI_FILES[@]}")
  fi

  out="$(loudness_shell_quote "$cmd")"
  for p in "${parts[@]}"; do
    out+=" $(loudness_shell_quote "$p")"
  done

  q_dir="$(printf '%q' "$LOUDNESS_INVOCATION_CWD")"
  printf '  %-25s%s\n' "Equivalent CLI:" "cd $q_dir && $out"
}

# Always-on startup summary (same idea as rename.sh / par2-pgm-check.sh).
loudness_print_run_settings() {
  local classes_label

  echo
  echo "=== Run settings ==="

  if (( NORMALIZE_MODE_CLI )); then
    printf '  %-25s%s\n' "-n/--normalize:" "given (${NORMALIZE_MODE:-none})"
  elif [[ -n "${LOUDNESS_NORMALIZE:-}" ]]; then
    printf '  %-25s%s\n' "-n/--normalize:" "${NORMALIZE_MODE:-none} (env LOUDNESS_NORMALIZE)"
  elif [[ -n "$NORMALIZE_MODE" && "$NORMALIZE_MODE" != none ]]; then
    printf '  %-25s%s\n' "-n/--normalize:" "not given (prompted; selected: ${NORMALIZE_MODE})"
  else
    printf '  %-25s%s\n' "-n/--normalize:" "not given (measure only, no normalization)"
  fi

  if (( AUTO_YES )); then
    printf '  %-25s%s\n' "-y/--yes:" "given (no per-file prompts)"
  else
    printf '  %-25s%s\n' "-y/--yes:" "not given (prompt per file/batch)"
  fi

  if (( SCAN_ONLY )); then
    printf '  %-25s%s\n' "--scan-only:" "given (measure and report only)"
  fi
  if (( LOUDNESS_DROP_EMPTY_CLI )); then
    printf '  %-25s%s\n' "--drop-empty:" "given (remove tracks that stay empty on a full remeasure)"
  fi

  if ! loudness_operands_need_scope; then
    printf '  %-25s%s\n' "--scope:" "not used (only files named; folders and masks use scope)"
  elif (( LOUDNESS_SCAN_SCOPE_CLI )); then
    printf '  %-25s%s\n' "--scope:" "given (${LOUDNESS_SCAN_SCOPE})"
  else
    printf '  %-25s%s\n' "--scope:" "not given (prompted; selected: ${LOUDNESS_SCAN_SCOPE})"
  fi
  if loudness_operands_need_scope; then
    printf '  %-25s%s\n' "Search:" "$(loudness_scan_scope_label)"
  fi

  if (( LOUDNESS_EXCLUDE_CLI )); then
    printf '  %-25s%s\n' "--exclude:" "given ($(loudness_exclude_label))"
  elif (( LOUDNESS_EXCLUDE_PROMPTED )); then
    printf '  %-25s%s\n' "--exclude:" "prompted ($(loudness_exclude_label))"
  elif (( LOUDNESS_EXCLUDE_FROM_ENV )); then
    printf '  %-25s%s\n' "--exclude:" "env LOUDNESS_EXCLUDE ($(loudness_exclude_label))"
  else
    printf '  %-25s%s\n' "--exclude:" "not given"
  fi
  printf '  %-25s%s\n' "Files:" "$(loudness_files_settings_value)"

  classes_label="$(loudness_classes_cli_spec)"
  [[ -n "$classes_label" ]] || classes_label="(none selected)"
  if (( LOUDNESS_CLASSES_CLI )); then
    printf '  %-25s%s\n' "--classes:" "given (${classes_label})"
  elif (( LOUDNESS_INCLUDE_PERFECT_CLI )); then
    printf '  %-25s%s\n' "--include-perfect:" "given (classes: ${classes_label})"
  else
    printf '  %-25s%s\n' "--classes:" "not given (normalize classes: ${classes_label})"
  fi

  if (( LOUDNESS_SAVE_ORIGINAL_CLI )); then
    printf '  %-25s%s\n' "--save-original:" "given (keep a copy of each original)"
  elif (( LOUDNESS_SAVE_ORIGINAL )); then
    printf '  %-25s%s\n' "--save-original:" "not given (prompted/env; selected: keep originals)"
  else
    printf '  %-25s%s\n' "--save-original:" "not given (temporary backup, removed after the result is accepted)"
  fi

  if (( LOUDNESS_REPLACE_BACKUP_CLI )); then
    printf '  %-25s%s\n' "--replace-backup:" "given (overwrite an existing backup)"
  elif (( LOUDNESS_REPLACE_BACKUP )); then
    printf '  %-25s%s\n' "--replace-backup:" "not given (prompted/env; selected: overwrite backup)"
  fi

  if (( LOUDNESS_FORCE_CLI )); then
    printf '  %-25s%s\n' "--force:" "given (normalize even when already in range)"
  elif (( LOUDNESS_FORCE )); then
    printf '  %-25s%s\n' "--force:" "env LOUDNESS_FORCE=1"
  fi

  if (( LOUDNESS_SCAN_PERCENT_CLI )); then
    printf '  %-25s%s\n' "--scan-percent:" "given (${LOUDNESS_SCAN_PERCENT}%)"
  else
    printf '  %-25s%s\n' "--scan-percent:" "${LOUDNESS_SCAN_PERCENT}% (default/env)"
  fi
  if (( LOUDNESS_SCAN_PERCENT_MIN_MB_CLI )); then
    printf '  %-25s%s\n' "--scan-percent-min-mb:" "given (${LOUDNESS_SCAN_PERCENT_MIN_MB} MB)"
  else
    printf '  %-25s%s\n' "--scan-percent-min-mb:" "${LOUDNESS_SCAN_PERCENT_MIN_MB} MB (default/env)"
  fi

  if (( LOUDNESS_MEAN_SKIP_DB_CLI )); then
    printf '  %-25s%s\n' "--mean-skip-db:" "given (${LOUDNESS_MEAN_SKIP_DB:-off})"
  else
    printf '  %-25s%s\n' "--mean-skip-db:" "${LOUDNESS_MEAN_SKIP_DB:-off} (default/env)"
  fi

  if (( LOUDNESS_BATCH_SIZE_CLI )); then
    printf '  %-25s%s\n' "--batch-size:" "given (${LOUDNESS_BATCH_SIZE})"
  else
    printf '  %-25s%s\n' "--batch-size:" "${LOUDNESS_BATCH_SIZE:-$BATCH_SIZE} (default/env)"
  fi

  if (( LOUDNESS_COLORS_CLI )); then
    printf '  %-25s%s\n' "--colors:" "given (${LOUDNESS_USE_COLORS})"
  else
    printf '  %-25s%s\n' "--colors:" "not given (prompted/auto; selected: ${LOUDNESS_USE_COLORS:-no})"
  fi

  if (( LOUDNESS_READ_TIMEOUT_CLI )); then
    if (( LOUDNESS_READ_TIMEOUT == 0 )); then
      printf '  %-25s%s\n' "--timeout:" "given (0 — wait forever for each answer)"
    else
      printf '  %-25s%s\n' "--timeout:" "given (${LOUDNESS_READ_TIMEOUT}s per interactive answer)"
    fi
  elif (( LOUDNESS_READ_TIMEOUT == 0 )); then
    printf '  %-25s%s\n' "--timeout:" "not given (wait forever for each answer)"
  else
    printf '  %-25s%s\n' "--timeout:" "${LOUDNESS_READ_TIMEOUT}s (env LOUDNESS_READ_TIMEOUT)"
  fi

  printf '  %-25s%s\n' "Start dir:" "$LOUDNESS_INVOCATION_CWD"
  loudness_print_run_settings_equivalent_cli
  echo
}

prompt_scan_scope() {
  (( PRINT_CLI_ONLY )) && loudness_print_cli_only_section 'Scan scope'
  loudness_print_question 'What should be scanned?'
  loudness_init_colors
  loudness_arrow_menu s \
    "s|Also subdirectories (default)" \
    "c|Current directory only" \
    "q|Quit"
  case "$(loudness_choice "$REPLY")" in
    q) loudness_quit_now ;;
    c) LOUDNESS_SCAN_SCOPE=current ;;
    *) LOUDNESS_SCAN_SCOPE=subdirs ;;
  esac
  loudness_print_selected "$(loudness_scan_scope_label)"
  cli_equiv_note "CLI: --scope ${LOUDNESS_SCAN_SCOPE}"
}

loudness_trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

loudness_operand_looks_like_mask() {
  local s="$1"
  [[ "$s" == *'*'* || "$s" == *'?'* || "$s" == *'['* ]]
}

loudness_classify_cli_operands() {
  local f
  CLI_FILE_OPERANDS=()
  CLI_DIR_OPERANDS=()
  CLI_MASK_OPERANDS=()
  (( ${#CLI_FILES[@]} == 0 )) && return 0
  for f in "${CLI_FILES[@]}"; do
    if [[ -f "$f" ]]; then
      CLI_FILE_OPERANDS+=( "$f" )
    elif [[ -d "$f" ]]; then
      CLI_DIR_OPERANDS+=( "$f" )
    elif loudness_operand_looks_like_mask "$f"; then
      CLI_MASK_OPERANDS+=( "$f" )
    elif [[ -e "$f" ]]; then
      echo "ERROR: not a regular file or directory: $f" >&2
      return 1
    else
      echo "ERROR: not found: $f" >&2
      return 1
    fi
  done
  return 0
}

# Scope matters for a full-tree scan, a folder, or a mask. Named files do not use it.
loudness_operands_need_scope() {
  (( ${#CLI_FILES[@]} == 0 )) && return 0
  (( ${#CLI_DIR_OPERANDS[@]} > 0 )) && return 0
  (( ${#CLI_MASK_OPERANDS[@]} > 0 )) && return 0
  return 1
}

loudness_is_media_path() {
  local f="$1" ext e
  ext="${f##*.}"
  ext="${ext,,}"
  [[ -n "$ext" && "$ext" != "$f" ]] || return 1
  for e in "${MEDIA_EXTENSIONS[@]}"; do
    [[ "$ext" == "$e" ]] && return 0
  done
  return 1
}

# True for an aside original: clip.mp4.original-backup.mp4, and a dated copy
# moved aside on a later run: clip.mp4.original-backup.YYYYMMDD-HHMMSS.mp4
# or clip.mp4.original-backup.YYYYMMDD-HHMMSS.N.mp4.
loudness_is_original_backup() {
  local base="${1##*/}" ext stem inner inner_ext dated=""
  [[ "$base" == *.* ]] || return 1
  ext="${base##*.}"
  ext="${ext,,}"
  stem="${base%.*}"
  if [[ "${stem,,}" == *.loudness-temp-backup.* || "${stem,,}" == *.loudness-temp-backup ]]; then
    loudness_is_media_path "$1"
    return
  fi
  if [[ "${stem,,}" =~ ^(.*)\.original-backup\.([0-9]{8}-[0-9]{6})(\.[0-9]+)?$ ]]; then
    inner="${BASH_REMATCH[1]}"
    dated=1
  elif [[ "${stem,,}" == *.original-backup ]]; then
    inner="${stem:0:${#stem}-16}"
  else
    return 1
  fi
  [[ "$inner" == *.* ]] || return 1
  inner_ext="${inner##*.}"
  [[ "${inner_ext,,}" == "$ext" ]] || return 1
  loudness_is_media_path "$1"
}

# Case-insensitive glob. A mask with "/" matches the relative path (* matches
# across "/"); otherwise it matches the file name only.
loudness_path_matches_mask() {
  local rel="$1" mask="$2" base rc=0 had=0
  rel="${rel#./}"
  base="${rel##*/}"
  shopt -q nocasematch && had=1
  shopt -s nocasematch
  if [[ "$mask" == */* ]]; then
    [[ "$rel" == $mask ]] || rc=1
  else
    [[ "$base" == $mask ]] || rc=1
  fi
  if (( had )); then
    shopt -s nocasematch
  else
    shopt -u nocasematch
  fi
  return "$rc"
}

loudness_file_matches_exclude() {
  local f="$1" m
  (( ${#LOUDNESS_EXCLUDE_MASKS[@]} == 0 )) && return 1
  for m in "${LOUDNESS_EXCLUDE_MASKS[@]}"; do
    loudness_path_matches_mask "$f" "$m" && return 0
  done
  return 1
}

loudness_append_exclude_list() {
  local raw="$1" part
  local -a parts=()
  IFS=';' read -r -a parts <<< "$raw"
  for part in "${parts[@]}"; do
    part="$(loudness_trim "$part")"
    [[ -n "$part" ]] && LOUDNESS_EXCLUDE_MASKS+=( "$part" )
  done
}

loudness_resolve_exclude_from_env() {
  local -a cleaned=()
  local m t
  if (( ${#LOUDNESS_EXCLUDE_MASKS[@]} > 0 )); then
    for m in "${LOUDNESS_EXCLUDE_MASKS[@]}"; do
      t="$(loudness_trim "$m")"
      [[ -n "$t" ]] && cleaned+=( "$t" )
    done
    LOUDNESS_EXCLUDE_MASKS=( "${cleaned[@]}" )
  fi
  if (( LOUDNESS_EXCLUDE_CLI )); then
    if [[ -n "${LOUDNESS_EXCLUDE:-}" ]]; then
      echo "NOTE: --exclude overrides LOUDNESS_EXCLUDE." >&2
    fi
    return 0
  fi
  [[ -n "${LOUDNESS_EXCLUDE:-}" ]] || return 0
  loudness_append_exclude_list "$LOUDNESS_EXCLUDE"
  if (( ${#LOUDNESS_EXCLUDE_MASKS[@]} > 0 )); then
    LOUDNESS_EXCLUDE_FROM_ENV=1
  fi
}

loudness_exclude_label() {
  local IFS=';'
  printf '%s' "${LOUDNESS_EXCLUDE_MASKS[*]}"
}

loudness_shell_quote() {
  local s="$1"
  if [[ -z "$s" || "$s" == *[![:alnum:]_./@=+-]* ]]; then
    if [[ "$s" != *\'* ]]; then
      printf "'%s'" "$s"
      return 0
    fi
  fi
  printf '%q' "$s"
}

loudness_operands_brief() {
  local -a shown=()
  local n i limit=4 out="" item
  n=${#CLI_FILES[@]}
  (( n == 0 )) && return 0
  if (( n <= 6 )); then
    for (( i = 0; i < n; i++ )); do
      shown+=( "$(loudness_shell_quote "${CLI_FILES[$i]}")" )
    done
  else
    for (( i = 0; i < limit; i++ )); do
      shown+=( "$(loudness_shell_quote "${CLI_FILES[$i]}")" )
    done
    shown+=( "and $(( n - limit )) more" )
  fi
  for item in "${shown[@]}"; do
    if [[ -n "$out" ]]; then
      out+=", "
    fi
    out+="$item"
  done
  printf '%s' "$out"
}

loudness_files_settings_value() {
  local s
  if (( ${#CLI_FILES[@]} == 0 )); then
    printf 'not given (all media in scope; %s to process)' "${#MEDIA_FILES[@]}"
    return 0
  fi
  s="given ($(loudness_operands_brief) → ${LOUDNESS_MATCHED_BEFORE_EXCLUDE} matched"
  if (( LOUDNESS_SKIPPED_NONMEDIA > 0 )); then
    s+=", ${LOUDNESS_SKIPPED_NONMEDIA} non-media skipped"
  fi
  if (( LOUDNESS_EXCLUDED_COUNT > 0 )); then
    s+=", ${LOUDNESS_EXCLUDED_COUNT} excluded"
  fi
  s+=", ${#MEDIA_FILES[@]} to process)"
  printf '%s' "$s"
}

loudness_found_source_note() {
  if (( ${#CLI_FILES[@]} == 0 )); then
    printf 'scope: %s' "$(loudness_scan_scope_label)"
    return 0
  fi
  if loudness_operands_need_scope; then
    printf 'from %s, scope: %s' "$(loudness_operands_brief)" "$(loudness_scan_scope_label)"
  else
    printf 'from %s' "$(loudness_operands_brief)"
  fi
}

loudness_print_no_media_message() {
  if (( LOUDNESS_MATCHED_BEFORE_EXCLUDE > 0 )) && (( ${#MEDIA_FILES[@]} == 0 )); then
    echo "All ${LOUDNESS_MATCHED_BEFORE_EXCLUDE} matching media file(s) were excluded."
  elif (( ${#CLI_FILES[@]} > 0 )); then
    echo "No supported audio/video files matched the files, folders, or masks given."
    if loudness_operands_need_scope; then
      echo "Scope: $(loudness_scan_scope_label)."
    fi
  else
    echo "No supported audio/video files found under $(pwd) ($(loudness_scan_scope_label))."
  fi
  echo "Extensions: ${MEDIA_EXTENSIONS[*]}"
}

loudness_apply_exclude_masks() {
  local -a kept=()
  local f excluded=0
  (( ${#LOUDNESS_EXCLUDE_MASKS[@]} == 0 )) && return 0
  for f in "${MEDIA_FILES[@]}"; do
    if loudness_file_matches_exclude "$f"; then
      excluded=$(( excluded + 1 ))
    else
      kept+=( "$f" )
    fi
  done
  LOUDNESS_EXCLUDED_COUNT=$excluded
  if (( ${#kept[@]} > 0 )); then
    MEDIA_FILES=( "${kept[@]}" )
  else
    MEDIA_FILES=()
  fi
}

prompt_exclude_interactive() {
  local input="" before part
  local -a original=() trial=() parts=()

  (( ${#MEDIA_FILES[@]} == 0 )) && return 0

  before=${#MEDIA_FILES[@]}
  original=( "${MEDIA_FILES[@]}" )

  (( PRINT_CLI_ONLY )) && loudness_print_cli_only_section 'Exclude'
  echo "$(loudness_prompt_ts) Found $(loudness_media_files_scan_summary) ($(loudness_found_source_note))"
  loudness_print_question 'Exclude any of these files?'
  script_echo_option '  [Enter] None (default) — scan every file listed above'
  echo '  masks   Case-insensitive globs, separated by ;   e.g. *Proxy*;backup/*'
  echo '          No "/" matches the file name; "/" matches the relative path (* crosses "/")'
  echo '  [q/e]   Quit'

  while true; do
    loudness_printf_prompt '%s Exclude mask(s) [Enter=none]: ' "$(loudness_prompt_ts)"
    flush_stdin
    loudness_prompt_wait_begin
    if loudness_read_line_timed input; then
      :
    else
      input=""
    fi
    loudness_prompt_wait_end
    input="${input%$'\r'}"
    if loudness_line_input_is_quit "$input"; then
      loudness_quit_now
    fi
    input="$(loudness_trim "$input")"
    if [[ -z "$input" ]]; then
      loudness_print_selected 'exclude none'
      return 0
    fi

    trial=()
    IFS=';' read -r -a parts <<< "$input"
    for part in "${parts[@]}"; do
      part="$(loudness_trim "$part")"
      [[ -n "$part" ]] && trial+=( "$part" )
    done
    if (( ${#trial[@]} == 0 )); then
      loudness_print_selected 'exclude none'
      return 0
    fi

    LOUDNESS_EXCLUDE_MASKS=( "${trial[@]}" )
    MEDIA_FILES=( "${original[@]}" )
    loudness_apply_exclude_masks
    if (( ${#MEDIA_FILES[@]} == 0 )); then
      echo "No files left (all ${before} excluded by $(loudness_exclude_label)). Try a different mask, or Enter for none."
      MEDIA_FILES=( "${original[@]}" )
      LOUDNESS_EXCLUDE_MASKS=()
      LOUDNESS_EXCLUDED_COUNT=0
      continue
    fi

    LOUDNESS_EXCLUDE_PROMPTED=1
    loudness_print_selected "exclude $(loudness_exclude_label) — ${#MEDIA_FILES[@]} file(s) left"
    for part in "${LOUDNESS_EXCLUDE_MASKS[@]}"; do
      cli_equiv_note "CLI: --exclude ${part}"
    done
    return 0
  done
}

# Empty "${found[@]}" still runs printf once → blank line → fake empty path.
_collect_media_find() {
  local root="$1" recursive="$2"
  local -a found=() depth=()
  local f ext
  declare -A seen=()

  if [[ "$root" != "/" ]]; then
    root="${root%/}"
  fi
  [[ -n "$root" ]] || root="."
  if (( ! recursive )); then
    depth=( -maxdepth 1 )
  fi

  for ext in "${MEDIA_EXTENSIONS[@]}"; do
    while IFS= read -r -d '' f; do
      f="${f#./}"
      [[ -f "$f" ]] || continue
      [[ -n "${seen[$f]+x}" ]] && continue
      seen[$f]=1
      found+=( "$f" )
    done < <(find "$root" "${depth[@]}" -type f -iname "*.${ext}" -print0 2>/dev/null)
  done

  (( ${#found[@]} > 0 )) && printf '%s\n' "${found[@]}"
}

collect_media_files_current_dir() {
  _collect_media_find . 0
}

collect_media_files_subdirs() {
  _collect_media_find . 1
}

collect_media_files_under_dir() {
  local rec=0
  [[ "$LOUDNESS_SCAN_SCOPE" == subdirs ]] && rec=1
  _collect_media_find "$1" "$rec"
}

loudness_collect_reset() {
  _LOUDNESS_COLLECT_FOUND=()
  unset _LOUDNESS_COLLECT_SEEN
  declare -gA _LOUDNESS_COLLECT_SEEN=()
  unset _LOUDNESS_NONMEDIA_SEEN
  declare -gA _LOUDNESS_NONMEDIA_SEEN=()
}

loudness_collect_add() {
  local p="$1"
  [[ -n "$p" ]] || return 0
  p="${p#./}"
  [[ -f "$p" ]] || return 0
  [[ -n "${_LOUDNESS_COLLECT_SEEN[$p]+x}" ]] && return 0
  if loudness_is_original_backup "$p"; then
    _LOUDNESS_COLLECT_SEEN["$p"]=1
    LOUDNESS_SKIPPED_ORIGINAL_BACKUP=$(( LOUDNESS_SKIPPED_ORIGINAL_BACKUP + 1 ))
    return 0
  fi
  _LOUDNESS_COLLECT_SEEN["$p"]=1
  _LOUDNESS_COLLECT_FOUND+=( "$p" )
}

collect_media_files() {
  local -a pool=() dirfiles=()
  local f d m p

  loudness_collect_reset
  LOUDNESS_SKIPPED_NONMEDIA=0
  LOUDNESS_SKIPPED_ORIGINAL_BACKUP=0

  if (( ${#CLI_FILES[@]} == 0 )); then
    if [[ "$LOUDNESS_SCAN_SCOPE" == subdirs ]]; then
      mapfile -t pool < <(collect_media_files_subdirs)
    else
      mapfile -t pool < <(collect_media_files_current_dir)
    fi
    for f in "${pool[@]}"; do
      loudness_collect_add "$f"
    done
  else
    for f in "${CLI_FILE_OPERANDS[@]}"; do
      if ! loudness_is_media_path "$f"; then
        [[ -n "${_LOUDNESS_NONMEDIA_SEEN[$f]+x}" ]] && continue
        _LOUDNESS_NONMEDIA_SEEN["$f"]=1
        LOUDNESS_SKIPPED_NONMEDIA=$(( LOUDNESS_SKIPPED_NONMEDIA + 1 ))
        continue
      fi
      loudness_collect_add "$f"
    done

    for f in "${CLI_DIR_OPERANDS[@]}"; do
      dirfiles=()
      mapfile -t dirfiles < <(collect_media_files_under_dir "$f")
      for d in "${dirfiles[@]}"; do
        loudness_collect_add "$d"
      done
    done

    if (( ${#CLI_MASK_OPERANDS[@]} > 0 )); then
      pool=()
      if [[ "$LOUDNESS_SCAN_SCOPE" == subdirs ]]; then
        mapfile -t pool < <(collect_media_files_subdirs)
      else
        mapfile -t pool < <(collect_media_files_current_dir)
      fi
      for p in "${pool[@]}"; do
        [[ -n "$p" ]] || continue
        for m in "${CLI_MASK_OPERANDS[@]}"; do
          if loudness_path_matches_mask "$p" "$m"; then
            loudness_collect_add "$p"
            break
          fi
        done
      done
    fi
  fi

  if (( ${#_LOUDNESS_COLLECT_FOUND[@]} == 0 )); then
    MEDIA_FILES=()
    return 0
  fi

  mapfile -t MEDIA_FILES < <(
    for f in "${_LOUDNESS_COLLECT_FOUND[@]}"; do
      [[ -n "$f" ]] || continue
      printf '%s\n' "$f"
    done | LC_ALL=C sort -u
  )
}

loudness_media_files_scan_summary() {
  local file ext line count breakdown
  declare -A ext_count=()
  local -a parts=()

  for file in "${MEDIA_FILES[@]}"; do
    [[ -n "$file" ]] || continue
    ext="${file##*.}"
    ext="${ext,,}"
    [[ -n "$ext" ]] || continue
    ext_count["$ext"]=$(( ${ext_count[$ext]:-0} + 1 ))
  done

  if (( ${#MEDIA_FILES[@]} == 0 )); then
    echo '0'
    return
  fi

  while IFS= read -r line; do
    count="${line%%$'\t'*}"
    ext="${line#*$'\t'}"
    parts+=( "${count} ${ext}" )
  done < <(
    for ext in "${!ext_count[@]}"; do
      printf '%d\t%s\n' "${ext_count[$ext]}" "$ext"
    done | LC_ALL=C sort -t $'\t' -k1,1nr -k2,2
  )

  breakdown=$(IFS=', '; echo "${parts[*]}")
  echo "${#MEDIA_FILES[@]} (${breakdown})"
}

LOUDNESS_FFPROBE_PROBE_WARNED=0
LOUDNESS_FFMPEG_MEASURE_FALLBACK_WARNED=0
LOUDNESS_FFMPEG_CRASH_WARNED=0
LOUDNESS_LAST_PROBE_RC=0
LOUDNESS_VD_RC=0
LOUDNESS_VD_MAX=""
LOUDNESS_VD_MEAN=""
LOUDNESS_VD_STDERR=""

loudness_file_is_mpegts() {
  local base="${1##*/}"
  base="${base,,}"
  [[ "$base" == *.ts || "$base" == *.mts ]]
}

loudness_subprocess_exit_label() {
  local rc="$1"
  if (( rc > 128 )); then
    printf 'signal %s' "$(( rc - 128 ))"
  elif (( rc != 0 )); then
    printf 'exit %s' "$rc"
  else
    printf 'ok'
  fi
}

loudness_warn_ffprobe_probe_failed_once() {
  local file="$1" rc="$2"
  (( LOUDNESS_FFPROBE_PROBE_WARNED )) && return 0
  LOUDNESS_FFPROBE_PROBE_WARNED=1
  echo "WARNING: ffprobe failed on $(basename -- "$file") ($(loudness_subprocess_exit_label "$rc")) — trying ffmpeg volumedetect anyway." >&2
  if (( rc > 128 )); then
    echo 'WARNING: ffprobe may have crashed (segmentation fault). Consider updating ffmpeg/ffprobe or using distro packages instead of static builds.' >&2
  fi
}

loudness_warn_ffmpeg_measure_fallback_once() {
  (( LOUDNESS_FFMPEG_MEASURE_FALLBACK_WARNED )) && return 0
  LOUDNESS_FFMPEG_MEASURE_FALLBACK_WARNED=1
  echo 'WARNING: ffmpeg volumedetect needed a simpler fallback for some file(s) (common with MPEG-TS and static ffmpeg builds).' >&2
}

loudness_warn_ffmpeg_crashed_once() {
  (( LOUDNESS_FFMPEG_CRASH_WARNED )) && return 0
  LOUDNESS_FFMPEG_CRASH_WARNED=1
  echo 'ERROR: ffmpeg crashed measuring some file(s) — file(s) may still have audio; install a newer ffmpeg (e.g. apt or ffmpeg-install.sh source build).' >&2
}

# Append MPEG-TS probe options to a bash array (nameref).
loudness_ffprobe_input_opts_for_file() {
  local file="$1"
  local -n _opts=$2
  if loudness_file_is_mpegts "$file"; then
    _opts+=(-analyzeduration 50M -probesize 50M)
  fi
}

# stdout: 0 = audio stream found, 1 = no audio, 2 = probe error/crash.
file_audio_probe_status() {
  local file="$1"
  local -a fp_args=(-v error) out=""

  LOUDNESS_LAST_PROBE_RC=0
  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(-select_streams a:0 -show_entries stream=index -of csv=p=0 -- "$file")

  out="$(ffprobe "${fp_args[@]}" 2>/dev/null)" || LOUDNESS_LAST_PROBE_RC=$?
  LOUDNESS_LAST_PROBE_RC="${LOUDNESS_LAST_PROBE_RC:-0}"

  if [[ -n "$out" ]]; then
    printf '0'
    return 0
  fi
  if (( LOUDNESS_LAST_PROBE_RC == 0 )); then
    printf '1'
    return 0
  fi
  printf '2'
  return 0
}

file_has_audio_stream() {
  [[ "$(file_audio_probe_status "$1")" == 0 ]]
}

loudness_validate_scan_percent() {
  local v="$1"
  [[ "$v" =~ ^[0-9]+$ ]] || return 1
  (( v >= 1 && v <= 100 )) || return 1
  return 0
}

loudness_validate_scan_percent_min_mb() {
  [[ "$1" =~ ^[1-9][0-9]*$ ]]
}

loudness_scan_percent_min_bytes_from_mb() {
  awk -v mb="$1" 'BEGIN { printf "%.0f", mb * 1048576 }'
}

loudness_finalize_scan_percent_min_bytes() {
  if ! loudness_validate_scan_percent_min_mb "$LOUDNESS_SCAN_PERCENT_MIN_MB"; then
    echo "Invalid LOUDNESS_SCAN_PERCENT_MIN_MB / --scan-percent-min-mb: ${LOUDNESS_SCAN_PERCENT_MIN_MB} (use a positive integer)" >&2
    return 1
  fi
  LOUDNESS_SCAN_PERCENT_MIN_BYTES="$(loudness_scan_percent_min_bytes_from_mb "$LOUDNESS_SCAN_PERCENT_MIN_MB")"
  return 0
}

loudness_scan_sample_description() {
  if (( LOUDNESS_SCAN_PERCENT >= 100 )); then
    printf '%s' 'full file'
    return 0
  fi
  local lo hi
  lo=$(( (100 - LOUDNESS_SCAN_PERCENT) / 2 ))
  hi=$(( lo + LOUDNESS_SCAN_PERCENT ))
  printf 'middle %d%% of files > %s MiB (from %d%% to %d%% of duration; others: full file)' \
    "$LOUDNESS_SCAN_PERCENT" "$LOUDNESS_SCAN_PERCENT_MIN_MB" "$lo" "$hi"
}

print_loudness_scan_sample_info() {
  echo "Scan sample: $(loudness_scan_sample_description)"
}

prompt_scan_percent_interactive() {
  local input=""

  loudness_print_question 'Percentage of each large file to scan for max/mean volume?'
  echo "  Applies only to files over ${LOUDNESS_SCAN_PERCENT_MIN_MB} MiB; smaller files are scanned in full."
  echo '  1–100: percentage of each large file to scan (default 100 = full file; e.g. 50 scans the middle 25%–75%).'
  echo '  [q/e] Quit'
  loudness_printf_prompt '%s Scan percent [100]: ' "$(loudness_prompt_ts)"
  loudness_prompt_wait_begin
  if loudness_read_line_timed input; then
    :
  else
    input=""
  fi
  loudness_prompt_wait_end
  input="${input%$'\r'}"
  if loudness_line_input_is_quit "$input"; then
    loudness_quit_now
  fi
  if [[ -z "$input" ]]; then
    LOUDNESS_SCAN_PERCENT=100
  elif loudness_validate_scan_percent "$input"; then
    LOUDNESS_SCAN_PERCENT="$input"
  else
    echo 'Invalid scan percent. Using default: 100'
    LOUDNESS_SCAN_PERCENT=100
  fi
  if (( LOUDNESS_SCAN_PERCENT == 100 )); then
    loudness_print_selected 'scan 100% (full file)'
  else
    loudness_print_selected "scan ${LOUDNESS_SCAN_PERCENT}% of each large file"
  fi
  if (( LOUDNESS_SCAN_PERCENT != 100 )); then
    cli_equiv_note "CLI: --scan-percent ${LOUDNESS_SCAN_PERCENT}"
  fi
  if (( LOUDNESS_SCAN_PERCENT_MIN_MB != 200 )); then
    cli_equiv_note "CLI: --scan-percent-min-mb ${LOUDNESS_SCAN_PERCENT_MIN_MB}"
  fi
}

resolve_scan_percent_settings() {
  loudness_finalize_scan_percent_min_bytes || return 1

  if loudness_wants_wizard_prompts && (( ! LOUDNESS_SCAN_PERCENT_CLI )); then
    prompt_scan_percent_interactive
    return 0
  fi

  if [[ -z "$LOUDNESS_SCAN_PERCENT" ]]; then
    LOUDNESS_SCAN_PERCENT=100
  elif ! loudness_validate_scan_percent "$LOUDNESS_SCAN_PERCENT"; then
    echo "Invalid LOUDNESS_SCAN_PERCENT / --scan-percent: ${LOUDNESS_SCAN_PERCENT} (use 1–100)" >&2
    return 1
  fi
  return 0
}

media_duration_seconds() {
  local file="$1" d
  command -v ffprobe >/dev/null 2>&1 || return 1
  d="$(ffprobe -v error -show_entries format=duration \
    -of default=noprint_wrappers=1:nokey=1 -- "$file" 2>/dev/null)" || return 1
  [[ -n "$d" ]] || return 1
  awk -v d="$d" 'BEGIN { if (d+0 > 0) printf "%.3f\n", d+0; else exit 1 }'
}

# stdout: start_sec scan_sec; return 0 partial window, 1 use full file.
loudness_scan_window_for_file() {
  local file="$1"
  local percent="${LOUDNESS_SCAN_PERCENT:-100}"
  local min_bytes="${LOUDNESS_SCAN_PERCENT_MIN_BYTES:-0}"
  local min_scan_sec="${LOUDNESS_SCAN_PARTIAL_MIN_SEC:-1}"
  local sz du

  (( percent < 100 )) || return 1
  loudness_file_is_mpegts "$file" && return 1
  sz="$(loudness_file_size_bytes "$file")"
  (( sz > min_bytes )) || return 1
  dur="$(media_duration_seconds "$file")" || return 1
  awk -v d="$dur" -v p="$percent" -v min="$min_scan_sec" 'BEGIN {
    scan = d * p / 100.0
    start = d * (100 - p) / 200.0
    if (scan < min) exit 1
    if (start < 0) start = 0
    if (start + scan > d + 0.001) scan = d - start
    if (scan < min) exit 1
    printf "%.3f %.3f\n", start, scan
    exit 0
  }' || return 1
  return 0
}

parse_volumedetect_db() {
  local blob="$1" key="$2"
  awk -v key="$key" '
    index($0, key ":") {
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^-?[0-9]+(\.[0-9]+)?$/ && (i == NF || $(i + 1) == "dB")) {
          print $i
          exit
        }
      }
    }
  ' <<<"$blob"
}

# Peak and average both at or below this (dB) means the track is present but empty.
LOUDNESS_EMPTY_TRACK_DB=-70
LOUDNESS_EMPTY_WARN_COUNT=0
LOUDNESS_NODATA_WARN_COUNT=0
# file -> audio ordinals that need loudnorm while the default track stays as it is
declare -A LOUDNESS_TRACK_NORM=()
declare -A LOUDNESS_TRACK_NORM_MAX=()
declare -A LOUDNESS_TRACK_NORM_MEAN=()
declare -A LOUDNESS_TRACK_NORM_STATUS=()
declare -A LOUDNESS_TRACK_NORM_ORD=()
declare -A LOUDNESS_EMPTY_TRACKS=()
declare -A LOUDNESS_EMPTY_NTRACKS=()
declare -A LOUDNESS_EMPTY_SWAP=()
declare -A LOUDNESS_EMPTY_DEFAULT_N=()
declare -A LOUDNESS_EMPTY_DEFAULT_ORD=()
declare -ga LOUDNESS_EMPTY_FILES=()
# Set by the empty-audio question: remove, swap, default, leave, batch, finish, quit.
LOUDNESS_EMPTY_CHOICE_ACTION=""
LOUDNESS_EMPTY_CHOICE_DEFAULT_N=""
declare -gA LOUDNESS_BLOCK_SAVED=()
declare -gA LOUDNESS_BLOCK_SAVED_N=()
declare -gA LOUDNESS_BLOCK_SAVED_EXTRA=()

# True when both levels are numbers at or below the empty-track floor.
loudness_track_is_empty() {
  local max_db="$1" mean_db="$2"
  [[ "$max_db" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || return 1
  [[ "$mean_db" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || return 1
  awk -v max="$max_db" -v mean="$mean_db" -v floor="$LOUDNESS_EMPTY_TRACK_DB" 'BEGIN {
    exit !((max + 0 <= floor + 0) && (mean + 0 <= floor + 0))
  }'
}

loudness_mark_track_empty() {
  local file="$1" ord="$2"
  local cur="${LOUDNESS_EMPTY_TRACKS[$file]:-}"
  LOUDNESS_EMPTY_TRACKS["$file"]="${cur} ${ord}"
  LOUDNESS_EMPTY_WARN_COUNT=$(( LOUDNESS_EMPTY_WARN_COUNT + 1 ))
}

loudness_track_marked_empty() {
  local file="$1" ord="$2"
  local cur="${LOUDNESS_EMPTY_TRACKS[$file]:-}"
  [[ " ${cur} " == *" ${ord} "* ]]
}

# One line per audio stream: ordinal|codec|channels|layout|language|default
loudness_list_audio_tracks() {
  local file="$1"
  local -a fp_args=(-v error)

  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(
    -select_streams a
    -show_entries stream=index,codec_name,channels,channel_layout:stream_tags=language:stream_disposition=default
    -of compact=p=0:nk=0
    -- "$file"
  )
  # FFmpeg 9 prints a timecode track group first, then the same streams again.
  # Keep one row per stream index, and keep the copy that carries disposition.
  ffprobe "${fp_args[@]}" 2>/dev/null | awk '
    BEGIN { n = 0 }
    /codec_name=/ || /channels=/ {
      codec = ""; channels = ""; layout = ""; lang = ""; def = ""; idx = ""
      rich = index($0, "disposition:default=") > 0
      nfields = split($0, f, "|")
      for (i = 1; i <= nfields; i++) {
        split(f[i], kv, "=")
        key = kv[1]
        val = substr(f[i], length(key) + 2)
        if (key == "index") idx = val
        else if (key == "codec_name") codec = val
        else if (key == "channels") channels = val
        else if (key == "channel_layout") layout = val
        else if (key == "tag:language" || key == "language") lang = val
        else if (key == "disposition:default") def = val
      }
      if (idx == "") {
        if (def == "") def = "0"
        printf "%d|%s|%s|%s|%s|%s\n", n, codec, channels, layout, lang, def
        n++
        next
      }
      if (!(idx in ord_of)) {
        ord_of[idx] = n
        seq[n] = idx
        n++
      } else if (rich_of[idx] && !rich) {
        next
      }
      codec_of[idx] = codec
      channels_of[idx] = channels
      layout_of[idx] = layout
      lang_of[idx] = lang
      def_of[idx] = def
      if (rich) rich_of[idx] = 1
    }
    END {
      for (i = 0; i < n; i++) {
        idx = seq[i]
        def = def_of[idx]
        if (def == "") def = "0"
        printf "%d|%s|%s|%s|%s|%s\n", i, codec_of[idx], channels_of[idx], layout_of[idx], lang_of[idx], def
      }
    }
  '
}

loudness_track_label() {
  local ord="$1" codec="$2" channels="$3" layout="$4" lang="$5" def="$6"
  local layout_s="$layout"

  [[ -n "$codec" ]] || codec="audio"
  if [[ -z "$layout_s" || "$layout_s" == unknown || "$layout_s" == N/A || "$layout_s" == *"channels" ]]; then
    if [[ -n "$channels" && "$channels" != N/A ]]; then
      layout_s="${channels}ch"
    else
      layout_s="?"
    fi
  fi
  printf '  a:%s %s %s' "$ord" "$codec" "$layout_s"
  if [[ -n "$lang" && "$lang" != und && "$lang" != N/A ]]; then
    printf ' %s' "$lang"
  fi
  if [[ "$def" == 1 ]]; then
    printf ' default'
  fi
}

# Why a listed track produced no peak. LOUDNESS_VD_STDERR is the last ffmpeg run.
loudness_nodata_reason() {
  local blob="${LOUDNESS_VD_STDERR:-}"
  if grep -qiE 'does not contain any stream|Stream map .* matches no streams' <<<"$blob"; then
    printf 'no packets in that stream'
    return 0
  fi
  if grep -qiE 'nothing was encoded|Output file is empty' <<<"$blob"; then
    printf 'no audio samples'
    return 0
  fi
  if grep -qiE 'Invalid data|Error while decoding|channel element|exceeds limit' <<<"$blob"; then
    printf 'ffmpeg could not decode the packets'
    return 0
  fi
  printf 'ffmpeg returned no peak'
}

loudness_warn_nodata_track() {
  local file="$1" label="$2" reason="$3"
  label="${label#"${label%%[![:space:]]*}"}"
  loudness_queue_scan_line "$(printf '%b  NOTE%b  %s is in the file, but %s.' "$YELLOW" "$RESET" "$label" "$reason")"
  LOUDNESS_BLOCK_EXTRA=1
  LOUDNESS_NODATA_WARN_COUNT=$(( LOUDNESS_NODATA_WARN_COUNT + 1 ))
}

# Suggest removing tracks the scan marked empty. The removal itself remeasures first.
loudness_suggest_remove_empty_tracks() {
  local file="$1" ntracks="$2"
  local ords="${LOUDNESS_EMPTY_TRACKS[$file]:-}"
  local ord list="" empty_n=0 kept_n=0
  local -a empty_ords=()

  ords="${ords# }"
  [[ -n "$ords" ]] || return 0
  for ord in $ords; do
    empty_ords+=("$ord")
    empty_n=$((empty_n + 1))
    if [[ -n "$list" ]]; then
      list+=", a:${ord}"
    else
      list="a:${ord}"
    fi
  done
  kept_n=$(( ntracks - empty_n ))
  (( kept_n < 0 )) && kept_n=0
  LOUDNESS_EMPTY_NTRACKS["$file"]=$ntracks

  if (( kept_n == 0 )); then
    if (( empty_n == 1 )); then
      loudness_queue_scan_line "$(printf '%b  SUGGEST%b  %s is empty. Remove that audio track. The picture stays.' "$YELLOW" "$RESET" "$list")"
    else
      loudness_queue_scan_line "$(printf '%b  SUGGEST%b  %s are empty. Remove those audio tracks. The picture stays.' "$YELLOW" "$RESET" "$list")"
    fi
  elif (( empty_n == 1 )); then
    loudness_queue_scan_line "$(printf '%b  SUGGEST%b  remove empty %s. The other audio stays.' "$YELLOW" "$RESET" "$list")"
  else
    loudness_queue_scan_line "$(printf '%b  SUGGEST%b  remove empty %s. The other audio stays.' "$YELLOW" "$RESET" "$list")"
  fi
  LOUDNESS_BLOCK_EXTRA=1
}

# Track 1 dead (mic not connected) and track 2 usable: point at the swap script.
loudness_suggest_swap_quiet_first_track() {
  local file="$1" first="${2:-}" second="${3:-}"
  local quiet_label="" usable_label=""

  case "$first" in
    EMPTY) quiet_label="empty" ;;
    NO_PROCESS|TOO_QUIET) quiet_label="very quiet" ;;
    *) return 0 ;;
  esac
  case "$second" in
    NORMAL) usable_label="normal" ;;
    PERFECT) usable_label="loud" ;;
    *) return 0 ;;
  esac

  loudness_queue_scan_line "$(printf '%b  SUGGEST%b  or swap the tracks, so track 2 becomes track 1 and the default.' "$YELLOW" "$RESET")"
  loudness_queue_scan_line "$(printf '           audio-pgm-swap-audio.sh --order 2,1 --subtitles no -- %q' "$file")"
  LOUDNESS_EMPTY_SWAP["$file"]=1
}

# Default track is empty or very quiet, and another track is normal or loud.
loudness_suggest_better_default() {
  local file="$1"
  local -n st_status=$2
  local -n st_def=$3
  local -n st_max=$4
  local i def_i=-1 best_i=-1 quiet_label="" usable_label="" rank best_rank=0 take=0

  for i in "${!st_status[@]}"; do
    [[ "${st_def[$i]}" == 1 ]] || continue
    case "${st_status[$i]}" in
      EMPTY) quiet_label="empty" ;;
      NO_PROCESS|TOO_QUIET) quiet_label="very quiet" ;;
      *) continue ;;
    esac
    def_i=$i
    break
  done
  (( def_i >= 0 )) || return 0

  for i in "${!st_status[@]}"; do
    (( i == def_i )) && continue
    case "${st_status[$i]}" in
      NORMAL) rank=1 ;;
      PERFECT) rank=2 ;;
      *) continue ;;
    esac
    take=0
    if (( best_i < 0 || rank > best_rank )); then
      take=1
    elif (( rank == best_rank )) && awk -v a="${st_max[$i]}" -v b="${st_max[$best_i]}" 'BEGIN { exit !((a + 0) > (b + 0)) }'; then
      take=1
    fi
    if (( take )); then
      best_i=$i
      best_rank=$rank
      if (( rank == 2 )); then
        usable_label="loud"
      else
        usable_label="normal"
      fi
    fi
  done
  (( best_i >= 0 )) || return 0

  loudness_queue_scan_line "$(printf '%b  SUGGEST%b  or leave the order and mark a:%s as the default.' "$YELLOW" "$RESET" "$best_i")"
  loudness_queue_scan_line "$(printf '           audio-pgm-swap-audio.sh --default %s --subtitles no --languages all -- %q' "$((best_i + 1))" "$file")"
  LOUDNESS_EMPTY_DEFAULT_ORD["$file"]=$best_i
  LOUDNESS_EMPTY_DEFAULT_N["$file"]=$((best_i + 1))
}

# File row is not NORMAL/TOO QUIET, but another track is. Offer that track only.
loudness_note_nondefault_norm_tracks() {
  local file="$1" chosen_status="$2"
  local -n st_status=$3
  local -n st_max=$4
  local -n st_mean=$5
  local i ords="" rep_i=-1 rank=0 rep_rank=0

  case "$chosen_status" in
    NORMAL|TOO_QUIET) return 0 ;;
  esac
  for i in "${!st_status[@]}"; do
    case "${st_status[$i]}" in
      TOO_QUIET) rank=2 ;;
      NORMAL) rank=1 ;;
      *) continue ;;
    esac
    ords+=" $i"
    if (( rep_i < 0 || rank > rep_rank )); then
      rep_i=$i
      rep_rank=$rank
    fi
  done
  [[ -n "${ords# }" ]] || return 0
  LOUDNESS_TRACK_NORM[$file]="${ords# }"
  LOUDNESS_TRACK_NORM_MAX[$file]="${st_max[$rep_i]}"
  LOUDNESS_TRACK_NORM_MEAN[$file]="${st_mean[$rep_i]}"
  LOUDNESS_TRACK_NORM_STATUS[$file]="${st_status[$rep_i]}"
  LOUDNESS_TRACK_NORM_ORD[$file]="$rep_i"
}

# Run ffmpeg volumedetect; sets LOUDNESS_VD_RC / LOUDNESS_VD_MAX / LOUDNESS_VD_MEAN. Returns 0 if max_volume parsed.
loudness_volumedetect_run() {
  local rc=0
  LOUDNESS_VD_RC=0
  LOUDNESS_VD_MAX=""
  LOUDNESS_VD_MEAN=""
  LOUDNESS_VD_STDERR=""
  LOUDNESS_VD_STDERR="$(ffmpeg "$@" 2>&1)" || LOUDNESS_VD_RC=$?
  LOUDNESS_VD_RC="${LOUDNESS_VD_RC:-0}"
  LOUDNESS_VD_MAX="$(parse_volumedetect_db "$LOUDNESS_VD_STDERR" max_volume)"
  LOUDNESS_VD_MEAN="$(parse_volumedetect_db "$LOUDNESS_VD_STDERR" mean_volume)"
  [[ -n "$LOUDNESS_VD_MAX" ]]
}

loudness_measure_volumedetect_needs_fallback() {
  (( LOUDNESS_VD_RC > 128 )) && return 0
  [[ -z "$LOUDNESS_VD_MAX" && "$LOUDNESS_VD_RC" != 0 ]] && return 0
  return 1
}

measure_loudness() {
  local file="$1" mode="${2:-}" map_audio="${3:-}"
  local -a ff_args=(-hide_banner -nostats) plain=() ts_args=()
  local window start_sec scan_sec used_fallback=0

  if [[ "$mode" != full ]] && window="$(loudness_scan_window_for_file "$file")"; then
    read -r start_sec scan_sec <<<"$window"
    ff_args+=(-ss "$start_sec" -t "$scan_sec")
  fi

  ff_args+=(-i "$file")
  if [[ -n "$map_audio" ]]; then
    ff_args+=(-map "0:a:${map_audio}")
  fi
  ff_args+=(-vn -af volumedetect -f null /dev/null)
  if loudness_volumedetect_run "${ff_args[@]}"; then
    printf '%s %s\n' "$LOUDNESS_VD_MAX" "${LOUDNESS_VD_MEAN:-—}"
    return 0
  fi

  if loudness_measure_volumedetect_needs_fallback; then
    plain=(-hide_banner -nostats -i "$file")
    if [[ -n "$map_audio" ]]; then
      plain+=(-map "0:a:${map_audio}")
    fi
    plain+=(-vn -af volumedetect -f null /dev/null)
    if loudness_volumedetect_run "${plain[@]}"; then
      used_fallback=1
    elif loudness_file_is_mpegts "$file"; then
      ts_args=(-hide_banner -nostats -f mpegts -i "$file")
      if [[ -n "$map_audio" ]]; then
        ts_args+=(-map "0:a:${map_audio}")
      fi
      ts_args+=(-vn -af volumedetect -f null /dev/null)
      if loudness_volumedetect_run "${ts_args[@]}"; then
        used_fallback=1
      fi
    fi
    if (( used_fallback )); then
      loudness_warn_ffmpeg_measure_fallback_once
      printf '%s %s\n' "$LOUDNESS_VD_MAX" "${LOUDNESS_VD_MEAN:-—}"
      return 0
    fi
  fi

  if [[ -z "$LOUDNESS_VD_MAX" ]]; then
    if grep -qiE 'does not contain any stream|Stream map .* matches no streams|Output file #0 does not contain any stream' <<<"$LOUDNESS_VD_STDERR"; then
      return 2
    fi
    if (( LOUDNESS_VD_RC > 128 )); then
      return 5
    fi
    (( LOUDNESS_VD_RC != 0 )) && return 3
    return 4
  fi

  printf '%s %s\n' "$LOUDNESS_VD_MAX" "${LOUDNESS_VD_MEAN:-—}"
  return 0
}

format_db_display_value() {
  local db="$1"
  if [[ "$db" == '—' || "$db" == '-' || -z "$db" ]]; then
    printf '%s' '—'
    return 0
  fi
  db="${db%%[[:space:]]dB*}"
  db="${db//[[:space:]]/}"
  printf '%s dB' "$(loudness_format_db_number "$db")"
}

# One dB value as "0.0" or "-3.2" (no unit). Negative zero → 0.0.
loudness_format_db_number() {
  awk -v v="$1" 'BEGIN {
    v = v + 0
    s = sprintf("%.1f", v)
    if (s == "-0.0") s = "0.0"
    print s
  }'
}

# Loudness from the scan pass (max mean on stdout); else re-measure the file.
get_scan_loudness_for_file() {
  local file="$1" i
  for i in "${!ROW_FILE[@]}"; do
    if [[ "${ROW_FILE[$i]}" == "$file" ]]; then
      printf '%s %s\n' "${ROW_MAX[$i]}" "${ROW_MEAN[$i]}"
      return 0
    fi
  done
  measure_loudness "$file"
}

# 0 when dB value $1 is lower (quieter) than $2. Non-numeric values (—, n/a) never match.
loudness_mean_is_lower() {
  local a="$1" b="$2"
  [[ "$a" =~ ^-?[0-9]+(\.[0-9]+)?$ && "$b" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || return 1
  awk -v a="$a" -v b="$b" 'BEGIN { exit !(a+0 < b+0) }'
}

# 0 when the normalized file measures quieter than the original, so the change is
# pointless and gets rolled back. A partial scan window is confirmed against a full
# measurement of the original first, otherwise the two numbers are not comparable.
normalize_result_got_quieter() {
  local backup="$1" before_mean="$2" after_mean="$3"
  local line ref_max ref_mean

  loudness_mean_is_lower "$after_mean" "$before_mean" || return 1
  [[ -n "$backup" && -f "$backup" ]] || return 0
  loudness_scan_window_for_file "$backup" >/dev/null || return 0

  line="$(measure_loudness "$backup" full)" || return 0
  read -r ref_max ref_mean <<<"$line"
  printf '    Original (full measure): max %10s  mean %10s\n' \
    "$(format_db_display_value "$ref_max")" "$(format_db_display_value "$ref_mean")"
  loudness_mean_is_lower "$after_mean" "$ref_mean"
}

# Put the original back after a normalize that made the file quieter.
normalize_revert_quieter_result() {
  local dest="$1" backup="$2"
  echo '    Normalized result is quieter than the original — reverting.'
  if [[ -z "$backup" || ! -f "$backup" ]]; then
    echo '    WARNING: no backup to revert to; keeping normalized file.' >&2
    return 1
  fi
  if [[ -f "$dest" ]]; then
    rm -f -- "$dest"
  fi
  restore_original_from_backup "$backup" "$dest"
}

print_normalize_before_after() {
  local before_max="$1" before_mean="$2" after_max="$3" after_mean="$4"
  printf '    Before: max %10s  mean %10s\n' \
    "$(format_db_display_value "$before_max")" "$(format_db_display_value "$before_mean")"
  printf '    After:  max %10s  mean %10s\n' \
    "$(format_db_display_value "$after_max")" "$(format_db_display_value "$after_mean")"
}

# Wall-clock seconds → "45s", "2m 15s", or "1h 3m 5s".
loudness_format_elapsed() {
  local s="${1:-0}" h m
  (( s < 0 )) && s=0
  h=$(( s / 3600 )); s=$(( s % 3600 ))
  m=$(( s / 60 )); s=$(( s % 60 ))
  if (( h > 0 )); then
    printf '%dh %dm %ds' "$h" "$m" "$s"
  elif (( m > 0 )); then
    printf '%dm %ds' "$m" "$s"
  else
    printf '%ds' "$s"
  fi
}

loudness_ts() {
  date '+%Y.%m.%d %H:%M:%S'
}

loudness_log_kv() {
  local label="$1"
  shift
  printf '[%s] %-*s  %s\n' "$(loudness_ts)" 26 "${label}:" "$*"
}

loudness_summary_kv() {
  local label="$1"
  shift
  printf '  %-*s %s\n' 26 "${label}:" "$*"
}

loudness_record_session_start() {
  [[ -n "$LOUDNESS_SESSION_START_SEC" ]] && return 0
  LOUDNESS_SESSION_START_SEC=$SECONDS
  LOUDNESS_SESSION_START_EPOCH="$(loudness_ts)"
}

loudness_prompt_wait_begin() {
  LOUDNESS_PROMPT_WAIT_MARK=$SECONDS
}

loudness_prompt_wait_end() {
  (( LOUDNESS_PROMPT_WAIT_MARK > 0 )) || return 0
  LOUDNESS_PROMPT_WAIT_SEC=$(( LOUDNESS_PROMPT_WAIT_SEC + SECONDS - LOUDNESS_PROMPT_WAIT_MARK ))
  LOUDNESS_PROMPT_WAIT_MARK=0
}

loudness_stats_record_norm_result() {
  case "$1" in
    0) (( ++LOUDNESS_STATS_NORM_OK )) ;;
    1) (( ++LOUDNESS_STATS_NORM_FAIL )) ;;
    2) (( ++LOUDNESS_STATS_NORM_BACKUP_SKIP )) ;;
    skip) (( ++LOUDNESS_STATS_NORM_SKIP )) ;;
    revert) (( ++LOUDNESS_STATS_NORM_REVERT )) ;;
  esac
}

loudness_norm_result_line() {
  local line
  if (( LOUDNESS_STATS_NORM_BACKUP_SKIP > 0 )); then
    line="${LOUDNESS_STATS_NORM_OK} OK, $(( LOUDNESS_STATS_NORM_SKIP + LOUDNESS_STATS_NORM_BACKUP_SKIP )) skipped (${LOUDNESS_STATS_NORM_BACKUP_SKIP} backup conflict), ${LOUDNESS_STATS_NORM_FAIL} failed"
  else
    line="${LOUDNESS_STATS_NORM_OK} OK, ${LOUDNESS_STATS_NORM_SKIP} skipped, ${LOUDNESS_STATS_NORM_FAIL} failed"
  fi
  if (( LOUDNESS_STATS_NORM_REVERT > 0 )); then
    line="${line}, ${LOUDNESS_STATS_NORM_REVERT} reverted (quieter)"
  fi
  printf '%s\n' "$line"
}

loudness_add_norm_proc_sec() {
  local elapsed="$1"
  (( elapsed > 0 )) || return 0
  LOUDNESS_NORM_PROC_SEC=$(( LOUDNESS_NORM_PROC_SEC + elapsed ))
}

loudness_run_exit_label() {
  if [[ "$LOUDNESS_INTERRUPTED" == yes ]]; then
    printf '%s' 'interrupted (Ctrl-C)'
    return 0
  fi
  if [[ "$LOUDNESS_STOPPED_BY_USER" == yes ]]; then
    printf '%s' 'quit ([Q])'
    return 0
  fi
  case "${return_code:-0}" in
    0) printf '%s' 'completed' ;;
    130) printf '%s' 'interrupted' ;;
    *) printf '%s' "exit code ${return_code}" ;;
  esac
}

loudness_print_run_summary_once() {
  local total_sec other_sec scan_line norm_line exit_label
  local count_perfect=0 count_normal=0 count_too_quiet=0 count_no_process=0 count_no_audio=0 count_error=0 i

  [[ "$LOUDNESS_SUMMARY_DONE" == yes ]] && return 0
  [[ -n "$LOUDNESS_SESSION_START_SEC" ]] || return 0
  (( PRINT_CLI_ONLY )) && return 0
  LOUDNESS_SUMMARY_DONE=yes

  total_sec=$(( SECONDS - LOUDNESS_SESSION_START_SEC ))
  other_sec=$(( total_sec - LOUDNESS_SCAN_PROC_SEC - LOUDNESS_NORM_PROC_SEC - LOUDNESS_PROMPT_WAIT_SEC ))
  (( other_sec < 0 )) && other_sec=0

  for i in "${!ROW_STATUS[@]}"; do
    case "${ROW_STATUS[$i]}" in
      PERFECT)    (( ++count_perfect )) ;;
      NORMAL)     (( ++count_normal )) ;;
      TOO_QUIET)  (( ++count_too_quiet )) ;;
      NO_PROCESS) (( ++count_no_process )) ;;
      'NO AUDIO') (( ++count_no_audio )) ;;
      ERROR)      (( ++count_error )) ;;
    esac
  done

  if declare -F script_summary_begin >/dev/null 2>&1; then
    script_summary_begin 26
  else
    echo
    echo '--- Run summary ---'
    loudness_summary_kv "Script" "$(script_live_basename 2>/dev/null || basename -- "$0")"
    loudness_summary_kv "Version" "${SCRIPT_VERSION_NUMBER:-unknown}"
  fi
  loudness_summary_kv "Working directory" "$(pwd)"
  if (( ${#CLI_FILES[@]} > 0 )); then
    loudness_summary_kv "Input" "${#MEDIA_FILES[@]} file(s) from the command line"
    if (( LOUDNESS_EXCLUDED_COUNT > 0 )); then
      loudness_summary_kv "Excluded" "${LOUDNESS_EXCLUDED_COUNT} by mask"
    fi
  else
    loudness_summary_kv "Scope" "$(loudness_scan_scope_label)"
  fi

  if (( LOUDNESS_SCAN_RAN )); then
    scan_line="${#MEDIA_FILES[@]} file(s) scanned"
    if (( ${#ROW_STATUS[@]} > 0 )); then
      scan_line+=", ${count_perfect} perfect, ${count_normal} normal, ${count_too_quiet} too quiet"
      (( count_no_process > 0 )) && scan_line+=", ${count_no_process} no process"
      (( count_no_audio > 0 )) && scan_line+=", ${count_no_audio} no audio"
      (( count_error > 0 )) && scan_line+=", ${count_error} error(s)"
    fi
    loudness_summary_kv "Scan" "$scan_line"
    if (( LOUDNESS_SCAN_PERCENT < 100 )); then
      loudness_summary_kv "Scan sample" "$(loudness_scan_sample_description)"
    fi
  fi

  if (( LOUDNESS_NORMALIZE_RAN )); then
    loudness_summary_kv "Normalize mode" "${NORMALIZE_MODE:-none}"
    if (( LOUDNESS_SAVE_ORIGINAL )); then
      loudness_summary_kv "Originals backup" '*.original-backup.<ext> (moved aside)'
    else
      loudness_summary_kv "Originals backup" 'temporary backup, removed after the result was accepted'
    fi
    if [[ -n "$LOUDNESS_ROLLBACK_PATH" && -f "$LOUDNESS_ROLLBACK_PATH" ]]; then
      loudness_summary_kv "Rollback script" "${LOUDNESS_ROLLBACK_PATH} (${LOUDNESS_ROLLBACK_COUNT} file(s))"
    fi
    norm_line="$(loudness_norm_result_line)"
    loudness_summary_kv "Normalization" "$norm_line"
  elif (( SCAN_ONLY )); then
    loudness_summary_kv "Normalize" 'scan-only (not run)'
  elif (( ! LOUDNESS_OFFER_NORMALIZE )); then
    loudness_summary_kv "Normalize" 'not offered / declined'
  fi

  if (( AUTO_YES )); then
    loudness_summary_kv "Batch prompts" 'auto-yes (-y)'
  elif loudness_wants_per_file_prompts; then
    loudness_summary_kv "Batch prompts" "interactive (batch size ${LOUDNESS_BATCH_SIZE:-50})"
  fi

  echo
  echo '--- Timing ---'
  loudness_summary_kv "Started" "$LOUDNESS_SESSION_START_EPOCH"
  loudness_summary_kv "Finished" "$(loudness_ts)"
  loudness_summary_kv "Total wall time" "$(loudness_format_elapsed "$total_sec")"
  if (( LOUDNESS_SCAN_RAN )); then
    loudness_summary_kv "Scan processing" "$(loudness_format_elapsed "$LOUDNESS_SCAN_PROC_SEC")  (ffmpeg volumedetect)"
  fi
  if (( LOUDNESS_NORMALIZE_RAN )); then
    loudness_summary_kv "Normalize processing" "$(loudness_format_elapsed "$LOUDNESS_NORM_PROC_SEC")  (ffmpeg loudnorm + re-measure)"
  fi
  loudness_summary_kv "Prompt/wait time" "$(loudness_format_elapsed "$LOUDNESS_PROMPT_WAIT_SEC")  (interactive prompts)"
  loudness_summary_kv "Other overhead" "$(loudness_format_elapsed "$other_sec")"
  exit_label="$(loudness_run_exit_label)"
  loudness_summary_kv "Exit" "$exit_label"
  if declare -F script_summary_end >/dev/null 2>&1; then
    script_summary_end
  else
    echo
  fi
}

# PERFECT | NORMAL | TOO_QUIET based on max_volume peak (dB).
classify_max_volume() {
  local max_db="$1"
  awk -v max="$max_db" 'BEGIN {
    if (max + 0 >= -2.0) {
      print "PERFECT"
      exit 0
    }
    if (max + 0 > -6.0) {
      print "NORMAL"
      exit 0
    }
    print "TOO_QUIET"
  }'
}

# Peak class from max_volume; NO_PROCESS when mean_volume is below --mean-skip-db.
classify_loudness_status() {
  local max_db="$1" mean_db="$2" peak
  if loudness_mean_volume_below_skip_threshold "$mean_db"; then
    printf '%s' 'NO_PROCESS'
    return 0
  fi
  peak="$(classify_max_volume "$max_db")"
  printf '%s' "$peak"
}

loudness_finalize_mean_skip_db() {
  local v="${LOUDNESS_MEAN_SKIP_DB:-}"
  [[ -n "$v" ]] || return 0
  case "${v,,}" in
    off|no|none|disable|disabled) LOUDNESS_MEAN_SKIP_DB=""; return 0 ;;
  esac
  if [[ ! "$v" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
    echo "Invalid LOUDNESS_MEAN_SKIP_DB / --mean-skip-db: ${v} (use a dB value or off)" >&2
    return 1
  fi
  return 0
}

# True when mean_volume is below LOUDNESS_MEAN_SKIP_DB (e.g. -70 < -60).
loudness_mean_volume_below_skip_threshold() {
  local mean_db="$1" threshold="${LOUDNESS_MEAN_SKIP_DB:-}"
  [[ -n "$threshold" ]] || return 1
  [[ "$mean_db" == '—' || "$mean_db" == '-' || -z "$mean_db" ]] && return 1
  [[ "$mean_db" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || return 1
  awk -v m="$mean_db" -v t="$threshold" 'BEGIN { exit !(m+0 < t+0) }'
}

loudness_skip_normalize_for_low_mean() {
  local status="${1:-}" mean_db="${2:-}"
  (( LOUDNESS_FORCE )) && return 1
  [[ "$status" == NO_PROCESS ]] && return 0
  loudness_mean_volume_below_skip_threshold "$mean_db"
}

loudness_normalize_prompt_default_no() {
  local status="$1"
  [[ "$status" == PERFECT || "$status" == NO_PROCESS ]]
}

loudness_count_queue_no_process_files() {
  local i n=0
  for i in "${!NORMALIZE_STATUS[@]}"; do
    [[ "${NORMALIZE_STATUS[$i]}" == NO_PROCESS ]] && (( ++n ))
  done
  printf '%s' "$n"
}

# Map one class token to canonical name (normal|too-quiet|perfect); empty = invalid.
loudness_canonicalize_class_token() {
  local t="${1,,}"
  t="${t//[[:space:]]/}"
  t="${t//_/-}"
  case "$t" in
    n|normal|norm) printf 'normal' ;;
    t|q|too-quiet|tooquiet|quiet) printf 'too-quiet' ;;
    p|perfect|perf) printf 'perfect' ;;
    a|all) printf 'all' ;;
    *) return 1 ;;
  esac
}

loudness_enable_class_flag() {
  case "$1" in
    normal) LOUDNESS_CLASS_NORMAL=1 ;;
    too-quiet) LOUDNESS_CLASS_TOO_QUIET=1 ;;
    perfect) LOUDNESS_CLASS_PERFECT=1 ;;
  esac
}

loudness_parse_classes_spec() {
  local spec="$1" token canon c i
  local -a tokens=()

  [[ -n "$spec" ]] || return 1

  spec="${spec,,}"
  spec="${spec//[[:space:]]/}"

  LOUDNESS_CLASS_NORMAL=0
  LOUDNESS_CLASS_TOO_QUIET=0
  LOUDNESS_CLASS_PERFECT=0

  if [[ "$spec" == all || "$spec" == a ]]; then
    LOUDNESS_CLASS_NORMAL=1
    LOUDNESS_CLASS_TOO_QUIET=1
    LOUDNESS_CLASS_PERFECT=1
    return 0
  fi

  if [[ "$spec" == *","* ]]; then
    IFS=',' read -ra tokens <<< "$spec"
    for token in "${tokens[@]}"; do
      [[ -n "$token" ]] || continue
      canon="$(loudness_canonicalize_class_token "$token")" || {
        echo "Invalid class in --classes / LOUDNESS_CLASSES: ${token}" >&2
        echo "Use: n/normal, t or q/too-quiet, p/perfect, a/all (comma-separated or concatenated)." >&2
        return 1
      }
      if [[ "$canon" == all ]]; then
        LOUDNESS_CLASS_NORMAL=1
        LOUDNESS_CLASS_TOO_QUIET=1
        LOUDNESS_CLASS_PERFECT=1
        continue
      fi
      loudness_enable_class_flag "$canon"
    done
  else
    for (( i = 0; i < ${#spec}; ++i )); do
      c="${spec:i:1}"
      [[ "$c" == "," ]] && continue
      canon="$(loudness_canonicalize_class_token "$c")" || {
        echo "Invalid class letter in --classes / LOUDNESS_CLASSES: ${c}" >&2
        echo "Use: n, t or q, p, a (e.g. nt, n,t,p, or normal,too-quiet)." >&2
        return 1
      }
      if [[ "$canon" == all ]]; then
        LOUDNESS_CLASS_NORMAL=1
        LOUDNESS_CLASS_TOO_QUIET=1
        LOUDNESS_CLASS_PERFECT=1
        continue
      fi
      loudness_enable_class_flag "$canon"
    done
  fi

  if (( ! LOUDNESS_CLASS_NORMAL && ! LOUDNESS_CLASS_TOO_QUIET && ! LOUDNESS_CLASS_PERFECT )); then
    echo "ERROR: --classes / LOUDNESS_CLASSES matched no classes: ${spec}" >&2
    return 1
  fi
  return 0
}

loudness_apply_default_classes() {
  LOUDNESS_CLASS_NORMAL=1
  LOUDNESS_CLASS_TOO_QUIET=1
  LOUDNESS_CLASS_PERFECT=0
}

loudness_classes_is_default() {
  (( LOUDNESS_CLASS_NORMAL && LOUDNESS_CLASS_TOO_QUIET && ! LOUDNESS_CLASS_PERFECT ))
}

loudness_resolve_classes_from_cli_or_env() {
  if (( LOUDNESS_CLASSES_RESOLVED )); then
    return 0
  fi
  if [[ -n "$LOUDNESS_CLASSES" ]]; then
    loudness_parse_classes_spec "$LOUDNESS_CLASSES" || return 1
    LOUDNESS_CLASSES_RESOLVED=1
    return 0
  fi
  return 1
}

loudness_finalize_classes() {
  if (( LOUDNESS_CLASSES_RESOLVED )); then
    :
  elif [[ -n "$LOUDNESS_CLASSES" ]]; then
    loudness_parse_classes_spec "$LOUDNESS_CLASSES" || return 1
    LOUDNESS_CLASSES_RESOLVED=1
  else
    loudness_apply_default_classes
    LOUDNESS_CLASSES_RESOLVED=1
  fi
  if (( LOUDNESS_INCLUDE_PERFECT )); then
    LOUDNESS_CLASS_PERFECT=1
  fi
}

loudness_class_status_enabled() {
  case "$1" in
    NORMAL) (( LOUDNESS_CLASS_NORMAL )) ;;
    TOO_QUIET) (( LOUDNESS_CLASS_TOO_QUIET )) ;;
    PERFECT) (( LOUDNESS_CLASS_PERFECT )) ;;
    NO_PROCESS) (( LOUDNESS_FORCE )) ;;
    *) return 1 ;;
  esac
}

loudness_classes_label() {
  local -a parts=()
  (( LOUDNESS_CLASS_NORMAL )) && parts+=( 'NORMAL' )
  (( LOUDNESS_CLASS_TOO_QUIET )) && parts+=( 'TOO QUIET' )
  (( LOUDNESS_CLASS_PERFECT )) && parts+=( 'PERFECT' )
  ((${#parts[@]} == 0)) && { printf 'none'; return; }
  local IFS=', '
  printf '%s' "${parts[*]}"
}

loudness_classes_cli_spec() {
  local -a parts=()
  (( LOUDNESS_CLASS_NORMAL )) && parts+=( n )
  (( LOUDNESS_CLASS_TOO_QUIET )) && parts+=( t )
  (( LOUDNESS_CLASS_PERFECT )) && parts+=( p )
  ((${#parts[@]} == 0)) && return 0
  local IFS=,
  printf '%s' "${parts[*]}"
}

count_scan_status() {
  local want="$1" n=0 i
  for i in "${!ROW_STATUS[@]}"; do
    [[ "${ROW_STATUS[$i]}" == "$want" ]] && (( ++n ))
  done
  printf '%s' "$n"
}

loudness_rebuild_normalize_queue_from_scan() {
  local i file status max_db mean_db

  NORMALIZE_FILES=()
  NORMALIZE_MAX=()
  NORMALIZE_MEAN=()
  NORMALIZE_STATUS=()

  for i in "${!ROW_FILE[@]}"; do
    status="${ROW_STATUS[$i]}"
    loudness_class_status_enabled "$status" || continue
    file="${ROW_FILE[$i]}"
    max_db="${ROW_MAX[$i]}"
    mean_db="${ROW_MEAN[$i]}"
    NORMALIZE_FILES+=( "$file" )
    NORMALIZE_MAX+=( "$max_db" )
    NORMALIZE_MEAN+=( "$mean_db" )
    NORMALIZE_STATUS+=( "$status" )
  done

  local file status queued
  for file in "${!LOUDNESS_TRACK_NORM[@]}"; do
    queued=0
    for i in "${!NORMALIZE_FILES[@]}"; do
      [[ "${NORMALIZE_FILES[$i]}" == "$file" ]] && queued=1
    done
    (( queued )) && continue
    status="${LOUDNESS_TRACK_NORM_STATUS[$file]}"
    loudness_class_status_enabled "$status" || continue
    NORMALIZE_FILES+=( "$file" )
    NORMALIZE_MAX+=( "${LOUDNESS_TRACK_NORM_MAX[$file]}" )
    NORMALIZE_MEAN+=( "${LOUDNESS_TRACK_NORM_MEAN[$file]}" )
    NORMALIZE_STATUS+=( "$status" )
  done
}

loudness_filter_queue_for_standard_mode() {
  local -a keep_files=() keep_max=() keep_mean=() keep_status=()
  local i n_skipped=0

  [[ "$NORMALIZE_MODE" == standard ]] || return 0

  for i in "${!NORMALIZE_FILES[@]}"; do
    if [[ "${NORMALIZE_STATUS[$i]}" == PERFECT ]]; then
      (( ++n_skipped ))
      continue
    fi
    keep_files+=( "${NORMALIZE_FILES[$i]}" )
    keep_max+=( "${NORMALIZE_MAX[$i]}" )
    keep_mean+=( "${NORMALIZE_MEAN[$i]}" )
    keep_status+=( "${NORMALIZE_STATUS[$i]}" )
  done

  if (( n_skipped > 0 )); then
    echo "NOTE: -n standard skips PERFECT files (${n_skipped} removed from normalize queue)."
  fi

  NORMALIZE_FILES=( "${keep_files[@]}" )
  NORMALIZE_MAX=( "${keep_max[@]}" )
  NORMALIZE_MEAN=( "${keep_mean[@]}" )
  NORMALIZE_STATUS=( "${keep_status[@]}" )
}

prompt_normalize_classes() {
  local cn ct cp input

  cn="$(count_scan_status NORMAL)"
  ct="$(count_scan_status TOO_QUIET)"
  cp="$(count_scan_perfect_files)"

  echo "Normalization candidates by class: NORMAL ${cn}, TOO QUIET ${ct}, PERFECT ${cp}"
  echo "  Letters: n=normal, t=too quiet, p=perfect (q also means too quiet on CLI)"
  echo "  Default: nt (NORMAL + TOO QUIET)"
  loudness_printf_prompt '%s Classes to include [nt]: ' "$(loudness_prompt_ts)"
  loudness_prompt_wait_begin
  if loudness_read_line_timed input; then
    :
  else
    input=""
  fi
  loudness_prompt_wait_end
  input="${input%$'\r'}"
  [[ -z "$input" ]] && input=nt
  if ! loudness_parse_classes_spec "$input"; then
    echo 'Using default classes: nt (NORMAL + TOO QUIET).'
    loudness_apply_default_classes
  fi
  LOUDNESS_CLASSES_RESOLVED=1
  LOUDNESS_CLASSES="$(loudness_classes_cli_spec)"
  loudness_print_selected "classes $(loudness_classes_label)"
  cli_equiv_note "CLI: --classes ${LOUDNESS_CLASSES}"
}

loudness_apply_classes_after_scan() {
  if (( SCAN_ONLY || ! LOUDNESS_OFFER_NORMALIZE )); then
    return 0
  fi

  if loudness_wants_wizard_prompts && (( ! LOUDNESS_CLASSES_CLI )) && (( ! PRINT_CLI_ONLY )); then
    prompt_normalize_classes
  else
    loudness_finalize_classes || exit 1
  fi

  loudness_rebuild_normalize_queue_from_scan
}

loudnorm_filter_for_mode() {
  case "$1" in
    standard) printf '%s' 'loudnorm' ;;
    youtube)  printf '%s' 'loudnorm=I=-16:TP=-1.0:LRA=11' ;;
    *) return 1 ;;
  esac
}

restore_file_timestamps_from_ref() {
  local file="$1" ref="$2"
  [[ -f "$file" && -f "$ref" ]] || return 1
  touch -r "$ref" "$file"
}

# Per-audio-stream -filter:a:N args. Streams whose channel layout is unspecified are
# pinned to the default layout for their channel count ("6 channels" is rejected by the
# native aac encoder). Channel count is never changed, so 6.1 and friends stay untouched.
normalize_audio_filter_args() {
  local file="$1" filter="$2"
  local channels layout n=0
  local -a args=()

  while IFS='|' read -r channels layout; do
    [[ "$channels" =~ ^[0-9]+$ ]] || continue
    if loudness_track_marked_empty "$file" "$n"; then
      # Silence stays silence. loudnorm would raise the floor into hiss.
      args+=(-filter:a:"$n" anull)
    elif [[ -n "${LOUDNESS_TRACK_NORM[$file]:-}" ]] && [[ " ${LOUDNESS_TRACK_NORM[$file]} " != *" $n "* ]]; then
      # This track is already fine. Only the non-default NORMAL/TOO QUIET track is filtered.
      args+=(-filter:a:"$n" anull)
    elif [[ -z "$layout" || "$layout" == unknown || "$layout" == *"channels" ]]; then
      args+=(-filter:a:"$n" "${filter},aformat=channel_layouts=${channels}c")
    else
      args+=(-filter:a:"$n" "$filter")
    fi
    (( n++ )) || true
  done < <(ffprobe -v error -select_streams a \
    -show_entries stream=index,channels,channel_layout -of compact=p=0:nk=0 -- "$file" 2>/dev/null \
    | awk '
      BEGIN { n = 0 }
      /channels=/ {
        idx = ""; channels = ""; layout = ""
        nf = split($0, f, "|")
        for (i = 1; i <= nf; i++) {
          split(f[i], kv, "=")
          key = kv[1]
          val = substr(f[i], length(key) + 2)
          if (key == "index") idx = val
          else if (key == "channels") channels = val
          else if (key == "channel_layout") layout = val
        }
        if (idx == "") next
        if (idx in seen) next
        seen[idx] = 1
        seq[n] = idx
        ch[idx] = channels
        lay[idx] = layout
        n++
      }
      END {
        for (i = 0; i < n; i++) printf "%s|%s\n", ch[seq[i]], lay[seq[i]]
      }
    ')

  if (( n == 0 )); then
    args=(-filter:a "$filter")
  fi
  printf '%s\n' "${args[@]}"
}

# Audio encoder flags for filtered output (cannot use -c:a copy with loudnorm).
normalize_audio_encoder_args() {
  local file="$1"
  local ext="${file##*.}"
  case "${ext,,}" in
    mp3)  printf '%s\n' '-c:a' 'libmp3lame' '-q:a' '2' ;;
    flac) printf '%s\n' '-c:a' 'flac' ;;
    ogg)  printf '%s\n' '-c:a' 'libvorbis' '-q:a' '5' ;;
    opus) printf '%s\n' '-c:a' 'libopus' '-b:a' '128k' ;;
    wav)  printf '%s\n' '-c:a' 'pcm_s16le' ;;
    wma)  printf '%s\n' '-c:a' 'wmav2' ;;
    *)    printf '%s\n' '-c:a' 'aac' '-b:a' '192k' ;;
  esac
}

print_ffmpeg_error_tail() {
  local log="$1" n="${2:-15}"
  [[ -f "$log" && -s "$log" ]] || return 0
  echo '    ffmpeg error (last lines):'
  tail -n "$n" "$log" | sed 's/^/      /'
}

# --- Normalize progress bar (ffmpeg -progress), same idea as video-pgm-timelapse ---

loudness_progress_format_clock() {
  awk -v s="${1:-0}" 'BEGIN {
    if (s == "" || s < 0) s = 0
    t = int(s + 0.5)
    h = int(t / 3600)
    m = int((t % 3600) / 60)
    sec = t % 60
    printf "%02d:%02d:%02d", h, m, sec
  }'
}

loudness_progress_out_time_seconds() {
  awk -v t="$1" 'BEGIN {
    if (t == "" || t ~ /^-/) { print 0; exit }
    n = split(t, a, ":")
    if (n != 3) { print 0; exit }
    printf "%.3f\n", (a[1] * 3600) + (a[2] * 60) + a[3]
  }'
}

loudness_progress_eta_left() {
  awk -v s="$1" 'BEGIN {
    if (s < 0) s = 0
    t = int(s + 0.5)
    h = int(t / 3600)
    m = int((t % 3600) / 60)
    sec = t % 60
    if (h > 0) printf "%dh %dm", h, m
    else if (m > 0) printf "%dm %ds", m, sec
    else printf "%ds", sec
  }'
}

loudness_progress_eta_arrival() {
  local remain="$1"
  local now arrival today day clock
  now="$(date +%s)"
  arrival="$(awk -v n="$now" -v r="$remain" 'BEGIN {
    a = int(n + r + 0.5)
    s = a % 60
    if (s >= 30) a += 60 - s
    else a -= s
    printf "%d", a
  }')"
  today="$(date '+%Y.%m.%d')"
  day="$(date -d "@${arrival}" '+%Y.%m.%d' 2>/dev/null || date -r "$arrival" '+%Y.%m.%d' 2>/dev/null)"
  clock="$(date -d "@${arrival}" '+%H:%M' 2>/dev/null || date -r "$arrival" '+%H:%M' 2>/dev/null)"
  [[ -n "$day" && -n "$clock" ]] || { printf 'at --'; return 0; }
  if [[ "$day" == "$today" ]]; then
    printf 'at %s' "$clock"
  else
    printf 'at %s %s' "$day" "$clock"
  fi
}

loudness_progress_eta_phrase() {
  local elapsed="$1" total="$2" speedx="$3"
  local spd="${speedx%x}" remain=""
  spd="${spd%X}"
  if [[ -z "$total" ]] || [[ ! "$spd" =~ ^[0-9]+([.][0-9]+)?$ ]] \
      || ! awk -v s="$spd" 'BEGIN { exit !(s+0 > 0) }'; then
    printf 'left --  at --'
    return 0
  fi
  remain="$(awk -v e="$elapsed" -v t="$total" -v s="$spd" 'BEGIN {
    r = (t - e) / s
    if (r < 0) r = 0
    printf "%.3f", r
  }')"
  printf 'left %s  %s' "$(loudness_progress_eta_left "$remain")" "$(loudness_progress_eta_arrival "$remain")"
}

# One updating line. frac is 0..1, or empty when length is unknown.
loudness_draw_progress() {
  local frac="$1" elapsed="$2" total="$3" speedx="$4" label="${5:-}"
  local width=48 filled=0 empty bar pct el_clock tot_clock eta
  if [[ -n "$frac" ]]; then
    pct="$(awk -v f="$frac" 'BEGIN { p=int(f*100+0.5); if (p>100) p=100; if (p<0) p=0; printf "%3d", p }')"
    filled="$(awk -v f="$frac" -v w="$width" 'BEGIN { n=int(f*w+0.5); if (n>w) n=w; if (n<0) n=0; printf "%d", n }')"
  else
    pct=" --"
  fi
  empty=$((width - filled))
  bar="$(printf '%*s' "$filled" '' | tr ' ' '#')"
  bar+="$(printf '%*s' "$empty" '' | tr ' ' '-')"
  el_clock="$(loudness_progress_format_clock "$elapsed")"
  if [[ -n "$total" ]]; then
    tot_clock="$(loudness_progress_format_clock "$total")"
  else
    tot_clock="--:--:--"
  fi
  eta="$(loudness_progress_eta_phrase "$elapsed" "$total" "$speedx")"
  if [[ -n "$label" ]]; then
    printf '\r%s [%s] %s%%  %s / %s  %s  %s\033[K' \
      "$label" "$bar" "$pct" "$el_clock" "$tot_clock" "$speedx" "$eta"
  else
    printf '\r[%s] %s%%  %s / %s  %s  %s\033[K' \
      "$bar" "$pct" "$el_clock" "$tot_clock" "$speedx" "$eta"
  fi
}

loudness_progress_reader() {
  local total_sec="$1" label="${2:-}"
  local line key val out_s=0 spd="--" frac="" drew=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ "$line" == *=* ]] || continue
    key="${line%%=*}"
    val="${line#*=}"
    case "$key" in
      out_time) out_s="$(loudness_progress_out_time_seconds "$val")" ;;
      speed)
        spd="$val"
        [[ "$spd" == "N/A" ]] && spd="--"
        ;;
      progress)
        frac=""
        if [[ "$val" == end && -n "$total_sec" ]]; then
          frac=1
        elif [[ -n "$total_sec" ]] && awk -v t="$total_sec" 'BEGIN { exit !(t+0 > 0) }'; then
          frac="$(awk -v e="$out_s" -v t="$total_sec" 'BEGIN {
            f=e/t; if (f<0) f=0; if (f>1) f=1; printf "%.4f", f
          }')"
        fi
        loudness_draw_progress "$frac" "$out_s" "$total_sec" "$spd" "$label"
        drew=1
        ;;
    esac
  done
  # ffmpeg can exit while the last drawn percent is still short of the length.
  # Finish that same line at 100% before anything else is printed.
  if (( drew )) && [[ -n "$total_sec" ]] && awk -v t="$total_sec" 'BEGIN { exit !(t+0 > 0) }'; then
    if [[ "$frac" != 1 && "$frac" != 1.0000 ]]; then
      loudness_draw_progress 1 "$total_sec" "$total_sec" "$spd" "$label"
    fi
  fi
  if (( drew )); then
    printf '\n'
  fi
}

# Run ffmpeg with optional live progress on a TTY.
# Args: total_sec (may be empty), label (may be empty), stderr_log, then ffmpeg args
# (do not pass -progress; this adds it when showing the bar).
loudness_ffmpeg_with_progress() {
  local total_sec="$1" label="$2" stderr_log="$3"
  shift 3
  local rc=0 use_bar=0

  if [[ -t 1 ]] && [[ -n "${TERM:-}" && "$TERM" != "dumb" ]]; then
    use_bar=1
  fi

  if (( use_bar )); then
    local progress_fifo reader_pid=""
    progress_fifo="$(mktemp -u "${TMPDIR:-/tmp}/loudness-progress.XXXXXX")"
    mkfifo "$progress_fifo"
    loudness_progress_reader "$total_sec" "$label" < "$progress_fifo" &
    reader_pid=$!
    if command -v stdbuf >/dev/null 2>&1; then
      stdbuf -oL ffmpeg -progress pipe:1 "$@" > "$progress_fifo" 2>"$stderr_log" &
    else
      ffmpeg -progress pipe:1 "$@" > "$progress_fifo" 2>"$stderr_log" &
    fi
    LOUDNESS_FFMPEG_PID=$!
    wait "$LOUDNESS_FFMPEG_PID"
    rc=$?
    LOUDNESS_FFMPEG_PID=""
    # The bar must reach its last line, including the newline, before OK is printed.
    wait "$reader_pid" 2>/dev/null || true
    rm -f -- "$progress_fifo"
    return "$rc"
  fi

  ffmpeg "$@" 2>"$stderr_log" || rc=$?
  return "$rc"
}

print_ffmpeg_tool_info() {
  local ffmpeg_bin resolved version_line
  ffmpeg_bin="$(command -v ffmpeg 2>/dev/null || true)"
  [[ -n "$ffmpeg_bin" ]] || return 0
  resolved="$(readlink -f "$ffmpeg_bin" 2>/dev/null || echo "$ffmpeg_bin")"
  version_line="$(ffmpeg -hide_banner -version 2>/dev/null | head -n1)"
  echo "ffmpeg: ${resolved}"
  [[ -n "$version_line" ]] && echo "  ${version_line}"
}

count_file_audio_streams() {
  local file="$1"
  ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 -- "$file" 2>/dev/null | grep -c .
}

loudness_disk_space_df_bin() {
  if [[ "$(type -t df 2>/dev/null)" == function && -x "${SCRIPT_DF_BIN:-/bin/df}" ]]; then
    printf '%s\n' "${SCRIPT_DF_BIN:-/bin/df}"
  elif [[ -x "${SCRIPT_DF_BIN:-/bin/df}" ]]; then
    printf '%s\n' "${SCRIPT_DF_BIN:-/bin/df}"
  else
    command -v df 2>/dev/null || return 1
  fi
}

loudness_file_size_bytes() {
  local f="$1"
  if [[ ! -f "$f" ]]; then
    printf '0\n'
    return 0
  fi
  stat -c %s -- "$f" 2>/dev/null || stat -f %z -- "$f" 2>/dev/null || printf '0\n'
}

loudness_format_bytes_human() {
  local bytes="$1"
  awk -v b="$bytes" 'BEGIN {
    if (b >= 1073741824)
      printf "%.2f GiB (%.0f bytes)", b/1073741824.0, b
    else if (b >= 1048576)
      printf "%.2f MiB (%.0f bytes)", b/1048576.0, b
    else if (b >= 1024)
      printf "%.2f KiB (%.0f bytes)", b/1024.0, b
    else
      printf "%d bytes", b
  }'
}

loudness_apply_disk_margin_15pct() {
  local bytes="$1"
  printf '%s\n' $((( bytes * 115 + 99 ) / 100))
}

loudness_normalize_file_dir() {
  local file="$1" d
  d="$(dirname -- "$file")"
  if [[ "$d" == . ]]; then
    pwd -P 2>/dev/null || pwd
  elif [[ -d "$d" ]]; then
    (cd "$d" && pwd -P) 2>/dev/null || (cd "$d" && pwd)
  else
    printf '%s\n' "$d"
  fi
}

loudness_disk_avail_bytes() {
  local target_path="$1"
  local df_bin avail_kb
  df_bin="$(loudness_disk_space_df_bin)" || return 1
  avail_kb="$(
    LC_ALL=C "$df_bin" -Pk -- "$target_path" 2>/dev/null \
      | awk 'NR==2 {gsub(/[^0-9]/, "", $4); print $4}'
  )"
  [[ -n "$avail_kb" && "$avail_kb" =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' $(( avail_kb * 1024 ))
}

# Estimate peak extra bytes for normalize in one directory (sum/max of queued files there).
loudness_estimate_normalize_dir_bytes() {
  local save_original="$1" sum="$2" max="$3"
  # A backup of the original is kept while each file is normalized, including a temporary backup.
  printf '%s\n' $(( 2 * sum ))
}

# Print per-directory estimates; prompt when required (+15%) exceeds available. Returns 0 proceed, 1 cancel.
loudness_confirm_normalize_disk_space() {
  local -A dir_sum=() dir_max=() dir_count=()
  local file dir sz sum max base need need_margin avail shortfall
  local -a dirs=()
  local n_dirs=0 n_low=0 n_unknown=0 total_sum=0 total_need=0 total_need_margin=0
  local df_note_printed=0

  for file in "${NORMALIZE_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
      echo "WARNING: missing file (skipped in disk-space estimate): ${file}" >&2
      continue
    fi
    dir="$(loudness_normalize_file_dir "$file")"
    sz="$(loudness_file_size_bytes "$file")"
    (( sz >= 0 )) || sz=0
    dir_sum["$dir"]=$(( ${dir_sum[$dir]:-0} + sz ))
    dir_count["$dir"]=$(( ${dir_count[$dir]:-0} + 1 ))
    if (( sz > ${dir_max[$dir]:-0} )); then
      dir_max["$dir"]=$sz
    fi
    total_sum=$(( total_sum + sz ))
  done

  for dir in "${!dir_sum[@]}"; do
    dirs+=("$dir")
  done
  if (( ${#dirs[@]} == 0 )); then
    echo 'WARNING: no readable files in normalize queue — skipping disk-space check.' >&2
    return 0
  fi
  IFS=$'\n' dirs=($(printf '%s\n' "${dirs[@]}" | sort))
  unset IFS
  n_dirs=${#dirs[@]}

  echo
  echo 'Disk space check before normalization (includes 15% safety margin):'
  if (( LOUDNESS_SAVE_ORIGINAL )); then
    echo '  Estimate: ~2× queued file sizes (original *.original-backup.<ext> + normalized output).'
  else
    echo '  Estimate: ~2× queued file sizes (temporary backup of the original + normalized output).'
  fi

  for dir in "${dirs[@]}"; do
    sum="${dir_sum[$dir]}"
    max="${dir_max[$dir]}"
    base="$(loudness_estimate_normalize_dir_bytes "$LOUDNESS_SAVE_ORIGINAL" "$sum" "$max")"
    need_margin="$(loudness_apply_disk_margin_15pct "$base")"
    total_need=$(( total_need + base ))
    total_need_margin=$(( total_need_margin + need_margin ))

    printf '  Directory: %s\n' "$dir"
    printf '    Files queued: %d (%s total)\n' "${dir_count[$dir]}" "$(loudness_format_bytes_human "$sum")"
    printf '    Estimated need: %s (+15%% margin: %s)\n' \
      "$(loudness_format_bytes_human "$base")" "$(loudness_format_bytes_human "$need_margin")"

    if ! avail="$(loudness_disk_avail_bytes "$dir")"; then
      (( ++n_unknown ))
      echo '    Available:      unknown (could not read free space from df)'
      echo '    Status:         UNKNOWN'
      continue
    fi
    printf '    Available:      %s\n' "$(loudness_format_bytes_human "$avail")"
    if (( avail >= need_margin )); then
      echo '    Status:         OK'
    else
      shortfall=$(( need_margin - avail ))
      (( ++n_low ))
      printf '    Status:         LOW (short by %s)\n' "$(loudness_format_bytes_human "$shortfall")"
    fi
  done

  if (( n_dirs > 1 )); then
    echo '  Overall queued data:'
    printf '    %d file(s), %s — estimated need %s (+15%% margin: %s)\n' \
      "${#NORMALIZE_FILES[@]}" \
      "$(loudness_format_bytes_human "$total_sum")" \
      "$(loudness_format_bytes_human "$total_need")" \
      "$(loudness_format_bytes_human "$total_need_margin")"
  fi

  if (( n_low == 0 && n_unknown == 0 )); then
    echo '  All checked directories have enough free space.'
    return 0
  fi

  if [[ "$(type -t df 2>/dev/null)" == function && df_note_printed -eq 0 ]]; then
    echo '  Note: df is a shell function; using /bin/df for free-space checks.'
    df_note_printed=1
  fi

  if (( n_low > 0 && n_unknown > 0 )); then
    echo
    echo "WARNING: insufficient disk space on ${n_low} director$( (( n_low == 1 )) && printf 'y' || printf 'ies' ); free space unknown for ${n_unknown} director$( (( n_unknown == 1 )) && printf 'y' || printf 'ies' )."
  elif (( n_low > 0 )); then
    echo
    if (( n_low == 1 )); then
      echo 'WARNING: insufficient disk space on 1 directory.'
    else
      echo "WARNING: insufficient disk space on ${n_low} directories."
    fi
  else
    echo
    if (( n_unknown == 1 )); then
      echo 'WARNING: could not determine free disk space for 1 directory.'
    else
      echo "WARNING: could not determine free disk space for ${n_unknown} directories."
    fi
  fi

  if ! loudness_is_interactive; then
    echo 'Non-interactive mode: normalization cancelled (free space not confirmed).' >&2
    return 1
  fi

  loudness_read_yn_key 'Proceed with normalization anyway? [y/N/q]: ' N
  case "${REPLY^^}" in
    Y|YES)
      loudness_print_selected 'yes (proceed despite low free space)'
      return 0
      ;;
    Q) loudness_quit_now ;;
    *)
      loudness_print_selected 'no (abort — not enough free space)'
      return 1
      ;;
  esac
}

# Path for original moved aside: <dir>/<basename>.original-backup.<ext>
backup_original_path() {
  local file="$1" dir base ext name
  dir="$(dirname -- "$file")"
  base="$(basename -- "$file")"
  if [[ "$base" == *.* ]]; then
    ext="${base##*.}"
    name="${base}.original-backup.${ext}"
  else
    name="${base}.original-backup"
  fi
  if [[ "$dir" == . ]]; then
    printf '%s' "$name"
  else
    printf '%s' "${dir}/${name}"
  fi
}

# Temporary backup used while normalizing when the original is not kept afterwards.
temporary_backup_path() {
  local file="$1" dir base ext name n=0
  dir="$(dirname -- "$file")"
  base="$(basename -- "$file")"
  if [[ "$base" == *.* ]]; then
    ext="${base##*.}"
    name="${base}.loudness-temp-backup.$$.${ext}"
  else
    name="${base}.loudness-temp-backup.$$"
  fi
  if [[ "$dir" != . ]]; then
    name="${dir}/${name}"
  fi
  while [[ -e "$name" ]]; do
    n=$(( n + 1 ))
    if [[ "$base" == *.* ]]; then
      ext="${base##*.}"
      name="${base}.loudness-temp-backup.$$.${n}.${ext}"
    else
      name="${base}.loudness-temp-backup.$$.${n}"
    fi
    if [[ "$dir" != . ]]; then
      name="${dir}/${name}"
    fi
  done
  printf '%s' "$name"
}

move_original_to_temporary_backup() {
  local file="$1"
  local -n tmp_src_ref=$2
  local -n tmp_backup_ref=$3
  local dest
  dest="$(temporary_backup_path "$file")"
  if ! mv -- "$file" "$dest"; then
    echo "    ERROR: could not move ${file} to temporary backup ${dest}" >&2
    return 1
  fi
  echo "    Temporary backup: ${dest}"
  tmp_backup_ref="$dest"
  tmp_src_ref="$dest"
  return 0
}

remove_temporary_backup() {
  local backup="$1"
  [[ -n "$backup" && -f "$backup" ]] || return 0
  [[ "$backup" == *loudness-temp-backup* ]] || return 0
  if rm -f -- "$backup"; then
    echo "    Temporary backup removed: ${backup}"
    return 0
  fi
  echo "    WARNING: could not remove temporary backup: ${backup}" >&2
  return 1
}

# Move original to <path/name>.original-backup.<ext> in the same directory.
move_original_to_backup() {
  local file="$1" dest
  dest="$(backup_original_path "$file")"
  if [[ -e "$dest" ]]; then
    return 2
  fi
  if mv -- "$file" "$dest"; then
    echo "    Original moved to: ${dest}"
    return 0
  fi
  echo "    ERROR: could not move ${file} to ${dest}" >&2
  return 1
}

file_stat_brief() {
  local f="$1" size mtime
  if [[ ! -e "$f" ]]; then
    printf 'not found'
    return 0
  fi
  size="$(du -h -- "$f" 2>/dev/null | awk '{print $1}')"
  mtime="$(date -r "$f" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || true)"
  if [[ -n "$size" && -n "$mtime" ]]; then
    printf '%s, modified %s' "$size" "$mtime"
  elif [[ -n "$size" ]]; then
    printf '%s' "$size"
  else
    printf 'present'
  fi
}

print_backup_conflict_details() {
  local file="$1" backup="$2"
  echo
  echo "    ┌─ Backup slot busy ─────────────────────────────────────────"
  printf '    │  Target backup:  %s\n' "$backup"
  printf '    │                   (%s)\n' "$(file_stat_brief "$backup")"
  if [[ -f "$file" ]]; then
    printf '    │  File to process: %s\n' "$file"
    printf '    │                   (%s)\n' "$(file_stat_brief "$file")"
    echo '    │  A previous run likely left the backup; the current file may'
    echo '    │  already be a normalized copy you are re-processing.'
  else
    echo "    │  WARNING: ${file} is missing — only the backup file remains."
  fi
  echo '    └────────────────────────────────────────────────────────────'
  echo
}

remove_old_backup_and_move_aside() {
  local file="$1" backup="$2"
  if ! rm -f -- "$backup"; then
    echo "    ERROR: could not remove old backup: ${backup}" >&2
    return 1
  fi
  echo "    Removed old backup: ${backup}"
  if [[ ! -f "$file" ]]; then
    echo "    ERROR: ${file} is missing; cannot create a new backup." >&2
    return 1
  fi
  move_original_to_backup "$file"
}

# Dated name for an old backup that must stay: clip.mp4.original-backup.YYYYMMDD-HHMMSS.mp4
loudness_dated_aside_backup_path() {
  local backup="$1" dir base ext stem stamp candidate n=0
  dir="$(dirname -- "$backup")"
  base="$(basename -- "$backup")"
  stamp="$(date +%Y%m%d-%H%M%S)"
  if [[ "$base" == *.* ]]; then
    ext="${base##*.}"
    stem="${base%.*}"
    candidate="${stem}.${stamp}.${ext}"
  else
    candidate="${base}.${stamp}"
  fi
  if [[ "$dir" != . ]]; then
    candidate="${dir}/${candidate}"
  fi
  while [[ -e "$candidate" ]]; do
    n=$(( n + 1 ))
    if [[ "$base" == *.* ]]; then
      candidate="${stem}.${stamp}.${n}.${ext}"
    else
      candidate="${base}.${stamp}.${n}"
    fi
    if [[ "$dir" != . ]]; then
      candidate="${dir}/${candidate}"
    fi
  done
  printf '%s' "$candidate"
}

# Keep the old backup under a dated name, then back up the current file.
move_old_backup_aside_and_backup_current() {
  local file="$1" backup="$2" aside
  aside="$(loudness_dated_aside_backup_path "$backup")"
  if ! mv -- "$backup" "$aside"; then
    echo "    ERROR: could not move old backup aside: ${backup}" >&2
    return 1
  fi
  echo "    Old backup moved to: ${aside}"
  if [[ ! -f "$file" ]]; then
    echo "    ERROR: ${file} is missing; cannot create a new backup." >&2
    mv -- "$aside" "$backup" 2>/dev/null || true
    return 1
  fi
  if ! move_original_to_backup "$file"; then
    mv -- "$aside" "$backup" 2>/dev/null || true
    return 1
  fi
  return 0
}

# Sets result to one of: moved | inplace | skip | quit | fail
resolve_backup_conflict() {
  local file="$1" backup="$2"
  local -n _result=$3
  local policy

  _result=fail
  print_backup_conflict_details "$file" "$backup"

  if (( LOUDNESS_REPLACE_BACKUP_CLI || LOUDNESS_REPLACE_BACKUP )); then
    if remove_old_backup_and_move_aside "$file" "$backup"; then
      _result=moved
    fi
    return 0
  fi

  if ! loudness_wants_wizard_prompts; then
    policy="${LOUDNESS_BACKUP_ON_CONFLICT,,}"
    [[ -z "$policy" ]] && policy=keep
    case "$policy" in
      replace|remove|r)
        if remove_old_backup_and_move_aside "$file" "$backup"; then
          _result=moved
        fi
        ;;
      keep|k|inplace)
        echo '    Keeping existing backup; normalizing in place (current file will be overwritten).'
        _result=inplace
        ;;
      skip|s)
        echo '    Skipped: backup already exists (LOUDNESS_BACKUP_ON_CONFLICT=skip).'
        _result=skip
        ;;
      *)
        echo "    ERROR: backup exists for ${file}; set LOUDNESS_BACKUP_ON_CONFLICT=replace|keep|skip or use --replace-backup" >&2
        _result=fail
        ;;
    esac
    return 0
  fi

  if [[ ! -f "$file" ]]; then
    echo '    Only the backup remains — cannot normalize without the original file.'
    loudness_print_question 'Restore backup to original name and skip normalize?'
    loudness_init_colors
    loudness_arrow_menu y \
      "y|Yes — restore backup; skip normalize (default)" \
      "n|No — leave backup; skip normalize" \
      "q|Quit"
    case "$(loudness_choice "$REPLY")" in
      q)
        loudness_print_selected 'quit'
        _result=quit
        return 0
        ;;
      n)
        loudness_print_selected 'no — leave backup; skip normalize'
        _result=skip
        return 0
        ;;
      *)
        loudness_print_selected 'restore backup; skip normalize'
        if mv -- "$backup" "$file"; then
          echo "    Restored ${file} from backup (not normalized)."
          _result=skip
        else
          echo "    ERROR: could not restore ${file} from ${backup}" >&2
          _result=fail
        fi
        return 0
        ;;
    esac
  fi

  loudness_print_question "Backup conflict for ${file}?"
  loudness_init_colors
  loudness_arrow_menu m \
    "m|Move the old backup aside, back up the current file, then normalize (default)" \
    "y|Remove old backup, move current file aside, then normalize (deletes previous .original-backup)" \
    "k|Keep old backup; normalize current file in place" \
    "s|Skip this file" \
    "q|Quit"
  case "$(loudness_choice "$REPLY")" in
    q)
      loudness_print_selected 'quit'
      _result=quit
      ;;
    y)
      loudness_print_selected 'replace old backup and move current aside'
      if remove_old_backup_and_move_aside "$file" "$backup"; then
        _result=moved
      fi
      ;;
    k)
      loudness_print_selected 'keep old backup; normalize in place'
      _result=inplace
      ;;
    s)
      loudness_print_selected 'skip this file (backup left unchanged)'
      _result=skip
      ;;
    *)
      loudness_print_selected 'move old backup aside, back up the current file, then normalize'
      if move_old_backup_aside_and_backup_current "$file" "$backup"; then
        _result=moved
      fi
      ;;
  esac
}

# Sets src/backup; returns 0 ready, 2 skip, 3 quit, 1 error.
prepare_normalize_with_backup() {
  local file="$1"
  local -n _src=$2
  local -n _backup=$3
  local conflict_action prep_rc=0

  _backup="$(backup_original_path "$file")"
  _src="$file"

  if (( ! LOUDNESS_SAVE_ORIGINAL )); then
    move_original_to_temporary_backup "$file" _src _backup
    return $?
  fi

  prep_rc=0
  move_original_to_backup "$file" || prep_rc=$?
  case "$prep_rc" in
    0)
      _src="$_backup"
      return 0
      ;;
    2)
      resolve_backup_conflict "$file" "$_backup" conflict_action
      case "$conflict_action" in
        moved)
          _src="$_backup"
          return 0
          ;;
        inplace)
          # Keep the previous backup, and still save the current file in a temporary backup.
          move_original_to_temporary_backup "$file" _src _backup
          return $?
          ;;
        skip) return 2 ;;
        quit) return 3 ;;
        *)
          echo "    ERROR: could not resolve backup conflict for ${file}" >&2
          return 1
          ;;
      esac
      ;;
    *)
      return 1
      ;;
  esac
}

restore_original_from_backup() {
  local backup="$1" dest="$2"
  [[ -f "$backup" ]] || return 1
  if mv -- "$backup" "$dest"; then
    echo "    Restored original from backup."
    return 0
  fi
  echo "    Could not restore ${dest} from ${backup}" >&2
  return 1
}

# Stream table for normalize (index|codec_type|codec_name|codec_tag|handler); set by normalize_load_stream_table.
NORMALIZE_STREAM_TABLE=()
NORMALIZE_GOPRO_MUX=0
NORMALIZE_MP4_SAFE_MUX=0
NORMALIZE_GOPRO_TWO_PASS=0
NORMALIZE_GOPRO_PASS2_STRATEGY=

# FFmpeg 9 names stream-group members "stream" too (GoPro tmcd track references),
# so one -show_entries stream= query prints the same field more than once.
# A later newline would be read as another stream and become -map 0:aac.
normalize_ffprobe_one_value() {
  local line
  while IFS= read -r line; do
    line="${line//$'\r'/}"
    [[ -n "$line" ]] || continue
    printf '%s\n' "$line"
    return 0
  done
  return 0
}

normalize_stream_probe_field() {
  local file="$1" idx="$2" field="$3"
  local -a fp_args=(-v error)

  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(
    -select_streams "$idx"
    -show_entries "stream=${field}"
    -of default=nw=1:nk=1
    -- "$file"
  )
  ffprobe "${fp_args[@]}" 2>/dev/null | normalize_ffprobe_one_value || true
}

normalize_load_stream_table() {
  local file="$1"
  local -a fp_args=()
  local -A seen_idx=()
  local idx ctype cname ctag handle

  NORMALIZE_STREAM_TABLE=()

  if ! command -v ffprobe >/dev/null 2>&1; then
    return 1
  fi

  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(
    -v error
    -show_entries stream=index
    -of csv=p=0
    -- "$file"
  )

  while IFS= read -r idx; do
    idx="${idx//$'\r'/}"
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    [[ -n "${seen_idx[$idx]+x}" ]] && continue
    seen_idx[$idx]=1
    ctype="$(normalize_stream_probe_field "$file" "$idx" codec_type)"
    cname="$(normalize_stream_probe_field "$file" "$idx" codec_name)"
    ctag="$(normalize_stream_probe_field "$file" "$idx" codec_tag_string)"
    handler="$(normalize_stream_handler_name "$file" "$idx")"
    NORMALIZE_STREAM_TABLE+=("${idx}|${ctype}|${cname}|${ctag}|${handler}")
  done < <(ffprobe "${fp_args[@]}" 2>/dev/null || true)

  ((${#NORMALIZE_STREAM_TABLE[@]} > 0))
}

# True when the stream is a timecode track (tmcd / GoPro TCD / codec-none data).
normalize_stream_is_mp4_tmcd() {
  local codec_type="$1" codec_name="$2" codec_tag="$3" handler="$4"
  [[ "${codec_tag,,}" == tmcd ]] && return 0
  [[ "$handler" == *TCD* ]] && return 0
  [[ "${codec_name,,}" == none && "${codec_tag,,}" != gpmd && "${codec_tag,,}" != fdsc ]] || return 1
  case "${codec_type,,}" in
    data|unknown|'') return 0 ;;
  esac
  return 1
}

# True when a data stream cannot be stream-copied into MP4 (ffmpeg rejects the tag).
# Covers tmcd, MPEG-4 Systems (mp4s), and other codec-id-0 bin_data tracks.
# Known-good tags (gpmd/fdsc) are kept. mp4s is skipped for any codec_type —
# ffprobe sometimes reports it as unknown/video rather than data/bin_data.
normalize_stream_is_mp4_unmappable_data() {
  local codec_type="$1" codec_name="$2" codec_tag="$3" handler="$4"
  local tag="${codec_tag,,}" name="${codec_name,,}"

  [[ "$tag" == mp4s ]] && return 0
  normalize_stream_is_mp4_tmcd "$@" && return 0

  case "$name" in
    bin_data|none)
      case "$tag" in
        gpmd|fdsc|tmcd) return 1 ;; # tmcd already handled above when tag/handler match
      esac
      case "${codec_type,,}" in
        data|unknown|'') return 0 ;;
      esac
      ;;
  esac
  return 1
}

normalize_stream_is_gopro_met() {
  local codec_type="$1" codec_name="$2" codec_tag="$3" handler="$4"
  [[ "${codec_tag,,}" == gpmd || "${codec_tag,,}" == fdsc ]] && return 0
  [[ "$handler" == *MET* || "$handler" == *SOS* ]] && return 0
  return 1
}

# Only worth two passes when a MET/gpmd stream exists: a single loudnorm pass drops it.
normalize_file_should_gopro_two_pass() {
  local src="$1" dest="$2"
  local mp4_family=0 line idx ctype cname ctag handle

  normalize_output_is_mp4_family "$dest" && mp4_family=1
  if ! (( mp4_family )); then
    normalize_output_is_mp4_family "$src" && mp4_family=1
  fi
  (( mp4_family )) || return 1
  normalize_load_stream_table "$src" || return 1
  normalize_file_is_gopro "$src" || return 1

  for line in "${NORMALIZE_STREAM_TABLE[@]}"; do
    IFS='|' read -r idx ctype cname ctag handler <<<"$line"
    case "${ctype,,}" in
      video|audio|subtitle) continue ;;
    esac
    normalize_stream_is_gopro_met "$ctype" "$cname" "$ctag" "$handler" && return 0
  done
  return 1
}

# Output must match GoPro layout: stream #2 = TCD/tmcd, stream #3 = MET/gpmd.
normalize_gopro_mp4_stream_order_ok() {
  local file="$1" h2 c2 h3 c3 ctype3

  h2="$(normalize_stream_handler_name "$file" 2)"
  c2="$(normalize_stream_probe_field "$file" 2 codec_tag_string)"
  ctype3="$(normalize_stream_probe_field "$file" 3 codec_type)"
  [[ -n "$ctype3" ]] || return 1
  h3="$(normalize_stream_handler_name "$file" 3)"
  c3="$(normalize_stream_probe_field "$file" 3 codec_tag_string)"

  normalize_stream_is_mp4_tmcd data none "$c2" "$h2" && \
    normalize_stream_is_gopro_met data none "$c3" "$h3"
}

# After MET-only pass2: stream #2 = MET, #3 = muxed tmcd (wrong order, swappable).
normalize_gopro_mp4_stream_order_swapped() {
  local file="$1" h2 c2 h3 c3 ctype3

  h2="$(normalize_stream_handler_name "$file" 2)"
  c2="$(normalize_stream_probe_field "$file" 2 codec_tag_string)"
  ctype3="$(normalize_stream_probe_field "$file" 3 codec_type)"
  [[ -n "$ctype3" ]] || return 1
  h3="$(normalize_stream_handler_name "$file" 3)"
  c3="$(normalize_stream_probe_field "$file" 3 codec_tag_string)"

  normalize_stream_is_gopro_met data none "$c2" "$h2" && \
    normalize_stream_is_mp4_tmcd data none "$c3" "$h3"
}

normalize_output_is_mp4_family() {
  local ref="$1" base="${1##*/}"
  case "${ref##*.}" in
    [mM][pP]4|[mM]4[vV]|[mM][oO][vV]|3[gG][pP]) return 0 ;;
  esac
  # Old aside name file.mp4.backup.deleteme still contains ".mp4."
  # name.ext.original-backup.ext already ends in the real extension.
  [[ "$base" =~ \.[mM][pP]4(\.|$) ]] && return 0
  return 1
}

normalize_stream_handler_name() {
  local file="$1" idx="$2"
  local -a fp_args=(-v error)

  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(
    -select_streams "$idx"
    -show_entries stream_tags=handler_name
    -of default=nw=1:nk=1
    -- "$file"
  )
  ffprobe "${fp_args[@]}" 2>/dev/null | normalize_ffprobe_one_value || true
}

normalize_file_is_gopro() {
  local file="$1" line handler firmware ctag
  for line in "${NORMALIZE_STREAM_TABLE[@]}"; do
    IFS='|' read -r _ _ _ ctag handler <<<"$line"
    [[ "$handler" == GoPro* ]] && return 0
    [[ "${ctag,,}" == gpmd || "$handler" == *MET* ]] && return 0
  done
  firmware="$(ffprobe -v error -show_entries format_tags=firmware -of default=nw=1:nk=1 -- "$file" 2>/dev/null || true)"
  [[ "$firmware" =~ ^H[0-9] ]] && return 0
  return 1
}

# Append -map 0:N for a copyable MP4 data stream; optional GoPro -tag:d / handler metadata.
# Args $1/$2 are nameref names (e.g. map_args tag_args) — do not pass map_ref literally.
normalize_append_mp4_data_stream_map() {
  local -n out_map=$1
  local -n out_tag=$2
  local data_n="$3" idx="$4" ctag="$5" handler="$6" gopro_tags="$7"
  local tag="${ctag,,}"

  out_map+=(-map "0:${idx}")
  (( gopro_tags )) || return 0
  [[ -z "$tag" || "$tag" == none ]] && tag=gpmd
  [[ "$tag" == fdsc ]] && tag=gpmd
  out_tag+=(-tag:d:"$data_n" "$tag")
  [[ -n "$handler" ]] && out_tag+=(-metadata:s:d:"$data_n" "handler=${handler}")
}

# MP4 mux: map each stream by index so mp4s (often typed as video/unknown) is not
# pulled in by a blanket -map 0:v. Skip tmcd/mp4s and other unmappable data.
normalize_build_mp4_ffmpeg_args() {
  local -n out_map=$1
  local -n out_tag=$2
  local gopro_tags="${3:-0}"
  local line idx ctype cname ctag handle
  local data_n=0

  out_map=(-copy_unknown)
  out_tag=()

  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r idx ctype cname ctag handler <<<"$line"
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    case "${ctype,,}" in
      video|audio)
        # mp4s Systems tracks are sometimes reported as video/unknown — never map them.
        normalize_stream_is_mp4_unmappable_data "$ctype" "$cname" "$ctag" "$handler" && continue
        out_map+=(-map "0:${idx}")
        ;;
      subtitle)
        out_map+=(-map "0:${idx}")
        ;;
      *)
        normalize_stream_is_mp4_unmappable_data "$ctype" "$cname" "$ctag" "$handler" && continue
        normalize_append_mp4_data_stream_map "$1" "$2" "$data_n" "$idx" "$ctag" "$handler" "$gopro_tags"
        (( data_n++ )) || true
        ;;
    esac
  done < <(printf '%s\n' "${NORMALIZE_STREAM_TABLE[@]}" | sort -t'|' -k1 -n)

  if (( gopro_tags )); then
    NORMALIZE_GOPRO_MUX=1
  else
    NORMALIZE_MP4_SAFE_MUX=1
  fi
}

normalize_print_mux_note() {
  if (( NORMALIZE_GOPRO_TWO_PASS )); then
    echo "    Note: GoPro MP4 two-pass (${NORMALIZE_GOPRO_PASS2_STRATEGY:-remux})"
  elif (( NORMALIZE_GOPRO_MUX )); then
    echo '    Note: GoPro MP4 mux (gpmd/MET by index + -copy_unknown; tmcd from metadata)'
  elif (( NORMALIZE_MP4_SAFE_MUX )); then
    echo '    Note: MP4 mux (video/audio + copyable data; skip tmcd/mp4s)'
  fi
}

# Pass 2: norm v/a + MET/gpmd from source only (source tmcd cannot be copied into MP4).
normalize_build_gopro_pass2_met_only_args() {
  local -n out_map=$1
  local -n out_tag=$2
  local line idx ctype cname ctag handler data_n=0 mux_handle

  out_map=(-copy_unknown -map 1:v -map 1:a)
  out_tag=()

  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r idx ctype cname ctag handler <<<"$line"
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    case "${ctype,,}" in
      video|audio|subtitle) continue ;;
    esac
    normalize_stream_is_mp4_unmappable_data "$ctype" "$cname" "$ctag" "$handler" && continue
    mux_handler="$handler"
    [[ -z "$mux_handler" ]] && mux_handler='GoPro MET'
    out_map+=(-map "0:${idx}")
    out_tag+=(-tag:d:"$data_n" gpmd)
    out_tag+=(-metadata:s:d:"$data_n" "handler=${mux_handler}")
    (( data_n++ )) || true
  done < <(printf '%s\n' "${NORMALIZE_STREAM_TABLE[@]}" | sort -t'|' -k1 -n)
}

# A tmcd track has codec id 0, so ffmpeg can neither stream-copy it nor place the track it
# generates anywhere but last. Swap the two trak boxes inside moov instead: box sizes are
# unchanged, so every stco/co64 chunk offset into mdat stays valid.
normalize_gopro_reorder_trak_boxes() {
  local file="$1" first="${2:-tmcd}" second="${3:-gpmd}"

  command -v python3 >/dev/null 2>&1 || return 1
  python3 - "$file" "$first" "$second" <<'PY'
import struct
import sys

path = sys.argv[1]
want_first = sys.argv[2].encode()
want_second = sys.argv[3].encode()
with open(path, 'rb') as fh:
    data = fh.read()


def boxes(start, end):
    found = []
    pos = start
    while pos + 8 <= end:
        size = struct.unpack('>I', data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        head = 8
        if size == 1:
            if pos + 16 > end:
                return []
            size = struct.unpack('>Q', data[pos + 8:pos + 16])[0]
            head = 16
        elif size == 0:
            size = end - pos
        if size < head or pos + size > end:
            return []
        found.append((kind, pos, size, head))
        pos += size
    return found if pos == end else []


def child(box, kind):
    for candidate in boxes(box[1] + box[3], box[1] + box[2]):
        if candidate[0] == kind:
            return candidate
    return None


def sample_format(trak):
    node = trak
    for kind in (b'mdia', b'minf', b'stbl', b'stsd'):
        node = child(node, kind)
        if node is None:
            return None
    entry = node[1] + node[3] + 8
    if entry + 8 > node[1] + node[2]:
        return None
    return data[entry + 4:entry + 8]


top = boxes(0, len(data))
moov = next((box for box in top if box[0] == b'moov'), None)
if moov is None:
    sys.exit(1)

payload = moov[1] + moov[3]
kids = boxes(payload, moov[1] + moov[2])
traks = [box for box in kids if box[0] == b'trak']
formats = [sample_format(trak) for trak in traks]
if want_first not in formats or want_second not in formats:
    sys.exit(1)

first = formats.index(want_first)
second = formats.index(want_second)
if first < second:
    sys.exit(0)

order = list(range(len(traks)))
order[first], order[second] = order[second], order[first]

parts = []
slot = 0
for kid in kids:
    if kid[0] == b'trak':
        source = traks[order[slot]]
        slot += 1
    else:
        source = kid
    parts.append(data[source[1]:source[1] + source[2]])

rebuilt = b''.join(parts)
if len(rebuilt) != moov[1] + moov[2] - payload:
    sys.exit(1)

with open(path, 'r+b') as fh:
    fh.seek(payload)
    fh.write(rebuilt)
PY
}

normalize_file_inplace_gopro_two_pass() {
  local src="$1" dest="$2" filter="$3"
  local tmp tmp_wrong tmp_norm ref ffmpeg_rc=0
  local stderr_log1 stderr_log2 total_sec=""
  local -a encoder_args=() map_args=() tag_args=() filter_args=()

  tmp="$(normalize_temp_output_path "$dest" "$$")"
  tmp_wrong="$(mktemp "${TMPDIR:-/tmp}/gopro_wrong.XXXXXX.mp4")"
  tmp_norm="$(mktemp "${TMPDIR:-/tmp}/loudnorm.XXXXXX.mp4")"
  ref="$(mktemp)"
  stderr_log1="$(mktemp)"
  stderr_log2="$(mktemp)"
  touch -r "$src" "$ref"
  LOUDNESS_TMP_FILE="$tmp"
  NORMALIZE_GOPRO_TWO_PASS=1
  NORMALIZE_GOPRO_MUX=1
  total_sec="$(media_duration_seconds "$src" 2>/dev/null || true)"

  mapfile -t encoder_args < <(normalize_audio_encoder_args "$dest")

  # Pass 1: loudnorm video/audio only.
  mapfile -t filter_args < <(normalize_audio_filter_args "$src" "$filter")
  loudness_ffmpeg_with_progress "$total_sec" "pass 1/2" "$stderr_log1" \
    -hide_banner -nostats -y -i "$src" \
    -map 0:v -map 0:a \
    "${filter_args[@]}" \
    -c:v copy \
    "${encoder_args[@]}" \
    -- "$tmp_norm" || ffmpeg_rc=$?

  if (( ffmpeg_rc != 0 )) || [[ ! -s "$tmp_norm" ]]; then
    print_ffmpeg_error_tail "$stderr_log1"
    rm -f -- "$tmp" "$tmp_wrong" "$tmp_norm" "$ref" "$stderr_log1" "$stderr_log2"
    LOUDNESS_TMP_FILE=""
    return 1
  fi
  rm -f -- "$stderr_log1"

  # Pass 2: MET from source; ffmpeg appends muxed tmcd after MET (wrong order).
  NORMALIZE_GOPRO_PASS2_STRATEGY=met_only
  normalize_build_gopro_pass2_met_only_args map_args tag_args
  normalize_print_mux_note
  ffmpeg_rc=0
  loudness_ffmpeg_with_progress "$total_sec" "pass 2/2" "$stderr_log2" \
    -hide_banner -nostats -y -i "$src" -i "$tmp_norm" \
    "${map_args[@]}" \
    "${tag_args[@]}" \
    -movflags use_metadata_tags \
    -map_metadata 0 \
    -c copy \
    -max_muxing_queue_size 9999 \
    -- "$tmp_wrong" || ffmpeg_rc=$?

  rm -f -- "$tmp_norm"

  if (( ffmpeg_rc != 0 )) || [[ ! -s "$tmp_wrong" ]]; then
    print_ffmpeg_error_tail "$stderr_log2"
    rm -f -- "$tmp" "$tmp_wrong" "$ref" "$stderr_log2"
    LOUDNESS_TMP_FILE=""
    return 1
  fi

  if ! mv -f -- "$tmp_wrong" "$tmp"; then
    rm -f -- "$tmp" "$tmp_wrong" "$ref" "$stderr_log2"
    LOUDNESS_TMP_FILE=""
    return 1
  fi

  if ! normalize_gopro_mp4_stream_order_ok "$tmp"; then
    if normalize_gopro_mp4_stream_order_swapped "$tmp"; then
      NORMALIZE_GOPRO_PASS2_STRATEGY=trak_reorde
      normalize_print_mux_note
      normalize_gopro_reorder_trak_boxes "$tmp" || true
    fi
    if ! normalize_gopro_mp4_stream_order_ok "$tmp"; then
      echo '    Warning: data streams are MET then TCD (moov trak swap unavailable; needs python3)'
    fi
  fi

  rm -f -- "$stderr_log2"

  if ! mv -f -- "$tmp" "$dest"; then
    rm -f -- "$tmp" "$ref"
    LOUDNESS_TMP_FILE=""
    return 1
  fi
  LOUDNESS_TMP_FILE=""

  restore_file_timestamps_from_ref "$dest" "$ref"
  rm -f -- "$ref"
  return 0
}

# src_file is probed for streams; container_ref sets output muxer (use dest .mp4).
normalize_build_ffmpeg_stream_map_args() {
  local src_file="$1" container_ref="$2"
  local -n out_map=$3
  local -n out_tag=$4
  local line idx ctype cname ctag handle
  local mp4_family=0

  out_map=()
  out_tag=()
  NORMALIZE_GOPRO_MUX=0
  NORMALIZE_MP4_SAFE_MUX=0

  normalize_output_is_mp4_family "$container_ref" && mp4_family=1
  if ! (( mp4_family )); then
    normalize_output_is_mp4_family "$src_file" && mp4_family=1
  fi

  if ! normalize_load_stream_table "$src_file"; then
    if (( mp4_family )); then
      out_map=(-copy_unknown -map 0:v -map 0:a)
      NORMALIZE_MP4_SAFE_MUX=1
    else
      out_map=(-map 0)
    fi
    return 0
  fi

  if (( mp4_family )); then
    local gopro_tags=0
    normalize_file_is_gopro "$src_file" && gopro_tags=1
    normalize_build_mp4_ffmpeg_args "$3" "$4" "$gopro_tags"
    return 0
  fi

  for line in "${NORMALIZE_STREAM_TABLE[@]}"; do
    IFS='|' read -r idx ctype cname ctag handler <<<"$line"
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    out_map+=(-map "0:${idx}")
  done
}

# Temp output beside source: <name>.tmp.<pid>.<ext> so ffmpeg sees a normal extension.
normalize_temp_output_path() {
  local file="$1" pid="$2"
  local dir base stem ext
  dir="$(dirname -- "$file")"
  base="$(basename -- "$file")"
  ext="${base##*.}"
  if [[ "$base" == *.* && "$ext" != "$base" ]]; then
    stem="${base%.*}"
    if [[ "$dir" == . ]]; then
      printf '%s' "${stem}.tmp.${pid}.${ext}"
    else
      printf '%s' "${dir}/${stem}.tmp.${pid}.${ext}"
    fi
  else
    if [[ "$dir" == . ]]; then
      printf '%s' "${base}.tmp.${pid}"
    else
      printf '%s' "${dir}/${base}.tmp.${pid}"
    fi
  fi
}

normalize_file_inplace() {
  local src="$1" dest="$2" filter="$3"
  local tmp ref ffmpeg_rc=0 ts_ref stderr_log total_sec=""
  local -a encoder_args=() map_args=() tag_args=() movflags_args=() filter_args=()

  NORMALIZE_GOPRO_TWO_PASS=0
  NORMALIZE_GOPRO_PASS2_STRATEGY=
  if normalize_file_should_gopro_two_pass "$src" "$dest"; then
    normalize_file_inplace_gopro_two_pass "$src" "$dest" "$filter"
    return $?
  fi

  tmp="$(normalize_temp_output_path "$dest" "$$")"
  ts_ref="$(mktemp)"
  stderr_log="$(mktemp)"
  touch -r "$src" "$ts_ref"
  LOUDNESS_TMP_FILE="$tmp"
  total_sec="$(media_duration_seconds "$src" 2>/dev/null || true)"

  mapfile -t encoder_args < <(normalize_audio_encoder_args "$dest")
  mapfile -t filter_args < <(normalize_audio_filter_args "$src" "$filter")
  normalize_build_ffmpeg_stream_map_args "$src" "$dest" map_args tag_args
  normalize_print_mux_note
  if (( NORMALIZE_GOPRO_MUX )); then
    movflags_args=(-movflags use_metadata_tags)
  fi

  loudness_ffmpeg_with_progress "$total_sec" "" "$stderr_log" \
    -hide_banner -nostats -y -i "$src" \
    "${map_args[@]}" \
    "${tag_args[@]}" \
    "${movflags_args[@]}" \
    -map_metadata 0 \
    -map_chapters 0 \
    "${filter_args[@]}" \
    -c copy \
    "${encoder_args[@]}" \
    -max_muxing_queue_size 9999 \
    -- "$tmp" || ffmpeg_rc=$?

  if (( ffmpeg_rc != 0 )) || [[ ! -s "$tmp" ]]; then
    print_ffmpeg_error_tail "$stderr_log"
    rm -f -- "$tmp" "$ts_ref" "$stderr_log"
    LOUDNESS_TMP_FILE=""
    return 1
  fi

  rm -f -- "$stderr_log"

  if ! mv -f -- "$tmp" "$dest"; then
    rm -f -- "$tmp" "$ts_ref"
    LOUDNESS_TMP_FILE=""
    return 1
  fi
  LOUDNESS_TMP_FILE=""

  restore_file_timestamps_from_ref "$dest" "$ts_ref"
  rm -f -- "$ts_ref"
  return 0
}

_table_col_width() {
  local cur="$1" text="$2"
  (( ${#text} > cur )) && printf '%s' "${#text}" || printf '%s' "$cur"
}

# Terminal display width (Unicode-aware via python3 unicodedata.east_asian_width).
LOUDNESS_TABLE_HAVE_PYTHON=-1

_loudness_table_have_python() {
  if (( LOUDNESS_TABLE_HAVE_PYTHON >= 0 )); then
    return "$LOUDNESS_TABLE_HAVE_PYTHON"
  fi
  if command -v python3 >/dev/null 2>&1; then
    LOUDNESS_TABLE_HAVE_PYTHON=0
  else
    LOUDNESS_TABLE_HAVE_PYTHON=1
  fi
  return "$LOUDNESS_TABLE_HAVE_PYTHON"
}

_loudness_table_python() {
  TABLE_FMT_OP="$1" TABLE_FMT_TEXT="${2-}" TABLE_FMT_WIDTH="${3-0}" python3 <<'PY'
import os, sys, unicodedata

def disp_width(s):
    w = 0
    for ch in s:
        w += 2 if unicodedata.east_asian_width(ch) in ('F', 'W') else 1
    return w

def trunc(s, maxw, suffix='…'):
    if disp_width(s) <= maxw:
        return s
    sw = disp_width(suffix)
    limit = maxw - sw
    if limit < 1:
        return suffix if disp_width(suffix) <= maxw else ''
    out, w = [], 0
    for ch in s:
        cw = 2 if unicodedata.east_asian_width(ch) in ('F', 'W') else 1
        if w + cw > limit:
            break
        out.append(ch)
        w += cw
    return ''.join(out) + suffix

def pad_left(s, width):
    s = trunc(s, width) if disp_width(s) > width else s
    sys.stdout.write(s + (' ' * (width - disp_width(s))))

def pad_right(s, width):
    s = trunc(s, width) if disp_width(s) > width else s
    sys.stdout.write((' ' * (width - disp_width(s))) + s)

def pad_center(s, width):
    s = trunc(s, width) if disp_width(s) > width else s
    tw = disp_width(s)
    left = (width - tw) // 2
    right = width - tw - left
    sys.stdout.write((' ' * left) + s + (' ' * right))

op = os.environ['TABLE_FMT_OP']
text = os.environ.get('TABLE_FMT_TEXT', '')
width = int(os.environ.get('TABLE_FMT_WIDTH', '0'))

if op == 'width':
    print(disp_width(text))
elif op == 'pad_left':
    pad_left(text, width)
elif op == 'pad_right':
    pad_right(text, width)
elif op == 'pad_center':
    pad_center(text, width)
else:
    sys.exit(2)
PY
}

_table_disp_width() {
  local w
  if _loudness_table_have_python; then
    w="$(_loudness_table_python width "$1")"
    printf '%s' "$w"
    return 0
  fi
  printf '%s' "${#1}"
}

_table_disp_col_width() {
  local cur="$1" text="$2" w
  w="$(_table_disp_width "$text")"
  (( w > cur )) && printf '%s' "$w" || printf '%s' "$cur"
}

_table_pad_left() {
  local text="$1" width="$2"
  if _loudness_table_have_python; then
    _loudness_table_python pad_left "$text" "$width"
    return 0
  fi
  if (( ${#text} <= width )); then
    printf '%-*s' "$width" "$text"
  else
    printf '%-*s' "$width" "${text:0:$(( width - 3 ))}..."
  fi
}

_table_pad_right() {
  local text="$1" width="$2"
  if _loudness_table_have_python; then
    _loudness_table_python pad_right "$text" "$width"
    return 0
  fi
  printf '%*s' "$width" "$text"
}

_table_pad_center() {
  local text="$1" width="$2" len pad left right
  if _loudness_table_have_python; then
    _loudness_table_python pad_center "$text" "$width"
    return 0
  fi
  len=${#text}
  if (( len > width )); then
    text="${text:0:$(( width - 3 ))}..."
    len=${#text}
  fi
  pad=$(( width - len ))
  left=$(( pad / 2 ))
  right=$(( pad - left ))
  printf '%*s%s%*s' "$left" '' "$text" "$right" ''
}

_table_dash_col() {
  local w="$1"
  printf '%*s' "$w" '' | tr ' ' '-'
}

REPORT_COL_GAP='  '
REPORT_DB_FMT_W=10

print_loudness_class_legend() {
  local label_w=9 range_w=18
  printf '  %-*s  %-*s  — %s\n' "$label_w" 'PERFECT'   "$range_w" ' 0.0 to -2.0 dB'   'do not normalize'
  printf '  %-*s  %-*s  — %s\n' "$label_w" 'NORMAL'    "$range_w" '-2.0 to -6.0 dB'   'usually fine'
  printf '  %-*s  %-*s  — %s\n' "$label_w" 'TOO QUIET' "$range_w" '-6.0 dB or lower' 'loudnorm candidates'
  if [[ -n "$LOUDNESS_MEAN_SKIP_DB" ]]; then
    printf '  %-*s  %-*s  — %s\n' "$label_w" 'NO_PROCESS' "$range_w" "mean < ${LOUDNESS_MEAN_SKIP_DB} dB" 'do not normalize (--force)'
  fi
  printf '  %-*s  %-*s  — %s\n' "$label_w" 'EMPTY' "$range_w" '<= -70 dB' 'track present but silent'
  printf '  %-*s  %-*s  — %s\n' "$label_w" 'NO DATA' "$range_w" '—' 'track is in the file, ffmpeg returned no peak'
}

declare -a ROW_FILE=() ROW_MAX=() ROW_MEAN=() ROW_STATUS=()
declare -a NORMALIZE_FILES=() NORMALIZE_MAX=() NORMALIZE_MEAN=() NORMALIZE_STATUS=()

REPORT_FILE_W=4
REPORT_FILE_MAX_W=150
REPORT_MAX_W=10
REPORT_MEAN_W=11
REPORT_STATUS_W=6

init_report_column_widths() {
  local f
  REPORT_FILE_W=4
  REPORT_MAX_W=$REPORT_DB_FMT_W
  REPORT_MEAN_W=$REPORT_DB_FMT_W
  REPORT_STATUS_W=6
  for f in "${MEDIA_FILES[@]}"; do
    REPORT_FILE_W=$(_table_disp_col_width "$REPORT_FILE_W" "$f")
  done
  if (( REPORT_FILE_W > REPORT_FILE_MAX_W )); then
    REPORT_FILE_W=$REPORT_FILE_MAX_W
  fi
  # Room for an indented per-track label under a short file name.
  if (( REPORT_FILE_W < 42 )); then
    REPORT_FILE_W=42
  fi
  REPORT_MAX_W=$(_table_disp_col_width "$REPORT_MAX_W" 'MAX_VOLUME')
  REPORT_MEAN_W=$(_table_disp_col_width "$REPORT_MEAN_W" 'MEAN_VOLUME')
  REPORT_STATUS_W=$(_table_disp_col_width "$REPORT_STATUS_W" 'TOO_QUIET')
  REPORT_STATUS_W=$(_table_disp_col_width "$REPORT_STATUS_W" 'NO_PROCESS')
  REPORT_STATUS_W=$(_table_disp_col_width "$REPORT_STATUS_W" 'NO AUDIO')
  REPORT_STATUS_W=$(_table_disp_col_width "$REPORT_STATUS_W" 'EMPTY')
}

# Left-align filename within the FILE column (truncate with … by display width).
format_scan_file_cell() {
  _table_pad_left "$1" "$2"
}

# Right-align a volumedetect dB value (or em dash) within a fixed column width.
# Uses "%7.1f dB" (always 10 chars) so decimals line up in a column, not the minus sign.
format_scan_db_cell() {
  local value="$1" width="$2" num cell
  if [[ "$value" == '—' || "$value" == '-' || -z "$value" ]]; then
    printf '%*s' "$width" '—'
    return 0
  fi
  num="${value%%[[:space:]]dB*}"
  num="${num//[[:space:]]/}"
  cell="$(awk -v v="$num" 'BEGIN {
    v = v + 0
    s = sprintf("%.1f", v)
    if (s == "-0.0") s = "0.0"
    printf "%s", sprintf("%7.1f dB", s + 0)
  }')"
  if (( ${#cell} > width )); then
    cell="$(awk -v v="$num" 'BEGIN {
      v = v + 0
      s = sprintf("%.1f", v)
      if (s == "-0.0") s = "0.0"
      printf "%s", sprintf("%.1f dB", s + 0)
    }')"
    if (( ${#cell} > width )); then
      cell="${cell: -width}"
    fi
  fi
  printf '%*s' "$width" "$cell"
}

print_report_table_header() {
  local file_h max_h mean_h status_h sep_file sep_max sep_mean sep_status
  file_h="$(_table_pad_center 'FILE' "$REPORT_FILE_W")"
  max_h="$(_table_pad_center 'MAX_VOLUME' "$REPORT_MAX_W")"
  mean_h="$(_table_pad_center 'MEAN_VOLUME' "$REPORT_MEAN_W")"
  status_h="$(_table_pad_center 'STATUS' "$REPORT_STATUS_W")"
  sep_file="$(_table_dash_col "$REPORT_FILE_W")"
  sep_max="$(_table_dash_col "$REPORT_MAX_W")"
  sep_mean="$(_table_dash_col "$REPORT_MEAN_W")"
  sep_status="$(_table_dash_col "$REPORT_STATUS_W")"
  printf '%s%s%s%s%s%s%s\n' \
    "$file_h" "$REPORT_COL_GAP" \
    "$max_h" "$REPORT_COL_GAP" \
    "$mean_h" "$REPORT_COL_GAP" \
    "$status_h"
  printf '%s%s%s%s%s%s%s\n' \
    "$sep_file" "$REPORT_COL_GAP" \
    "$sep_max" "$REPORT_COL_GAP" \
    "$sep_mean" "$REPORT_COL_GAP" \
    "$sep_status"
}

loudness_strip_ansi() {
  printf '%s' "$1" | sed 's/\x1b\[[0-9;]*m//g'
}

loudness_queue_scan_line() {
  LOUDNESS_BLOCK_LINES+=("$1")
}

loudness_boxes_available() {
  type -fP boxes >/dev/null 2>&1
}

# Draw one file block. A box is used when boxes is installed and the file has
# track lines or a suggestion. boxes itself drops leading spaces, so the frame
# is drawn here and the indented track rows stay aligned.
loudness_flush_file_block() {
  local line plain width=0 pad inner
  (( ${#LOUDNESS_BLOCK_LINES[@]} > 0 )) || return 0
  if (( LOUDNESS_USE_BOXES )) && (( LOUDNESS_BLOCK_EXTRA )); then
    for line in "${LOUDNESS_BLOCK_LINES[@]}"; do
      plain="$(loudness_strip_ansi "$line")"
      (( ${#plain} > width )) && width=${#plain}
    done
    inner=$(( width + 2 ))
    printf '+'
    printf '%*s' "$inner" '' | tr ' ' '-'
    printf '+\n'
    for line in "${LOUDNESS_BLOCK_LINES[@]}"; do
      plain="$(loudness_strip_ansi "$line")"
      pad=$(( width - ${#plain} ))
      printf '| %s%*s |\n' "$line" "$pad" ''
    done
    printf '+'
    printf '%*s' "$inner" '' | tr ' ' '-'
    printf '+\n'
  else
    for line in "${LOUDNESS_BLOCK_LINES[@]}"; do
      printf '%s\n' "$line"
    done
  fi
  LOUDNESS_BLOCK_LINES=()
  LOUDNESS_BLOCK_EXTRA=0
}

loudness_clear_saved_file_blocks() {
  LOUDNESS_EMPTY_FILES=()
  LOUDNESS_BLOCK_SAVED=()
  LOUDNESS_BLOCK_SAVED_N=()
  LOUDNESS_BLOCK_SAVED_EXTRA=()
  LOUDNESS_EMPTY_NTRACKS=()
  LOUDNESS_EMPTY_SWAP=()
  LOUDNESS_EMPTY_DEFAULT_N=()
  LOUDNESS_EMPTY_DEFAULT_ORD=()
}

# Keep the queued scan lines so the empty-track question can reprint this file.
loudness_save_file_block() {
  local file="$1" i n
  n=${#LOUDNESS_BLOCK_LINES[@]}
  LOUDNESS_BLOCK_SAVED_N["$file"]=$n
  LOUDNESS_BLOCK_SAVED_EXTRA["$file"]=$LOUDNESS_BLOCK_EXTRA
  for (( i = 0; i < n; i++ )); do
    LOUDNESS_BLOCK_SAVED["${file}"$'\034'"${i}"]="${LOUDNESS_BLOCK_LINES[$i]}"
  done
}

loudness_reprint_saved_file_block() {
  local file="$1" i n
  n="${LOUDNESS_BLOCK_SAVED_N[$file]:-0}"
  LOUDNESS_BLOCK_LINES=()
  for (( i = 0; i < n; i++ )); do
    LOUDNESS_BLOCK_LINES+=("${LOUDNESS_BLOCK_SAVED["${file}"$'\034'"${i}"]}")
  done
  LOUDNESS_BLOCK_EXTRA="${LOUDNESS_BLOCK_SAVED_EXTRA[$file]:-0}"
  loudness_flush_file_block
}

print_report_table_row() {
  local file="$1" max_val="$2" mean_val="$3" status="$4"
  local file_cell max_cell mean_cell line

  file_cell="$(format_scan_file_cell "$file" "$REPORT_FILE_W")"
  max_cell="$(format_scan_db_cell "$max_val" "$REPORT_MAX_W")"
  mean_cell="$(format_scan_db_cell "$mean_val" "$REPORT_MEAN_W")"

  if [[ "$status" == EMPTY || "$status" == 'NO DATA' || "$status" == PERFECT ]] && loudness_colors_enabled; then
    local status_color="$GREEN"
    [[ "$status" == EMPTY || "$status" == 'NO DATA' ]] && status_color="$YELLOW"
    local status_cell
    status_cell="$(printf '%-*s' "$REPORT_STATUS_W" "$status")"
    line="$(printf '%s%s%s%s%s%s%s%s%s%s%s' \
      "$status_color" "$file_cell" "$RESET" "$REPORT_COL_GAP" \
      "$max_cell" "$REPORT_COL_GAP" \
      "$mean_cell" "$REPORT_COL_GAP" \
      "$status_color" "$status_cell" "$RESET")"
  else
    line="$(printf '%s%s%s%s%s%s%-*s' \
      "$file_cell" "$REPORT_COL_GAP" \
      "$max_cell" "$REPORT_COL_GAP" \
      "$mean_cell" "$REPORT_COL_GAP" \
      "$REPORT_STATUS_W" "$status")"
  fi
  if [[ "$file" == \ \ * ]]; then
    LOUDNESS_BLOCK_EXTRA=1
  fi
  loudness_queue_scan_line "$line"
}

append_scan_row() {
  local file="$1" max_val="$2" mean_val="$3" status="$4" max_db="${5:-}"
  ROW_FILE+=( "$file" )
  ROW_MAX+=( "$max_val" )
  ROW_MEAN+=( "$mean_val" )
  ROW_STATUS+=( "$status" )
}

count_scan_perfect_files() {
  local n=0 i
  for i in "${!ROW_STATUS[@]}"; do
    [[ "${ROW_STATUS[$i]}" == PERFECT ]] && (( ++n ))
  done
  printf '%s' "$n"
}

file_in_normalize_queue() {
  local want="$1" i
  for i in "${!NORMALIZE_FILES[@]}"; do
    [[ "${NORMALIZE_FILES[$i]}" == "$want" ]] && return 0
  done
  return 1
}

add_perfect_files_to_normalize_queue() {
  local i file max_db
  for i in "${!ROW_FILE[@]}"; do
    [[ "${ROW_STATUS[$i]}" == PERFECT ]] || continue
    file="${ROW_FILE[$i]}"
    file_in_normalize_queue "$file" && continue
    max_db="${ROW_MAX[$i]}"
    NORMALIZE_FILES+=( "$file" )
    NORMALIZE_MAX+=( "$max_db" )
    NORMALIZE_MEAN+=( "${ROW_MEAN[$i]}" )
    NORMALIZE_STATUS+=( 'PERFECT' )
  done
}

# Keep NORMALIZE_FILES / NORMALIZE_MAX / NORMALIZE_MEAN / NORMALIZE_STATUS in LC_ALL=C name order.
sort_normalize_files_queue() {
  local -a order=() sorted_files=() sorted_max=() sorted_mean=() sorted_status=()
  local n=${#NORMALIZE_FILES[@]} i idx sorted_n=0

  (( n < 2 )) && return 0

  mapfile -t order < <(
    for i in "${!NORMALIZE_FILES[@]}"; do
      # Index is the last field so paths that contain tabs cannot break sorting.
      printf '%s\t%s\n' "${NORMALIZE_FILES[$i]}" "$i"
    done | LC_ALL=C sort -t $'\t' -k1,1 | awk -F '\t' 'NF >= 2 { print $NF }'
  )

  if (( ${#order[@]} != n )); then
    echo "WARNING: Could not sort normalize queue (${#order[@]} indices for ${n} files); keeping scan order." >&2
    return 0
  fi

  for idx in "${order[@]}"; do
    idx="${idx//$'\r'/}"
    if [[ ! "$idx" =~ ^[0-9]+$ ]] || (( idx < 0 || idx >= n )); then
      echo "WARNING: Invalid normalize queue sort index '${idx}'; keeping scan order." >&2
      return 0
    fi
    sorted_files+=( "${NORMALIZE_FILES[$idx]}" )
    sorted_max+=( "${NORMALIZE_MAX[$idx]}" )
    sorted_mean+=( "${NORMALIZE_MEAN[$idx]}" )
    sorted_status+=( "${NORMALIZE_STATUS[$idx]}" )
    (( ++sorted_n ))
  done

  if (( sorted_n != n )); then
    echo "WARNING: Normalize queue sort incomplete (${sorted_n}/${n}); keeping scan order." >&2
    return 0
  fi

  NORMALIZE_FILES=( "${sorted_files[@]}" )
  NORMALIZE_MAX=( "${sorted_max[@]}" )
  NORMALIZE_MEAN=( "${sorted_mean[@]}" )
  NORMALIZE_STATUS=( "${sorted_status[@]}" )
}

maybe_include_perfect_for_youtube() {
  [[ "$NORMALIZE_MODE" == youtube ]] || return 0

  if (( LOUDNESS_CLASS_PERFECT )); then
    LOUDNESS_INCLUDE_PERFECT=1
    return 0
  fi

  if (( LOUDNESS_INCLUDE_PERFECT_CLI || LOUDNESS_INCLUDE_PERFECT )); then
    LOUDNESS_CLASS_PERFECT=1
    LOUDNESS_INCLUDE_PERFECT=1
    loudness_rebuild_normalize_queue_from_scan
    return 0
  fi

  if ! loudness_wants_wizard_prompts; then
    return 0
  fi

  prompt_youtube_include_perfect
}

print_scan_summary() {
  local count_perfect=0 count_normal=0 count_too_quiet=0 count_no_process=0 count_no_audio=0 count_error=0 i

  for i in "${!ROW_STATUS[@]}"; do
    case "${ROW_STATUS[$i]}" in
      PERFECT)    (( ++count_perfect )) ;;
      NORMAL)     (( ++count_normal )) ;;
      TOO_QUIET)  (( ++count_too_quiet )) ;;
      NO_PROCESS) (( ++count_no_process )) ;;
      'NO AUDIO') (( ++count_no_audio )) ;;
      ERROR)      (( ++count_error )) ;;
    esac
  done

  echo
  printf 'Summary: %d perfect, %d normal, %d too quiet, %d no process, %d no audio, %d error(s)\n' \
    "$count_perfect" "$count_normal" "$count_too_quiet" "$count_no_process" "$count_no_audio" "$count_error"

  if (( count_no_process > 0 )); then
    echo "NOTE: NO_PROCESS files have mean volume below ${LOUDNESS_MEAN_SKIP_DB} dB and are not normalization candidates (use --force to include)."
  fi

  if (( LOUDNESS_EMPTY_WARN_COUNT == 1 )); then
    echo "NOTE: 1 audio track is present but empty (peak and average at or below ${LOUDNESS_EMPTY_TRACK_DB} dB). The scan suggests removing it. A full remeasure runs before any removal."
  elif (( LOUDNESS_EMPTY_WARN_COUNT > 1 )); then
    echo "NOTE: ${LOUDNESS_EMPTY_WARN_COUNT} audio tracks are present but empty (peak and average at or below ${LOUDNESS_EMPTY_TRACK_DB} dB). The scan suggests removing them. A full remeasure runs before any removal."
  fi

  if (( count_no_audio > 0 )); then
    echo 'NOTE: NO AUDIO files are listed above but are not candidates for normalization.'
  fi

  if (( LOUDNESS_NODATA_WARN_COUNT == 1 )); then
    echo 'NOTE: 1 audio track is in the file, but ffmpeg returned no loudness for it.'
  elif (( LOUDNESS_NODATA_WARN_COUNT > 1 )); then
    echo "NOTE: ${LOUDNESS_NODATA_WARN_COUNT} audio tracks are in the file, but ffmpeg returned no loudness for them."
  fi

  if (( count_error > 0 )); then
    return 1
  fi
  if (( count_too_quiet > 0 )); then
    return 2
  fi
  if (( count_normal > 0 )); then
    return 3
  fi
  return 0
}

# Record one failed measurement as NO AUDIO or ERROR. Echoes the status.
loudness_failed_measure_status() {
  local measure_rc="$1" probe_status="$2" file="$3"

  if (( measure_rc == 2 )); then
    printf 'NO AUDIO'
    return 0
  fi
  if (( measure_rc == 5 )); then
    loudness_warn_ffmpeg_crashed_once
    printf 'ERROR'
    return 0
  fi
  if [[ "$probe_status" == 2 ]]; then
    echo "ERROR: could not measure $(basename -- "$file") after ffprobe probe failed — try updating ffmpeg/ffprobe." >&2
  fi
  printf 'ERROR'
}

loudness_publish_file_row() {
  local file="$1" max_db="$2" mean_db="$3" status="$4"

  if [[ "$status" == EMPTY ]]; then
    status="$(classify_loudness_status "$max_db" "$mean_db")"
  fi
  if [[ "$status" == ERROR || "$status" == 'NO AUDIO' ]]; then
    append_scan_row "$file" '—' '—' "$status"
    print_report_table_row "$file" '—' '—' "$status"
    return 0
  fi
  append_scan_row "$file" "$max_db" "$mean_db" "$status" "$max_db"
  print_report_table_row "$file" "$max_db" "$mean_db" "$status"
}

# File row from one measurement. Warn when that only track is empty.
loudness_scan_single_measurement() {
  local file="$1" probe_status="$2" map_audio="${3:-}" label="${4:-}"
  local measure_rc=0 measure_line="" max_db="" mean_db="" status=""

  measure_line="$(measure_loudness "$file" "" "$map_audio")" || measure_rc=$?
  if (( measure_rc != 0 )); then
    status="$(loudness_failed_measure_status "$measure_rc" "$probe_status" "$file")"
    loudness_publish_file_row "$file" '—' '—' "$status"
    return 0
  fi

  read -r max_db mean_db <<<"$measure_line"
  status="$(classify_loudness_status "$max_db" "$mean_db")"
  loudness_publish_file_row "$file" "$max_db" "$mean_db" "$status"
  if loudness_track_is_empty "$max_db" "$mean_db"; then
    [[ -n "$label" ]] || label="  a:${map_audio:-0}"
    loudness_mark_track_empty "$file" "${map_audio:-0}"
    loudness_suggest_remove_empty_tracks "$file" 1
  fi
}

scan_one_media_file() {
  local file="$1"
  local max_db mean_db status measure_rc measure_line probe_status
  local -a tracks=()
  local rec ord codec channels layout lang def label
  local -a t_label=() t_max=() t_mean=() t_status=() t_empty=() t_default=() t_note=()
  local i chosen=-1 best_max="" ntracks

  probe_status="$(file_audio_probe_status "$file")"

  if [[ "$probe_status" == 1 ]]; then
    append_scan_row "$file" '—' '—' 'NO AUDIO'
    print_report_table_row "$file" '—' '—' 'NO AUDIO'
    return 0
  fi

  if [[ "$probe_status" == 2 ]]; then
    loudness_warn_ffprobe_probe_failed_once "$file" "$LOUDNESS_LAST_PROBE_RC"
  fi

  mapfile -t tracks < <(loudness_list_audio_tracks "$file")
  ntracks=${#tracks[@]}

  if (( ntracks <= 1 )); then
    if (( ntracks == 1 )); then
      IFS='|' read -r ord codec channels layout lang def <<<"${tracks[0]}"
      label="$(loudness_track_label "$ord" "$codec" "$channels" "$layout" "$lang" "$def")"
      loudness_scan_single_measurement "$file" "$probe_status" "$ord" "$label"
    else
      loudness_scan_single_measurement "$file" "$probe_status"
    fi
    return 0
  fi

  for rec in "${tracks[@]}"; do
    IFS='|' read -r ord codec channels layout lang def <<<"$rec"
    label="$(loudness_track_label "$ord" "$codec" "$channels" "$layout" "$lang" "$def")"
    measure_rc=0
    measure_line="$(measure_loudness "$file" "" "$ord")" || measure_rc=$?
    if (( measure_rc != 0 )); then
      t_label+=( "$label" )
      t_max+=( '—' )
      t_mean+=( '—' )
      t_empty+=( 0 )
      t_default+=( "$def" )
      if (( measure_rc == 5 )); then
        loudness_warn_ffmpeg_crashed_once
        t_status+=( 'ERROR' )
        t_note+=( '' )
      else
        # The stream is listed. ffmpeg just returned no peak (no samples, or it could not decode them).
        t_status+=( 'NO DATA' )
        t_note+=( "$(loudness_nodata_reason)" )
      fi
      continue
    fi
    read -r max_db mean_db <<<"$measure_line"
    if loudness_track_is_empty "$max_db" "$mean_db"; then
      status='EMPTY'
      t_empty+=( 1 )
      loudness_mark_track_empty "$file" "$ord"
    else
      status="$(classify_loudness_status "$max_db" "$mean_db")"
      t_empty+=( 0 )
    fi
    t_label+=( "$label" )
    t_max+=( "$max_db" )
    t_mean+=( "$mean_db" )
    t_status+=( "$status" )
    t_default+=( "$def" )
    t_note+=( '' )
  done

  for i in "${!t_status[@]}"; do
    [[ "${t_default[$i]}" == 1 && "${t_empty[$i]}" == 0 && "${t_status[$i]}" != ERROR && "${t_status[$i]}" != 'NO DATA' ]] || continue
    chosen=$i
    break
  done
  if (( chosen < 0 )); then
    for i in "${!t_status[@]}"; do
      [[ "${t_empty[$i]}" == 0 && "${t_status[$i]}" != ERROR && "${t_status[$i]}" != 'NO DATA' ]] || continue
      if [[ -z "$best_max" ]] || awk -v a="${t_max[$i]}" -v b="$best_max" 'BEGIN { exit !((a + 0) > (b + 0)) }'; then
        best_max="${t_max[$i]}"
        chosen=$i
      fi
    done
  fi
  (( chosen < 0 )) && chosen=0

  loudness_publish_file_row "$file" "${t_max[$chosen]}" "${t_mean[$chosen]}" "${t_status[$chosen]}"
  for i in "${!t_label[@]}"; do
    print_report_table_row "${t_label[$i]}" "${t_max[$i]}" "${t_mean[$i]}" "${t_status[$i]}"
    if [[ "${t_status[$i]}" == 'NO DATA' ]]; then
      loudness_warn_nodata_track "$file" "${t_label[$i]}" "${t_note[$i]:-ffmpeg returned no peak}"
    fi
  done
  loudness_suggest_remove_empty_tracks "$file" "$ntracks"
  if (( ${#t_status[@]} >= 2 )); then
    loudness_suggest_swap_quiet_first_track "$file" "${t_status[0]}" "${t_status[1]}"
    loudness_suggest_better_default "$file" t_status t_default t_max
    loudness_note_nondefault_norm_tracks "$file" "${t_status[$chosen]}" t_status t_max t_mean
  fi
  return 0
}

# Audio stream indexes in file order, one per track ordinal.
loudness_audio_stream_indexes() {
  local file="$1"
  local -a fp_args=(-v error)
  local idx
  local -A seen=()

  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(-select_streams a -show_entries stream=index -of csv=p=0 -- "$file")
  while IFS= read -r idx; do
    idx="${idx//$'\r'/}"
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    [[ -n "${seen[$idx]+x}" ]] && continue
    seen[$idx]=1
    printf '%s\n' "$idx"
  done < <(ffprobe "${fp_args[@]}" 2>/dev/null || true)
}

loudness_file_has_video() {
  local file="$1"
  local -a fp_args=(-v error)
  loudness_ffprobe_input_opts_for_file "$file" fp_args
  fp_args+=(-select_streams v:0 -show_entries stream=index -of csv=p=0 -- "$file")
  [[ -n "$(ffprobe "${fp_args[@]}" 2>/dev/null || true)" ]]
}

# Full-file remeasure. Prints "max mean" and returns 0 when that track is still empty.
loudness_recheck_track_empty() {
  local file="$1" ord="$2"
  local line max_db mean_db
  line="$(measure_loudness "$file" full "$ord")" || return 1
  read -r max_db mean_db <<<"$line"
  printf '%s %s\n' "$max_db" "$mean_db"
  loudness_track_is_empty "$max_db" "$mean_db"
}

# Copy every stream except the audio ordinals in drop_ords. Returns 0 on success.
loudness_write_without_audio_ords() {
  local src="$1" dest="$2"
  shift 2
  local -a drop_ords=("$@")
  local -a indexes=() map_args=() tag_args=() kept_audio=()
  local line idx ctype cname ctag handler ord=0 drop data_n=0 gopro_tags=0 mp4_family=0
  local tmp ref stderr_log ffmpeg_rc=0 def_ord=-1 kept_i=0
  local -A drop_set=()

  for ord in "${drop_ords[@]}"; do
    drop_set[$ord]=1
  done

  mapfile -t indexes < <(loudness_audio_stream_indexes "$src")
  normalize_output_is_mp4_family "$dest" && mp4_family=1
  if ! (( mp4_family )); then
    normalize_output_is_mp4_family "$src" && mp4_family=1
  fi
  normalize_load_stream_table "$src" || return 1
  if (( mp4_family )); then
    normalize_file_is_gopro "$src" && gopro_tags=1
    map_args=(-copy_unknown)
  fi

  ord=0
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r idx ctype cname ctag handler <<<"$line"
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    if [[ "${ctype,,}" == audio ]]; then
      drop=0
      [[ -n "${drop_set[$ord]+x}" ]] && drop=1
      if (( ! drop )); then
        map_args+=(-map "0:${idx}")
        kept_audio+=("$ord")
      fi
      ord=$((ord + 1))
      continue
    fi
    if (( mp4_family )); then
      case "${ctype,,}" in
        video)
          normalize_stream_is_mp4_unmappable_data "$ctype" "$cname" "$ctag" "$handler" && continue
          map_args+=(-map "0:${idx}")
          ;;
        subtitle)
          map_args+=(-map "0:${idx}")
          ;;
        *)
          normalize_stream_is_mp4_unmappable_data "$ctype" "$cname" "$ctag" "$handler" && continue
          normalize_append_mp4_data_stream_map map_args tag_args "$data_n" "$idx" "$ctag" "$handler" "$gopro_tags"
          data_n=$((data_n + 1))
          ;;
      esac
    else
      map_args+=(-map "0:${idx}")
    fi
  done < <(printf '%s\n' "${NORMALIZE_STREAM_TABLE[@]}" | sort -t'|' -k1 -n)

  (( ${#map_args[@]} > 0 )) || return 1

  # If the old default audio was removed, mark the first remaining audio track default.
  def_ord=-1
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r ord _ _ _ _ def <<<"$line"
    [[ "$def" == 1 ]] || continue
    def_ord=$ord
    break
  done < <(loudness_list_audio_tracks "$src")

  tmp="$(normalize_temp_output_path "$dest" "$$")"
  ref="$(mktemp)"
  stderr_log="$(mktemp)"
  touch -r "$src" "$ref"
  LOUDNESS_TMP_FILE="$tmp"

  local -a disp_args=()
  if (( ${#kept_audio[@]} > 0 )) && [[ "$def_ord" =~ ^[0-9]+$ ]] && [[ -n "${drop_set[$def_ord]+x}" ]]; then
    disp_args=(-disposition:a:0 default)
    for (( kept_i = 1; kept_i < ${#kept_audio[@]}; kept_i++ )); do
      disp_args+=(-disposition:a:"$kept_i" 0)
    done
  fi

  ffmpeg -hide_banner -nostats -y -i "$src" \
    "${map_args[@]}" \
    "${tag_args[@]}" \
    -map_metadata 0 -map_chapters 0 \
    -c copy \
    "${disp_args[@]}" \
    -- "$tmp" >"$stderr_log" 2>&1 || ffmpeg_rc=$?

  if (( ffmpeg_rc != 0 )) || [[ ! -s "$tmp" ]]; then
    print_ffmpeg_error_tail "$stderr_log"
    rm -f -- "$tmp" "$ref" "$stderr_log"
    LOUDNESS_TMP_FILE=""
    return 1
  fi
  rm -f -- "$stderr_log"

  if (( gopro_tags )) && ! normalize_gopro_mp4_stream_order_ok "$tmp"; then
    if normalize_gopro_mp4_stream_order_swapped "$tmp"; then
      normalize_gopro_reorder_trak_boxes "$tmp" || true
    fi
  fi

  if ! mv -f -- "$tmp" "$dest"; then
    rm -f -- "$tmp" "$ref"
    LOUDNESS_TMP_FILE=""
    return 1
  fi
  LOUDNESS_TMP_FILE=""
  restore_file_timestamps_from_ref "$dest" "$ref"
  rm -f -- "$ref"
  return 0
}

loudness_drop_empty_tracks_in_file() {
  local file="$1"
  local ords="${LOUDNESS_EMPTY_TRACKS[$file]:-}"
  local ord line max_db mean_db
  local -a still=()
  local src="$file" backup="" prep_rc=0

  ords="${ords# }"
  [[ -n "$ords" ]] || return 0
  if ! loudness_file_has_video "$file"; then
    echo "    SKIP: ${file} has no picture; empty audio was left in place."
    return 0
  fi

  for ord in $ords; do
    if line="$(loudness_recheck_track_empty "$file" "$ord")"; then
      still+=("$ord")
      read -r max_db mean_db <<<"$line"
      echo "    Recheck a:${ord}: max ${max_db} dB  mean ${mean_db} dB  still empty"
    else
      read -r max_db mean_db <<<"$line"
      echo "    Recheck a:${ord}: max ${max_db:-?} dB  mean ${mean_db:-?} dB  sound found — left in place"
    fi
  done
  (( ${#still[@]} > 0 )) || return 0

  prepare_normalize_with_backup "$file" src backup || prep_rc=$?
  case "$prep_rc" in
    0) ;;
    2) echo "    SKIP: backup conflict: ${file}"; return 0 ;;
    3) return 3 ;;
    *) echo "    FAILED: backup step for ${file}"; return 1 ;;
  esac
  loudness_begin_file_normalize "$file" "$backup" "$src"

  if loudness_write_without_audio_ords "$src" "$file" "${still[@]}"; then
    echo "    Removed empty audio from ${file}"
    if [[ "$backup" == *loudness-temp-backup* ]]; then
      remove_temporary_backup "$backup"
    elif (( LOUDNESS_SAVE_ORIGINAL )); then
      loudness_rollback_note_success "$file" "$backup"
    fi
    loudness_end_file_normalize
    return 0
  fi
  echo "    FAILED: could not remove empty audio from ${file}"
  if [[ -n "$backup" && -f "$backup" ]]; then
    if [[ -f "$file" ]]; then
      rm -f -- "$file"
    fi
    restore_original_from_backup "$backup" "$file" || true
  fi
  loudness_end_file_normalize
  return 1
}

loudness_wants_empty_track_file_prompts() {
  (( LOUDNESS_DROP_EMPTY_CLI )) && return 1
  (( SCAN_ONLY )) && return 1
  (( AUTO_YES )) && return 1
  (( script_is_run_interactively )) && return 0
  return 1
}

loudness_maybe_prompt_save_original_before_drop() {
  if (( ! LOUDNESS_SAVE_ORIGINAL && ! LOUDNESS_SAVE_ORIGINAL_CLI && ! LOUDNESS_SAVE_ORIGINAL_ASKED )) && loudness_wants_wizard_prompts; then
    prompt_save_original_aside
  fi
}

# Recheck and remove empty audio from the named files, in the order given.
# Sets LOUDNESS_DROP_FAILED when a file could not be written.
loudness_remove_empty_tracks_in_files() {
  local file rc=0

  (( $# > 0 )) || return 0
  loudness_maybe_prompt_save_original_before_drop
  echo
  echo "Removing empty audio tracks…"
  for file in "$@"; do
    echo "  ${file}"
    rc=0
    loudness_drop_empty_tracks_in_file "$file" || rc=$?
    if (( rc == 3 )); then
      loudness_quit_now
    fi
    (( rc == 0 )) || LOUDNESS_DROP_FAILED=1
  done
}

# Phrase for suggestion 1, matching the remove line printed under the file.
loudness_empty_remove_phrase() {
  local file="$1"
  local ords="${LOUDNESS_EMPTY_TRACKS[$file]:-}"
  local ntracks="${LOUDNESS_EMPTY_NTRACKS[$file]:-0}"
  local ord list="" empty_n=0 kept_n=0

  ords="${ords# }"
  for ord in $ords; do
    empty_n=$((empty_n + 1))
    if [[ -n "$list" ]]; then
      list+=", a:${ord}"
    else
      list="a:${ord}"
    fi
  done
  [[ -n "$list" ]] || list="audio"
  kept_n=$(( ntracks - empty_n ))
  (( kept_n < 0 )) && kept_n=0
  if (( kept_n == 0 )); then
    printf 'recheck, then remove the empty audio. The picture stays.'
  else
    printf 'recheck, then remove empty %s. The other audio stays.' "$list"
  fi
}

loudness_swap_audio_script() {
  local here candidate
  here="$(cd "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
  for candidate in \
    "${here}/audio-pgm-swap-audio.sh" \
    "${profile_location_dir:-$HOME}/bin/audio-pgm-swap-audio.sh"
  do
    if [[ -f "$candidate" ]]; then
      printf '%s' "$candidate"
      return 0
    fi
  done
  candidate="$(command -v audio-pgm-swap-audio.sh 2>/dev/null || true)"
  if [[ -n "$candidate" && -f "$candidate" ]]; then
    printf '%s' "$candidate"
    return 0
  fi
  return 1
}

# Run the swap or default command printed for this file. Keep the original.
loudness_run_empty_swap_suggestion() {
  local file="$1" mode="$2" default_n="${3:-}"
  local script colors=no rc=0

  if ! script="$(loudness_swap_audio_script)"; then
    echo "    FAILED: audio-pgm-swap-audio.sh was not found. ${file} was left as it is."
    return 1
  fi
  loudness_colors_enabled && colors=yes
  echo
  if [[ "$mode" == swap ]]; then
    echo "  Swapping audio in ${file}"
    bash "$script" -y --colors "$colors" --order 2,1 --subtitles no -- "$file" || rc=$?
  else
    echo "  Marking audio track ${default_n} as the default in ${file}"
    bash "$script" -y --colors "$colors" --default "$default_n" --subtitles no --languages all -- "$file" || rc=$?
  fi
  if (( rc != 0 )); then
    echo "    FAILED: the audio change did not finish for ${file}"
    return 1
  fi
  return 0
}

loudness_read_drop_empty_file_choice() {
  local file="$1"
  local n=1 key cmd
  local -a items=() actions=()
  local quoted

  LOUDNESS_EMPTY_CHOICE_ACTION=leave
  LOUDNESS_EMPTY_CHOICE_DEFAULT_N=""
  if ! loudness_is_interactive; then
    REPLY=n
    return 0
  fi

  quoted="$(printf '%q' "$file")"
  items+=( "1|Suggestion 1: $(loudness_empty_remove_phrase "$file")" )
  actions+=( remove )

  if [[ "${LOUDNESS_EMPTY_SWAP[$file]:-}" == 1 ]]; then
    n=$((n + 1))
    cmd="audio-pgm-swap-audio.sh --order 2,1 --subtitles no -- ${quoted}"
    items+=( "${n}|Suggestion ${n}: swap the tracks, so track 2 becomes track 1 and the default."$'\n'"    ${cmd}" )
    actions+=( swap )
  fi
  if [[ -n "${LOUDNESS_EMPTY_DEFAULT_N[$file]:-}" ]]; then
    n=$((n + 1))
    cmd="audio-pgm-swap-audio.sh --default ${LOUDNESS_EMPTY_DEFAULT_N[$file]} --subtitles no --languages all -- ${quoted}"
    items+=( "${n}|Suggestion ${n}: leave the order and mark a:${LOUDNESS_EMPTY_DEFAULT_ORD[$file]} as the default."$'\n'"    ${cmd}" )
    actions+=( default )
  fi
  items+=(
    "n|Leave this file as it is"
    "a|Do suggestion 1 for this file and the rest of this batch"
    "f|Process files already answered with suggestion 1, and stop asking"
    "q|Stop after processing files already answered with suggestion 1"
  )

  loudness_print_question 'Which suggestion do you want for this file?'
  loudness_init_colors
  loudness_arrow_menu 1 "${items[@]}"
  key="$(loudness_choice "$REPLY")"
  case "$key" in
    n) LOUDNESS_EMPTY_CHOICE_ACTION=leave ;;
    a) LOUDNESS_EMPTY_CHOICE_ACTION=batch ;;
    f) LOUDNESS_EMPTY_CHOICE_ACTION=finish ;;
    q) LOUDNESS_EMPTY_CHOICE_ACTION=quit ;;
    *)
      if [[ "$key" =~ ^[0-9]+$ ]] && (( key >= 1 && key <= ${#actions[@]} )); then
        LOUDNESS_EMPTY_CHOICE_ACTION="${actions[$((key - 1))]}"
        if [[ "$LOUDNESS_EMPTY_CHOICE_ACTION" == default ]]; then
          LOUDNESS_EMPTY_CHOICE_DEFAULT_N="${LOUDNESS_EMPTY_DEFAULT_N[$file]}"
        fi
      else
        LOUDNESS_EMPTY_CHOICE_ACTION=remove
      fi
      ;;
  esac
}

loudness_offer_drop_empty_tracks() {
  local file failed=0
  local nfiles=0 batch_size=50 idx=0 batch_end=0 batch_n=0 batch_no=0
  local q=0 r=0 stop=0 processed_now=0 finish_asking=0 acted_now=0
  local -a accepted=()

  LOUDNESS_DROP_FAILED=0
  (( LOUDNESS_EMPTY_WARN_COUNT > 0 )) || return 0
  (( SCAN_ONLY )) && return 0

  nfiles=${#LOUDNESS_EMPTY_FILES[@]}
  (( nfiles > 0 )) || return 0

  if (( LOUDNESS_DROP_EMPTY_CLI )); then
    loudness_remove_empty_tracks_in_files "${LOUDNESS_EMPTY_FILES[@]}"
    return "$LOUDNESS_DROP_FAILED"
  fi

  if ! loudness_wants_empty_track_file_prompts; then
    echo "NOTE: empty audio tracks were left in place. Re-run with --drop-empty to remove them after a full silence recheck."
    return 0
  fi

  echo
  if [[ -n "$LOUDNESS_BATCH_SIZE" ]] || (( nfiles > 1 )); then
    if ! resolve_batch_size; then
      echo 'ERROR: Invalid batch size.' >&2
      return 1
    fi
  fi
  [[ "$BATCH_SIZE" =~ ^[1-9][0-9]*$ ]] && batch_size=$BATCH_SIZE

  if (( nfiles == 1 )); then
    echo "Empty audio tracks: 1 file. Decide for this file."
  else
    echo "Empty audio tracks: ${nfiles} files. Decide in batches of ${batch_size}."
  fi

  while (( idx < nfiles )); do
    batch_end=$(( idx + batch_size ))
    (( batch_end > nfiles )) && batch_end=$nfiles
    batch_n=$(( batch_end - idx ))
    batch_no=$(( idx / batch_size + 1 ))
    accepted=()
    stop=0
    processed_now=0
    finish_asking=0
    acted_now=0

    if (( nfiles > 1 )); then
      echo
      echo "Batch ${batch_no}: ${batch_n} file(s)"
    fi

    q=$idx
    while (( q < batch_end )); do
      file="${LOUDNESS_EMPTY_FILES[$q]}"
      echo
      if (( batch_n > 1 )); then
        echo "Question $(( q - idx + 1 )) of ${batch_n}"
      fi
      loudness_reprint_saved_file_block "$file"
      loudness_read_drop_empty_file_choice "$file"
      case "$LOUDNESS_EMPTY_CHOICE_ACTION" in
        quit)
          loudness_print_selected 'quit'
          stop=1
          break
          ;;
        leave)
          loudness_print_selected "leave this file as it is"
          q=$((q + 1))
          ;;
        batch)
          loudness_print_selected 'suggestion 1 for this file and the rest of this batch'
          for (( r = q; r < batch_end; r++ )); do
            accepted+=("${LOUDNESS_EMPTY_FILES[$r]}")
          done
          break
          ;;
        finish)
          loudness_print_selected 'process files already answered with suggestion 1, and stop asking'
          if (( ${#accepted[@]} == 0 )); then
            echo "No file in this batch has been answered with suggestion 1 yet."
          else
            loudness_remove_empty_tracks_in_files "${accepted[@]}"
            failed=$LOUDNESS_DROP_FAILED
            processed_now=1
            accepted=()
          fi
          echo "Stopped asking. This file and the files not answered yet were left as they are."
          finish_asking=1
          break
          ;;
        swap)
          loudness_print_selected 'swap the tracks, so track 2 becomes track 1 and the default'
          acted_now=1
          if ! loudness_run_empty_swap_suggestion "$file" swap; then
            failed=1
          fi
          q=$((q + 1))
          ;;
        default)
          loudness_print_selected "leave the order and mark audio track ${LOUDNESS_EMPTY_CHOICE_DEFAULT_N} as the default"
          acted_now=1
          if ! loudness_run_empty_swap_suggestion "$file" default "$LOUDNESS_EMPTY_CHOICE_DEFAULT_N"; then
            failed=1
          fi
          q=$((q + 1))
          ;;
        *)
          loudness_print_selected 'suggestion 1 (recheck and remove empty audio from this file)'
          accepted+=("$file")
          q=$((q + 1))
          ;;
      esac
    done

    if (( ${#accepted[@]} > 0 )); then
      loudness_remove_empty_tracks_in_files "${accepted[@]}"
      failed=$LOUDNESS_DROP_FAILED
    elif (( ! stop && ! processed_now && ! finish_asking && ! acted_now )); then
      echo
      echo "No empty audio selected in this batch."
    fi

    if (( stop )); then
      LOUDNESS_STOPPED_BY_USER=yes
      return_code=0
      exit 0
    fi
    if (( finish_asking )); then
      break
    fi
    idx=$batch_end
  done

  return "$failed"
}

scan_media_files_with_report() {
  local file scan_start=$SECONDS

  ROW_FILE=()
  ROW_MAX=()
  ROW_MEAN=()
  ROW_STATUS=()
  LOUDNESS_EMPTY_WARN_COUNT=0
  LOUDNESS_NODATA_WARN_COUNT=0
  loudness_clear_saved_file_blocks
  if (( ${#LOUDNESS_TRACK_NORM[@]} > 0 )); then
    local norm_key
    for norm_key in "${!LOUDNESS_TRACK_NORM[@]}"; do
      unset 'LOUDNESS_TRACK_NORM[$norm_key]'
      unset 'LOUDNESS_TRACK_NORM_MAX[$norm_key]'
      unset 'LOUDNESS_TRACK_NORM_MEAN[$norm_key]'
      unset 'LOUDNESS_TRACK_NORM_STATUS[$norm_key]'
      unset 'LOUDNESS_TRACK_NORM_ORD[$norm_key]'
    done
  fi
  if (( ${#LOUDNESS_EMPTY_TRACKS[@]} > 0 )); then
    local empty_key
    for empty_key in "${!LOUDNESS_EMPTY_TRACKS[@]}"; do
      unset 'LOUDNESS_EMPTY_TRACKS[$empty_key]'
    done
  fi
  LOUDNESS_EMPTY_NTRACKS=()
  LOUDNESS_EMPTY_SWAP=()
  LOUDNESS_EMPTY_DEFAULT_N=()
  LOUDNESS_EMPTY_DEFAULT_ORD=()
  NORMALIZE_FILES=()
  NORMALIZE_MAX=()
  NORMALIZE_MEAN=()
  NORMALIZE_STATUS=()

  init_report_column_widths
  print_report_table_header
  LOUDNESS_SCAN_RAN=1

  if loudness_boxes_available; then
    LOUDNESS_USE_BOXES=1
  else
    LOUDNESS_USE_BOXES=0
  fi

  for file in "${MEDIA_FILES[@]}"; do
    LOUDNESS_BLOCK_LINES=()
    LOUDNESS_BLOCK_EXTRA=0
    scan_one_media_file "$file"
    if [[ -n "${LOUDNESS_EMPTY_TRACKS[$file]:-}" ]]; then
      loudness_save_file_block "$file"
      LOUDNESS_EMPTY_FILES+=("$file")
    fi
    loudness_flush_file_block
  done

  LOUDNESS_SCAN_PROC_SEC=$(( SECONDS - scan_start ))
  print_scan_summary
}

prompt_startup_interactive() {
  echo "Files to scan: $(loudness_media_files_scan_summary)"
  if (( PRINT_CLI_ONLY )); then
    loudness_read_yn_key 'Include loudness scan in the built command? [Y/n/q]: ' Y
  else
    loudness_read_yn_key 'Proceed with loudness scan? [Y/n/q]: ' Y
  fi
  case "${REPLY^^}" in
    Q) loudness_quit_now ;;
    N)
      if (( PRINT_CLI_ONLY )); then
        loudness_print_selected 'no (omit scan from built command)'
        echo 'No command built (scan step declined).'
      else
        loudness_print_selected 'no (skip scan)'
        echo 'Scan skipped.'
      fi
      return_code=0
      exit 0
      ;;
    *)
      if (( PRINT_CLI_ONLY )); then
        loudness_print_selected 'yes (include scan in built command)'
      else
        loudness_print_selected 'yes (run scan)'
      fi
      ;;
  esac
}

prompt_offer_normalize_after_scan() {
  local n_normal n_too_quiet n_perfect

  n_normal="$(count_scan_status NORMAL)"
  n_too_quiet="$(count_scan_status TOO_QUIET)"
  n_perfect="$(count_scan_perfect_files)"
  local extra_file extra_status
  for extra_file in "${!LOUDNESS_TRACK_NORM[@]}"; do
    extra_status="${LOUDNESS_TRACK_NORM_STATUS[$extra_file]}"
    case "$extra_status" in
      TOO_QUIET) (( ++n_too_quiet )) || true ;;
      NORMAL) (( ++n_normal )) || true ;;
    esac
  done

  echo
  if (( n_normal + n_too_quiet > 0 )); then
    if (( PRINT_CLI_ONLY )); then
      if (( n_too_quiet > 0 && n_normal > 0 )); then
        loudness_read_yn_key 'If scan finds NORMAL or TOO QUIET files, include loudnorm in the built command? [Y/n/q]: ' Y
      elif (( n_too_quiet > 0 )); then
        loudness_read_yn_key 'If scan finds TOO QUIET files, include loudnorm in the built command? [Y/n/q]: ' Y
      else
        loudness_read_yn_key 'If scan finds NORMAL files, include loudnorm in the built command? [Y/n/q]: ' Y
      fi
    elif (( n_too_quiet > 0 && n_normal > 0 )); then
      loudness_read_yn_key "${n_normal} NORMAL and ${n_too_quiet} TOO QUIET file(s) above — proceed with loudnorm? [Y/n/q]: " Y
    elif (( n_too_quiet > 0 )); then
      loudness_read_yn_key "${n_too_quiet} TOO QUIET file(s) above — proceed with loudnorm? [Y/n/q]: " Y
    else
      loudness_read_yn_key "${n_normal} NORMAL file(s) above — proceed with loudnorm? [Y/n/q]: " Y
    fi
  elif (( n_perfect > 0 )); then
    if (( PRINT_CLI_ONLY )); then
      loudness_read_yn_key 'If all scanned files are PERFECT, still include loudnorm in the built command? [y/N/q]: ' N
    else
      loudness_read_yn_key "All ${n_perfect} scanned file(s) are PERFECT — normalize anyway? [y/N/q]: " N
    fi
  else
    if (( PRINT_CLI_ONLY )); then
      loudness_read_yn_key 'Include loudnorm in the built command when eligible files are found? [Y/n/q]: ' Y
    else
      loudness_read_yn_key 'No NORMAL or TOO QUIET files in the scan — open loudnorm wizard anyway? [Y/n/q]: ' Y
    fi
  fi
  case "${REPLY^^}" in
    Q) loudness_quit_now ;;
    N) LOUDNESS_OFFER_NORMALIZE=0 ;;
    Y) LOUDNESS_OFFER_NORMALIZE=1 ;;
    *)
      if (( n_normal + n_too_quiet > 0 )); then
        LOUDNESS_OFFER_NORMALIZE=1
      else
        LOUDNESS_OFFER_NORMALIZE=0
      fi
      ;;
  esac
  if (( LOUDNESS_OFFER_NORMALIZE )); then
    loudness_print_selected 'yes (open loudnorm wizard)'
  else
    loudness_print_selected 'no (skip normalize)'
  fi
  cli_equiv_note "Offer normalize after scan: $(( LOUDNESS_OFFER_NORMALIZE ))"
}

prompt_normalize_mode() {
  local n="${#NORMALIZE_FILES[@]}" n_perfect n_media="${#MEDIA_FILES[@]}"

  n_perfect="$(count_scan_perfect_files)"
  if (( PRINT_CLI_ONLY )); then
    echo "${n_media} media file(s) in directory (levels not measured in --print-cli-only)."
  elif (( n > 0 )); then
    echo "${n} file(s) queued for normalization ($(loudness_classes_label))."
  elif (( n_perfect > 0 && LOUDNESS_CLASS_PERFECT )); then
    echo "No files in selected classes; ${n_perfect} PERFECT file(s) match class filter."
  elif (( n_perfect > 0 )); then
    echo "No files in selected classes; ${n_perfect} PERFECT file(s) — add p to classes or use YouTube mode."
  else
    echo "No files available for normalization with selected classes."
  fi
  loudness_print_question 'Normalization mode?'
  loudness_init_colors
  loudness_arrow_menu y \
    "s|Standard loudnorm" \
    "y|YouTube-style loudnorm (I=-16:TP=-1.0:LRA=11) (default)" \
    "n|Skip normalization" \
    "q|Quit"
  case "$(loudness_choice "$REPLY")" in
    q) loudness_quit_now ;;
    s) NORMALIZE_MODE=standard ;;
    n) NORMALIZE_MODE=none ;;
    *) NORMALIZE_MODE=youtube ;;
  esac
  case "$NORMALIZE_MODE" in
    standard) loudness_print_selected 'standard loudnorm' ;;
    youtube)  loudness_print_selected 'youtube-style loudnorm' ;;
    *)        loudness_print_selected 'skip normalization' ;;
  esac
  if (( PRINT_CLI_ONLY )); then
    if [[ "$NORMALIZE_MODE" == none ]]; then
      cli_equiv_note 'CLI: scan only (omit -n or use -n none)'
    else
      cli_equiv_note "CLI: -n ${NORMALIZE_MODE}"
    fi
  fi
}

prompt_youtube_include_perfect() {
  local n_perfect

  (( LOUDNESS_CLASS_PERFECT )) && return 0

  n_perfect="$(count_scan_perfect_files)"
  (( n_perfect == 0 )) && return 0

  echo "YouTube-style loudnorm targets -16 LUFS. ${n_perfect} file(s) are PERFECT"
  echo "(peak already near maximum; normalization may reduce dynamic range)."
  loudness_read_yn_key 'Include PERFECT files in YouTube normalize? [y/N/q]: ' N
  case "${REPLY^^}" in
    Q) loudness_quit_now ;;
    N) LOUDNESS_INCLUDE_PERFECT=0 ;;
    *)
      LOUDNESS_INCLUDE_PERFECT=1
      LOUDNESS_CLASS_PERFECT=1
      loudness_rebuild_normalize_queue_from_scan
      ;;
  esac
  if (( LOUDNESS_INCLUDE_PERFECT )); then
    loudness_print_selected 'yes (include PERFECT)'
    cli_equiv_note 'CLI: --include-perfect'
  else
    loudness_print_selected 'no (leave PERFECT out)'
  fi
}

prompt_save_original_aside() {
  echo "Backup pattern: <filename>.<ext>.original-backup.<ext> (original is moved, not copied)."
  echo "A temporary backup is always made while a file is normalized."
  loudness_read_yn_key 'Keep the originals as *.original-backup.<ext> after normalizing? [Y/n/q]: ' Y
  case "${REPLY^^}" in
    Q) loudness_quit_now ;;
    N) LOUDNESS_SAVE_ORIGINAL=0 ;;
    *) LOUDNESS_SAVE_ORIGINAL=1 ;;
  esac
  LOUDNESS_SAVE_ORIGINAL_ASKED=1
  if (( LOUDNESS_SAVE_ORIGINAL )); then
    loudness_print_selected 'yes (*.original-backup.<ext>)'
    cli_equiv_note 'CLI: --save-original'
  else
    loudness_print_selected 'no (temporary backup is removed after the result is accepted)'
  fi
}

normalize_skip_file_prompt() {
  local file="$1" status="${2:-}" mean_db="${3:-}"
  if (( AUTO_YES )) && ! loudness_skip_normalize_for_low_mean "$status" "$mean_db"; then
    return 0
  fi
  [[ -n "$NORMALIZE_DIR" && "$(dirname -- "$file")" == "$NORMALIZE_DIR" ]] && return 0
  return 1
}

batch_prompt_finish_skip_idx() {
  local idx="$1" batch_size_now="$2" batch_count="$3"
  echo $(( idx + batch_size_now - batch_count ))
}

loudness_print_batch_prompt_summary() {
  local batch_pos="$1" batch_size_now="$2" overall_pos="$3" total_files="$4"
  local still_after="$5" batch_yes="$6" batch_no="$7"
  local undecided=$(( batch_size_now - batch_yes - batch_no ))
  local label_w=33 num_w=4

  printf 'PROMPTING: batch file %s/%s (overall %s/%s)\n' \
    "$batch_pos" "$batch_size_now" "$overall_pos" "$total_files"
  printf '%-*s %*s\n' "$label_w" 'LEFT TO ASK AFTER THIS:' "$num_w" "$still_after"
  printf '%-*s %*s\n' "$label_w" 'WILL BE NORMALIZED IN THIS BATCH:' "$num_w" "$batch_yes"
  printf '%-*s %*s\n' "$label_w" 'WILL BE SKIPPED IN THIS BATCH:' "$num_w" "$batch_no"
  printf '%-*s %*s\n' "$label_w" 'ANSWERS STILL MISSING:' "$num_w" "$undecided"
}

loudness_read_normalize_batch_choice() {
  local file="$1" status="$2" max_db="$3" mean_db="${4:-}"
  local default='n' max_disp mean_disp dir

  if ! loudness_normalize_prompt_default_no "$status"; then
    default='y'
  fi
  max_disp="$(format_db_display_value "$max_db")"
  mean_disp="$(format_db_display_value "$mean_db")"
  dir="$(dirname -- "$file")"

  loudness_print_question "Normalize: ${file}?"
  echo "  (${status}, max ${max_disp}, mean ${mean_disp})"
  if [[ "$status" == NO_PROCESS ]]; then
    echo "  NO_PROCESS (mean ${mean_disp} below ${LOUDNESS_MEAN_SKIP_DB} dB) — default [N] (CLI: --force with -y to include)."
  fi
  loudness_init_colors
  if [[ "$default" == y ]]; then
    loudness_arrow_menu y \
      "y|Yes normalize (default)" \
      "n|No" \
      "d|Yes, and rest of directory (${dir}/) without further prompts" \
      "a|Yes for all remaining in this batch" \
      "f|Finish batch now (normalize selected only; stop asking for rest of batch)" \
      "g|Normalize selected; skip all further prompts this run" \
      "q|Quit"
  else
    loudness_arrow_menu n \
      "y|Yes normalize" \
      "n|No (default)" \
      "d|Yes, and rest of directory (${dir}/) without further prompts" \
      "a|Yes for all remaining in this batch" \
      "f|Finish batch now (normalize selected only; stop asking for rest of batch)" \
      "g|Normalize selected; skip all further prompts this run" \
      "q|Quit"
  fi

  LOUDNESS_BATCH_CHOICE_DECISION=""
  LOUDNESS_BATCH_CHOICE_ACTION=""
  case "$(loudness_choice "$REPLY")" in
    q) LOUDNESS_BATCH_CHOICE_ACTION=quit ;;
    y) LOUDNESS_BATCH_CHOICE_DECISION='yes'; LOUDNESS_BATCH_CHOICE_ACTION=decided ;;
    d) LOUDNESS_BATCH_CHOICE_DECISION='yes'; LOUDNESS_BATCH_CHOICE_ACTION=decided_dir ;;
    a) LOUDNESS_BATCH_CHOICE_DECISION='yes'; LOUDNESS_BATCH_CHOICE_ACTION=accept_all ;;
    f) LOUDNESS_BATCH_CHOICE_ACTION=finish_batch ;;
    g) LOUDNESS_BATCH_CHOICE_ACTION=skip_all ;;
    n) LOUDNESS_BATCH_CHOICE_DECISION='no'; LOUDNESS_BATCH_CHOICE_ACTION=decided ;;
    *)
      if [[ "$default" == y ]]; then
        LOUDNESS_BATCH_CHOICE_DECISION='yes'
      else
        LOUDNESS_BATCH_CHOICE_DECISION='no'
      fi
      LOUDNESS_BATCH_CHOICE_ACTION=decided
      ;;
  esac

  case "$LOUDNESS_BATCH_CHOICE_ACTION" in
    quit)
      loudness_print_selected 'quit'
      ;;
    decided)
      if [[ "$LOUDNESS_BATCH_CHOICE_DECISION" == yes ]]; then
        loudness_print_selected "yes — normalize ${file}"
      else
        loudness_print_selected "no — skip ${file}"
      fi
      ;;
    decided_dir)
      loudness_print_selected "yes + rest of directory $(dirname -- "$file")/"
      ;;
    accept_all)
      loudness_print_selected 'yes for all remaining in this batch'
      ;;
    finish_batch)
      loudness_print_selected 'finish batch now (normalize already-selected only)'
      ;;
    skip_all)
      loudness_print_selected 'normalize selected; skip all further prompts'
      ;;
  esac
}

prompt_batch_size_interactive() {
  local input=""

  loudness_print_question 'Batch size for per-file prompts?'
  echo '  Default: 50 (ask about N files, then apply the selected files before the next batch)'
  echo '  [q/e] Quit'
  loudness_printf_prompt '%s Batch size [50]: ' "$(loudness_prompt_ts)"
  loudness_prompt_wait_begin
  if loudness_read_line_timed input; then
    :
  else
    input=""
  fi
  loudness_prompt_wait_end
  input="${input%$'\r'}"
  if loudness_line_input_is_quit "$input"; then
    loudness_quit_now
  fi
  if [[ -z "$input" ]]; then
    BATCH_SIZE=50
  elif [[ "$input" =~ ^[1-9][0-9]*$ ]]; then
    BATCH_SIZE="$input"
  else
    echo 'Invalid batch size. Using default: 50'
    BATCH_SIZE=50
  fi
  LOUDNESS_BATCH_SIZE="$BATCH_SIZE"
  loudness_print_selected "batch size ${BATCH_SIZE}"
  cli_equiv_note "CLI: --batch-size ${BATCH_SIZE}"
}

resolve_batch_size() {
  if [[ -n "$LOUDNESS_BATCH_SIZE" ]]; then
    case "$LOUDNESS_BATCH_SIZE" in
      *[!0-9]*|'')
        echo "Invalid LOUDNESS_BATCH_SIZE / --batch-size: ${LOUDNESS_BATCH_SIZE}" >&2
        return 1
        ;;
      0*)
        echo "Invalid LOUDNESS_BATCH_SIZE / --batch-size: ${LOUDNESS_BATCH_SIZE}" >&2
        return 1
        ;;
      *)
        BATCH_SIZE="$LOUDNESS_BATCH_SIZE"
        ;;
    esac
    return 0
  fi
  prompt_batch_size_interactive
  return 0
}

normalize_record_cli_batch_selection() {
  local file="$1" decision="$2"

  [[ "$decision" == yes ]] || return 0
  cli_record_selected_file "$file"
}

print_normalize_file_start() {
  local file="$1"
  printf 'Normalizing:\n'
  printf '%s ...\n' "$file"
}

loudness_rollback_stamp_from_session() {
  local ts d t
  ts="${LOUDNESS_SESSION_START_EPOCH:-}"
  [[ -n "$ts" ]] || ts="$(date '+%Y.%m.%d %H:%M:%S')"
  d="${ts%% *}"
  t="${ts#* }"
  d="${d//./}"
  t="${t//:/}"
  printf '%s.%s' "$d" "$t"
}

loudness_rollback_ensure_script() {
  local stamp di
  [[ -n "$LOUDNESS_ROLLBACK_PATH" && -f "$LOUDNESS_ROLLBACK_PATH" ]] && return 0
  stamp="$(loudness_rollback_stamp_from_session)"
  dir="$LOUDNESS_INVOCATION_CWD"
  LOUDNESS_ROLLBACK_PATH="${dir}/audio-pgm-loudness-rollback-${stamp}.sh"
  if [[ -e "$LOUDNESS_ROLLBACK_PATH" ]]; then
    LOUDNESS_ROLLBACK_PATH="${dir}/audio-pgm-loudness-rollback-${stamp}.$$.sh"
  fi
  {
    printf '%s\n' '#!/bin/bash'
    printf '%s\n' '# audio-pgm-loudness rollback'
    printf '# Run started: %s\n' "${LOUDNESS_SESSION_START_EPOCH:-unknown}"
    printf '# Start directory: %s\n' "$dir"
    printf '%s\n' '# Asks once per file, only when the modified file and the backup are both still there.'
    cat <<'EOF'
set -u

cd "$(dirname -- "$0")" || exit 1

rollback_stamp() {
  date '+%Y%m%d.%H%M%S'
}

rollback_size() {
  stat -c %s -- "$1" 2>/dev/null || stat -f %z -- "$1" 2>/dev/null || printf '%s' ''
}

rollback_mtime() {
  date -r "$1" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || printf '%s' ''
}

rollback_du() {
  du -h -- "$1" 2>/dev/null | awk '{print $1}'
}

revert_entry() {
  local backup="$1" dest="$2" rec_size="$3" rec_mtime="$4"
  local now_size now_mtime reply="" base side stamp c2="" c3=""
  [[ -f "$backup" && -f "$dest" ]] || return 0
  now_size="$(rollback_size "$backup")"
  now_mtime="$(rollback_mtime "$backup")"
  base="$(basename -- "$dest")"
  echo
  printf 'Backup:  %s  (%s, %s)\n' "$backup" "$(rollback_du "$backup")" "${now_mtime:-?}"
  printf 'Current: %s  (%s, %s)  — modified file\n' "$dest" "$(rollback_du "$dest")" "$(rollback_mtime "$dest")"
  if [[ -n "$rec_size" && ( "$now_size" != "$rec_size" || "$now_mtime" != "$rec_mtime" ) ]]; then
    echo 'WARNING: backup size or time changed since this rollback script was written.'
    printf '  recorded: %s bytes, %s\n' "$rec_size" "${rec_mtime:-?}"
    printf '  now:      %s bytes, %s\n' "${now_size:-?}" "${now_mtime:-?}"
  fi
  printf 'Revert the backup to %s?\n' "$base"
  echo '  [y] Yes, put the backup back'
  echo '  [N] No, leave the modified file (default)'
  echo '  [q] Quit'
  reply=""
  if [[ -r /dev/tty ]]; then
    IFS= read -r -n 1 reply </dev/tty || reply=""
    if [[ "$reply" == $'\033' ]]; then
      IFS= read -r -n 1 -t 0.05 c2 </dev/tty || c2=""
      IFS= read -r -n 1 -t 0.05 c3 </dev/tty || c3=""
      case "$c3" in
        A) reply=y ;;
        B) reply=n ;;
        *) reply="" ;;
      esac
    fi
  else
    IFS= read -r -n 1 reply || reply=""
  fi
  reply="${reply%$'\r'}"
  if [[ -z "$reply" || "$reply" == ' ' ]]; then
    reply=n
  fi
  case "${reply,,}" in
    n) ;;
    q)
      echo 'Stopped.'
      exit 0
      ;;
    y)
      stamp="$(rollback_stamp)"
      side="${dest}.replaced-${stamp}"
      if [[ -e "$side" ]]; then
        side="${dest}.replaced-${stamp}.$$"
      fi
      if ! mv -- "$dest" "$side"; then
        echo "ERROR: could not move ${dest} aside." >&2
        return 0
      fi
      if ! mv -- "$backup" "$dest"; then
        echo "ERROR: could not move ${backup} to ${dest}." >&2
        mv -- "$side" "$dest" || echo "ERROR: could not put ${dest} back from ${side}." >&2
        return 0
      fi
      echo "Restored ${dest}"
      echo "Modified file kept as ${side}"
      ;;
  esac
}

EOF
  } > "$LOUDNESS_ROLLBACK_PATH" || return 1
  chmod +x -- "$LOUDNESS_ROLLBACK_PATH" 2>/dev/null || true
  echo "Rollback script: ${LOUDNESS_ROLLBACK_PATH}"
  return 0
}

loudness_rollback_note_success() {
  local dest="$1" backup="$2" size mtime
  [[ -n "$backup" && -f "$backup" && -f "$dest" ]] || return 0
  loudness_rollback_ensure_script || return 0
  if (( LOUDNESS_ROLLBACK_BATCH < 1 )); then
    LOUDNESS_ROLLBACK_BATCH=1
  fi
  if (( LOUDNESS_ROLLBACK_BATCH_WRITTEN != LOUDNESS_ROLLBACK_BATCH )); then
    printf '\n# batch %s\n' "$LOUDNESS_ROLLBACK_BATCH" >> "$LOUDNESS_ROLLBACK_PATH"
    LOUDNESS_ROLLBACK_BATCH_WRITTEN=$LOUDNESS_ROLLBACK_BATCH
  fi
  size="$(stat -c %s -- "$backup" 2>/dev/null || stat -f %z -- "$backup" 2>/dev/null || printf '%s' 0)"
  mtime="$(date -r "$backup" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || printf '%s' unknown)"
  printf 'revert_entry %q %q %q %q\n' "$backup" "$dest" "$size" "$mtime" >> "$LOUDNESS_ROLLBACK_PATH"
  LOUDNESS_ROLLBACK_COUNT=$(( LOUDNESS_ROLLBACK_COUNT + 1 ))
}

# Returns 0 OK, 1 FAILED, 2 skipped (backup conflict), 3 quit requested.
normalize_one_selected_file() {
  local i="$1" filter="$2"
  local file="${NORMALIZE_FILES[$i]}"
  local before_max before_mean after_max after_mean measure_line measure_rc
  local backup src dest prep_rc audio_n norm_start norm_elapsed reverted=0 revert_failed=0 checked=0

  before_max=""
  before_mean=""
  if measure_line="$(get_scan_loudness_for_file "$file")"; then
    read -r before_max before_mean <<<"$measure_line"
  fi

  audio_n="$(count_file_audio_streams "$file")"
  backup=""
  src="$file"
  dest="$file"
  prep_rc=0
  prepare_normalize_with_backup "$file" src backup || prep_rc=$?
  case "$prep_rc" in
    0) ;;
    2) return 2 ;;
    3) return 3 ;;
    *)
      echo "    FAILED: backup step for ${file} (see messages above)."
      loudness_stats_record_norm_result 1
      return 1
      ;;
  esac
  loudness_begin_file_normalize "$dest" "$backup" "$src"
  norm_start=$SECONDS
  print_normalize_file_start "$file"
  if normalize_file_inplace "$src" "$dest" "$filter"; then
    # Keep the backup registered for restoration until the result is checked and accepted.
    norm_elapsed=$(( SECONDS - norm_start ))
    printf '%bOK%b (%s)\n' "$GREEN" "$RESET" "$(loudness_format_elapsed "$norm_elapsed")"
    if (( audio_n > 1 )); then
      if [[ -n "${LOUDNESS_EMPTY_TRACKS[$file]:-}" ]]; then
        echo "    (${audio_n} audio tracks; empty ones left at silence, others loudnorm-filtered)"
      else
        echo "    (${audio_n} audio tracks normalized; other streams copied)"
      fi
    elif [[ -n "${LOUDNESS_EMPTY_TRACKS[$file]:-}" ]]; then
      echo "    (empty audio track left at silence, not loudnorm-filtered)"
    fi
    measure_rc=0
    measure_line="$(measure_loudness "$file" full)" || measure_rc=$?
    if (( measure_rc == 0 )); then
      read -r after_max after_mean <<<"$measure_line"
      print_normalize_before_after "$before_max" "$before_mean" "$after_max" "$after_mean"
      checked=1
      if normalize_result_got_quieter "$backup" "$before_mean" "$after_mean"; then
        if normalize_revert_quieter_result "$dest" "$backup"; then
          reverted=1
        else
          revert_failed=1
        fi
      fi
    else
      echo '    After: could not measure loudness'
      echo '    The result was not checked — restoring the original.'
      if [[ -n "$backup" && -f "$backup" ]]; then
        [[ -f "$dest" ]] && rm -f -- "$dest"
        if restore_original_from_backup "$backup" "$dest"; then
          reverted=1
        else
          revert_failed=1
        fi
      else
        revert_failed=1
      fi
    fi
    norm_elapsed=$(( SECONDS - norm_start ))
    loudness_add_norm_proc_sec "$norm_elapsed"
    if (( revert_failed )); then
      loudness_stats_record_norm_result 1
      echo '    FAILED: the original could not be restored from the backup.' >&2
      loudness_end_file_normalize
      echo
      return 1
    fi
    if (( reverted )); then
      loudness_stats_record_norm_result revert
    else
      if (( checked )) && [[ "$backup" == *loudness-temp-backup* ]]; then
        remove_temporary_backup "$backup"
      fi
      loudness_stats_record_norm_result 0
      if (( LOUDNESS_SAVE_ORIGINAL )) && [[ "$backup" != *loudness-temp-backup* ]]; then
        loudness_rollback_note_success "$dest" "$backup"
      fi
    fi
    loudness_end_file_normalize
    echo
    return 0
  fi
  norm_elapsed=$(( SECONDS - norm_start ))
  loudness_add_norm_proc_sec "$norm_elapsed"
  loudness_stats_record_norm_result 1
  echo "FAILED ($(loudness_format_elapsed "$norm_elapsed") — see ffmpeg errors above)"
  if [[ -n "$backup" && -f "$backup" ]]; then
    if [[ -f "$dest" ]]; then
      rm -f -- "$dest"
    fi
    restore_original_from_backup "$backup" "$dest" || true
  fi
  loudness_end_file_normalize
  return 1
}

# cli_only=1: record CLI_SELECTED_FILES only; cli_only=0: normalize after each batch.
# Returns 0 ok, 2 quit.
normalize_run_batch_prompt_loop() {
  local cli_only="${1:-0}"
  local filter="${2:-}"
  local -n _norm_ok="${3:-_unused_norm_ok}"
  local -n _norm_fail="${4:-_unused_norm_fail}"
  local -n _norm_skip="${5:-_unused_norm_skip}"
  local -n _norm_backup_skip="${6:-_unused_norm_backup_skip}"

  local total idx remaining_total batch_size_now batch_count batch_yes batch_no
  local accept_all_remaining finish_batch_now skip_remaining='no'
  local overall_pos batch_pos still_after selected_total selected_pos selected_left
  local file max_db mean_db status i j rc decision n_no_process=0

  if ! resolve_batch_size; then
    echo 'ERROR: Invalid batch size.' >&2
    return 1
  fi

  total=${#NORMALIZE_FILES[@]}
  idx=0

  if (( total == 0 )); then
    echo 'ERROR: Normalize queue is empty — nothing to normalize.' >&2
    return 1
  fi

  echo "Normalize queue: ${total} file(s)."
  n_no_process="$(loudness_count_queue_no_process_files)"
  if (( n_no_process > 0 )) && [[ -n "$LOUDNESS_MEAN_SKIP_DB" ]]; then
    if (( cli_only )); then
      :
    elif loudness_wants_per_file_prompts; then
      echo "NOTE: ${n_no_process} NO_PROCESS file(s) — per-file default [N] (use --force with -y to normalize all)."
    elif (( ! LOUDNESS_FORCE )); then
      echo "NOTE: ${n_no_process} NO_PROCESS file(s) will be skipped (use --force to include)."
    fi
  fi

  while (( idx < total )); do
    [[ "$skip_remaining" == yes ]] && break

    declare -a batch_indices=()
    declare -a batch_selected=()

    remaining_total=$(( total - idx ))
    batch_size_now=$BATCH_SIZE
    (( remaining_total < batch_size_now )) && batch_size_now=$remaining_total

    batch_count=0
    batch_yes=0
    batch_no=0
    accept_all_remaining='no'
    finish_batch_now='no'

    while (( idx < total && batch_count < batch_size_now )); do
      file="${NORMALIZE_FILES[$idx]}"
      max_db="${NORMALIZE_MAX[$idx]}"
      mean_db="${NORMALIZE_MEAN[$idx]}"
      status="${NORMALIZE_STATUS[$idx]}"

      if [[ "$accept_all_remaining" == yes ]] || normalize_skip_file_prompt "$file" "$status" "$mean_db"; then
        batch_selected+=( 'yes' )
        (( ++batch_yes ))
        batch_indices+=( "$idx" )
        if (( cli_only )); then
          normalize_record_cli_batch_selection "$file" yes
        fi
        (( ++idx ))
        (( ++batch_count ))
        continue
      fi

      overall_pos=$(( idx + 1 ))
      batch_pos=$(( batch_count + 1 ))
      still_after=$(( total - overall_pos ))

      loudness_print_batch_prompt_summary \
        "$batch_pos" "$batch_size_now" "$overall_pos" "$total" "$still_after" \
        "$batch_yes" "$batch_no"
      loudness_read_normalize_batch_choice "$file" "$status" "$max_db" "$mean_db"

      case "$LOUDNESS_BATCH_CHOICE_ACTION" in
        quit)
          LOUDNESS_STOPPED_BY_USER=yes
          return 2
          ;;
        finish_batch)
          finish_batch_now='yes'
          break
          ;;
        skip_all)
          skip_remaining='yes'
          finish_batch_now='yes'
          break
          ;;
        accept_all)
          batch_selected+=( 'yes' )
          (( ++batch_yes ))
          accept_all_remaining='yes'
          batch_indices+=( "$idx" )
          if (( cli_only )); then
            normalize_record_cli_batch_selection "$file" yes
          fi
          (( ++idx ))
          (( ++batch_count ))
          continue
          ;;
        decided_dir)
          NORMALIZE_DIR="$(dirname -- "$file")"
          batch_selected+=( 'yes' )
          (( ++batch_yes ))
          if (( cli_only )); then
            CLI_BUILD_NOTES+=( "[D] used in $(dirname -- "$file")/ — no single CLI flag; use -y or list files" )
            normalize_record_cli_batch_selection "$file" yes
          fi
          ;;
        decided)
          if [[ "$LOUDNESS_BATCH_CHOICE_DECISION" == yes ]]; then
            batch_selected+=( 'yes' )
            (( ++batch_yes ))
            if (( cli_only )); then
              normalize_record_cli_batch_selection "$file" yes
            fi
          else
            batch_selected+=( 'no' )
            (( ++batch_no ))
            if (( cli_only )); then
              CLI_BUILD_ALL_YES=0
            fi
          fi
          ;;
      esac

      batch_indices+=( "$idx" )
      (( ++idx ))
      (( ++batch_count ))
    done

    if (( ${#batch_indices[@]} > 0 )); then
      selected_total=0
      for decision in "${batch_selected[@]}"; do
        [[ "$decision" == yes ]] && (( ++selected_total ))
      done

      if (( selected_total > 0 )); then
        if (( ! cli_only )); then
          LOUDNESS_ROLLBACK_BATCH=$(( LOUDNESS_ROLLBACK_BATCH + 1 ))
          selected_pos=0
          for j in "${!batch_indices[@]}"; do
            [[ "${batch_selected[$j]}" == yes ]] || continue
            (( ++selected_pos ))
            selected_left=$(( selected_total - selected_pos ))
            echo
            printf '%s NORMALIZING: selected file %s/%s in current batch (%s left in batch)\n' \
              "$(loudness_prompt_ts)" \
              "$selected_pos" "$selected_total" "$selected_left"
            rc=0
            normalize_one_selected_file "${batch_indices[$j]}" "$filter" || rc=$?
            case "$rc" in
              2) (( ++_norm_backup_skip )); loudness_stats_record_norm_result 2 ;;
              3) LOUDNESS_STOPPED_BY_USER=yes; return 2 ;;
            esac
          done
        fi
      elif [[ "$finish_batch_now" == yes ]]; then
        echo 'No files selected for normalization in this batch.'
      fi
    fi

    if [[ "$finish_batch_now" == yes ]]; then
      idx=$(batch_prompt_finish_skip_idx "$idx" "$batch_size_now" "$batch_count")
    fi

    if (( ! cli_only )); then
      _norm_skip=$(( _norm_skip + batch_no ))
      if [[ "$finish_batch_now" == yes ]]; then
        _norm_skip=$(( _norm_skip + batch_size_now - batch_count ))
      fi
    elif [[ "$finish_batch_now" == yes || "$skip_remaining" == yes ]]; then
      CLI_BUILD_ALL_YES=0
    fi

    if [[ "$skip_remaining" == yes || "$finish_batch_now" == yes ]]; then
      if (( ! cli_only )); then
        _norm_skip=$(( _norm_skip + total - idx ))
      fi
      break
    fi
  done

  return 0
}

normalize_candidate_files() {
  local filter norm_ok=0 norm_fail=0 norm_skip=0 norm_backup_skip=0 rc=0

  LOUDNESS_NORMALIZE_RAN=1
  NORMALIZE_DIR=""

  filter="$(loudnorm_filter_for_mode "$NORMALIZE_MODE")" || {
    echo "ERROR: unknown normalize mode: ${NORMALIZE_MODE}" >&2
    return 1
  }

  echo "Normalization mode: ${NORMALIZE_MODE} (${filter})"
  echo "All audio tracks are loudnorm-filtered; video, subtitles, and other streams are copied."
  echo "GoPro MP4: pass1 loudnorm; pass2 MET; moov trak swap restores TCD/MET order."
  if (( LOUDNESS_SAVE_ORIGINAL )); then
    echo "Originals are moved to *.original-backup.<ext> before each file is normalized, and kept afterwards."
  else
    echo "Each original is moved to a temporary backup before it is normalized."
    echo "The temporary backup is removed after the result has been checked and accepted."
  fi
  echo "Timestamps on the normalized file are preserved."

  if ! loudness_wants_per_file_prompts; then
    local i file mean_db status prep_rc
    LOUDNESS_ROLLBACK_BATCH=1
    for i in "${!NORMALIZE_FILES[@]}"; do
      file="${NORMALIZE_FILES[$i]}"
      mean_db="${NORMALIZE_MEAN[$i]}"
      status="${NORMALIZE_STATUS[$i]}"
      if ! normalize_skip_file_prompt "$file" "$status" "$mean_db"; then
        if [[ "$status" == NO_PROCESS ]]; then
          echo "    SKIP: NO_PROCESS (mean below ${LOUDNESS_MEAN_SKIP_DB} dB; use --force): ${file}"
        fi
        (( ++norm_skip ))
        loudness_stats_record_norm_result skip
        continue
      fi
      rc=0
      normalize_one_selected_file "$i" "$filter" || rc=$?
      case "$rc" in
        2) (( ++norm_backup_skip )); loudness_stats_record_norm_result 2 ;;
        3) LOUDNESS_STOPPED_BY_USER=yes; LOUDNESS_STATS_NORM_SKIP=$norm_skip; return 2 ;;
      esac
    done
    LOUDNESS_STATS_NORM_SKIP=$norm_skip
  else
    echo 'Per-file prompts run in batches (like ffmpeg-voice.sh): ask about each file,'
    echo 'then normalize selected files before the next batch.'
    echo '  Default: [Y] for NORMAL/TOO QUIET, [N] for PERFECT or NO_PROCESS.'
    echo '  [d] rest of directory, [a] all remaining in batch,'
    echo '  [f] finish batch, [g] skip all further prompts, [q] quit.'
    normalize_run_batch_prompt_loop 0 "$filter" norm_ok norm_fail norm_skip norm_backup_skip || rc=$?
    if (( rc == 2 )); then
      LOUDNESS_STOPPED_BY_USER=yes
      LOUDNESS_STATS_NORM_SKIP=$norm_skip
      return 2
    fi
    if (( rc != 0 )); then
      return 1
    fi
    LOUDNESS_STATS_NORM_SKIP=$norm_skip
  fi

  echo
  printf 'Normalization: %s\n' "$(loudness_norm_result_line)"
  if (( LOUDNESS_STATS_NORM_REVERT > 0 )); then
    echo 'Reverted files were left unchanged (normalizing made them quieter).'
  fi
  if (( LOUDNESS_STATS_NORM_FAIL > 0 )); then
    echo 'Check FAILED entries above for ffmpeg errors or backup problems.'
  fi
  if [[ -n "$LOUDNESS_ROLLBACK_PATH" && -f "$LOUDNESS_ROLLBACK_PATH" ]]; then
    echo "Rollback script: ${LOUDNESS_ROLLBACK_PATH} (${LOUDNESS_ROLLBACK_COUNT} file(s))"
  fi
  (( LOUDNESS_STATS_NORM_FAIL > 0 )) && return 1
  return 0
}

LOUDNESS_OFFER_NORMALIZE=1

if (( SCAN_ONLY )) && { (( LOUDNESS_CLASSES_CLI )) || [[ -n "$LOUDNESS_CLASSES" ]]; }; then
  echo 'NOTE: --scan-only ignores --classes / LOUDNESS_CLASSES (full scan table only).' >&2
fi

if (( LOUDNESS_CLASSES_CLI )) || [[ -n "$LOUDNESS_CLASSES" ]]; then
  loudness_parse_classes_spec "$LOUDNESS_CLASSES" || exit 1
  LOUDNESS_CLASSES_RESOLVED=1
fi
if (( LOUDNESS_INCLUDE_PERFECT )); then
  LOUDNESS_CLASS_PERFECT=1
fi

if (( PRINT_CLI_ONLY )) && ! loudness_is_interactive; then
  echo 'ERROR: --print-cli-only requires an interactive terminal.' >&2
  return_code=1
  exit 1
fi

loudness_window_title_apply

loudness_finalize_mean_skip_db || exit 1

loudness_resolve_use_colors

if ! loudness_classify_cli_operands; then
  return_code=1
  exit 1
fi
loudness_resolve_exclude_from_env

if loudness_operands_need_scope; then
  if loudness_wants_wizard_prompts && (( ! LOUDNESS_SCAN_SCOPE_CLI )); then
    prompt_scan_scope
  fi
  if [[ -z "$LOUDNESS_SCAN_SCOPE" ]]; then
    LOUDNESS_SCAN_SCOPE=current
  fi
  if ! normalize_loudness_scan_scope; then
    return_code=1
    exit 1
  fi
fi

MEDIA_FILES=()
if ! collect_media_files; then
  return_code=1
  exit 1
fi

LOUDNESS_MATCHED_BEFORE_EXCLUDE=${#MEDIA_FILES[@]}

if (( LOUDNESS_SKIPPED_NONMEDIA > 0 )); then
  echo "NOTE: skipped ${LOUDNESS_SKIPPED_NONMEDIA} non-media file(s) (supported extensions only)."
fi
if (( LOUDNESS_SKIPPED_ORIGINAL_BACKUP > 0 )); then
  echo "NOTE: skipped ${LOUDNESS_SKIPPED_ORIGINAL_BACKUP} original-backup file(s)."
fi

if (( ${#LOUDNESS_EXCLUDE_MASKS[@]} > 0 )); then
  loudness_apply_exclude_masks
fi

if loudness_wants_wizard_prompts && (( ! LOUDNESS_EXCLUDE_CLI )) && (( ! LOUDNESS_EXCLUDE_FROM_ENV )) && (( ${#CLI_MASK_OPERANDS[@]} == 0 )); then
  prompt_exclude_interactive
fi

if (( ${#MEDIA_FILES[@]} == 0 )); then
  loudness_print_no_media_message
  return_code=0
  exit 0
fi

if loudness_wants_wizard_prompts && (( ! PRINT_CLI_ONLY )); then
  prompt_startup_interactive
fi

if (( ! PRINT_CLI_ONLY )); then
  resolve_scan_percent_settings || exit 1
  # Print after the wizard so prompted answers show as "selected", not as defaults.
  # --print-cli-only has its own equivalent-command section at the end of the session.
  loudness_print_run_settings
fi

if (( ${#CLI_FILES[@]} > 0 )); then
  loudness_record_session_start
  echo "Audio loudness scan: $(pwd) (${#MEDIA_FILES[@]} file(s) from the command line)"
else
  loudness_record_session_start
  echo "Audio loudness scan: $(pwd) ($(loudness_scan_scope_label))"
fi
echo "Classification (max_volume peak):"
print_loudness_class_legend
echo "Tool: ffmpeg volumedetect (-vn for video files; each audio track when a file has more than one)"
if (( ! PRINT_CLI_ONLY )); then
  print_loudness_scan_sample_info
fi
print_ffmpeg_tool_info

if (( PRINT_CLI_ONLY )); then
  run_print_cli_only_session
fi

if ! loudness_wants_wizard_prompts; then
  echo "Files to scan: $(loudness_media_files_scan_summary)"
fi

scan_rc=0
scan_media_files_with_report || scan_rc=$?

if (( scan_rc == 1 )); then
  echo 'Scan reported error(s); normalization skipped.' >&2
  return_code=1
  exit 1
fi

if (( SCAN_ONLY )); then
  return_code=0
  exit 0
fi

loudness_offer_drop_empty_tracks || true

if loudness_wants_wizard_prompts; then
  prompt_offer_normalize_after_scan
fi

if (( ! LOUDNESS_OFFER_NORMALIZE )); then
  if (( scan_rc >= 2 )); then
    return_code=1
    exit 1
  fi
  return_code=0
  exit 0
fi

loudness_apply_classes_after_scan

if (( ${#NORMALIZE_FILES[@]} == 0 )); then
  return_code=0
  exit 0
fi

if [[ -z "$NORMALIZE_MODE" ]]; then
  if loudness_wants_wizard_prompts && (( LOUDNESS_OFFER_NORMALIZE )); then
    prompt_normalize_mode
  else
    NORMALIZE_MODE=none
  fi
fi

if [[ "$NORMALIZE_MODE" == none || -z "$NORMALIZE_MODE" ]]; then
  return_code=1
  exit 1
fi

loudness_filter_queue_for_standard_mode

if (( ${#NORMALIZE_FILES[@]} == 0 )); then
  echo 'No files remain in the normalize queue after applying mode and class filters.'
  return_code=0
  exit 0
fi

maybe_include_perfect_for_youtube

loudness_filter_queue_for_standard_mode

if (( ${#NORMALIZE_FILES[@]} == 0 )); then
  echo "No files queued for normalization."
  return_code=0
  exit 0
fi

sort_normalize_files_queue

if (( ${#NORMALIZE_FILES[@]} == 0 )); then
  echo 'ERROR: Normalize queue is empty after sorting — cannot continue.' >&2
  return_code=1
  exit 1
fi

if (( ! LOUDNESS_SAVE_ORIGINAL && ! LOUDNESS_SAVE_ORIGINAL_CLI && ! LOUDNESS_SAVE_ORIGINAL_ASKED )) && loudness_wants_wizard_prompts; then
  prompt_save_original_aside
fi

if ! loudness_confirm_normalize_disk_space; then
  echo 'Normalization cancelled (disk space check).' >&2
  return_code=1
  exit 1
fi

if normalize_candidate_files; then
  return_code=0
else
  norm_rc=$?
  if (( norm_rc == 2 )); then
    return_code=130
  else
    return_code=1
  fi
fi

exit "${return_code:-0}"

#!/bin/bash
# v. 20261219.213535 - Panasonic HC-X1600: keep the 20 GB rule when filename or any model tag says HC-X1600
# v. 20261219.205900 - GoPro clips stay on chapter and size-split paths; a small gap alone does not merge short files
# v. 20261219.205337 - Panasonic HC-X1600 metadata: offer merge only when the earlier file is over 20 GB and the gap is within ±1 s
# v. 20261219.200112 - ask to install mp4_merge when it is missing, even if ffmpeg can merge time-chain groups
# v. 20261219.193833 - user-facing time-chain / gap-review labels instead of Contour chain and suspect
# v. 20261211.100607 - progress while checking orphan merges and building the 70mai journey table after the plan
# v. 20261211.095704 - 70mai: offer delete of leftover NO*/EV* under existing merges; do not chain when end→start hole ≥5s
# v. 20261204.075500 - Panasonic HC-X camcorder clips (…_Panasonic_HC-X….MP4): suggest merging only when the gap to the adjacent clip is between -1 s and +1 s (inclusive)
# v. 20261204.075100 - Panasonic HC-X handheld: detect by exiftool metadata (Device Manufacturer Panasonic, Device Model Name HC-X…) as well as filename; gap rule and "Panasonic HC-X…" label use it
# v. 20261204.074900 - time-chain merges: metadata label is the rename label (e.g. Panasonic HC-X1600), not always Contour+2 Camera; remux message says Time-chain group
# v. 20261204.074315 - Panasonic HC-X camcorder clips (…_Panasonic_HC-X….MP4): suggest merging only when the gap to the adjacent clip is exactly +1 s or -1 s
# v. 20261202.201606 - join/seam picker: single-key shortcuts (n, q, s, c, a) act immediately on a TTY without waiting for Enter
# v. 20261202.200252 - 70mai GPX: wrap long "Reading GPS logs", "GPS / tracks dir", and "GPS: wrote" lines cleanly across multiple lines when exceeding terminal width
# v. 20261202.194846 - 70mai GPX: compute tz_corr for the journey's actual date (fixes 1h DST mismatch on winter clips) and prefer journey-local clock bias
# v. 20261202.103354 - merge boundaries & seam summary: align min and s (and h) in fixed columns for readability
# v. 20261202.103058 - 70mai GPX: clearly show GPS/tracks search directory (with all subdirs and source) in run settings, group plan, missing-GPX offer, and GPX creation
# v. 20261202.102733 - join/seam preview: select which join(s) to view + highlight 70mai EV* event clips in yellow with explanation
# v. 20261201.214200 - 70mai: dual-hole join uses 2 s (not 60 s align); standalone list marks when next is already in a merge group
# v. 20261201.213030 - chapter plan: drop the triple per-file "Chapter plan" counter; 70mai grouping uses its own phase
# v. 20261201.212425 - 70mai: split a journey only when front and back both have a hole near the same time
# v. 20261201.212256 - 70mai: a short clip with a real hole (≥8 s) starts a new journey; front/back pairs list by start time
# v. 20261201.210724 - pre-merge join preview: [a] skip remaining joins, [s] never play join previews for the rest of this run
# v. 20261201.193451 - run summary: gap legend prints as four short lines (not one long line)
# v. 20261201.193108 - chapter plan: i/n progress while scanning files and building 70mai journeys
# v. 20261201.192917 - 70mai journey table: Duration uses the same fixed d h m s columns as Gap to next journey
# v. 20261201.192233 - 70mai GPX: GPS log scan uses the same i/n progress counter as clip start times
# v. 20261201.192025 - 70mai GPX: use tz_corr (was truncated tz_co), print scan progress, skip far-away GPS lines early
# v. 20261201.191809 - 70mai GPX offer: say Wrote/Did not write from the real result, not "Created" after a no-points miss
# v. 20261201.190232 - 70mai GPX: fix truncated awk heapsort line (best = r) that aborted GPX creation
# v. 20261201.163305 - 70mai: pre-merge join preview cuts the left clip where the EV clip begins, same as the merge
# v. 20261201.152459 - 70mai: an EV clip that repeats the end of the previous clip (camera pre-roll) is joined without the repeated seconds
# v. 20261201.145008 - run summary: gap legend split over several lines in the source (same output)
# v. 20261201.154500 - 70mai: consecutive clips also join when the next starts soon after a short clip ends (camera restart), not only 50–90 s after the previous start
# v. 20261201.151000 - 70mai: merged journey files (…_FrontCam_concat.mp4) join new clips of the same camera; journey table moved into the plan (before the GPX question)
# v. 20261201.150500 - 70mai: clips already inside an existing same-camera merge are left out of new journeys (listed in the plan)
# v. 20261201.145800 - run summary: 70mai journey table (front/back, duration, gap to next journey in d h m s)
# v. 20261201.144000 - standalone gap for 70mai skips the other camera (front is not the next of back)
# v. 20261201.143000 - small-gap chain skips 70mai NO*/EV* so front and back stay in separate journeys
# v. 20261122.205000 - small start+duration gap → merge candidate (any Contour-parseable labels; fallback for other clips)
# v. 20261122.204500 - Contour-style chain also for rename labelled clips (e.g. _-_kgp_-_…); same label + start+duration
# v. 20261120.103000 - Contour chain: allow links across midnight (epoch delta, not same calendar day in the name)
# v. 20261120.102000 - standalone gap list: fixed-width days/hours/minutes/seconds columns (e.g. " 5d  0h 47m 05s")
# v. 20261120.101000 - standalone gap list: "(next file)" names aligned in one column
# v. 20261120.100500 - chapter plan: standalone clips show the gap to the next clip (seconds … days) and why they do not chain
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261120.084500 - seam preview env via "$SCRIPT_ENV_BIN" (/bin/env, else /usr/bin/env, else type -P env)
# v. 20261120.080900 - subfolders: ask at startup; folder arguments merge each folder in its own run (no mixing with files)
# v. 20261119.225500 - ffmpeg concat: timelapse-style progress bar with "file N of M", no raw stats line
# v. 20261118.145300 - bare Contour merge fallback label is Contour+2 Camera (was Contour)
# v. 20261118.145100 - merge metadata: copy Comment from first chapter; label only as fallback
# v. 20261118.144900 - merged Contour+2 group: metadata Title/Description/Comment = Contour+2 Camera
# v. 20261118.091100 - chapter plan: "input total" shares the name column so '|' lines up; GoPro lists sizes too
# v. 20261118.081600 - MP3-audio chapters (HandBrake HEVC+MP3, non-Contour names) use ffmpeg concat, not mp4_merge
# v. 20261118.081500 - Size summary: pad basenames; align Total/Output/Difference '|' columns
# v. 20261117.155100 - run-settings: one blank after ffmpeg box (no double)
# v. 20261117.145100 - chapter-plan size lines: align basename + | columns
# v. 20261117.144500 - suspect plan: Contour review as clip + gap lines (C1)
# v. 20261117.142800 - note processed sizes before deleting input chapters
# v. 20261117.141000 - after Group finished: unthrottled self-update check
# v. 20261117.140000 - delete prompts: Merged output (stays) + Input chapters (delete)
# v. 20261117.120000 - seam times + delete prompts: print Directory: line
# v. 20261117.102200 - seam preview defaults: 2s before + 2s after
# v. 20261117.101500 - seam preview defaults: 1.5s before + 1.5s after
# v. 20261117.091500 - join/seam preview: always /bin/env (never bare env)
# v. 20261117.091300 - join/seam preview: do not call env (PGM env function broke play)
# v. 20261117.084500 - join/seam preview: no merge figlet/banner (SCRIPT_HEADER_QUIET)
# v. 20261117.083000 - group merge default: Preview joins (then Merge after a preview)
# v. 20261117.082000 - fix CreateDate batch: literal tab in exiftool -p ( ${tab} was "-")
# v. 20261117.073100 - Contour link parse also for suspect chains / gap labels
# v. 20261117.073000 - force/Contour merge: extend concat_parts range (don't reuse input name)
# v. 20261116.225500 - Contour suspect defaults to Preview joins; delete confirm defaults Yes
# v. 20261116.224800 - no blank line between question/prompt and arrow menu
# v. 20261116.224500 - tighter blanks: one after merge box; none after question / Planned / Sources
# v. 20261116.222100 - join preview Repeat menu: add Quit
# v. 20261116.221800 - join preview repeat: don't capture build in $(); keep DELETE_ME for replay
# v. 20261116.215000 - output-times arrow menu: align label and date columns
# v. 20261116.155200 - fix hybrid cache clear typo; Contour progress once per file; align i/n columns
# v. 20261116.152500 - Contour suspect closed menu; self-update Continue drains leftover Enter
# v. 20261116.151500 - shared script_arrow_menu for multi-choice prompts
# v. 20261116.145000 - keep video_merge_ctrl_c after post-merge so Ctrl-C still prints SUMMARY
# v. 20261116.144500 - Ctrl-C prints run SUMMARY (timing) before exit
# v. 20261116.142200 - with colors on, highlight (default) on menu option lines
# v. 20261116.142000 - after [p] seam preview on an already-merged group, return to that group's menu
# v. 20261116.141500 - join preview: remove leftover .pgm_join_preview_*_DELETE_ME.mp4 on start / Ctrl-C / exit
# v. 20261116.135500 - ask Use colors? (default Y); green questions / white timestamps; 1=yes 2=no on yn prompts
# v. 20261116.124700 - remux Contour: preview joins first (default [1]); then remux+merge
# v. 20261116.124500 - seam/join preview: call play-terminal with --silent
# v. 20261116.123900 - Contour: remux video-copy + AAC + unify time_base when tracks differ
# v. 20261116.123600 - run summary: note groups skipped for incompatible tracks
# v. 20261116.111200 - [1] join preview plays immediately (no second Y/n menu)
# v. 20261116.084800 - [1] join preview: stitch ±2s into one …_DELETE_ME.mp4 then play; delete after
# v. 20261116.083600 - group prompt: [1] preview joins (last 2s + first 2s of next) before merge
# v. 20261116.083200 - Contour: confident ≤12s; suspect 13–45s; short must not lead long; gap on INPUT line
# v. 20261116.073500 - group prompt: [e] edit inputs (subset / drop last) before merge
# v. 20261116.071800 - Contour: bare/_NVenc_/Contour+2 all join by time; drop ~2 GB size band
# v. 20261116.070800 - Contour: also group renamed Contour+2 by start+duration (no ~2 GB band)
# v. 20261115.200000 - SUMMARY: Family-A chrome + Script/Version at top
# v. 20261115.161500 - group prompt: [Y] merge this group (default); [m] merge all remaining
# v. 20261115.081500 - Contour merges use ffmpeg concat -c copy (mp4_merge breaks HandBrake HEVC+MP3)
# v. 20261115.080700 - Contour suspect window 46–100s: review candidates (default skip); confident ≤45s unchanged
# v. 20261115.080100 - Contour stop slack tightened (default +45s); battery-change pauses stay separate
# v. 20261115.075000 - Contour ~2 GB size-split chapters (YYYYMMDD_HHMMSS / _NVenc_*); wider stop gap than GoPro
# v. 20261027.205537 - group prompt: [Y] merge all remaining (default), [m] this group; temp default N unless HDD
# v. 20261027.073717 - forced merge: allow prior *_concat_parts_* inputs; combine part ranges in output name
# v. 20261024.173852 - size-split: same GoPro Media UID (exiftool) groups chapters (bare + GX02…)
# v. 20261024.173511 - no-GX GoPro_Hero*_Black.mp4 joins size-split when GX01 is missing (same day/cam/session)
# v. 20261023.223912 - rename-style GoPro_Hero*_GX chapters parse; GX recording number in session key
# v. 20261023.121500 - [m] merge-all: ask output date/time for every remaining group before the first merge starts
# v. 20261023.100500 - invalid prompt keys (e.g. #) are rejected; ask again on seam/delete/media prompts
# v. 20261023.093500 - size-split session key ignores middle-label word order (S29_Migros vs Migros_S29)
# v. 20261023.073200 - missing GoPro GPX helper / python3: boxed warning and wait for Ente
# v. 20261023.072730 - after GoPro merge, write .gpx via video-pgm-gopro-to-gpx.py (merged file, else chapters)
# v. 20261023.071420 - ask output date/time before the merge; apply after (same metadata rewrite when possible)
# v. 20261023.070920 - post-merge exiftool: one rewrite for tags+title; progress from *_exiftool_tmp size
# v. 20261022.212800 - chapter plan shows progress (CreateDate / link checks) so a large folder does not look hung
# v. 20261022.212200 - chapter start time: filename by default; media CreateDate when it disagrees by >2 min (hybrid; size-split too)
# v. 20261022.211235 - within a day, sort _part_XX by start time (not only part number) so two sessions do not interleave
# v. 20261022.210520 - every _part_XX link (also from part_01) must chain by filename time + ffprobe duration; wider stop gap
# v. 20261022.205958 - _part_XX groups include the calendar day so multi-day folders do not interleave part numbers
# v. 20261022.205426 - Ctrl-C during post-merge metadata/GPX still removes the incomplete merge output
# v. 20261021.085230 - after mp4_merge, say metadata/GPX/dates are still running; "Group finished" only at the end
# v. 20261020.163100 - parse exiftool CreateDate with hyphens so GNU date can read media tags
# v. 20261020.162300 - when name and mtime match and CreateDate is missing, default is apply that date (not Keep)
# v. 20261020.150700 - date menu always lists File name, Filesystem, and Media tags (n/a when unusable)
# v. 20261020.145200 - chosen output date is also written as media CreateDate (and related tags)
# v. 20261020.145000 - after merge, ask which date to use when name/FS/media disagree (oldest usable; ignore before 1990)
# v. 20261020.102500 - print every seam time in the output again before asking to delete inputs
# v. 20261020.101700 - refuse mp4_merge when video/audio tracks do not match (ffprobe table)
# v. 20261020.095800 - FILE +N force-merges that file and the next N alphabetically in its folde
# v. 20261020.093200 - seam prompts and the end summary show the join time as H:MM:SS
# v. 20261020.091800 - files named on the command line are merged in that order (forced merge)
# v. 20261014.193952 - the run summary has no clock on each line, and a short clip is marked at its end
# v. 20261014.164220 - the GPS log line names a GPSData file when several logs are in the folde
# v. 20261014.075855 - a short clip keeps only its real length in the GPX, and the merge asks before continuing
# v. 20261013.102747 - every GPSData*.txt is read; the date in the name does not choose the log
# v. 20261013.102039 - a merged file with no clips left can still get a GPX from the GPS log
# v. 20261013.101339 - merged files with no GPX can be given only the GPX
# v. 20261013.095703 - the script is video-pgm-merge-and-make-gpx.sh
# v. 20261013.095124 - a GPS directory can be named, and no GPS log quits before the merge
# v. 20261012.082500 - size-split chapters: next clip must start at prev time + duration (±2s)
# v. 20261012.081800 - 12G chapter: full split ≥ ~9.8 GiB; wall-clock link only for a large remainde
# v. 20261009.181600 - 12G chapter: size decides a full split (Mission 1 ~10 GB can be <<18 min); 8–13 GiB band
# v. 20261009.180500 - size-split chapter link: wall-clock gap when duration end-time mismatch (Mission 1 two-chapter pairs)
# v. 20261009.174500 - 12 GB chapter band min 10000 MiB (Mission 1 ~10–11 GB splits below old 11000 MiB floor)
# v. 20261007.143052 - summary and file lengths are whole seconds
# v. 20261007.084310 - an EV clip with the next sequence number stays in the 70mai journey, front and back
# v. 20261006.230553 - a merged file with no location gets the first point of its .gpx
# v. 20261006.225133 - merged file and its .gpx get the first chapter's creation time and file time
# v. 20261006.124500 - temp directory question on an SSD: the default No is the capital N
# v. 20261006.081500 - 70mai journey name is date_time-date_time_-_-_70mai-A510_camera_concat
# v. 20261005.143200 - the temp line says not used, writing in this directory
# v. 20261005.110900 - GPS logs are GPSData??????.txt here and one or two levels above
# v. 20261005.110800 - GPS logs are GPSData??????.txt here and up to three levels above
# v. 20261005.110200 - merge-all asks once about the temp directory; clocks sit in brackets
# v. 20261005.083400 - 70mai journeys follow filename time, not the sequence number alone
# v. 20261005.082600 - 70mai merged names are matched to the NO* chapters still in the folde
# v. 20261005.081217 - every question starts with the date and time
# v. 20261005.080400 - run summary sizes also show GB, GiB, and MiB
# v. 20261005.074400 - run summary lists processed and deleted files and their sizes
# v. 20261005.073800 - already-merged groups can be skipped for the rest of the run; delete asks twice
# v. 20261005.073000 - temp prompt names the directory of the input files
# v. 20261005.071900 - say when a temp dir is in use for this merge
# v. 20261005.071200 - delete question can keep input files for the rest of the run
# v. 20261004.152334 - Ctrl-C during the move back removes the temp merge file
# v. 20261004.151844 - s turns seam preview off for the rest of the run
# v. 20261004.144348 - ask to build a missing GPX instead of treating the merge as done
# v. 20261004.143910 - GPX build works with mawk (no gawk asort/strftime)
# v. 20261004.143006 - rest-of-run write-here hotkey is 
# v. 20261004.142834 - h writes later merges in this directory
# v. 20261004.142643 - rest-of-run temp dir hotkey is d
# v. 20261004.142415 - temp dir can be kept for the rest of the run
# v. 20261004.142217 - seam preview defaults: 1s before and 1s after each join
# v. 20261004.142009 - q quits on the temp-directory questions
# v. 20261004.141841 - temp-merge prompt says move the file back, not copy
# v. 20261004.141633 - box the merge-group summary before the merge question
# v. 20261004.140923 - free-space check always calls /bin/df
# v. 20261004.140859 - free-space check calls command df, not the shell df function
# v. 20261004.140553 - say why the temp dir was skipped, and ask for another path
# v. 20261004.135736 - --temp-dir, SSD default, space and permission checks, copy-back progress
# v. 20261004.135247 - offer merge via another disk when /tmp has room, then move the file back
# v. 20261004.134138 - merge prompt: group file count, first/last file, start/finish time
# v. 20261004.131846 - before merge prompt, sort files and groups oldest to newest
# v. 20261001.221000 - ffmpeg probe shows the real error, not "version unknown"
# v. 20261001.220200 - startup box: ffmpeg version and GPU encoders in this build
# v. 20260930.221200 - drop --no_startup_delay; this script is interactive
# v. 20260930.221000 - seam preview: [a] skips the rest of the seams in this file
# v. 20260930.214500 - INPUT lines: name, size, and duration on one line when they fit
# v. 20260930.213000 - 70mai merge name: start_end_70mai-A510_camera_concat
# v. 20260930.180600 - 70mai journeys: write a .gpx beside the merged file
# v. 20260916.133341 - print === Run settings === at startup, with Equivalent CLI
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260805.154826 - after merge: copy GPS/dates from first chapter; FS times via touch -

# 2026.12.19 - v. 0.15.189 - Panasonic HC-X1600 stays under the 20 GB rule when the filename
#   says HC-X1600, or when any Make / Model tag says so. A different first metadata tag no
#   longer drops the clip back to the ±1 s gap rule, which had offered short clips again.
# 2026.12.19 - v. 0.15.188 - GoPro clips (rename names such as GoPro_Mission1_Pro, and raw
#   GXccnnnn chapter files) are not chained by a small start+duration gap. Short clips stay
#   standalone. GoPro merges still use _part_XX / letter chapters, raw GX chapters, or a
#   real ~4 GB / ~12 GB size split, including a smaller last chapter after a full one.
# 2026.12.19 - v. 0.15.187 - Panasonic HC-X1600, recognised from metadata (Make / Model or
#   Device Manufacturer / Device Model Name), is not offered for merge unless the earlier
#   file is larger than 20 GB and the gap to the next clip is within ±1 s. The next clip
#   after such a split may be smaller. Other cameras are unchanged.
# 2026.12.19 - v. 0.15.186 - When mp4_merge is missing, ask to install it even if ffmpeg is
#   present. Time-chain groups can still use ffmpeg concat if the install is declined.
# 2026.12.19 - v. 0.15.185 - User-facing plan, progress, and prompt text says time-chain / gap review
#   instead of Contour chain / Contour suspect, because the same start+duration grouping
#   also covers GoPro, Panasonic, 70mai, and other labelled clips. Contour+2 remains a
#   camera/filename label where that is the actual name.
# 2026.12.11 - v. 0.15.184 - After the standalone list, show rewriting progress while scanning
#   merged outputs for missing input chapters (orphan check) and while ffprobe-building the
#   70mai journey table, so a large folder no longer looks hung. Leftover-delete offer prints
#   a short "Preparing…" line before the menu.
# 2026.12.04 - v. 0.15.181 - Panasonic HC-X handheld is recognised from exiftool metadata (Device Manufacturer Panasonic, Device Model Name HC-X…), not only from the rename.sh filename; the ±1 s gap rule and the "Panasonic HC-X…" time-chain label apply to such clips even when the name has no label. Results are cached per file.
# 2026.12.04 - v. 0.15.180 - Time-chain merges (size-split / suspect, any rename label) write the rename label into Title/Description/Comment (e.g. "Panasonic HC-X1600", "Other Cam") instead of always "Contour+2 Camera"; bare, NVenc and Contour-labelled names keep "Contour+2 Camera". Remux prompt says "Time-chain group" instead of "Contour group".
# 2026.12.11 - v. 0.15.183 - 70mai: when a merge already exists and its NO*/EV* sources are still
#   in the folder, the plan lists them and offers to delete those leftovers (merged file kept).
#   Journeys no longer chain across an end→start hole of 5s or more (PGM_DASHCAM_MAX_HOLE_SEC);
#   the old start-to-start-only join path is removed so every link needs that hole check.
#   Dual front/back hole splits (PGM_DASHCAM_DUAL_HOLE_SEC) remain as an extra stop rule.
# 2026.12.04 - v. 0.15.182 - Panasonic HC-X gap rule widened: clips are paired only when the gap to the adjacent clip is between -1 s and +1 s inclusive (0 s included), not only exactly ±1 s.
# 2026.12.04 - v. 0.15.179 - Panasonic HC-X camcorder clips (handheld, not split by the camera) are paired for merging only when the gap to the adjacent clip is exactly +1 s or -1 s; other gaps (including the Contour 13–45 s suspect band) are no longer suggested for these clips. Other cameras are unchanged.
# 2026.12.02 - v. 0.15.178 - Join/seam selection prompts ("View which join(s)/seam(s)? [all]:") now act immediately on single-key shortcuts (n, q, s, c, a) on a TTY without waiting for Enter, while numbers/ranges (e.g. 3, 1-3,5) still support Backspace/Ctrl-U editing and Enter to submit.
# 2026.12.02 - v. 0.15.177 - 70mai GPX: split long "Reading GPS logs (...)" lines (and "GPS / tracks dir" / "GPS: wrote ... → ...") cleanly onto multiple indented lines when they exceed pgm_effective_line_width(), avoiding ugly mid-filename wraps.
# 2026.12.02 - v. 0.15.176 - 70mai GPX: dashcam_local_epoch_tz_corr() used a hardcoded summer date (2026-09-26, CEST/UTC+2), so winter-time journeys (e.g. Oct 30, CET/UTC+1) had file_epoch shifted by 1 hour vs. clip start epochs and dropped all points ("no points in this journey"). Now computes tz_corr on the journey's own date/time and prefers samples near the journey (±10 min) when estimating log-clock bias so nearby DST switches cannot skew the offset.
# 2026.12.02 - v. 0.15.175 - Align min and s (and h when >=1h) into fixed columns in "Merge boundaries in output" and "Seam times in output" tables so 1min/10min and 0s/15s stay vertically aligned.
# 2026.12.02 - v. 0.15.174 - Clearly show the GPS/tracks directory (and that all subdirs are searched, plus its source: --gps-dir or [tracks-location] in video-pgm-geotag-missing-media.conf) in Run settings, per-group GPS plan, the missing-GPX batch offer, and GPX creation (together with the matched GPSData*.txt subdirectories).
# 2026.12.02 - v. 0.15.173 - Pre-merge join preview ([1]) and post-merge seam preview ([p]/post-merge) now let you select which join(s)/seam(s) to view when there are 2+ joins (numbered list; Enter/a for all, or e.g. 3, 1,4, 2-5, 1-2,6; [p] after playing jumps back to pick other join(s)). Joins and INPUT lines involving a 70mai EV* event clip are tagged with why (event recording / pre-roll overlap) and highlighted in bold yellow when colors are enabled.
# 2026.12.01 - v. 0.15.172 - 70mai: when testing whether the next clip is the first after a dual hole, use a 2 s window — not PGM_DASHCAM_DUAL_HOLE_ALIGN_SEC (60 s). The wide window was for matching front to back holes only; reusing it at join time left many 0 s-gap clips as standalones. Standalone list notes when the next same-camera file is already in a merge group; legend clarifies 70mai needs sequence +1 / start gap, not Contour’s ≤12 s rule.
# 2026.12.01 - v. 0.15.171 - Chapter plan no longer runs three per-file "Chapter plan" counters (find merges / skip covered / collect pieces). Those passes are quiet; 70mai grouping uses phase "70mai journeys". Media tags still advance by 12 (exiftool batch size).
# 2026.12.01 - v. 0.15.170 - 70mai: a journey splits at a hole only when front and back both show one near the same time (PGM_DASHCAM_DUAL_HOLE_SEC, default 10 s). A hole on one camera alone stays in the same journey (glitch). Refines v. 0.15.169.
# 2026.12.01 - v. 0.15.169 - 70mai: a short clip with a real hole after it (≥ PGM_DASHCAM_SHORT_HOLE_SEC, default 8 s) starts a new journey. Front and back that share that hole both split and are listed next to each other by start time. Only a tinier hole (camera restart) keeps one journey. Refines v. 0.15.158, which had allowed up to 90 s after the clip end.
# 2026.12.01 - v. 0.15.168 - Pre-merge join preview Repeat menu: [a] skip remaining joins in this group, [s] never play join previews for the rest of this run (same idea as seam preview).
# 2026.12.01 - v. 0.15.167 - Run summary gap legend prints as four short lines on screen (earlier change only wrapped the source; the output was still one long line).
# 2026.12.01 - v. 0.15.166 - Building chapter plan shows the same rewriting i/n counter (phase "Chapter plan") while checking existing merges, collecting pieces, and grouping 70mai journeys.
# 2026.12.01 - v. 0.15.165 - 70mai journey table: Duration is fixed-width d h m s like Gap to next journey (Front/Back already show a single-camera journey).
# 2026.12.01 - v. 0.15.164 - 70mai GPX: reading GPSData*.txt uses the same rewriting i/n counter as "Reading clip start times" (phase "GPS logs"), then builds the track from the nearby lines.
# 2026.12.01 - v. 0.15.163 - 70mai GPX: the awk used tz_co (always 0) instead of tz_corr, so the clock bias was off by the timezone and a short journey often got "no points" after a long silent scan. Fixed the name, print which logs are read and a line every million GPS lines, and skip history far from the journey early.
# 2026.12.01 - v. 0.15.162 - 70mai GPX offer: after [G]/[e], the closing line follows what was written (Wrote / Did not write). "no points in this journey" is a failed write, not a success that then said "Created only the GPX files".
# 2026.12.01 - v. 0.15.161 - 70mai GPX: the heapsort in the GPS awk had a truncated line ("best ="), so creating a missing .gpx failed with an awk syntax error. Restored "best = r".
# 2026.12.01 - v. 0.15.160 - 70mai: the pre-merge join preview ([1] preview joins) uses the same cut as the merge, so a join with an EV clip no longer jumps back in the preview.
# 2026.12.01 - v. 0.15.159 - 70mai: an EV clip starts with seconds the previous clip already holds (the picture jumped back at the join). Before the merge the last frame of the previous clip is looked up among the first frames of the EV clip; when found, the previous clip is cut at the frame where the EV clip begins and the group is joined with ffmpeg concat (stream copy). The seam times and the progress total account for the cut. Off with PGM_DASHCAM_EV_OVERLAP_TRIM=0.
# 2026.12.01 - v. 0.15.158 - 70mai: a short clip (camera restart) no longer splits a journey. When the start-to-start gap is under 50 s, consecutive clips still join if the next starts 5 s before to 90 s after the previous clip ends.
# 2026.12.01 - v. 0.15.157 - 70mai: an existing merge (…_START-END_…_FrontCam|BackCam_concat.mp4) is a journey piece. New clips of that camera join it when they start within the usual gap after its end, so a later merge continues the journey (the old merge is offered for deletion like any input). The journey table is printed in the plan, before the GPX question; the end-of-run copy is removed.
# 2026.12.01 - v. 0.15.156 - 70mai: a NO*/EV* clip whose start falls inside an existing same-camera merge (…_FrontCam_concat.mp4 or …_BackCam_concat.mp4) is left out of new journeys, so it is not merged twice. The plan lists those clips and the merge they are in.
# 2026.12.01 - v. 0.15.155 - Run summary lists 70mai journeys: one row per overlapping front/back span with start, end, duration (span when both cameras, else "front only" / "back only" length), Front and Back True/False, and the gap to the next journey as fixed d h m s columns.
# 2026.12.01 - v. 0.15.154 - Standalone gap list: a 70mai NO*/EV* clip names the next file from the same camera. Front and back share a start time, so time order was showing …720B's next as …720F (about -30s) even though they are not a chain.
# 2026.12.01 - v. 0.15.153 - Small-gap chaining no longer takes 70mai NO*/EV* clips. Front N ends as back N+1 starts, so the generic time sort was pairing …F with the next …B and then refusing the merge (2592x1944 vs 1920x1080). Those clips stay singles until the dashcam journey pass, which keeps each camera letter together.
# 2026.11.19 - v. 0.15.152 - ffmpeg concat copy shows one updating progress line (bar, %, time, speed,
#   ETA, arrival time) prefixed "file N of M" like the timelapse; replaces the raw ffmpeg stats line.
#   Non-terminal runs keep plain ffmpeg stats.
# 2026.11.18 - v. 0.15.151 - Bare-named Contour merges (size-split / suspect groups) use the fallback
#   label "Contour+2 Camera" instead of "Contour" when the first chapter has no Comment.
# 2026.11.18 - v. 0.15.150 - Merge metadata copies Comment from the first chapter (e.g. Contour+2 Camera
#   set by video-pgm-set-camera-metadata); the group label only fills Comment when the chapter has none.
# 2026.11.18 - v. 0.15.149 - Merged Contour+2 groups: metadata label (Title/Description/Comment) is
#   "Contour+2 Camera" (was "Contour+2"), matching the Contour+2 camera profile.
# 2026.11.18 - v. 0.15.148 - Merge-candidate lists: the "input total (N files):" label is padded to the
#   same column as the basenames (min width = label), so its bytes | kB | MB '|' lines up with
#   the file lines above; GoPro groups use the same aligned file lines (sizes + durations).
# 2026.11.18 - v. 0.15.147 - Groups whose chapters all have MP3 audio (HandBrake HEVC+MP3) merge with
#   ffmpeg concat -c copy even when the file names are not Contour names. mp4_merge produced
#   unplayable output (e.g. bogus 137301 s duration) for such pairs.
# 2026.11.18 - v. 0.15.146 - === Size summary ===: basenames padded to the longest name; INPUT lines,
#   Total, OUTPUT Total and Difference use the same aligned bytes | kB | MB columns (wrapped
#   layout keeps the same column for Total/Difference).
# 2026.11.17 - v. 0.15.145 - Run-settings ffmpeg box: one trailing blank only (drop the extra
#   echo after the box that made a double gap).
# 2026.11.17 - v. 0.15.144 - Chapter-plan per-group file size lines pad basenames to a common
#   width and use format_bytes_human_aligned so '|' columns line up within the group.
# 2026.11.17 - v. 0.15.143 - Chapter-plan Contour suspect headers: short "[suspect n/m] N clips →
#   out" line, then Contour review with every clip; gap on the same line as the clip before
#   each join (last clip alone) — e.g. "…mp4   gap +26 s".
# 2026.11.17 - v. 0.15.142 - Call pgm_note_processed_group before delete prompts so SUMMARY
#   Input size still reflects chapter bytes (stat after delete returned 0).
# 2026.11.17 - v. 0.15.141 - After each "Group finished", call script_self_update_check_now so a
#   mid-run cp into /root/bin is noticed between groups (not only after the 30s DEBUG throttle,
#   which often surfaced only on Quit). Periodic DEBUG watch remains as backup.
# 2026.11.17 - v. 0.15.140 - Delete-input prompts list Merged output (stays): and Input
#   chapters (delete): so the concat result is named next to the files about to be removed.
# 2026.11.17 - v. 0.15.139 - Seam-times summary and delete-input prompts print a Directory:
#   line (absolute path via merge_inputs_dir) above the basename list — same cue as
#   media-pgm-fix-dates / camera-metadata Processing banners.
# 2026.11.17 - v. 0.15.138 - Terminal seam preview defaults: 2s before and 2s after each join
#   (~4s clip). Override with --seam-before / --seam-after or env.
# 2026.11.17 - v. 0.15.137 - Terminal seam preview defaults: 1.5s before and 1.5s after each
#   join (was 1s + 1s; ~3s clip). Override with --seam-before / --seam-after or env.
# 2026.11.17 - v. 0.15.136 - House rule: always invoke /bin/env (never bare env). Join/seam
#   preview uses /bin/env -u … SCRIPT_HEADER_QUIET=1 play-terminal.
# 2026.11.17 - v. 0.15.135 - Join/seam preview must not call bare `env` — interactive shells often
#   define a PGM `env` function ("env is a function"), so the player never started and the stitch
#   looked empty.
# 2026.11.17 - v. 0.15.134 - Join/seam preview no longer reprints the merge figlet + version box.
#   play-terminal is started with SCRIPT_HEADER_QUIET=1 and without inherited SCRIPT_SELF_* seal
#   env (those made the child banner show video-pgm-merge-and-make-gpx.sh).
# 2026.11.17 - v. 0.15.133 - Normal group merge prompt defaults to [1] Preview joins (same as
#   Contour suspect / remux); after a preview, default becomes [Y] Merge / remux.
# 2026.11.17 - v. 0.15.132 - CreateDate batch used exiftool -p '${tab}', which this exiftool
#   prints as "-" (unknown tag) under -f; lines had no real tabs so every CreateDate was
#   dropped and hybrid start always used the filename. Contour names are often ~end times
#   (CreateDate+duration), so chapter gaps looked huge and true continuations were missed.
#   Use a literal tab in the -p format string.
# 2026.11.17 - v. 0.15.131 - Forced merge of an existing *_concat_parts_* plus more chapters
#   names a new file (extend 01-02 + one chapter → 01-03), not the same path as the first input.
#   Contour *_Contour_concat_parts_* outputs can chain with following Contour chapters.
# 2026.11.16 - v. 0.15.130 - Contour suspect default is [1] Preview joins (then [m] after a
#   preview). Delete-input prompts default Yes once the user already chose delete.
# 2026.11.16 - v. 0.15.129 - Contour suspect choice is closed (no fall-through into the normal
#   merge menu). Self-update [C]ontinue drains leftover Enter so the next group is not
#   auto-skipped with the default.
# 2026.11.16 - v. 0.15.128 - Interactive menus use shared Up/Down arrow selection
#   (script_arrow_menu); sync PGM_USE_COLORS to SCRIPT_* for highlight colors.
# 2026.11.16 - v. (Ctrl-C) - post-merge prompts keep video_merge_ctrl_c so SUMMARY still prints.
# 2026.11.16 - v. 0.15.127 - Ctrl-C prints the run SUMMARY (timing / counts) before exit.
# 2026.11.16 - v. 0.15.126 - When colors are on, menu lines highlight the "(default)" marker in
#   green so the Enter choice stands out.
# 2026.11.16 - v. 0.15.125 - After [p] Preview merge seams on an already-merged group, return to
#   that group's menu (skip / delete inputs / redo / …) instead of advancing to the next group.
#   Same pattern as [1] join preview already used.
# 2026.11.16 - v. 0.15.124 - Join-preview stitches (.pgm_join_preview_*_DELETE_ME.mp4) are swept at
#   run start (cwd), at the start/end of [1] preview, and on Ctrl-C — leftovers from a killed o
#   restarted run no longer stay beside the chapters.
# 2026.11.16 - v. 0.15.123 - Ask Use colors? at startup (default Yes). Question text in green;
#   [ timestamp ] stays white/normal. On simple y/n prompts (no digit menu keys), [1]=Yes and
#   [2]=No alongside Y/N. Group/remux menus that already use [1] for preview are unchanged.
# 2026.11.16 - v. 0.15.122 - Contour remux candidates: recommend [1] join preview before remuxing;
#   group menu default is [1]; remux confirm also offers [1] first (default until previewed).
# 2026.11.16 - v. 0.15.121 - seam and [1] join previews call video-pgm-play-terminal.sh with --silent
#   (quieter mpv; no run-settings dump from the player during short previews).
# 2026.11.16 - v. 0.15.120 - Contour groups whose picture matches (codec/size/fps) but audio and/o
#   time_base differ: offer remux (video stream copy + AAC audio + unified video_track_timescale)
#   then ffmpeg concat, instead of skipping as incompatible. -y / merge-all auto-accept remux.
# 2026.11.16 - v. 0.15.119 - run summary lists groups that looked mergeable (time/name chain) but
#   were skipped because video/audio tracks did not match (incompatible families).
# 2026.11.16 - v. 0.15.118 - [1] join preview starts immediately (no second Build & play Y/n menu).
#   Stitch+play each join; after play only [y] repeat / [N] continue (default).
# 2026.11.16 - v. 0.15.117 - [1] join preview builds one ~4s stitch (last 2s of N + first 2s of N+1)
#   via ffmpeg into .pgm_join_preview_NN_DELETE_ME.mp4 beside the inputs, plays that single file,
#   then deletes it when you continue / skip / quit (kept only for [y] repeat). Copy-concat first;
#   filter_complex re-encode fallback if copy fails.
# 2026.11.16 - v. 0.15.116 - group merge prompt: [1] Preview joins before merging — play last 2s of
#   clip N then first 2s of clip N+1 in the terminal (per join; back to the merge menu after). Same
#   on Contour suspect. Defaults via PGM_JOIN_PREVIEW_BEFORE / PGM_JOIN_PREVIEW_AFTER (2s each).
# 2026.11.16 - v. 0.15.115 - Contour confident stop slack ≤12s (was 45); suspect review 13–45s (was
#   46–100). Refuse a Contour link when the previous clip is shorter than half the next (short must
#   not lead into a much longer chapter — quick battery gaps stay separate). Merge INPUT lines show
#   gap to next on the same line (e.g. gap +25 s (suspect)).
# 2026.11.16 - v. 0.15.114 - group merge prompt: [e] Edit inputs when a group has 3+ files — pick a
#   subset (e.g. 1-2 or 1,2) or [l] drop last; then re-show the trimmed group and ask again. Same on
#   Contour suspect review. Dropped files stay on disk unmerged.
# 2026.11.16 - v. 0.15.113 - Contour join ignores file size for bare / _NVenc_ / Contour+2 alike: any
#   Contour-parseable clip ≥ 10 MiB chains by start+duration (confident ≤45s; suspect 46–100s review).
#   Dropped the ~2 GB FAT size band — Contour chapters often differ a lot after re-encode.
# 2026.11.16 - v. 0.15.112 - Contour also groups rename.sh Contour+2 names (YYYYMMDD_HHMMSS_-_-_Contour+2)
#   by filename start + duration with the same stop slack; no ~2 GB size band (HandBrake re-encodes
#   are often ~1–3+ GB). Bare / _NVenc_ Contour FAT ~2 GB rules unchanged.
# 2026.11.15 - v. 0.15.111 - group merge prompt: [Y] Merge this group (default); [m] Merge all
#   remaining groups (asks output date/time for each first)
# 2026.11.15 - v. 0.15.110 - Contour merges use ffmpeg concat demuxer (-c copy), not mp4_merge: HandBrake HEVC+MP3 Contour chapters produce unplayable output with mp4_merge (wrong duration/start, broken audio at the seam); ffmpeg concat keeps a correct timeline
# 2026.11.15 - v. 0.15.109 - Contour suspect window: gaps 46–100s after prev start+duration are listed as review merge candidates (plan + prompt, default Skip; -y / merge-all do not auto-merge them); confident Contour stays ≤45s
# 2026.11.15 - v. 0.15.108 - Contour stop slack tightened: next start may be 30s early … 45s after prev start+duration (was +180s); short split pauses (~28s) still merge, battery-change gaps (~54s+) stay separate groups
# 2026.11.15 - v. 0.15.107 - Contour size-split: YYYYMMDD_HHMMSS[.mp4|_NVenc_…]; ~2 GB chapters (not GoPro 4/12 GB); next start ≈ prev start + duration with Contour stop slack; plan label Contour ~2 GB; GoPro size-split rules unchanged
# 2026.10.27 - v. 0.15.106 - group merge prompt: [Y] Merge all remaining groups is the default (asks output date/time for each first); [m] merges only this group. Off-disk temp merge defaults to No (write here) for SSD and unknown disks; Yes (/tmp) only when the source is a confirmed spinning HDD — unknown mounts like /mnt/f no longer default to Yes
# 2026.10.27 - v. 0.15.105 - forced merge (FILE FILE …) accepts prior *_concat_parts_* / *_concat outputs so two half-merges can be joined; output name uses the first file's stem with the combined chapter range when every input parses (e.g. …_01-05 + …_06-09 → …_concat_parts_01-09.mp4), else strips an existing concat suffix before appending _concat_parts_01-N. FILE +N still skips other concat names when picking alphabetical neighbours
# 2026.10.24 - v. 0.15.104 - size-split grouping also uses GoPro Media UID from exiftool (same UID across chapters of one recording, including bare …_GoPro_Hero10_Black.mp4 vs …_GX02…); batch-loaded with CreateDate; different UIDs refuse to merge even if filenames look related
# 2026.10.24 - v. 0.15.103 - bare …_GoPro_Hero10_Black.mp4 (no GX) joins a size-split run of …_GX02nnnn… when GX01 is missing: empty recording-id in the session key is compatible with a GX recording id, then the run locks to that id so a later GX session that day does not glue on
# 2026.10.23 - v. 0.15.102 - …_GoPro_Hero10_Black_GX013404.mp4: parse camera and GX chapter; size-split groups by GX recording numbe
# 2026.10.23 - v. 0.15.101 - [m] Merge all remaining: ask output date/time for each remaining group up front (before any mp4_merge), then reuse those answers when each group runs — was only asking for the first group before the long merge
# 2026.10.23 - v. 0.15.100 - seam preview / delete-inputs / temp-dir and other single-key media prompts reject keys outside the listed options (e.g. #) and ask again instead of treating them as the default
# 2026.10.23 - v. 0.15.99 - size-split grouping uses order-independent session tokens (migros-odbior-paczki), not the raw middle string, so S29_-_Migros_… and Migros_-_S29_… chapters that chain by start+duration are merged
# 2026.10.23 - v. 0.15.98 - if video-pgm-gopro-to-gpx.py or python3 is missing after a GoPro merge, show a boxed warning and wait for Enter (skipped with -y / non-interactive); merge continues without a .gpx
# 2026.10.23 - v. 0.15.97 - after a non-70mai (GoPro) merge, write a .gpx beside the concat using video-pgm-gopro-to-gpx.py (same helper as video-pgm-gopro-to-gpx.sh): try the merged file first; if mp4_merge dropped the gpmd stream, build from the chapter files; say clearly when there is no GoPro telemetry or no GPS fix
# 2026.10.23 - v. 0.15.96 - ask which output date/time to use (name / filesystem / media / keep) before mp4_merge starts, using the planned output name and the first chapter; apply that choice after merge (folded into the metadata exiftool rewrite when a date is chosen) so the long merge does not sit in front of the question
# 2026.10.23 - v. 0.15.95 - post-merge: copy GPS/dates/camera and title in one exiftool rewrite (was two full rewrites of the concat); show a % bar from the growing *_exiftool_tmp vs output size; same progress wrapper for GPS embed and CreateDate writes on large outputs
# 2026.10.22 - v. 0.15.94 - chapter plan progress on one rewriting status line while reading CreateDate and checking chapter links (large folders on /mnt/* used to sit silent after Prompt timeout); batch CreateDate via exiftool; cache ffprobe durations; keep hybrid cache across part + size-split passes
# 2026.10.22 - v. 0.15.93 - hybrid clip start for sort and chain: filename YYYYMMDD_HHMMSS by default; if media CreateDate (exiftool) disagrees by more than PGM_PART_CHAPTER_MEDIA_TIME_DISAGREE_SEC (default 120), use CreateDate; length stays ffprobe duration; results cached per file for the chapter plan
# 2026.10.22 - v. 0.15.92 - within one day+camera key, order _part_XX by filename start time then part number (not part number alone). Two recordings the same day (morning part_01… and evening part_01…) were interleaved and became standalones; size-split session key also includes the day; groups that are all _part_XX are labeled as part chapters, not size-split
# 2026.10.22 - v. 0.15.91 - every consecutive _part_XX link (including runs that start at part_01) must pass filename start + ffprobe duration (±180s), or timelapse / wall-clock gap; default max stop gap for that wall-clock fallback is 1 hour (PGM_PART_CHAPTER_TIME_MAX_GAP_SEC) so a long pause does not always split the day
# 2026.10.22 - v. 0.15.90 - _part_XX group key includes YYYYMMDD: a folder with 20210226 and 20210228 clips used to share one camera bucket, sort by part number only, and pair day-B part_01 with day-A part_02 (so a same-day part_01…24 run looked like “only 2 chapters”)
# 2026.10.22 - v. 0.15.89 - Ctrl-C during post-merge (exiftool metadata, GPX, GPS embed) still deletes the merge output and any *_exiftool_tmp / .meta.tmp beside it; the incomplete-output trap stays until those steps finish, then clears before the interactive date/seam/delete prompts; run-summary bookkeeping runs only when the group finishes
# 2026.10.21 - v. 0.15.88 - after mp4_merge, log that post-merge work is still running (exiftool metadata, GPX, GPS embed, dates); say "Group finished" only when the group is fully done — not while *_exiftool_tmp is growing
# 2026.10.20 - v. 0.15.87 - reading CreateDate used exiftool's YYYY:MM:DD form, which GNU date rejects, so media tags looked missing even when present; parse as YYYY-MM-DD instead
# 2026.10.20 - v. 0.15.86 - when name and mtime already match and only CreateDate is missing, default is to apply that date (media + filesystem), not Keep
# 2026.10.20 - v. 0.15.84 - the output-date menu always lists File name, Filesystem, and Media tags (n/a when missing or before 1990)
# 2026.10.20 - v. 0.15.83 - the date chosen for the output (or the oldest usable under -y) is written into the media CreateDate / ModifyDate tags as well as the filesystem times
# 2026.10.20 - v. 0.15.82 - after a merge, if the file name, filesystem time, and media CreateDate disagree, ask which to use (1/2/3…); default is the oldest usable date; stamps before 1990 are ignored; -y applies the oldest without asking
# 2026.10.20 - v. 0.15.81 - before asking to delete input chapters, print every seam time in the merged file as H:MM:SS (also when deleting inputs for an already-merged group)
# 2026.10.20 - v. 0.15.80 - before mp4_merge, ffprobe checks video/audio fingerprints; mismatched tracks are refused with a short table (forced/+N exits; scan mode skips that group). No automatic re-encode
# 2026.10.20 - v. 0.15.79 - FILE +N force-merges that file and the next N MP4 names in alphabetical order in the same folder (e.g. clip.mp4 +2). The plan lists every filename. Explicit FILE FILE … still works
# 2026.10.20 - v. 0.15.78 - when asking to play a seam, and in a short summary after the seams, show the join time as H:MM:SS so it is easy to seek to in another playe
# 2026.10.20 - v. 0.15.77 - name two or more MP4 files on the command line to force a merge in that order (skip chapter detection). The usual merge prompts stay. Output is next to the first file as …_concat_parts_01-NN.mp4
# 2026.10.14 - v. 0.15.76 - the run summary is plain lines, like the other scripts; a short clip's "look around" time is the end of that clip (start plus its length), where the picture jumps
# 2026.10.14 - v. 0.15.75 - the group line names a GPSData file when several logs are in the folder; closing the pipe after the first name is not "no log"
# 2026.10.14 - v. 0.15.74 - a clip shorter than the gap to the next file keeps only that length in the GPX; the merge warns and the run summary lists those clips
# 2026.10.13 - v. 0.15.73 - every GPSData*.txt is read; the date in the name does not choose the log
# 2026.10.13 - v. 0.15.72 - a merged 70mai file whose clips are gone can still get a GPX from GPSData*.txt beside it
# 2026.10.13 - v. 0.15.71 - when merged files have no GPX, one question can create only those GPX files
# 2026.10.13 - v. 0.15.70 - renamed to video-pgm-merge-and-make-gpx.sh
# 2026.10.13 - v. 0.15.69 - GPSData*.txt is also read from --gps-dir, or from [tracks-location] in the geotag conf; that directory and everything inside it are searched; when no log is found the script quits unless you continue
# 2026.10.07 - v. 0.15.68 - summary times are whole seconds (5m 04s), and a file length is whole seconds (409 s), not a fraction
# 2026.10.07 - v. 0.15.67 - an EV clip (event) whose sequence number is the next one stays in the same 70mai journey as the NO clips, on the front camera and on the back camera, even when it starts closer than a minute to the clips around it
# 2026.10.06 - v. 0.15.66 - a merged file with no location gets the first point of its .gpx stored in the video; a file that already has a fix is left as it is
# 2026.10.06 - v. 0.15.65 - the merged file and the .gpx beside it get the first chapter's creation time and file time; on a Windows drive the creation time is copied as well as the file time
# 2026.10.06 - v. 0.15.64 - "Merge via ... for the remaining groups?" on an SSD showed [y/n/q] and [n] No (default); now [y/N/q] and [N], so only the default key is a capital lette
# 2026.10.06 - v. 0.15.63 - 70mai journey name: YYYYMMDD_HHMMSS-YYYYMMDD_HHMMSS_-_-_70mai-A510_FrontCam_concat.mp4 and the same stem .gpx
# 2026.10.05 - v. 0.15.62 - temp line uses plain text: not used, writing in this directory
# 2026.10.05 - v. 0.15.61 - GPS logs are GPSData??????.txt in this directory and one or two levels above
# 2026.10.05 - v. 0.15.60 - GPS logs are GPSData??????.txt in this directory and up to three levels above
# 2026.10.05 - v. 0.15.59 - [m] asks once whether the remaining merges use the temp directory; status lines put the clock in brackets
# 2026.10.05 - v. 0.15.58 - 70mai clips are ordered by filename time so a restarted sequence does not split a journey
# 2026.10.05 - v. 0.15.57 - 70mai concat names are not listed as missing chapters when the NO* files are still there
# 2026.10.05 - v. 0.15.56 - every question starts with the date and time
# 2026.10.05 - v. 0.15.55 - run summary sizes also show decimal GB and binary GiB and MiB
# 2026.10.05 - v. 0.15.54 - run summary: processed groups, deleted files, input and output size
# 2026.10.05 - v. 0.15.53 - already-merged: don't ask again this run; delete confirms with default No
# 2026.10.05 - v. 0.15.52 - temp prompt and merge lines name the directory of the input files
# 2026.10.05 - v. 0.15.51 - the group summary and the merge line say whether a temp dir is in use
# 2026.10.05 - v. 0.15.50 - delete question: [k] never deletes input files for the rest of this run
# 2026.10.04 - v. 0.15.49 - Ctrl-C while moving the merge back deletes the temp file and any partial copy
# 2026.10.04 - v. 0.15.48 - seam preview: [s] never plays seams again in this run
# 2026.10.04 - v. 0.15.47 - already-merged skip only when the 70mai GPX is present; otherwise ask to generate it
# 2026.10.04 - v. 0.15.46 - 70mai GPX: sort and UTC timestamps without gawk (mawk has no asort/strftime)
# 2026.10.04 - v. 0.15.45 - temp-merge prompt: [r] writes in this directory for the rest of this run
# 2026.10.04 - v. 0.15.44 - temp-merge prompt: [h] writes in this directory for the rest of this run
# 2026.10.04 - v. 0.15.43 - temp-merge prompt: [d] keeps that directory for the rest of this run
# 2026.10.04 - v. 0.15.42 - temp-merge prompt: [r] keeps that directory for the rest of this run
# 2026.10.04 - v. 0.15.41 - seam preview defaults: 1s before and 1s after each join
# 2026.10.04 - v. 0.15.40 - [q] on the temp-directory questions quits (does not start the merge)
# 2026.10.04 - v. 0.15.39 - temp-merge prompt: move the finished file back (wording)
# 2026.10.04 - v. 0.15.38 - merge prompt: boxed summary with file count, first/last file, start/finish/length
# 2026.10.04 - v. 0.15.37 - free-space check always calls /bin/df
# 2026.10.04 - v. 0.15.36 - free-space check uses command df so a shell df function cannot hide the byte count
# 2026.10.04 - v. 0.15.35 - when the temp dir cannot be used, say why and ask for another path
# 2026.10.04 - v. 0.15.34 - --temp-dir; default the off-disk merge to yes when the source is not an SSD; copy back with a progress ba
# 2026.10.04 - v. 0.15.33 - when /tmp (or TMPDIR) is another disk with room, offer to merge there and move the file back
# 2026.10.01 - v. 0.15.32 - ffmpeg startup probe keeps the real error instead of "version unknown"
# 2026.10.01 - v. 0.15.31 - startup: print the ffmpeg version and whether this build has a GPU encode
# 2026.09.30 - v. 0.15.30 - drop --no_startup_delay; this script is interactive
# 2026.09.30 - v. 0.15.29 - seam preview: [a] skips every remaining seam in this merged file
# 2026.09.30 - v. 0.15.28 - merge INPUT: filename, size, and duration on one line when they fit the terminal (else name, then size)
# 2026.09.30 - v. 0.15.27 - 70mai journey output: YYYYMMDD-HHMMSS_YYYYMMDD-HHMMSS_70mai-A510_FrontCam_concat.mp4 and the same stem .gpx
# 2026.09.30 - v. 0.15.26 - 70mai NOYYYYMMDD-HHMMSS-NNNNNNX clips: group a continuous journey (sequence +1 and ~60s start gap) and write a .gpx beside the merged file (same name)
# 2026.09.16 - v. 0.15.25 - startup: print "=== Run settings ===" (like rename.sh) with -u/-y/--read-timeout/--seam-before/--seam-after as given, env, or default, the seam preview size, and an "Equivalent CLI:" line that repeats the run
# 2026.08.05 - v. 0.15.24 - post-merge: copy GPS/CreateDate/Make/Model from first chapter (exiftool); FS mtime via touch -r; title via exiftool not ffmpeg
# 2026.08.05 - v. 0.15.23 - bare _Timelapse (Hero7 rename): parse camera; size-split use timelapse wall gaps; orphan _part_XX joins size-split
# 2026.07.25 - v. 0.15.22 - size summary INPUT lines show full basenames instead of 52-char ellipsis
# 2026.07.18 - v. 0.15.21 - timelapse detect: ignore Rate …sec when clip has audio
# 2026.07.18 - v. 0.15.19 - seam preview: play default Y; repeat default N (continue)
# 2026.07.18 - v. 0.15.17 - seam preview: default Y for play and repeat prompts
# 2026.07.18 - v. 0.15.15 - _part_XX: consecutive parts from part_01 merge without timestamp chain; GoPro Rate 1_5sec timelapse detection
# 2026.07.18 - v. 0.15.14 - _part_XX timelapse: exiftool Rate or _Timelapse_ basename; wall gap vs playback ratio (~5x for 8min→40-45min)
# 2026.07.18 - v. 0.15.13 - _part_XX: after duration chain, accept filename wall-clock gap (timelapse ≠ playback length)
# 2026.07.18 - v. 0.15.12 - _part_XX: group by camera+middle (not full stem); consecutive parts merge when filename times chain (prev+duration≈next)
# 2026.07.15 - v. 0.15.10 - merge outputs: …_concat_parts_01-NN.mp4 (concat before parts)
# 2026.07.15 - v. 0.15.9 - size-split output: …_parts_01-NN_concat.mp4 (chapter count), fix middle/camera join
# 2026.07.15 - v. 0.15.8 - letter chapters (…BLACKa/b/c or …200322a/b): merge without ~4 GB size gate
# 2026.07.15 - v. 0.15.7 - size-split: ~6:49 (409s) chapter duration for all GOPRO* (not only GOPRO7)
# 2026.07.15 - v. 0.15.6 - size-split: accept chapter letter on camera token (GOPRO10_BLACKa)
# 2026.07.15 - v. 0.15.5 - size-split: accept YYYYMMDD_HHMMSSa letter suffixes (rename disambiguation)
# 2026.06.24 - v. 0.15.4 - _part_XX from part_01: merge without ~4 GB check; size rules only for orphan tails (part_02+)
# 2026.06.23 - v. 0.15.3 - fix rest_out circular nameref: pass caller array name into nested helpers
# 2026.06.23 - v. 0.15.2 - parse rename.sh *_parts_NN-NN_concat for orphan listing; clearer orphan output
# 2026.06.23 - v. 0.15.1 - fix _rest nameref loop; multiline skip message for invalid _part_XX groups
# 2026.06.23 - v. 0.15.0 - _part_XX groups: consecutive parts only; require ~4 GB / ~12 GB chapters (same as size-split)
# 2026.06.23 - v. 0.14.2 - seam preview: ask per seam with clearer play message; repeat then next seam
# 2026.06.23 - v. 0.14.1 - seam preview: pass --start/--length as separate args; fix repeat prompt arithmetic
# 2026.06.23 - v. 0.14.0 - post-merge: merge boundary times in output; optional terminal seam preview
# 2026.06.13 - v. 0.13.4 - size-split: recognize ~12 GB chapters (in addition to ~4 GB); same tier per group
# 2026.06.13 - v. 0.13.3 - size-split: group rename.sh-style names (same session label, different per-chapter timestamps)
# 2026.06.02 - v. 0.13.2 - rename NO_STARTUP_DELAY to --no_startup_delay
# 2026.06.01 - v. 0.13.1 - fix: _part_NN chapter grouping mixed proxy with normal parts; group by stem+variant (key-based) so originals and proxies never merge togethe
# 2026.05.31 - v. 0.13.0 - detect/group raw GoPro chapter files (GXccnnnn[_Proxy].MP4); merge originals & proxies separately
# 2026.05.31 - v. 0.12.3 - -v/--version print a short version banner; also show the banner at startup
# 2026.05.31 - v. 0.12.2 - merge mode: when mp4_merge is missing, show install info then offer to install it (Y/n/q)
# 2026.05.27 - v. 0.12.1 - prompt timeout: wait forever by default; --read-timeout or PGM_READ_TIMEOUT
# 2026.05.27 - v. 0.12.0 - group same-timestamp GoPro clips (_GOPRO*_GX chapter suffix, ~4GB)
# 2026.05.27 - v. 0.11.10 - [q] on delete-inputs prompt quits script (no next merge group)
# 2026.05.27 - v. 0.11.9 - size-split output name: timestamp from first file only (not last)
# 2026.05.27 - v. 0.11.8 - show ffprobe duration per input file in merge group display
# 2026.05.27 - v. 0.11.7 - size-split groups: next chapter time ≈ prev time + prev duration
# 2026.05.27 - v. 0.11.6 - size-split output: copy middle label verbatim from first input name
# 2026.05.27 - v. 0.11.5 - robust S29_-_dermatolog slug in size-split output filenames
# 2026.05.27 - v. 0.11.4 - size-split output: session label (dermatolog) in name + MP4 metadata
# 2026.05.27 - v. 0.11.3 - size-split: flexible GoPro names (_-_ labels, GOPRO7 suffix)
# 2026.05.27 - v. 0.11.2 - GoPro7 size-split: ~4GB and/or ~6:49 (409s) chapter duration
# 2026.05.27 - v. 0.11.1 - size-split: trust ~4GB size; ffprobe only rejects clearly short clips
# 2026.05.27 - v. 0.11.0 - detect size-split GoPro clips (~4GB, ~8:30-9:00) without _part_XX names
# 2026.05.27 - v. 0.10.9 - install mp4_merge to /usr/local/bin; remove PATH/cwd/script copies
# 2026.05.27 - v. 0.10.8 - default mp4_merge install /usr/local/bin; prompt to move from cwd
# 2026.05.27 - v. 0.10.7 - list *_concat outputs with no (or incomplete) input chapters in folde
# 2026.05.27 - v. 0.10.6.1 - fix invalid "local blob action -a" in do_merge (bash nounset)
# 2026.05.27 - v. 0.10.6 - INPUT block then OUTPUT block (stacked, not side by side)
# 2026.05.27 - v. 0.10.5 - one line per chapter; align size columns at '|' (fixed-width bytes/kB/MB)
# 2026.05.27 - v. 0.10.4 - fixed INPUT/OUTPUT columns: basename and size on separate lines
# 2026.05.27 - v. 0.10.3 - merge group detail: INPUT/OUTPUT columns, totals side by side
# 2026.05.27 - v. 0.10.2 - fix json_tmp unbound on RETURN trap under set -o nounset
# 2026.05.27 - v. 0.10.1 - align labelled status lines after timestamp (pgm_log_kv)
# 2026.05.27 - v. 0.10.0 - -u: show installed hash/version, compare GitHub SHA-256, prompt install/replace
# 2026.05.27 - v. 0.9.1 - log prefix: YYYY.MM.DD HH:MM:SS instead of (PGM)
# 2026.05.27 - v. 0.9.0 - print start/finish, processing time, and other/wait time at end
# 2026.05.27 - v. 0.8.9 - already-merged menu: [d] delete input chapters (non-default)
# 2026.05.27 - v. 0.8.8 - output stem timestamp from first chapter file (not last)
# 2026.05.27 - v. 0.8.7 - output name: …_parts_01-04_concat.mp4 from chapter range
# 2026.05.27 - v. 0.8.6 - menu keys: default uppercase, other options lowercase in brackets
# 2026.05.27 - v. 0.8.5 - menu options one per line; default key uppercase in prompt (rename.sh style)
# 2026.05.27 - v. 0.8.4 - already-merged groups: only skip/redo prompt (not Y-merge then N/r)
# 2026.05.27 - v. 0.8.3 - prompt skip (default) or redo when _concat output already exists
# 2026.05.27 - v. 0.8.2 - one line per input file (name + size together)
# 2026.05.27 - v. 0.8.1 - size difference: positive value + which side is larger (input vs output)
# 2026.05.27 - v. 0.8 - single-key prompts, per-file sizes, post-merge summary, optional delete inputs
# 2026.05.27 - v. 0.7 - interactive GoPro chapter groups (part_01→02→…); -y merges all without prompts
# 2026.05.26 - v. 0.6 - on Ctrl-C remove incomplete _concat.mp4 output during merge
# 2026.05.26 - v. 0.5 - source _script_header.sh / _script_footer.sh like other bin scripts
# 2026.05.26 - v. 0.4 - enforce owner-only mode 700 on this script when run on Linux
# 2026.05.26 - v. 0.3 - add -h/--help and -u/--update (install mp4_merge from gyroflow/mp4-merge)
# 2026.05.26 - v. 0.2 - renamed from gopro-mp4-merge.sh
# 2026.05.26 - v. 0.1 - merge GoPro chapter MP4s (Windows merge-gopro batch port)
#
# video-pgm-merge-and-make-gpx.sh
#
# Merge GoPro chapter MP4s in the current directory via mp4_merge (gyroflow/mp4-merge).
#

MP4_MERGE_REPO="${MP4_MERGE_REPO:-gyroflow/mp4-merge}"

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-u|--update] [-v|--version] [-y|--yes]
       [--read-timeout SEC] [--seam-before SEC] [--seam-after SEC] [--temp-dir DIR]
       [--gps-dir DIR]
       [FILE FILE ...]
       [FILE +N]
       [-- FILE FILE ...]
       [-- FILE +N]
       [DIR ...]

Merge chapter MP4 files in the current directory (e.g. GoPro splits) into one
file using mp4_merge from https://github.com/gyroflow/mp4-merge

With no arguments, the script asks whether to also merge MP4 files in subfolders.
With DIR arguments, each folder is merged in its own run (it asks its own
questions); answer yes to the subfolder question to include subfolders of the
folders given. Do not mix folders and files in one command.

With two or more FILE arguments, those files are merged in the order given
(forced merge). Prior merge outputs (*_concat_parts_* / *_concat) are allowed
here so two half-merges can be joined. Or pass FILE +N (for example clip.mp4 +2):
that file and the next N MP4 names in alphabetical order in the same folder are
merged; other concat outputs are skipped when counting those next names.
Chapter detection is skipped. The plan prints every filename that will be joined.
The usual prompts still ask about the merge, temp directory, seam preview,
and deleting inputs. A Windows path such as P:\\video\\clip.mp4 is read as
/mnt/p/video/clip.mp4. All files must be MP4s in the same directory. The
output is written next to the first file as <first_stem>_concat_parts_AA-BB.mp4
(extending an existing …_01-02 plus another chapter to …_01-03; combining
contiguous concat ranges when every input is already a …_concat_parts_A-B).

Options:
  -h, --help           Show this help and exit.
  -u, --update         Check installed mp4_merge (SHA-256 vs GitHub releases), show
                       version if known, then prompt to install or replace (or use -y).
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  -y, --yes            Merge every detected multi-part group without prompts (for cron).
  --read-timeout SEC   Single-key prompt timeout in seconds (0 = wait forever).
                       Default: wait forever. Env: PGM_READ_TIMEOUT (e.g. 300).
  --seam-before SEC    Terminal seam preview: seconds before each join (default 2).
                       Env: PGM_SEAM_PREVIEW_BEFORE.
  --seam-after SEC     Terminal seam preview: seconds after each join (default 2).
                       Env: PGM_SEAM_PREVIEW_AFTER.
  --gps-dir DIR        Also search DIR, and every directory inside it, for GPSData*.txt.
                       Repeat for more than one. A Windows path such as
                       P:\\video\\gps is read as /mnt/p/video/gps. Without this,
                       [tracks-location] in video-pgm-geotag-missing-media.conf
                       is used, from /etc, \$HOME, \$HOME/etc, \$HOME/conf, and
                       profile_location_dir when that is set.
  --temp-dir DIR       Write the temporary merge file in DIR when that directory
                       is on another disk, you can create files there, and it has
                       room for the output plus spare space. Then move the finished
                       file back here with a progress bar.
                       Env: PGM_MERGE_TEMP. If omitted, TMPDIR, then /tmp.

Merge behaviour:
  - With two or more FILE arguments: merge those files in that order (forced).
  - With FILE +N: merge that file and the next N alphabetically in its folder.
  - Before merging, ffprobe compares video/audio tracks to the first file
    (codec, size, fps, pixel format, time base, audio rate/channels). A mismatch
    is refused with a table: forced/+N exits; directory scan skips that group.
    mp4_merge is not run on mixed families (e.g. HandBrake/mp3 with NVenc/aac).
  - With no FILE arguments: collects *.mp4 in the current working directory
    (case-insensitive), except existing *_concat.mp4 outputs.
  - Detects GoPro-style chapter sequences (_part_01, _part_02, …). Same calenda
    day + camera + session label groups together; within that, files are ordered by
    hybrid start time then part number. Start time is the filename stamp by default;
    if media CreateDate disagrees by more than 2 minutes (PGM_PART_CHAPTER_MEDIA_TIME_DISAGREE_SEC),
    CreateDate is used. Consecutive parts must chain: next start ≈ previous start
    + ffprobe duration (±180s), or timelapse / wall-clock gap (default 5 min–1 h).
    Orphan tails (first part > 01) also need full ~4 GB / ~12 GB chapters.
  - Also groups clips without _part_XX names when they look like fixed-size splits:
    same session label, ~4 GB or ~12 GB chapters (~6:49 or longer per chapter); filename times
    that chain, or the same YYYYMMDD_HHMMSS with GX chapter suffixes
    (e.g. …_GOPRO10_BLACK_GX013496.MP4 or …_GoPro_Hero10_Black_GX013496.mp4).
    A bare …_GoPro_Hero10_Black.mp4 (no GX) is treated as chapter 01 when GX01 is
    missing and the rest of the run is GX02… of the same recording (same GoPro
    Media UID from exiftool when present, else filename session key). After rename.sh,
    consecutive chapters may differ only in the leading timestamp and share the same middle
    label, or share one start time with a trailing chapter letter on the time (…_200322a_…)
    or camera token (…_GOPRO10_BLACKa.MP4). Letter runs a,b,c… on the same timestamp merge
    like part_01 chapters (any file size).
  - Also groups Contour-style clips without a GoPro token when filename start +
    duration chains: YYYYMMDD_HHMMSS.mp4, YYYYMMDD_HHMMSS_NVenc_….mp4, rename.sh
    Contour+2 (YYYYMMDD_HHMMSS_-_-_Contour+2 / legacy Contour_2), and other
    rename.sh labelled names (e.g. …_-_kgp_-_do_Artura_…).     A small start+duration gap is enough to consider a pair (labels need not match).
    File size is not used (only a 10 MiB floor). Time-chain stop slack: next start from
    30s early to 12s after the previous end (confident). Gaps of 13–45s are gap-review
    candidates (default Preview joins). Other singles that are not time-chain names, with the same
    small gaps are also offered, except 70mai NO*/EV* clips (those stay with the
    dashcam journey pass so front and back are not paired) and GoPro clips.
    GoPro names are merged only as chapters or as a real ~4 GB / ~12 GB size split;
    a short clip with a small gap is left standalone. File size of the earlier clip
    decides whether a size-split run starts. A shorter clip does not chain into one at least twice
    as long (short must not lead a much longer chapter). Existing Contour half-merges
    (…_Contour_concat_parts_AA-BB.mp4) can chain with later Contour chapters; the
    new output extends the part range (01-02 + next → 01-03) instead of replacing
    the half-merge. Merge INPUT lines show the gap to the next file on the same
    line. Panasonic HC-X1600 clips, identified from metadata, are offered only
    when the earlier file is larger than 20 GB and the gap is within ±1 s.
    Time-chain groups merge with ffmpeg concat (-c copy), not mp4_merge. If
    picture matches but audio/time_base differ, offer remux (video copy + AAC +
    unified time_base) then concat. Output: YYYYMMDD_HHMMSS_Contour_concat_parts_01-NN.mp4
    (classic Contour) or first-clip stem _concat_parts_01-NN.mp4 (labelled / small-gap).
  - Also groups 70mai-style clips NOYYYYMMDD-HHMMSS-NNNNNNX.MP4 and the same
    name starting with EV (same camera letter) into a continuous journey: ordered
    by filename time, sequence number increases by 1, and the end→start hole is
    under 5s (PGM_DASHCAM_MAX_HOLE_SEC; a hole of 5s or more is not suggested for merge).
    An EV clip is an event in that same recording. When its sequence number is the
    next one, it stays in the journey, on the front camera and on the back camera,
    when that hole limit still holds.
    A dual hole (front and back both gap near the same time, PGM_DASHCAM_DUAL_HOLE_SEC)
    also splits a journey. Matching front/back segments are listed next to each other
    by start time.
    An EV clip often begins with a few seconds the previous clip already holds
    (pre-event footage). The script finds those seconds by comparing the last frame
    of the previous clip with the first frames of the EV clip, cuts the previous clip
    where the EV clip begins, and joins the group with ffmpeg concat (stream copy)
    so the join is continuous. No match means the clips are joined as they are.
    The sequence number restarts each day, so it is not used as the sort key.
    When a …_FrontCam|BackCam_concat.mp4 already exists and its NO*/EV* sources are
    still present, the plan lists them and offers to delete those leftovers.
    The merged file is named from the first
    and last clip times plus the dashcam label (default 70mai-A510) and camera
    letter, for example 20260926_110627-20260926_130427_-_-_70mai-A510_FrontCam_concat.mp4.
    Date and time are joined with _, the start and the end with -, then _-_-_ before the dashcam name.
    An older name 20260926-110627_20260926-130427_70mai-A510_FrontCam_concat.mp4 is still recognized.
    A GPS track with the same stem and a .gpx extension is written beside it,
    from GPSData*.txt in this directory and one or two directories above it.
    Each clip keeps only as many seconds of GPS as the video lasts. A clip that
    is clearly shorter than the gap to the next file is named before the merge,
    the GPX has a gap there, and the run summary lists that stretch to check.
    --gps-dir DIR also searches that directory and everything inside it.
    Without --gps-dir, [tracks-location] in video-pgm-geotag-missing-media.conf
    is used the same way. When no GPSData*.txt is found, the script quits
    unless you choose to merge anyway, and then no GPX is written.
    The merged file and that .gpx get the first chapter's creation time and file time.
    If the merged file has no location, the first point of that .gpx is stored in it.
  - Shows each multi-part group (with file sizes) and asks whether to merge
    (single-key Y/N/A/M/E/1/Q, no Enter — like rename.sh). [1] Preview joins is
    the default; after a preview, [Y] Merge (or remux) becomes the default.
    [m] merges all remaining groups (asks output date/time for each first).
    [1] previews joins (for 2+ joins, lets you view all or select specific joins
    such as 3, 1,4, or 2-5): ffmpeg stitches last 2s of clip N + first 2s of N+1
    into one .pgm_join_preview_NN_DELETE_ME.mp4 beside the inputs, plays that
    single clip, then deletes it when you continue (kept for repeat). Leftove
    DELETE_ME files from a killed or restarted run are removed at the next start.
    [e]
    (groups with 3+ files) edits the suggestion: keep a subset by numbe
    (e.g. 1-2) or drop the last file, then asks again for the trimmed group.
    Gap review also defaults to [1] Preview joins until previewed.
    Files in a group, and the groups themselves, are ordered oldest to newest
    (filename YYYYMMDD_HHMMSS when present, otherwise filesystem mtime) before that
    prompt. After the input and output lists, a boxed summary shows how many files
    are in that group, the first and last file, and the start time, finish time,
    and total length.
  - After you choose to merge: if the temp directory (--temp-dir, else
    PGM_MERGE_TEMP, else TMPDIR, else /tmp) is on another disk, you can create
    files there, and it has room for the output plus spare space, asks whether to
    write the merge there and move the finished file back here (progress bar).
    [Y] uses that directory for this file only. [d] keeps it for every later merge
    in this run. [n] writes this file in this directory. [r] writes every late
    merge in this directory. Default is yes (this file only) only when the source
    disk is a confirmed spinning HDD. Default is no when the source is an SSD o
    when that cannot be checked (e.g. /mnt/*). [m] Merge all remaining groups asks
    this once before the first of those merges: yes uses that directory for every
    group still left and moves each finished file back; no writes those outputs in
    this directory. -y and non-interactive runs write in this directory. Status lines
    start with the clock in brackets, [ YYYY.MM.DD HH:MM:SS ].
  - Before each merge: if the planned output name, first-chapter filesystem time, and
    first-chapter media CreateDate disagree by more than two minutes, ask which date to
    use after the merge (1/2/3…); default is the oldest usable stamp (before 1990 ignored).
    [m] Merge all remaining asks that question for every remaining group first, then starts
    merging. -y picks the oldest without asking. After a successful merge: copy GPS / dates /
    Make/Model and title from the first chapter in one exiftool rewrite (progress from
    *_exiftool_tmp on large files), applying the date chosen earlier in that same rewrite
    when needed. For GoPro-style groups (not 70mai), also write a .gpx beside the merge
    via video-pgm-gopro-to-gpx.py (merged telemetry, or chapter telemetry if the merge
    has no gpmd stream); say when there is no telemetry / no GPS fix. Then merge-boundary
    times, size summary, optional per-seam terminal preview (asked one seam at a time;
    [a] skips the remaining seams in this file, [s] never plays seams again in this run),
    then every seam time in the output as H:MM:SS again, and optional deletion of the
    source chapter files (single-key Y/N/K/Q). [k] keeps input files for every late
    group in this run.
  - If the expected _concat output already exists: skip (default), redo merge [r],
    preview merge seams [p], or delete input chapters [d] (keeps merged output).
    A 70mai journey is finished only when a valid .gpx sits beside that file.
    If the GPX is missing and a GPSData*.txt log is available, the prompt asks
    to generate it. When more than one merged file has no GPX, one question
    offers to create only those GPX files. [G] is the default. [e] asks about
    each file. [n] skips them. [q] quits. The merged videos are not replaced.
    A merged file is included when its clips are no longer in the folder, as
    long as a GPSData*.txt log is in the places searched.
  - Output file per group: <first_chapter_stem>_concat_parts_<first>-<last>.mp4
    (timestamp from the first part; size-split/letter groups use 01-<N> for chapter count,
    e.g. …_GOPRO10_BLACK_concat_parts_01-06.mp4; Contour: …_Contour_concat_parts_01-NN.mp4).
    Legacy …_parts_*-*_concat.mp4 still recognized.
  - Other single files are listed as standalone; probable size-split sets are merge candidates.
  - Lists merged *_concat files when matching input chapters are not in the folder.
    A 70mai journey name is matched to NO* and EV* clips of that camera whose
    filename times fall from the journey start through the journey end.

mp4_merge lookup (merge mode):
  1. MP4_MERGE_BIN if set and executable
  2. /usr/local/bin (or MP4_MERGE_INSTALL_DIR): mp4_merge-linux64, …, mp4_merge
  3. ./mp4_merge-linux64, … in the current directory (interactive: install to /usr/local/bin,
     remove other copies on PATH and in the script directory)
  4. Same names in the script directory
  If none is found, merge mode asks to install mp4_merge. Time-chain groups can
  still use ffmpeg concat when the install is declined.

Environment:
  MP4_MERGE_BIN           Path to mp4_merge binary (overrides search paths).
  MP4_MERGE_INSTALL_DIR   Target directory for -u/--update (default: /usr/local/bin).
  MP4_MERGE_REPO          GitHub repo for releases (default: gyroflow/mp4-merge).
  PGM_READ_TIMEOUT        Seconds per single-key prompt; unset or 0 = wait forever.
                          Overridden by --read-timeout.
  PGM_SEAM_PREVIEW_BEFORE Seconds before each merge point in terminal preview (default: 2).
  PGM_SEAM_PREVIEW_AFTER  Seconds after each merge point in terminal preview (default: 2).
  PGM_SEAM_PREVIEW_WIDTH  Terminal tct width for seam preview (default: 100; empty = autodetect).
  PGM_SEAM_PREVIEW_HEIGHT Terminal tct height for seam preview (default: 40; empty = autodetect).
  PGM_JOIN_PREVIEW_BEFORE Seconds from the end of clip N in pre-merge [1] join preview (default: 2).
  PGM_JOIN_PREVIEW_AFTER  Seconds from the start of clip N+1 in pre-merge [1] join preview (default: 2).
  RENAME_EXIFTOOL / EXIFLOC / PGM_EXIFTOOL
                          exiftool for GoPro timelapse detection on _part_XX chains (same
                          default path as rename.sh when unset).
  PGM_PART_TIMELAPSE_GAP_RATIO_MIN / _MAX
                          Timelapse wall-clock gap ÷ playback duration (default 4.5–6.5;
                          ~8 min playback → ~40–45 min between chapter filename times).
  PGM_GOPRO_TIMELAPSE_FPS   Assumed output fps for Rate-interval ratio (default: 30).
  PGM_PART_TIMELAPSE_GAP_RATIO_TOLERANCE
                          Slack around interval×fps expected ratio (default: 0.35).
  PGM_PART_CHAPTER_TIME_MIN_GAP_SEC / PGM_PART_CHAPTER_TIME_MAX_GAP_SEC
                          When prev start + duration does not match next start, allow
                          a plain wall-clock gap between chapter start times
                          (default 300–3600s). PGM_PART_CHAPTER_12G_TIME_MAX_GAP_SEC
                          for ~12 GB chapters (default: same 3600, or size-split 12G max).
  PGM_PART_CHAPTER_MEDIA_TIME_DISAGREE_SEC
                          If media CreateDate and the filename start disagree by more
                          than this many seconds, sort/chain use CreateDate (default: 120).
  PGM_PART_CHAPTER_TIME_TOLERANCE_SEC
                          For _part_XX chains: slack when matching next start to
                          prev start + ffprobe duration (default: 180).
  PGM_SIZE_SPLIT_TIME_TOLERANCE_SEC
                          For size-split (no _part_XX) chains: same check (default: 2).
  PGM_CONTOUR_MIN_BYTES   Minimum size for a time-chain clip (default 10 MiB).
                          File size is otherwise ignored (bare / _NVenc_ / Contour+2).
  PGM_CONTOUR_TIME_TOLERANCE_SEC / PGM_CONTOUR_TIME_MAX_STOP_SEC
                          Time-chain confident links: next start vs prev start + duration
                          may be this many seconds early (default 30) or late (default 12).
  PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC
                          Gap-review window upper bound in seconds after
                          expected chapter end (default 45). Gaps from
                          MAX_STOP+1 … this value are listed for manual check.
  PGM_CONTOUR_SHORT_LEAD_RATIO
                          Refuse a time-chain link when prev duration < ratio × next
                          duration (default 0.5). Stops a short clip leading into a
                          much longer chapter (e.g. after a quick battery change).
  PGM_DASHCAM_MAX_GAP_SEC Max seconds between 70mai clip start times (default: 90).
                          Kept for older docs; chaining mainly uses
                          PGM_DASHCAM_MAX_HOLE_SEC.
  PGM_DASHCAM_MAX_HOLE_SEC
                          Max end→start pause (seconds) to keep two 70mai clips in
                          one journey (default: 5). A hole of this many seconds or
                          more is not suggested for merge.
  PGM_DASHCAM_EV_OVERLAP_TRIM
                          1 (default): cut the seconds an EV clip repeats from the end of
                          the previous 70mai clip. 0: join the clips as they are.
  PGM_DASHCAM_EV_OVERLAP_MAX_SEC
                          How far into an EV clip to look for the repeated picture
                          (default: 20 s).
  PGM_DASHCAM_SHORT_HOLE_SEC
                          A clip is short when the next filename starts this many
                          seconds after the video ends (default: 8). The last clip
                          of a journey is not treated as short.
  PGM_DASHCAM_DUAL_HOLE_SEC
                          Front and back must both show a hole at least this many
                          seconds (default: 10) near the same time before a 70mai
                          journey splits there (extra stop rule on top of MAX_HOLE).
  PGM_DASHCAM_DUAL_HOLE_ALIGN_SEC
                          How close the front and back holes must be in time to
                          count as the same stop (default: 60).
  PGM_DASHCAM_GPX_SEG_GAP_SEC
                          GPS points this far apart become a new GPX segment
                          (default: 8), so a hole in the video is a gap on the map.
  PGM_DASHCAM_LABEL       Make and model in 70mai journey filenames (default: 70mai-A510).
                          Spaces become hyphens.
  PGM_MERGE_TEMP          Temp directory for an off-disk merge (same as --temp-dir).
                          If unset: TMPDIR, then /tmp. Used only when it is anothe
                          disk, writable by you, and large enough for the output.
  TMPDIR                  Fallback temp directory when --temp-dir and PGM_MERGE_TEMP
                          are unset.
  MAX_LINE_LENGTH         Longest status line kept on one row (default: 200). The
                          real limit is the smaller of this and the terminal width.
  PGM_EXIFTOOL_PROGRESS_MIN_BYTES
                          Minimum output size before post-merge exiftool shows a
                          *_exiftool_tmp progress bar (default: 52428800 = 50 MiB).
  VIDEO_PGM_GOPRO_TO_GPX_PY
                          Path to video-pgm-gopro-to-gpx.py (default: next to this
                          script, or beside video-pgm-gopro-to-gpx.sh on PATH).

Examples:
  $(script_live_basename) -u
      Download mp4_merge into /usr/local/bin (recommended system location).

  cd /path/to/chapters && $(script_live_basename)
      Merge all chapter MP4s in that folder.

  $(script_live_basename) -- a.mp4 b.mp4
      Force-merge a.mp4 then b.mp4 in that order (skip chapter detection).

  $(script_live_basename) -- a.mp4 +2
      Force-merge a.mp4 and the next 2 MP4 names alphabetically in that folder.

  $(script_live_basename) --temp-dir /mnt/scratch
      Offer /mnt/scratch as the temporary merge disk when it has room.

  $(script_live_basename) --gps-dir /mnt/p/video/gps
      Also read GPSData*.txt from that directory and everything inside it.

  $(script_live_basename) -y
      Merge all chapter groups without prompts.

Upstream: https://github.com/gyroflow/mp4-merge
EOF
}

script_version() {
  local ver=unknown date=
  while IFS= read -r line; do
    if [[ "$line" =~ ^#\ ([0-9]{4}\.[0-9]{2}\.[0-9]{2})\ -\ v\.\ ([0-9]+(\.[0-9]+)*) ]]; then
      date="${BASH_REMATCH[1]}"
      ver="${BASH_REMATCH[2]}"
      break
    fi
  done < "$0"
  if [[ -n "$date" ]]; then
    printf '%s version %s (%s)\n' "$(script_live_basename)" "$ver" "$date"
  else
    printf '%s version %s\n' "$(script_live_basename)" "$ver"
  fi
}

# Print gyroflow/mp4-merge asset basename for this host (stdout) or return 1.
detect_mp4_merge_asset() {
  local os arch
  os=$(uname -s)
  arch=$(uname -m)
  case "$os" in
    Linux)
      case "$arch" in
        x86_64|amd64)     printf '%s\n' mp4_merge-linux64 ;;
        aarch64|arm64)    printf '%s\n' mp4_merge-linux-arm64 ;;
        i686|i386)        printf '%s\n' mp4_merge-linux32 ;;
        *) return 1 ;;
      esac
      ;;
    Darwin)
      case "$arch" in
        arm64)            printf '%s\n' mp4_merge-mac-arm64 ;;
        x86_64)           printf '%s\n' mp4_merge-mac64 ;;
        *) return 1 ;;
      esac
      ;;
    *)
      return 1
      ;;
  esac
}

mp4_merge_github_curl() {
  local url="$1"
  pgm_processing_begin
  "${SCRIPT_CURL_BIN:-/usr/bin/curl}" -fsSL --max-time 120 "${url}" 2>/dev/null
  pgm_processing_end
}

fetch_mp4_merge_latest_release_json() {
  mp4_merge_github_curl "https://api.github.com/repos/${MP4_MERGE_REPO}/releases/latest"
}

fetch_mp4_merge_all_releases_json() {
  mp4_merge_github_curl "https://api.github.com/repos/${MP4_MERGE_REPO}/releases?per_page=100"
}

release_tag_from_json() {
  printf '%s\n' "$1" | grep -m1 '"tag_name"' | sed 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/'
}

# Requires python3. Args: releases_json_file asset_name -> stdout digest hex (no sha256: prefix).
release_asset_digest_from_json() {
  local json_file="$1" asset="$2"
  python3 - "$asset" "$json_file" <<'PY'
import json, sys
asset, path = sys.argv[1], sys.argv[2]
with open(path, encoding="utf-8") as f:
    data = json.load(f)
for a in data.get("assets") or []:
    if a.get("name") == asset:
        d = (a.get("digest") or "").strip()
        if d.startswith("sha256:"):
            d = d[7:]
        print(d.lower())
        break
PY
}

# Requires python3. Args: releases_json_file asset_name sha256_hex -> stdout tag_name or nothing.
find_release_tag_for_asset_digest() {
  local json_file="$1" asset="$2" digest="$3"
  python3 - "$asset" "$digest" "$json_file" <<'PY'
import json, sys
asset, want, path = sys.argv[1], sys.argv[2].lower(), sys.argv[3]
with open(path, encoding="utf-8") as f:
    releases = json.load(f)
if isinstance(releases, dict):
    releases = [releases]
for rel in releases:
    tag = rel.get("tag_name") or ""
    for a in rel.get("assets") or []:
        if a.get("name") != asset:
            continue
        d = (a.get("digest") or "").strip().lower()
        if d.startswith("sha256:"):
            d = d[7:]
        if d == want:
            print(tag)
            raise SystemExit(0)
PY
}

file_sha256_hex() {
  local f="$1"
  sha256sum -- "$f" 2>/dev/null | awk '{print tolower($1)}'
}

resolve_mp4_merge_install_path() {
  local asset="$1"
  local dest="${MP4_MERGE_INSTALL_DIR}/${asset}"
  if [[ -f "$dest" ]]; then
    printf '%s\n' "$dest"
    return 0
  fi
    return 1
}

install_mp4_merge_asset() {
  local asset="$1" tag="$2"
  local dest tmp url
  mkdir -p "${MP4_MERGE_INSTALL_DIR}"
  dest="${MP4_MERGE_INSTALL_DIR}/${asset}"
  tmp="${dest}.tmp.$$"
  url="https://github.com/${MP4_MERGE_REPO}/releases/download/${tag}/${asset}"

  pgm_log_kv "Installing" "${asset} (${tag}) ..."
  pgm_log_kv "From" "${url}"
  pgm_log_kv "To" "${dest}"
  echo

  pgm_processing_begin
  if ! "${SCRIPT_CURL_BIN:-/usr/bin/curl}" -fsSL --max-time 600 -o "${tmp}" "${url}"; then
    pgm_processing_end
    rm -f "${tmp}"
    echo "$(pgm_ts) Download failed." >&2
    return 1
  fi
  pgm_processing_end
  chmod 755 "${tmp}"
  mv -f "${tmp}" "${dest}"

  if [[ "${asset}" != mp4_merge ]]; then
    ln -sf "${asset}" "${MP4_MERGE_INSTALL_DIR}/mp4_merge"
  fi

  local new_hash
  new_hash=$(file_sha256_hex "$dest")
  pgm_log_kv "Installed path" "${dest}"
  pgm_log_kv "SHA-256" "${new_hash}  (${tag})"
  if [[ -x "${dest}" ]]; then
    echo "$(pgm_ts) $(file -b "${dest}" 2>/dev/null || echo 'binary ready')"
  fi
  mp4_merge_collect_extras "$(mp4_merge_abs_path "$dest" 2>/dev/null || printf '%s' "$dest")"
  mp4_merge_remove_extras "$(mp4_merge_abs_path "$dest" 2>/dev/null || printf '%s' "$dest")"
  return 0
}

MP4_MERGE_ASSET_NAMES=(
  mp4_merge-linux64
  mp4_merge-linux-arm64
  mp4_merge-linux32
  mp4_merge-linux
  mp4_merge
)
MP4_MERGE_EXTRA_PATHS=()

mp4_merge_abs_path() {
  local p="$1"
  [[ -e "$p" || -L "$p" ]] || return 1
  if readlink -f -- "$p" &>/dev/null; then
    readlink -f -- "$p"
    return 0
  fi
  if command -v realpath >/dev/null 2>&1 && realpath -- "$p" &>/dev/null; then
    realpath -- "$p"
    return 0
  fi
  local dir base
  base=$(basename -- "$p")
  dir=$(cd "$(dirname -- "$p")" 2>/dev/null && pwd -P) || return 1
  printf '%s/%s\n' "$dir" "$base"
}

mp4_merge_dir_is_system_install() {
  local dir="$1" abs
  [[ -n "$dir" ]] || return 1
  if abs=$(mp4_merge_abs_path "${dir%/}/." 2>/dev/null); then
    dir="$abs"
  else
    dir="${dir%/}"
  fi
  [[ "$dir" == "${MP4_MERGE_INSTALL_DIR}" || "$dir" == "${MP4_MERGE_SYSTEM_DIR}" ]]
}

mp4_merge_path_in_system_dir() {
  local path="$1" dir abs
  abs=$(mp4_merge_abs_path "$path") || return 1
  dir=$(dirname -- "$abs")
  mp4_merge_dir_is_system_install "$dir"
}

mp4_merge_extra_already_listed() {
  local candidate="$1" existing
  for existing in "${MP4_MERGE_EXTRA_PATHS[@]}"; do
    [[ "$existing" == "$candidate" ]] && return 0
  done
  return 1
}

mp4_merge_extra_add() {
  local f="$1" skip_abs="${2:-}"
  local abs
  [[ -e "$f" || -L "$f" ]] || return 0
  abs=$(mp4_merge_abs_path "$f") || return 0
  mp4_merge_path_in_system_dir "$abs" && return 0
  [[ -n "$skip_abs" && "$abs" == "$skip_abs" ]] && return 0
  mp4_merge_extra_already_listed "$abs" && return 0
  MP4_MERGE_EXTRA_PATHS+=("$abs")
}

# Collect mp4_merge binaries outside MP4_MERGE_INSTALL_DIR (PATH, cwd, script dir).
mp4_merge_collect_extras() {
  local skip_abs="${1:-}"
  local dir name p path_dirs
  MP4_MERGE_EXTRA_PATHS=()
  if [[ -n "${PATH:-}" ]]; then
    IFS=':' read -r -a path_dirs <<< "$PATH"
    for dir in "${path_dirs[@]}"; do
      [[ -n "$dir" ]] || continue
      [[ -d "$dir" ]] || continue
      mp4_merge_dir_is_system_install "$dir" && continue
      for name in "${MP4_MERGE_ASSET_NAMES[@]}"; do
        mp4_merge_extra_add "${dir}/${name}" "$skip_abs"
      done
    done
  fi
  if [[ -n "${SCRIPT_DIR:-}" ]] && ! mp4_merge_dir_is_system_install "${SCRIPT_DIR}"; then
    for name in "${MP4_MERGE_ASSET_NAMES[@]}"; do
      mp4_merge_extra_add "${SCRIPT_DIR}/${name}" "$skip_abs"
    done
  fi
  for name in "${MP4_MERGE_ASSET_NAMES[@]}"; do
    mp4_merge_extra_add "./${name}" "$skip_abs"
  done
}

mp4_merge_print_extra_locations() {
  local p
  (( ${#MP4_MERGE_EXTRA_PATHS[@]} > 0 )) || return 0
  echo "  Other copies (will be removed when installed to ${MP4_MERGE_INSTALL_DIR}):"
  for p in "${MP4_MERGE_EXTRA_PATHS[@]}"; do
    printf '    %s\n' "$p"
  done
}

mp4_merge_remove_extras() {
  local keep_abs="${1:-}"
  local p dir d removed=0
  local -a rm_dirs=()
  for p in "${MP4_MERGE_EXTRA_PATHS[@]}"; do
    [[ -n "$keep_abs" && "$p" == "$keep_abs" ]] && continue
    [[ -e "$p" || -L "$p" ]] || continue
    dir=$(dirname -- "$p")
    if rm -f -- "$p"; then
      pgm_log_kv "Removed" "$p"
      (( removed++ )) || true
      rm_dirs+=("$dir")
    else
      echo "$(pgm_ts) Could not remove: ${p}" >&2
    fi
  done
  for dir in "${rm_dirs[@]}"; do
    mp4_merge_dir_is_system_install "$dir" && continue
    for name in "${MP4_MERGE_ASSET_NAMES[@]}"; do
      [[ -e "${dir}/${name}" || -L "${dir}/${name}" ]] && continue 2
    done
    if [[ -e "${dir}/mp4_merge" || -L "${dir}/mp4_merge" ]]; then
      if rm -f -- "${dir}/mp4_merge"; then
        pgm_log_kv "Removed" "${dir}/mp4_merge"
        (( removed++ )) || true
      fi
    fi
  done
  (( removed > 0 )) || true
}

mp4_merge_install_dir_writable() {
  local dir="${1:-${MP4_MERGE_INSTALL_DIR}}"
  [[ -n "$dir" ]] || return 1
  if [[ ! -d "$dir" ]]; then
    mkdir -p "$dir" 2>/dev/null || return 1
  fi
  [[ -w "$dir" ]]
}

# Move or copy a local mp4_merge binary into MP4_MERGE_INSTALL_DIR (and symlink mp4_merge).
mp4_merge_install_local_binary() {
  local src="$1"
  local base dest di
  base=$(basename "$src")
  dest="${MP4_MERGE_INSTALL_DIR}/${base}"
  dir="${MP4_MERGE_INSTALL_DIR}"
  if ! mp4_merge_install_dir_writable "$dir"; then
    echo "$(pgm_ts) Cannot write to ${dir} (try: sudo $(script_live_basename) -u)." >&2
    return 1
  fi
  if ! mv -f -- "$src" "$dest" 2>/dev/null; then
    if ! cp -f -- "$src" "$dest"; then
      echo "$(pgm_ts) Failed to install ${base} into ${dir}." >&2
      return 1
    fi
    rm -f -- "$src"
  fi
  chmod 755 "$dest"
  if [[ "$base" != mp4_merge ]]; then
    ln -sf "$base" "${dir}/mp4_merge"
  fi
  pgm_log_kv "Installed path" "${dest}"
  printf '%s\n' "$dest"
  return 0
}

mp4_merge_print_not_found_help() {
  echo "$(pgm_ts) mp4_merge not found." >&2
  echo "$(pgm_ts) Install to ${MP4_MERGE_INSTALL_DIR} (recommended):" >&2
  echo "$(pgm_ts)   $(script_live_basename) -u" >&2
  if ! mp4_merge_install_dir_writable "${MP4_MERGE_INSTALL_DIR}" 2>/dev/null; then
    echo "$(pgm_ts)   (directory not writable — use sudo for -u)" >&2
  fi
  echo "$(pgm_ts) Or set MP4_MERGE_BIN=/path/to/mp4_merge" >&2
}

# When mp4_merge is missing, ask whether to download/install it now (reuses update_mp4_merge).
# Returns 0 if the user agreed and the install ran, 1 if declined, 2 if quit.
prompt_install_mp4_merge_now() {
  local rc prev_yes

  if (( ! DO_YES )) && (( script_is_run_interactively )); then
    echo
    pgm_print_question "Install mp4_merge now?"
    pgm_arrow_menu y \
      "y|Yes — download and install mp4_merge to ${MP4_MERGE_INSTALL_DIR}" \
      "n|No — do not install" \
      "q|Quit"
    case "$REPLY" in
      y) ;;
      n) echo "$(pgm_ts) Not installing mp4_merge."; return 1 ;;
      q) echo "$(pgm_ts) Quit."; return 2 ;;
    esac
  fi

  # Auto-confirm the update prompt for the missing case (we already asked above).
  prev_yes=$DO_YES
  DO_YES=1
  update_mp4_merge
  rc=$?
  DO_YES=$prev_yes
  return $rc
}

# If merger is outside /usr/local/bin, offer install there and remove PATH/script/cwd copies.
resolve_merger_path_for_merge() {
  local merger="$1"
  local base choice dest dest_abs
  if mp4_merge_path_in_system_dir "$merger"; then
    printf '%s\n' "$merger"
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    printf '%s\n' "$merger"
    return 0
  fi
  if [[ "$merger" == ./* ]]; then
    base="${merger#./}"
    pgm_log_kv "mp4_merge in current directory" "$(pwd)/${base}"
  else
    pgm_log_kv "mp4_merge found outside" "${MP4_MERGE_INSTALL_DIR}" "$merger"
  fi
  echo "  Recommended location: ${MP4_MERGE_INSTALL_DIR}/"
  mp4_merge_collect_extras ""
  mp4_merge_print_extra_locations
  if ! mp4_merge_install_dir_writable "${MP4_MERGE_INSTALL_DIR}"; then
    echo "  (${MP4_MERGE_INSTALL_DIR} is not writable — use sudo $(script_live_basename) -u)"
  fi
  echo
  pgm_print_question "Install mp4_merge to ${MP4_MERGE_INSTALL_DIR}?"
  pgm_arrow_menu y \
    "y|Install to ${MP4_MERGE_INSTALL_DIR} and remove other copies" \
    "n|Keep using: ${merger}" \
    "q|Quit"
  choice="$REPLY"
  case "$choice" in
    y)
      dest=$(mp4_merge_install_local_binary "$merger") || return 1
      dest_abs=$(mp4_merge_abs_path "$dest" 2>/dev/null || printf '%s' "$dest")
      mp4_merge_collect_extras "$dest_abs"
      mp4_merge_remove_extras "$dest_abs"
      echo "$(pgm_ts) mp4_merge is now at ${dest}"
      printf '%s\n' "$dest"
      return 0
      ;;
    n)
      printf '%s\n' "$merger"
      return 0
      ;;
    q)
      echo "$(pgm_ts) Quit."
      return 2
      ;;
  esac
}

# Sets REPLY to: install | keep | quit
prompt_mp4_merge_update_action() {
  local state="$1"
  REPLY=keep
  if (( DO_YES )); then
    case "$state" in
      missing|outdated|unknown) REPLY=install ;;
      latest) REPLY=keep ;;
    esac
    return 0
  fi
  if (( ! script_is_run_interactively )); then
    case "$state" in
      missing|outdated|unknown) REPLY=install ;;
      latest)
        echo "$(pgm_ts) Already on latest release; skipping download (use -y only for merge mode)."
        REPLY=keep
        ;;
    esac
    return 0
  fi
  local choice
  case "$state" in
    missing)
      echo
      pgm_print_question "mp4_merge not installed"
      pgm_arrow_menu y \
        "y|Download and install to ${MP4_MERGE_INSTALL_DIR}" \
        "n|Cancel" \
        "q|Quit"
      ;;
    latest)
      echo
      pgm_print_question "Already on latest release"
      pgm_arrow_menu n \
        "n|Keep current install" \
        "y|Re-download and replace anyway" \
        "q|Quit"
      ;;
    outdated)
      echo
      pgm_print_question "Update available"
      pgm_arrow_menu y \
        "y|Replace with latest release" \
        "n|Keep current install" \
        "q|Quit"
      ;;
    unknown)
      echo
      pgm_print_question "Installed hash unknown on GitHub"
      pgm_arrow_menu y \
        "y|Replace with latest release from GitHub" \
        "n|Keep current file" \
        "q|Quit"
      ;;
    *)
      REPLY=keep
      return 0
      ;;
  esac
  choice="$REPLY"
  case "$state:$choice" in
    missing:y)  REPLY=install; return 0 ;;
    missing:n)  REPLY=keep; echo "$(pgm_ts) Install cancelled."; return 0 ;;
    latest:n)   REPLY=keep; return 0 ;;
    latest:y)   REPLY=install; return 0 ;;
    outdated:y) REPLY=install; return 0 ;;
    outdated:n) REPLY=keep; echo "$(pgm_ts) Keeping current install."; return 0 ;;
    unknown:y)  REPLY=install; return 0 ;;
    unknown:n)  REPLY=keep; echo "$(pgm_ts) Keeping current file."; return 0 ;;
    *:q)        REPLY=quit; return 0 ;;
    *)          REPLY=keep; return 0 ;;
  esac
}

update_mp4_merge() {
  local asset tag dest install_path local_hash local_tag latest_json releases_json
  local latest_tag latest_digest json_tmp releases_tmp state

  check_if_installed curl
  if ! command -v python3 >/dev/null 2>&1; then
    echo "$(pgm_ts) python3 is required for release hash lookup (install python3)." >&2
    return 1
  fi
  if ! command -v sha256sum >/dev/null 2>&1; then
    echo "$(pgm_ts) sha256sum is required to verify mp4_merge binaries." >&2
    return 1
  fi

  if ! asset=$(detect_mp4_merge_asset); then
    echo "$(pgm_ts) Unsupported OS/arch for mp4_merge: $(uname -s) $(uname -m)" >&2
    return 1
  fi

  json_tmp=$(mktemp)
  releases_tmp=$(mktemp)
  # Embed paths when trap is set: on RETURN, locals are gone under nounset.
  trap "rm -f -- $(printf '%q' "$json_tmp") $(printf '%q' "$releases_tmp")" RETURN

  latest_json=$(fetch_mp4_merge_latest_release_json) || {
    echo "$(pgm_ts) Failed to fetch latest release from GitHub." >&2
    return 1
  }
  printf '%s' "$latest_json" >"${json_tmp}"
  latest_tag=$(release_tag_from_json "$latest_json")
  latest_digest=$(release_asset_digest_from_json "${json_tmp}" "${asset}")
  if [[ -z "$latest_tag" || -z "$latest_digest" ]]; then
    echo "$(pgm_ts) Could not read latest release metadata for ${asset}." >&2
    return 1
  fi

  releases_json=$(fetch_mp4_merge_all_releases_json) || {
    echo "$(pgm_ts) Failed to fetch release list from GitHub." >&2
    return 1
  }
  printf '%s' "$releases_json" >"${releases_tmp}"

  pgm_log_kv "Machine asset" "${asset}"
  pgm_log_kv "Install directory" "${MP4_MERGE_INSTALL_DIR}  (recommended: ${MP4_MERGE_SYSTEM_DIR})"
  if ! mp4_merge_install_dir_writable "${MP4_MERGE_INSTALL_DIR}"; then
    echo "$(pgm_ts) Install directory is not writable — run with sudo or set MP4_MERGE_INSTALL_DIR." >&2
  fi
  pgm_log_kv "Latest on GitHub" "${latest_tag}"
  pgm_log_kv "Latest SHA-256" "${latest_digest}"
  echo

  if install_path=$(resolve_mp4_merge_install_path "$asset"); then
    local_hash=$(file_sha256_hex "$install_path")
    local_tag=$(find_release_tag_for_asset_digest "${releases_tmp}" "${asset}" "${local_hash}" 2>/dev/null || true)
    pgm_log_kv "Installed file" "${install_path}"
    pgm_log_kv "Installed SHA-256" "${local_hash}"
    if [[ -n "$local_tag" ]]; then
      pgm_log_kv "Installed version" "${local_tag}  (matched GitHub release by hash)"
    else
      pgm_log_kv "Installed version" "unknown  (hash not found in GitHub releases)"
    fi
    pgm_log_kv "Installed size" "$(format_bytes_human "$(file_size_bytes "$install_path")")"
    echo
    if [[ "$local_hash" == "$latest_digest" ]]; then
      state=latest
    elif [[ -n "$local_tag" ]]; then
      state=outdated
    else
      state=unknown
    fi
  else
    pgm_log_kv "Installed file" "not found"
    echo
    state=missing
  fi

  prompt_mp4_merge_update_action "$state"
  case "$REPLY" in
    install)
      install_mp4_merge_asset "$asset" "$latest_tag"
      return $?
      ;;
    keep)
      pgm_log_kv "Action" "Keeping current install."
      return 0
      ;;
    quit)
      echo "$(pgm_ts) Quit."
      return 0
      ;;
  esac
}

find_merger_in_dir() {
  local dir="$1" name
  [[ -n "$dir" ]] || return 1
  for name in "${MP4_MERGE_ASSET_NAMES[@]}"; do
    if [[ -x "${dir}/${name}" ]]; then
      printf '%s\n' "${dir}/${name}"
      return 0
    fi
  done
  return 1
}

find_merger() {
  local name
  if [[ -n "${MP4_MERGE_BIN:-}" && -x "${MP4_MERGE_BIN}" ]]; then
    printf '%s\n' "${MP4_MERGE_BIN}"
    return 0
  fi
  find_merger_in_dir "${MP4_MERGE_INSTALL_DIR}" && return 0
  if [[ "${MP4_MERGE_SYSTEM_DIR}" != "${MP4_MERGE_INSTALL_DIR}" ]]; then
    find_merger_in_dir "${MP4_MERGE_SYSTEM_DIR}" && return 0
  fi
  for name in "${MP4_MERGE_ASSET_NAMES[@]}"; do
    if [[ -x "./${name}" ]]; then
      printf '%s\n' "./${name}"
      return 0
    fi
  done
  find_merger_in_dir "${SCRIPT_DIR}" && return 0
  return 1
}

# Set by do_merge; used by trap on Ctrl-C to drop a partial output file.
VIDEO_MERGE_OUT_FILE=""
# Temp directory holding an in-progress off-disk merge (empty when writing in place).
MERGE_TMP_DIR=""
# Set when the user keeps one temp directory for every later merge in this run.
MERGE_TEMP_FOR_RUN=""
# 1 when later merges in this run write in the current directory.
MERGE_IN_PLACE_FOR_RUN=0
# 1 when seam preview stays off for the rest of this run.
SEAM_PREVIEW_SKIP_RUN=0
# 1 when pre-merge join preview ([1]) stays off for the rest of this run.
JOIN_PREVIEW_SKIP_RUN=0
# Path of the current …_DELETE_ME.mp4 join-preview stitch (removed after play unless repeating).
PGM_JOIN_PREVIEW_FILE=""
# 1 when input chapter files stay for the rest of this run.
KEEP_INPUTS_FOR_RUN=0
# 1 when groups that are already merged are not asked about again this run.
SKIP_MERGED_PROMPTS=0
# Hybrid start-time cache: path → epoch; path → name|media (which source won).
declare -A PGM_HYBRID_START_EPOCH=()
declare -A PGM_HYBRID_START_SRC=()
PGM_HYBRID_START_MEDIA_N=0
# CreateDate / Media UID / ffprobe caches for the chapter-plan pass (path → value; empty = known miss).
declare -A PGM_MEDIA_CREATEDATE_EPOCH=()
declare -A PGM_GOPRO_MEDIA_UID=()
declare -A PGM_FFPROBE_DUR_CACHE=()
# Panasonic HC-X handheld check (path → 1 / 0), from filename or exiftool Device Manufacturer/Model.
declare -A PGM_PANASONIC_HCX_CACHE=()
# Panasonic metadata cache (path → manufacturer<TAB>model). Empty value means a known miss.
declare -A PGM_PANASONIC_META_CACHE=()
# 1 while a \r progress line is active on stdout (tty).
PGM_PROGRESS_ACTIVE=0
PGM_READ_TIMEOUT_CLI=0
PGM_SCRIPT_START_NS=""
PGM_PROCESSING_SEC=0
PGM_PROCESSING_SLICE_START=""

pgm_ts() {
  date '+[ %Y.%m.%d %H:%M:%S ]'
}

# Interactive prompts: green question text; bold yellow for 70mai EV* event highlights;
# timestamp from pgm_ts stays uncolored (white/normal).
PGM_USE_COLORS=0
PGM_C_G=""
PGM_C_Y=""
PGM_C_0=""

pgm_init_colors() {
  PGM_C_G=""
  PGM_C_Y=""
  PGM_C_0=""
  if (( PGM_USE_COLORS )) && [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
    PGM_C_G=$'\033[32m'
    PGM_C_Y=$'\033[1;33m'
    PGM_C_0=$'\033[0m'
  else
    PGM_USE_COLORS=0
  fi
  SCRIPT_USE_COLORS=${PGM_USE_COLORS:-0}
  if declare -F script_colors_init >/dev/null 2>&1; then
    script_colors_init
  fi
}

# True when basename is a 70mai EV* event clip (emergency/impact recording).
pgm_is_ev_clip_basename() {
  local base="${1##*/}"
  [[ "$base" =~ ^[Ee][Vv][0-9]{8}-[0-9]{6}-[0-9]{6}[A-Za-z]\.[Mm][Pp]4$ ]]
}

# Short tag for a join between $1 (left) and $2 (right) when either side is an EV* event clip.
# Prints the tag and returns 0 when EV is involved; prints nothing and returns 1 otherwise.
pgm_ev_join_tag() {
  local left_ev=0 right_ev=0
  pgm_is_ev_clip_basename "${1:-}" && left_ev=1
  pgm_is_ev_clip_basename "${2:-}" && right_ev=1
  if (( right_ev )); then
    printf '[EV event clip — may repeat end of previous clip]'
    return 0
  elif (( left_ev )); then
    printf '[EV event clip]'
    return 0
  fi
  return 1
}

# One-line explanation printed under a per-join / per-seam header when EV* is involved.
pgm_ev_join_detail_line() {
  local left_ev=0 right_ev=0
  pgm_is_ev_clip_basename "${1:-}" && left_ev=1
  pgm_is_ev_clip_basename "${2:-}" && right_ev=1
  if (( right_ev )); then
    printf 'EV event clip (70mai emergency recording — pre-roll overlap is checked and trimmed)'
    return 0
  elif (( left_ev )); then
    printf 'EV event clip (70mai emergency/impact recording)'
    return 0
  fi
  return 1
}

# Legend line shown under a join/seam list when at least one row involves an EV* clip.
pgm_print_ev_join_legend() {
  if (( PGM_USE_COLORS )); then
    printf '  %sYellow = join involves a 70mai EV* event clip (emergency/impact recording;%s\n' "$PGM_C_Y" "$PGM_C_0"
    printf '  %swhen EV is on the right, the camera\x27s pre-roll overlap is trimmed at the join).%s\n' "$PGM_C_Y" "$PGM_C_0"
  else
    echo "  [EV] = join involves a 70mai EV* event clip (emergency/impact recording;"
    echo "  when EV is on the right, the camera's pre-roll overlap is trimmed at the join)."
  fi
}

# Timestamp (normal) + question text (green when colors on).
pgm_print_question() {
  if (( PGM_USE_COLORS )); then
    printf '%s %s%s%s\n' "$(pgm_ts)" "$PGM_C_G" "$*" "$PGM_C_0"
  else
    printf '%s %s\n' "$(pgm_ts)" "$*"
  fi
}

# Menu option line; highlight "(default)" / ", default)" in green when colors are on.
pgm_echo_option() {
  local line="$*"
  if (( PGM_USE_COLORS )); then
    if [[ "$line" == *'(default)'* ]]; then
      line="${line//(default)/${PGM_C_G}(default)${PGM_C_0}}"
    elif [[ "$line" == *', default)'* ]]; then
      line="${line//, default)/, ${PGM_C_G}default${PGM_C_0})}"
    fi
  fi
  printf '%s\n' "$line"
}

# True when allowed keys include y and n but not digit 1 or 2 (so 1/2 can mean yes/no).
pgm_yn_digit_aliases_ok() {
  local a="$1"
  [[ "$a" == *y* && "$a" == *n* ]] || return 1
  [[ "$a" != *1* && "$a" != *2* ]] || return 1
  return 0
}

# Ask once at startup. Default Yes. -y / non-interactive → colors off (cleaner logs).
pgm_ask_colors() {
  if [[ -n "${PGM_SUBDIR_CHILD:-}" ]]; then
    # Folder child run: keep the colour choice the parent run made.
    pgm_init_colors
    return 0
  fi
  PGM_USE_COLORS=0
  pgm_init_colors
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  if [[ ! -t 1 ]] || [[ -n "${NO_COLOR:-}" ]]; then
    return 0
  fi
  PGM_USE_COLORS=1
  pgm_init_colors
  echo
  pgm_print_question "Use colors in the terminal?"
  pgm_arrow_menu y \
    "y|Yes" \
    "n|No" \
    "q|Quit"
  case "$REPLY" in
    y) PGM_USE_COLORS=1 ;;
    n) PGM_USE_COLORS=0 ;;
    q)
      echo "$(pgm_ts) Quit."
      return_code=0
      . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
      exit 0
      ;;
  esac
  pgm_init_colors
}

# Prefer shared script_arrow_menu from _script_header.sh; sync colors for highlights.
pgm_arrow_menu() {
  local def_key="${1:-}" item key label allowed="" mark
  if declare -F script_arrow_menu >/dev/null 2>&1; then
    SCRIPT_USE_COLORS=${PGM_USE_COLORS:-0}
    if declare -F script_colors_init >/dev/null 2>&1; then
      script_colors_init
    fi
    script_arrow_menu "$@"
    return $?
  fi
  shift
  for item in "$@"; do
    key="${item%%|*}"
    label="${item#*|}"
    allowed+="${key,,}"
    mark=""
    if [[ "${key,,}" == "${def_key,,}" && "$label" != *'(default)'* ]]; then
      mark=" (default)"
    fi
    pgm_echo_option "  [${key^^}] ${label}${mark}"
  done
  echo
  pgm_read_key_choice "Choice: " "$def_key" "$allowed"
}

# Timestamp + fixed-width label + value (labels align in status blocks).
pgm_log_kv() {
  local label="$1"
  shift
  pgm_progress_end
  printf '%s %-*s  %s\n' "$(pgm_ts)" 26 "${label}:" "$*"
}

# Finish a rewriting progress line (newline) if one is open.
pgm_progress_end() {
  if (( PGM_PROGRESS_ACTIVE )); then
    PGM_PROGRESS_ACTIVE=0
    printf '\n'
  fi
}

# One-line progress that rewrites on a tty: "phase  i/n  basename".
# Phase label and i/n are column-aligned (phase width 16; i and n padded to ${#n}).
# Non-tty: a new line about every 8 steps (or on the last).
pgm_progress_update() {
  local phase="$1" i="$2" n="$3" name="${4:-}"
  local width msg room base nw=${#3} pw=16
  [[ "$i" =~ ^[0-9]+$ && "$n" =~ ^[0-9]+$ ]] || return 0
  (( n > 0 )) || return 0
  (( nw < 1 )) && nw=1
  base="${name##*/}"
  if [[ -t 1 ]]; then
    width="$(pgm_effective_line_width)"
    printf -v msg '%s %-*s  %*d/%*d' "$(pgm_ts)" "$pw" "$phase" "$nw" "$i" "$nw" "$n"
    if [[ -n "$base" ]]; then
      room=$(( width - ${#msg} - 2 ))
      if (( room < 12 )); then
        room=12
      fi
      if (( ${#base} > room )); then
        base="…${base: -$(( room - 1 ))}"
      fi
      msg+="  ${base}"
    fi
    if (( ${#msg} > width )); then
      msg="${msg:0:width}"
    fi
    printf '\r%s\033[K' "$msg"
    PGM_PROGRESS_ACTIVE=1
    if (( i >= n )); then
      pgm_progress_end
    fi
  else
    if (( i == 1 || i == n || i % 8 == 0 )); then
      if [[ -n "$base" ]]; then
        printf '%s %-*s  %*d/%*d  %s\n' "$(pgm_ts)" "$pw" "$phase" "$nw" "$i" "$nw" "$n" "$base"
      else
        printf '%s %-*s  %*d/%*d\n' "$(pgm_ts)" "$pw" "$phase" "$nw" "$i" "$nw" "$n"
      fi
    fi
  fi
}

# Fixed-width label + value for the run summary. No clock on these lines.
pgm_summary_kv() {
  local label="$1"
  shift
  printf '  %-*s  %s\n' 18 "${label}:" "$*"
}

# Command line that reproduces this run (flags given plus resolved seam-preview values).
pgm_print_run_settings_equivalent_cli() {
  local cmd="" out="" p q_di
  local -a parts=()

  if declare -F script_live_basename >/dev/null 2>&1; then
    cmd="$(script_live_basename)"
  elif [[ -n "${SCRIPT_SELF_LIVE_PATH:-}" ]]; then
    cmd="$(basename -- "${SCRIPT_SELF_LIVE_PATH}")"
  else
    cmd="$(basename -- "${BASH_SOURCE[0]:-$0}")"
  fi
  [[ -n "$cmd" ]] || cmd="video-pgm-merge-and-make-gpx.sh"

  (( DO_UPDATE )) && parts+=("--update")
  (( DO_YES )) && parts+=("--yes")
  pgm_read_timeout_is_limited && parts+=("--read-timeout" "$PGM_READ_TIMEOUT")
  parts+=("--seam-before" "$PGM_SEAM_PREVIEW_BEFORE")
  parts+=("--seam-after" "$PGM_SEAM_PREVIEW_AFTER")
  if [[ -n "${PGM_MERGE_TEMP:-}" ]]; then
    parts+=("--temp-dir" "$PGM_MERGE_TEMP")
  fi
  for p in "${GPS_DIRS[@]}"; do
    parts+=("--gps-dir" "$p")
  done
  if (( FORCE_MERGE )) && (( ${#FORCE_MERGE_FILES[@]} > 0 )); then
    parts+=("--")
    if (( FORCE_MERGE_PLUS_N > 0 )); then
      parts+=("${FORCE_MERGE_FILES[0]}" "+${FORCE_MERGE_PLUS_N}")
    else
      for p in "${FORCE_MERGE_FILES[@]}"; do
        parts+=("$p")
      done
    fi
  fi

  out="$(printf '%q' "$cmd")"
  for p in "${parts[@]}"; do
    out+=" $(printf '%q' "$p")"
  done

  q_dir="$(printf '%q' "$PWD")"
  printf '  %-21s%s\n' "Equivalent CLI:" "cd $q_dir && $out"
}

# Always-on startup summary (same idea as rename.sh / par2-pgm-check.sh).
pgm_print_run_settings() {
  echo
  echo "=== Run settings ==="

  if (( DO_UPDATE )); then
    echo "  -u/--update:         given (install or update mp4_merge, then exit)"
  else
    echo "  -u/--update:         not given"
  fi

  if (( DO_YES )); then
    echo "  -y/--yes:            given (accept defaults; merge without per-group prompts)"
  else
    echo "  -y/--yes:            not given (prompt per mergeable group)"
  fi

  if (( FORCE_MERGE )); then
    if (( FORCE_MERGE_PLUS_N > 0 )); then
      printf '  %-21s%s\n' "Files:" \
        "given (${FORCE_MERGE_FILES[0]##*/} +${FORCE_MERGE_PLUS_N} → ${#FORCE_MERGE_FILES[@]} files, alphabetical next)"
    else
      printf '  %-21s%s\n' "Files:" "given (${#FORCE_MERGE_FILES[@]} — forced merge in this order)"
    fi
  else
    printf '  %-21s%s\n' "Files:" "not given (scan *.mp4 in this directory)"
  fi

  if (( PGM_READ_TIMEOUT_CLI )); then
    if pgm_read_timeout_is_limited; then
      printf '  %-21s%s\n' "--read-timeout:" "given (${PGM_READ_TIMEOUT}s per key, then default choice)"
    else
      printf '  %-21s%s\n' "--read-timeout:" "given (${PGM_READ_TIMEOUT} — wait for keypress)"
    fi
  elif pgm_read_timeout_is_limited; then
    printf '  %-21s%s\n' "--read-timeout:" "not given (env PGM_READ_TIMEOUT=${PGM_READ_TIMEOUT}s)"
  else
    printf '  %-21s%s\n' "--read-timeout:" "not given (wait for keypress)"
  fi

  if (( PGM_SEAM_BEFORE_CLI )); then
    printf '  %-21s%s\n' "--seam-before:" "given (${PGM_SEAM_PREVIEW_BEFORE}s before each seam)"
  elif (( PGM_SEAM_BEFORE_FROM_ENV )); then
    printf '  %-21s%s\n' "--seam-before:" "${PGM_SEAM_PREVIEW_BEFORE}s (env PGM_SEAM_PREVIEW_BEFORE)"
  else
    printf '  %-21s%s\n' "--seam-before:" "${PGM_SEAM_PREVIEW_BEFORE}s (default)"
  fi

  if (( PGM_SEAM_AFTER_CLI )); then
    printf '  %-21s%s\n' "--seam-after:" "given (${PGM_SEAM_PREVIEW_AFTER}s after each seam)"
  elif (( PGM_SEAM_AFTER_FROM_ENV )); then
    printf '  %-21s%s\n' "--seam-after:" "${PGM_SEAM_PREVIEW_AFTER}s (env PGM_SEAM_PREVIEW_AFTER)"
  else
    printf '  %-21s%s\n' "--seam-after:" "${PGM_SEAM_PREVIEW_AFTER}s (default)"
  fi

  if (( PGM_MERGE_TEMP_CLI )); then
    printf '  %-21s%s\n' "--temp-dir:" "given (${PGM_MERGE_TEMP})"
  elif (( PGM_MERGE_TEMP_FROM_ENV )); then
    printf '  %-21s%s\n' "--temp-dir:" "${PGM_MERGE_TEMP} (env PGM_MERGE_TEMP)"
  elif [[ -n "${TMPDIR:-}" ]]; then
    printf '  %-21s%s\n' "--temp-dir:" "${TMPDIR} (env TMPDIR)"
  else
    printf '  %-21s%s\n' "--temp-dir:" "/tmp (default)"
  fi

  printf '  %-21s%sx%s (env PGM_SEAM_PREVIEW_WIDTH/HEIGHT)\n' \
    "Seam preview size:" "${PGM_SEAM_PREVIEW_WIDTH:-auto}" "${PGM_SEAM_PREVIEW_HEIGHT:-auto}"
  printf '  %-21s%s\n' "Work dir:" "$PWD"
  dashcam_print_run_settings_gps_dirs
  pgm_print_run_settings_equivalent_cli
  pgm_print_ffmpeg_box
}

# Draw lines in an ada box when boxes is installed, otherwise a plain frame.
pgm_print_box_lines() {
  local -a lines=("$@")
  local line width=0 ba
  if (( ${#lines[@]} == 0 )); then
    return 0
  fi
  if type -fP boxes >/dev/null 2>&1; then
    printf '%s\n' "${lines[@]}" | boxes -a c -d ada-box
    return 0
  fi
  for line in "${lines[@]}"; do
    (( ${#line} > width )) && width=${#line}
  done
  bar="$(printf '%*s' "$((width + 2))" '' | tr ' ' '-')"
  echo "+${bar}+"
  for line in "${lines[@]}"; do
    printf '| %-*s |\n' "$width" "$line"
  done
  echo "+${bar}+"
}

# Wait for Enter (full line). No wait with -y or when not interactive.
pgm_pause_enter() {
  local prompt="${1:-Press Enter to continue… }"
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  pgm_progress_end
  printf '%s %s' "$(pgm_ts)" "$prompt"
  flush_stdin
  if pgm_read_timeout_is_limited && [[ "$PGM_READ_TIMEOUT" =~ ^[0-9]+$ ]] && (( PGM_READ_TIMEOUT > 0 )); then
    read -t "$PGM_READ_TIMEOUT" -r _ || true
  else
    read -r _ || true
  fi
  echo
}

# Boxed notice that GoPro GPX extract was skipped; pause so it is not missed.
pgm_notice_gopro_gpx_helper_missing() {
  local kind="$1"  # py | python3
  local -a lines=()
  pgm_progress_end
  echo
  case "$kind" in
    py)
      lines=(
        "GoPro GPX helper missing"
        ""
        "video-pgm-gopro-to-gpx.py was not found."
        "Install it next to this script (or beside video-pgm-gopro-to-gpx.sh)."
        "Merge continues; no .gpx will be written for this group."
      )
      ;;
    python3)
      lines=(
        "python3 not found"
        ""
        "Cannot run video-pgm-gopro-to-gpx.py without python3."
        "Merge continues; no .gpx will be written for this group."
      )
      ;;
    *)
      lines=("GoPro GPX skipped" "" "$kind")
      ;;
  esac
  pgm_print_box_lines "${lines[@]}"
  echo
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    echo "$(pgm_ts) Continuing without a GoPro GPX (-y / non-interactive)."
    return 0
  fi
  pgm_pause_enter "Press Enter to continue without a GoPro GPX… "
}

# Encoders this ffmpeg binary can run on a GPU. Empty means the build has none.
pgm_ffmpeg_capture() {
  ffmpeg "$@" 2>&1 || true
}

pgm_ffmpeg_gpu_encoder_line() {
  local list name out=""
  local -a want=(
    hevc_nvenc h264_nvenc
    hevc_vaapi h264_vaapi
    hevc_qsv h264_qsv
    hevc_amf h264_amf
  )
  list="$(pgm_ffmpeg_capture -hide_banner -encoders)"
  for name in "${want[@]}"; do
    grep -Eq "(^|[[:space:]])${name}([[:space:]]|$)" <<<"$list" || continue
    if [[ -n "$out" ]]; then
      out+=", ${name}"
    else
      out="$name"
    fi
  done
  if [[ -n "$out" ]]; then
    printf 'GPU encoders: %s\n' "$out"
  else
    printf '%s\n' "GPU encoders: none"
  fi
}

pgm_print_ffmpeg_box() {
  local ver out bin
  local -a lines=()
  echo
  if ! command -v ffmpeg >/dev/null 2>&1; then
    lines=("ffmpeg: not found")
  else
    bin="$(command -v ffmpeg)"
    out="$(pgm_ffmpeg_capture -version)"
    ver="$(printf '%s\n' "$out" | awk '/^ffmpeg version / { print; exit }')"
    if [[ -z "$ver" ]]; then
      ver="$(printf '%s\n' "$out" | awk 'NF { print; exit }')"
      if [[ -n "$ver" ]]; then
        ver="ffmpeg (${bin}): ${ver}"
      else
        ver="ffmpeg version unknown (${bin})"
      fi
    fi
    lines=("$ver" "$(pgm_ffmpeg_gpu_encoder_line)")
  fi
  pgm_print_box_lines "${lines[@]}"
  echo
}

pgm_time_now_ns() {
  date +%s.%N 2>/dev/null || date +%s
}

pgm_record_script_start() {
  PGM_SCRIPT_START_NS=$(pgm_time_now_ns)
  PGM_PROCESSING_SEC=0
  PGM_RUN_GROUPS=0
  PGM_RUN_INPUT_FILES=0
  PGM_RUN_INPUT_BYTES=0
  PGM_RUN_OUTPUT_BYTES=0
  PGM_RUN_DELETED=0
  # Groups that chained by time/name but were not merged (mixed codecs / layout).
  PGM_RUN_CODEC_SKIP_GROUPS=0
  PGM_SHORT_CLIP_NOTES=()
  PGM_DASHCAM_COVERED_NOTES=()
}

pgm_processing_begin() {
  PGM_PROCESSING_SLICE_START=$(pgm_time_now_ns)
}

pgm_processing_end() {
  local t_end
  t_end=$(pgm_time_now_ns)
  PGM_PROCESSING_SEC=$(awk -v acc="${PGM_PROCESSING_SEC:-0}" -v t0="${PGM_PROCESSING_SLICE_START}" -v t1="${t_end}" \
    'BEGIN { printf "%.6f", acc + (t1 - t0) }')
}

pgm_format_wall_clock() {
  local ns="$1"
  date -d "@${ns%.*}" '+%Y.%m.%d %H:%M:%S' 2>/dev/null \
    || date -r "${ns%.*}" '+%Y.%m.%d %H:%M:%S' 2>/dev/null \
    || printf '%s\n' "${ns%.*}"
}

format_duration_sec() {
  local sec="$1"
  awk -v s="${sec}" 'BEGIN {
    if (s < 0) s = 0
    t = int(s + 0.5)
    if (t < 1) { printf "0s"; exit }
    h = int(t / 3600)
    m = int((t % 3600) / 60)
    x = t % 60
    if (h > 0) printf "%dh %02dm %02ds", h, m, x
    else if (m > 0) printf "%dm %02ds", m, x
    else printf "%ds", x
  }'
}

PGM_SUMMARY_DONE=0

print_pgm_timing_summary() {
  local end_ns total_sec wait_sec
  (( PGM_SUMMARY_DONE )) && return 0
  [[ -n "${PGM_SCRIPT_START_NS}" ]] || return 0
  PGM_SUMMARY_DONE=1
  end_ns=$(pgm_time_now_ns)
  total_sec=$(awk -v s0="${PGM_SCRIPT_START_NS}" -v s1="${end_ns}" 'BEGIN { printf "%.6f", s1 - s0 }')
  wait_sec=$(awk -v t="${total_sec}" -v p="${PGM_PROCESSING_SEC:-0}" \
    'BEGIN { w = t - p; if (w < 0) w = 0; printf "%.6f", w }')
  if declare -F script_summary_begin >/dev/null 2>&1; then
    script_summary_begin 22
  else
    echo
    echo "--- Run summary ---"
    pgm_summary_kv "Script" "$(script_live_basename 2>/dev/null || basename -- "$0")"
    pgm_summary_kv "Version" "${SCRIPT_VERSION_NUMBER:-unknown}"
  fi
  pgm_summary_kv "Processed" "${PGM_RUN_GROUPS:-0} group(s), ${PGM_RUN_INPUT_FILES:-0} input file(s)"
  pgm_summary_kv "Deleted" "${PGM_RUN_DELETED:-0} input file(s)"
  pgm_summary_kv "Input size" "$(format_bytes_run_summary "${PGM_RUN_INPUT_BYTES:-0}")"
  pgm_summary_kv "Output size" "$(format_bytes_run_summary "${PGM_RUN_OUTPUT_BYTES:-0}")"
  if (( ${PGM_RUN_CODEC_SKIP_GROUPS:-0} > 0 )); then
    pgm_summary_kv "Not merged" \
      "${PGM_RUN_CODEC_SKIP_GROUPS} group(s) looked mergeable but tracks did not match (skipped)"
  fi
  echo
  dashcam_print_short_clip_run_summary
  echo "--- Timing ---"
  pgm_summary_kv "Started" "$(pgm_format_wall_clock "${PGM_SCRIPT_START_NS}")"
  pgm_summary_kv "Finished" "$(date '+%Y.%m.%d %H:%M:%S')"
  pgm_summary_kv "Total wall time" "$(format_duration_sec "${total_sec}")"
  pgm_summary_kv "Processing time" "$(format_duration_sec "${PGM_PROCESSING_SEC:-0}")  (merges, downloads)"
  pgm_summary_kv "Other/wait time" "$(format_duration_sec "${wait_sec}")  (prompts, startup delay, overhead)"
  if declare -F script_summary_end >/dev/null 2>&1; then
    script_summary_end
  else
    echo
  fi
}

# One finished merge: chapter files that went into it, and the merged file written.
pgm_note_processed_group() {
  local output="$1"
  shift
  local f sz
  PGM_RUN_GROUPS=$(( ${PGM_RUN_GROUPS:-0} + 1 ))
  PGM_RUN_INPUT_FILES=$(( ${PGM_RUN_INPUT_FILES:-0} + $# ))
  for f in "$@"; do
    sz=$(file_size_bytes "$f")
    PGM_RUN_INPUT_BYTES=$(( ${PGM_RUN_INPUT_BYTES:-0} + sz ))
  done
  if [[ -f "$output" ]]; then
    sz=$(file_size_bytes "$output")
    PGM_RUN_OUTPUT_BYTES=$(( ${PGM_RUN_OUTPUT_BYTES:-0} + sz ))
  fi
}

flush_stdin() {
  local discard drained=0 max_drain=256
  # Prefer /dev/tty: self-update and other helpers may leave Enter there while
  # stdin is a pipe or already empty.
  if [[ -r /dev/tty ]]; then
    while (( drained < max_drain )) && IFS= read -r -t 0.02 -n 1 discard </dev/tty; do
      ((++drained)) || true
    done
  fi
  drained=0
  while (( drained < max_drain )) && IFS= read -r -t 0.02 -n 1 discard; do
    ((++drained)) || true
  done
}

# Apply PGM_READ_TIMEOUT from env (unless --read-timeout set); 0 or unset = wait forever.
pgm_init_read_timeout() {
  if (( PGM_READ_TIMEOUT_CLI )); then
    return 0
  fi
  PGM_READ_TIMEOUT="${PGM_READ_TIMEOUT:--1}"
}

pgm_read_timeout_is_limited() {
  [[ "$PGM_READ_TIMEOUT" =~ ^[0-9]+$ ]] && (( PGM_READ_TIMEOUT > 0 ))
}

# Read one key (no Enter). Sets REPLY; uses default when empty and default is set.
# Timestamp stays normal; prompt text is green when colors are on.
pgm_read_key() {
  local prompt="$1" default="${2:-}" timeout="${3:-$PGM_READ_TIMEOUT}"
  local answer=
  if (( ! script_is_run_interactively )); then
    REPLY="$default"
    return 0
  fi
  if (( PGM_USE_COLORS )); then
    printf '%s %s%s%s' "$(pgm_ts)" "$PGM_C_G" "$prompt" "$PGM_C_0"
  else
    printf '%s %s' "$(pgm_ts)" "$prompt"
  fi
  flush_stdin
  if pgm_read_timeout_is_limited && [[ "$timeout" =~ ^[0-9]+$ ]] && (( timeout > 0 )); then
    read -t "$timeout" -n 1 answer || answer=
  else
    read -n 1 answer || answer=
  fi
  echo
  if [[ -z "$answer" ]]; then
    REPLY="$default"
  else
    REPLY="$answer"
  fi
}

# Like pgm_read_key, but only accept keys listed in $3 (e.g. "ynasq"). Retries on anything else.
# Enter uses the default when that default is in the allowed set. Sets REPLY to lowercase.
# When allowed has y+n and neither 1 nor 2, digit 1 maps to y and 2 to n.
pgm_read_key_choice() {
  local prompt="$1" default="${2:-}" allowed="${3:-}"
  local answer def_lc allowed_disp
  allowed="${allowed,,}"
  def_lc="${default,,}"
  if [[ -n "$allowed" ]]; then
    allowed_disp="$(printf '%s' "$allowed" | sed 's/./&,/g; s/,$//')"
    if pgm_yn_digit_aliases_ok "$allowed"; then
      allowed_disp="${allowed_disp},1,2"
    fi
  else
    allowed_disp="?"
  fi
  while true; do
    pgm_read_key "$prompt" "$default"
    answer="${REPLY,,}"
    if pgm_yn_digit_aliases_ok "$allowed"; then
      case "$answer" in
        1) answer=y ;;
        2) answer=n ;;
      esac
    fi
    if (( ! script_is_run_interactively )) || (( DO_YES )); then
      REPLY="$answer"
      return 0
    fi
    if [[ -z "$allowed" ]]; then
      REPLY="$answer"
      return 0
    fi
    # Character-class match so keys like * ? [ # cannot slip through as globs.
    if [[ ${#answer} -eq 1 ]]; then
      case "$answer" in
        [$allowed])
          REPLY="$answer"
          return 0
          ;;
      esac
    fi
    echo "$(pgm_ts) I do not understand \"${REPLY}\". Press one of: ${allowed_disp} (or Enter for the default)."
  done
}

file_size_bytes() {
  local f="$1"
  if [[ ! -f "$f" ]]; then
    printf '0\n'
    return 0
  fi
  stat -c %s -- "$f" 2>/dev/null || stat -f %z -- "$f" 2>/dev/null || printf '0\n'
}

# bytes | kB | MB on one line (kB/MB = 1024-based).
format_bytes_human() {
  local bytes="$1"
  awk -v b="$bytes" 'BEGIN {
    printf "%d bytes | %.2f kB | %.2f MB", b, b/1024.0, b/1048576.0
  }'
}

# Run summary: the usual line, plus decimal GB and binary GiB and MiB.
format_bytes_run_summary() {
  local bytes="$1"
  awk -v b="$bytes" 'BEGIN {
    printf "%d bytes | %.2f kB | %.2f MB | %.2f GB | %.2f GiB | %.2f MiB", \
      b, b/1024.0, b/1048576.0, b/1e9, b/1073741824.0, b/1048576.0
  }'
}

# Same as format_bytes_human but fixed field widths so '|' columns line up in the terminal.
format_bytes_human_aligned() {
  local bytes="$1"
  awk -v b="$bytes" 'BEGIN {
    printf "%12d bytes | %10.2f kB | %8.2f MB", b, b/1024.0, b/1048576.0
  }'
}

# Seconds from ffprobe as "409 s (6:49)" for display.
format_duration_display() {
  local dur="$1"
  [[ -n "$dur" ]] || return 1
  awk -v d="$dur" 'BEGIN {
    t = int(d + 0.5)
    if (t < 0) t = 0
    m = int(t / 60)
    s = t % 60
    printf "%d s (%d:%02d)", t, m, s
  }'
}

# Seconds as "5090 s (1h 24min 50s)" for the merge-prompt summary.
format_duration_hms_display() {
  local dur="$1" hms
  [[ -n "$dur" ]] || return 1
  hms=$(format_output_timeline_pos "$dur") || return 1
  awk -v d="$dur" -v hms="$hms" 'BEGIN {
    t = int(d + 0.5)
    if (t < 0) t = 0
    printf "%d s (%s)", t, hms
  }'
}

# Position in merged output as "8min 15s" / "1h 2min 3s".
format_output_timeline_pos() {
  local sec="$1"
  awk -v s="$sec" 'BEGIN {
    if (s < 0) s = 0
    t = int(s + 0.5)
    h = int(t / 3600)
    m = int((t % 3600) / 60)
    x = t % 60
    if (h > 0) printf "%dh %dmin %ds", h, m, x
    else if (m > 0) printf "%dmin %ds", m, x
    else printf "%ds", x
  }'
}

# Fixed-column version of format_output_timeline_pos so h, min, and s align vertically
# across all rows of a table (using $2 = max_sec in the table to choose unit columns).
format_output_timeline_pos_aligned() {
  local sec="$1" max_sec="${2:-$1}"
  awk -v s="$sec" -v ms="$max_sec" 'BEGIN {
    if (s < 0) s = 0
    if (ms < 0) ms = 0
    t = int(s + 0.5)
    mt = int(ms + 0.5)
    h = int(t / 3600)
    m = int((t % 3600) / 60)
    x = t % 60
    mh = int(mt / 3600)
    mm = int((mt % 3600) / 60)
    if (mh > 0) {
      hw = length(sprintf("%d", mh))
      if (h > 0) printf "%*dh %2dmin %2ds", hw, h, m, x
      else if (m > 0) printf "%*s%2dmin %2ds", hw + 2, "", m, x
      else printf "%*s%2ds", hw + 8, "", x
    } else if (mm > 0) {
      if (m > 0) printf "%2dmin %2ds", m, x
      else printf "      %2ds", x
    } else {
      printf "%2ds", x
    }
  }'
}

# Same position as H:MM:SS for seeking in a player (e.g. 0:55:17 or 1:02:03).
format_output_timeline_clock() {
  local sec="$1"
  awk -v s="$sec" 'BEGIN {
    if (s < 0) s = 0
    t = int(s + 0.5)
    h = int(t / 3600)
    m = int((t % 3600) / 60)
    x = t % 60
    printf "%d:%02d:%02d", h, m, x
  }'
}

pgm_valid_seam_seconds() {
  [[ "${1:-}" =~ ^[0-9]+([.][0-9]+)?$ ]]
}

pgm_invalid_seam_seconds() {
  echo "$(pgm_ts) invalid $1: ${2:-<empty>} (use 0 or a non-negative number)" >&2
  exit 1
}

# Fill namerefs: boundary_times[], boundary_left[], boundary_right[] (one entry per join).
merge_compute_boundaries() {
  local -n _out_times=$1
  local -n _out_left=$2
  local -n _out_right=$3
  shift 3
  local -a files=("$@")
  local f dur cumulative=0 i trim

  _out_times=()
  _out_left=()
  _out_right=()
  (( ${#files[@]} >= 2 )) || return 1

  dashcam_overlap_prepare "${files[@]}" >&2
  for (( i = 0; i < ${#files[@]} - 1; i++ )); do
    dur=$(ffprobe_duration_seconds "${files[$i]}") || return 1
    trim=$(dashcam_overlap_trim_for_pair "${files[$i]}" "${files[$((i + 1))]}")
    dur=$(awk -v d="$dur" -v t="$trim" 'BEGIN { printf "%.6f", d - t }')
    cumulative=$(awk -v c="$cumulative" -v d="$dur" 'BEGIN { printf "%.6f", c + d }')
    _out_times+=( "$cumulative" )
    _out_left+=( "${files[$i]##*/}" )
    _out_right+=( "${files[$i + 1]##*/}" )
  done
  return 0
}

# Preview window around boundary T: [max(0,T-before), T+after].
merge_seam_preview_start_length() {
  local boundary="$1"
  local before="$2"
  local after="$3"
  awk -v t="$boundary" -v b="$before" -v a="$after" 'BEGIN {
    s = t - b; if (s < 0) s = 0
    e = t + a
    printf "%.3f %.3f\n", s, e - s
  }'
}

# Sum of before+after window (e.g. 2 + 0 → 2).
merge_seam_clip_total_seconds() {
  local before="$1" after="$2"
  awk -v b="$before" -v a="$after" 'BEGIN {
    t = b + a
    if (t == int(t)) print int(t)
    else printf "%g", t
  }'
}

pgm_ordinal_seam_label() {
  local n="$1" d u
  case "$n" in
    1) printf '1st' ;;
    2) printf '2nd' ;;
    3) printf '3rd' ;;
    *)
      d=$(( n % 10 ))
      u=$(( (n / 10) % 10 ))
      if (( u == 1 )); then printf '%dth' "$n"
      elif (( d == 1 )); then printf '%dst' "$n"
      elif (( d == 2 )); then printf '%dnd' "$n"
      elif (( d == 3 )); then printf '%drd' "$n"
      else printf '%dth' "$n"
      fi
      ;;
  esac
}

print_merge_boundaries_report() {
  local output_file="$1"
  shift
  local -a files=("$@")
  local -a boundary_times=() boundary_left=() boundary_right=()
  local i boundary pos clock start length preview_from preview_to
  local max_b=0 pair pair_w=0 clock_w=0

  if ! merge_compute_boundaries boundary_times boundary_left boundary_right "${files[@]}"; then
    echo "=== Merge boundaries ==="
    echo "  $(pgm_ts) Could not compute boundaries (ffprobe duration missing for one or more inputs)."
    echo
    return 1
  fi

  for (( i = 0; i < ${#boundary_times[@]}; i++ )); do
    boundary="${boundary_times[$i]}"
    max_b=$(awk -v a="$max_b" -v b="$boundary" 'BEGIN { print (b > a ? b : a) }')
    pair="${boundary_left[$i]} | ${boundary_right[$i]}"
    (( ${#pair} > pair_w )) && pair_w=${#pair}
    clock="$(format_output_timeline_clock "$boundary")"
    (( ${#clock} > clock_w )) && clock_w=${#clock}
  done

  echo "=== Merge boundaries in output (${output_file##*/}) ==="
  for (( i = 0; i < ${#boundary_times[@]}; i++ )); do
    boundary="${boundary_times[$i]}"
    pair="${boundary_left[$i]} | ${boundary_right[$i]}"
    pos="$(format_output_timeline_pos_aligned "$boundary" "$max_b")"
    clock="$(format_output_timeline_clock "$boundary")"
    read -r start length < <(merge_seam_preview_start_length "$boundary" \
      "$PGM_SEAM_PREVIEW_BEFORE" "$PGM_SEAM_PREVIEW_AFTER")
    preview_from="$(format_output_timeline_clock "$start")"
    preview_to="$(format_output_timeline_clock "$(awk -v s="$start" -v l="$length" 'BEGIN { printf "%.6f", s + l }')")"
    printf '  %-*s  at  %*s  (%s)  (preview %s – %s)\n' \
      "$pair_w" "$pair" "$clock_w" "$clock" "$pos" "$preview_from" "$preview_to"
  done
  echo
  return 0
}

find_video_pgm_play_terminal() {
  local candidate
  if [[ -n "${VIDEO_PGM_PLAY_TERMINAL_BIN:-}" && -x "${VIDEO_PGM_PLAY_TERMINAL_BIN}" ]]; then
    printf '%s\n' "${VIDEO_PGM_PLAY_TERMINAL_BIN}"
    return 0
  fi
  if candidate=$(command -v video-pgm-play-terminal.sh 2>/dev/null); then
    printf '%s\n' "$candidate"
    return 0
  fi
  for candidate in \
    "${SCRIPT_DIR:-}/video-pgm-play-terminal.sh" \
    "/root/bin/video-pgm-play-terminal.sh"; do
    [[ -n "$candidate" && -x "$candidate" ]] || continue
    printf '%s\n' "$candidate"
    return 0
  done
  return 1
}

# Run play-terminal without re-printing this merge script's figlet/version banner.
# Seal re-exec exports SCRIPT_SELF_* into the environment; clear those so the child is itself.
# Always "$SCRIPT_ENV_BIN" — never bare env (PGM interactive shells define an env function).
run_video_pgm_play_terminal() {
  local player="$1"
  shift
  "$SCRIPT_ENV_BIN" -u SCRIPT_SELF_SEALED -u SCRIPT_SELF_LIVE_PATH -u SCRIPT_SELF_SEAL_TMP \
    SCRIPT_HEADER_QUIET=1 \
    "$player" "$@"
}

play_merge_seam_preview_once() {
  local player="$1" output_file="$2" boundary="$3" left="$4" right="$5"
  local seam_num="$6" total_seams="$7" ord="$8"
  local start length pos clock clip_total preview_w preview_h
  local -a player_args=()

  read -r start length < <(merge_seam_preview_start_length "$boundary" \
    "$PGM_SEAM_PREVIEW_BEFORE" "$PGM_SEAM_PREVIEW_AFTER")
  pos="$(format_output_timeline_pos "$boundary")"
  clock="$(format_output_timeline_clock "$boundary")"
  clip_total="$(merge_seam_clip_total_seconds "$PGM_SEAM_PREVIEW_BEFORE" "$PGM_SEAM_PREVIEW_AFTER")"
  [[ -n "$ord" ]] || ord="$(pgm_ordinal_seam_label "$seam_num")"
  preview_w="${PGM_SEAM_PREVIEW_WIDTH-100}"
  preview_h="${PGM_SEAM_PREVIEW_HEIGHT-40}"
  player_args=( --silent --no-countdown )
  if [[ -n "$preview_w" && -n "$preview_h" ]]; then
    player_args+=( --no-autodetect -w "$preview_w" -H "$preview_h" )
  fi
  player_args+=( --start "$start" --length "$length" )

  echo
  echo "Playing output file at ${ord} seam (${seam_num} of ${total_seams}): ${output_file##*/}"
  echo "  Join: ${left} | ${right}  at  ${clock}  (${pos})"
  echo "  Starts ${PGM_SEAM_PREVIEW_BEFORE}s before the seam; clip length ${clip_total}s (${PGM_SEAM_PREVIEW_BEFORE}s before + ${PGM_SEAM_PREVIEW_AFTER}s after)."
  if [[ -n "$preview_w" && -n "$preview_h" ]]; then
    echo "  Preview size: ${preview_w} x ${preview_h} terminal cells."
  fi
  run_video_pgm_play_terminal "$player" "${player_args[@]}" "$output_file"
}

# List every join time as H:MM:SS (for seeking in another player).
print_merge_seam_times_summary() {
  local output_file="$1"
  shift
  local -a files=("$@")
  local -a boundary_times=() boundary_left=() boundary_right=()
  local i seam_num ord clock pos dir="" max_b=0 ord_w=0 clock_w=0

  if ! merge_compute_boundaries boundary_times boundary_left boundary_right "${files[@]}"; then
    return 1
  fi
  (( ${#boundary_times[@]} > 0 )) || return 0

  for (( i = 0; i < ${#boundary_times[@]}; i++ )); do
    max_b=$(awk -v a="$max_b" -v b="${boundary_times[$i]}" 'BEGIN { print (b > a ? b : a) }')
    ord="$(pgm_ordinal_seam_label "$(( i + 1 ))")"
    (( ${#ord} > ord_w )) && ord_w=${#ord}
    clock="$(format_output_timeline_clock "${boundary_times[$i]}")"
    (( ${#clock} > clock_w )) && clock_w=${#clock}
  done

  echo "=== Seam times in output (${output_file##*/}) ==="
  dir="$(merge_inputs_dir "${output_file:-${files[0]:-}}")"
  [[ -n "$dir" ]] && printf '  Directory: %s\n' "$dir"
  for (( i = 0; i < ${#boundary_times[@]}; i++ )); do
    seam_num=$(( i + 1 ))
    ord="$(pgm_ordinal_seam_label "$seam_num")"
    clock="$(format_output_timeline_clock "${boundary_times[$i]}")"
    pos="$(format_output_timeline_pos_aligned "${boundary_times[$i]}" "$max_b")"
    printf '  %*s seam:  %*s  (%s)  %s | %s\n' \
      "$ord_w" "$ord" "$clock_w" "$clock" "$pos" "${boundary_left[$i]}" "${boundary_right[$i]}"
  done
  echo
  return 0
}

# Read a join/seam selection spec.
# On a TTY, single-key shortcuts in $1 (e.g. "acnsq") trigger immediately when
# pressed on an empty line without waiting for Enter; numbers/ranges/lists
# (e.g. "3", "1-3,5") support Backspace/Ctrl-U editing and submit on Enter.
# On non-TTY stdin (pipes/tests), reads a full line cleanly.
# Sets REPLY; returns 1 on EOF.
pgm_read_join_selection() {
  local quick_keys="${1,,}"
  local ch="" buf="" rest=""

  if [[ ! -t 0 ]]; then
    if ! IFS= read -r buf; then
      REPLY=""
      return 1
    fi
    REPLY="$buf"
    return 0
  fi

  while true; do
    if ! IFS= read -r -s -n 1 ch; then
      echo
      if (( ${#buf} > 0 )); then
        REPLY="$buf"
        return 0
      fi
      REPLY=""
      return 1
    fi
    if [[ "$ch" == $'\x1b' ]]; then
      IFS= read -r -s -t 0.05 -n 4 rest || true
      continue
    fi
    if [[ -z "$ch" || "$ch" == $'\r' || "$ch" == $'\n' ]]; then
      echo
      REPLY="$buf"
      return 0
    fi
    if [[ "$ch" == $'\x7f' || "$ch" == $'\b' ]]; then
      if (( ${#buf} > 0 )); then
        buf="${buf%?}"
        printf '\b \b'
      fi
      continue
    fi
    if [[ "$ch" == $'\x15' ]]; then
      while (( ${#buf} > 0 )); do
        buf="${buf%?}"
        printf '\b \b'
      done
      continue
    fi
    if (( ${#buf} == 0 )) && [[ -n "$quick_keys" && ${#ch} -eq 1 && "$quick_keys" == *"${ch,,}"* ]]; then
      printf '%s\n' "$ch"
      REPLY="$ch"
      return 0
    fi
    buf+="$ch"
    printf '%s' "$ch"
  done
}

# Parse a join/seam selection spec into 0-based indices (ascending, unique).
# $1 = spec (e.g. a / all / 3 / 1,4 / 1 4 / 2-5 / 1-2,5); $2 = total count (>=1);
# $3 = nameref for 0-based indices array. Returns 0 on success, 1 on invalid spec.
pgm_parse_join_selection_spec() {
  local spec="$1" n="$2"
  local -n _pgm_join_idx=$3
  local token a b i tmp
  local -a raw=() parts=() sorted_idx=()
  local -A seen=()

  _pgm_join_idx=()
  [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 )) || return 1
  spec="${spec#"${spec%%[![:space:]]*}"}"
  spec="${spec%"${spec##*[![:space:]]}"}"
  spec="${spec,,}"
  [[ -n "$spec" ]] || return 1

  if [[ "$spec" == "a" || "$spec" == "all" ]]; then
    for (( i = 0; i < n; i++ )); do
      _pgm_join_idx+=("$i")
    done
    return 0
  fi

  # Normalize spaces around hyphens (e.g. "2 - 4" -> "2-4") and split on commas/whitespace.
  spec=$(printf '%s' "$spec" | sed -E 's/[[:space:]]*-[[:space:]]*/-/g; s/[[:space:],]+/,/g; s/^,//; s/,$//')
  [[ -n "$spec" ]] || return 1

  IFS=',' read -r -a parts <<< "$spec"
  (( ${#parts[@]} > 0 )) || return 1
  for token in "${parts[@]}"; do
    [[ -n "$token" ]] || return 1
    if [[ "$token" =~ ^([0-9]+)-([0-9]+)$ ]]; then
      a=$(( 10#${BASH_REMATCH[1]} ))
      b=$(( 10#${BASH_REMATCH[2]} ))
      if (( a > b )); then
        tmp=$a; a=$b; b=$tmp
      fi
      if (( a < 1 || b > n )); then
        return 1
      fi
      for (( i = a; i <= b; i++ )); do
        raw+=("$(( i - 1 ))")
      done
    elif [[ "$token" =~ ^([0-9]+)$ ]]; then
      a=$(( 10#${BASH_REMATCH[1]} ))
      if (( a < 1 || a > n )); then
        return 1
      fi
      raw+=("$(( a - 1 ))")
    else
      return 1
    fi
  done
  (( ${#raw[@]} > 0 )) || return 1
  for i in "${raw[@]}"; do
    [[ -n "${seen[$i]:-}" ]] && continue
    seen[$i]=1
    _pgm_join_idx+=("$i")
  done
  mapfile -t sorted_idx < <(printf '%s\n' "${_pgm_join_idx[@]}" | LC_ALL=C sort -n)
  _pgm_join_idx=("${sorted_idx[@]}")
  (( ${#_pgm_join_idx[@]} >= 1 )) || return 1
  return 0
}

# Return 2 if user quits from a prompt.
# Optional leading --force plays even when seam preview was turned off for this run.
prompt_seam_terminal_previews() {
  local force=0
  if [[ "${1:-}" == --force ]]; then
    force=1
    shift
  fi
  local output_file="$1"
  shift
  local -a files=("$@")
  local -a boundary_times=() boundary_left=() boundary_right=() sel_seams=()
  local player i choice seam_num total_seams ord pos clock clip_total
  local skip_rest=0 pick_again=0 spec sel_pos sel_total num_w

  if (( SEAM_PREVIEW_SKIP_RUN && ! force )); then
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  if ! merge_compute_boundaries boundary_times boundary_left boundary_right "${files[@]}"; then
    return 0
  fi
  if [[ ! -f "$output_file" ]]; then
    return 0
  fi
  if ! player=$(find_video_pgm_play_terminal); then
    echo "$(pgm_ts) video-pgm-play-terminal.sh not found — seam preview skipped."
    echo "$(pgm_ts) Install it to /root/bin or set VIDEO_PGM_PLAY_TERMINAL_BIN."
    print_merge_seam_times_summary "$output_file" "${files[@]}" || true
    return 0
  fi

  total_seams=${#boundary_times[@]}
  clip_total="$(merge_seam_clip_total_seconds "$PGM_SEAM_PREVIEW_BEFORE" "$PGM_SEAM_PREVIEW_AFTER")"
  echo
  echo "Terminal seam preview: ${player}"
  echo "Each clip starts ${PGM_SEAM_PREVIEW_BEFORE}s before the join, ${PGM_SEAM_PREVIEW_AFTER}s after (${clip_total}s total)."
  echo

  if (( total_seams == 1 )); then
    local ev_detail=""
    i=0
    seam_num=1
    ord="$(pgm_ordinal_seam_label "$seam_num")"
    pos="$(format_output_timeline_pos "${boundary_times[$i]}")"
    clock="$(format_output_timeline_clock "${boundary_times[$i]}")"
    ev_detail=$(pgm_ev_join_detail_line "${boundary_left[$i]}" "${boundary_right[$i]}" 2>/dev/null) || ev_detail=""

    echo "--- ${ord} seam (1 of 1) ---"
    if [[ -n "$ev_detail" ]] && (( PGM_USE_COLORS )); then
      printf '  %s%s | %s  at  %s  (%s)%s\n' \
        "$PGM_C_Y" "${boundary_left[$i]}" "${boundary_right[$i]}" "$clock" "$pos" "$PGM_C_0"
      printf '  %s%s%s\n' "$PGM_C_Y" "$ev_detail" "$PGM_C_0"
    else
      echo "  ${boundary_left[$i]} | ${boundary_right[$i]}  at  ${clock}  (${pos})"
      [[ -n "$ev_detail" ]] && echo "  ${ev_detail}"
    fi
    echo
    pgm_print_question "Play ${ord} seam in terminal (at ${clock})?"
    pgm_arrow_menu y \
      "y|Play output at this seam (${PGM_SEAM_PREVIEW_BEFORE}s before join, ${clip_total}s clip)" \
      "n|Skip this seam" \
      "s|Never play seams for the rest of this run" \
      "q|Quit"
    choice="$REPLY"
    case "$choice" in
      y)
        while true; do
          play_merge_seam_preview_once "$player" "$output_file" \
            "${boundary_times[$i]}" "${boundary_left[$i]}" "${boundary_right[$i]}" \
            "$seam_num" "$total_seams" "$ord"
          echo
          pgm_print_question "Repeat ${ord} seam preview (at ${clock})?"
          pgm_arrow_menu n \
            "y|Repeat ${ord} seam preview (at ${clock})" \
            "n|Continue" \
            "s|Never play seams for the rest of this run" \
            "q|Quit"
          choice="$REPLY"
          case "$choice" in
            y) continue ;;
            n) break ;;
            s)
              SEAM_PREVIEW_SKIP_RUN=1
              echo "$(pgm_ts) Seam preview off for the rest of this run."
              break
              ;;
            q) return 2 ;;
          esac
        done
        ;;
      n) ;;
      s)
        SEAM_PREVIEW_SKIP_RUN=1
        echo "$(pgm_ts) Seam preview off for the rest of this run."
        ;;
      q) return 2 ;;
    esac
  else
    num_w=${#total_seams}
    (( num_w < 2 )) && num_w=2
    local has_ev_seams=0 ev_tag="" ev_detail="" row_line=""
    while true; do
      sel_seams=()
      has_ev_seams=0
      echo "  Seams in output (${total_seams}):"
      for (( i = 0; i < total_seams; i++ )); do
        clock="$(format_output_timeline_clock "${boundary_times[$i]}")"
        ev_tag=$(pgm_ev_join_tag "${boundary_left[$i]}" "${boundary_right[$i]}" 2>/dev/null) || ev_tag=""
        if [[ -n "$ev_tag" ]]; then
          has_ev_seams=1
          printf -v row_line '  %*d) %s  %s | %s  %s' \
            "$num_w" "$(( i + 1 ))" "$clock" "${boundary_left[$i]}" "${boundary_right[$i]}" "$ev_tag"
          if (( PGM_USE_COLORS )); then
            printf '%s%s%s\n' "$PGM_C_Y" "$row_line" "$PGM_C_0"
          else
            printf '%s\n' "$row_line"
          fi
        else
          printf '  %*d) %s  %s | %s\n' \
            "$num_w" "$(( i + 1 ))" "$clock" "${boundary_left[$i]}" "${boundary_right[$i]}"
        fi
      done
      if (( has_ev_seams )); then
        echo
        pgm_print_ev_join_legend
      fi
      echo
      echo "  Examples: 3   1,3   2-4   1-2,5   Enter or [a] all"
      echo "  [n] skip all seams   [s] never play seams for rest of run   [q] quit"
      echo
      while true; do
        flush_stdin
        if (( PGM_USE_COLORS )); then
          printf '%s %s%s%s ' "$(pgm_ts)" "$PGM_C_G" "View which seam(s)? [all]:" "$PGM_C_0"
        else
          printf '%s %s ' "$(pgm_ts)" "View which seam(s)? [all]:"
        fi
        if ! pgm_read_join_selection "acnsq"; then
          skip_rest=1
          break
        fi
        spec="$REPLY"
        spec="${spec#"${spec%%[![:space:]]*}"}"
        spec="${spec%"${spec##*[![:space:]]}"}"
        if [[ -z "$spec" || "${spec,,}" == "a" || "${spec,,}" == "all" ]]; then
          pgm_parse_join_selection_spec "all" "$total_seams" sel_seams
          break
        fi
        case "${spec,,}" in
          n|none|c|cancel)
            echo "$(pgm_ts) Skipping seam previews."
            skip_rest=1
            break
            ;;
          s)
            SEAM_PREVIEW_SKIP_RUN=1
            echo "$(pgm_ts) Seam preview off for the rest of this run."
            skip_rest=1
            break
            ;;
          q|quit)
            return 2
            ;;
        esac
        if pgm_parse_join_selection_spec "$spec" "$total_seams" sel_seams; then
          break
        fi
        echo "$(pgm_ts) I do not understand \"${spec}\". Use 1-${total_seams} (e.g. 2, 1-3, 1,4), Enter/a for all, n to skip, s for off, q to quit."
      done
      (( skip_rest )) && break

      echo
      pick_again=0
      skip_rest=0
      sel_total=${#sel_seams[@]}
      for (( sel_pos = 0; sel_pos < sel_total; sel_pos++ )); do
        i="${sel_seams[sel_pos]}"
        seam_num=$(( i + 1 ))
        ord="$(pgm_ordinal_seam_label "$seam_num")"
        pos="$(format_output_timeline_pos "${boundary_times[$i]}")"
        clock="$(format_output_timeline_clock "${boundary_times[$i]}")"

        if (( sel_total < total_seams )); then
          echo "--- ${ord} seam (${seam_num} of ${total_seams}; selected $(( sel_pos + 1 )) of ${sel_total}) ---"
        else
          echo "--- ${ord} seam (${seam_num} of ${total_seams}) ---"
        fi
        ev_detail=$(pgm_ev_join_detail_line "${boundary_left[$i]}" "${boundary_right[$i]}" 2>/dev/null) || ev_detail=""
        if [[ -n "$ev_detail" ]] && (( PGM_USE_COLORS )); then
          printf '  %s%s | %s  at  %s  (%s)%s\n' \
            "$PGM_C_Y" "${boundary_left[$i]}" "${boundary_right[$i]}" "$clock" "$pos" "$PGM_C_0"
          printf '  %s%s%s\n' "$PGM_C_Y" "$ev_detail" "$PGM_C_0"
        else
          echo "  ${boundary_left[$i]} | ${boundary_right[$i]}  at  ${clock}  (${pos})"
          [[ -n "$ev_detail" ]] && echo "  ${ev_detail}"
        fi

        while true; do
          play_merge_seam_preview_once "$player" "$output_file" \
            "${boundary_times[$i]}" "${boundary_left[$i]}" "${boundary_right[$i]}" \
            "$seam_num" "$total_seams" "$ord"
          echo
          pgm_print_question "Repeat ${ord} seam preview (at ${clock})?"
          local -a seam_rep_menu=( "y|Repeat ${ord} seam preview (at ${clock})" )
          if (( sel_pos + 1 < sel_total )); then
            seam_rep_menu+=( "n|Continue" )
          else
            seam_rep_menu+=( "n|Done" )
          fi
          seam_rep_menu+=( "p|Pick different seam(s)" )
          if (( sel_pos + 1 < sel_total )); then
            seam_rep_menu+=( "a|Skip all remaining seams" )
          fi
          seam_rep_menu+=(
            "s|Never play seams for the rest of this run"
            "q|Quit"
          )
          pgm_arrow_menu n "${seam_rep_menu[@]}"
          choice="$REPLY"
          case "$choice" in
            y) continue ;;
            p)
              pick_again=1
              break
              ;;
            n) break ;;
            a)
              echo "$(pgm_ts) Skipping remaining seams."
              skip_rest=1
              break
              ;;
            s)
              SEAM_PREVIEW_SKIP_RUN=1
              echo "$(pgm_ts) Seam preview off for the rest of this run."
              skip_rest=1
              break
              ;;
            q) return 2 ;;
          esac
        done
        (( pick_again || skip_rest )) && break
      done
      (( pick_again )) && continue
      break
    done
  fi
  echo
  print_merge_seam_times_summary "$output_file" "${files[@]}" || true
  return 0
}

# Remove every .pgm_join_preview_*_DELETE_ME.mp4 in a directory (restart / leftover sweep).
pgm_join_preview_cleanup_dir() {
  local dir="${1:-.}" f removed=0
  local -a leftovers=()
  [[ -d "$dir" ]] || return 0
  shopt -s nullglob
  leftovers=( "$dir"/.pgm_join_preview_*_DELETE_ME.mp4 )
  shopt -u nullglob
  (( ${#leftovers[@]} )) || return 0
  for f in "${leftovers[@]}"; do
    if rm -f -- "$f" 2>/dev/null; then
      removed=1
      echo "$(pgm_ts) Removed leftover join preview: ${f##*/}" >&2
    else
      echo "$(pgm_ts) Could not remove join preview: $f" >&2
    fi
  done
  if [[ -n "${PGM_JOIN_PREVIEW_FILE:-}" ]]; then
    for f in "${leftovers[@]}"; do
      if [[ "$f" == "$PGM_JOIN_PREVIEW_FILE" ]]; then
        PGM_JOIN_PREVIEW_FILE=""
        break
      fi
    done
  fi
  (( removed )) || true
}

# Remove a join-preview stitch (…_DELETE_ME.mp4). Clears PGM_JOIN_PREVIEW_FILE when it matches.
# Also sweeps sibling …_DELETE_ME stitches in the same folder (prior joins / crashed run).
pgm_join_preview_cleanup() {
  local f="${1:-${PGM_JOIN_PREVIEW_FILE:-}}"
  local dir="."
  if [[ -n "$f" ]]; then
    dir=$(dirname -- "$f")
    [[ -n "$dir" ]] || dir="."
    [[ -e "$f" ]] && rm -f -- "$f"
    if [[ -n "${PGM_JOIN_PREVIEW_FILE:-}" && "$f" == "$PGM_JOIN_PREVIEW_FILE" ]]; then
      PGM_JOIN_PREVIEW_FILE=""
    fi
  fi
  pgm_join_preview_cleanup_dir "$dir"
}

# Path for join-preview stitch beside the left chapter: .pgm_join_preview_NN_DELETE_ME.mp4
pgm_join_preview_out_path() {
  local left="$1" join_num="$2"
  local dir
  dir=$(dirname -- "$left")
  [[ -n "$dir" ]] || dir="."
  printf '%s/.pgm_join_preview_%02d_DELETE_ME.mp4' "$dir" "$join_num"
}

# Build one ~4s stitch (last BEFORE of left + first AFTER of right) via ffmpeg.
# Sets PGM_JOIN_PREVIEW_FILE. Reuses an existing file for the same join number.
# Must not be called inside $() — sets a global and must keep stdout clean for callers.
# Returns 0 on success, 1 on failure (no leftover temps).
build_pre_merge_join_preview_file() {
  local left="$1" right="$2" join_num="$3"
  local before after left_dur right_dur left_start left_len right_len
  local out work part_a part_b list rc=0
  local left_abs right_abs left_trim left_outpoint

  before="${PGM_JOIN_PREVIEW_BEFORE:-2}"
  after="${PGM_JOIN_PREVIEW_AFTER:-2}"
  [[ "$before" =~ ^[0-9]+([.][0-9]+)?$ ]] || before=2
  [[ "$after" =~ ^[0-9]+([.][0-9]+)?$ ]] || after=2

  out="$(pgm_join_preview_out_path "$left" "$join_num")"
  # Same join already built (e.g. Repeat) — keep the file and reuse it.
  if [[ -f "$out" ]]; then
    PGM_JOIN_PREVIEW_FILE="$out"
    return 0
  fi
  # Different join / stale other stitches: drop previous, then build this one.
  if [[ -n "${PGM_JOIN_PREVIEW_FILE:-}" && "${PGM_JOIN_PREVIEW_FILE}" != "$out" ]]; then
    pgm_join_preview_cleanup
  fi
  [[ -e "$out" ]] && rm -f -- "$out"

  if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "$(pgm_ts) ffmpeg not found — cannot build join preview stitch." >&2
    return 1
  fi
  left_dur=$(ffprobe_duration_seconds "$left" 2>/dev/null) || left_dur=""
  right_dur=$(ffprobe_duration_seconds "$right" 2>/dev/null) || right_dur=""
  if [[ -z "$left_dur" || -z "$right_dur" ]]; then
    echo "$(pgm_ts) Cannot read duration for join preview." >&2
    return 1
  fi
  # A 70mai EV clip repeats the end of the clip before it: the real merge cuts the left clip
  # there, so the preview has to cut it at the same place.
  dashcam_overlap_prepare "$left" "$right" >&2
  left_trim=$(dashcam_overlap_trim_for_pair "$left" "$right")
  left_outpoint=$(dashcam_overlap_outpoint_for_pair "$left" "$right")
  left_dur=$(awk -v d="$left_dur" -v t="$left_trim" 'BEGIN { printf "%.3f", d - t }')
  left_start=$(awk -v d="$left_dur" -v b="$before" 'BEGIN {
    if (d + 0 <= b + 0) printf "0"; else printf "%.3f", d - b
  }')
  left_len=$(awk -v d="$left_dur" -v b="$before" 'BEGIN {
    if (d + 0 <= b + 0) printf "%.3f", d; else printf "%.3f", b
  }')
  right_len=$(awk -v d="$right_dur" -v a="$after" 'BEGIN {
    if (d + 0 <= a + 0) printf "%.3f", d; else printf "%.3f", a
  }')

  left_abs=$(pgm_abs_path "$left" 2>/dev/null) || left_abs="$left"
  right_abs=$(pgm_abs_path "$right" 2>/dev/null) || right_abs="$right"
  work=$(mktemp -d "${TMPDIR:-/tmp}/pgm_join_preview.XXXXXX") || return 1
  part_a="${work}/a.mp4"
  part_b="${work}/b.mp4"
  list="${work}/list.txt"

  if [[ -n "$left_outpoint" ]]; then
    # Same cut as the merge: concat in/out points on the original files.
    : >"$list"
    printf "file '%s'\n" "$(pgm_ffmpeg_concat_escape_path "$left_abs")" >>"$list"
    printf 'inpoint %s\n' "$(awk -v o="$left_outpoint" -v b="$before" 'BEGIN { s = o - b; if (s < 0) s = 0; printf "%.6f", s }')" >>"$list"
    printf 'outpoint %s\n' "$left_outpoint" >>"$list"
    printf "file '%s'\n" "$(pgm_ffmpeg_concat_escape_path "$right_abs")" >>"$list"
    printf 'outpoint %s\n' "$right_len" >>"$list"
    ffmpeg -y -hide_banner -loglevel error -stats \
      -f concat -safe 0 -i "$list" -c copy -movflags +faststart "$out" 2>/dev/null
    rc=$?
  # Prefer stream-copy cuts + concat (same look as Contour merge when it works).
  elif ffmpeg -y -hide_banner -loglevel error \
      -ss "$left_start" -i "$left_abs" -t "$left_len" \
      -c copy -avoid_negative_ts make_zero "$part_a" 2>/dev/null \
    && ffmpeg -y -hide_banner -loglevel error \
      -ss 0 -i "$right_abs" -t "$right_len" \
      -c copy -avoid_negative_ts make_zero "$part_b" 2>/dev/null; then
    : >"$list"
    printf "file '%s'\n" "$(pgm_ffmpeg_concat_escape_path "$part_a")" >>"$list"
    printf "file '%s'\n" "$(pgm_ffmpeg_concat_escape_path "$part_b")" >>"$list"
    if ffmpeg -y -hide_banner -loglevel error -stats \
        -f concat -safe 0 -i "$list" -c copy -movflags +faststart "$out" 2>/dev/null; then
      rc=0
    else
      rc=1
    fi
  else
    rc=1
  fi

  # Fallback: precise filter_complex re-encode (~4s, ultrafast).
  if (( rc != 0 )); then
    rm -f -- "$out"
    echo "$(pgm_ts) Join preview copy-stitch failed — re-encoding a short preview…" >&2
    if ffmpeg -y -hide_banner -loglevel error -stats \
        -ss "$left_start" -t "$left_len" -i "$left_abs" \
        -ss 0 -t "$right_len" -i "$right_abs" \
        -filter_complex "[0:v:0][0:a:0][1:v:0][1:a:0]concat=n=2:v=1:a=1[v][a]" \
        -map "[v]" -map "[a]" \
        -c:v libx264 -preset ultrafast -crf 23 -c:a aac -movflags +faststart \
        "$out" 2>/dev/null; then
      rc=0
    elif ffmpeg -y -hide_banner -loglevel error -stats \
        -ss "$left_start" -t "$left_len" -i "$left_abs" \
        -ss 0 -t "$right_len" -i "$right_abs" \
        -filter_complex "[0:v:0][1:v:0]concat=n=2:v=1:a=0[v]" \
        -map "[v]" -an \
        -c:v libx264 -preset ultrafast -crf 23 -movflags +faststart \
        "$out" 2>/dev/null; then
      rc=0
    else
      rc=1
    fi
  fi

  rm -rf -- "$work"
  if (( rc != 0 )) || [[ ! -f "$out" ]]; then
    rm -f -- "$out"
    echo "$(pgm_ts) Could not build join preview stitch." >&2
    return 1
  fi
  PGM_JOIN_PREVIEW_FILE="$out"
  return 0
}

# Build (or reuse) the DELETE_ME stitch and play it as one clip (pre-merge [1]).
play_pre_merge_join_preview_once() {
  local player="$1" left="$2" right="$3" join_num="$4" total_joins="$5" ord="$6"
  local before after left_dur right_dur left_len right_len left_cut
  local preview_w preview_h gap_note="" preview=""
  local -a player_args=()

  before="${PGM_JOIN_PREVIEW_BEFORE:-2}"
  after="${PGM_JOIN_PREVIEW_AFTER:-2}"
  [[ "$before" =~ ^[0-9]+([.][0-9]+)?$ ]] || before=2
  [[ "$after" =~ ^[0-9]+([.][0-9]+)?$ ]] || after=2
  left_dur=$(ffprobe_duration_seconds "$left" 2>/dev/null) || left_dur=""
  right_dur=$(ffprobe_duration_seconds "$right" 2>/dev/null) || right_dur=""
  if [[ -z "$left_dur" || -z "$right_dur" ]]; then
    echo "$(pgm_ts) Cannot read duration for join preview." >&2
    return 1
  fi
  left_len=$(awk -v d="$left_dur" -v b="$before" 'BEGIN {
    if (d + 0 <= b + 0) printf "%.3f", d; else printf "%.3f", b
  }')
  right_len=$(awk -v d="$right_dur" -v a="$after" 'BEGIN {
    if (d + 0 <= a + 0) printf "%.3f", d; else printf "%.3f", a
  }')
  gap_note=$(pgm_format_gap_to_next_note "$left" "$right" 2>/dev/null) || gap_note=""
  [[ -n "$ord" ]] || ord="$(pgm_ordinal_seam_label "$join_num")"
  preview_w="${PGM_SEAM_PREVIEW_WIDTH-100}"
  preview_h="${PGM_SEAM_PREVIEW_HEIGHT-40}"

  echo
  echo "Building ${ord} join preview (${join_num} of ${total_joins}) — one ~$(( ${left_len%.*} + ${right_len%.*} ))s stitch"
  echo "  ${left##*/} | ${right##*/}"
  [[ -n "$gap_note" ]] && echo "  ${gap_note}"
  echo "  Last ${left_len}s of left + first ${right_len}s of right → …_DELETE_ME.mp4"

  # Do not use $() here — build sets PGM_JOIN_PREVIEW_FILE in this shell (and must not
  # have cleanup messages captured into the path).
  if ! build_pre_merge_join_preview_file "$left" "$right" "$join_num"; then
    return 1
  fi
  preview="${PGM_JOIN_PREVIEW_FILE:-}"
  if [[ -z "$preview" || ! -f "$preview" ]]; then
    echo "$(pgm_ts) Join preview path missing after build." >&2
    return 1
  fi
  echo "  Built: ${preview}"
  left_cut=$(dashcam_overlap_trim_for_pair "$left" "$right")
  if [[ "$left_cut" != 0 ]]; then
    echo "  ${right##*/} repeats the last ${left_cut}s of ${left##*/}; the left clip is cut there, as in the merge."
  fi

  player_args=( --silent --no-countdown )
  if [[ -n "$preview_w" && -n "$preview_h" ]]; then
    player_args+=( --no-autodetect -w "$preview_w" -H "$preview_h" )
    echo "  Preview size: ${preview_w} x ${preview_h} terminal cells."
  fi
  echo "  Playing stitch…"
  run_video_pgm_play_terminal "$player" "${player_args[@]}" "$preview" || true
}

# Pre-merge [1]: when there are 2+ joins, let the user select which join(s) to view
# (all, a single number, a list, or ranges like 1-3,5). Stitch+play each selected join;
# after each play: [y] repeat / [N] continue / [p] pick different join(s) / [a] skip / [s] off / [q] quit.
# Returns 0 if at least one join played (or join preview disabled), 1 if cancelled before playing, 2 on quit.
prompt_pre_merge_join_previews() {
  local -a files=("$@")
  local -a sel_joins=() join_labels=() join_gaps=()
  local player i choice join_num total_joins ord gap_note
  local before after f d spec
  local -A jp_dirs=()

  if (( JOIN_PREVIEW_SKIP_RUN )); then
    echo "$(pgm_ts) Join preview off for the rest of this run."
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  (( ${#files[@]} >= 2 )) || {
    echo "$(pgm_ts) Need at least 2 files to preview joins."
    return 0
  }
  if ! player=$(find_video_pgm_play_terminal); then
    echo "$(pgm_ts) video-pgm-play-terminal.sh not found — join preview skipped."
    echo "$(pgm_ts) Install it to /root/bin or set VIDEO_PGM_PLAY_TERMINAL_BIN."
    return 0
  fi
  if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "$(pgm_ts) ffmpeg not found — join preview needs ffmpeg to stitch a short clip."
    return 0
  fi

  before="${PGM_JOIN_PREVIEW_BEFORE:-2}"
  after="${PGM_JOIN_PREVIEW_AFTER:-2}"
  total_joins=$(( ${#files[@]} - 1 ))
  # Drop leftovers from a prior killed/restarted run in every chapter folder.
  for f in "${files[@]}"; do
    d=$(dirname -- "$f")
    [[ -n "$d" ]] || d="."
    jp_dirs["$d"]=1
  done
  for d in "${!jp_dirs[@]}"; do
    pgm_join_preview_cleanup_dir "$d"
  done
  # Ctrl-C during play must drop DELETE_ME stitches (video_merge_ctrl_c sweeps them).
  trap video_merge_ctrl_c INT
  echo
  echo "$(pgm_ts) Join preview: last ${before}s + first ${after}s → .pgm_join_preview_NN_DELETE_ME.mp4"
  echo

  local max_pair_w=0 max_gap_w=0 num_w=${#total_joins} pair_txt ev_tag ev_detail row_line has_ev_joins=0
  local -a join_ev_tags=()
  (( num_w < 2 )) && num_w=2
  for (( i = 0; i < total_joins; i++ )); do
    pair_txt="${files[i]##*/} | ${files[i + 1]##*/}"
    join_labels+=("$pair_txt")
    (( ${#pair_txt} > max_pair_w )) && max_pair_w=${#pair_txt}
    gap_note=$(pgm_format_gap_to_next_note "${files[i]}" "${files[i + 1]}" 2>/dev/null) || gap_note=""
    join_gaps+=("$gap_note")
    if [[ -n "$gap_note" ]]; then
      (( ${#gap_note} + 2 > max_gap_w )) && max_gap_w=$(( ${#gap_note} + 2 ))
    fi
    ev_tag=$(pgm_ev_join_tag "${files[i]}" "${files[i + 1]}" 2>/dev/null) || ev_tag=""
    join_ev_tags+=("$ev_tag")
    [[ -n "$ev_tag" ]] && has_ev_joins=1
  done

  local played_any=0 turned_off=0 cancelled=0 pick_again=0 skip_rest=0
  local sel_pos sel_total gap_cell
  while true; do
    sel_joins=()
    if (( total_joins == 1 )); then
      sel_joins=(0)
    else
      echo "  Joins in this group (${total_joins}):"
      for (( i = 0; i < total_joins; i++ )); do
        gap_cell=""
        [[ -n "${join_gaps[i]}" ]] && gap_cell="(${join_gaps[i]})"
        ev_tag="${join_ev_tags[i]}"
        if [[ -n "$ev_tag" ]]; then
          if (( max_gap_w > 0 )); then
            printf -v row_line '  %*d) %-*s  %-*s  %s' \
              "$num_w" "$(( i + 1 ))" "$max_pair_w" "${join_labels[i]}" "$max_gap_w" "$gap_cell" "$ev_tag"
          else
            printf -v row_line '  %*d) %-*s  %s' \
              "$num_w" "$(( i + 1 ))" "$max_pair_w" "${join_labels[i]}" "$ev_tag"
          fi
          if (( PGM_USE_COLORS )); then
            printf '%s%s%s\n' "$PGM_C_Y" "$row_line" "$PGM_C_0"
          else
            printf '%s\n' "$row_line"
          fi
        elif [[ -n "$gap_cell" ]]; then
          printf '  %*d) %-*s  %s\n' \
            "$num_w" "$(( i + 1 ))" "$max_pair_w" "${join_labels[i]}" "$gap_cell"
        else
          printf '  %*d) %s\n' "$num_w" "$(( i + 1 ))" "${join_labels[i]}"
        fi
      done
      if (( has_ev_joins )); then
        echo
        pgm_print_ev_join_legend
      fi
      echo
      echo "  Examples: 3   1,3   2-4   1-2,5   Enter or [a] all"
      echo "  [c] back to group menu   [s] off for rest of run   [q] quit"
      echo
      while true; do
        flush_stdin
        if (( PGM_USE_COLORS )); then
          printf '%s %s%s%s ' "$(pgm_ts)" "$PGM_C_G" "View which join(s)? [all]:" "$PGM_C_0"
        else
          printf '%s %s ' "$(pgm_ts)" "View which join(s)? [all]:"
        fi
        if ! pgm_read_join_selection "acnsq"; then
          cancelled=1
          break
        fi
        spec="$REPLY"
        spec="${spec#"${spec%%[![:space:]]*}"}"
        spec="${spec%"${spec##*[![:space:]]}"}"
        if [[ -z "$spec" || "${spec,,}" == "a" || "${spec,,}" == "all" ]]; then
          pgm_parse_join_selection_spec "all" "$total_joins" sel_joins
          break
        fi
        case "${spec,,}" in
          c|cancel|n|none)
            echo "$(pgm_ts) Returning to group menu."
            cancelled=1
            break
            ;;
          s)
            JOIN_PREVIEW_SKIP_RUN=1
            turned_off=1
            echo "$(pgm_ts) Join preview off for the rest of this run."
            break
            ;;
          q|quit)
            pgm_join_preview_cleanup
            trap video_merge_ctrl_c INT
            echo "$(pgm_ts) Quit."
            return 2
            ;;
        esac
        if pgm_parse_join_selection_spec "$spec" "$total_joins" sel_joins; then
          break
        fi
        echo "$(pgm_ts) I do not understand \"${spec}\". Use 1-${total_joins} (e.g. 2, 1-3, 1,4), Enter/a for all, c for back, s for off, q for quit."
      done
      (( cancelled || turned_off )) && break
    fi

    echo
    pick_again=0
    skip_rest=0
    sel_total=${#sel_joins[@]}
    for (( sel_pos = 0; sel_pos < sel_total; sel_pos++ )); do
      i="${sel_joins[sel_pos]}"
      join_num=$(( i + 1 ))
      ord="$(pgm_ordinal_seam_label "$join_num")"
      gap_note="${join_gaps[i]}"

      if (( sel_total < total_joins )); then
        echo "--- ${ord} join (${join_num} of ${total_joins}; selected $(( sel_pos + 1 )) of ${sel_total}) ---"
      else
        echo "--- ${ord} join (${join_num} of ${total_joins}) ---"
      fi
      ev_detail=$(pgm_ev_join_detail_line "${files[i]}" "${files[i + 1]}" 2>/dev/null) || ev_detail=""
      if [[ -n "$ev_detail" ]] && (( PGM_USE_COLORS )); then
        printf '  %s%s%s\n' "$PGM_C_Y" "${join_labels[i]}" "$PGM_C_0"
        [[ -n "$gap_note" ]] && printf '  %s%s%s\n' "$PGM_C_Y" "$gap_note" "$PGM_C_0"
        printf '  %s%s%s\n' "$PGM_C_Y" "$ev_detail" "$PGM_C_0"
      else
        echo "  ${join_labels[i]}"
        [[ -n "$gap_note" ]] && echo "  ${gap_note}"
        [[ -n "$ev_detail" ]] && echo "  ${ev_detail}"
      fi

      while true; do
        play_pre_merge_join_preview_once "$player" \
          "${files[i]}" "${files[i + 1]}" "$join_num" "$total_joins" "$ord" || true
        played_any=1
        echo
        pgm_print_question "Repeat ${ord} join preview?"
        local -a rep_menu=( "y|Repeat" )
        if (( sel_pos + 1 < sel_total )); then
          rep_menu+=( "n|Continue" )
        else
          rep_menu+=( "n|Done (back to group menu)" )
        fi
        if (( total_joins >= 2 )); then
          rep_menu+=( "p|Pick different join(s)" )
        fi
        if (( sel_pos + 1 < sel_total )); then
          rep_menu+=( "a|Skip all remaining joins" )
        fi
        rep_menu+=(
          "s|Never play join previews for the rest of this run"
          "q|Quit"
        )
        pgm_arrow_menu n "${rep_menu[@]}"
        choice="$REPLY"
        case "$choice" in
          y) continue ;;
          p)
            pick_again=1
            break
            ;;
          a)
            echo "$(pgm_ts) Skipping remaining joins."
            skip_rest=1
            break
            ;;
          s)
            JOIN_PREVIEW_SKIP_RUN=1
            turned_off=1
            echo "$(pgm_ts) Join preview off for the rest of this run."
            skip_rest=1
            break
            ;;
          q)
            pgm_join_preview_cleanup
            trap video_merge_ctrl_c INT
            echo "$(pgm_ts) Quit."
            return 2
            ;;
          n|*) break ;;
        esac
      done
      pgm_join_preview_cleanup
      (( pick_again || skip_rest )) && break
    done
    (( pick_again )) && continue
    break
  done
  pgm_join_preview_cleanup
  trap video_merge_ctrl_c INT
  echo
  if (( played_any || turned_off )); then
    return 0
  fi
  return 1
}

# One line: part label (if any), basename, size (no trailing newline).
chapter_file_summary_line() {
  local f="$1"
  local base="${f##*/}" part sz dur dur_s
  sz=$(file_size_bytes "$f")
  if part=$(chapter_part_from_basename "$base" 2>/dev/null); then
    printf 'part %02d  %s  %s' "$part" "$base" "$(format_bytes_human_aligned "$sz")"
  else
    printf '%s  %s' "$base" "$(format_bytes_human_aligned "$sz")"
  fi
  if dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) && [[ -n "$dur" ]]; then
    dur_s=$(format_duration_display "$dur")
    printf '  %s' "$dur_s"
  fi
}

# One line: part label (if any), basename, size, duration.
print_chapter_file_line() {
  local indent="$1" f="$2"
  printf '%s%s\n' "$indent" "$(chapter_file_summary_line "$f")"
}

# Print every file in a group with basename padded to the group max width and
# format_bytes_human_aligned sizes so '|' columns line up. Sets
# PGM_CHAPTER_LINES_TOTAL_BYTES to the sum of sizes.
print_chapter_file_lines_aligned() {
  local indent="$1"
  shift
  local -a files=("$@")
  local f base max_w=0 i sz dur dur_s
  local -a bases=()

  PGM_CHAPTER_LINES_TOTAL_BYTES=0
  PGM_CHAPTER_COL_W=0
  (( ${#files[@]} > 0 )) || return 0
  for f in "${files[@]}"; do
    base="${f##*/}"
    bases+=("$base")
    (( ${#base} > max_w )) && max_w=${#base}
  done
  # The "input total (N files):" label shares this column so its '|' lines up too.
  local total_lbl="input total (${#files[@]} files):"
  (( ${#total_lbl} > max_w )) && max_w=${#total_lbl}
  PGM_CHAPTER_COL_W=$max_w
  for i in "${!files[@]}"; do
    f="${files[i]}"
    base="${bases[i]}"
    sz=$(file_size_bytes "$f")
    PGM_CHAPTER_LINES_TOTAL_BYTES=$(( PGM_CHAPTER_LINES_TOTAL_BYTES + sz ))
    if dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) && [[ -n "$dur" ]]; then
      dur_s=$(format_duration_display "$dur")
      printf '%s%-*s  %s  %s\n' \
        "$indent" "$max_w" "$base" "$(format_bytes_human_aligned "$sz")" "$dur_s"
    else
      printf '%s%-*s  %s\n' \
        "$indent" "$max_w" "$base" "$(format_bytes_human_aligned "$sz")"
    fi
  done
}

# "input total (N files):" line under print_chapter_file_lines_aligned (same '|' columns).
print_chapter_input_total_aligned() {
  local indent="$1" n="$2"
  printf '%s%-*s  %s\n' "$indent" "${PGM_CHAPTER_COL_W:-0}" "input total (${n} files):" \
    "$(format_bytes_human_aligned "${PGM_CHAPTER_LINES_TOTAL_BYTES:-0}")"
}

# Print full basename (never truncate — long GoPro names must stay readable).
# One line when name + size + duration fit the terminal (and MAX_LINE_LENGTH).
# Otherwise: name on line 1, size + duration indented on line 2 so '|' columns still align.
PGM_IO_PART_W=8
MAX_LINE_LENGTH="${MAX_LINE_LENGTH:-200}"

# Usable width: the terminal, but never more than MAX_LINE_LENGTH.
pgm_terminal_columns() {
  local cols=""
  if [[ -t 1 ]]; then
    cols="$(tput cols 2>/dev/null || true)"
  fi
  if [[ -w /dev/tty ]] 2>/dev/null && [[ ! "$cols" =~ ^[0-9]+$ ]]; then
    cols="$(tput cols </dev/tty 2>/dev/null || true)"
  fi
  if [[ ! "$cols" =~ ^[0-9]+$ || "$cols" -lt 1 ]]; then
    cols="${COLUMNS:-}"
  fi
  if [[ ! "$cols" =~ ^[0-9]+$ || "$cols" -lt 1 ]]; then
    cols=80
  fi
  printf '%s' "$cols"
}

pgm_effective_line_width() {
  local cols max="${MAX_LINE_LENGTH:-200}"
  cols="$(pgm_terminal_columns)"
  if (( cols < max )); then
    printf '%s' "$cols"
  else
    printf '%s' "$max"
  fi
}

# Shared INPUT/OUTPUT/Difference layout (set by print_merge_group_io_block).
# NAME_W = longest basename in the group; WRAP=1 puts size under the name on its own line.
# LAB_W / SEP = width of the label cell and spacing before the size column.
PGM_IO_NAME_W=0
PGM_IO_WRAP=0
PGM_IO_LAB_W=11
PGM_IO_SEP="  "

# Plain text of the one-line form (for width checks). Sets PGM_IO_LINE_TEXT.
pgm_io_input_line_text() {
  local part_lbl="$1" f="$2" gap_note="${3:-}"
  local base="${f##*/}" sz dur dur_disp size_s gap_disp="" ev_disp=""
  sz=$(file_size_bytes "$f")
  size_s="$(format_bytes_human_aligned "$sz")"
  if dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) && [[ -n "$dur" ]]; then
    dur_disp=$(format_duration_display "$dur")
  else
    dur_disp="—"
  fi
  [[ -n "$gap_note" ]] && gap_disp="  ${gap_note}"
  if pgm_is_ev_clip_basename "$base"; then
    ev_disp="  [EV event clip]"
  fi
  printf -v PGM_IO_LINE_TEXT '  %-*s %-*s  %s  %s%s%s' \
    "$PGM_IO_PART_W" "$part_lbl" "$PGM_IO_NAME_W" "$base" "$size_s" "$dur_disp" "$gap_disp" "$ev_disp"
}

# Optional $3 = gap suffix already formatted (e.g. "gap +25 s (confident)").
pgm_io_input_line() {
  local part_lbl="$1" f="$2" gap_note="${3:-}"
  local base="${f##*/}" sz dur dur_disp size_s gap_disp="" ev_disp="" is_ev=0
  local line1="" line2=""
  sz=$(file_size_bytes "$f")
  size_s="$(format_bytes_human_aligned "$sz")"
  if dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) && [[ -n "$dur" ]]; then
    dur_disp=$(format_duration_display "$dur")
  else
    dur_disp="—"
  fi
  [[ -n "$gap_note" ]] && gap_disp="  ${gap_note}"
  if pgm_is_ev_clip_basename "$base"; then
    is_ev=1
    ev_disp="  [EV event clip]"
  fi
  if (( ! PGM_IO_WRAP )); then
    printf -v line1 '  %-*s %-*s  %s  %s%s%s' \
      "$PGM_IO_PART_W" "$part_lbl" "$PGM_IO_NAME_W" "$base" "$size_s" "$dur_disp" "$gap_disp" "$ev_disp"
    if (( is_ev && PGM_USE_COLORS )); then
      printf '%s%s%s\n' "$PGM_C_Y" "$line1" "$PGM_C_0"
    else
      printf '%s\n' "$line1"
    fi
    return 0
  fi
  printf -v line1 '  %-*s %s%s' "$PGM_IO_PART_W" "$part_lbl" "$base" "$ev_disp"
  printf -v line2 '  %-*s%s%s  %s%s' "$PGM_IO_LAB_W" "" "$PGM_IO_SEP" "$size_s" "$dur_disp" "$gap_disp"
  if (( is_ev && PGM_USE_COLORS )); then
    printf '%s%s%s\n' "$PGM_C_Y" "$line1" "$PGM_C_0"
    printf '%s%s%s\n' "$PGM_C_Y" "$line2" "$PGM_C_0"
  else
    printf '%s\n' "$line1"
    printf '%s\n' "$line2"
  fi
}

# Seconds from prev end (start+duration) to next start. Prints the integer delta.
pgm_inter_chapter_gap_seconds() {
  local prev_f="$1" next_f="$2"
  local prev_epoch next_epoch dur expected delta
  if delta=$(contour_chapter_time_delta "$prev_f" "$next_f" 2>/dev/null); then
    printf '%s\n' "$delta"
    return 0
  fi
  prev_epoch="$(pgm_hybrid_start_epoch "$prev_f" 2>/dev/null)" || return 1
  next_epoch="$(pgm_hybrid_start_epoch "$next_f" 2>/dev/null)" || return 1
  (( next_epoch >= prev_epoch )) || return 1
  dur=$(ffprobe_duration_seconds "$prev_f" 2>/dev/null) || dur=""
  [[ -n "$dur" ]] || return 1
  expected=$(awk -v p="$prev_epoch" -v d="$dur" 'BEGIN{printf "%d", p+d+0.5}')
  printf '%d\n' "$(( next_epoch - expected ))"
}

# One-line gap annotation for INPUT lists. Empty when gap cannot be computed.
pgm_format_gap_to_next_note() {
  local prev_f="$1" next_f="$2"
  local delta band="" signed
  delta=$(pgm_inter_chapter_gap_seconds "$prev_f" "$next_f" 2>/dev/null) || {
    printf ''
    return 1
  }
  if (( delta >= 0 )); then
    signed="+${delta} s"
  else
    signed="${delta} s"
  fi
  if contour_link_basename_parse "${prev_f##*/}" 2>/dev/null \
    && contour_link_basename_parse "${next_f##*/}" 2>/dev/null; then
    local tol max_stop suspect_max
    tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
    max_stop="${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}"
    suspect_max="${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}"
    [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
    [[ "$max_stop" =~ ^[0-9]+$ ]] || max_stop=12
    [[ "$suspect_max" =~ ^[0-9]+$ ]] || suspect_max=45
    if (( delta >= -tol && delta <= max_stop )); then
      band="confident"
    elif (( delta > max_stop && delta <= suspect_max )); then
      band="review"
    fi
  fi
  if [[ -n "$band" ]]; then
    printf 'gap %s (%s)' "$signed" "$band"
  else
    printf 'gap %s' "$signed"
  fi
}

# INPUT section, then OUTPUT section (narrower than side-by-side layout).
print_merge_group_io_block() {
  local output_file="$1"
  shift
  local -a files=("$@")
  local f input_total=0 out_sz=0 input_dur_total=0
  local base part_lbl dur gap_note
  local input_total_s output_total_s output_note input_dur_s sep line width
  local i n=${#files[@]} name_w=0 wrap=0 gap_next
  local -a part_lbls=() gap_notes=()

  for f in "${files[@]}"; do
    sz=$(file_size_bytes "$f")
    (( input_total += sz ))
    if dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) && [[ -n "$dur" ]]; then
      input_dur_total=$(awk -v a="$input_dur_total" -v b="$dur" 'BEGIN{printf "%.3f", a+b}')
    fi
    base="${f##*/}"
    (( ${#base} > name_w )) && name_w=${#base}
  done

  # Labels and gaps once; then pick one-line or wrapped layout for the whole block.
  for (( i = 0; i < n; i++ )); do
    f="${files[i]}"
    base="${f##*/}"
    if part_lbl=$(chapter_part_from_basename "$base" 2>/dev/null); then
      part_lbl=$(printf 'part %02d' "$part_lbl")
    else
      part_lbl=""
    fi
    part_lbls+=("$part_lbl")
    gap_next=""
    if (( i + 1 < n )); then
      gap_next=$(pgm_format_gap_to_next_note "$f" "${files[i + 1]}" 2>/dev/null) || gap_next=""
    fi
    gap_notes+=("$gap_next")
  done
  PGM_IO_NAME_W=$name_w
  PGM_IO_WRAP=0
  width="$(pgm_effective_line_width)"
  for (( i = 0; i < n; i++ )); do
    pgm_io_input_line_text "${part_lbls[i]}" "${files[i]}" "${gap_notes[i]}"
    if (( ${#PGM_IO_LINE_TEXT} > width )); then
      wrap=1
      break
    fi
  done
  PGM_IO_WRAP=$wrap
  if (( wrap )); then
    PGM_IO_LAB_W=$(( PGM_IO_PART_W + 3 ))
    PGM_IO_SEP=" "
  else
    PGM_IO_LAB_W=$(( PGM_IO_PART_W + 1 + name_w ))
    PGM_IO_SEP="  "
  fi
  (( PGM_IO_LAB_W < 11 )) && PGM_IO_LAB_W=11

  if [[ -e "$output_file" ]]; then
    out_sz=$(file_size_bytes "$output_file")
    output_total_s="$(format_bytes_human_aligned "$out_sz")"
    output_note="(on disk)"
    if dur=$(ffprobe_duration_seconds "$output_file" 2>/dev/null) && [[ -n "$dur" ]]; then
      output_note+="  $(format_duration_display "$dur")"
    fi
  else
    printf -v output_total_s '%48s' "—"
    output_note="(not created yet)"
  fi
  input_total_s="$(format_bytes_human_aligned "$input_total")"
  sep=$(printf '%*s' 72 '' | tr ' ' '-')

  echo "  INPUT (${#files[@]} parts)"
  printf '  %s\n' "$sep"
  for (( i = 0; i < n; i++ )); do
    pgm_io_input_line "${part_lbls[i]}" "${files[i]}" "${gap_notes[i]}"
  done
  if [[ -n "$input_dur_total" ]] && awk -v d="$input_dur_total" 'BEGIN{exit !(d>0)}'; then
    input_dur_s=$(format_duration_display "$input_dur_total")
  else
    input_dur_s="—"
  fi
  printf '  %-*s%s%s  %s\n' "$PGM_IO_LAB_W" "Total:" "$PGM_IO_SEP" \
    "$input_total_s" "$input_dur_s"
  echo
  echo "  OUTPUT"
  printf '  %s\n' "$sep"
  printf '  %s\n' "${output_file}"
  printf '  %-*s%s%s  %s\n' "$PGM_IO_LAB_W" "Total:" "$PGM_IO_SEP" \
    "$output_total_s" "$output_note"
}

# Absolute size difference (always non-negative).
format_bytes_abs_human() {
  local bytes="$1"
  if (( bytes < 0 )); then
    bytes=$(( -bytes ))
  fi
  format_bytes_human "$bytes"
}

# Describe which side is larger: input parts vs merged output (positive difference only).
format_size_comparison_line() {
  local input_total="$1" output_bytes="$2"
  local diff=0 note=""
  if (( input_total > output_bytes )); then
    diff=$(( input_total - output_bytes ))
    note="input files are larger than output"
  elif (( output_bytes > input_total )); then
    diff=$(( output_bytes - input_total ))
    note="output is larger than input files"
  else
    note="input total and output are the same size"
  fi
  printf '  %-*s%s%s — %s\n' "${PGM_IO_LAB_W:-11}" "Difference:" "${PGM_IO_SEP:-  }" \
    "$(format_bytes_human_aligned "$diff")" "$note"
}

# Background exiftool PID while rewriting a merge output (for Ctrl-C / progress).
PGM_EXIFTOOL_REWRITE_PID=""
# Show *_exiftool_tmp progress when the target is at least this large (default 50 MiB).
PGM_EXIFTOOL_PROGRESS_MIN_BYTES="${PGM_EXIFTOOL_PROGRESS_MIN_BYTES:-52428800}"

pgm_exiftool_rewrite_kill_child() {
  local pid="${PGM_EXIFTOOL_REWRITE_PID:-}"
  [[ -n "$pid" ]] || return 0
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  PGM_EXIFTOOL_REWRITE_PID=""
}

# INT while an exiftool rewrite is running: stop the child, then the usual cleanup.
_pgm_exiftool_rewrite_on_int() {
  pgm_exiftool_rewrite_kill_child
  if declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  fi
  if [[ -n "${VIDEO_MERGE_OUT_FILE:-}" ]]; then
    video_merge_ctrl_c
  else
    ctrl_c
  fi
}

pgm_exiftool_rewrite_restore_int_trap() {
  # Always keep summary-on-INT (header ctrl_c alone skips print_pgm_timing_summary).
  trap video_merge_ctrl_c INT
}

format_bytes_short() {
  local bytes="${1:-0}"
  [[ "$bytes" =~ ^[0-9]+$ ]] || bytes=0
  awk -v b="$bytes" 'BEGIN {
    if (b >= 1073741824) printf "%.2f GiB", b / 1073741824.0
    else if (b >= 1048576) printf "%.1f MiB", b / 1048576.0
    else if (b >= 1024) printf "%.1f KiB", b / 1024.0
    else printf "%d B", b
  }'
}

# Rewrite one file with exiftool; for large targets, show % from growing *_exiftool_tmp.
# Usage: pgm_run_exiftool_rewrite_with_progress DEST PHASE exiftool [args…]
pgm_run_exiftool_rewrite_with_progress() {
  local dest="$1" phase="$2"
  shift 2
  local expected=0 cur=0 pct=0 pid rc=0 tmp min_b
  local width bar_w=20 filled empty msg room base
  local bar="" i

  [[ -f "$dest" ]] || return 1
  (( $# >= 1 )) || return 1
  expected="$(file_size_bytes "$dest")"
  [[ "$expected" =~ ^[0-9]+$ ]] || expected=0
  tmp="${dest}_exiftool_tmp"
  min_b="${PGM_EXIFTOOL_PROGRESS_MIN_BYTES:-52428800}"
  [[ "$min_b" =~ ^[0-9]+$ ]] || min_b=52428800

  trap _pgm_exiftool_rewrite_on_int INT
  "$@" >/dev/null 2>&1 &
  pid=$!
  PGM_EXIFTOOL_REWRITE_PID=$pid

  if (( expected < min_b )) || [[ ! -t 1 ]]; then
    wait "$pid"
    rc=$?
    PGM_EXIFTOOL_REWRITE_PID=""
    pgm_exiftool_rewrite_restore_int_trap
    return "$rc"
  fi

  while kill -0 "$pid" 2>/dev/null; do
    cur=0
    if [[ -f "$tmp" ]]; then
      cur="$(file_size_bytes "$tmp")"
      [[ "$cur" =~ ^[0-9]+$ ]] || cur=0
    fi
    if (( expected > 0 )); then
      pct=$(( cur * 100 / expected ))
      (( pct > 99 )) && pct=99
    else
      pct=0
    fi
    filled=$(( pct * bar_w / 100 ))
    empty=$(( bar_w - filled ))
    bar=""
    for (( i = 0; i < filled; i++ )); do bar+="#"; done
    for (( i = 0; i < empty; i++ )); do bar+="-"; done
    base="${dest##*/}"
    printf -v msg '%s %s  %3d%% [%s]  %s / %s' \
      "$(pgm_ts)" "$phase" "$pct" "$bar" \
      "$(format_bytes_short "$cur")" "$(format_bytes_short "$expected")"
    width="$(pgm_effective_line_width)"
    room=$(( width - ${#msg} - 2 ))
    if (( room >= 8 )) && [[ -n "$base" ]]; then
      if (( ${#base} > room )); then
        base="…${base: -$(( room - 1 ))}"
      fi
      msg+="  ${base}"
    fi
    if (( ${#msg} > width )); then
      msg="${msg:0:width}"
    fi
    printf '\r%s\033[K' "$msg"
    PGM_PROGRESS_ACTIVE=1
    sleep 0.5
  done

  wait "$pid"
  rc=$?
  PGM_EXIFTOOL_REWRITE_PID=""
  pgm_exiftool_rewrite_restore_int_trap
  if (( rc == 0 && expected > 0 )); then
    bar=""
    for (( i = 0; i < bar_w; i++ )); do bar+="#"; done
    printf -v msg '%s %s  %3d%% [%s]  %s / %s  %s' \
      "$(pgm_ts)" "$phase" 100 "$bar" \
      "$(format_bytes_short "$expected")" "$(format_bytes_short "$expected")" "${dest##*/}"
    width="$(pgm_effective_line_width)"
    if (( ${#msg} > width )); then
      msg="${msg:0:width}"
    fi
    printf '\r%s\033[K' "$msg"
    PGM_PROGRESS_ACTIVE=1
  fi
  pgm_progress_end
  return "$rc"
}

video_merge_ctrl_c() {
  local out="${VIDEO_MERGE_OUT_FILE:-}"
  if declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  fi
  pgm_exiftool_rewrite_kill_child
  pgm_join_preview_cleanup
  pgm_join_preview_cleanup_dir "$(pwd)"
  if [[ -n "$out" ]]; then
    # Merge and post-merge (exiftool) may leave a partial final name or sidecar temps.
    rm -f -- "$out" "${out}_exiftool_tmp" "${out}.meta.tmp."* 2>/dev/null || true
    echo "$(pgm_ts) Removed incomplete output: ${out}"
    VIDEO_MERGE_OUT_FILE=""
  fi
  if [[ -n "${MERGE_TMP_DIR}" && -d "${MERGE_TMP_DIR}" ]]; then
    rm -rf -- "${MERGE_TMP_DIR}"
    echo "$(pgm_ts) Removed temp merge directory: ${MERGE_TMP_DIR}"
    MERGE_TMP_DIR=""
  fi
  echo
  echo "$(pgm_ts) Interrupted (Ctrl-C)."
  print_pgm_timing_summary
  ctrl_c
}

# True if basename is an existing merge output (skip as input).
is_concat_output_basename() {
  local base="${1%.*}"
  # …_concat.mp4 (legacy) or …_concat_parts_01-06[_Proxy].mp4
  [[ "${base}" == *_concat ]] && return 0
  [[ "${base}" =~ _concat_parts_[0-9]{2}-[0-9]{2}(_Proxy)?$ ]] && return 0
  return 1
}

# Set by concat_parse_cam_part_range: stem/camera token and part range from output name.
CONCAT_PARSE_CAM=""
CONCAT_PARSE_STEM=""
CONCAT_PARSE_PROXY=""
CONCAT_PARSE_FIRST=0
CONCAT_PARSE_LAST=0
CONCAT_DASH_START=""
CONCAT_DASH_END=""
CONCAT_DASH_LETTER=""
PGM_ORPHAN_CONCAT_COUNT=0

# Parse <stem>_concat_parts_01-04[_Proxy], legacy <stem>_parts_01-04[_Proxy]_concat,
# or legacy *_part_04_concat basename.
concat_parse_cam_part_range() {
  local base="$1"
  CONCAT_PARSE_CAM=""
  CONCAT_PARSE_STEM=""
  CONCAT_PARSE_PROXY=""
  CONCAT_PARSE_FIRST=0
  CONCAT_PARSE_LAST=0
  if [[ "$base" =~ ^(.+)_concat_parts_([0-9]{2})-([0-9]{2})(_Proxy)?\.[mM][pP]4$ ]]; then
    CONCAT_PARSE_STEM="${BASH_REMATCH[1]}"
    CONCAT_PARSE_PROXY="${BASH_REMATCH[4]}"
    CONCAT_PARSE_FIRST=$((10#${BASH_REMATCH[2]}))
    CONCAT_PARSE_LAST=$((10#${BASH_REMATCH[3]}))
    CONCAT_PARSE_CAM="$(gopro_camera_suffix_from_basename "$base" 2>/dev/null || true)"
    return 0
  fi
  if [[ "$base" =~ ^(.+)_parts_([0-9]{2})-([0-9]{2})(_Proxy)?_concat\.[mM][pP]4$ ]]; then
    CONCAT_PARSE_STEM="${BASH_REMATCH[1]}"
    CONCAT_PARSE_PROXY="${BASH_REMATCH[4]}"
    CONCAT_PARSE_FIRST=$((10#${BASH_REMATCH[2]}))
    CONCAT_PARSE_LAST=$((10#${BASH_REMATCH[3]}))
    CONCAT_PARSE_CAM="$(gopro_camera_suffix_from_basename "$base" 2>/dev/null || true)"
    return 0
  fi
  if [[ "$base" =~ _-__-_([^/]+)_part_([0-9]{2})_concat\.[mM][pP]4$ ]]; then
    CONCAT_PARSE_CAM="${BASH_REMATCH[1]}"
    CONCAT_PARSE_FIRST=$((10#${BASH_REMATCH[2]}))
    CONCAT_PARSE_LAST=$CONCAT_PARSE_FIRST
    return 0
  fi
  return 1
}

# 20260926_110627-20260926_130427_-_-_70mai-A510_FrontCam_concat.mp4
# Older files use 20260926-110627_20260926-130427_70mai-A510_FrontCam_concat.mp4.
# Start and end are the first and last NO* filename times. Camera is FrontCam/BackCam.
concat_parse_dashcam_output() {
  local base="$1"
  CONCAT_PARSE_CAM=""
  CONCAT_PARSE_STEM=""
  CONCAT_PARSE_PROXY=""
  CONCAT_PARSE_FIRST=0
  CONCAT_PARSE_LAST=0
  CONCAT_DASH_START=""
  CONCAT_DASH_END=""
  CONCAT_DASH_LETTER=""
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})-([0-9]{8})_([0-9]{6})_-_-_(.+)_(FrontCam|BackCam|[A-Za-z])_concat\.[mM][pP]4$ ]] \
    || [[ "$base" =~ ^([0-9]{8})-([0-9]{6})_([0-9]{8})-([0-9]{6})_(.+)_(FrontCam|BackCam|[A-Za-z])_concat\.[mM][pP]4$ ]]; then
    CONCAT_DASH_START="${BASH_REMATCH[1]}${BASH_REMATCH[2]}"
    CONCAT_DASH_END="${BASH_REMATCH[3]}${BASH_REMATCH[4]}"
    CONCAT_PARSE_STEM="${BASH_REMATCH[5]}"
    CONCAT_PARSE_CAM="${BASH_REMATCH[6]}"
    case "$CONCAT_PARSE_CAM" in
      FrontCam) CONCAT_DASH_LETTER=F ;;
      BackCam)  CONCAT_DASH_LETTER=B ;;
      *) CONCAT_DASH_LETTER=$(printf '%s' "$CONCAT_PARSE_CAM" | tr '[:lower:]' '[:upper:]') ;;
    esac
    return 0
  fi
  return 1
}

# YYYYMMDDHHMMSS from a 70mai filename clock → 2026-09-26 11:06:27
dashcam_key_display() {
  local k="$1"
  printf '%s-%s-%s %s:%s:%s\n' \
    "${k:0:4}" "${k:4:2}" "${k:6:2}" \
    "${k:8:2}" "${k:10:2}" "${k:12:2}"
}

# How many NO* clips of this camera have a filename start from start_key through end_key.
count_dashcam_chapters_in_window() {
  local start_key="$1" end_key="$2" letter="$3"
  shift 3
  local -a all_mp4=("$@")
  local f base key found=0
  letter=$(printf '%s' "$letter" | tr '[:lower:]' '[:upper:]')
  for f in "${all_mp4[@]}"; do
    base="${f##*/}"
    is_concat_output_basename "$base" && continue
    dashcam_parse_basename "$base" || continue
    [[ "$DASHCAM_CAM" == "$letter" ]] || continue
    key="${DASHCAM_DATE}${DASHCAM_TIME}"
    [[ "$key" < "$start_key" ]] && continue
    [[ "$key" > "$end_key" ]] && continue
    (( found++ )) || true
  done
  printf '%d\n' "$found"
}

chapter_input_matches_stem_part() {
  local base="$1" stem="$2" part="$3" proxy_suffix="${4:-}"
  local pp want want_uc
  pp=$(printf '%02d' "$part")
  want="${stem}_part_${pp}${proxy_suffix}.mp4"
  want_uc="${stem}_part_${pp}${proxy_suffix}.MP4"
  [[ "$base" == "$want" || "$base" == "$want_uc" ]]
}

chapter_input_matches_cam_part() {
  local base="$1" cam="$2" part="$3"
  local pp
  pp=$(printf '%02d' "$part")
  [[ "$base" =~ _-__-_${cam}_part_${pp}(_Proxy)?\.[mM][pP]4$ ]]
}

# How many distinct parts exist as chapter inputs for a concat output's range.
count_chapter_inputs_for_concat_range() {
  local first="$1" last="$2" stem="$3" proxy_suffix="${4:-}" cam="${5:-}"
  shift 5
  local -a all_mp4=("$@")
  local f base p found=0
  for (( p = first; p <= last; p++ )); do
    for f in "${all_mp4[@]}"; do
      base="${f##*/}"
      is_concat_output_basename "$base" && continue
      if [[ -n "$stem" ]]; then
        chapter_input_matches_stem_part "$base" "$stem" "$p" "$proxy_suffix" || continue
      elif [[ -n "$cam" ]]; then
        chapter_input_matches_cam_part "$base" "$cam" "$p" || continue
      else
        continue
      fi
      (( found++ ))
      break
    done
  done
  printf '%d\n' "$found"
}

print_orphan_concat_section() {
  local -a all_mp4=("$@")
  local f base cam stem proxy first last expected found note sep sz
  local kind start_key end_key
  local -a orphans=() concat_files=()
  local i=0 n=0
  PGM_ORPHAN_CONCAT_COUNT=0

  for f in "${all_mp4[@]}"; do
    base="${f##*/}"
    is_concat_output_basename "$base" || continue
    concat_files+=("$f")
  done
  n=${#concat_files[@]}
  if (( n > 0 )); then
    echo "$(pgm_ts) Checking merged outputs for missing input chapters…"
  fi
  for f in "${concat_files[@]}"; do
    (( i++ )) || true
    base="${f##*/}"
    pgm_progress_update "Orphan merges" "$i" "$n" "$f"
    if dashcam_piece_is_chained "$f"; then
      continue
    fi
    if concat_parse_dashcam_output "$base"; then
      found=$(count_dashcam_chapters_in_window \
        "$CONCAT_DASH_START" "$CONCAT_DASH_END" "$CONCAT_DASH_LETTER" "${all_mp4[@]}")
      if (( found > 0 )); then
        continue
      fi
      orphans+=( "${f}|no input chapters in this folder|${CONCAT_PARSE_STEM}|${CONCAT_PARSE_CAM}|0|0|0|0|dashcam|${CONCAT_DASH_START}|${CONCAT_DASH_END}" )
      continue
    fi
    if ! concat_parse_cam_part_range "$base"; then
      orphans+=( "${f}|unparseable concat name||||0|0|0|0|other|" )
      continue
    fi
    cam="$CONCAT_PARSE_CAM"
    stem="$CONCAT_PARSE_STEM"
    proxy="$CONCAT_PARSE_PROXY"
    first="$CONCAT_PARSE_FIRST"
    last="$CONCAT_PARSE_LAST"
    expected=$(( last - first + 1 ))
    found=$(count_chapter_inputs_for_concat_range "$first" "$last" "$stem" "$proxy" "$cam" "${all_mp4[@]}")
    if (( found >= expected )); then
      continue
    fi
    if (( found == 0 )); then
      note="no input chapters in this folder"
    else
      note="only ${found} of ${expected} input chapter(s) present"
    fi
    orphans+=( "${f}|${note}|${stem}|${cam}|${first}|${last}|${expected}|${found}|gopro|" )
  done
  pgm_progress_end

  PGM_ORPHAN_CONCAT_COUNT=${#orphans[@]}
  (( PGM_ORPHAN_CONCAT_COUNT > 0 )) || return 0

  sep=$(printf '%*s' 72 '' | tr ' ' '-')
  echo "Merged outputs without input chapters in this folder:"
  printf '  %s\n' "$sep"
  for entry in "${orphans[@]}"; do
    IFS='|' read -r f note stem cam first last expected found kind start_key end_key <<< "$entry"
    base="${f##*/}"
    sz=$(file_size_bytes "$f")
    printf '  %s\n' "$base"
    printf '    %s\n' "$(format_bytes_human_aligned "$sz")"
    if [[ "$kind" == dashcam ]]; then
      printf '    Journey: %s – %s\n' \
        "$(dashcam_key_display "$start_key")" "$(dashcam_key_display "$end_key")"
      printf '    Camera: %s\n' "$cam"
    elif [[ -n "$stem" ]]; then
      printf '    Stem: %s  parts %02d-%02d\n' "$stem" "$first" "$last"
      [[ -n "$cam" ]] && printf '    Camera: %s\n' "$cam"
    elif [[ -n "$cam" ]]; then
      printf '    Camera: %s  parts %02d-%02d\n' "$cam" "$first" "$last"
    fi
    printf '    Status: %s\n' "$note"
    echo
  done
}

# Print decimal part number to stdout, or return 1 if not a _part_XX chapter name.
chapter_part_from_basename() {
  local base="$1"
  if [[ "$base" =~ _part_([0-9]{2})(_Proxy)?\.[mM][pP]4$ ]]; then
    printf '%d\n' "$((10#${BASH_REMATCH[1]}))"
    return 0
  fi
  return 1
}

chapter_camera_from_basename() {
  local base="$1"
  if gopro_camera_suffix_from_basename "$base"; then
    return 0
  fi
  if [[ "$base" =~ _-__-_([^/]+)_part_[0-9]{2} ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  return 1
}

# rename.sh capture-mode token on stem (Timelapse_2_1sec or bare Timelapse); rate may contain underscores.
gopro_capture_mode_token_from_stem() {
  local stem="$1"
  if [[ "$stem" =~ ^(.+)_(Timewarp|Timelapse)$ ]]; then
    printf '%s\n' "${BASH_REMATCH[2]}"
    return 0
  fi
  if [[ "$stem" =~ ^(.+)_(Timewarp|Timelapse)_(.+)$ ]]; then
    printf '%s_%s\n' "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}"
    return 0
  fi
  return 1
}

gopro_stem_without_capture_mode() {
  local stem="$1"
  if [[ "$stem" =~ ^(.+)_(Timewarp|Timelapse)$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  if [[ "$stem" =~ ^(.+)_(Timewarp|Timelapse)_.+$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  printf '%s\n' "$stem"
}

# GoPro clip without _part_XX: YYYYMMDD_HHMMSS[a]_…_GOPRO7_BLACK.MP4 or …_GOPRO10_BLACK_GX013496.MP4
# Optional single letter after HHMMSS (…_200322a_…) or after the camera token (…_GOPRO10_BLACKa.MP4)
# is rename-style chapter disambiguation when several chapters share one start time.
# Sets GOPRO_CAM_LETTER when the letter is on the camera token (empty otherwise).
# Sets GOPRO_PARSED_CAM and optional GOPRO_CAM_LETTER; also prints camera on stdout
# (for legacy cam=$(…) callers). Prefer reading GOPRO_PARSED_CAM when letter is needed.
gopro_camera_suffix_from_basename() {
  local base="$1"
  GOPRO_CAM_LETTER=""
  GOPRO_PARSED_CAM=""
  if [[ "$base" =~ _(GOPRO[0-9]+_[A-Z0-9]+)_([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    printf '%s\n' "$GOPRO_PARSED_CAM"
    return 0
  fi
  # rename.sh camera + GX chapter: …_GoPro_Hero10_Black_GX013404.mp4
  # Must run before the plain GoPro_* match, which would swallow GX into the camera name.
  if [[ "$base" =~ _(GoPro_[A-Za-z0-9_]+)_([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    if [[ ! "$GOPRO_PARSED_CAM" =~ _(Timewarp|Timelapse)$ ]]; then
      printf '%s\n' "$GOPRO_PARSED_CAM"
      return 0
    fi
  fi
  # Trailing letter after UPPERCASE model: GOPRO10_BLACKa.MP4 → cam BLACK, letter a
  if [[ "$base" =~ (GOPRO[0-9]+_[A-Z0-9]+)([a-zA-Z])?\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    GOPRO_CAM_LETTER="${BASH_REMATCH[2]}"
    printf '%s\n' "$GOPRO_PARSED_CAM"
    return 0
  fi
  # rename.sh Timewarp/Timelapse before .mp4 (bare, with rate, and/or _part_XX):
  # …_GOPRO7_BLACK_Timelapse.mp4 / …_Timelapse_2_1sec.mp4 / …_Timelapse_part_01.mp4
  if [[ "$base" =~ (GOPRO[0-9]+_[A-Z0-9]+)_(Timewarp|Timelapse)(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    printf '%s\n' "$GOPRO_PARSED_CAM"
    return 0
  fi
  if [[ "$base" =~ (GOPRO[0-9]+_[A-Z0-9]+)_(Timewarp|Timelapse)_[^./]+(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    printf '%s\n' "$GOPRO_PARSED_CAM"
    return 0
  fi
  if [[ "$base" =~ (GoPro_[A-Za-z0-9_]+)_(Timewarp|Timelapse)(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    printf '%s\n' "$GOPRO_PARSED_CAM"
    return 0
  fi
  if [[ "$base" =~ (GoPro_[A-Za-z0-9_]+)_(Timewarp|Timelapse)_[^./]+(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    printf '%s\n' "$GOPRO_PARSED_CAM"
    return 0
  fi
  # Plain rename.sh camera token: …_GoPro_Hero7_Black.mp4 / …_GoPro_Hero7_Black_part_01.mp4
  if [[ "$base" =~ (GoPro_[A-Za-z0-9_]+)(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    GOPRO_PARSED_CAM="${BASH_REMATCH[1]}"
    # Reject if the "camera" still ends with Timewarp/Timelapse (should have matched above).
    if [[ ! "$GOPRO_PARSED_CAM" =~ _(Timewarp|Timelapse)$ ]]; then
      printf '%s\n' "$GOPRO_PARSED_CAM"
      return 0
    fi
  fi
  return 1
}

# Optional GX-style chapter token (GX013496) before .MP4.
gopro_chapter_suffix_from_basename() {
  local base="$1"
  if [[ "$base" =~ _([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  return 1
}

gopro_timestamp_cam_from_basename() {
  local base="$1"
  GOPRO_TS_DATE=""
  GOPRO_TS_TIME=""
  GOPRO_TS_LETTER=""
  GOPRO_TS_CAM=""
  GOPRO_TS_CHAPTER=""
  GOPRO_CAM_LETTER=""
  GOPRO_PARSED_CAM=""
  # With GX chapter token: date_time[letter]_middle_CAMERA_GXnnnnnn.ext
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})([a-zA-Z])?_(.*)_((GOPRO[0-9]+_[A-Z0-9]+))_([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    GOPRO_TS_DATE="${BASH_REMATCH[1]}"
    GOPRO_TS_TIME="${BASH_REMATCH[2]}"
    GOPRO_TS_LETTER="${BASH_REMATCH[3]}"
    GOPRO_TS_CAM="${BASH_REMATCH[5]}"
    GOPRO_TS_CHAPTER="${BASH_REMATCH[7]}"
    return 0
  fi
  # rename.sh camera + GX: …_GoPro_Hero10_Black_GX013404.mp4
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})([a-zA-Z])?_(.*)_((GoPro_[A-Za-z0-9_]+))_([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    GOPRO_TS_DATE="${BASH_REMATCH[1]}"
    GOPRO_TS_TIME="${BASH_REMATCH[2]}"
    GOPRO_TS_LETTER="${BASH_REMATCH[3]}"
    GOPRO_TS_CAM="${BASH_REMATCH[5]}"
    GOPRO_TS_CHAPTER="${BASH_REMATCH[7]}"
    if [[ ! "$GOPRO_TS_CAM" =~ _(Timewarp|Timelapse)$ ]]; then
      return 0
    fi
  fi
  # date_time[letter]_… — call camera parser without $() so GOPRO_CAM_LETTER is not lost in a subshell
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})([a-zA-Z])?_ ]]; then
    GOPRO_TS_DATE="${BASH_REMATCH[1]}"
    GOPRO_TS_TIME="${BASH_REMATCH[2]}"
    GOPRO_TS_LETTER="${BASH_REMATCH[3]}"
  else
    return 1
  fi
  if ! gopro_camera_suffix_from_basename "$base" >/dev/null; then
    return 1
  fi
  GOPRO_TS_CAM="$GOPRO_PARSED_CAM"
  # Prefer time-letter; else use camera-letter (…_GOPRO10_BLACKa).
  if [[ -z "${GOPRO_TS_LETTER}" && -n "${GOPRO_CAM_LETTER:-}" ]]; then
    GOPRO_TS_LETTER="$GOPRO_CAM_LETTER"
  fi
  # If the camera path matched GoPro_*_GXnnnn, recover the chapter token.
  if [[ -z "${GOPRO_TS_CHAPTER}" ]] && [[ "$base" =~ _([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    GOPRO_TS_CHAPTER="${BASH_REMATCH[1]}"
  fi
  return 0
}

# Middle part of GoPro basename (between timestamp[+letter] and camera suffix[+letter]).
gopro_middle_from_basename() {
  local base="$1" mid
  gopro_timestamp_cam_from_basename "$base" || return 1
  if [[ "$base" =~ ^[0-9]{8}_[0-9]{6}[a-zA-Z]?_(.*)_((GOPRO[0-9]+_[A-Z0-9]+))_([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    mid="${BASH_REMATCH[1]}"
  elif [[ "$base" =~ ^[0-9]{8}_[0-9]{6}[a-zA-Z]?_(.*)_((GoPro_[A-Za-z0-9_]+))_([A-Z]{2}[0-9]{4,6})\.[mM][pP]4$ ]]; then
    mid="${BASH_REMATCH[1]}"
  elif [[ "$base" =~ ^[0-9]{8}_[0-9]{6}[a-zA-Z]?_(.*)_(GOPRO[0-9]+_[A-Z0-9]+)_(Timewarp|Timelapse)(_[^./]+)?(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    mid="${BASH_REMATCH[1]}"
  elif [[ "$base" =~ ^[0-9]{8}_[0-9]{6}[a-zA-Z]?_(.*)_(GOPRO[0-9]+_[A-Z0-9]+)[a-zA-Z]?(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    mid="${BASH_REMATCH[1]}"
  elif [[ "$base" =~ ^[0-9]{8}_[0-9]{6}[a-zA-Z]?_(.*)_(GoPro_[A-Za-z0-9_]+)_(Timewarp|Timelapse)(_[^./]+)?(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    mid="${BASH_REMATCH[1]}"
  elif [[ "$base" =~ ^[0-9]{8}_[0-9]{6}[a-zA-Z]?_(.*)_(GoPro_[A-Za-z0-9_]+)(_part_[0-9]{2})?(_Proxy)?\.[mM][pP]4$ ]]; then
    mid="${BASH_REMATCH[1]}"
  else
    return 1
  fi
  printf '%s\n' "$mid"
}

# Grouping key: same date, time, camera, and middle (ignores per-file GX chapter / letter suffix).
gopro_recording_group_key_from_basename() {
  local base="$1" mid
  gopro_timestamp_cam_from_basename "$base" || return 1
  mid=$(gopro_middle_from_basename "$base" 2>/dev/null) || mid=""
  printf '%s_%s|%s|%s\n' "$GOPRO_TS_DATE" "$GOPRO_TS_TIME" "$GOPRO_TS_CAM" "$mid"
}

# Size-split session key: same calendar day + camera + session tokens.
# Leading HHMMSS may differ. Middle label word order is ignored (Migros_S29 vs S29_Migros)
# via gopro_session_key_from_basename; raw middle is only a fallback.
# When a GX/GH chapter token is present, also require the same recording number (last 4 digits)
# so GX013404…GX033404 stay together and GX013405 does not join them.
# Bare …_GoPro_Hero10_Black.mp4 (no GX) gets an empty recording field; see
# gopro_size_split_session_keys_compatible.
gopro_size_split_session_key_from_basename() {
  local base="$1" mid sess rec=""
  gopro_timestamp_cam_from_basename "$base" || return 1
  if [[ -n "${GOPRO_TS_CHAPTER:-}" && "$GOPRO_TS_CHAPTER" =~ ^[A-Z]{2}([0-9]{2})([0-9]{4})$ ]]; then
    rec="${BASH_REMATCH[2]}"
  fi
  if sess=$(gopro_session_key_from_basename "$base" 2>/dev/null) && [[ -n "$sess" ]]; then
    printf '%s|%s|%s|%s\n' "$GOPRO_TS_DATE" "$GOPRO_TS_CAM" "$sess" "$rec"
    return 0
  fi
  mid=$(gopro_middle_from_basename "$base" 2>/dev/null) || mid=""
  printf '%s|%s|%s|%s\n' "$GOPRO_TS_DATE" "$GOPRO_TS_CAM" "$mid" "$rec"
}

# True when two size-split session keys refer to the same day/camera/session.
# An empty recording id (no GX/GH token) is compatible with any recording id; once both
# sides have a recording id they must match. Callers should lock the run key to the first
# non-empty recording id so a later GX session that day does not keep matching.
gopro_size_split_session_keys_compatible() {
  local a="$1" b="$2"
  local a_date a_cam a_sess a_rec b_date b_cam b_sess b_rec
  [[ -n "$a" && -n "$b" ]] || return 1
  [[ "$a" == "$b" ]] && return 0
  IFS='|' read -r a_date a_cam a_sess a_rec <<<"$a"
  IFS='|' read -r b_date b_cam b_sess b_rec <<<"$b"
  [[ "$a_date" == "$b_date" && "$a_cam" == "$b_cam" && "$a_sess" == "$b_sess" ]] || return 1
  [[ -z "$a_rec" || -z "$b_rec" || "$a_rec" == "$b_rec" ]]
}

# GoPro chapter number from GX/GH token (GX023379 → 2), or 0 if none.
gopro_gx_chapter_number_from_basename() {
  local base="$1" ch
  ch=$(gopro_chapter_suffix_from_basename "$base" 2>/dev/null) || { printf '0\n'; return 0; }
  if [[ "$ch" =~ ^[A-Z]{2}([0-9]{2})[0-9]{4}$ ]]; then
    printf '%d\n' "$((10#${BASH_REMATCH[1]}))"
    return 0
  fi
  printf '0\n'
}

# Next lowercase letter after $1 (a→b); empty if not a–y.
gopro_next_chapter_letter() {
  local letter="${1,,}" alphabet=abcdefghijklmnopqrstuvwxyz idx
  [[ "$letter" =~ ^[a-y]$ ]] || { printf ''; return 1; }
  idx=${alphabet%%"${letter}"*}
  idx=${#idx}
  printf '%s\n' "${alphabet:$((idx + 1)):1}"
}

# True when files share one recording stamp/camera/middle and chapter letters are a,b,c… consecutive.
# Rename-style disambiguation (…_200322a_… or …_GOPRO10_BLACKa.MP4) — merge at any size, like part_01.
gopro_letter_chapter_run_ok() {
  local -a files=("$@")
  local f base key0="" key letter prev="" expected
  (( ${#files[@]} >= 2 )) || return 1
  for f in "${files[@]}"; do
    base="${f##*/}"
    if chapter_part_from_basename "$base" >/dev/null 2>&1; then
      return 1
    fi
    gopro_timestamp_cam_from_basename "$base" || return 1
    letter="${GOPRO_TS_LETTER,,}"
    [[ "$letter" =~ ^[a-z]$ ]] || return 1
    key=$(gopro_recording_group_key_from_basename "$base") || return 1
    if [[ -z "$key0" ]]; then
      [[ "$letter" == a ]] || return 1
      key0="$key"
      prev="$letter"
      continue
    fi
    [[ "$key" == "$key0" ]] || return 1
    expected=$(gopro_next_chapter_letter "$prev") || return 1
    [[ "$letter" == "$expected" ]] || return 1
    prev="$letter"
  done
  return 0
}

# Sort key for size-split singles (time order, then letter a/b/c…, then GX chapter number).
gopro_size_split_sort_key() {
  local f="$1" base ch sort_num letter_key
  base="${f##*/}"
  gopro_timestamp_cam_from_basename "$base" || { printf '%s\n' "$base"; return 0; }
  sort_num=0
  if [[ -n "${GOPRO_TS_CHAPTER:-}" && "$GOPRO_TS_CHAPTER" =~ ^[A-Z]{2}([0-9]+)$ ]]; then
    sort_num=$((10#${BASH_REMATCH[1]}))
  fi
  # Empty letter sorts before 'a' (use '_' so plain HHMMSS comes first within same second).
  letter_key="${GOPRO_TS_LETTER:-_}"
  printf '%s_%s_%s_%06d_%s\n' "$GOPRO_TS_DATE" "$GOPRO_TS_TIME" "$letter_key" "$sort_num" "$base"
}

# Seconds since midnight from HHMMSS (for same-day checks without date(1)).
gopro_hhmmss_to_seconds() {
  local t="$1"
  awk -v t="$t" 'BEGIN {
    h=int(substr(t,1,2)); m=int(substr(t,3,2)); s=int(substr(t,5,2));
    printf "%d\n", h*3600+m*60+s
  }'
}

# Epoch seconds for YYYYMMDD + HHMMSS (uses date(1) when available).
gopro_datetime_to_epoch() {
  local d="$1" t="$2" iso
  iso="${d:0:4}-${d:4:2}-${d:6:2} ${t:0:2}:${t:2:2}:${t:4:2}"
  if date -d "$iso" +%s 2>/dev/null; then
    return 0
  fi
  return 1
}

# 0 = next clip follows previous by hybrid start + duration (± tolerance).
size_split_chapter_timestamps_follow() {
  local prev_f="$1" next_f="$2"
  local pb prev_epoch next_epoch dur expected delta tol gap
  pb="${prev_f##*/}"
  prev_epoch="$(pgm_hybrid_start_epoch "$prev_f" 2>/dev/null)" || return 1
  next_epoch="$(pgm_hybrid_start_epoch "$next_f" 2>/dev/null)" || return 1

  if (( prev_epoch == next_epoch )); then
    return 0
  fi
  delta=$(( next_epoch - prev_epoch ))
  if (( delta >= -2 && delta <= 2 )); then
    return 0
  fi
  (( next_epoch >= prev_epoch )) || return 1

  # Next realtime chapter must start at prev start + duration. GoPro: ±2s.
  tol="${PGM_SIZE_SPLIT_TIME_TOLERANCE_SEC:-2}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=2
  dur=$(ffprobe_duration_seconds "$prev_f" 2>/dev/null) || dur=""

  if [[ -n "$dur" ]]; then
    expected=$(awk -v p="$prev_epoch" -v d="$dur" 'BEGIN{printf "%d", p+d+0.5}')
    delta=$(( next_epoch - expected ))
    if (( delta >= -tol && delta <= tol )); then
      return 0
    fi
  fi
  gap=$(( next_epoch - prev_epoch ))
  part_chapter_timelapse_wall_clock_ok "$prev_f" "$gap" "$dur" && return 0
  # Without duration: bare _Timelapse chapters often sit ~20–80 min apart (Hero7 ~4 GB).
  if [[ -z "$dur" ]] && gopro_basename_is_timelapse "$pb" \
    && (( gap >= 1200 && gap <= 4800 )); then
    return 0
  fi
  return 1
}

gopro_token_is_noise() {
  local t="${1,,}"
  [[ "$t" =~ ^s[0-9]+$ ]] && return 0
  case "$t" in
    niecaly|film|proxy|black|gopro|niecalyfilm) return 0 ;;
  esac
  return 1
}

# Human session label for grouping (dermatolog-s29 vs farma-s29, order-independent).
gopro_session_key_from_basename() {
  local base="$1" mid t
  local -a tokens=() raw=()
  mid=$(gopro_middle_from_basename "$base") || return 1
  mapfile -t raw < <(
    # Hyphen last in the set so tr does not treat _-( as a reverse range.
    printf '%s\n' "$mid" | tr '_() -' '\n' | tr '[:upper:]' '[:lower:]' |
      grep -E '^[a-z0-9]{2,}$' | LC_ALL=C sort -u
  )
  for t in "${raw[@]}"; do
    gopro_token_is_noise "$t" && continue
    tokens+=( "$t" )
  done
  ((${#tokens[@]} > 0)) || return 1
  local IFS='-'
  printf '%s\n' "${tokens[*]}"
}

# Primary description token (dermatolog, farma).
gopro_description_from_basename() {
  local base="$1" mid
  mid=$(gopro_middle_from_basename "$base") || return 1
  printf '%s\n' "$mid" | tr '_() -' '\n' | tr '[:upper:]' '[:lower:]' |
    grep -E '^[a-z]{4,}$' | grep -Ev '^(s[0-9]+|niecaly|film|proxy|black|gopro)$' | head -1
}

# S29-style tag from basename, if present.
gopro_s_tag_from_basename() {
  local base="$1" mid raw
  mid=$(gopro_middle_from_basename "$base") || return 1
  raw=$(printf '%s\n' "$mid" | grep -oiE 's[0-9]{1,3}' | head -1) || return 1
  raw="${raw,,}"
  printf 'S%s\n' "${raw#s}"
}

# Session label for output names: S29_-_dermatolog
gopro_session_label_slug_from_basename() {
  local base="$1" s_tag="" desc="" key part
  s_tag=$(gopro_s_tag_from_basename "$base" 2>/dev/null) || s_tag=""
  desc=$(gopro_description_from_basename "$base" 2>/dev/null) || desc=""
  if [[ -z "$s_tag" || -z "$desc" ]]; then
    key=$(gopro_session_key_from_basename "$base" 2>/dev/null) || key=""
    if [[ -n "$key" ]]; then
      IFS='-' read -r -a parts <<< "$key"
      for part in "${parts[@]}"; do
        [[ -z "$part" ]] && continue
        if [[ "$part" =~ ^s[0-9]+$ ]]; then
          s_tag="S${part#s}"
        elif [[ -z "$desc" ]]; then
          desc="$part"
        fi
      done
    fi
  fi
  if [[ -n "$s_tag" && -n "$desc" ]]; then
    printf '%s_-_-%s' "$s_tag" "$desc"
    return 0
  fi
  [[ -n "$desc" ]] && printf '%s\n' "$desc" && return 0
  [[ -n "$s_tag" ]] && printf '%s\n' "$s_tag" && return 0
  return 1
}

gopro_camera_from_basename() {
  local base="$1"
  if gopro_camera_suffix_from_basename "$base"; then
    return 0
  fi
  chapter_camera_from_basename "$base"
}

# GoPro fixed-size chapter splits: ~4 GB (classic FAT32 cap) and ~12 GB (exFAT / high-bitrate cap).
# Decimal literals: $(( 10000 * 1024 * 1024 )) overflows 32-bit bash arithmetic.
PGM_SIZE_SPLIT_4G_MIN_BYTES=3670016000
PGM_SIZE_SPLIT_4G_MAX_BYTES=4718592000
# ~9.77–13 GiB: Mission 1 Pro size-cap splits ~10–11 GiB. An 8.1 GiB complete clip is not a full split.
PGM_SIZE_SPLIT_12G_MIN_BYTES=10485760000
PGM_SIZE_SPLIT_12G_MAX_BYTES=13958643712
# Legacy names used by near-miss hints (4 GB band).
PGM_SIZE_SPLIT_MIN_BYTES=$PGM_SIZE_SPLIT_4G_MIN_BYTES
PGM_SIZE_SPLIT_MAX_BYTES=$PGM_SIZE_SPLIT_4G_MAX_BYTES
# With ffprobe: reject a full chapter only if duration is clearly too short for its size tier.
PGM_SIZE_SPLIT_DURATION_REJECT_BELOW_SEC="${PGM_SIZE_SPLIT_DURATION_REJECT_BELOW_SEC:-420}"
# High-bitrate Mission 1 ~10 GB chapters are often ~10–16 min; do not require Hero-like ~18 min.
PGM_SIZE_SPLIT_12G_DURATION_REJECT_BELOW_SEC="${PGM_SIZE_SPLIT_12G_DURATION_REJECT_BELOW_SEC:-120}"
PGM_SIZE_SPLIT_12G_TIME_MAX_GAP_SEC="${PGM_SIZE_SPLIT_12G_TIME_MAX_GAP_SEC:-2400}"
# Contour chainable clips: size only needs a small floor (not a ~2 GB band).
PGM_CONTOUR_MIN_BYTES="${PGM_CONTOUR_MIN_BYTES:-10485760}"
# Next start ≈ prev + duration: early by TOLERANCE, late confident by MAX_STOP;
# MAX_STOP+1 … SUSPECT_MAX_STOP = review candidates (default 13–45s).
PGM_CONTOUR_TIME_TOLERANCE_SEC="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
PGM_CONTOUR_TIME_MAX_STOP_SEC="${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}"
PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC="${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}"
# Refuse Contour link when prev duration < ratio × next (short must not lead long).
PGM_CONTOUR_SHORT_LEAD_RATIO="${PGM_CONTOUR_SHORT_LEAD_RATIO:-0.5}"
# Suspect Contour review blobs (parallel notes); filled by build_contour_suspect_groups.
CONTOUR_SUSPECT_BLOBS=()
CONTOUR_SUSPECT_NOTES=()
# GoPro cameras (7, 10, …): ~4 GB chapters often ~6:49 (409s).
PGM_GOPRO7_SIZE_MIN_BYTES=$PGM_SIZE_SPLIT_4G_MIN_BYTES
PGM_GOPRO7_SIZE_MAX_BYTES=$PGM_SIZE_SPLIT_4G_MAX_BYTES
PGM_GOPRO7_DURATION_MIN_SEC="${PGM_GOPRO7_DURATION_MIN_SEC:-380}"
PGM_GOPRO7_DURATION_MAX_SEC="${PGM_GOPRO7_DURATION_MAX_SEC:-450}"

pgm_size_bytes_in_closed_range() {
  awk -v sz="$1" -v lo="$2" -v hi="$3" 'BEGIN { exit !(sz+0 >= lo+0 && sz+0 <= hi+0) }'
}

pgm_size_bytes_lt() {
  awk -v sz="$1" -v lim="$2" 'BEGIN { exit !(sz+0 < lim+0) }'
}

# stdout: 4 | 12 | empty
size_split_tier_for_bytes() {
  local sz="$1"
  pgm_size_bytes_in_closed_range "$sz" "$PGM_SIZE_SPLIT_12G_MIN_BYTES" "$PGM_SIZE_SPLIT_12G_MAX_BYTES" \
    && { printf '12'; return 0; }
  pgm_size_bytes_in_closed_range "$sz" "$PGM_SIZE_SPLIT_4G_MIN_BYTES" "$PGM_SIZE_SPLIT_4G_MAX_BYTES" \
    && { printf '4'; return 0; }
  return 1
}

size_split_tier_for_file() {
  local f="$1"
  size_split_tier_for_bytes "$(file_size_bytes "$f")"
}

gopro_camera_is_gopro7() {
  local c="${1^^}"
  [[ "$c" == *GOPRO7* || "$c" == *HERO7* ]]
}

gopro_camera_uses_4gb_chapter_duration() {
  local c="${1^^}"
  [[ "$c" == *GOPRO* ]]
}

gopro7_size_in_chapter_range() {
  local sz="$1"
  pgm_size_bytes_in_closed_range "$sz" "$PGM_GOPRO7_SIZE_MIN_BYTES" "$PGM_GOPRO7_SIZE_MAX_BYTES"
}

duration_in_gopro7_chapter_range() {
  local dur="$1"
  awk -v d="$dur" -v lo="$PGM_GOPRO7_DURATION_MIN_SEC" -v hi="$PGM_GOPRO7_DURATION_MAX_SEC" \
    'BEGIN { exit !(d+0 >= lo && d+0 <= hi) }'
}

ffprobe_duration_seconds() {
  local f="$1" key d
  command -v ffprobe >/dev/null 2>&1 || return 1
  [[ -n "$f" && -f "$f" ]] || return 1
  key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
  if [[ -n "${PGM_FFPROBE_DUR_CACHE[$key]+x}" ]]; then
    d="${PGM_FFPROBE_DUR_CACHE[$key]}"
    [[ -n "$d" ]] || return 1
    printf '%s\n' "$d"
    return 0
  fi
  d=$(ffprobe -v error -show_entries format=duration \
    -of default=noprint_wrappers=1:nokey=1 -- "$f" 2>/dev/null) || {
    PGM_FFPROBE_DUR_CACHE[$key]=""
    return 1
  }
  [[ -n "$d" ]] || {
    PGM_FFPROBE_DUR_CACHE[$key]=""
    return 1
  }
  d=$(awk -v d="$d" 'BEGIN { if (d+0 >= 0) printf "%.3f\n", d+0; else exit 1 }') || {
    PGM_FFPROBE_DUR_CACHE[$key]=""
    return 1
  }
  PGM_FFPROBE_DUR_CACHE[$key]="$d"
  printf '%s\n' "$d"
}

# Compact track fingerprint for mp4_merge compatibility (video|audio CSV fields).
# Video: codec,profile,width,height,pix_fmt,avg_frame_rate,time_base
# Audio: codec,profile,sample_rate,channels  (or "none")
ffprobe_merge_fingerprint() {
  local f="$1" v a
  command -v ffprobe >/dev/null 2>&1 || return 1
  v=$(ffprobe -v error -select_streams v:0 \
    -show_entries stream=codec_name,profile,width,height,pix_fmt,avg_frame_rate,time_base \
    -of csv=p=0 -- "$f" 2>/dev/null) || return 1
  [[ -n "$v" ]] || return 1
  a=$(ffprobe -v error -select_streams a:0 \
    -show_entries stream=codec_name,profile,sample_rate,channels \
    -of csv=p=0 -- "$f" 2>/dev/null) || a=""
  [[ -n "$a" ]] || a="none"
  printf '%s|%s\n' "$v" "$a"
}

# Picture identity without time_base (codec,profile,w,h,pix,fps).
merge_fp_video_core() {
  local fp="$1" v vc vp vw vh pix fps tb
  v="${fp%%|*}"
  IFS=',' read -r vc vp vw vh pix fps tb <<<"$v"
  printf '%s,%s,%s,%s,%s,%s' "${vc}" "${vp}" "${vw}" "${vh}" "${pix}" "${fps}"
}

# MP4 video_track_timescale from fingerprint time_base (e.g. 1/90000 → 90000).
merge_fp_video_timescale() {
  local fp="$1" v vc vp vw vh pix fps tb
  v="${fp%%|*}"
  IFS=',' read -r vc vp vw vh pix fps tb <<<"$v"
  if [[ "$tb" =~ ^[0-9]+/([0-9]+)$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
  elif [[ "$tb" =~ ^[0-9]+$ ]]; then
    printf '%s\n' "$tb"
  else
    printf '90000\n'
  fi
}

# Fill nameref array with fingerprints for each file. Returns 1 if any probe fails.
merge_group_collect_fingerprints() {
  local -n _fps_out=$1
  shift
  local -a files=("$@")
  local f fp
  _fps_out=()
  (( ${#files[@]} >= 1 )) || return 1
  for f in "${files[@]}"; do
    if ! fp=$(ffprobe_merge_fingerprint "$f"); then
      echo "$(pgm_ts) Cannot read tracks with ffprobe: ${f##*/}" >&2
      return 1
    fi
    _fps_out+=("$fp")
  done
  return 0
}

# Human one-liner from a fingerprint (for the refusal table).
merge_fingerprint_label() {
  local fp="$1" v a
  local vc vp vw vh pix fps tb ac ap ar ach
  v="${fp%%|*}"
  a="${fp#*|}"
  IFS=',' read -r vc vp vw vh pix fps tb <<<"$v"
  if [[ "$a" == "none" ]]; then
    printf 'V %s %s %sx%s %s %s tb=%s | A (none)' \
      "${vc:-?}" "${vp:-?}" "${vw:-?}" "${vh:-?}" "${pix:-?}" "${fps:-?}" "${tb:-?}"
    return 0
  fi
  IFS=',' read -r ac ap ar ach <<<"$a"
  printf 'V %s %s %sx%s %s %s tb=%s | A %s %s %sHz %sch' \
    "${vc:-?}" "${vp:-?}" "${vw:-?}" "${vh:-?}" "${pix:-?}" "${fps:-?}" "${tb:-?}" \
    "${ac:-?}" "${ap:-?}" "${ar:-?}" "${ach:-?}"
}

merge_group_print_fingerprint_table() {
  local -a files=("$@")
  local -a fps=()
  local f fp fp0 i
  merge_group_collect_fingerprints fps "${files[@]}" || return 1
  fp0="${fps[0]}"
  printf '  %-52s %s\n' "file" "tracks" >&2
  for i in "${!files[@]}"; do
    f="${files[i]}"
    fp="${fps[i]}"
    if [[ "$fp" == "$fp0" ]]; then
      printf '  %-52s %s\n' "${f##*/}" "$(merge_fingerprint_label "$fp")" >&2
    else
      printf '  %-52s %s  ← differs\n' "${f##*/}" "$(merge_fingerprint_label "$fp")" >&2
    fi
  done
}

# 0 = every fingerprint identical.
merge_group_codecs_match() {
  local -a files=("$@")
  local -a fps=()
  local fp0 i
  (( ${#files[@]} >= 2 )) || return 0
  merge_group_collect_fingerprints fps "${files[@]}" || return 1
  fp0="${fps[0]}"
  for i in "${!files[@]}"; do
    [[ "${fps[i]}" == "$fp0" ]] || return 1
  done
  return 0
}

# 0 = same picture (codec/profile/size/pix/fps); audio and/or time_base may differ.
merge_group_video_unifyable() {
  local -a files=("$@")
  local -a fps=()
  local core0 core i
  (( ${#files[@]} >= 2 )) || return 0
  merge_group_collect_fingerprints fps "${files[@]}" || return 1
  core0="$(merge_fp_video_core "${fps[0]}")"
  [[ -n "$core0" ]] || return 1
  for i in "${!files[@]}"; do
    core="$(merge_fp_video_core "${fps[i]}")"
    [[ "$core" == "$core0" ]] || return 1
  done
  # Not interesting if already an exact match.
  merge_group_codecs_match "${files[@]}" && return 1
  return 0
}

# 0 = all files match the first; 1 = mismatch or probe failure (prints a table).
# Used before mp4_merge: refuse mixed families (e.g. mp3 vs aac, different time bases).
merge_group_assert_codecs() {
  local -a files=("$@")
  local -a fps=()
  local f fp0 fp i

  (( ${#files[@]} >= 2 )) || return 0
  if ! command -v ffprobe >/dev/null 2>&1; then
    echo "$(pgm_ts) ffprobe not found — cannot verify that tracks match before mp4_merge." >&2
    return 0
  fi

  if ! merge_group_collect_fingerprints fps "${files[@]}"; then
    echo "$(pgm_ts) Refusing merge: ffprobe could not read every input." >&2
    return 1
  fi

  fp0="${fps[0]}"
  for i in "${!files[@]}"; do
    [[ "${fps[i]}" == "$fp0" ]] && continue
    echo "$(pgm_ts) Refusing merge: video/audio tracks do not match (mp4_merge needs the same codecs and layout)." >&2
    echo >&2
    merge_group_print_fingerprint_table "${files[@]}"
    echo >&2
    if group_prefers_ffmpeg_concat "${files[@]}" 2>/dev/null \
      && merge_group_video_unifyable "${files[@]}" 2>/dev/null; then
      echo "$(pgm_ts) Picture matches; time-chain can remux (video copy + AAC + unify time_base) then concat." >&2
    else
      echo "$(pgm_ts) Merge only matching families (e.g. all *_NVenc_* or all HandBrake). Mixed pairs need ffmpeg, not mp4_merge." >&2
    fi
    return 1
  done
  return 0
}

# Remux each chapter: -c:v copy, AAC audio, shared video_track_timescale.
# Fills nameref $1 with output paths. Sets PGM_NORMALIZE_WORK_DIR (caller removes).
# Returns 0 on success.
pgm_normalize_group_for_concat() {
  local -n _norm_outs=$1
  shift
  local -a files=("$@")
  local -a fps=()
  local work timescale i f out abs has_audio
  local bytes_est=0 sz

  _norm_outs=()
  PGM_NORMALIZE_WORK_DIR=""
  (( ${#files[@]} >= 2 )) || return 1
  command -v ffmpeg >/dev/null 2>&1 || {
    echo "$(pgm_ts) ffmpeg not found — cannot remux for concat." >&2
    return 1
  }
  merge_group_collect_fingerprints fps "${files[@]}" || return 1
  timescale="$(merge_fp_video_timescale "${fps[0]}")"
  [[ "$timescale" =~ ^[0-9]+$ ]] || timescale=90000

  for f in "${files[@]}"; do
    sz=$(file_size_bytes "$f")
    bytes_est=$(( bytes_est + sz ))
  done
  echo "$(pgm_ts) Remuxing ${#files[@]} chapter(s): video copy + AAC, time_base → 1/${timescale}"
  echo "$(pgm_ts) Temp space about $(format_bytes_human "$bytes_est") (deleted after concat)."

  work=$(mktemp -d "${TMPDIR:-/tmp}/pgm_norm_concat.XXXXXX") || return 1
  PGM_NORMALIZE_WORK_DIR="$work"

  for i in "${!files[@]}"; do
    f="${files[i]}"
    abs=$(pgm_abs_path "$f" 2>/dev/null) || abs="$f"
    printf -v out '%s/%02d_norm.mp4' "$work" "$(( i + 1 ))"
    echo "$(pgm_ts)   ($(( i + 1 ))/${#files[@]}) ${f##*/}"
    has_audio=0
    if ffprobe -v error -select_streams a:0 -show_entries stream=codec_name \
        -of default=nw=1:nk=1 -- "$abs" 2>/dev/null | grep -q .; then
      has_audio=1
    fi
    if (( has_audio )); then
      if ! ffmpeg -y -hide_banner -loglevel error -stats \
          -i "$abs" -map 0:v:0 -map 0:a:0 \
          -c:v copy \
          -c:a aac -b:a 192k -ar 48000 -ac 2 \
          -video_track_timescale "$timescale" \
          -movflags +faststart \
          "$out"; then
        echo "$(pgm_ts) Remux failed: ${f##*/}" >&2
        rm -rf -- "$work"
        PGM_NORMALIZE_WORK_DIR=""
        return 1
      fi
    else
      if ! ffmpeg -y -hide_banner -loglevel error -stats \
          -i "$abs" -map 0:v:0 -an \
          -c:v copy \
          -video_track_timescale "$timescale" \
          -movflags +faststart \
          "$out"; then
        echo "$(pgm_ts) Remux failed: ${f##*/}" >&2
        rm -rf -- "$work"
        PGM_NORMALIZE_WORK_DIR=""
        return 1
      fi
    fi
    _norm_outs+=("$out")
  done
  return 0
}

# Ask before remux+concat. Offer join preview first (cheap) before multi-GB remux.
# Returns 0 = proceed, 1 = skip group, 2 = quit.
prompt_contour_normalize_merge() {
  local -a files=("$@")
  local previewed=0 choice join_rc
  if (( DO_YES )) || (( MERGE_ALL_REMAINING )) || (( ! script_is_run_interactively )); then
    echo "$(pgm_ts) Remux (video copy + AAC + unify time_base), then merge."
    return 0
  fi
  [[ "${PGM_MERGE_GROUP_JOIN_PREVIEWED:-0}" == 1 ]] && previewed=1
  echo
  echo "$(pgm_ts) Picture matches; audio and/or time_base differ."
  echo "$(pgm_ts) Preview the joins before remuxing — remux rewrites every chapter (large temps)."
  merge_group_print_fingerprint_table "${files[@]}" || true
  while true; do
    echo
    pgm_print_question "Preview or remux?"
    if (( previewed )); then
      pgm_arrow_menu y \
        "1|Preview joins first (recommended) — check the scene before remux" \
        "y|Remux chapters (video copy + AAC, unify time_base) then merge" \
        "n|Skip this group" \
        "q|Quit"
    else
      pgm_arrow_menu 1 \
        "1|Preview joins first (recommended) — check the scene before remux" \
        "y|Remux chapters (video copy + AAC, unify time_base) then merge" \
        "n|Skip this group" \
        "q|Quit"
    fi
    choice="$REPLY"
    case "$choice" in
      1)
        join_rc=0
        prompt_pre_merge_join_previews "${files[@]}" || join_rc=$?
        (( join_rc == 2 )) && return 2
        if (( join_rc == 0 )); then
          previewed=1
          PGM_MERGE_GROUP_JOIN_PREVIEWED=1
        fi
        continue
        ;;
      y) return 0 ;;
      n) return 1 ;;
      q) return 2 ;;
    esac
  done
}

PGM_EXIFTOOL_DEFAULT="${PGM_EXIFTOOL_DEFAULT:-/mnt/luks-buffalo2/worek/_video-JEDYNE_KOPIE/_katalog_roboczy/scripts/Image-ExifTool-12.41/exiftool}"
PGM_EXIFTOOL="${PGM_EXIFTOOL:-${RENAME_EXIFTOOL:-${EXIFLOC:-$PGM_EXIFTOOL_DEFAULT}}}"
PGM_EXIFTOOL_RESOLVED=""

resolve_pgm_exiftool() {
  local cmd_path
  if [[ -n "$PGM_EXIFTOOL_RESOLVED" ]]; then
    printf '%s' "$PGM_EXIFTOOL_RESOLVED"
    return 0
  fi
  if [[ -n "$PGM_EXIFTOOL" && -x "$PGM_EXIFTOOL" ]]; then
    PGM_EXIFTOOL_RESOLVED="$PGM_EXIFTOOL"
    printf '%s' "$PGM_EXIFTOOL_RESOLVED"
    return 0
  fi
  if cmd_path=$(command -v exiftool 2>/dev/null); then
    PGM_EXIFTOOL_RESOLVED="$cmd_path"
    printf '%s' "$PGM_EXIFTOOL_RESOLVED"
    return 0
  fi
  return 1
}

gopro_fetch_rate_tag() {
  local file="$1" exifloc rate
  exifloc="$(resolve_pgm_exiftool)" || return 1
  rate="$("$exifloc" -api largefilesupport=1 -Rate -s3 "$file" 2>/dev/null | head -n 1)"
  rate="${rate//$'\r'/}"
  rate="${rate//$'\n'/}"
  [[ -n "$rate" ]] || return 1
  printf '%s' "$rate"
}

gopro_file_has_audio_track() {
  local file="$1" exifloc fmt ch
  exifloc="$(resolve_pgm_exiftool)" || return 1
  fmt="$("$exifloc" -api largefilesupport=1 -AudioFormat -s3 "$file" 2>/dev/null | head -n 1)"
  fmt="${fmt//$'\r'/}"
  fmt="${fmt//$'\n'/}"
  fmt="${fmt,,}"
  if [[ -n "$fmt" && "$fmt" != n/a && "$fmt" != off ]]; then
    return 0
  fi
  ch="$("$exifloc" -api largefilesupport=1 -AudioChannels -s3 "$file" 2>/dev/null | head -n 1)"
  ch="${ch//$'\r'/}"
  ch="${ch//$'\n'/}"
  [[ "$ch" =~ ^[1-9][0-9]*$ ]]
}

# GoPro Rate timelapse interval (1_5sec → 1.5). Same rules as rename.sh (*[0-9]sec, not *x).
gopro_rate_tag_is_timelapse() {
  local rate="${1,,}"
  [[ -n "$rate" ]] || return 1
  case "$rate" in
    off|n/a) return 1 ;;
    auto|[0-9]*x) return 1 ;;
    *[0-9]sec) return 0 ;;
  esac
  return 1
}

gopro_rate_tag_timelapse_interval_seconds() {
  local rate="${1,,}" interval=""
  gopro_rate_tag_is_timelapse "$rate" || return 1
  if [[ "$rate" =~ ^([0-9]+)_([0-9]+)sec$ ]]; then
    interval="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}"
  elif [[ "$rate" =~ ^([0-9]+(\.[0-9]+)?)sec$ ]]; then
    interval="${BASH_REMATCH[1]}"
  else
    return 1
  fi
  printf '%s\n' "$interval"
}

gopro_basename_is_timelapse() {
  # rename.sh Hero7: bare _Timelapse.mp4; others: _Timelapse_2_1sec; with parts: _Timelapse_part_01
  [[ "$1" =~ _Timelapse(_|\.) ]]
}

# True when file is GoPro timelapse (_Timelapse_ in name, or exiftool Rate …sec without audio).
gopro_file_is_timelapse() {
  local f="$1" base="${f##*/}" rate=""
  if gopro_basename_is_timelapse "$base"; then
    gopro_file_has_audio_track "$f" && return 1
    return 0
  fi
  rate=$(gopro_fetch_rate_tag "$f" 2>/dev/null) || return 1
  gopro_rate_tag_is_timelapse "$rate" || return 1
  gopro_file_has_audio_track "$f" && return 1
}

# True when wall-clock gap between chapter filename times fits timelapse (gap >> playback).
part_chapter_timelapse_wall_clock_ok() {
  local prev_f="$1" gap="$2" dur="$3"
  local rate="" interval="" fps ratio_tol ratio_min ratio_max

  gopro_file_is_timelapse "$prev_f" || return 1
  [[ -n "$dur" && -n "$gap" ]] || return 1
  awk -v g="$gap" -v d="$dur" 'BEGIN { exit !(g+0 > 0 && d+0 > 0) }' || return 1

  ratio_min="${PGM_PART_TIMELAPSE_GAP_RATIO_MIN:-4.5}"
  ratio_max="${PGM_PART_TIMELAPSE_GAP_RATIO_MAX:-6.5}"
  if awk -v g="$gap" -v d="$dur" -v lo="$ratio_min" -v hi="$ratio_max" \
    'BEGIN { r = g/d; exit !(r+0 >= lo && r+0 <= hi) }'; then
    return 0
  fi

  rate=$(gopro_fetch_rate_tag "$prev_f" 2>/dev/null) || return 1
  interval=$(gopro_rate_tag_timelapse_interval_seconds "$rate" 2>/dev/null) || return 1
  fps="${PGM_GOPRO_TIMELAPSE_FPS:-30}"
  ratio_tol="${PGM_PART_TIMELAPSE_GAP_RATIO_TOLERANCE:-0.35}"
  awk -v g="$gap" -v d="$dur" -v i="$interval" -v fps="$fps" -v tol="$ratio_tol" \
    'BEGIN {
      if (d+0 <= 0 || i+0 <= 0) exit 1
      exp = i * fps
      if (exp+0 <= 0) exit 1
      r = g / d
      lo = exp * (1 - tol)
      hi = exp * (1 + tol)
      exit !(r+0 >= lo && r+0 <= hi)
    }'
}

# Wall-clock fallback when prev start + duration does not match next start
# (pause / stop between chapters). Wider than size-split defaults so a lunch
# stop does not always break a part_01…NN day.
part_chapter_realtime_wall_clock_gap_ok() {
  local prev_f="$1" gap="$2"
  local min_gap max_gap
  min_gap="${PGM_PART_CHAPTER_TIME_MIN_GAP_SEC:-${PGM_SIZE_SPLIT_TIME_MIN_GAP_SEC:-300}}"
  max_gap="${PGM_PART_CHAPTER_TIME_MAX_GAP_SEC:-3600}"
  if size_split_tier_for_file "$prev_f" | grep -qx 12; then
    max_gap="${PGM_PART_CHAPTER_12G_TIME_MAX_GAP_SEC:-${PGM_SIZE_SPLIT_12G_TIME_MAX_GAP_SEC:-3600}}"
  fi
  (( gap >= min_gap && gap <= max_gap ))
}

duration_too_short_for_full_size_split() {
  local dur="$1" tier="${2:-4}"
  local rej="$PGM_SIZE_SPLIT_DURATION_REJECT_BELOW_SEC"
  [[ "$tier" == 12 ]] && rej="$PGM_SIZE_SPLIT_12G_DURATION_REJECT_BELOW_SEC"
  awk -v d="$dur" -v rej="$rej" \
    'BEGIN { exit !(d+0 > 0 && d+0 < rej) }'
}

# Full segment at a size tier (4 or 12); reject only clearly invalid durations.
is_full_size_split_segment_at_tier() {
  local f="$1" tier="$2" sz dur base cam="" gopro_chap=0
  base="${f##*/}"
  sz=$(file_size_bytes "$f")
  dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur=""

  case "$tier" in
    12)
      # Size is the split cap. Mission 1 5.3K fills ~10 GB in well under 18 min.
      pgm_size_bytes_in_closed_range "$sz" "$PGM_SIZE_SPLIT_12G_MIN_BYTES" "$PGM_SIZE_SPLIT_12G_MAX_BYTES" || return 1
      if [[ -n "$dur" ]]; then
        duration_too_short_for_full_size_split "$dur" 12 && return 1
      fi
      return 0
      ;;
    4)
      cam=$(gopro_camera_from_basename "$base" 2>/dev/null) || cam=
      gopro_camera_uses_4gb_chapter_duration "$cam" && gopro_chap=1
      if (( gopro_chap )); then
        if gopro7_size_in_chapter_range "$sz"; then
          if [[ -n "$dur" ]]; then
            duration_in_gopro7_chapter_range "$dur" && return 0
            duration_too_short_for_full_size_split "$dur" 4 && return 1
          fi
          return 0
        fi
        if [[ -n "$dur" ]] && duration_in_gopro7_chapter_range "$dur" \
          && ! pgm_size_bytes_lt "$sz" "$PGM_GOPRO7_SIZE_MIN_BYTES"; then
          return 0
        fi
      fi
      pgm_size_bytes_in_closed_range "$sz" "$PGM_SIZE_SPLIT_4G_MIN_BYTES" "$PGM_SIZE_SPLIT_4G_MAX_BYTES" || return 1
      if [[ -n "$dur" ]]; then
        duration_too_short_for_full_size_split "$dur" 4 && return 1
      fi
      return 0
      ;;
  esac
  return 1
}

# Full segment: auto-detect 12 GB band first, then 4 GB / GoPro7.
is_full_size_split_segment() {
  local f="$1" tie
  tier=$(size_split_tier_for_file "$f") || return 1
  is_full_size_split_segment_at_tier "$f" "$tier"
}

is_partial_size_split_segment_at_tier() {
  local f="$1" tier="$2" sz dur base cam="" gopro_chap=0
  base="${f##*/}"
  sz=$(file_size_bytes "$f")
  dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur=""

  case "$tier" in
    12)
      pgm_size_bytes_lt "$sz" "$PGM_SIZE_SPLIT_12G_MIN_BYTES" && return 0
      return 1
      ;;
    4)
      cam=$(gopro_camera_from_basename "$base" 2>/dev/null) || cam=
      gopro_camera_uses_4gb_chapter_duration "$cam" && gopro_chap=1
      if (( gopro_chap )); then
        pgm_size_bytes_lt "$sz" "$PGM_GOPRO7_SIZE_MIN_BYTES" && return 0
        if [[ -n "$dur" ]] && ! duration_in_gopro7_chapter_range "$dur" \
          && duration_too_short_for_full_size_split "$dur" 4; then
          return 0
        fi
        return 1
      fi
      pgm_size_bytes_lt "$sz" "$PGM_SIZE_SPLIT_4G_MIN_BYTES" && return 0
      if [[ -n "$dur" ]]; then
        duration_too_short_for_full_size_split "$dur" 4 && return 0
      fi
      return 1
      ;;
  esac
  return 1
}

is_partial_size_split_segment() {
  local f="$1" tier="${2:-}"
  [[ -n "$tier" ]] || tier=$(size_split_tier_for_file "$f" 2>/dev/null) || tier=4
  is_partial_size_split_segment_at_tier "$f" "$tier"
}


size_split_run_valid() {
  local -a run=("$@")
  local i n=${#run[@]} f tier next_tie
  (( n >= 2 )) || return 1
  tier=$(size_split_tier_for_file "${run[0]}") || return 1
  for (( i = 0; i < n - 1; i++ )); do
    next_tier=$(size_split_tier_for_file "${run[i]}") || return 1
    [[ "$next_tier" == "$tier" ]] || return 1
    is_full_size_split_segment_at_tier "${run[i]}" "$tier" || return 1
  done
  f="${run[n - 1]}"
  next_tier=$(size_split_tier_for_file "$f") || next_tier=""
  if [[ -n "$next_tier" && "$next_tier" == "$tier" ]] && is_full_size_split_segment_at_tier "$f" "$tier"; then
    return 0
  fi
  is_partial_size_split_segment_at_tier "$f" "$tier"
}

size_split_group_output_file() {
  local -a files=("$@")
  local fb date1 t1 cam1 middle="" n
  fb="${files[0]##*/}"
  gopro_timestamp_cam_from_basename "$fb" || return 1
  date1="$GOPRO_TS_DATE" t1="$GOPRO_TS_TIME" cam1="$GOPRO_TS_CAM"
  middle=$(gopro_middle_from_basename "$fb") || return 1
  n=${#files[@]}
  (( n >= 1 )) || return 1
  # e.g. 20220115_200322_-__-_GOPRO10_BLACK_concat_parts_01-06.mp4
  printf '%s_%s_%s_%s_concat_parts_01-%02d.mp4\n' "$date1" "$t1" "$middle" "$cam1" "$n"
}

# Label for merged output metadata (title/description).
group_merge_description_label() {
  local -a files=("$@")
  local fb middle model
  fb="${files[0]##*/}"
  if (( ${#files[@]} >= 2 )) && { group_is_contour_size_split "${files[@]}" \
    || group_is_contour_suspect "${files[@]}"; }; then
    if [[ "$fb" =~ ^[0-9]{8}_[0-9]{6}_(.+)\.[mM][pP]4$ ]]; then
      local rest="${BASH_REMATCH[1]}" label
      label="${rest#"${rest%%[!_-]*}"}"
      if [[ -n "$label" && "$label" != [Cc]ontour* && "$label" != NVenc* ]]; then
        printf '%s\n' "${label//_/ }"
        return 0
      fi
    fi
    if pgm_is_panasonic_hcx_clip "${files[0]}"; then
      model=$(pgm_panasonic_hcx_model "${files[0]}" 2>/dev/null) || model=""
      printf 'Panasonic %s\n' "${model:-HC-X}"
      return 0
    fi
    printf 'Contour+2 Camera\n'
    return 0
  fi
  middle=$(gopro_middle_from_basename "$fb") || return 1
  middle="${middle#_}"
  middle="${middle%_}"
  middle="${middle//_-/ }"
  middle="${middle//_/ }"
  # Same camera name as set-camera-metadata Contour+2 profile (Comment=Contour+2 Camera).
  if [[ "$middle" == "Contour+2" ]]; then
    middle="Contour+2 Camera"
  fi
  printf '%s\n' "$middle"
}

# Copy GPS / create&modify dates / camera tags from the first chapter onto the merge
# output (selective — not -All:All, which would overwrite Duration etc.), and set
# optional title/description in the same exiftool rewrite. If the user already chose
# an output epoch (pgm_decide_output_times), override media dates in that same pass.
# Finally set filesystem times (chosen epoch, or touch -r from the first chapter).
# On a Windows drive (/mnt/p and the like) the creation time is copied too.
apply_merge_output_metadata() {
  local output_file="$1" source_file="$2" label="${3-}"
  local exifloc="" rc=0 iso=""
  local -a et_cmd=()
  local use_pending=0

  [[ -f "$output_file" && -f "$source_file" ]] || return 0

  if [[ "${PGM_PENDING_OUTPUT_TIMES_MODE:-}" == epoch \
    && "${PGM_PENDING_OUTPUT_TIMES_EPOCH:-}" =~ ^[0-9]+$ ]]; then
    use_pending=1
    iso="$(date -d "@${PGM_PENDING_OUTPUT_TIMES_EPOCH}" '+%Y:%m:%d %H:%M:%S' 2>/dev/null)" || {
      use_pending=0
      iso=""
    }
  fi

  if exifloc="$(resolve_pgm_exiftool 2>/dev/null)"; then
    # Camera Comment (e.g. "Contour+2 Camera") comes from the first chapter; the group label
    # is only the fallback when that chapter has no Comment.
    local src_comment=""
    src_comment="$("$exifloc" -api largefilesupport=1 -s3 -Comment -- "$source_file" 2>/dev/null | head -n1 | tr -d '\r')"
    # -P: do not bump FS mtime during tag write; we re-apply times afterward.
    # Title (+ optional date override) in the same pass so a large concat is not rewritten twice.
    et_cmd=(
      "$exifloc" -overwrite_original -P
      -api largefilesupport=1 -api QuickTimeUTC=1
      -TagsFromFile "$source_file"
      -time:all -gps:all
      -Make -Model -Comment -Software -Artist -Copyright
      -Keys:Make -Keys:Model -Keys:GPSCoordinates
      -ItemList:Make -ItemList:Model
      -QuickTime:GPSCoordinates
      -FileCreateDate -FileModifyDate
    )
    if [[ -n "$label" ]]; then
      et_cmd+=(
        -QuickTime:Title="$label"
        -QuickTime:Description="$label"
        -ItemList:Title="$label"
      )
      if [[ -z "$src_comment" ]]; then
        et_cmd+=( -QuickTime:Comment="$label" )
      fi
    fi
    if (( use_pending )) && [[ -n "$iso" ]]; then
      # After TagsFromFile so these win over the chapter's CreateDate.
      et_cmd+=(
        -AllDates="$iso"
        -CreateDate="$iso" -ModifyDate="$iso"
        -TrackCreateDate="$iso" -TrackModifyDate="$iso"
        -MediaCreateDate="$iso" -MediaModifyDate="$iso"
        -FileCreateDate="$iso" -FileModifyDate="$iso"
      )
    fi
    et_cmd+=( -- "$output_file" )
    if pgm_run_exiftool_rewrite_with_progress "$output_file" "exiftool metadata" \
      "${et_cmd[@]}"; then
      pgm_log_kv "Metadata" "copied GPS/dates/camera from ${source_file##*/}"
      if [[ -n "$src_comment" ]]; then
        pgm_log_kv "Metadata comment" "${src_comment} (copied from first chapter)"
      fi
      if [[ -n "$label" ]]; then
        pgm_log_kv "Metadata title" "$label"
      fi
      if (( use_pending )); then
        pgm_log_kv "Output times" "media tags from ${PGM_PENDING_OUTPUT_TIMES_LABEL} (chosen before merge)"
        PGM_PENDING_OUTPUT_TIMES_MEDIA_DONE=1
      fi
    else
      pgm_log_kv "Metadata" "exiftool TagsFromFile failed (GPS/dates may be incomplete)"
      rc=1
      if [[ -n "$label" ]]; then
        pgm_log_kv "Metadata title" "could not write via exiftool"
      fi
    fi
  else
    pgm_log_kv "Metadata" "exiftool not found — skipped GPS/date copy from first chapter"
    if [[ -n "$label" ]] && command -v ffmpeg >/dev/null 2>&1; then
      local tmp="${output_file}.meta.tmp.$$"
      if ffmpeg -y -v error -i "$output_file" -codec copy \
        -metadata "title=${label}" -metadata "description=${label}" \
        -metadata "comment=${label}" "$tmp" 2>/dev/null \
        && mv -f -- "$tmp" "$output_file"; then
        pgm_log_kv "Metadata title" "$label (ffmpeg fallback; may strip some tags)"
      else
        rm -f -- "$tmp"
        pgm_log_kv "Metadata" "could not write title (ffmpeg fallback failed)"
        rc=1
      fi
    fi
  fi

  if (( use_pending )); then
    if pgm_set_fs_times_epoch "$output_file" "$PGM_PENDING_OUTPUT_TIMES_EPOCH"; then
      pgm_log_kv "Filesystem times" "$(pgm_format_epoch_display "$PGM_PENDING_OUTPUT_TIMES_EPOCH") (${PGM_PENDING_OUTPUT_TIMES_LABEL})"
      PGM_PENDING_OUTPUT_TIMES_FS_DONE=1
    else
      pgm_log_kv "Filesystem times" "could not set chosen time"
      rc=1
    fi
    local gpx_side=""
    gpx_side="$(dashcam_gpx_beside_output "$output_file" 2>/dev/null || true)"
    if [[ -n "$gpx_side" && -f "$gpx_side" ]]; then
      pgm_set_fs_times_epoch "$gpx_side" "$PGM_PENDING_OUTPUT_TIMES_EPOCH" || true
    fi
  else
    if touch -r "$source_file" -- "$output_file" 2>/dev/null; then
      pgm_log_kv "Filesystem times" "mtime/atime from ${source_file##*/}"
    else
      pgm_log_kv "Filesystem times" "touch -r failed"
      rc=1
    fi
    pgm_copy_creation "$source_file" "$output_file" || true
  fi
  return "$rc"
}

# Windows creation time. touch -r copies the file time, not this one.
pgm_copy_creation() {
  local src="$1" dest="$2" src_w dest_w
  [[ -f "$src" && -f "$dest" && "$src" != "$dest" ]] || return 0
  [[ "$src" == /mnt/?/* && "$dest" == /mnt/?/* ]] || return 0
  command -v powershell.exe >/dev/null 2>&1 || return 0
  command -v wslpath >/dev/null 2>&1 || return 0
  src_w=$(wslpath -w "$src") || return 0
  dest_w=$(wslpath -w "$dest") || return 0
  src_w=${src_w//\'/\'\'}
  dest_w=${dest_w//\'/\'\'}
  powershell.exe -NoProfile -Command "\$s = Get-Item -LiteralPath '${src_w}'; \$d = Get-Item -LiteralPath '${dest_w}'; \$d.CreationTime = \$s.CreationTime" >/dev/null 2>&1
}

# Same name, or the same name without a trailing speed such as _x5 or -x5.
pgm_find_gpx() {
  local mp4="$1" dir stem cand
  dir="$(dirname -- "$mp4")"
  stem="$(basename -- "$mp4")"
  stem="${stem%.*}"
  for cand in "$stem" "$(sed -E 's/[-_][xX][0-9]+([-_][0-9]{8}-[0-9]{6})?$//' <<<"$stem")"; do
    if [[ -f "${dir}/${cand}.gpx" ]]; then
      printf '%s\n' "${dir}/${cand}.gpx"
      return 0
    fi
  done
  return 1
}

# "lat lon ele" of the first track point. ele may be empty.
pgm_gpx_first() {
  awk '
    function attr(line, key,    re, s, n) {
      re = key "=\"[-+0-9.eE]+\""
      if (match(line, re)) {
        n = length(key) + 2
        s = substr(line, RSTART + n, RLENGTH - n - 1)
        return s
      }
      return ""
    }
    {
      if (!inpt && index($0, "<trkpt") > 0) {
        lat = attr($0, "lat")
        lon = attr($0, "lon")
        if (lat != "" && lon != "") inpt = 1
      }
      if (inpt) {
        if (match($0, /<ele>[-+0-9.eE]+<\/ele>/)) {
          ele = substr($0, RSTART + 5, RLENGTH - 11)
        }
        if (index($0, "</trkpt>") > 0 || index($0, "/>") > 0) {
          print lat, lon, ele
          printed = 1
          exit
        }
      }
    }
    END {
      if (!printed && inpt && lat != "") print lat, lon, ele
    }
  ' "$1"
}

pgm_video_has_gps() {
  local exif="$1" dest="$2" got
  got=$("$exif" -s3 -m -GPSCoordinates -Keys:GPSCoordinates -UserData:GPSCoordinates -ItemList:GPSCoordinates -- "$dest" 2>/dev/null | tr -d '[:space:]')
  [[ -n "$got" ]]
}

# Store the first point of a .gpx in $1 when $1 has no location.
# The .gpx beside $1 is used, otherwise the one beside $2.
pgm_put_gps() {
  local dest="$1" src="$2" gpx="" exif lat lon ele coord
  [[ -f "$dest" ]] || return 0
  case "${dest##*.}" in
    mp4|MP4|mov|MOV) ;;
    *) return 0 ;;
  esac
  exif="$(resolve_pgm_exiftool 2>/dev/null)" || return 0
  pgm_video_has_gps "$exif" "$dest" && return 0
  gpx="$(dashcam_gpx_beside_output "$dest")"
  [[ -f "$gpx" ]] || gpx=""
  if [[ -z "$gpx" && -n "$src" ]]; then
    gpx="$(pgm_find_gpx "$src" || true)"
  fi
  [[ -f "$gpx" ]] || return 0
  read -r lat lon ele < <(pgm_gpx_first "$gpx") || return 0
  [[ "$lat" =~ ^[-+0-9.eE]+$ && "$lon" =~ ^[-+0-9.eE]+$ ]] || return 0
  awk -v lat="$lat" -v lon="$lon" 'BEGIN { if ((lat+0)^2 + (lon+0)^2 < 1e-12) exit 1 }' || return 0
  if [[ "$ele" =~ ^[-+0-9.eE]+$ ]]; then
    coord=$(awk -v a="$lat" -v b="$lon" -v c="$ele" 'BEGIN { printf "%.7f, %.7f, %.3f", a, b, c }')
  else
    coord=$(awk -v a="$lat" -v b="$lon" 'BEGIN { printf "%.7f, %.7f", a, b }')
  fi
  if pgm_run_exiftool_rewrite_with_progress "$dest" "exiftool GPS" \
    "$exif" -overwrite_original -P -api largefilesupport=1 \
      -Keys:GPSCoordinates="$coord" \
      -UserData:GPSCoordinates="$coord" \
      -ItemList:GPSCoordinates="$coord" \
      -- "$dest"; then
    pgm_log_kv "Location" "${lat}, ${lon} from ${gpx##*/}"
    # Prefer the date chosen before merge; otherwise match the first chapter.
    if [[ "${PGM_PENDING_OUTPUT_TIMES_MODE:-}" == epoch \
      && "${PGM_PENDING_OUTPUT_TIMES_EPOCH:-}" =~ ^[0-9]+$ ]]; then
      pgm_set_fs_times_epoch "$dest" "$PGM_PENDING_OUTPUT_TIMES_EPOCH" || true
    elif [[ -n "$src" && -f "$src" ]]; then
      touch -r "$src" -- "$dest" 2>/dev/null || true
      pgm_copy_creation "$src" "$dest" || true
    fi
  else
    pgm_log_kv "Location" "could not store a point from ${gpx##*/}"
  fi
}

# File time and Windows creation time of $2, taken from $1. No video tags.
pgm_stamp_file_time() {
  local src="$1" dest="$2"
  [[ -f "$src" && -f "$dest" && "$src" != "$dest" ]] || return 0
  if touch -r "$src" -- "$dest" 2>/dev/null; then
    pgm_copy_creation "$src" "$dest" || true
    pgm_log_kv "Filesystem times" "mtime/atime from ${src##*/}"
  else
    pgm_log_kv "Filesystem times" "touch -r failed for ${dest##*/}"
  fi
}

# Epoch seconds for 1990-01-01 local (dates before this are treated as unusable).
PGM_TIME_MIN_EPOCH=""
pgm_time_min_epoch() {
  if [[ -z "$PGM_TIME_MIN_EPOCH" ]]; then
    PGM_TIME_MIN_EPOCH="$(date -d '1990-01-01 00:00:00' +%s 2>/dev/null || printf '631152000')"
  fi
  printf '%s\n' "$PGM_TIME_MIN_EPOCH"
}

pgm_epoch_usable() {
  local e="${1:-}"
  [[ "$e" =~ ^[0-9]+$ ]] || return 1
  (( e >= $(pgm_time_min_epoch) )) || return 1
  return 0
}

pgm_format_epoch_display() {
  local e="$1"
  date -d "@${e}" '+%Y.%m.%d %H:%M:%S' 2>/dev/null \
    || date -r "$e" '+%Y.%m.%d %H:%M:%S' 2>/dev/null \
    || printf '%s\n' "$e"
}

# Leading YYYYMMDD_HHMMSS or YYYYMMDD-HHMMSS in a basename → Unix epoch (local).
pgm_filename_epoch_from_basename() {
  local base="$1" d t iso e
  base="${base##*/}"
  if [[ "$base" =~ ^([0-9]{8})[_-]([0-9]{6}) ]]; then
    d="${BASH_REMATCH[1]}"
    t="${BASH_REMATCH[2]}"
  elif [[ "$base" =~ ^[Nn][Oo]([0-9]{8})-([0-9]{6}) ]]; then
    d="${BASH_REMATCH[1]}"
    t="${BASH_REMATCH[2]}"
  elif [[ "$base" =~ ^[Ee][Vv]([0-9]{8})-([0-9]{6}) ]]; then
    d="${BASH_REMATCH[1]}"
    t="${BASH_REMATCH[2]}"
  else
    return 1
  fi
  iso="${d:0:4}-${d:4:2}-${d:6:2} ${t:0:2}:${t:2:2}:${t:4:2}"
  e="$(date -d "$iso" +%s 2>/dev/null)" || return 1
  pgm_epoch_usable "$e" || return 1
  printf '%s\n' "$e"
}

pgm_fs_mtime_epoch() {
  local f="$1" e
  e="$(stat -c %Y -- "$f" 2>/dev/null || stat -f %m -- "$f" 2>/dev/null)" || return 1
  pgm_epoch_usable "$e" || return 1
  printf '%s\n' "$e"
}

# Parse an exiftool CreateDate string into a usable Unix epoch (stdout), or fail.
pgm_createdate_raw_to_epoch() {
  local raw="$1" iso e
  raw="${raw//$'\r'/}"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  [[ -n "$raw" && "$raw" != "-" && "$raw" != "0000:00:00 00:00:00" \
    && "$raw" != "0000-00-00 00:00:00" ]] || return 1
  iso="$raw"
  if [[ "$iso" =~ ^([0-9]{4}):([0-9]{2}):([0-9]{2})(.*)$ ]]; then
    iso="${BASH_REMATCH[1]}-${BASH_REMATCH[2]}-${BASH_REMATCH[3]}${BASH_REMATCH[4]}"
  fi
  e="$(date -d "$iso" +%s 2>/dev/null)" || return 1
  pgm_epoch_usable "$e" || return 1
  printf '%s\n' "$e"
}

pgm_media_createdate_epoch() {
  local f="$1" key exif raw e
  [[ -n "$f" && -f "$f" ]] || return 1
  key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
  if [[ -n "${PGM_MEDIA_CREATEDATE_EPOCH[$key]+x}" ]]; then
    e="${PGM_MEDIA_CREATEDATE_EPOCH[$key]}"
    [[ -n "$e" ]] || return 1
    printf '%s\n' "$e"
    return 0
  fi
  exif="$(resolve_pgm_exiftool 2>/dev/null)" || return 1
  # Hyphens: GNU date rejects exiftool's default YYYY:MM:DD form.
  raw="$("$exif" -api largefilesupport=1 -api QuickTimeUTC=1 -s3 -CreateDate \
    -d '%Y-%m-%d %H:%M:%S' -- "$f" 2>/dev/null | head -n1 | tr -d '\r')"
  if e="$(pgm_createdate_raw_to_epoch "$raw" 2>/dev/null)"; then
    PGM_MEDIA_CREATEDATE_EPOCH[$key]="$e"
    printf '%s\n' "$e"
    return 0
  fi
  PGM_MEDIA_CREATEDATE_EPOCH[$key]=""
  return 1
}

# Normalize a GoPro Media UID string (lowercase hex); empty if unusable.
pgm_normalize_gopro_media_uid() {
  local raw="$1"
  raw="${raw//$'\r'/}"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  [[ -n "$raw" && "$raw" != "-" && "$raw" != "0" ]] || return 1
  # All zeros / placeholde
  [[ "$raw" =~ ^0+$ ]] && return 1
  printf '%s\n' "${raw,,}"
}

# GoPro Media UID for a file (cached). Same value across size-split chapters of one recording.
pgm_gopro_media_uid() {
  local f="$1" key exif raw
  [[ -n "$f" && -f "$f" ]] || return 1
  key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
  if [[ -n "${PGM_GOPRO_MEDIA_UID[$key]+x}" ]]; then
    raw="${PGM_GOPRO_MEDIA_UID[$key]}"
    [[ -n "$raw" ]] || return 1
    printf '%s\n' "$raw"
    return 0
  fi
  exif="$(resolve_pgm_exiftool 2>/dev/null)" || return 1
  raw="$("$exif" -api largefilesupport=1 -s3 -MediaUID -- "$f" 2>/dev/null | head -n1 | tr -d '\r')"
  if raw="$(pgm_normalize_gopro_media_uid "$raw" 2>/dev/null)"; then
    PGM_GOPRO_MEDIA_UID[$key]="$raw"
    printf '%s\n' "$raw"
    return 0
  fi
  PGM_GOPRO_MEDIA_UID[$key]=""
  return 1
}

# Batch-fill CreateDate + GoPro Media UID (chunked exiftool + progress).
pgm_media_createdate_batch_fill() {
  local -a files=("$@")
  local exif n i chunk_end f key path raw e line rest uid
  local chunk_size=12
  local -a chunk=()
  local need_cd=0 need_uid=0
  n=${#files[@]}
  (( n > 0 )) || return 0
  exif="$(resolve_pgm_exiftool 2>/dev/null)" || return 1
  i=0
  while (( i < n )); do
    chunk=()
    chunk_end=$(( i + chunk_size ))
    (( chunk_end > n )) && chunk_end=$n
    while (( i < chunk_end )); do
      f="${files[i]}"
      (( i++ )) || true
      [[ -f "$f" ]] || continue
      key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
      need_cd=0
      need_uid=0
      [[ -z "${PGM_MEDIA_CREATEDATE_EPOCH[$key]+x}" ]] && need_cd=1
      [[ -z "${PGM_GOPRO_MEDIA_UID[$key]+x}" ]] && need_uid=1
      (( need_cd || need_uid )) || continue
      chunk+=( "$f" )
    done
    (( ${#chunk[@]} )) || {
      pgm_progress_update "Media tags" "$chunk_end" "$n" ""
      continue
    }
    pgm_progress_update "Media tags" "$chunk_end" "$n" "${chunk[-1]}"
    while IFS= read -r line; do
      line="${line//$'\r'/}"
      [[ "$line" == *$'\t'* ]] || continue
      path="${line%%$'\t'*}"
      rest="${line#*$'\t'}"
      [[ -n "$path" ]] || continue
      key="$(readlink -f -- "$path" 2>/dev/null || printf '%s' "$path")"
      if [[ "$rest" == *$'\t'* ]]; then
        raw="${rest%%$'\t'*}"
        uid="${rest#*$'\t'}"
      else
        raw="$rest"
        uid=""
      fi
      if [[ -z "${PGM_MEDIA_CREATEDATE_EPOCH[$key]+x}" ]]; then
        if e="$(pgm_createdate_raw_to_epoch "$raw" 2>/dev/null)"; then
          PGM_MEDIA_CREATEDATE_EPOCH[$key]="$e"
        else
          PGM_MEDIA_CREATEDATE_EPOCH[$key]=""
        fi
      fi
      if [[ -z "${PGM_GOPRO_MEDIA_UID[$key]+x}" ]]; then
        if uid="$(pgm_normalize_gopro_media_uid "$uid" 2>/dev/null)"; then
          PGM_GOPRO_MEDIA_UID[$key]="$uid"
        else
          PGM_GOPRO_MEDIA_UID[$key]=""
        fi
      fi
    done < <(
      # Literal \t — exiftool ${tab} is not expanded here and becomes "-" with -f,
      # so the reader never saw field separators and dropped every CreateDate.
      "$exif" -api largefilesupport=1 -api QuickTimeUTC=1 -q -q -f \
        -d '%Y-%m-%d %H:%M:%S' -p $'$FilePath\t$CreateDate\t$MediaUID' -- "${chunk[@]}" 2>/dev/null
    )
    # Mark any chunk files exiftool omitted as known misses.
    for f in "${chunk[@]}"; do
      key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
      if [[ -z "${PGM_MEDIA_CREATEDATE_EPOCH[$key]+x}" ]]; then
        PGM_MEDIA_CREATEDATE_EPOCH[$key]=""
      fi
      if [[ -z "${PGM_GOPRO_MEDIA_UID[$key]+x}" ]]; then
        PGM_GOPRO_MEDIA_UID[$key]=""
      fi
    done
  done
  pgm_progress_end
}

pgm_hybrid_start_cache_clear() {
  PGM_HYBRID_START_EPOCH=()
  PGM_HYBRID_START_SRC=()
  PGM_HYBRID_START_MEDIA_N=0
  PGM_MEDIA_CREATEDATE_EPOCH=()
  PGM_GOPRO_MEDIA_UID=()
}

# Warm hybrid starts for chapter planning (batch CreateDate + Media UID, then per-file resolve).
pgm_hybrid_preload_files() {
  local -a files=("$@")
  local n i f
  n=${#files[@]}
  (( n > 0 )) || return 0
  echo "$(pgm_ts) Reading clip start times (${n} file(s); filename + CreateDate + Media UID when needed)…"
  pgm_media_createdate_batch_fill "${files[@]}" || true
  i=0
  for f in "${files[@]}"; do
    (( i++ )) || true
    pgm_progress_update "Hybrid start" "$i" "$n" "$f"
    pgm_hybrid_start_epoch "$f" >/dev/null 2>&1 || true
  done
  pgm_progress_end
}

# Clip start for chapter sort/chain: filename time by default; media CreateDate when
# it disagrees with the name by more than PGM_PART_CHAPTER_MEDIA_TIME_DISAGREE_SEC.
# Cached per real path for the chapter-plan pass.
pgm_hybrid_start_epoch() {
  local f="$1" key name_e="" media_e="" chosen="" diff thresh
  [[ -n "$f" && -f "$f" ]] || return 1
  key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
  if [[ -n "${PGM_HYBRID_START_EPOCH[$key]+x}" ]]; then
    printf '%s\n' "${PGM_HYBRID_START_EPOCH[$key]}"
    return 0
  fi
  name_e="$(pgm_filename_epoch_from_basename "${f##*/}" 2>/dev/null)" || name_e=""
  media_e="$(pgm_media_createdate_epoch "$f" 2>/dev/null)" || media_e=""
  thresh="${PGM_PART_CHAPTER_MEDIA_TIME_DISAGREE_SEC:-120}"
  [[ "$thresh" =~ ^[0-9]+$ ]] || thresh=120
  if [[ -n "$name_e" && -n "$media_e" ]]; then
    if (( name_e > media_e )); then
      diff=$(( name_e - media_e ))
    else
      diff=$(( media_e - name_e ))
    fi
    if (( diff > thresh )); then
      chosen="$media_e"
      PGM_HYBRID_START_SRC[$key]=media
      PGM_HYBRID_START_MEDIA_N=$(( PGM_HYBRID_START_MEDIA_N + 1 ))
    else
      chosen="$name_e"
      PGM_HYBRID_START_SRC[$key]=name
    fi
  elif [[ -n "$name_e" ]]; then
    chosen="$name_e"
    PGM_HYBRID_START_SRC[$key]=name
  elif [[ -n "$media_e" ]]; then
    chosen="$media_e"
    PGM_HYBRID_START_SRC[$key]=media
    PGM_HYBRID_START_MEDIA_N=$(( PGM_HYBRID_START_MEDIA_N + 1 ))
  else
    return 1
  fi
  PGM_HYBRID_START_EPOCH[$key]="$chosen"
  printf '%s\n' "$chosen"
}

pgm_hybrid_start_media_note() {
  local thresh="${PGM_PART_CHAPTER_MEDIA_TIME_DISAGREE_SEC:-120}"
  (( PGM_HYBRID_START_MEDIA_N > 0 )) || return 0
  echo "$(pgm_ts) Chapter times: used media CreateDate for ${PGM_HYBRID_START_MEDIA_N} file(s) (disagreed with the filename by more than ${thresh}s)."
}

# Set filesystem mtime/atime (and Windows creation on /mnt/?/) from a Unix epoch.
pgm_set_fs_times_epoch() {
  local dest="$1" epoch="$2" touch_fmt dest_w
  [[ -f "$dest" && "$epoch" =~ ^[0-9]+$ ]] || return 1
  touch_fmt="$(date -d "@${epoch}" +%Y%m%d%H%M.%S 2>/dev/null)" || return 1
  touch -t "$touch_fmt" -- "$dest" 2>/dev/null || return 1
  if [[ "$dest" == /mnt/?/* ]] \
    && command -v powershell.exe >/dev/null 2>&1 \
    && command -v wslpath >/dev/null 2>&1; then
    dest_w=$(wslpath -w "$dest") || return 0
    dest_w=${dest_w//\'/\'\'}
    powershell.exe -NoProfile -Command \
      "\$d = Get-Item -LiteralPath '${dest_w}'; \$t = [DateTimeOffset]::FromUnixTimeSeconds(${epoch}).LocalDateTime; \$d.CreationTime = \$t; \$d.LastWriteTime = \$t" \
      >/dev/null 2>&1 || true
  fi
  return 0
}

# Write media CreateDate / ModifyDate (and QuickTime track/media peers) from a Unix epoch.
# FileCreateDate/FileModifyDate go in the same rewrite when possible so a large concat
# is not rewritten three times; FS tags alone are a best-effort fallback.
pgm_set_media_dates_epoch() {
  local dest="$1" epoch="$2" exif iso ok=0
  [[ -f "$dest" && "$epoch" =~ ^[0-9]+$ ]] || return 1
  exif="$(resolve_pgm_exiftool 2>/dev/null)" || return 1
  iso="$(date -d "@${epoch}" '+%Y:%m:%d %H:%M:%S' 2>/dev/null)" || return 1
  if pgm_run_exiftool_rewrite_with_progress "$dest" "exiftool dates" \
    "$exif" -overwrite_original -P -api largefilesupport=1 -api QuickTimeUTC=1 \
    -AllDates="$iso" \
    -CreateDate="$iso" -ModifyDate="$iso" \
    -TrackCreateDate="$iso" -TrackModifyDate="$iso" \
    -MediaCreateDate="$iso" -MediaModifyDate="$iso" \
    -FileCreateDate="$iso" -FileModifyDate="$iso" \
    -- "$dest"; then
    return 0
  fi
  if pgm_run_exiftool_rewrite_with_progress "$dest" "exiftool dates" \
    "$exif" -overwrite_original -P -api largefilesupport=1 -api QuickTimeUTC=1 \
    -CreateDate="$iso" -ModifyDate="$iso" \
    -TrackCreateDate="$iso" -TrackModifyDate="$iso" \
    -MediaCreateDate="$iso" -MediaModifyDate="$iso" \
    -FileCreateDate="$iso" -FileModifyDate="$iso" \
    -- "$dest"; then
    return 0
  fi
  if pgm_run_exiftool_rewrite_with_progress "$dest" "exiftool dates" \
    "$exif" -overwrite_original -P -api largefilesupport=1 -api QuickTimeUTC=1 \
    -CreateDate="$iso" -ModifyDate="$iso" \
    -TrackCreateDate="$iso" -TrackModifyDate="$iso" \
    -MediaCreateDate="$iso" -MediaModifyDate="$iso" \
    -- "$dest"; then
    ok=1
  fi
  pgm_run_exiftool_rewrite_with_progress "$dest" "exiftool FS dates" \
    "$exif" -overwrite_original -P -api largefilesupport=1 -api QuickTimeUTC=1 \
    -FileCreateDate="$iso" -FileModifyDate="$iso" \
    -- "$dest" || true
  (( ok ))
}

pgm_apply_epoch_to_output() {
  local dest="$1" epoch="$2" gpx="" disp
  disp="$(pgm_format_epoch_display "$epoch")"
  if pgm_set_media_dates_epoch "$dest" "$epoch"; then
    pgm_log_kv "Media CreateDate" "$disp"
  else
    pgm_log_kv "Media CreateDate" "could not write ${disp}"
  fi
  if pgm_set_fs_times_epoch "$dest" "$epoch"; then
    pgm_log_kv "Filesystem times" "$disp"
  else
    pgm_log_kv "Filesystem times" "could not set ${disp}"
  fi
  gpx="$(dashcam_gpx_beside_output "$dest" 2>/dev/null || true)"
  if [[ -n "$gpx" && -f "$gpx" ]]; then
    pgm_set_fs_times_epoch "$gpx" "$epoch" || true
  fi
}

# Pending output-time choice for the next merge (set by pgm_decide_output_times).
# MODE: none | keep | epoch
PGM_PENDING_OUTPUT_TIMES_MODE=""
PGM_PENDING_OUTPUT_TIMES_EPOCH=""
PGM_PENDING_OUTPUT_TIMES_LABEL=""
PGM_PENDING_OUTPUT_TIMES_MEDIA_DONE=0
PGM_PENDING_OUTPUT_TIMES_FS_DONE=0

# Pre-asked choices for [m] merge-all (keyed by planned output path).
declare -A PGM_PREASK_OUTPUT_TIMES_MODE=()
declare -A PGM_PREASK_OUTPUT_TIMES_EPOCH=()
declare -A PGM_PREASK_OUTPUT_TIMES_LABEL=()

pgm_clear_pending_output_times() {
  PGM_PENDING_OUTPUT_TIMES_MODE=""
  PGM_PENDING_OUTPUT_TIMES_EPOCH=""
  PGM_PENDING_OUTPUT_TIMES_LABEL=""
  PGM_PENDING_OUTPUT_TIMES_MEDIA_DONE=0
  PGM_PENDING_OUTPUT_TIMES_FS_DONE=0
}

pgm_preask_output_times_save() {
  local key="$1"
  PGM_PREASK_OUTPUT_TIMES_MODE["$key"]="${PGM_PENDING_OUTPUT_TIMES_MODE}"
  PGM_PREASK_OUTPUT_TIMES_EPOCH["$key"]="${PGM_PENDING_OUTPUT_TIMES_EPOCH}"
  PGM_PREASK_OUTPUT_TIMES_LABEL["$key"]="${PGM_PENDING_OUTPUT_TIMES_LABEL}"
}

# Load a pre-asked choice into the pending slots (consumed once). Return 0 if loaded.
pgm_preask_output_times_load() {
  local key="$1"
  [[ -n "${PGM_PREASK_OUTPUT_TIMES_MODE[$key]+x}" ]] || return 1
  PGM_PENDING_OUTPUT_TIMES_MODE="${PGM_PREASK_OUTPUT_TIMES_MODE[$key]}"
  PGM_PENDING_OUTPUT_TIMES_EPOCH="${PGM_PREASK_OUTPUT_TIMES_EPOCH[$key]}"
  PGM_PENDING_OUTPUT_TIMES_LABEL="${PGM_PREASK_OUTPUT_TIMES_LABEL[$key]}"
  PGM_PENDING_OUTPUT_TIMES_MEDIA_DONE=0
  PGM_PENDING_OUTPUT_TIMES_FS_DONE=0
  unset "PGM_PREASK_OUTPUT_TIMES_MODE[$key]"
  unset "PGM_PREASK_OUTPUT_TIMES_EPOCH[$key]"
  unset "PGM_PREASK_OUTPUT_TIMES_LABEL[$key]"
  return 0
}

# Ask output date/time for each group that [m] will merge, before any mp4_merge.
# Args: chapter-group blobs (current group first, then the rest that still need a merge).
# Return 2 on quit.
pgm_preask_output_times_for_groups() {
  local -a blobs=("$@")
  local -a files=()
  local blob output_file i total

  total=${#blobs[@]}
  # One group: run_merge_group asks as usual. Several: ask all now, before any merge.
  (( total > 1 )) || return 0
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi

  echo
  echo "$(pgm_ts) Output times for ${total} remaining merges — choose each now, before any merge starts."

  for (( i = 0; i < total; i++ )); do
    blob="${blobs[i]}"
    group_files_to_array "$blob" files
    output_file=$(group_output_file "${files[@]}")
    echo
    echo "=== Output times — merge $((i + 1)) of ${total} ==="
    pgm_decide_output_times "$output_file" "${files[0]}" || return $?
    pgm_preask_output_times_save "$output_file"
    pgm_clear_pending_output_times
  done

  echo
  echo "$(pgm_ts) Output times noted for ${total} merges. Starting merges…"
  return 0
}

# Before merge: if planned name / first-chapter FS / first-chapter media disagree,
# ask which date to apply after the merge. Return 2 on quit.
pgm_decide_output_times() {
  local planned_output="$1" source_file="${2:-}"
  local name_e="" src_e="" media_e=""
  local -a labels=() epochs=() notes=()
  local i n def=1 oldest_i=0 oldest_e="" choice keys="" disp note
  local abs_diff need_ask=0

  pgm_clear_pending_output_times

  # Reuse a choice collected up front for [m] merge-all.
  if pgm_preask_output_times_load "$planned_output"; then
    case "${PGM_PENDING_OUTPUT_TIMES_MODE}" in
      epoch)
        echo "$(pgm_ts) Will set output times from ${PGM_PENDING_OUTPUT_TIMES_LABEL} after merge: $(pgm_format_epoch_display "${PGM_PENDING_OUTPUT_TIMES_EPOCH}") (chosen earlier)"
        ;;
      keep)
        echo "$(pgm_ts) Will leave output times as written after merge (chosen earlier)."
        ;;
    esac
    return 0
  fi

  name_e="$(pgm_filename_epoch_from_basename "${planned_output##*/}" 2>/dev/null || true)"
  if [[ -z "$name_e" && -n "$source_file" ]]; then
    name_e="$(pgm_filename_epoch_from_basename "${source_file##*/}" 2>/dev/null || true)"
  fi
  [[ -n "$source_file" && -f "$source_file" ]] \
    && src_e="$(pgm_fs_mtime_epoch "$source_file" 2>/dev/null || true)"
  [[ -n "$source_file" && -f "$source_file" ]] \
    && media_e="$(pgm_media_createdate_epoch "$source_file" 2>/dev/null || true)"

  # Need a usable file-name stamp to bother comparing.
  if [[ -z "$name_e" ]]; then
    PGM_PENDING_OUTPUT_TIMES_MODE=none
    return 0
  fi

  if [[ -n "$src_e" ]]; then
    if (( name_e > src_e )); then abs_diff=$((name_e - src_e)); else abs_diff=$((src_e - name_e)); fi
    (( abs_diff > 120 )) && need_ask=1
  else
    need_ask=1
  fi
  if [[ -n "$media_e" ]]; then
    if (( name_e > media_e )); then abs_diff=$((name_e - media_e)); else abs_diff=$((media_e - name_e)); fi
    (( abs_diff > 120 )) && need_ask=1
  else
    # Missing CreateDate is worth fixing when a name stamp exists.
    need_ask=1
  fi
  if (( ! need_ask )); then
    PGM_PENDING_OUTPUT_TIMES_MODE=none
    return 0
  fi

  labels+=("File name")
  epochs+=("$name_e")
  notes+=("(planned output name)")
  labels+=("Filesystem")
  epochs+=("$src_e")
  if [[ -n "$src_e" ]]; then
    notes+=("(mtime / first chapter)")
  else
    notes+=("(mtime missing or before 1990)")
  fi
  labels+=("Media tags")
  epochs+=("$media_e")
  if [[ -n "$media_e" ]]; then
    notes+=("(CreateDate in first chapter)")
  else
    notes+=("(CreateDate missing or before 1990)")
  fi
  labels+=("Keep as written")
  epochs+=("")
  notes+=("(leave merge/metadata result; do not force a date)")

  n=${#labels[@]}
  oldest_e=""
  oldest_i=0
  for (( i = 0; i < n; i++ )); do
    [[ -n "${epochs[i]}" ]] || continue
    if [[ -z "$oldest_e" ]] || (( epochs[i] < oldest_e )); then
      oldest_e="${epochs[i]}"
      oldest_i=$i
    fi
  done
  def=$((oldest_i + 1))

  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    if [[ -n "$oldest_e" ]]; then
      PGM_PENDING_OUTPUT_TIMES_MODE=epoch
      PGM_PENDING_OUTPUT_TIMES_EPOCH="$oldest_e"
      PGM_PENDING_OUTPUT_TIMES_LABEL="oldest usable"
      echo "$(pgm_ts) Output times after merge: $(pgm_format_epoch_display "$oldest_e") (oldest usable; no prompt)."
    else
      PGM_PENDING_OUTPUT_TIMES_MODE=none
    fi
    return 0
  fi

  echo
  echo "$(pgm_ts) Output times do not match the planned file name."
  echo "$(pgm_ts) Choose now — this is applied after the merge (no second question)."
  echo
  printf '  Planned:  %s\n' "${planned_output##*/}"
  echo "  Sources (oldest usable is the default; applying it sets media CreateDate and filesystem times):"
  local -a time_menu=()
  keys=""
  for (( i = 0; i < n; i++ )); do
    note="${notes[i]}"
    if [[ -n "${epochs[i]}" ]]; then
      disp="$(pgm_format_epoch_display "${epochs[i]}")"
    else
      disp="n/a"
    fi
    if (( i + 1 == def )); then
      if [[ -n "$note" ]]; then
        note="${note} (oldest - default)"
      else
        note="(oldest - default)"
      fi
    fi
    # Pad label + date so timestamps share one column (ASCII only; UTF-8 "—" broke %-widths).
    if [[ -n "$note" ]]; then
      time_menu+=( "$(printf '%d|%-18s %-19s  %s' "$((i + 1))" "${labels[i]}" "$disp" "$note")" )
    else
      time_menu+=( "$(printf '%d|%-18s %-19s' "$((i + 1))" "${labels[i]}" "$disp")" )
    fi
    keys+="$((i + 1))"
    (( i + 1 < n )) && keys+="/"
  done
  time_menu+=( "q|Quit" )
  keys+="/q"
  while true; do
    pgm_print_question "Choose output times source"
    pgm_arrow_menu "$def" "${time_menu[@]}"
    choice="$REPLY"
    case "$choice" in
      q) pgm_clear_pending_output_times; return 2 ;;
    esac
    if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= n )); then
      i=$((choice - 1))
      if (( i == n - 1 )); then
        PGM_PENDING_OUTPUT_TIMES_MODE=keep
        PGM_PENDING_OUTPUT_TIMES_LABEL="keep as written"
        echo "$(pgm_ts) Will leave output times as written after merge."
        return 0
      fi
      if [[ -z "${epochs[i]}" ]]; then
        echo "$(pgm_ts) ${labels[i]} is n/a (not usable). Pick another."
        continue
      fi
      PGM_PENDING_OUTPUT_TIMES_MODE=epoch
      PGM_PENDING_OUTPUT_TIMES_EPOCH="${epochs[i]}"
      PGM_PENDING_OUTPUT_TIMES_LABEL="${labels[i]}"
      echo "$(pgm_ts) Will set output times from ${labels[i]} after merge: $(pgm_format_epoch_display "${epochs[i]}")"
      return 0
    fi
  done
}

# After post-merge metadata: finish any pending date choice not already applied.
pgm_finish_pending_output_times() {
  local dest="$1"
  local mode="${PGM_PENDING_OUTPUT_TIMES_MODE:-}"

  [[ -f "$dest" ]] || {
    pgm_clear_pending_output_times
    return 0
  }

  case "$mode" in
    none|'')
      pgm_clear_pending_output_times
      return 0
      ;;
    keep)
      echo "$(pgm_ts) Output times kept as written (chosen before merge)."
      pgm_clear_pending_output_times
      return 0
      ;;
    epoch)
      if (( ${PGM_PENDING_OUTPUT_TIMES_MEDIA_DONE:-0} )) \
        && (( ${PGM_PENDING_OUTPUT_TIMES_FS_DONE:-0} )); then
        echo "$(pgm_ts) Output times applied: $(pgm_format_epoch_display "$PGM_PENDING_OUTPUT_TIMES_EPOCH") (${PGM_PENDING_OUTPUT_TIMES_LABEL})."
        pgm_clear_pending_output_times
        return 0
      fi
      # Metadata pass missed media and/or FS — finish with a dedicated apply.
      echo "$(pgm_ts) Applying output times chosen before merge …"
      pgm_apply_epoch_to_output "$dest" "$PGM_PENDING_OUTPUT_TIMES_EPOCH"
      echo "$(pgm_ts) Output times set from ${PGM_PENDING_OUTPUT_TIMES_LABEL}: $(pgm_format_epoch_display "$PGM_PENDING_OUTPUT_TIMES_EPOCH")"
      pgm_clear_pending_output_times
      return 0
      ;;
  esac
  pgm_clear_pending_output_times
  return 0
}

group_is_size_split() {
  local -a files=("$@")
  local f base all_part=1
  (( ${#files[@]} >= 2 )) || return 1
  for f in "${files[@]}"; do
    base="${f##*/}"
    chapter_part_from_basename "$base" >/dev/null 2>&1 || all_part=0
    gopro_timestamp_cam_from_basename "$base" || return 1
  done
  # Named _part_XX runs are part-chapter groups (even when they also look ~4 GB).
  (( all_part )) && return 1
  # Letter a,b,c… on one start time is enough (any size); else require ~4 GB / ~12 GB chapters.
  gopro_letter_chapter_run_ok "${files[@]}" && return 0
  size_split_run_valid "${files[@]}"
}

# Flush a letter-chapter run into dest arrays: multi-file merge blob, else singles back to kept.
letter_chapter_flush_run() {
  local -n _kept_ref=$1
  local -n _new_ref=$2
  shift 2
  local -a run=("$@")
  local rf
  if (( ${#run[@]} >= 2 )) && gopro_letter_chapter_run_ok "${run[@]}"; then
    _new_ref+=("$(printf '%s\n' "${run[@]}")")
  else
    for rf in "${run[@]}"; do
      _kept_ref+=("$rf")
    done
  fi
}

# Group rename-style chapter letters (…BLACKa/b/c or …HHMMSSa/b/c) without a ~4 GB size check.
# Runs before size-split so small lettered chapters still merge.
build_letter_chapter_groups() {
  local -a kept=() new_groups=() run=() keys_seen=()
  local -A by_key=()
  local blob f base key lette
  local -a files=() key_files=()

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      kept+=("$blob")
      continue
    fi
    f="${files[0]}"
    base="${f##*/}"
    if chapter_part_from_basename "$base" >/dev/null 2>&1 \
      || ! gopro_timestamp_cam_from_basename "$base"; then
      kept+=("$f")
      continue
    fi
    letter="${GOPRO_TS_LETTER,,}"
    if [[ ! "$letter" =~ ^[a-z]$ ]]; then
      kept+=("$f")
      continue
    fi
    key=$(gopro_recording_group_key_from_basename "$base" 2>/dev/null) || {
      kept+=("$f")
      continue
    }
    if [[ -z "${by_key[$key]+x}" ]]; then
      by_key["$key"]="$f"
      keys_seen+=("$key")
    else
      by_key["$key"]+=$'\n'"$f"
    fi
  done

  for key in "${keys_seen[@]}"; do
    key_files=()
    mapfile -t key_files <<< "${by_key[$key]}"
    if ((${#key_files[@]})) && [[ -z "${key_files[-1]}" ]]; then
      unset 'key_files[-1]'
    fi
    mapfile -t key_files < <(
      for f in "${key_files[@]}"; do
        printf '%s\t%s\n' "$(gopro_size_split_sort_key "$f")" "$f"
      done | LC_ALL=C sort -t $'\t' -k1,1 | cut -f2-
    )
    run=()
    for f in "${key_files[@]}"; do
      base="${f##*/}"
      gopro_timestamp_cam_from_basename "$base" || {
        letter_chapter_flush_run kept new_groups "${run[@]}"
        run=()
        kept+=("$f")
        continue
      }
      letter="${GOPRO_TS_LETTER,,}"
      if (( ${#run[@]} == 0 )); then
        if [[ "$letter" == a ]]; then
          run=( "$f" )
        else
          kept+=("$f")
        fi
        continue
      fi
      if gopro_letter_chapter_run_ok "${run[@]}" "$f"; then
        run+=( "$f" )
        continue
      fi
      letter_chapter_flush_run kept new_groups "${run[@]}"
      if [[ "$letter" == a ]]; then
        run=( "$f" )
      else
        run=()
        kept+=("$f")
      fi
    done
    letter_chapter_flush_run kept new_groups "${run[@]}"
  done

  GROUP_BLOBS=( "${kept[@]}" "${new_groups[@]}" )
}

# Combine single-file blobs that look like sequential ~4 GB or ~12 GB splits (no _part_XX).
build_size_split_groups() {
  local -a kept=() singles=() run=()
  local blob files f base i n run_len
  local -a new_groups=()
  local warned_ffprobe=0
  local run_tier="" next_tier=""

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      kept+=("$blob")
      continue
    fi
    base="${files[0]##*/}"
    # Orphan single _part_XX (e.g. only part_01 kept the suffix) may still chain with
    # bare-Timelapse / size-split siblings that share camera + session timestamps.
    if ! gopro_timestamp_cam_from_basename "$base"; then
      kept+=("$blob")
      continue
    fi
    singles+=("${files[0]}")
  done

  (( ${#singles[@]} >= 2 )) || {
    GROUP_BLOBS=( "${kept[@]}" )
    return 0
  }

  if ! command -v ffprobe >/dev/null 2>&1; then
    echo "$(pgm_ts) ffprobe not found — size-split uses file size; timestamp chain uses ~5–12 min gaps (~4 GB) or up to ~40 min (~12 GB)." >&2
    warned_ffprobe=1
  fi

  mapfile -t singles < <(
    for f in "${singles[@]}"; do
      e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || e=0
      printf '%020d\t%s\t%s\n' "$e" "$(gopro_size_split_sort_key "$f")" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1n -k2,2 | cut -f3-
  )
  n=${#singles[@]}
  i=0
  while (( i < n )); do
    pgm_progress_update "Size-split links" "$((i + 1))" "$n" "${singles[i]}"
    if is_full_size_split_segment "${singles[i]}"; then
      run=("${singles[i]}")
      run_tier=$(size_split_tier_for_file "${singles[i]}")
    else
      kept+=("${singles[i]}")
      (( i++ )) || true
      continue
    fi
    local run_cam run_group_key next_key next_ch run_has_gx01=0
    local run_uid="" next_uid=""
    local rf rb
    local -a without_bare=()
    run_cam=$(gopro_camera_from_basename "${singles[i]##*/}")
    run_group_key=$(gopro_size_split_session_key_from_basename "${singles[i]##*/}" 2>/dev/null) || run_group_key=""
    run_uid=$(pgm_gopro_media_uid "${singles[i]}" 2>/dev/null) || run_uid=""
    if (( $(gopro_gx_chapter_number_from_basename "${singles[i]##*/}") == 1 )); then
      run_has_gx01=1
    fi
    (( i++ )) || true
    while (( i < n )); do
      f="${singles[i]}"
      base="${f##*/}"
      pgm_progress_update "Size-split links" "$((i + 1))" "$n" "$f"
      if [[ "$(gopro_camera_from_basename "$base")" != "$run_cam" ]]; then
        break
      fi
      next_uid=$(pgm_gopro_media_uid "$f" 2>/dev/null) || next_uid=""
      # Same GoPro Media UID ⇒ same recording (authoritative over filename GX id).
      # Different UIDs ⇒ refuse even if names look related.
      if [[ -n "$run_uid" && -n "$next_uid" ]]; then
        [[ "$run_uid" == "$next_uid" ]] || break
      elif [[ -n "$run_group_key" ]]; then
        next_key=$(gopro_size_split_session_key_from_basename "$base" 2>/dev/null) || next_key=""
        gopro_size_split_session_keys_compatible "$run_group_key" "$next_key" || break
        # Lock empty (no-GX) run key to the first GX recording id so a late
        # session that day cannot keep matching via the empty-rec wildcard.
        if [[ "$run_group_key" =~ \|$ ]] && [[ "$next_key" =~ \|[0-9]+$ ]]; then
          run_group_key="$next_key"
        fi
      fi
      # Prefer a known Media UID for the rest of the run once one chapter has it.
      if [[ -z "$run_uid" && -n "$next_uid" ]]; then
        run_uid="$next_uid"
      fi
      if ! size_split_chapter_timestamps_follow "${run[-1]}" "$f"; then
        break
      fi
      next_ch=$(gopro_gx_chapter_number_from_basename "$base")
      # Bare …_GoPro_Hero*_Black.mp4 stands in for missing GX01. If a real GX01
      # arrives, drop bare stand-ins from the run (leave them standalone).
      if (( next_ch == 0 )) && (( run_has_gx01 )); then
        break
      fi
      if (( next_ch == 1 )); then
        without_bare=()
        for rf in "${run[@]}"; do
          rb="${rf##*/}"
          if (( $(gopro_gx_chapter_number_from_basename "$rb") == 0 )); then
            kept+=("$rf")
          else
            without_bare+=("$rf")
          fi
        done
        run=("${without_bare[@]}")
        run_has_gx01=1
        # If only bare files were in the run, continue with GX01 as the new start.
        if (( ${#run[@]} == 0 )); then
          if is_full_size_split_segment "$f"; then
            run=("$f")
            run_tier=$(size_split_tier_for_file "$f")
            run_group_key=$(gopro_size_split_session_key_from_basename "$base" 2>/dev/null) || run_group_key=""
            run_uid=$(pgm_gopro_media_uid "$f" 2>/dev/null) || run_uid=""
            (( i++ )) || true
            continue
          fi
          break
        fi
      fi
      if is_full_size_split_segment "$f"; then
        next_tier=$(size_split_tier_for_file "$f") || break
        [[ "$next_tier" == "$run_tier" ]] || break
        run+=("$f")
        (( next_ch == 1 )) && run_has_gx01=1
        (( i++ )) || true
        continue
      fi
      if is_partial_size_split_segment_at_tier "$f" "$run_tier"; then
        run+=("$f")
        (( next_ch == 1 )) && run_has_gx01=1
        (( i++ )) || true
      fi
      break
    done
    if size_split_run_valid "${run[@]}"; then
      new_groups+=("$(printf '%s\n' "${run[@]}")")
    else
      local part_path
      for part_path in "${run[@]}"; do
        kept+=("$part_path")
      done
    fi
  done
  pgm_progress_end

  GROUP_BLOBS=( "${kept[@]}" "${new_groups[@]}" )
  (( warned_ffprobe )) || true
  print_size_split_near_miss_hint
}

# Explain when same-camera ~4GB/~12GB singles were not grouped (after a failed strict check).
print_size_split_near_miss_hint() {
  local -a cand=() files=()
  local blob f base cam sz dur n_full=0
  local first_cam="" first_fail="" first_dur=""
  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    (( ${#files[@]} == 1 )) || continue
    f="${files[0]}"
    base="${f##*/}"
    gopro_timestamp_cam_from_basename "$base" || continue
    sz=$(file_size_bytes "$f")
    if [[ -z "$first_cam" ]]; then
      first_cam="$GOPRO_TS_CAM"
    fi
    [[ "$GOPRO_TS_CAM" == "$first_cam" ]] || continue
    cand+=("$f")
    if size_split_tier_for_bytes "$sz" >/dev/null; then
      (( n_full++ )) || true
      if [[ -z "$first_fail" ]] && ! is_full_size_split_segment "$f"; then
        first_fail="${base}"
        first_dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || first_dur="?"
      fi
    fi
  done
  (( ${#cand[@]} >= 2 && n_full >= 2 )) || return 0
  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    (( ${#files[@]} >= 2 )) && group_is_size_split "${files[@]}" && return 0
  done
  echo "$(pgm_ts) Note: ${#cand[@]} same-camera clips look like size-splits but were not grouped."
  echo "$(pgm_ts)       (Need same day + camera + session label tokens, and next start ≈ prev start + duration.)"
  if [[ -n "$first_fail" ]]; then
    if [[ "$first_cam" == *GOPRO* ]]; then
      echo "$(pgm_ts)       Example: ${first_fail} duration ${first_dur}s (GoPro ~4 GB: ~6:49, ${PGM_GOPRO7_DURATION_MIN_SEC}-${PGM_GOPRO7_DURATION_MAX_SEC}s)."
    else
      echo "$(pgm_ts)       Example: ${first_fail} duration ${first_dur}s (full ~4 GB chapter: duration not below ${PGM_SIZE_SPLIT_DURATION_REJECT_BELOW_SEC}s; ~12 GB: not below ${PGM_SIZE_SPLIT_12G_DURATION_REJECT_BELOW_SEC}s)."
    fi
  fi
}

# Contour-style basename. Sets CONTOUR_TS_DATE / CONTOUR_TS_TIME.
# Accepts bare YYYYMMDD_HHMMSS.mp4, YYYYMMDD_HHMMSS_NVenc_….mp4, and rename.sh
# Contour+2 / legacy Contour_2. (No GoPro token, no _part_XX, not 70mai NO*/EV*.)
contour_basename_parse() {
  local base="$1"
  CONTOUR_TS_DATE=""
  CONTOUR_TS_TIME=""
  [[ -n "$base" ]] || return 1
  is_concat_output_basename "$base" && return 1
  chapter_part_from_basename "$base" >/dev/null 2>&1 && return 1
  if [[ "$base" =~ ^(NO|EV)[0-9]{8}-[0-9]{6}-[0-9]+[A-Za-z]\.[mM][pP]4$ ]]; then
    return 1
  fi
  # Already has a GoPro camera token — size-split / part path owns it.
  if gopro_timestamp_cam_from_basename "$base" 2>/dev/null; then
    return 1
  fi
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})\.[mM][pP]4$ ]]; then
    CONTOUR_TS_DATE="${BASH_REMATCH[1]}"
    CONTOUR_TS_TIME="${BASH_REMATCH[2]}"
    return 0
  fi
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})_NVenc_.*\.[mM][pP]4$ ]]; then
    CONTOUR_TS_DATE="${BASH_REMATCH[1]}"
    CONTOUR_TS_TIME="${BASH_REMATCH[2]}"
    return 0
  fi
  # rename.sh Contour+2 (and legacy Contour_2 / Contour_Contour2).
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})_(-__-_|-_-_)[Cc]ontour(\+2|_2|[Cc]ontour\+2|[Cc]ontour2)?\.[mM][pP]4$ ]]; then
    CONTOUR_TS_DATE="${BASH_REMATCH[1]}"
    CONTOUR_TS_TIME="${BASH_REMATCH[2]}"
    return 0
  fi
  # Other rename.sh labelled clips (e.g. …_-_kgp_-_do_Artura_…): same start+duration chain as
  # Contour when the gap is small (label need not match). GoPro / _part_ / 70mai / concat
  # already returned above.
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})_.+\.[mM][pP]4$ ]]; then
    CONTOUR_TS_DATE="${BASH_REMATCH[1]}"
    CONTOUR_TS_TIME="${BASH_REMATCH[2]}"
    return 0
  fi
  return 1
}

# Session id for Contour-style *output naming*: classic Contour → "contour"; rename labels use
# the full suffix after YYYYMMDD_HHMMSS. Chaining itself is gap-based (labels may differ).
contour_chain_session_id_from_basename() {
  local base="$1"
  contour_link_basename_parse "$base" || return 1
  if [[ "$base" =~ ^[0-9]{8}_[0-9]{6}\.[mM][pP]4$ ]]; then
    printf 'contour\n'
    return 0
  fi
  if [[ "$base" =~ ^[0-9]{8}_[0-9]{6}_NVenc_ ]]; then
    printf 'contour\n'
    return 0
  fi
  if [[ "$base" =~ ^[0-9]{8}_[0-9]{6}_(-__-_|-_-_)[Cc]ontour(\+2|_2|[Cc]ontour\+2|[Cc]ontour2)?\.[mM][pP]4$ ]]; then
    printf 'contour\n'
    return 0
  fi
  if [[ "$base" =~ ^[0-9]{8}_[0-9]{6}_Contour_concat_parts_[0-9]{2}-[0-9]{2}(_Proxy)?\.[mM][pP]4$ ]]; then
    printf 'contour\n'
    return 0
  fi
  if [[ "$base" =~ ^[0-9]{8}_[0-9]{6}(_.+)\.[mM][pP]4$ ]]; then
    printf 'label:%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  return 1
}

contour_chain_sessions_compatible() {
  local a b
  a=$(contour_chain_session_id_from_basename "${1##*/}" 2>/dev/null) || return 1
  b=$(contour_chain_session_id_from_basename "${2##*/}" 2>/dev/null) || return 1
  [[ "$a" == "$b" ]]
}

# Contour chapter OR Contour merge output (…_Contour_concat_parts_AA-BB.mp4).
# Sets CONTOUR_TS_DATE / CONTOUR_TS_TIME like contour_basename_parse.
contour_link_basename_parse() {
  local base="$1"
  CONTOUR_TS_DATE=""
  CONTOUR_TS_TIME=""
  [[ -n "$base" ]] || return 1
  if contour_basename_parse "$base"; then
    return 0
  fi
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})_Contour_concat_parts_[0-9]{2}-[0-9]{2}(_Proxy)?\.[mM][pP]4$ ]]; then
    CONTOUR_TS_DATE="${BASH_REMATCH[1]}"
    CONTOUR_TS_TIME="${BASH_REMATCH[2]}"
    return 0
  fi
  return 1
}

# True for Contour merge outputs that may chain with later Contour chapters.
is_contour_concat_output_basename() {
  local base="$1"
  [[ "$base" =~ ^[0-9]{8}_[0-9]{6}_Contour_concat_parts_[0-9]{2}-[0-9]{2}(_Proxy)?\.[mM][pP]4$ ]]
}

# Any Contour-parseable clip large enough to be a real video (≥ PGM_CONTOUR_MIN_BYTES).
# Size band is not used — Contour chapters often differ a lot (raw vs re-encode).
# Contour *_Contour_concat_parts_* outputs are eligible so a half-merge can continue.
is_contour_chainable_segment() {
  local f="$1" sz dur min_b
  contour_link_basename_parse "${f##*/}" || return 1
  min_b="${PGM_CONTOUR_MIN_BYTES:-10485760}"
  [[ "$min_b" =~ ^[0-9]+$ ]] || min_b=10485760
  sz=$(file_size_bytes "$f")
  pgm_size_bytes_lt "$sz" "$min_b" && return 1
  dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur=""
  if [[ -n "$dur" ]]; then
    awk -v d="$dur" 'BEGIN { exit !(d+0 > 0) }' || return 1
  fi
  return 0
}

# Back-compat aliases (same eligibility; no ~2 GB / partial distinction anymore).
is_full_contour_size_split_segment() { is_contour_chainable_segment "$1"; }
is_partial_contour_size_split_segment() { is_contour_chainable_segment "$1"; }
is_renamed_contour_segment() { is_contour_chainable_segment "$1"; }

# Sets CONTOUR_LINK_DELTA = next_start − (prev_start + duration).
# Both names must be Contour clips. The start times are compared as epoch seconds, so a link
# across midnight (…_234924 then …_003634 on the next date) is allowed; the delta limits below
# still decide whether the clips really follow each other.
contour_chapter_time_delta() {
  local prev_f="$1" next_f="$2"
  local prev_epoch next_epoch dur expected
  local prev_base next_base

  CONTOUR_LINK_DELTA=""
  prev_base="${prev_f##*/}"
  next_base="${next_f##*/}"
  contour_link_basename_parse "$prev_base" || return 1
  contour_link_basename_parse "$next_base" || return 1

  prev_epoch="$(pgm_hybrid_start_epoch "$prev_f" 2>/dev/null)" || return 1
  next_epoch="$(pgm_hybrid_start_epoch "$next_f" 2>/dev/null)" || return 1
  (( next_epoch >= prev_epoch )) || return 1

  dur=$(ffprobe_duration_seconds "$prev_f" 2>/dev/null) || dur=""
  [[ -n "$dur" ]] || return 1
  expected=$(awk -v p="$prev_epoch" -v d="$dur" 'BEGIN{printf "%d", p+d+0.5}')
  CONTOUR_LINK_DELTA=$(( next_epoch - expected ))
  printf '%s\n' "$CONTOUR_LINK_DELTA"
}

# Refuse Contour chain when prev is much shorter than next (short must not lead long).
# Default: prev duration must be ≥ 0.5 × next. Unknown durations → allow (time rules still apply).
contour_chapter_duration_allows_link() {
  local prev_f="$1" next_f="$2"
  local prev_d next_d ratio
  ratio="${PGM_CONTOUR_SHORT_LEAD_RATIO:-0.5}"
  if ! awk -v r="$ratio" 'BEGIN { exit !(r+0 > 0 && r+0 <= 1) }'; then
    ratio=0.5
  fi
  prev_d=$(ffprobe_duration_seconds "$prev_f" 2>/dev/null) || prev_d=""
  next_d=$(ffprobe_duration_seconds "$next_f" 2>/dev/null) || next_d=""
  [[ -n "$prev_d" && -n "$next_d" ]] || return 0
  awk -v p="$prev_d" -v n="$next_d" -v r="$ratio" 'BEGIN { exit !(p+0 >= r*(n+0)) }'
}

# Panasonic HC-X camcorder clips (rename.sh: YYYYMMDD_HHMMSS_-_-_Panasonic_HC-X….MP4) are handheld
# and are not split by the camera, so a time gap is the only merge hint: pair them only at ±1 s.
pgm_is_panasonic_hcx_clip_basename() {
  local base="${1##*/}"
  base="${base,,}"
  [[ "$base" =~ ^[0-9]{8}_[0-9]{6}_.*panasonic_hc-x.*\.mp4$ ]]
}

# Panasonic metadata: Device Manufacturer / Make, and Device Model Name / Camera Model Name / Model.
# Sets PGM_PANASONIC_MANU and PGM_PANASONIC_MODEL. Cached per file.
pgm_panasonic_read_meta() {
  local f="$1" key exif out manu="" model=""
  key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
  PGM_PANASONIC_MANU=""
  PGM_PANASONIC_MODEL=""
  if [[ -n "${PGM_PANASONIC_META_CACHE[$key]+x}" ]]; then
    manu="${PGM_PANASONIC_META_CACHE[$key]%%$'\t'*}"
    model="${PGM_PANASONIC_META_CACHE[$key]#*$'\t'}"
    PGM_PANASONIC_MANU="$manu"
    PGM_PANASONIC_MODEL="$model"
    [[ -n "$manu" || -n "$model" ]]
    return
  fi
  exif="$(resolve_pgm_exiftool 2>/dev/null)" || {
    PGM_PANASONIC_META_CACHE[$key]=$'	'
    return 1
  }
  out="$("$exif" -a -- "$f" 2>/dev/null)" || out=""
  # Keep every matching tag. The first Model line is not always the camera model,
  # and a later Device Model Name / Camera Model Name can be HC-X1600.
  manu=$(printf '%s\n' "$out" | awk -F' *: *' '
    /^Device Manufacturer *:|^Make *:/ {
      val=$2
      for (i=3; i<=NF; i++) val=val " " $i
      if (tolower(val) ~ /panasonic/) { print val; found=1; exit }
      if (first=="") first=val
    }
    END { if (!found && first!="") print first }
  ')
  model=$(printf '%s\n' "$out" | awk -F' *: *' '
    /^Device Model Name *:|^Camera Model Name *:|^Model *:/ {
      val=$2
      for (i=3; i<=NF; i++) val=val " " $i
      key=toupper(val)
      gsub(/[ -_]/, "", key)
      if (key ~ /HCX1600/) { print val; found=1; exit }
      if (first=="") first=val
    }
    END { if (!found && first!="") print first }
  ')
  manu="${manu%"${manu##*[![:space:]]}"}"
  model="${model%"${model##*[![:space:]]}"}"
  PGM_PANASONIC_META_CACHE[$key]="${manu}"$'\t'"${model}"
  PGM_PANASONIC_MANU="$manu"
  PGM_PANASONIC_MODEL="$model"
  [[ -n "$manu" || -n "$model" ]]
}

# HC-X1600, HC X1600, and HCX1600 all count as the same model.
pgm_model_is_hcx1600() {
  local m="${1^^}"
  m="${m// /}"
  m="${m//-/}"
  m="${m//_/}"
  [[ "$m" == *HCX1600* ]]
}

# Panasonic HC-X1600 from metadata or from a rename filename …Panasonic_HC-X1600….
# The filename still counts when another metadata tag is present. Otherwise a
# different first Model line skipped the 20 GB rule and the ±1 s HC-X rule
# offered short clips again.
pgm_is_panasonic_hcx1600_clip() {
  local f="$1" base
  base="${f##*/}"
  base="${base^^}"
  base="${base// /}"
  base="${base//-/}"
  base="${base//_/}"
  [[ "$base" == *PANASONIC*HCX1600* ]] && return 0
  pgm_panasonic_read_meta "$f" || return 1
  pgm_model_is_hcx1600 "$PGM_PANASONIC_MODEL" || return 1
  [[ "${PGM_PANASONIC_MANU,,}" == *panasonic* || -z "$PGM_PANASONIC_MANU" ]]
}

# Panasonic HC-X handheld from exiftool metadata: Device Manufacturer Panasonic, Device Model Name HC-X….
# The filename check above is only a fast path; renamed-by-hand or bare-named clips use the metadata.
pgm_panasonic_hcx_model() {
  pgm_panasonic_read_meta "$1" || return 1
  [[ -n "$PGM_PANASONIC_MODEL" ]] || return 1
  printf '%s\n' "$PGM_PANASONIC_MODEL"
}

pgm_is_panasonic_hcx_clip() {
  local f="$1" key manu model out exif
  key="$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")"
  if [[ -n "${PGM_PANASONIC_HCX_CACHE[$key]+x}" ]]; then
    [[ "${PGM_PANASONIC_HCX_CACHE[$key]}" == 1 ]]
    return
  fi
  if pgm_is_panasonic_hcx_clip_basename "$f"; then
    PGM_PANASONIC_HCX_CACHE[$key]=1
    return 0
  fi
  PGM_PANASONIC_HCX_CACHE[$key]=0
  if pgm_panasonic_read_meta "$f"; then
    manu="$PGM_PANASONIC_MANU"
    model="$PGM_PANASONIC_MODEL"
    if [[ "${manu,,}" == *panasonic* && "${model^^}" == HC-X* ]]; then
      PGM_PANASONIC_HCX_CACHE[$key]=1
      return 0
    fi
  fi
  return 1
}

# 0 when the pair must not be offered for merge.
# HC-X1600: blocked unless the gap is within -1..+1 s and the earlier file is larger than 20 GB
# (PGM_PANASONIC_HCX1600_MIN_BYTES). The later file may be the short remainder of that split.
# Other Panasonic HC-X: blocked when the gap is outside -1..+1 s or cannot be measured.
# Other cameras are never blocked here.
pgm_panasonic_hcx_pair_blocked() {
  local prev_f="$1" next_f="$2" delta min_b prev_sz
  if pgm_is_panasonic_hcx1600_clip "$prev_f" || pgm_is_panasonic_hcx1600_clip "$next_f"; then
    delta=$(pgm_clip_gap_to_next_sec "$prev_f" "$next_f" 2>/dev/null) || return 0
    (( delta >= -1 && delta <= 1 )) || return 0
    min_b="${PGM_PANASONIC_HCX1600_MIN_BYTES:-21474836480}"
    [[ "$min_b" =~ ^[0-9]+$ ]] || min_b=21474836480
    prev_sz=$(file_size_bytes "$prev_f")
    [[ "$prev_sz" =~ ^[0-9]+$ ]] || return 0
    # awk compare: 20 GiB is above 32-bit shell arithmetic.
    awk -v sz="$prev_sz" -v lim="$min_b" 'BEGIN { exit !(sz+0 > lim+0) }' && return 1
    return 0
  fi
  pgm_is_panasonic_hcx_clip "$prev_f" || pgm_is_panasonic_hcx_clip "$next_f" || return 1
  delta=$(pgm_clip_gap_to_next_sec "$prev_f" "$next_f" 2>/dev/null) || return 0
  (( delta >= -1 && delta <= 1 )) && return 1
  return 0
}

# Confident Contour link: next may start TOLERANCE early … MAX_STOP after expected end.
# Label/session is not required — a small gap alone is enough to consider the pair.
contour_chapter_timestamps_follow() {
  local prev_f="$1" next_f="$2"
  local delta tol max_stop
  delta=$(contour_chapter_time_delta "$prev_f" "$next_f" 2>/dev/null) || return 1
  contour_chapter_duration_allows_link "$prev_f" "$next_f" || return 1
  pgm_panasonic_hcx_pair_blocked "$prev_f" "$next_f" && return 1
  tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
  max_stop="${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
  [[ "$max_stop" =~ ^[0-9]+$ ]] || max_stop=12
  (( delta >= -tol && delta <= max_stop ))
}

# Suspect Contour link: after confident MAX_STOP, through SUSPECT_MAX_STOP (default 13–45).
contour_chapter_timestamps_suspect_link() {
  local prev_f="$1" next_f="$2"
  local delta tol max_stop suspect_max
  delta=$(contour_chapter_time_delta "$prev_f" "$next_f" 2>/dev/null) || return 1
  contour_chapter_duration_allows_link "$prev_f" "$next_f" || return 1
  pgm_panasonic_hcx_pair_blocked "$prev_f" "$next_f" && return 1
  tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
  max_stop="${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}"
  suspect_max="${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
  [[ "$max_stop" =~ ^[0-9]+$ ]] || max_stop=12
  [[ "$suspect_max" =~ ^[0-9]+$ ]] || suspect_max=45
  (( suspect_max > max_stop )) || return 1
  (( delta > max_stop && delta <= suspect_max ))
}

# Any link still inside the suspect ceiling (confident or suspect band).
contour_chapter_timestamps_within_suspect_ceiling() {
  local prev_f="$1" next_f="$2"
  local delta tol suspect_max
  delta=$(contour_chapter_time_delta "$prev_f" "$next_f" 2>/dev/null) || return 1
  contour_chapter_duration_allows_link "$prev_f" "$next_f" || return 1
  pgm_panasonic_hcx_pair_blocked "$prev_f" "$next_f" && return 1
  tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
  suspect_max="${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
  [[ "$suspect_max" =~ ^[0-9]+$ ]] || suspect_max=45
  (( delta >= -tol && delta <= suspect_max ))
}

# Generic time chain (any basename): next_start − (prev_start + duration) within Contour stop slack.
pgm_timestamps_follow_confident() {
  local prev_f="$1" next_f="$2"
  local delta tol max_stop
  delta=$(pgm_clip_gap_to_next_sec "$prev_f" "$next_f" 2>/dev/null) || return 1
  contour_chapter_duration_allows_link "$prev_f" "$next_f" || return 1
  pgm_panasonic_hcx_pair_blocked "$prev_f" "$next_f" && return 1
  tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
  max_stop="${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
  [[ "$max_stop" =~ ^[0-9]+$ ]] || max_stop=12
  (( delta >= -tol && delta <= max_stop ))
}

pgm_timestamps_within_suspect_ceiling() {
  local prev_f="$1" next_f="$2"
  local delta tol suspect_max
  delta=$(pgm_clip_gap_to_next_sec "$prev_f" "$next_f" 2>/dev/null) || return 1
  contour_chapter_duration_allows_link "$prev_f" "$next_f" || return 1
  pgm_panasonic_hcx_pair_blocked "$prev_f" "$next_f" && return 1
  tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
  suspect_max="${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
  [[ "$suspect_max" =~ ^[0-9]+$ ]] || suspect_max=45
  (( delta >= -tol && delta <= suspect_max ))
}

pgm_timestamps_suspect_link() {
  local prev_f="$1" next_f="$2"
  local delta tol max_stop suspect_max
  delta=$(pgm_clip_gap_to_next_sec "$prev_f" "$next_f" 2>/dev/null) || return 1
  contour_chapter_duration_allows_link "$prev_f" "$next_f" || return 1
  pgm_panasonic_hcx_pair_blocked "$prev_f" "$next_f" && return 1
  tol="${PGM_CONTOUR_TIME_TOLERANCE_SEC:-30}"
  max_stop="${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}"
  suspect_max="${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=30
  [[ "$max_stop" =~ ^[0-9]+$ ]] || max_stop=12
  [[ "$suspect_max" =~ ^[0-9]+$ ]] || suspect_max=45
  (( suspect_max > max_stop )) || return 1
  (( delta > max_stop && delta <= suspect_max ))
}

# Eligible for generic small-gap chaining (not Contour-parseable — those use Contour builders).
# 70mai NO*/EV* are excluded: front and back share a timeline, so a time-sorted chain
# pairs …597F with …598B. The dashcam journey pass groups each camera letter on its own.
# GoPro clips are excluded: chapter and size-split passes already decide those merges,
# and a small gap alone must not join short recordings (size has to show a full chapter).
is_small_gap_chainable_segment() {
  local f="$1" sz dur min_b base
  base="${f##*/}"
  is_concat_output_basename "$base" && return 1
  [[ "$base" =~ ^(NO|EV)[0-9]{8}-[0-9]{6}-[0-9]{6}[A-Za-z]\.[mM][pP]4$ ]] && return 1
  contour_link_basename_parse "$base" 2>/dev/null && return 1
  gopro_timestamp_cam_from_basename "$base" 2>/dev/null && return 1
  gopro_raw_chapter_parse "$base" 2>/dev/null && return 1
  min_b="${PGM_CONTOUR_MIN_BYTES:-10485760}"
  [[ "$min_b" =~ ^[0-9]+$ ]] || min_b=10485760
  sz=$(file_size_bytes "$f")
  pgm_size_bytes_lt "$sz" "$min_b" && return 1
  pgm_hybrid_start_epoch "$f" >/dev/null 2>&1 || return 1
  dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur=""
  [[ -n "$dur" ]] || return 1
  awk -v d="$dur" 'BEGIN { exit !(d+0 > 0) }'
}

small_gap_run_valid() {
  local -a run=("$@")
  local i n=${#run[@]}
  (( n >= 2 )) || return 1
  for (( i = 0; i < n; i++ )); do
    is_small_gap_chainable_segment "${run[i]}" || return 1
  done
  for (( i = 0; i < n - 1; i++ )); do
    pgm_timestamps_follow_confident "${run[i]}" "${run[i + 1]}" || return 1
  done
  return 0
}

small_gap_suspect_run_valid() {
  local -a run=("$@")
  local i n=${#run[@]} has_suspect=0
  (( n >= 2 )) || return 1
  small_gap_run_valid "${run[@]}" && return 1
  for (( i = 0; i < n; i++ )); do
    is_small_gap_chainable_segment "${run[i]}" || return 1
  done
  for (( i = 0; i < n - 1; i++ )); do
    pgm_timestamps_within_suspect_ceiling "${run[i]}" "${run[i + 1]}" || return 1
    if pgm_timestamps_suspect_link "${run[i]}" "${run[i + 1]}"; then
      has_suspect=1
    fi
  done
  (( has_suspect )) || return 1
}

group_is_small_gap_time_chain() {
  local -a files=("$@")
  (( ${#files[@]} >= 2 )) || return 1
  group_is_contour_size_split "${files[@]}" 2>/dev/null && return 1
  group_is_size_split "${files[@]}" 2>/dev/null && return 1
  group_is_dashcam "${files[@]}" 2>/dev/null && return 1
  group_is_raw_gopro "${files[@]}" 2>/dev/null && return 1
  small_gap_run_valid "${files[@]}"
}

contour_run_valid() {
  local -a run=("$@")
  local i n=${#run[@]}
  (( n >= 2 )) || return 1
  for (( i = 0; i < n; i++ )); do
    is_contour_chainable_segment "${run[i]}" || return 1
  done
  for (( i = 0; i < n - 1; i++ )); do
    contour_chapter_timestamps_follow "${run[i]}" "${run[i + 1]}" || return 1
  done
  return 0
}

# Suspect run: all links ≤ suspect ceiling; at least one link in the suspect band; not a confident run.
contour_suspect_run_valid() {
  local -a run=("$@")
  local i n=${#run[@]} has_suspect=0
  (( n >= 2 )) || return 1
  contour_run_valid "${run[@]}" && return 1
  for (( i = 0; i < n; i++ )); do
    is_contour_chainable_segment "${run[i]}" || return 1
  done
  for (( i = 0; i < n - 1; i++ )); do
    contour_chapter_timestamps_within_suspect_ceiling "${run[i]}" "${run[i + 1]}" || return 1
    if contour_chapter_timestamps_suspect_link "${run[i]}" "${run[i + 1]}"; then
      has_suspect=1
    fi
  done
  (( has_suspect )) || return 1
  return 0
}

group_is_contour_size_split() {
  local -a files=("$@")
  (( ${#files[@]} >= 2 )) || return 1
  contour_run_valid "${files[@]}"
}

group_is_contour_suspect() {
  local -a files=("$@")
  (( ${#files[@]} >= 2 )) || return 1
  contour_suspect_run_valid "${files[@]}"
}

# Human note of suspect-band gaps inside a Contour run (e.g. "+54s after 20130809_083622.mp4").
# Still used in group banners / prompts; chapter-plan listing uses contour_print_suspect_review.
contour_suspect_gap_note() {
  local -a run=("$@")
  local i n=${#run[@]} delta parts=() pb
  n=${#run[@]}
  (( n >= 2 )) || return 1
  for (( i = 0; i < n - 1; i++ )); do
    delta=$(contour_chapter_time_delta "${run[i]}" "${run[i + 1]}" 2>/dev/null) || continue
    if contour_chapter_timestamps_suspect_link "${run[i]}" "${run[i + 1]}"; then
      pb="${run[i]##*/}"
      if (( delta >= 0 )); then
        parts+=("+${delta}s after ${pb}")
      else
        parts+=("${delta}s after ${pb}")
      fi
    fi
  done
  (( ${#parts[@]} > 0 )) || return 1
  local IFS='; '
  printf '%s\n' "${parts[*]}"
}

# Chapter-plan Contour review: every clip; gap to next on the same line (last clip alone).
#   Contour review:
#     clip1.mp4   gap +26 s
#     clip2.mp4   gap +34 s
#     clip3.mp4
contour_print_suspect_review() {
  local -a files=("$@")
  local i n delta gap_txt
  n=${#files[@]}
  (( n >= 1 )) || return 0
  echo "    Gap review:"
  for (( i = 0; i < n; i++ )); do
    if (( i < n - 1 )); then
      delta=$(contour_chapter_time_delta "${files[i]}" "${files[i + 1]}" 2>/dev/null) || delta=""
      if [[ -n "$delta" ]]; then
        if (( delta >= 0 )); then
          gap_txt="gap +${delta} s"
        else
          gap_txt="gap ${delta} s"
        fi
        printf '      %s   %s\n' "${files[i]##*/}" "$gap_txt"
      else
        printf '      %s\n' "${files[i]##*/}"
      fi
    else
      printf '      %s\n' "${files[i]##*/}"
    fi
  done
}

contour_group_output_file() {
  local -a files=("$@")
  local fb date1 t1 dir out sid stem_pref
  fb="${files[0]##*/}"
  contour_link_basename_parse "$fb" || return 1
  date1="$CONTOUR_TS_DATE" t1="$CONTOUR_TS_TIME"
  (( ${#files[@]} >= 1 )) || return 1
  dir="$(dirname -- "${files[0]}")"
  sid=$(contour_chain_session_id_from_basename "$fb" 2>/dev/null) || sid=contour
  if [[ "$sid" == contour ]]; then
    stem_pref="${date1}_${t1}_Contour"
  else
    # Keep rename label in the output name (…_-_-_kgp_-_…_concat_parts_01-NN.mp4).
    stem_pref="$(force_merge_strip_concat_stem "${fb%.*}")"
  fi
  # Extend an existing Contour/label concat_parts range when inputs already include one.
  out="$(pgm_merge_concat_parts_output_path "$dir" "$stem_pref" "" "${files[@]}")" || return 1
  printf '%s\n' "$out"
}

# Contour (HandBrake HEVC+MP3 / NVenc) must not use gyroflow mp4_merge — it corrupts
# timestamps and audio. Use ffmpeg concat demuxer with stream copy instead.
# Any all-Contour basename set (including forced merges) prefers ffmpeg.
group_prefers_ffmpeg_concat() {
  local -a files=("$@")
  local f
  (( ${#files[@]} >= 2 )) || return 1
  for f in "${files[@]}"; do
    contour_link_basename_parse "${f##*/}" && continue
    pgm_file_audio_is_mp3 "$f" && continue
    return 1
  done
  return 0
}

# HandBrake-style HEVC+MP3 MP4 (non-Contour names): mp4_merge writes a broken timeline;
# use ffmpeg concat copy instead. GoPro (AAC + gpmd) stays on mp4_merge.
pgm_file_audio_is_mp3() {
  local f="$1" codec
  command -v ffprobe >/dev/null 2>&1 || return 1
  codec=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name \
    -of default=nw=1:nk=1 -- "$f" 2>/dev/null | head -n1 | tr -d '\r')
  [[ "$codec" == mp3 ]]
}

# Escape a path for an ffmpeg concat demuxer "file '…'" line.
pgm_ffmpeg_concat_escape_path() {
  local p="$1"
  p="${p//\'/\'\\\'\'}"
  printf '%s\n' "$p"
}

# Clock as HH:MM:SS from seconds (integer rounding).
pgm_clock_hms() {
  local s
  s=$(awk -v x="${1:-0}" 'BEGIN { if (x < 0) x = 0; printf "%d", x + 0.5 }')
  printf '%02d:%02d:%02d' $(( s / 3600 )) $(( (s % 3600) / 60 )) $(( s % 60 ))
}

# Time left as "3m 16s", "1h 5m" or "45s".
pgm_left_phrase() {
  local r="${1:-0}"
  if (( r >= 3600 )); then
    printf '%dh %dm' $(( r / 3600 )) $(( (r % 3600) / 60 ))
  elif (( r >= 60 )); then
    printf '%dm %ds' $(( r / 60 )) $(( r % 60 ))
  else
    printf '%ds' "$r"
  fi
}

# One updating line, same look as the timelapse bar:
# file 1 of 11 [####----]  65%  00:14:42 / 00:22:46  2.47x  left 3m 16s  at 22:56
pgm_concat_draw() {
  local frac="$1" out_s="$2" total="$3" spd="$4" label="${5:-}"
  local width=48 filled empty bar pct rem="" arrive="" left spd_disp
  pct=$(awk -v f="$frac" 'BEGIN { p = int(f * 100 + 0.5); if (p > 100) p = 100; if (p < 0) p = 0; printf "%3d", p }')
  filled=$(awk -v f="$frac" -v w="$width" 'BEGIN { n = int(f * w + 0.5); if (n > w) n = w; if (n < 0) n = 0; printf "%d", n }')
  empty=$(( width - filled ))
  bar="$(printf '%*s' "$filled" '' | tr ' ' '#')$(printf '%*s' "$empty" '' | tr ' ' '-')"
  rem=$(awk -v o="$out_s" -v t="$total" -v s="$spd" \
    'BEGIN { if (s + 0 > 0 && t + 0 > o + 0) printf "%d", (t - o) / s }')
  if [[ -n "$rem" ]]; then
    arrive=$(date -d "@$(( $(date +%s) + rem ))" '+%H:%M' 2>/dev/null)
    left="left $(pgm_left_phrase "$rem")  at ${arrive}"
  else
    left="left --  at --"
  fi
  if [[ "$spd" =~ ^[0-9.]+$ ]]; then spd_disp="${spd}x"; else spd_disp="--"; fi
  printf '\r%s[%s] %s%%  %s / %s  %s  %s\033[K' \
    "${label:+$label }" "$bar" "$pct" "$(pgm_clock_hms "$out_s")" "$(pgm_clock_hms "$total")" \
    "$spd_disp" "$left"
}

# Read ffmpeg -progress blocks on stdin and redraw the bar. $1 = total seconds, $2 = label.
pgm_concat_progress_reader() {
  local total="$1" label="${2:-}"
  local line key val out_s=0 spd="--" frac=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ "$line" == *=* ]] || continue
    key="${line%%=*}"
    val="${line#*=}"
    case "$key" in
      out_time_us)
        if [[ "$val" =~ ^[0-9]+$ ]]; then
          out_s=$(awk -v u="$val" 'BEGIN { printf "%.3f", u / 1000000 }')
        fi
        ;;
      speed)
        val="${val// /}"
        val="${val%x}"
        if [[ "$val" =~ ^[0-9.]+$ ]]; then spd="$val"; else spd="--"; fi
        ;;
      progress)
        if [[ "$val" == end ]]; then
          frac=1
        elif awk -v t="$total" 'BEGIN { exit !(t + 0 > 0) }'; then
          frac=$(awk -v e="$out_s" -v t="$total" 'BEGIN { f = e / t; if (f < 0) f = 0; if (f > 1) f = 1; printf "%.4f", f }')
        else
          frac=0
        fi
        pgm_concat_draw "$frac" "$out_s" "$total" "$spd" "$label"
        ;;
    esac
  done
  printf '\n'
}

# Concatenate MP4s with ffmpeg -f concat -c copy into $1. Remaining args are inputs.
pgm_ffmpeg_concat_copy_files() {
  local out="$1"
  shift
  local -a files=("$@")
  local list f abs d total_sec=0 rc=0 i outp trim ntrim=0
  (( ${#files[@]} >= 2 )) || return 1
  [[ -n "$out" ]] || return 1
  if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "$(pgm_ts) ffmpeg not found — time-chain groups need ffmpeg concat (mp4_merge cannot merge them safely)." >&2
    return 1
  fi
  list=$(mktemp "${TMPDIR:-/tmp}/pgm_ffmpeg_concat.XXXXXX.txt") || return 1
  : >"$list"
  for (( i = 0; i < ${#files[@]}; i++ )); do
    f="${files[$i]}"
    abs=$(pgm_abs_path "$f" 2>/dev/null) || abs="$f"
    abs=$(pgm_ffmpeg_concat_escape_path "$abs")
    printf "file '%s'\n" "$abs" >>"$list"
    if (( i + 1 < ${#files[@]} )); then
      outp=$(dashcam_overlap_outpoint_for_pair "$f" "${files[$((i + 1))]}")
      if [[ -n "$outp" ]]; then
        printf 'outpoint %s\n' "$outp" >>"$list"
        ntrim=$(( ntrim + 1 ))
      fi
    fi
  done
  if (( ntrim > 0 )); then
    echo "$(pgm_ts) Using ffmpeg concat copy (70mai: ${ntrim} clip end(s) cut where an EV clip repeats the picture)…"
  else
    echo "$(pgm_ts) Using ffmpeg concat copy (time-chain or MP3-audio chapters; mp4_merge breaks HandBrake HEVC+MP3)…"
  fi
  for (( i = 0; i < ${#files[@]}; i++ )); do
    f="${files[$i]}"
    d=$(ffprobe_duration_seconds "$f" 2>/dev/null) || d=0
    trim=0
    if (( i + 1 < ${#files[@]} )); then
      trim=$(dashcam_overlap_trim_for_pair "$f" "${files[$((i + 1))]}")
    fi
    total_sec=$(awk -v a="$total_sec" -v b="${d:-0}" -v t="$trim" 'BEGIN { printf "%.3f", a + b - t }')
  done
  if [[ -t 1 ]]; then
    ffmpeg -y -hide_banner -nostdin -loglevel error -nostats -progress pipe:1 \
      -f concat -safe 0 -i "$list" -c copy -movflags +faststart "$out" \
      | pgm_concat_progress_reader "$total_sec" "${PGM_FILE_LABEL:-}"
    rc=${PIPESTATUS[0]}
  else
    ffmpeg -y -hide_banner -loglevel error -nostats \
      -f concat -safe 0 -i "$list" -c copy -movflags +faststart "$out" || rc=$?
  fi
  if (( rc != 0 )); then
    echo "$(pgm_ts) ffmpeg concat failed (exit ${rc})." >&2
  fi
  rm -f -- "$list"
  return "$rc"
}

# Group remaining Contour singles that chain by start+duration (Contour stop slack).
# Bare / _NVenc_ / Contour+2 — size only needs PGM_CONTOUR_MIN_BYTES.
build_contour_size_split_groups() {
  local -a kept=() singles=() run=() new_groups=()
  local blob files f base i n

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      kept+=("$blob")
      continue
    fi
    base="${files[0]##*/}"
    if ! contour_link_basename_parse "$base"; then
      kept+=("$blob")
      continue
    fi
    singles+=("${files[0]}")
  done

  (( ${#singles[@]} >= 2 )) || {
    GROUP_BLOBS=( "${kept[@]}" )
    return 0
  }

  mapfile -t singles < <(
    for f in "${singles[@]}"; do
      e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || e=0
      printf '%020d\t%s\n' "$e" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1n -k2,2 | cut -f2-
  )
  n=${#singles[@]}
  i=0
  # Same index can be tried as chain tail then again as a new run start — print once per file.
  local last_prog=-1
  while (( i < n )); do
    if (( i != last_prog )); then
      pgm_progress_update "Time-chain" "$((i + 1))" "$n" "${singles[i]}"
      last_prog=$i
    fi
    if is_contour_chainable_segment "${singles[i]}"; then
      run=("${singles[i]}")
    else
      kept+=("${singles[i]}")
      (( i++ )) || true
      continue
    fi
    (( i++ )) || true
    while (( i < n )); do
      f="${singles[i]}"
      base="${f##*/}"
      if (( i != last_prog )); then
        pgm_progress_update "Time-chain" "$((i + 1))" "$n" "$f"
        last_prog=$i
      fi
      contour_link_basename_parse "$base" || break
      if ! contour_chapter_timestamps_follow "${run[-1]}" "$f"; then
        break
      fi
      if is_contour_chainable_segment "$f"; then
        run+=("$f")
        (( i++ )) || true
        continue
      fi
      break
    done
    if contour_run_valid "${run[@]}"; then
      new_groups+=("$(printf '%s\n' "${run[@]}")")
    else
      local part_path
      for part_path in "${run[@]}"; do
        kept+=("$part_path")
      done
    fi
  done
  pgm_progress_end

  GROUP_BLOBS=( "${kept[@]}" "${new_groups[@]}" )
}

# After confident Contour groups: find runs with at least one suspect-band gap (review).
# Uses Contour files from remaining singles and from confident Contour groups so a
# confident [1,2] plus a longer-gap file 3 becomes a suspect [1,2,3] for manual review.
build_contour_suspect_groups() {
  local -a pool=() run=() files=()
  local blob f base i n note
  CONTOUR_SUSPECT_BLOBS=()
  CONTOUR_SUSPECT_NOTES=()

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      if group_is_contour_size_split "${files[@]}"; then
        pool+=("${files[@]}")
      fi
      continue
    fi
    base="${files[0]##*/}"
    contour_link_basename_parse "$base" || continue
    pool+=("${files[0]}")
  done

  (( ${#pool[@]} >= 2 )) || return 0

  mapfile -t pool < <(
    for f in "${pool[@]}"; do
      e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || e=0
      printf '%020d\t%s\n' "$e" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1n -k2,2 | cut -f2-
  )
  # Dedupe paths (a file can appear only once).
  local -a uniq=()
  local prev=""
  for f in "${pool[@]}"; do
    [[ "$f" == "$prev" ]] && continue
    uniq+=("$f")
    prev="$f"
  done
  pool=("${uniq[@]}")
  n=${#pool[@]}
  i=0
  # Same index can be tried as chain tail then again as a new run start — print once per file.
  local last_prog=-1
  while (( i < n )); do
    if (( i != last_prog )); then
      pgm_progress_update "Gap review" "$((i + 1))" "$n" "${pool[i]}"
      last_prog=$i
    fi
    if is_contour_chainable_segment "${pool[i]}"; then
      run=("${pool[i]}")
    else
      (( i++ )) || true
      continue
    fi
    (( i++ )) || true
    while (( i < n )); do
      f="${pool[i]}"
      base="${f##*/}"
      if (( i != last_prog )); then
        pgm_progress_update "Gap review" "$((i + 1))" "$n" "$f"
        last_prog=$i
      fi
      contour_link_basename_parse "$base" || break
      if ! contour_chapter_timestamps_within_suspect_ceiling "${run[-1]}" "$f"; then
        break
      fi
      if is_contour_chainable_segment "$f"; then
        run+=("$f")
        (( i++ )) || true
        continue
      fi
      break
    done
    if contour_suspect_run_valid "${run[@]}"; then
      note=$(contour_suspect_gap_note "${run[@]}" 2>/dev/null) || note="review gap"
      CONTOUR_SUSPECT_BLOBS+=("$(printf '%s\n' "${run[@]}")")
      CONTOUR_SUSPECT_NOTES+=("$note")
    fi
  done
  pgm_progress_end
}

# Remaining singles (not Contour-parseable): still offer merge when start+duration gap is small.
build_small_gap_groups() {
  local -a kept=() singles=() run=() new_groups=()
  local blob files f i n

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      kept+=("$blob")
      continue
    fi
    if is_small_gap_chainable_segment "${files[0]}"; then
      singles+=("${files[0]}")
    else
      kept+=("${files[0]}")
    fi
  done

  (( ${#singles[@]} >= 2 )) || {
    GROUP_BLOBS=( "${kept[@]}" )
    return 0
  }

  mapfile -t singles < <(
    for f in "${singles[@]}"; do
      e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || e=0
      printf '%020d\t%s\n' "$e" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1n -k2,2 | cut -f2-
  )
  n=${#singles[@]}
  i=0
  local last_prog=-1
  while (( i < n )); do
    if (( i != last_prog )); then
      pgm_progress_update "Small-gap chain" "$((i + 1))" "$n" "${singles[i]}"
      last_prog=$i
    fi
    if is_small_gap_chainable_segment "${singles[i]}"; then
      run=("${singles[i]}")
    else
      kept+=("${singles[i]}")
      (( i++ )) || true
      continue
    fi
    (( i++ )) || true
    while (( i < n )); do
      f="${singles[i]}"
      if (( i != last_prog )); then
        pgm_progress_update "Small-gap chain" "$((i + 1))" "$n" "$f"
        last_prog=$i
      fi
      if ! pgm_timestamps_follow_confident "${run[-1]}" "$f"; then
        break
      fi
      if is_small_gap_chainable_segment "$f"; then
        run+=("$f")
        (( i++ )) || true
        continue
      fi
      break
    done
    if small_gap_run_valid "${run[@]}"; then
      new_groups+=("$(printf '%s\n' "${run[@]}")")
    else
      local part_path
      for part_path in "${run[@]}"; do
        kept+=("$part_path")
      done
    fi
  done
  pgm_progress_end

  GROUP_BLOBS=( "${kept[@]}" "${new_groups[@]}" )
}

# Suspect-band small gaps among remaining non-Contour singles (review, like Contour suspect).
build_small_gap_suspect_groups() {
  local -a pool=() run=() files=()
  local blob f i n note

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      if group_is_small_gap_time_chain "${files[@]}"; then
        pool+=("${files[@]}")
      fi
      continue
    fi
    is_small_gap_chainable_segment "${files[0]}" || continue
    pool+=("${files[0]}")
  done

  (( ${#pool[@]} >= 2 )) || return 0

  mapfile -t pool < <(
    for f in "${pool[@]}"; do
      e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || e=0
      printf '%020d\t%s\n' "$e" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1n -k2,2 | cut -f2-
  )
  local -a uniq=()
  local prev=""
  for f in "${pool[@]}"; do
    [[ "$f" == "$prev" ]] && continue
    uniq+=("$f")
    prev="$f"
  done
  pool=("${uniq[@]}")
  n=${#pool[@]}
  i=0
  local last_prog=-1
  while (( i < n )); do
    if (( i != last_prog )); then
      pgm_progress_update "Small-gap review" "$((i + 1))" "$n" "${pool[i]}"
      last_prog=$i
    fi
    if is_small_gap_chainable_segment "${pool[i]}"; then
      run=("${pool[i]}")
    else
      (( i++ )) || true
      continue
    fi
    (( i++ )) || true
    while (( i < n )); do
      f="${pool[i]}"
      if (( i != last_prog )); then
        pgm_progress_update "Small-gap review" "$((i + 1))" "$n" "$f"
        last_prog=$i
      fi
      if ! pgm_timestamps_within_suspect_ceiling "${run[-1]}" "$f"; then
        break
      fi
      if is_small_gap_chainable_segment "$f"; then
        run+=("$f")
        (( i++ )) || true
        continue
      fi
      break
    done
    if small_gap_suspect_run_valid "${run[@]}"; then
      note="small-gap review"
      CONTOUR_SUSPECT_BLOBS+=("$(printf '%s\n' "${run[@]}")")
      CONTOUR_SUSPECT_NOTES+=("$note")
    fi
  done
  pgm_progress_end
}

# Raw GoPro camera chapter name (HERO6+ / MAX): G[HX] + 2-digit chapter + 4-digit
# recording number, optional _Proxy. Sets RAW_GP_PREFIX / RAW_GP_CHAPTER /
# RAW_GP_NUMBER / RAW_GP_PROXY. e.g. GX010393.MP4 -> GX 01 0393 ; GX020393_Proxy.MP4.
gopro_raw_chapter_parse() {
  local base="$1"
  RAW_GP_PREFIX="" RAW_GP_CHAPTER="" RAW_GP_NUMBER="" RAW_GP_PROXY=""
  if [[ "$base" =~ ^(G[HX])([0-9]{2})([0-9]{4})(_Proxy)?\.[mM][pP]4$ ]]; then
    RAW_GP_PREFIX="${BASH_REMATCH[1]}"
    RAW_GP_CHAPTER="${BASH_REMATCH[2]}"
    RAW_GP_NUMBER="${BASH_REMATCH[3]}"
    RAW_GP_PROXY="${BASH_REMATCH[4]}"
    return 0
  fi
  return 1
}

# Group key for a raw GoPro chapter file: prefix + recording number + variant (orig vs proxy).
# Chapters of one recording share this key; originals and proxies get different keys.
gopro_raw_group_key() {
  gopro_raw_chapter_parse "$1" || return 1
  printf '%s_%s%s\n' "$RAW_GP_PREFIX" "$RAW_GP_NUMBER" "$RAW_GP_PROXY"
}

# True if every file is a raw GoPro chapter sharing the same group key.
group_is_raw_gopro() {
  local -a files=("$@")
  local f base key first_key=
  (( ${#files[@]} >= 1 )) || return 1
  for f in "${files[@]}"; do
    base="${f##*/}"
    key=$(gopro_raw_group_key "$base") || return 1
    if [[ -z "$first_key" ]]; then
      first_key="$key"
    elif [[ "$key" != "$first_key" ]]; then
      return 1
    fi
  done
  return 0
}

# Output name for a raw GoPro chapter group: e.g. GX0393_concat_parts_01-04.mp4
# (proxies: GX0393_Proxy_concat_parts_01-04.mp4).
raw_gopro_group_output_file() {
  local -a files=("$@")
  local f base prefix="" num="" proxy="" min="" max="" ch
  for f in "${files[@]}"; do
    base="${f##*/}"
    gopro_raw_chapter_parse "$base" || return 1
    prefix="$RAW_GP_PREFIX"
    num="$RAW_GP_NUMBER"
    proxy="$RAW_GP_PROXY"
    ch=$((10#$RAW_GP_CHAPTER))
    if [[ -z "$min" ]] || (( ch < min )); then min=$ch; fi
    if [[ -z "$max" ]] || (( ch > max )); then max=$ch; fi
  done
  printf '%s%s%s_concat_parts_%02d-%02d.mp4\n' "$prefix" "$num" "$proxy" "$min" "$max"
}

# Pull raw GoPro chapter files (GXccnnnn[_Proxy].MP4) out of the sorted list into
# key-based groups (one per recording+variant, ordered by chapter). Remaining files
# are returned via the nameref _rest for the legacy sequential/size-split logic.
build_raw_gopro_groups() {
  local -n _rest=$1
  shift
  local -a sorted=("$@")
  local f base key
  local -a keys_seen=()
  local -A group_map=()
  _rest=()
  for f in "${sorted[@]}"; do
    base="${f##*/}"
    if is_concat_output_basename "$base"; then
      _rest+=("$f")
      continue
    fi
    if gopro_raw_chapter_parse "$base"; then
      key="${RAW_GP_PREFIX}_${RAW_GP_NUMBER}${RAW_GP_PROXY}"
      if [[ -z "${group_map[$key]+x}" ]]; then
        group_map["$key"]="$f"
        keys_seen+=("$key")
      else
        group_map["$key"]+=$'\n'"$f"
      fi
    else
      _rest+=("$f")
    fi
  done
  # Input was LC_ALL=C sorted; within one key only the 2 chapter digits vary, so
  # the entries are already in ascending chapter order.
  local k
  for k in "${keys_seen[@]}"; do
    GROUP_BLOBS+=("${group_map[$k]}")
  done
}

# Parse an already-renamed chapter name: <stem>_part_NN[_Proxy].<ext>.
# Sets PART_STEM / PART_NUM / PART_PROXY / PART_EXT. Returns 0 on match.
part_chapter_parse() {
  local base="$1"
  PART_STEM="" PART_NUM="" PART_PROXY="" PART_EXT=""
  if [[ "$base" =~ ^(.*)_part_([0-9]{2})(_Proxy)?\.([mM][pP]4)$ ]]; then
    PART_STEM="${BASH_REMATCH[1]}"
    PART_NUM="${BASH_REMATCH[2]}"
    PART_PROXY="${BASH_REMATCH[3]}"
    PART_EXT="${BASH_REMATCH[4]}"
    return 0
  fi
  return 1
}

# Virtual basename without _part_NN (and without _Timewarp_/_Timelapse_) for GoPro parsing.
part_chapter_gopro_parse_base() {
  local base="$1"
  part_chapter_parse "$base" || return 1
  printf '%s.%s\n' "$(gopro_stem_without_capture_mode "$PART_STEM")" "$PART_EXT"
}

# Group key: same calendar day + camera + middle + capture mode + proxy.
# Leading HHMMSS may differ per part (rename.sh chapters). The day must be in the
# key: a multi-day folder (e.g. 20210226 + 20210228) otherwise put every
# GoPro_Hero7_Black_part_XX in one bucket, sort by part number only, and pai
# day-B part_01 with day-A part_02 — splitting a real same-day 01…24 run.
part_chapter_group_key_from_basename() {
  local base="$1" parse_base cam mid capture_mode="" day=""
  part_chapter_parse "$base" || return 1
  capture_mode="$(gopro_capture_mode_token_from_stem "$PART_STEM" 2>/dev/null)" || capture_mode=""
  parse_base="$(gopro_stem_without_capture_mode "$PART_STEM").${PART_EXT}"
  if gopro_timestamp_cam_from_basename "$parse_base"; then
    day="$GOPRO_TS_DATE"
    mid=$(gopro_middle_from_basename "$parse_base" 2>/dev/null) || mid=""
    printf '%s|%s|%s|%s%s\n' "$day" "$GOPRO_TS_CAM" "$mid" "$capture_mode" "${PART_PROXY}"
    return 0
  fi
  if cam=$(chapter_camera_from_basename "$base" 2>/dev/null); then
    printf '%s|%s|%s|%s%s\n' "" "$cam" "" "$capture_mode" "${PART_PROXY}"
    return 0
  fi
  printf '%s|%s|%s%s\n' "" "$(gopro_stem_without_capture_mode "$PART_STEM")" "$capture_mode" "${PART_PROXY}"
}

# True when next clip follows prev: hybrid start times (name / CreateDate) plus
# ffprobe duration, or timelapse / wall-clock gap.
part_chapter_timestamps_follow() {
  local prev_f="$1" next_f="$2"
  local prev_epoch next_epoch dur expected delta tol gap same_tol
  prev_epoch="$(pgm_hybrid_start_epoch "$prev_f" 2>/dev/null)" || return 1
  next_epoch="$(pgm_hybrid_start_epoch "$next_f" 2>/dev/null)" || return 1

  same_tol=2
  if (( prev_epoch == next_epoch )); then
    return 0
  fi
  delta=$(( next_epoch - prev_epoch ))
  if (( delta >= -same_tol && delta <= same_tol )); then
    return 0
  fi
  (( next_epoch >= prev_epoch )) || return 1

  tol="${PGM_PART_CHAPTER_TIME_TOLERANCE_SEC:-180}"
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=180
  dur=$(ffprobe_duration_seconds "$prev_f" 2>/dev/null) || dur=""

  if [[ -n "$dur" ]]; then
    expected=$(awk -v p="$prev_epoch" -v d="$dur" 'BEGIN{printf "%d", p+d+0.5}')
    delta=$(( next_epoch - expected ))
    if (( delta >= -tol && delta <= tol )); then
      return 0
    fi
  fi
  gap=$(( next_epoch - prev_epoch ))
  part_chapter_timelapse_wall_clock_ok "$prev_f" "$gap" "$dur" && return 0
  part_chapter_realtime_wall_clock_gap_ok "$prev_f" "$gap"
}

# True when cur_part follows prev_part in a run (hybrid start + duration / gap).
part_chapter_consecutive_link_ok() {
  local prev_f="$1" next_f="$2"
  # $3 was run_first_part (unused; kept so callers can still pass it).
  part_chapter_timestamps_follow "$prev_f" "$next_f"
}

# Lowest _part_XX number in a run (after numeric sort).
part_chapter_first_part_number() {
  local -a sorted=()
  part_chapter_sorted_files sorted "$@"
  (( ${#sorted[@]} > 0 )) || return 1
  chapter_part_from_basename "${sorted[0]##*/}"
}

# True when every file is _part_XX and the run is mergeable.
# Runs from part_01 are trusted rename.sh chapters (any size). Later orphan tails
# (e.g. part_04–06 left after parts 01–03 merged) still need size-split rules.
part_chapter_run_valid() {
  local -a files=("$@")
  local f first_part
  (( ${#files[@]} >= 2 )) || return 1
  for f in "${files[@]}"; do
    part_chapter_parse "${f##*/}" || return 1
  done
  first_part=$(part_chapter_first_part_number "${files[@]}") || return 1
  (( first_part == 1 )) && return 0
  size_split_run_valid "${files[@]}"
}

# Sort _part_XX by hybrid start epoch, then part number.
part_chapter_sorted_files() {
  local -n _out=$1
  shift
  local -a files=("$@")
  local f p base e
  mapfile -t _out < <(
    for f in "${files[@]}"; do
      base="${f##*/}"
      p=$(chapter_part_from_basename "$base") || continue
      e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || e=0
      printf '%020d\t%02d\t%s\n' "$e" "$p" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1n -k2,2n | cut -f3-
  )
}

part_chapter_append_run_to_groups_or_rest() {
  local _rest_name=$1
  shift
  local -n rest_arr=$_rest_name
  local -a run=("$@")
  local f blob first_part skip_reason

  if (( ${#run[@]} < 2 )); then
    rest_arr+=( "${run[@]}" )
    return 0
  fi
  if part_chapter_run_valid "${run[@]}"; then
    blob=$(printf '%s\n' "${run[@]}")
    GROUP_BLOBS+=( "$blob" )
    return 0
  fi
  first_part=$(part_chapter_first_part_number "${run[@]}") || first_part=0
  if (( first_part > 1 )); then
    skip_reason="orphan tail from part_$(printf '%02d' "$first_part") and not full ~4 GB / ~12 GB chapters"
  else
    skip_reason="not full ~4 GB / ~12 GB chapters"
  fi
  pgm_progress_end
  echo "$(pgm_ts) Skipping _part_XX merge (${#run[@]} consecutive parts):"
  echo "$(pgm_ts)   Reason: ${skip_reason}"
  for f in "${run[@]}"; do
    echo "$(pgm_ts)     ${f##*/}"
  done
  rest_arr+=( "${run[@]}" )
}

# Optional globals for cross-key progress: PGM_PART_LINK_PROG_I / PGM_PART_LINK_PROG_N
part_chapter_split_key_into_runs() {
  local _rest_name=$1
  shift
  local -a key_files=("$@")
  local -a sorted=() run=()
  local f cur_part prev_part run_first_part
  local prog_n="${PGM_PART_LINK_PROG_N:-0}"

  part_chapter_sorted_files sorted "${key_files[@]}"
  (( ${#sorted[@]} > 0 )) || return 0
  if (( prog_n < 1 )); then
    prog_n=${#sorted[@]}
  fi

  run=()
  prev_part=""
  run_first_part=""
  for f in "${sorted[@]}"; do
    PGM_PART_LINK_PROG_I=$(( ${PGM_PART_LINK_PROG_I:-0} + 1 ))
    pgm_progress_update "Part links" "$PGM_PART_LINK_PROG_I" "$prog_n" "$f"
    cur_part=$(chapter_part_from_basename "${f##*/}") || continue
    if (( ${#run[@]} == 0 )); then
      run=( "$f" )
      run_first_part=$cur_part
      prev_part=$cur_part
      continue
    fi
    if (( cur_part == prev_part + 1 )) \
      && part_chapter_consecutive_link_ok "${run[-1]}" "$f" "$run_first_part"; then
      run+=( "$f" )
      prev_part=$cur_part
    else
      part_chapter_append_run_to_groups_or_rest "$_rest_name" "${run[@]}"
      run=( "$f" )
      run_first_part=$cur_part
      prev_part=$cur_part
    fi
  done
  (( ${#run[@]} > 0 )) && part_chapter_append_run_to_groups_or_rest "$_rest_name" "${run[@]}"
}

# Pull _part_NN chapter files out of the list into key-based groups. The key is
# calendar day + camera + middle label + proxy variant (or full stem when not
# GoPro-shaped), so originals (_part_NN) and proxies (_part_NN_Proxy) go into
# separate groups and are NEVER mixed, and two days in one folder do not share a
# part-number sequence. Within each key, consecutive part numbers are kept togethe
# only when filename times chain (start + duration, or wall-clock / timelapse gap).
# Orphan tails (first part > 01) also need ~4 GB / ~12 GB full segments.
# return via the array named in $1 (e.g. rest2 from build_chapter_groups).
build_part_chapter_groups() {
  local _rest_name=$1
  shift
  local -n rest_arr=$_rest_name
  local -a sorted=("$@")
  local f base key
  local -a keys_seen=() key_files=()
  local -A group_map=()
  local k part_total=0
  rest_arr=()
  for f in "${sorted[@]}"; do
    base="${f##*/}"
    if is_concat_output_basename "$base"; then
      rest_arr+=( "$f" )
      continue
    fi
    if part_chapter_parse "$base"; then
      key=$(part_chapter_group_key_from_basename "$base") || {
        rest_arr+=( "$f" )
        continue
      }
      if [[ -z "${group_map[$key]+x}" ]]; then
        group_map["$key"]="$f"
        keys_seen+=( "$key" )
      else
        group_map["$key"]+=$'\n'"$f"
      fi
    else
      rest_arr+=( "$f" )
    fi
  done
  for k in "${keys_seen[@]}"; do
    key_files=()
    mapfile -t key_files <<< "${group_map[$k]}"
    if ((${#key_files[@]})) && [[ -z "${key_files[-1]}" ]]; then
      unset 'key_files[-1]'
    fi
    part_total=$(( part_total + ${#key_files[@]} ))
  done
  PGM_PART_LINK_PROG_I=0
  PGM_PART_LINK_PROG_N=$part_total
  for k in "${keys_seen[@]}"; do
    key_files=()
    mapfile -t key_files <<< "${group_map[$k]}"
    if ((${#key_files[@]})) && [[ -z "${key_files[-1]}" ]]; then
      unset 'key_files[-1]'
    fi
    part_chapter_split_key_into_runs "$_rest_name" "${key_files[@]}"
  done
  pgm_progress_end
  unset PGM_PART_LINK_PROG_I PGM_PART_LINK_PROG_N
}

# 70mai dashcam: NO20260926-110627-000678F.MP4 or EV20260814-190447-006784B.MP4
# → kind, date, start time, sequence, camera letter. EV is an event clip in the same run.
dashcam_parse_basename() {
  local base="$1"
  DASHCAM_KIND=""
  DASHCAM_DATE=""
  DASHCAM_TIME=""
  DASHCAM_SEQ=""
  DASHCAM_CAM=""
  DASHCAM_END_DATE=""
  DASHCAM_END_TIME=""
  if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})-([0-9]{8})_([0-9]{6})_-_-_.*_(FrontCam|BackCam)_concat\.[mM][pP]4$ ]]; then
    # Merged journey file: start = first clip, end = start of its last clip (same as the name of a new merge).
    DASHCAM_KIND=PIECE
    DASHCAM_DATE="${BASH_REMATCH[1]}"
    DASHCAM_TIME="${BASH_REMATCH[2]}"
    DASHCAM_END_DATE="${BASH_REMATCH[3]}"
    DASHCAM_END_TIME="${BASH_REMATCH[4]}"
    DASHCAM_SEQ=0
    if [[ "${BASH_REMATCH[5]}" == FrontCam ]]; then
      DASHCAM_CAM=F
    else
      DASHCAM_CAM=B
    fi
    return 0
  fi
  if [[ "$base" =~ ^(NO|EV)([0-9]{8})-([0-9]{6})-([0-9]{6})([A-Za-z])\.[mM][pP]4$ ]]; then
    DASHCAM_KIND="${BASH_REMATCH[1]}"
    DASHCAM_DATE="${BASH_REMATCH[2]}"
    DASHCAM_TIME="${BASH_REMATCH[3]}"
    DASHCAM_SEQ=$((10#${BASH_REMATCH[4]}))
    DASHCAM_CAM=$(printf '%s' "${BASH_REMATCH[5]}" | tr '[:lower:]' '[:upper:]')
    DASHCAM_END_DATE="$DASHCAM_DATE"
    DASHCAM_END_TIME="$DASHCAM_TIME"
    return 0
  fi
  return 1
}

# True when every file is a 70mai NO* or EV* clip from the same camera letter.
group_is_dashcam() {
  local -a files=("$@")
  local f cam=""
  (( ${#files[@]} >= 2 )) || return 1
  for f in "${files[@]}"; do
    dashcam_parse_basename "${f##*/}" || return 1
    if [[ -z "$cam" ]]; then
      cam="$DASHCAM_CAM"
    elif [[ "$cam" != "$DASHCAM_CAM" ]]; then
      return 1
    fi
  done
  return 0
}

# An EV clip starts with a few seconds the previous clip already holds (the camera saves
# pre-event footage). Joined as is, the picture jumps back by that many seconds at the seam.
# The overlap is found by looking for the last frame of the previous clip among the first
# frames of the EV clip. The previous clip is then cut off at the frame where the EV clip begins.
PGM_DASHCAM_EV_OVERLAP_TRIM="${PGM_DASHCAM_EV_OVERLAP_TRIM:-1}"
PGM_DASHCAM_EV_OVERLAP_MAX_SEC="${PGM_DASHCAM_EV_OVERLAP_MAX_SEC:-20}"
declare -A PGM_DASHCAM_OVERLAP_CACHE=()

# Frames of $1 as 64x36 grey bytes into $4. $2 $3 is an ffmpeg input option: -sseof -3 (last 3 s) or -t 20 (first 20 s).
dashcam_overlap_dump_frames() {
  local src="$1" seek_opt="$2" seek_val="$3" out="$4"
  ffmpeg -v error -nostdin "$seek_opt" "$seek_val" -i "$src" -an \
    -vf scale=64:36,format=gray -f rawvideo -y "$out" 2>/dev/null
}

# Prints "<trim seconds> <outpoint>" when the clip $2 begins inside the clip $1, else nothing.
# trim = length of the repeated stretch; outpoint = where concat must stop reading $1.
dashcam_overlap_detect() {
  local left="$1" right="$2" max_sec fps work k trim outp
  command -v ffmpeg >/dev/null 2>&1 || return 1
  command -v ffprobe >/dev/null 2>&1 || return 1
  command -v python3 >/dev/null 2>&1 || return 1
  max_sec="$PGM_DASHCAM_EV_OVERLAP_MAX_SEC"
  [[ "$max_sec" =~ ^[0-9]+([.][0-9]+)?$ ]] || max_sec=20
  fps=$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate \
    -of default=nw=1:nk=1 -- "$right" 2>/dev/null | head -n1)
  fps=$(awk -v f="$fps" 'BEGIN {
    n = split(f, a, "/")
    if (n == 2 && a[2] + 0 > 0) printf "%.6f", a[1] / a[2]
    else if (f + 0 > 0) printf "%.6f", f + 0
  }')
  [[ -n "$fps" ]] || return 1
  work=$(mktemp -d "${TMPDIR:-/tmp}/pgm_overlap.XXXXXX") || return 1
  if ! dashcam_overlap_dump_frames "$left" -sseof -3 "$work/l.raw" \
    || ! dashcam_overlap_dump_frames "$right" -t "$max_sec" "$work/r.raw"; then
    rm -rf -- "$work"
    return 1
  fi
  k=$(python3 - "$work/l.raw" "$work/r.raw" <<'PY'
import sys
fs = 64 * 36
with open(sys.argv[1], "rb") as f:
    lraw = f.read()
with open(sys.argv[2], "rb") as f:
    rraw = f.read()
if len(lraw) < fs or len(rraw) < 3 * fs:
    sys.exit(0)
last = lraw[-fs:]
n = len(rraw) // fs
d = [sum(abs(a - b) for a, b in zip(last, rraw[i * fs:(i + 1) * fs])) / fs for i in range(n)]
kmin = min(range(n), key=lambda i: d[i])
if kmin < 1 or kmin >= n - 1:
    sys.exit(0)
if d[kmin] > 4.0 or d[kmin] > 0.6 * min(d[kmin - 1], d[kmin + 1]):
    sys.exit(0)
print(kmin)
PY
  ) || k=""
  if [[ -z "$k" ]]; then
    rm -rf -- "$work"
    return 0
  fi
  trim=$(awk -v k="$k" -v f="$fps" 'BEGIN { printf "%.3f", (k + 1) / f }')
  # The (k+1) last frames of the left clip are the ones the EV clip repeats; stop at the earliest of their dts.
  outp=$(ffprobe -v error -select_streams v:0 -show_entries packet=pts_time,dts_time -of compact -- "$left" 2>/dev/null \
    | awk -F'|' '{
        p = $2; d = $3
        sub(/pts_time=/, "", p); sub(/dts_time=/, "", d)
        if (d == "N/A" || d == "") d = p
        print p, d
      }' \
    | sort -g -r -k1,1 | head -n $(( k + 1 )) \
    | awk 'NR == 1 { m = $2 } { if ($2 + 0 < m + 0) m = $2 } END { if (NR) printf "%.6f", m }')
  rm -rf -- "$work"
  [[ -n "$outp" ]] || return 0
  printf '%s %s\n' "$trim" "$outp"
}

# Look at every clip that follows an EV clip start and remember the overlap (once per pair).
dashcam_overlap_prepare() {
  local -a files=("$@")
  local i left right key res
  [[ "$PGM_DASHCAM_EV_OVERLAP_TRIM" == 1 ]] || return 0
  group_is_dashcam "${files[@]}" || return 0
  for (( i = 0; i < ${#files[@]} - 1; i++ )); do
    left="${files[$i]}"
    right="${files[$((i + 1))]}"
    [[ "${right##*/}" == EV* ]] || continue
    key="${left}|${right}"
    [[ -n "${PGM_DASHCAM_OVERLAP_CACHE[$key]+x}" ]] && continue
    echo "$(pgm_ts) 70mai: comparing the end of ${left##*/} with the start of ${right##*/} (repeated seconds) …"
    res=$(dashcam_overlap_detect "$left" "$right" 2>/dev/null) || res=""
    if [[ -n "$res" ]]; then
      PGM_DASHCAM_OVERLAP_CACHE[$key]="$res"
      echo "$(pgm_ts)   ${right##*/} starts ${res%% *} s before ${left##*/} ends (same picture). ${left##*/} is cut ${res%% *} s earlier so the join is continuous."
    else
      PGM_DASHCAM_OVERLAP_CACHE[$key]=0
      echo "$(pgm_ts)   No repeated picture found; joining as is."
    fi
  done
}

# Seconds cut from the end of $1 when $2 follows it (0 when none).
dashcam_overlap_trim_for_pair() {
  local key="${1}|${2}" v
  v="${PGM_DASHCAM_OVERLAP_CACHE[$key]:-0}"
  [[ "$v" == 0 ]] && { printf '0\n'; return 0; }
  printf '%s\n' "${v%% *}"
}

# Concat outpoint for $1 when $2 follows it (empty when the whole clip is kept).
dashcam_overlap_outpoint_for_pair() {
  local key="${1}|${2}" v
  v="${PGM_DASHCAM_OVERLAP_CACHE[$key]:-0}"
  [[ "$v" == 0 ]] && return 0
  printf '%s\n' "${v#* }"
}

dashcam_group_has_overlap_trim() {
  local -a files=("$@")
  local i key v
  for (( i = 0; i < ${#files[@]} - 1; i++ )); do
    key="${files[$i]}|${files[$((i + 1))]}"
    v="${PGM_DASHCAM_OVERLAP_CACHE[$key]:-0}"
    [[ "$v" != 0 ]] && return 0
  done
  return 1
}

# Merged MP4 path → GPX path (same stem, .gpx), written beside the merged file.
dashcam_gpx_beside_output() {
  local output_file="$1"
  printf '%s.gpx\n' "${output_file%.*}"
}

# Filename token for the dashcam. Default is the 70mai A510. Override with PGM_DASHCAM_LABEL.
dashcam_label() {
  local label="${PGM_DASHCAM_LABEL:-70mai-A510}"
  label=$(printf '%s' "$label" | tr ' ' '-' | tr -cd 'A-Za-z0-9._-')
  [[ -n "$label" ]] || label="70mai-A510"
  printf '%s\n' "$label"
}

# Filename token for the camera letter on a 70mai clip. F and B are the usual pair.
dashcam_camera_place() {
  local letter="$1"
  case "$letter" in
    F) printf '%s\n' FrontCam ;;
    B) printf '%s\n' BackCam ;;
    *) printf '%s\n' "$letter" ;;
  esac
}

# 20260926_110627-20260926_130427_-_-_70mai-A510_FrontCam_concat.mp4
dashcam_group_output_file() {
  local -a files=("$@")
  local start_date start_time end_date end_time cam label place
  group_is_dashcam "${files[@]}" || return 1
  dashcam_parse_basename "${files[0]##*/}" || return 1
  start_date="$DASHCAM_DATE"
  start_time="$DASHCAM_TIME"
  cam="$DASHCAM_CAM"
  dashcam_parse_basename "${files[-1]##*/}" || return 1
  end_date="$DASHCAM_END_DATE"
  end_time="$DASHCAM_END_TIME"
  label=$(dashcam_label)
  place=$(dashcam_camera_place "$cam")
  printf '%s_%s-%s_%s_-_-_%s_%s_concat.mp4\n' \
    "$start_date" "$start_time" "$end_date" "$end_time" "$label" "$place"
}

# Same journey written by an older script: date-time_date-time_label_camera_concat.mp4.
dashcam_group_output_file_legacy() {
  local -a files=("$@")
  local start_date start_time end_date end_time cam label place
  group_is_dashcam "${files[@]}" || return 1
  dashcam_parse_basename "${files[0]##*/}" || return 1
  start_date="$DASHCAM_DATE"
  start_time="$DASHCAM_TIME"
  cam="$DASHCAM_CAM"
  dashcam_parse_basename "${files[-1]##*/}" || return 1
  end_date="$DASHCAM_END_DATE"
  end_time="$DASHCAM_END_TIME"
  label=$(dashcam_label)
  place=$(dashcam_camera_place "$cam")
  printf '%s-%s_%s-%s_%s_%s_concat.mp4\n' \
    "$start_date" "$start_time" "$end_date" "$end_time" "$label" "$place"
}

# New name when nothing is saved yet. An existing new or older file for this journey is kept.
dashcam_resolved_output_file() {
  local new_name legacy f base saved=""
  local start_key end_key letter nullglob_was=0
  new_name=$(dashcam_group_output_file "$@") || return 1
  if [[ -e "$new_name" ]]; then
    printf '%s\n' "$new_name"
    return 0
  fi
  legacy=$(dashcam_group_output_file_legacy "$@") || legacy=""
  if [[ -n "$legacy" && -e "$legacy" ]]; then
    printf '%s\n' "$legacy"
    return 0
  fi
  concat_parse_dashcam_output "$new_name" || {
    printf '%s\n' "$new_name"
    return 0
  }
  start_key="$CONCAT_DASH_START"
  end_key="$CONCAT_DASH_END"
  letter="$CONCAT_DASH_LETTER"
  shopt -q nullglob && nullglob_was=1
  shopt -s nullglob
  for f in ./*; do
    base="${f##*/}"
    [[ "$base" == "$new_name" ]] && continue
    concat_parse_dashcam_output "$base" || continue
    [[ "$CONCAT_DASH_START" == "$start_key" && "$CONCAT_DASH_END" == "$end_key" && "$CONCAT_DASH_LETTER" == "$letter" ]] || continue
    saved="$base"
    break
  done
  if (( nullglob_was )); then
    shopt -s nullglob
  else
    shopt -u nullglob
  fi
  if [[ -n "$saved" ]]; then
    printf '%s\n' "$saved"
  else
    printf '%s\n' "$new_name"
  fi
}

# A Windows path P:\video\gps is /mnt/p/video/gps when that drive is mounted.
pgm_unix_path() {
  local p="$1" re='^([A-Za-z]):[\\/](.*)$' drive rest
  if [[ "$p" =~ $re ]]; then
    drive="${BASH_REMATCH[1],,}"
    rest="${BASH_REMATCH[2]//\\//}"
    if [[ -d "/mnt/${drive}" ]]; then
      printf '/mnt/%s/%s\n' "$drive" "$rest"
      return 0
    fi
  fi
  printf '%s\n' "$p"
}

# Absolute path for an existing file (Windows drive letters via pgm_unix_path).
pgm_abs_path() {
  local p="$1" d b
  p="$(pgm_unix_path "$p")"
  [[ -e "$p" ]] || return 1
  d="$(cd -- "$(dirname -- "$p")" && pwd -P)" || return 1
  b="$(basename -- "$p")"
  printf '%s/%s\n' "$d" "$b"
}

# Non-concat *.mp4 basenames in dir, sorted with LC_ALL=C (case-insensitive glob).
pgm_list_mp4_basenames_sorted() {
  local dir="$1"
  local f base
  (
    cd -- "$dir" || exit 1
    shopt -s nullglob nocaseglob
    for f in *.mp4; do
      base="${f##*/}"
      is_concat_output_basename "$base" && continue
      printf '%s\n' "$base"
    done
  ) | LC_ALL=C sort -u
}

# Resolve FILE +N: start file plus the next N MP4 names alphabetically in its folder.
pgm_resolve_force_merge_plus_n() {
  local start_arg="$1" plus_arg="$2"
  local n path abs dir start_base need available i idx=-1 ext
  local -a names=() chosen=() out=()

  if [[ ! "$plus_arg" =~ ^\+([1-9][0-9]*)$ ]]; then
    echo "$(pgm_ts) Second argument must be +N with N ≥ 1 (e.g. +1, +2, +7), got: ${plus_arg}" >&2
    return 1
  fi
  n="${BASH_REMATCH[1]}"

  path="$(pgm_unix_path "$start_arg")"
  if [[ ! -e "$path" ]]; then
    echo "$(pgm_ts) Not found: ${start_arg}" >&2
    return 1
  fi
  if [[ ! -f "$path" ]]; then
    echo "$(pgm_ts) Not a regular file: ${start_arg}" >&2
    return 1
  fi
  ext="${path##*.}"
  if [[ "${ext,,}" != mp4 ]]; then
    echo "$(pgm_ts) Not an MP4 file: ${start_arg}" >&2
    return 1
  fi
  abs="$(pgm_abs_path "$path")" || {
    echo "$(pgm_ts) Cannot resolve path: ${start_arg}" >&2
    return 1
  }
  dir="$(dirname -- "$abs")"
  start_base="${abs##*/}"
  # +N neighbours skip other concat outputs; the start file itself may be a concat.
  mapfile -t names < <(pgm_list_mp4_basenames_sorted "$dir")
  if is_concat_output_basename "$start_base"; then
    # Start is a concat: inject it at the alphabetical position among non-concat
    # neighbours so +N still means "next N chapter files after this name".
    mapfile -t names < <(
      {
        printf '%s\n' "$start_base"
        printf '%s\n' "${names[@]}"
      } | LC_ALL=C sort -u
    )
  fi
  if (( ${#names[@]} == 0 )); then
    echo "$(pgm_ts) No MP4 files found in ${dir}" >&2
    return 1
  fi

  for i in "${!names[@]}"; do
    if [[ "${names[i]}" == "$start_base" ]]; then
      idx=$i
      break
    fi
  done
  if (( idx < 0 )); then
    for i in "${!names[@]}"; do
      if [[ "${names[i],,}" == "${start_base,,}" ]]; then
        idx=$i
        start_base="${names[i]}"
        break
      fi
    done
  fi
  if (( idx < 0 )); then
    echo "$(pgm_ts) Starting file not in the alphabetical MP4 list: ${start_base}" >&2
    return 1
  fi

  need=$((n + 1))
  available=$((${#names[@]} - idx))
  if (( available < need )); then
    echo "$(pgm_ts) Not enough MP4 files after ${start_base}: need +${n} (join ${need} total), only ${available} from that name onward." >&2
    echo "$(pgm_ts) Alphabetical MP4s from ${start_base}:" >&2
    for ((i = idx; i < ${#names[@]}; i++)); do
      printf '  %s\n' "${names[i]}" >&2
    done
    return 1
  fi

  for ((i = idx; i < idx + need; i++)); do
    chosen+=("${names[i]}")
    out+=("${dir}/${names[i]}")
  done

  echo "$(pgm_ts) Forced merge +${n}: join these ${#chosen[@]} files (start at ${start_base}, next ${n} alphabetically):"
  for i in "${!chosen[@]}"; do
    printf '  %2d. %s\n' "$((i + 1))" "${chosen[i]}"
  done
  echo

  FORCE_MERGE_FILES=( "${out[@]}" )
  FORCE_MERGE=1
  FORCE_MERGE_PLUS_N=$n
  return 0
}

# Resolve CLI force-merge operands: existing MP4s, same directory, keep order.
pgm_resolve_force_merge_files() {
  local arg path abs dir0="" ext
  local -a out=()
  (( $# >= 2 )) || {
    echo "$(pgm_ts) Forced merge needs at least two MP4 files." >&2
    return 1
  }
  for arg in "$@"; do
    path="$(pgm_unix_path "$arg")"
    if [[ ! -e "$path" ]]; then
      echo "$(pgm_ts) Not found: ${arg}" >&2
      return 1
    fi
    if [[ ! -f "$path" ]]; then
      echo "$(pgm_ts) Not a regular file: ${arg}" >&2
      return 1
    fi
    ext="${path##*.}"
    if [[ "${ext,,}" != mp4 ]]; then
      echo "$(pgm_ts) Not an MP4 file: ${arg}" >&2
      return 1
    fi
    abs="$(pgm_abs_path "$path")" || {
      echo "$(pgm_ts) Cannot resolve path: ${arg}" >&2
      return 1
    }
    if [[ -z "$dir0" ]]; then
      dir0="$(dirname -- "$abs")"
    elif [[ "$(dirname -- "$abs")" != "$dir0" ]]; then
      echo "$(pgm_ts) Forced merge files must be in the same directory." >&2
      echo "$(pgm_ts)   ${dir0}" >&2
      echo "$(pgm_ts)   $(dirname -- "$abs")" >&2
      return 1
    fi
    # Prior *_concat_parts_* / *_concat outputs are allowed: the user named them.
    out+=("$abs")
  done
  FORCE_MERGE_FILES=( "${out[@]}" )
  FORCE_MERGE=1
  FORCE_MERGE_PLUS_N=0
  return 0
}

# Configured recursive GPS/tracks directories (tab-separated):
#   path <TAB> label <TAB> kind <TAB> exists (1/0)
# kind is given (--gps-dir) or conf ([tracks-location] in video-pgm-geotag-missing-media.conf).
dashcam_gps_configured_dirs() {
  local raw text real conf name line in_section seen="" rel exists
  if (( ${#GPS_DIRS[@]} )); then
    for raw in "${GPS_DIRS[@]}"; do
      text=$(pgm_unix_path "$raw")
      if [[ -d "$text" ]]; then
        real=$(cd -- "$text" && pwd -P) || real="$text"
        exists=1
      else
        real="$text"
        exists=0
      fi
      if printf '%s\n' "$seen" | grep -Fxq -- "$real"; then
        continue
      fi
      seen+=$'\n'"$real"
      printf '%s\tfrom --gps-dir, with all subdirs\tgiven\t%s\n' "$real" "$exists"
    done
    return 0
  fi
  local -a confs=()
  for rel in /etc "${HOME:-}" "${HOME:-}/etc" "${HOME:-}/conf" \
      "${profile_location_dir:-}/etc" "${profile_location_dir:-}/conf" "${profile_location_dir:-}"; do
    [[ -n "$rel" && -f "${rel}/video-pgm-geotag-missing-media.conf" ]] || continue
    confs+=("${rel}/video-pgm-geotag-missing-media.conf")
  done
  for conf in "${confs[@]}"; do
    in_section=0
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%%$'\r'}"
      line="${line#"${line%%[![:space:]]*}"}"
      line="${line%"${line##*[![:space:]]}"}"
      [[ -z "$line" || "$line" == \#* ]] && continue
      if [[ "$line" == \[*\] ]]; then
        name="${line#\[}"
        name="${name%\]}"
        name="${name,,}"
        name="${name#"${name%%[![:space:]]*}"}"
        name="${name%"${name##*[![:space:]]}"}"
        if [[ "$name" == "tracks-location" ]]; then
          in_section=1
        else
          in_section=0
        fi
        continue
      fi
      (( in_section )) || continue
      text="${line#\"}"
      text="${text%\"}"
      text="${text#\'}"
      text="${text%\'}"
      text=$(pgm_unix_path "$text")
      if [[ "$text" != /* ]]; then
        text="$(cd -- "$(dirname -- "$conf")" && pwd)/${text}"
      fi
      if [[ -d "$text" ]]; then
        real=$(cd -- "$text" && pwd -P) || real="$text"
        exists=1
      else
        real="$text"
        exists=0
      fi
      if printf '%s\n' "$seen" | grep -Fxq -- "$real"; then
        continue
      fi
      seen+=$'\n'"$real"
      printf '%s\tfrom [tracks-location] in %s, with all subdirs\tconf\t%s\n' "$real" "$conf" "$exists"
    done < "$conf"
  done
}

# Print configured GPS/tracks directory line(s) for === Run settings ===.
dashcam_print_run_settings_gps_dirs() {
  local path label kind exists first=1 suffix
  while IFS=$'\t' read -r path label kind exists; do
    [[ -n "$path" ]] || continue
    suffix="$label"
    (( exists )) || suffix="MISSING; ${label}"
    if (( first )); then
      printf '  %-21s%s (%s)\n' "GPS / tracks dir:" "$path" "$suffix"
      first=0
    else
      printf '  %-21s%s (%s)\n' "" "$path" "$suffix"
    fi
  done < <(dashcam_gps_configured_dirs)
  if (( first )); then
    printf '  %-21s%s\n' "GPS / tracks dir:" \
      "not configured (searching ., .., ../.. only; pass --gps-dir or set [tracks-location] in video-pgm-geotag-missing-media.conf)"
  fi
}

# Print configured GPS/tracks directory line(s) with an indent and label prefix.
# Wraps the "(from …)" source note onto a continuation line when the full line exceeds terminal width.
dashcam_print_gps_dirs_lines() {
  local indent="$1" prefix="${2:-GPS / tracks dir:}"
  local path label kind exists first=1 suffix pad lead full max_w cont_indent
  pad=$(printf '%*s' "${#prefix}" "")
  max_w="$(pgm_effective_line_width)"
  if [[ "$indent" =~ ^[[:space:]]*$ ]]; then
    cont_indent="${indent}  "
  else
    cont_indent="  "
  fi
  while IFS=$'\t' read -r path label kind exists; do
    [[ -n "$path" ]] || continue
    suffix="$label"
    (( exists )) || suffix="MISSING; ${label}"
    if (( first )); then
      lead="$prefix"
      first=0
    else
      lead="$pad"
    fi
    full="${indent}${lead} ${path} (${suffix})"
    if (( ${#full} <= max_w )); then
      printf '%s\n' "$full"
    else
      printf '%s%s %s\n' "$indent" "$lead" "$path"
      printf '%s(%s)\n' "$cont_indent" "$suffix"
    fi
  done < <(dashcam_gps_configured_dirs)
  if (( first )); then
    full="${indent}${prefix} ., .., ../.. only (no --gps-dir or [tracks-location] configured)"
    if (( ${#full} <= max_w )); then
      printf '%s\n' "$full"
    else
      printf '%s%s ., .., ../.. only\n' "$indent" "$prefix"
      printf '%s(no --gps-dir or [tracks-location] configured)\n' "$cont_indent"
    fi
  fi
}

# Print the "Reading GPS logs …" status, wrapping onto 2 or 3 lines when it exceeds terminal width.
dashcam_print_reading_gps_logs() {
  local n_logs="$1" human="$2" gpx_base="$3"
  local ts max_w full line1
  ts="$(pgm_ts)"
  max_w="$(pgm_effective_line_width)"
  full="${ts} Reading GPS logs (${n_logs} file(s); ${human}) for ${gpx_base}…"
  if (( ${#full} <= max_w )); then
    printf '%s\n' "$full"
    return 0
  fi
  line1="${ts} Reading GPS logs (${n_logs} file(s); ${human})"
  if (( ${#line1} <= max_w )); then
    printf '%s\n' "$line1"
    printf '  for %s…\n' "$gpx_base"
  else
    printf '%s Reading GPS logs (%s file(s))\n' "$ts" "$n_logs"
    printf '  size: %s\n' "$human"
    printf '  for:  %s…\n' "$gpx_base"
  fi
}

# Print the unique directory/subdir locations holding the matched GPSData*.txt files.
dashcam_print_gps_log_dirs() {
  local -a logs=("$@")
  local f d n_dirs limit=6 i=0
  local -a dirs=()
  declare -A counts=()
  for f in "${logs[@]}"; do
    d="${f%/*}"
    [[ "$d" == "$f" ]] && d="."
    if [[ -z "${counts[$d]:-}" ]]; then
      dirs+=("$d")
      counts[$d]=1
    else
      counts[$d]=$(( counts[$d] + 1 ))
    fi
  done
  n_dirs=${#dirs[@]}
  (( n_dirs == 0 )) && return 0
  if (( n_dirs == 1 )); then
    echo "$(pgm_ts) GPSData*.txt dir: ${dirs[0]} (${counts[${dirs[0]}]} file(s))"
  else
    echo "$(pgm_ts) GPSData*.txt dirs (${n_dirs}):"
    for d in "${dirs[@]}"; do
      (( i++ )) || true
      if (( i > limit )); then
        printf '  … +%d more subdir(s)\n' "$(( n_dirs - limit ))"
        break
      fi
      printf '  %s (%d file(s))\n' "$d" "${counts[$d]}"
    done
  fi
}

# path, label, kind. kind is nearby, given, or conf.
dashcam_gps_place_rows() {
  local rel real seen="" i=0 path label kind exists
  local -a dirs=(. .. ../..)
  local -a labels=("" "one up" "two up")
  for rel in "${dirs[@]}"; do
    [[ -d "$rel" ]] || break
    real=$(cd -- "$rel" && pwd -P) || break
    if printf '%s\n' "$seen" | grep -Fxq -- "$real"; then
      break
    fi
    seen+=$'\n'"$real"
    printf '%s\t%s\tnearby\n' "$real" "${labels[$i]}"
    i=$(( i + 1 ))
  done
  while IFS=$'\t' read -r path label kind exists; do
    [[ -n "$path" ]] || continue
    if printf '%s\n' "$seen" | grep -Fxq -- "$path"; then
      continue
    fi
    seen+=$'\n'"$path"
    printf '%s\t%s\t%s\n' "$path" "$label" "$kind"
  done < <(dashcam_gps_configured_dirs)
}

# Every GPSData*.txt in this directory, one and two levels above, and in each
# GPS directory (that directory and everything inside it). The date in the
# file name does not decide which log is used. Points inside the journey
# window are kept when the GPX is written.
dashcam_gps_logs() {
  local path label kind f found=0
  local -a depth=()
  declare -A seen_dir=()
  while IFS=$'\t' read -r path label kind; do
    [[ -n "$path" && -d "$path" ]] || continue
    [[ -n "${seen_dir[$path]:-}" ]] && continue
    seen_dir[$path]=1
    depth=()
    if [[ "$kind" == nearby ]]; then
      depth=(-maxdepth 1)
    fi
    while IFS= read -r -d '' f; do
      printf '%s\n' "$f"
      found=1
    done < <(find "$path" "${depth[@]}" \( -type d -name '.*' -prune \) -o -type f -iname 'GPSData*.txt' -print0)
  done < <(dashcam_gps_place_rows)
  (( found )) || return 1
  return 0
}

# First GPSData*.txt in the places searched, if any.
# head stops after one name. With pipefail that closed pipe is exit 141, which
# used to print "no GPSData*.txt" whenever more than one log was found.
dashcam_gps_log_hint() {
  local log=""
  log=$(dashcam_gps_logs | head -n 1 || true)
  [[ -n "$log" ]] || return 1
  printf '%s\n' "$log"
}

# No GPS log. Quit unless the user continues, and then no GPX is written.
dashcam_warn_no_gps() {
  local path label kind
  echo
  echo "No GPSData*.txt was found. GPX files will not be created."
  echo
  echo "Looked in:"
  while IFS=$'\t' read -r path label kind; do
    [[ -n "$path" ]] || continue
    if [[ -n "$label" ]]; then
      printf '  %s  (%s)\n' "$path" "$label"
    else
      printf '  %s\n' "$path"
    fi
  done < <(dashcam_gps_place_rows)
  echo
  echo "You can name the directory that holds the GPS logs. That directory and everything inside it will be searched."
  echo
  printf '  %s --gps-dir /mnt/p/video/gps\n' "$(script_live_basename)"
  echo
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    echo "$(pgm_ts) Quit."
    return 1
  fi
  echo
  pgm_print_question "No GPS log found — quit or continue without GPX?"
  pgm_arrow_menu q \
    "q|Quit" \
    "c|Continue anyway. Merge the videos, and do not write a GPX"
  case "$REPLY" in
    q) echo "$(pgm_ts) Quit."; return 1 ;;
    c) echo "$(pgm_ts) Continue anyway. GPX files will not be created."; return 0 ;;
  esac
}

# 0 when $1 is a non-empty GPX track (at least one point).
dashcam_gpx_is_valid() {
  local gpx="$1"
  [[ -s "$gpx" ]] || return 1
  grep -q '<trkpt' -- "$gpx"
}

# 0 when the merged file is enough to treat the group as done.
# A 70mai journey also needs a valid GPX beside the MP4.
group_output_is_complete() {
  local output_file="$1"
  shift
  [[ -e "$output_file" ]] || return 1
  if group_is_dashcam "$@"; then
    dashcam_gpx_is_valid "$(dashcam_gpx_beside_output "$output_file")"
    return
  fi
  return 0
}

print_dashcam_gpx_suggestion() {
  local output_file="$1" indent="${2:-      }"
  local gpx log
  gpx=$(dashcam_gpx_beside_output "$output_file")
  if dashcam_gpx_is_valid "$gpx"; then
    printf '%sGPS: %s (present)\n' "$indent" "$gpx"
  elif [[ -e "$gpx" ]]; then
    printf '%sGPS: %s (not a valid track)\n' "$indent" "$gpx"
  elif [[ -e "$output_file" ]]; then
    printf '%sGPS: %s (missing)\n' "$indent" "$gpx"
  else
    printf '%sGPS: %s will be written beside the merged file (same name, .gpx)\n' \
      "$indent" "$gpx"
  fi
  dashcam_print_gps_dirs_lines "$indent" "GPS / tracks dir:"
  if log=$(dashcam_gps_log_hint 2>/dev/null) && [[ -n "$log" ]]; then
    printf '%sGPS log: %s\n' "$indent" "$log"
  else
    printf '%sGPS log: no GPSData*.txt in the places searched\n' "$indent"
  fi
}

# Clock fields → Unix time in the machine's local timezone on the journey's date (same DST as date -d).
# tz_corr = local epoch of a civil time minus that civil time read as UTC.
dashcam_local_epoch_tz_corr() {
  local d="${1:-20260926}" t="${2:-120000}" iso local_ep utc_ep
  iso="${d:0:4}-${d:4:2}-${d:6:2} ${t:0:2}:${t:2:2}:${t:4:2}"
  local_ep=$(date -d "$iso" +%s) || return 1
  utc_ep=$(date -u -d "$iso" +%s) || return 1
  printf '%s\n' "$(( local_ep - utc_ep ))"
}

# A hole of this many seconds between a clip's real length and the next filename
# is a short clip. A last file that is simply shorter than a minute is not.
PGM_DASHCAM_SHORT_HOLE_SEC="${PGM_DASHCAM_SHORT_HOLE_SEC:-8}"
# End→start pause of this many seconds or more: do not suggest merging 70mai clips.
PGM_DASHCAM_MAX_HOLE_SEC="${PGM_DASHCAM_MAX_HOLE_SEC:-5}"
# GPS points this far apart (UTC) start a new <trkseg> so a hole is a gap, not a line.
PGM_DASHCAM_GPX_SEG_GAP_SEC="${PGM_DASHCAM_GPX_SEG_GAP_SEC:-8}"

dashcam_hhmmss_display() {
  local t="$1"
  printf '%s:%s:%s' "${t:0:2}" "${t:2:2}" "${t:4:2}"
}

# HH:MM:SS plus whole seconds. This is where a short clip ends and the picture jumps.
dashcam_clock_plus() {
  awk -v t="$1" -v a="$2" 'BEGIN {
    n = split(t, p, ":")
    if (n != 3) { printf "%s", t; exit }
    s = p[1] * 3600 + p[2] * 60 + p[3] + a
    s = int(s) % 86400
    if (s < 0) s += 86400
    printf "%02d:%02d:%02d", int(s / 3600), int((s % 3600) / 60), s % 60
  }'
}

# One line per clip whose video is clearly shorter than the gap to the next file:
# path, basename, start HH:MM:SS, duration seconds, next HH:MM:SS, gap seconds, hole seconds.
dashcam_short_clip_rows() {
  local -a files=("$@")
  local i f next_f dur gap hole this_epoch next_epoch this_time next_time hole_min this_date
  hole_min="${PGM_DASHCAM_SHORT_HOLE_SEC:-8}"
  [[ "$hole_min" =~ ^[0-9]+$ ]] || hole_min=8
  (( ${#files[@]} >= 2 )) || return 0
  for (( i = 0; i < ${#files[@]} - 1; i++ )); do
    f="${files[$i]}"
    next_f="${files[$((i + 1))]}"
    dashcam_parse_basename "${f##*/}" || continue
    this_date=$DASHCAM_DATE
    this_time=$DASHCAM_TIME
    this_epoch=$(gopro_datetime_to_epoch "$this_date" "$this_time" 2>/dev/null) || continue
    dashcam_parse_basename "${next_f##*/}" || continue
    next_time=$DASHCAM_TIME
    next_epoch=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || continue
    gap=$(( next_epoch - this_epoch ))
    (( gap > 0 )) || continue
    dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || continue
    hole=$(awk -v g="$gap" -v d="$dur" 'BEGIN { printf "%d", int(g - d + 0.5) }')
    (( hole >= hole_min )) || continue
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$f" "${f##*/}" "$(dashcam_hhmmss_display "$this_time")" \
      "$(awk -v d="$dur" 'BEGIN { printf "%d", int(d + 0.5) }')" \
      "$(dashcam_hhmmss_display "$next_time")" "$gap" "$hole"
  done
}

dashcam_print_short_clip_notice() {
  local -a files=("$@")
  local n row f base start_disp dur_s next_disp gap hole end_disp
  local -a rows=()
  mapfile -t rows < <(dashcam_short_clip_rows "${files[@]}" || true)
  n=${#rows[@]}
  (( n )) || return 0
  echo
  if (( n == 1 )); then
    echo "  Short clip in this group. The camera recorded less than the gap to the next file."
  else
    echo "  Short clips in this group. The camera recorded less than the gap to the next file."
  fi
  echo
  for row in "${rows[@]}"; do
    IFS=$'\t' read -r f base start_disp dur_s next_disp gap hole <<< "$row"
    end_disp=$(dashcam_clock_plus "$start_disp" "$dur_s")
    printf '    %s\n' "$base"
    printf '    %s s of video, ending about %s. Next file starts %s s later (%s). About %s s was not recorded.\n' \
      "$dur_s" "$end_disp" "$gap" "$next_disp" "$hole"
    echo
  done
  IFS=$'\t' read -r f base start_disp dur_s next_disp gap hole <<< "${rows[0]}"
  end_disp=$(dashcam_clock_plus "$start_disp" "$dur_s")
  echo "  The clips will still be merged in this order. The GPX will keep only those seconds"
  echo "  for each short file, then a gap, then the next clip. The map will not draw the"
  printf '  missing stretch. Worth a look at %s in the merged file, where that clip ends.\n' "$end_disp"
}

dashcam_print_short_clip_after_gpx() {
  local -a files=("$@")
  local row f base start_disp dur_s next_disp gap hole end_disp
  local -a rows=()
  mapfile -t rows < <(dashcam_short_clip_rows "${files[@]}" || true)
  (( ${#rows[@]} )) || return 0
  for row in "${rows[@]}"; do
    IFS=$'\t' read -r f base start_disp dur_s next_disp gap hole <<< "$row"
    end_disp=$(dashcam_clock_plus "$start_disp" "$dur_s")
    echo "$(pgm_ts) Short clip: ${base}  (ends about ${end_disp}, ${dur_s} s). Check that stretch in the video and on the map."
  done
}

dashcam_note_short_clips_for_run() {
  local output_file="$1"
  shift
  local -a files=("$@")
  local row f base start_disp dur_s next_disp gap hole
  local -a rows=()
  mapfile -t rows < <(dashcam_short_clip_rows "${files[@]}" || true)
  (( ${#rows[@]} )) || return 0
  for row in "${rows[@]}"; do
    IFS=$'\t' read -r f base start_disp dur_s next_disp gap hole <<< "$row"
    PGM_SHORT_CLIP_NOTES+=("${output_file}"$'\t'"${base}"$'\t'"${start_disp}"$'\t'"${dur_s}"$'\t'"${next_disp}"$'\t'"${gap}"$'\t'"${hole}")
  done
}

dashcam_print_short_clip_run_summary() {
  local n i row out base start_disp dur_s next_disp gap hole end_disp
  local -a notes=("${PGM_SHORT_CLIP_NOTES[@]+"${PGM_SHORT_CLIP_NOTES[@]}"}")
  n=${#notes[@]}
  (( n )) || return 0
  if (( n == 1 )); then
    echo "  Short clips this run (video shorter than the gap to the next file):"
  else
    echo "  Short clips this run (video shorter than the gap to the next file):"
  fi
  for (( i = 0; i < n; i++ )); do
    row="${notes[$i]}"
    IFS=$'\t' read -r out base start_disp dur_s next_disp gap hole <<< "$row"
    end_disp=$(dashcam_clock_plus "$start_disp" "$dur_s")
    printf '    %s  %s s, next at %s\n' "$base" "$dur_s" "$next_disp"
    printf '              %s\n' "${out##*/}"
    printf '              Look around %s, where this clip ends. The GPX has a gap there on purpose.\n' "$end_disp"
  done
  echo
}

# One 70mai group as a span line for the journey table: start<TAB>end<TAB>camera
# (first clip start … last clip start plus its length).
dashcam_group_span_line() {
  local -a files=("$@")
  local f s e dur cam="" span_s="" span_e=""
  for f in "${files[@]}"; do
    dashcam_parse_basename "${f##*/}" || return 0
    cam="$DASHCAM_CAM"
    s=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || return 0
    dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur=0
    [[ -n "$dur" ]] || dur=0
    e=$(awk -v s="$s" -v d="$dur" 'BEGIN { printf "%d", s + d + 0.5 }')
    if [[ -z "$span_s" ]] || (( s < span_s )); then span_s=$s; fi
    if [[ -z "$span_e" ]] || (( e > span_e )); then span_e=$e; fi
  done
  [[ -n "$span_s" ]] || return 0
  printf '%s\t%s\t%s\n' "$span_s" "$span_e" "$cam"
}

# Fixed-width gap in days, hours, minutes, seconds (one column per unit, e.g. " 0d  1h 23m 17s").
dashcam_gap_dhms() {
  local g="$1"
  if (( g < 0 )); then g=0; fi
  printf '%2dd %2dh %2dm %2ds' $(( g / 86400 )) $(( (g % 86400) / 3600 )) $(( (g % 3600) / 60 )) $(( g % 60 ))
}

# Journey table: one row per 70mai journey. Front and back spans that overlap in time are one journey.
# $1 = name of an array of span lines (start<TAB>end<TAB>camera); $2 = title line.
dashcam_print_journey_table() {
  local -n _spans=$1
  local title="$2"
  local line s e cam k n=0 has_f has_b dur_txt gap_txt
  local -a sorted=() jS=() jE=() fS=() fE=() bS=() bE=()
  (( ${#_spans[@]} )) || return 0
  mapfile -t sorted < <(printf '%s\n' "${_spans[@]}" | sort -t $'\t' -k1,1n)
  for line in "${sorted[@]}"; do
    IFS=$'\t' read -r s e cam <<< "$line"
    if (( n == 0 || s >= jE[n-1] )); then
      jS[n]=$s; jE[n]=$e; fS[n]=-1; fE[n]=-1; bS[n]=-1; bE[n]=-1
      n=$(( n + 1 ))
    fi
    k=$(( n - 1 ))
    if (( e > jE[k] )); then jE[k]=$e; fi
    if [[ "$cam" == F ]]; then
      if (( fS[k] < 0 || s < fS[k] )); then fS[k]=$s; fi
      if (( fE[k] < 0 || e > fE[k] )); then fE[k]=$e; fi
    else
      if (( bS[k] < 0 || s < bS[k] )); then bS[k]=$s; fi
      if (( bE[k] < 0 || e > bE[k] )); then bE[k]=$e; fi
    fi
  done
  echo "  $title"
  printf '  %-19s  %-19s  %-17s  %-5s  %-5s  %s\n' \
    "Journey start" "Journey end" "Duration" "Front" "Back" "Gap to next journey"
  for (( k = 0; k < n; k++ )); do
    has_f=False; has_b=False
    if (( fS[k] >= 0 )); then has_f=True; fi
    if (( bS[k] >= 0 )); then has_b=True; fi
    if [[ "$has_f" == True && "$has_b" == True ]]; then
      dur_txt=$(dashcam_gap_dhms $(( jE[k] - jS[k] )))
    elif [[ "$has_f" == True ]]; then
      dur_txt=$(dashcam_gap_dhms $(( fE[k] - fS[k] )))
    else
      dur_txt=$(dashcam_gap_dhms $(( bE[k] - bS[k] )))
    fi
    if (( k + 1 < n )); then
      gap_txt=$(dashcam_gap_dhms $(( jS[k+1] - jE[k] )))
    else
      gap_txt="—"
    fi
    printf '  %-19s  %-19s  %-17s  %-5s  %-5s  %s\n' \
      "$(pgm_format_wall_clock "${jS[k]}")" "$(pgm_format_wall_clock "${jE[k]}")" \
      "$dur_txt" "$has_f" "$has_b" "$gap_txt"
  done
  echo
}

# Windows file for awk: one "start_epoch duration" line per clip. Duration 0 means
# the last-clip fallback (start through start+75 s).
dashcam_write_clip_windows_file() {
  local dest="$1"
  shift
  local -a files=("$@")
  local f epoch du
  : > "$dest"
  for f in "${files[@]}"; do
    dashcam_parse_basename "${f##*/}" || continue
    epoch=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || continue
    dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur="0"
    printf '%s %s\n' "$epoch" "$dur" >> "$dest"
  done
  [[ -s "$dest" ]]
}

# Write one GPX for this journey next to the merged MP4.
# Points come from GPSData*.txt. The log clock is aligned to the NO* filename
# times (the camera clock), then stored in the GPX as UTC.
# Write a GPX for one journey. first/last are YYYYMMDD and HHMMSS from the clips
# or from the merged file name. stamp_src supplies the file time.
# $7, when set, is a windows file: start_epoch duration per clip.
dashcam_write_gpx_span() {
  local output_mp4="$1" first_date="$2" first_time="$3" last_date="$4" last_time="$5" stamp_src="$6"
  local windows_file="${7:-}"
  local gpx tmp first_epoch last_epoch tz_corr nlog log_bytes=0 f human i n_logs
  local work near ts_lo ts_hi
  local -a logs=()
  gpx=$(dashcam_gpx_beside_output "$output_mp4")
  dashcam_print_gps_dirs_lines "$(pgm_ts) " "GPS / tracks dir:"
  mapfile -t logs < <(dashcam_gps_logs || true)
  if (( ${#logs[@]} == 0 )); then
    echo "$(pgm_ts) GPS: no GPSData*.txt in the places searched — did not write ${gpx##*/}"
    return 0
  fi
  dashcam_print_gps_log_dirs "${logs[@]}"
  first_epoch=$(gopro_datetime_to_epoch "$first_date" "$first_time") || return 1
  last_epoch=$(gopro_datetime_to_epoch "$last_date" "$last_time") || return 1
  tz_corr=$(dashcam_local_epoch_tz_corr "$first_date" "$first_time") || return 1
  for f in "${logs[@]}"; do
    log_bytes=$(( log_bytes + $(file_size_bytes "$f" 2>/dev/null || echo 0) ))
  done
  human=$(format_bytes_human "$log_bytes" 2>/dev/null || printf '%s B' "$log_bytes")
  n_logs=${#logs[@]}
  # ±36 h around the journey: keep only nearby history for the file-by-file pass.
  ts_lo=$(( first_epoch - 129600 ))
  ts_hi=$(( last_epoch + 129600 + 120 ))
  work=$(mktemp -d "${TMPDIR:-/tmp}/pgm_gpx_scan.XXXXXX") || return 1
  near="${work}/near.csv"
  : >"$near"
  dashcam_print_reading_gps_logs "$n_logs" "$human" "${gpx##*/}"
  i=0
  for f in "${logs[@]}"; do
    (( i++ )) || true
    pgm_progress_update "GPS logs" "$i" "$n_logs" "$f"
    awk -v ts_lo="$ts_lo" -v ts_hi="$ts_hi" '
      {
        sub(/\r$/, "")
        if ($0 !~ /^[0-9]+,A,/) next
        n = split($0, f, ",")
        ts = f[1] + 0
        if (ts < ts_lo || ts > ts_hi) next
        for (i = 5; i <= n; i++) {
          if (f[i] ~ /^(NO|EV)[0-9]{8}-[0-9]{6}-[0-9]{6}[A-Za-z]\.[Mm][Pp]4$/) {
            print $0
            next
          }
        }
      }
    ' "$f" >>"$near" || true
  done
  pgm_progress_end
  echo "$(pgm_ts) Building track for ${first_date} ${first_time} → ${last_date} ${last_time}…"
  tmp="${gpx}.tmp.$$"
  if ! nlog=$(awk -v first_epoch="$first_epoch" -v last_epoch="$last_epoch" -v tz_corr="$tz_corr" \
      -v track_name="${gpx##*/}" -v out="$tmp" \
      -v windows_file="$windows_file" \
      -v seg_gap="${PGM_DASHCAM_GPX_SEG_GAP_SEC:-8}" '
    function civil_as_utc(y, mo, d, H, M, S,    a, yy, mm, jd) {
      a = int((14 - mo) / 12)
      yy = y + 4800 - a
      mm = mo + 12 * a - 3
      jd = d + int((153 * mm + 2) / 5) + 365 * yy + int(yy / 4) - int(yy / 100) + int(yy / 400) - 32045
      return (jd - 2440588) * 86400 + H * 3600 + M * 60 + S
    }
    function abs(x) { return x < 0 ? -x : x }
    function is_leap(y) { return (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0) }
    function utc_iso(epoch,    days, sod, y, diy, mo, dim, d, H, M, S) {
      if (epoch < 0) epoch = 0
      days = int(epoch / 86400)
      sod = epoch % 86400
      H = int(sod / 3600)
      M = int((sod % 3600) / 60)
      S = sod % 60
      y = 1970
      while (1) {
        diy = is_leap(y) ? 366 : 365
        if (days < diy) break
        days -= diy
        y++
      }
      mo = 1
      while (mo <= 12) {
        if (mo == 2) dim = is_leap(y) ? 29 : 28
        else if (mo == 4 || mo == 6 || mo == 9 || mo == 11) dim = 30
        else dim = 31
        if (days < dim) break
        days -= dim
        mo++
      }
      d = days + 1
      return sprintf("%04d-%02d-%02dT%02d:%02d:%02dZ", y, mo, d, H, M, S)
    }
    # 1-based heapsort. num=1 compares numbers; otherwise the whole string.
    function sift(a, n, i, num,    l, r, best, tmp) {
      while (1) {
        l = i * 2
        r = l + 1
        best = i
        if (l <= n && (num ? (a[l] + 0) > (a[best] + 0) : a[l] > a[best])) best = l
        if (r <= n && (num ? (a[r] + 0) > (a[best] + 0) : a[r] > a[best])) best = r
        if (best == i) return
        tmp = a[i]; a[i] = a[best]; a[best] = tmp
        i = best
      }
    }
    function sort_n(a, n, num,    i, tmp) {
      if (n < 2) return
      for (i = int(n / 2); i >= 1; i--) sift(a, n, i, num)
      for (i = n; i > 1; i--) {
        tmp = a[1]; a[1] = a[i]; a[i] = tmp
        sift(a, i - 1, 1, num)
      }
    }
    BEGIN {
      # Input is already limited to ±36 h around the journey; keep the same slack for filename clocks.
      slack = 129600
      ts_lo = first_epoch - slack
      ts_hi = last_epoch + slack + 120
    }
    {
      sub(/\r$/, "")
      if ($0 !~ /^[0-9]+,A,/) next
      n = split($0, f, ",")
      ts = f[1] + 0
      if (ts < ts_lo || ts > ts_hi) next
      lat = f[3] + 0
      lon = f[4] + 0
      fn = ""
      for (i = 5; i <= n; i++) {
        if (f[i] ~ /^(NO|EV)[0-9]{8}-[0-9]{6}-[0-9]{6}[A-Za-z]\.[Mm][Pp]4$/) {
          fn = f[i]
          break
        }
      }
      if (fn == "") next
      if (ts in pts) next
      y = substr(fn, 3, 4) + 0
      mo = substr(fn, 7, 2) + 0
      d = substr(fn, 9, 2) + 0
      H = substr(fn, 12, 2) + 0
      M = substr(fn, 14, 2) + 0
      S = substr(fn, 16, 2) + 0
      file_epoch = civil_as_utc(y, mo, d, H, M, S) + tz_corr
      if (file_epoch < ts_lo || file_epoch > ts_hi) next
      delta = ts - file_epoch
      pts[ts] = lat SUBSEP lon
      deltas[++nd] = delta
      if (file_epoch >= first_epoch - 600 && file_epoch <= last_epoch + 600) {
        deltas_jour[++nd_jour] = delta
      }
    }
    END {
      if (nd < 1) {
        print "0"
        exit 0
      }
      # Prefer samples from this journey (±10 min) so a DST switch or clock jump
      # earlier in the ±36 h window cannot skew the log-clock bias.
      if (nd_jour >= 10) {
        for (i = 1; i <= nd_jour; i++) ord[i] = deltas_jour[i]
        nd_use = nd_jour
      } else {
        for (i = 1; i <= nd; i++) ord[i] = deltas[i]
        nd_use = nd
      }
      # Median of (log time − filename start). Samples sit 0–60s into a clip.
      sort_n(ord, nd_use, 1)
      mid = int((nd_use + 1) / 2)
      median = ord[mid]
      nb = 0
      for (i = 1; i <= nd_use; i++) {
        if (abs(ord[i] - median) <= 180) near[++nb] = ord[i]
      }
      if (nb < 1) {
        print "0"
        exit 0
      }
      sort_n(near, nb, 1)
      # Low end of the in-clip spread ≈ the constant log-clock bias.
      bias = near[int(nb * 0.05) + 1]
      nw = 0
      if (windows_file != "") {
        while ((getline wline < windows_file) > 0) {
          nwf = split(wline, wf, " ")
          if (nwf < 2) continue
          nw++
          wstart[nw] = wf[1] + 0
          wdur[nw] = wf[2] + 0
        }
        close(windows_file)
      }
      m = 0
      for (ts in pts) {
        keep = 0
        if (nw > 0) {
          for (w = 1; w <= nw; w++) {
            lo = wstart[w] + bias - 3
            if (wdur[w] > 0) hi = wstart[w] + wdur[w] + bias + 2
            else hi = wstart[w] + bias + 75
            if (ts + 0 >= lo && ts + 0 <= hi) { keep = 1; break }
          }
        } else {
          lo = first_epoch + bias - 3
          hi = last_epoch + bias + 75
          if (ts + 0 >= lo && ts + 0 <= hi) keep = 1
        }
        if (!keep) continue
        split(pts[ts], ll, SUBSEP)
        utc = ts - bias
        m++
        rows[m] = sprintf("%010d\t%.6f\t%.6f\t%s", utc, ll[1], ll[2], utc_iso(utc))
      }
      if (m < 1) {
        print "0"
        exit 0
      }
      sort_n(rows, m, 0)
      if (seg_gap + 0 <= 0) seg_gap = 8
      print "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" > out
      print "<gpx version=\"1.1\" creator=\"video-pgm-merge-and-make-gpx.sh\" xmlns=\"http://www.topografix.com/GPX/1/1\">" > out
      print "  <trk>" > out
      print "    <name>" track_name "</name>" > out
      print "    <trkseg>" > out
      prev_utc = -1
      for (i = 1; i <= m; i++) {
        split(rows[i], c, "\t")
        utc = c[1] + 0
        if (prev_utc >= 0 && utc - prev_utc > seg_gap) {
          print "    </trkseg>" > out
          print "    <trkseg>" > out
        }
        printf "      <trkpt lat=\"%s\" lon=\"%s\"><time>%s</time></trkpt>\n", c[2], c[3], c[4] > out
        prev_utc = utc
      }
      print "    </trkseg>" > out
      print "  </trk>" > out
      print "</gpx>" > out
      close(out)
      print m
    }
  ' "$near"); then
    rm -rf -- "$work"
    rm -f -- "$tmp"
    echo "$(pgm_ts) GPS: could not build ${gpx##*/}" >&2
    return 1
  fi
  rm -rf -- "$work"
  if [[ ! "$nlog" =~ ^[0-9]+$ ]] || (( nlog < 1 )) || [[ ! -s "$tmp" ]]; then
    rm -f -- "$tmp"
    echo "$(pgm_ts) GPS: no points in this journey — did not write ${gpx##*/}"
    return 1
  fi
  if mv -f -- "$tmp" "$gpx"; then
    local wrote_line
    wrote_line="$(pgm_ts) GPS: wrote ${nlog} points → ${gpx}"
    if (( ${#wrote_line} <= $(pgm_effective_line_width) )); then
      echo "$wrote_line"
    else
      echo "$(pgm_ts) GPS: wrote ${nlog} points"
      printf '  → %s\n' "$gpx"
    fi
    pgm_stamp_file_time "$stamp_src" "$gpx"
  else
    rm -f -- "$tmp"
    echo "$(pgm_ts) GPS: could not write ${gpx}" >&2
    return 1
  fi
}

# Clips still in the folder: each clip keeps only its measured length.
dashcam_write_gpx_for_group() {
  local output_mp4="$1"
  shift
  local -a files=("$@")
  local fd ft ld lt win rc=0
  dashcam_parse_basename "${files[0]##*/}" || return 1
  fd=$DASHCAM_DATE
  ft=$DASHCAM_TIME
  dashcam_parse_basename "${files[-1]##*/}" || return 1
  ld=$DASHCAM_DATE
  lt=$DASHCAM_TIME
  win="${output_mp4}.gpx.windows.$$"
  if dashcam_write_clip_windows_file "$win" "${files[@]}"; then
    dashcam_write_gpx_span "$output_mp4" "$fd" "$ft" "$ld" "$lt" "${files[0]}" "$win" || rc=$?
  else
    dashcam_write_gpx_span "$output_mp4" "$fd" "$ft" "$ld" "$lt" "${files[0]}" || rc=$?
  fi
  rm -f -- "$win"
  dashcam_print_short_clip_after_gpx "${files[@]}"
  dashcam_note_short_clips_for_run "$output_mp4" "${files[@]}"
  return "$rc"
}

# Merged file only: the window is the start and end written in its name.
dashcam_write_gpx_from_concat() {
  local output_mp4="$1"
  concat_parse_dashcam_output "${output_mp4##*/}" || return 1
  dashcam_write_gpx_span "$output_mp4" \
    "${CONCAT_DASH_START:0:8}" "${CONCAT_DASH_START:8:6}" \
    "${CONCAT_DASH_END:0:8}" "${CONCAT_DASH_END:8:6}" \
    "$output_mp4"
}

# Write the journey GPX once the merged MP4 is on disk.
dashcam_write_gpx_if_merged() {
  local output_file="$1"
  shift
  group_is_dashcam "$@" || return 0
  [[ -f "$output_file" ]] || return 0
  dashcam_write_gpx_for_group "$output_file" "$@" || true
}

# Resolve video-pgm-gopro-to-gpx.py (same helper video-pgm-gopro-to-gpx.sh uses).
find_video_pgm_gopro_to_gpx_py() {
  local candidate di
  if [[ -n "${VIDEO_PGM_GOPRO_TO_GPX_PY:-}" && -f "${VIDEO_PGM_GOPRO_TO_GPX_PY}" ]]; then
    printf '%s\n' "${VIDEO_PGM_GOPRO_TO_GPX_PY}"
    return 0
  fi
  if candidate=$(command -v video-pgm-gopro-to-gpx.sh 2>/dev/null); then
    dir="$(cd "$(dirname -- "$candidate")" && pwd)"
    if [[ -f "${dir}/video-pgm-gopro-to-gpx.py" ]]; then
      printf '%s\n' "${dir}/video-pgm-gopro-to-gpx.py"
      return 0
    fi
  fi
  for candidate in \
    "${SCRIPT_DIR:-}/video-pgm-gopro-to-gpx.py" \
    "$(cd "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/video-pgm-gopro-to-gpx.py" \
    "/root/bin/video-pgm-gopro-to-gpx.py" \
    "${profile_location_dir:-$HOME}/bin/video-pgm-gopro-to-gpx.py"; do
    [[ -n "$candidate" && -f "$candidate" ]] || continue
    printf '%s\n' "$candidate"
    return 0
  done
  return 1
}

# Stamp a new .gpx like video-pgm-gopro-to-gpx.sh (video times, or pre-merge choice).
pgm_stamp_gpx_beside_video() {
  local video="$1" gpx="$2"
  [[ -f "$video" && -f "$gpx" ]] || return 0
  if [[ "${PGM_PENDING_OUTPUT_TIMES_MODE:-}" == epoch \
    && "${PGM_PENDING_OUTPUT_TIMES_EPOCH:-}" =~ ^[0-9]+$ ]]; then
    pgm_set_fs_times_epoch "$gpx" "$PGM_PENDING_OUTPUT_TIMES_EPOCH" || true
    return 0
  fi
  if touch -r "$video" -- "$gpx" 2>/dev/null; then
    pgm_copy_creation "$video" "$gpx" || true
  fi
}

# Write GPX for one video via the external helper. Prints describe line on stdout when ok.
# Return 0 = wrote, 1 = no telemetry / no fix / error (message on stderr via caller).
pgm_gopro_gpx_write_video() {
  local py="$1" video="$2" out="$3"
  local partial line rc=0
  partial="${out}.partial.$$"
  rm -f -- "$partial"
  line="$(python3 "$py" write -- "$video" "$partial" 2>/dev/null)" || rc=$?
  if (( rc != 0 )) || [[ ! -f "$partial" ]]; then
    rm -f -- "$partial"
    return 1
  fi
  if ! mv -f -- "$partial" "$out"; then
    rm -f -- "$partial"
    return 1
  fi
  printf '%s\n' "$line"
  return 0
}

# Combine chapter .gpx files (from the helper) into one track beside the merge.
pgm_gopro_gpx_concat_chapter_files() {
  local out="$1" name="$2"
  shift 2
  local f tmp
  (( $# >= 1 )) || return 1
  tmp="${out}.partial.$$"
  {
    printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>'
    printf '%s\n' '<gpx version="1.1" creator="video-pgm-merge-and-make-gpx.sh" xmlns="http://www.topografix.com/GPX/1/1">'
    printf '%s\n' '  <trk>'
    printf '    <name>%s</name>\n' "$name"
    printf '%s\n' '    <trkseg>'
    for f in "$@"; do
      [[ -f "$f" ]] || continue
      # Helper writes one trkpt per line.
      grep -E '^[[:space:]]*<trkpt ' "$f" || true
    done
    printf '%s\n' '    </trkseg>'
    printf '%s\n' '  </trk>'
    printf '%s\n' '</gpx>'
  } >"$tmp"
  if ! grep -q '<trkpt ' "$tmp"; then
    rm -f -- "$tmp"
    return 1
  fi
  mv -f -- "$tmp" "$out"
}

# After a GoPro-style merge: write output.gpx using video-pgm-gopro-to-gpx.py.
# Tries the merged file first; if it has no gpmd stream, builds from the chapters.
pgm_write_gopro_gpx_if_merged() {
  local output_file="$1"
  shift
  local -a files=("$@")
  local py gpx info status line f tmpdi
  local -a chapter_gpx=()
  local n_ok=0 n_none=0 n_nogopro=0 n_err=0

  group_is_dashcam "${files[@]}" && return 0
  [[ -f "$output_file" ]] || return 0

  gpx="$(dashcam_gpx_beside_output "$output_file" 2>/dev/null || true)"
  [[ -n "$gpx" ]] || gpx="${output_file%.*}.gpx"
  if dashcam_gpx_is_valid "$gpx" 2>/dev/null; then
    echo "$(pgm_ts) GPX already present: ${gpx##*/}"
    return 0
  fi

  if ! py="$(find_video_pgm_gopro_to_gpx_py)"; then
    pgm_notice_gopro_gpx_helper_missing py
    return 0
  fi
  if ! command -v python3 >/dev/null 2>&1; then
    pgm_notice_gopro_gpx_helper_missing python3
    return 0
  fi

  echo "$(pgm_ts) Writing GoPro GPX from video telemetry (video-pgm-gopro-to-gpx.py) …"
  info="$(python3 "$py" info -- "$output_file" 2>/dev/null || true)"
  status="${info%% *}"
  case "$status" in
    ok)
      if line="$(pgm_gopro_gpx_write_video "$py" "$output_file" "$gpx")"; then
        pgm_stamp_gpx_beside_video "$output_file" "$gpx"
        pgm_log_kv "GPX" "wrote ${gpx##*/} from merged video"
        [[ -n "$line" ]] && echo "$(pgm_ts)   ${line}"
        return 0
      fi
      echo "$(pgm_ts) GPX: could not write track from the merged video."
      return 0
      ;;
    none)
      echo "$(pgm_ts) GPX: merged video has GoPro telemetry, but no GPS fix — no .gpx written."
      return 0
      ;;
    nogopro)
      echo "$(pgm_ts) GPX: merged video has no GoPro GPS stream (gpmd) — trying chapter files …"
      ;;
    *)
      echo "$(pgm_ts) GPX: could not read merged video telemetry (${info:-unknown}) — trying chapter files …"
      ;;
  esac

  tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/pgm-gopro-gpx.XXXXXX")" || {
    echo "$(pgm_ts) GPX: could not create a temp directory for chapter tracks."
    return 0
  }
  for f in "${files[@]}"; do
    [[ -f "$f" ]] || continue
    info="$(python3 "$py" info -- "$f" 2>/dev/null || true)"
    status="${info%% *}"
    case "$status" in
      ok)
        if pgm_gopro_gpx_write_video "$py" "$f" "${tmpdir}/${f##*/}.gpx" >/dev/null; then
          chapter_gpx+=( "${tmpdir}/${f##*/}.gpx" )
          (( n_ok++ )) || true
        else
          (( n_err++ )) || true
        fi
        ;;
      none) (( n_none++ )) || true ;;
      nogopro) (( n_nogopro++ )) || true ;;
      *) (( n_err++ )) || true ;;
    esac
  done

  if (( ${#chapter_gpx[@]} >= 1 )) \
    && pgm_gopro_gpx_concat_chapter_files "$gpx" "${output_file##*/}" "${chapter_gpx[@]}"; then
    pgm_stamp_gpx_beside_video "$output_file" "$gpx"
    pgm_log_kv "GPX" "wrote ${gpx##*/} from ${#chapter_gpx[@]} chapter(s) (merged file had no gpmd)"
    rm -rf -- "$tmpdir"
    return 0
  fi
  rm -rf -- "$tmpdir"

  if (( n_none > 0 && n_ok == 0 && n_nogopro == 0 )); then
    echo "$(pgm_ts) GPX: chapter files have GoPro telemetry, but no GPS fix — no .gpx written."
  elif (( n_nogopro > 0 && n_ok == 0 && n_none == 0 )); then
    echo "$(pgm_ts) GPX: no GoPro GPS telemetry in the merged file or its chapters — no .gpx written."
  else
    echo "$(pgm_ts) GPX: no usable GoPro track (ok=${n_ok} none=${n_none} nogopro=${n_nogopro} err=${n_err}) — no .gpx written."
  fi
  return 0
}

# Existing 70mai merges are named …_START_DATE_START_TIME-END_DATE_END_TIME_-_-_LABEL_FrontCam_concat.mp4
# (END = start of the last clip). A NO*/EV* clip of the same camera that starts inside that span is
# already in the merge, so it is left out of new journeys. Notes go to PGM_DASHCAM_COVERED_NOTES
# as "source_path<TAB>merge_path" so leftovers can be offered for deletion.
dashcam_filter_already_merged() {
  local -n _list=$1
  local f base epoch cam covered ms me mcam mpath m
  local d1 t1 d2 t2 cam_word
  local n=${#_list[@]}
  local -a kept=() merged=()
  PGM_DASHCAM_COVERED_NOTES=()
  (( n > 0 )) || return 0
  for f in "${_list[@]}"; do
    base="${f##*/}"
    if [[ "$base" =~ ^([0-9]{8})_([0-9]{6})-([0-9]{8})_([0-9]{6})_-_-_.*_(FrontCam|BackCam)_concat\.[mM][pP]4$ ]]; then
      d1="${BASH_REMATCH[1]}"; t1="${BASH_REMATCH[2]}"
      d2="${BASH_REMATCH[3]}"; t2="${BASH_REMATCH[4]}"
      cam_word="${BASH_REMATCH[5]}"
      ms=$(gopro_datetime_to_epoch "$d1" "$t1" 2>/dev/null) || continue
      me=$(gopro_datetime_to_epoch "$d2" "$t2" 2>/dev/null) || continue
      if [[ "$cam_word" == FrontCam ]]; then mcam=F; else mcam=B; fi
      merged+=("${ms}"$'\t'"${me}"$'\t'"${mcam}"$'\t'"${f}")
    fi
  done
  if (( ${#merged[@]} == 0 )); then
    return 0
  fi
  for f in "${_list[@]}"; do
    base="${f##*/}"
    if ! dashcam_parse_basename "$base"; then
      kept+=("$f")
      continue
    fi
    if [[ "$DASHCAM_KIND" == PIECE ]]; then
      kept+=("$f")
      continue
    fi
    cam="$DASHCAM_CAM"
    epoch=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || {
      kept+=("$f")
      continue
    }
    covered=""
    for m in "${merged[@]}"; do
      IFS=$'\t' read -r ms me mcam mpath <<< "$m"
      if [[ "$mcam" == "$cam" ]] && (( epoch >= ms && epoch <= me )); then
        covered="$mpath"
        break
      fi
    done
    if [[ -n "$covered" ]]; then
      PGM_DASHCAM_COVERED_NOTES+=("${f}"$'\t'"${covered}")
    else
      kept+=("$f")
    fi
  done
  _list=("${kept[@]}")
}

# True when a basename is a merged 70mai journey file (see dashcam_parse_basename).
dashcam_is_piece_name() {
  dashcam_parse_basename "$1" && [[ "$DASHCAM_KIND" == PIECE ]]
}

# End of a clip or merged file: start epoch plus playback length (ffprobe).
dashcam_end_epoch_of() {
  local f="$1" s="$2" d
  d=$(ffprobe_duration_seconds "$f" 2>/dev/null) || return 1
  [[ -n "$d" ]] || return 1
  awk -v s="$s" -v d="$d" 'BEGIN { printf "%d", s + d + 0.5 }'
}

# Two 70mai clips (or a merge piece + next clip) stay in one journey when the next starts
# a little before … under max_hole seconds after the previous ends. Default max_hole is 5
# (PGM_DASHCAM_MAX_HOLE_SEC): a hole of 5s or more does not chain (do not suggest merge).
dashcam_piece_chain_ok() {
  local prev_f="$1" prev_s="$2" cur_s="$3" max_hole="${4:-${PGM_DASHCAM_MAX_HOLE_SEC:-5}}" prev_e gap
  [[ -n "$prev_s" && -n "$cur_s" ]] || return 1
  [[ "$max_hole" =~ ^[0-9]+$ ]] || max_hole=5
  prev_e=$(dashcam_end_epoch_of "$prev_f" "$prev_s") || return 1
  gap=$(( cur_s - prev_e ))
  # Allow slight overlap (-5) but refuse a pause of max_hole seconds or more.
  (( gap >= -5 && gap < max_hole ))
}

# Merged journey files whose clips were deleted are still listed as orphans; skip the ones chained into a plan.
dashcam_piece_is_chained() {
  local p
  for p in "${PGM_DASHCAM_CHAINED_PIECES[@]+"${PGM_DASHCAM_CHAINED_PIECES[@]}"}"; do
    [[ "$p" == "$1" ]] && return 0
  done
  return 1
}

# After the plan: when …_concat.mp4 exists and its NO*/EV* sources are still here, offer to delete them.
# Uses PGM_DASHCAM_COVERED_NOTES (source_path<TAB>merge_path). Return 2 = quit.
dashcam_offer_delete_covered_sources() {
  local cov src merge choice
  local -a merges=() srcs=()
  local -A by_merge=() seen_merge=()
  local n_total=0

  (( ${#PGM_DASHCAM_COVERED_NOTES[@]} )) || return 0
  if (( KEEP_INPUTS_FOR_RUN )); then
    return 0
  fi

  echo "$(pgm_ts) Preparing leftover-source delete offer…"
  for cov in "${PGM_DASHCAM_COVERED_NOTES[@]}"; do
    IFS=$'\t' read -r src merge <<< "$cov"
    [[ -n "$src" && -n "$merge" ]] || continue
    [[ -f "$src" ]] || continue
    [[ -f "$merge" ]] || continue
    if [[ -z "${seen_merge[$merge]+x}" ]]; then
      seen_merge["$merge"]=1
      merges+=("$merge")
    fi
    by_merge["$merge"]+="${src}"$'\n'
    n_total=$(( n_total + 1 ))
  done
  (( n_total )) || return 0

  echo
  echo "$(pgm_ts) Leftover 70mai sources: ${n_total} file(s) still present under ${#merges[@]} existing merge(s)."
  echo "  Merged output stays; these are the original NO*/EV* chapters that were not deleted after merge."
  echo

  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    echo "$(pgm_ts) Leaving leftover sources (use interactive run to delete, or pass nothing under -y)."
    return 0
  fi

  pgm_print_question "Delete leftover 70mai source chapters under existing merges?"
  pgm_arrow_menu n \
    "y|Yes — review each merge and delete its leftover sources" \
    "n|No — keep the leftover sources" \
    "k|Never delete input files for the rest of this run" \
    "q|Quit"
  choice="$REPLY"
  case "$choice" in
    n)
      echo "$(pgm_ts) Leftover sources kept."
      return 0
      ;;
    k)
      KEEP_INPUTS_FOR_RUN=1
      echo "$(pgm_ts) Input files kept for the rest of this run."
      return 0
      ;;
    q)
      echo "$(pgm_ts) Quit."
      return 2
      ;;
    y) ;;
    *)
      echo "$(pgm_ts) Leftover sources kept."
      return 0
      ;;
  esac

  for merge in "${merges[@]}"; do
    srcs=()
    while IFS= read -r src || [[ -n "$src" ]]; do
      [[ -z "$src" ]] && continue
      [[ -f "$src" ]] || continue
      srcs+=("$src")
    done <<< "${by_merge[$merge]}"
    (( ${#srcs[@]} )) || continue
    if (( KEEP_INPUTS_FOR_RUN )); then
      echo "$(pgm_ts) Input files kept (for the rest of this run)."
      return 0
    fi
    echo
    printf '  Merge: %s\n' "${merge##*/}"
    printf '  Leftover sources (%d):\n' "${#srcs[@]}"
    for src in "${srcs[@]}"; do
      printf '      %s\n' "${src##*/}"
    done
    echo
    prompt_delete_merged_inputs already_merged "$merge" "${srcs[@]}" || {
      local rc=$?
      (( rc == 2 )) && return 2
    }
  done
  return 0
}

# Print "cam\tnext_start_epoch\thole_sec" for consecutive same-camera clips with a hole ≥ min_hole.
dashcam_list_clip_holes() {
  local min_hole="$1"
  shift
  local -a files=("$@")
  local i f nxt prev_e cur_s hole prev_seq cur_seq cam
  (( ${#files[@]} >= 2 )) || return 0
  for (( i = 0; i < ${#files[@]} - 1; i++ )); do
    f="${files[$i]}"
    nxt="${files[$((i + 1))]}"
    dashcam_parse_basename "${f##*/}" || continue
    cam="$DASHCAM_CAM"
    prev_seq=$DASHCAM_SEQ
    prev_e=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || continue
    prev_e=$(dashcam_end_epoch_of "$f" "$prev_e") || continue
    dashcam_parse_basename "${nxt##*/}" || continue
    [[ "$DASHCAM_CAM" == "$cam" ]] || continue
    cur_seq=$DASHCAM_SEQ
    (( cur_seq == prev_seq + 1 )) || continue
    cur_s=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || continue
    hole=$(( cur_s - prev_e ))
    (( hole >= min_hole )) || continue
    printf '%s\t%s\t%s\n' "$cam" "$cur_s" "$hole"
  done
}

# Fill nameref array with next-start epochs where front and back both have a hole ≥ min_hole
# within align seconds of each other.
dashcam_dual_hole_split_epochs() {
  local -n _out=$1
  local min_hole="$2" align="$3"
  shift 3
  local -a files=("$@")
  local -a f_holes=() b_holes=() line
  local cam t hole t2 hole2 ft bt
  _out=()
  (( ${#files[@]} >= 2 )) || return 0
  while IFS=$'\t' read -r cam t hole; do
    [[ -n "$cam" ]] || continue
    if [[ "$cam" == F ]]; then
      f_holes+=( "$t $hole" )
    elif [[ "$cam" == B ]]; then
      b_holes+=( "$t $hole" )
    fi
  done < <(dashcam_list_clip_holes "$min_hole" "${files[@]}")
  (( ${#f_holes[@]} > 0 && ${#b_holes[@]} > 0 )) || return 0
  for ft in "${f_holes[@]}"; do
    t=${ft%% *}
    hole=${ft#* }
    for bt in "${b_holes[@]}"; do
      t2=${bt%% *}
      hole2=${bt#* }
      if (( t >= t2 - align && t <= t2 + align )); then
        _out+=( "$t" )
        _out+=( "$t2" )
      fi
    done
  done
}

# True when cur_start is the clip that begins right after a dual front/back hole.
# Use a tight tolerance (a few seconds): dual epochs are those next-start times.
# Do not use the front/back matching window here — that wrongly split the following
# minute of clips (0 s gaps) into standalones.
dashcam_is_dual_hole_split() {
  local cur_s="$1" tol="$2"
  shift 2
  local e
  [[ -n "$cur_s" && "$cur_s" =~ ^[0-9]+$ ]] || return 1
  [[ "$tol" =~ ^[0-9]+$ ]] || tol=2
  for e in "$@"; do
    [[ "$e" =~ ^[0-9]+$ ]] || continue
    if (( cur_s >= e - tol && cur_s <= e + tol )); then
      return 0
    fi
  done
  return 1
}

# Group 70mai NO* and EV* singles into continuous journeys.
# Same camera letter, ordered by filename time (the sequence number restarts each day).
# Sequence +1 and an end→start hole under PGM_DASHCAM_MAX_HOLE_SEC (default 5) stay in one journey.
# A hole of that many seconds or more is not suggested for merge. Front and rear stay apart.
# Dual front/back holes (PGM_DASHCAM_DUAL_HOLE_SEC) also split a journey.
build_dashcam_journey_groups() {
  local -a kept=() new_groups=() keys_seen=() files=() key_files=() run=()
  local -a all_dash_files=() dual_split_epochs=()
  local -A by_key=()
  local blob f base key prev_seq prev_kind prev_epoch cur_seq cur_kind cur_epoch gap max_hole joined rf
  local dual_hole dual_align i=0 total=0

  max_hole="${PGM_DASHCAM_MAX_HOLE_SEC:-5}"
  [[ "$max_hole" =~ ^[0-9]+$ ]] || max_hole=5
  dual_hole="${PGM_DASHCAM_DUAL_HOLE_SEC:-10}"
  [[ "$dual_hole" =~ ^[0-9]+$ ]] || dual_hole=10
  dual_align="${PGM_DASHCAM_DUAL_HOLE_ALIGN_SEC:-60}"
  [[ "$dual_align" =~ ^[0-9]+$ ]] || dual_align=60

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      kept+=("$blob")
      continue
    fi
    f="${files[0]}"
    base="${f##*/}"
    if ! dashcam_parse_basename "$base"; then
      kept+=("$f")
      continue
    fi
    key="$DASHCAM_CAM"
    if [[ -z "${by_key[$key]+x}" ]]; then
      by_key["$key"]="$f"
      keys_seen+=("$key")
    else
      by_key["$key"]+=$'\n'"$f"
    fi
  done

  # Merged journey files join the same camera's clips (see dashcam_piece_chain_ok).
  for f in "${PGM_DASHCAM_PIECES[@]+"${PGM_DASHCAM_PIECES[@]}"}"; do
    dashcam_parse_basename "${f##*/}" || continue
    key="$DASHCAM_CAM"
    if [[ -z "${by_key[$key]+x}" ]]; then
      by_key["$key"]="$f"
      keys_seen+=("$key")
    else
      by_key["$key"]+=$'\n'"$f"
    fi
  done

  local -a sorted_by_key=()
  local key_idx=0
  for key in "${keys_seen[@]}"; do
    key_files=()
    mapfile -t key_files < <(
      while IFS= read -r f || [[ -n "$f" ]]; do
        [[ -z "$f" ]] && continue
        dashcam_parse_basename "${f##*/}" || continue
        printf '%s%s\t%06d\t%s\n' "$DASHCAM_DATE" "$DASHCAM_TIME" "$DASHCAM_SEQ" "$f"
      done <<< "${by_key[$key]}" | LC_ALL=C sort -t $'\t' -k1,1 -k2,2n | cut -f3-
    )
    sorted_by_key[key_idx]="$(printf '%s\n' "${key_files[@]}")"
    all_dash_files+=( "${key_files[@]}" )
    total=$(( total + ${#key_files[@]} ))
    key_idx=$(( key_idx + 1 ))
  done

  # Split only where front and back both have a large enough hole near the same time.
  dashcam_dual_hole_split_epochs dual_split_epochs "$dual_hole" "$dual_align" "${all_dash_files[@]}"
  if (( ${#dual_split_epochs[@]} > 0 )); then
    echo "$(pgm_ts) 70mai: front and back both have a ≥${dual_hole}s hole at the same stop — splitting journeys there."
  fi

  key_idx=0
  for key in "${keys_seen[@]}"; do
    key_files=()
    mapfile -t key_files <<< "${sorted_by_key[key_idx]}"
    if (( ${#key_files[@]} )) && [[ -z "${key_files[-1]}" ]]; then
      unset 'key_files[-1]'
    fi
    key_idx=$(( key_idx + 1 ))
    run=()
    prev_seq=""
    prev_kind=""
    prev_epoch=""
    for f in "${key_files[@]}"; do
      [[ -z "$f" ]] && continue
      (( i++ )) || true
      if (( total > 0 )); then
        pgm_progress_update "70mai journeys" "$i" "$total" "$f"
      fi
      dashcam_parse_basename "${f##*/}" || {
        kept+=("$f")
        continue
      }
      cur_seq=$DASHCAM_SEQ
      cur_kind=$DASHCAM_KIND
      cur_epoch=$(gopro_datetime_to_epoch "$DASHCAM_DATE" "$DASHCAM_TIME" 2>/dev/null) || cur_epoch=""
      if (( ${#run[@]} == 0 )); then
        run=( "$f" )
        prev_seq=$cur_seq
        prev_kind=$cur_kind
        prev_epoch=$cur_epoch
        continue
      fi
      gap=""
      if [[ -n "$prev_epoch" && -n "$cur_epoch" ]]; then
        gap=$(( cur_epoch - prev_epoch ))
      fi
      joined=0
      if [[ "$prev_kind" == PIECE || "$cur_kind" == PIECE ]]; then
        if dashcam_piece_chain_ok "${run[-1]}" "$prev_epoch" "$cur_epoch" "$max_hole"; then
          joined=1
        fi
      elif (( cur_seq == prev_seq + 1 )) \
        && dashcam_piece_chain_ok "${run[-1]}" "$prev_epoch" "$cur_epoch" "$max_hole"; then
        # Continuous ~1-min clips (hole ~0) and short restarts join; hole ≥ max_hole does not.
        joined=1
      fi
      # Only the first clip after a dual hole splits (tol 2 s). dual_align is for
      # matching front to back when building dual_split_epochs, not for this test.
      if (( joined )) && [[ -n "$cur_epoch" ]] \
        && dashcam_is_dual_hole_split "$cur_epoch" 2 "${dual_split_epochs[@]+"${dual_split_epochs[@]}"}"; then
        joined=0
      fi
      if (( joined )); then
        run+=( "$f" )
        prev_seq=$cur_seq
        prev_kind=$cur_kind
        prev_epoch=$cur_epoch
      else
        if (( ${#run[@]} >= 2 )); then
          new_groups+=("$(printf '%s\n' "${run[@]}")")
        else
          for rf in "${run[@]}"; do
            dashcam_is_piece_name "${rf##*/}" || kept+=("$rf")
          done
        fi
        run=( "$f" )
        prev_seq=$cur_seq
        prev_kind=$cur_kind
        prev_epoch=$cur_epoch
      fi
    done
    if (( ${#run[@]} >= 2 )); then
      new_groups+=("$(printf '%s\n' "${run[@]}")")
    elif (( ${#run[@]} == 1 )); then
      if ! dashcam_is_piece_name "${run[0]##*/}"; then
        kept+=( "${run[0]}" )
      fi
    fi
  done
  pgm_progress_end

  # Time order so a front/back pair that share a hole list next to each other in the plan.
  if (( ${#new_groups[@]} > 1 )); then
    local -a _dj_order=() _dj_sorted=()
    local _dj_i
    mapfile -t _dj_order < <(
      for _dj_i in "${!new_groups[@]}"; do
        group_files_to_array "${new_groups[$_dj_i]}" files
        f="${files[0]}"
        dashcam_parse_basename "${f##*/}" || {
          printf '99999999999999Z\t%d\n' "$_dj_i"
          continue
        }
        printf '%s%s%s\t%d\n' "$DASHCAM_DATE" "$DASHCAM_TIME" "$DASHCAM_CAM" "$_dj_i"
      done | LC_ALL=C sort -t $'\t' -k1,1 | cut -f2
    )
    for _dj_i in "${_dj_order[@]}"; do
      _dj_sorted+=( "${new_groups[$_dj_i]}" )
    done
    new_groups=( "${_dj_sorted[@]}" )
  fi

  GROUP_BLOBS=( "${kept[@]}" "${new_groups[@]}" )
  for blob in "${new_groups[@]}"; do
    group_files_to_array "$blob" files
    for rf in "${files[@]}"; do
      if dashcam_is_piece_name "${rf##*/}"; then
        PGM_DASHCAM_CHAINED_PIECES+=("$rf")
      fi
    done
  done
}

# Build merge groups: each element of GROUP_BLOBS is a newline-separated file list (sorted).
build_chapter_groups() {
  local -a sorted=("$@")
  GROUP_BLOBS=()
  local f base
  local -a rest1=() rest2=() preload=()
  local n=${#sorted[@]}

  echo "$(pgm_ts) Building chapter plan (${n} file(s))…"
  pgm_hybrid_start_cache_clear
  PGM_FFPROBE_DUR_CACHE=()
  CONTOUR_SUSPECT_BLOBS=()
  CONTOUR_SUSPECT_NOTES=()
  dashcam_filter_already_merged sorted
  n=${#sorted[@]}
  PGM_DASHCAM_PIECES=()
  PGM_DASHCAM_CHAINED_PIECES=()
  for f in "${sorted[@]}"; do
    base="${f##*/}"
    if dashcam_is_piece_name "$base"; then
      PGM_DASHCAM_PIECES+=("$f")
    fi
    if is_concat_output_basename "$base"; then
      # Contour half-merges can still chain with later Contour chapters.
      is_contour_concat_output_basename "$base" || continue
    fi
    preload+=( "$f" )
  done
  pgm_hybrid_preload_files "${preload[@]}"

  # 1) raw GoPro chapter files (GXccnnnn[_Proxy].MP4) -> key-based groups
  build_raw_gopro_groups rest1 "${sorted[@]}"
  # 2) already-renamed _part_NN chapters -> key-based groups (originals vs proxies kept apart)
  build_part_chapter_groups rest2 "${rest1[@]}"
  # 3) everything else becomes a single-file blob; letter chapters then size-splits.
  #    Contour *_Contour_concat_parts_* stay in the pool so they can chain onward.
  for f in "${rest2[@]}"; do
    base="${f##*/}"
    if is_concat_output_basename "$base"; then
      is_contour_concat_output_basename "$base" || continue
    fi
    GROUP_BLOBS+=("$f")
  done
  # 4) rename-style a/b/c chapter letters on the same timestamp (any size)
  build_letter_chapter_groups
  # 5) ~4 GB / ~12 GB size-split chapters without letter / _part_XX names
  build_size_split_groups
  # 6) Contour time-chain (bare / _NVenc_ / Contour+2 / rename labels; confident ≤12s; short↛long)
  build_contour_size_split_groups
  # 6b) Contour suspect review runs (13–45s gaps; not auto-merged)
  build_contour_suspect_groups
  # 6c) Other singles with a small start+duration gap (same Contour stop slack).
  #     70mai NO*/EV* are not eligible; step 7 groups each camera letter alone.
  #     GoPro clips are not eligible: short files stay standalone unless a chapter
  #     or size-split pass already grouped them.
  build_small_gap_groups
  # 6d) Suspect-band gaps among those remaining non-Contour singles
  build_small_gap_suspect_groups
  # 7) 70mai NO* and EV* continuous journeys (sequence +1; EV may start sooner than a minute)
  build_dashcam_journey_groups
  pgm_progress_end
  pgm_hybrid_start_media_note
  echo "$(pgm_ts) Chapter plan ready."
}

group_files_to_array() {
  local blob="$1"
  local -n _out=$2
  mapfile -t _out <<< "$blob"
  if ((${#_out[@]})) && [[ -z "${_out[-1]}" ]]; then
    unset '_out[-1]'
  fi
}

print_size_split_group_hint() {
  local cam_sample="$1"
  if [[ "$cam_sample" == *GOPRO* ]]; then
    echo "Probable size-split / letter-chapter recordings (no _part_XX; same camera + session label; ~4 GB / ~6:49 or ~12 GB chapters, or a/b/c letters on one start time; leading timestamp may differ per file):"
  else
    echo "Probable size-split / letter-chapter recordings (no _part_XX; same camera + session label; sequential ~4 GB or ~12 GB chapters, or a/b/c letters on one start time; leading timestamp may differ per file):"
  fi
}

# Fixed-width gap, e.g. " 5d  0h 47m 05s": sign column, then days / hours / minutes / seconds
# right-aligned in their own columns; leading zero units are blank. $1 = seconds, $2 = day digits.
pgm_gap_cols() {
  local s="$1" dw="${2:-1}" sign=" " d h m x
  [[ "$s" =~ ^-?[0-9]+$ ]] || return 1
  if (( s < 0 )); then
    sign="-"
    s=$(( -s ))
  fi
  d=$(( s / 86400 ))
  h=$(( (s % 86400) / 3600 ))
  m=$(( (s % 3600) / 60 ))
  x=$(( s % 60 ))
  printf '%s' "$sign"
  if (( d > 0 )); then printf '%*dd ' "$dw" "$d"; else printf '%*s' $(( dw + 2 )) ''; fi
  if (( d > 0 || h > 0 )); then printf '%2dh ' "$h"; else printf '    '; fi
  if (( d > 0 || h > 0 || m > 0 )); then
    printf '%2dm %02ds' "$m" "$x"
  else
    printf '    %2ds' "$x"
  fi
}

# Prints next_start − (this_start + this_duration) in whole seconds; returns 1 when unknown.
# Works for any file name (filename time, else media CreateDate), unlike the Contour-only helper.
pgm_clip_gap_to_next_sec() {
  local f="$1" nxt="$2" e1 e2 dur end
  e1="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || return 1
  e2="$(pgm_hybrid_start_epoch "$nxt" 2>/dev/null)" || return 1
  dur=$(ffprobe_duration_seconds "$f" 2>/dev/null) || dur=""
  [[ -n "$dur" ]] || return 1
  end=$(awk -v p="$e1" -v d="$dur" 'BEGIN { printf "%d", p + d + 0.5 }')
  printf '%d\n' $(( e2 - end ))
}

print_group_plan() {
  local -a all_mp4=("$@")
  local gidx=0 mergeable=0 size_split_groups=0 contour_groups=0 contour_suspect_groups=0 part_groups=0 raw_gopro_groups=0 dashcam_groups=0 small_gap_groups=0 standalone=0
  local -a files=()
  local f base part cam blob out_name is_ss note i
  local group_bytes=0 sz
  if (( FORCE_MERGE )); then
    if (( FORCE_MERGE_PLUS_N > 0 )); then
      echo "$(pgm_ts) Forced merge from the command line (alphabetical +${FORCE_MERGE_PLUS_N} from first file):"
    else
      echo "$(pgm_ts) Forced merge from the command line (this order):"
    fi
    echo
    echo "Join these files:"
    for f in "${all_mp4[@]}"; do
      printf '  %s\n' "${f##*/}"
    done
    echo
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} >= 2 )) || continue
      out_name=$(group_output_file "${files[@]}")
      if [[ -e "$out_name" ]]; then
        printf '  [forced] %d files → %s  (already merged)\n' "${#files[@]}" "${out_name##*/}"
      else
        printf '  [forced] %d files → %s\n' "${#files[@]}" "${out_name##*/}"
      fi
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
    return 0
  fi
  echo "$(pgm_ts) Chapter plan in $(pwd):"
  echo
  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    (( ${#files[@]} >= 2 )) || continue
    (( mergeable++ )) || true
    if group_is_raw_gopro "${files[@]}"; then
      (( raw_gopro_groups++ )) || true
    elif group_is_dashcam "${files[@]}"; then
      (( dashcam_groups++ )) || true
    elif group_is_contour_size_split "${files[@]}"; then
      (( contour_groups++ )) || true
    elif group_is_size_split "${files[@]}"; then
      (( size_split_groups++ )) || true
    elif group_is_small_gap_time_chain "${files[@]}"; then
      (( small_gap_groups++ )) || true
    else
      (( part_groups++ )) || true
    fi
  done
  if (( part_groups > 0 )); then
    echo "Merge candidates (_part_XX chapters; consecutive parts from part_01; orphan tails need chaining times):"
    gidx=0
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_raw_gopro "${files[@]}" && continue
      group_is_dashcam "${files[@]}" && continue
      group_is_contour_size_split "${files[@]}" && continue
      group_is_size_split "${files[@]}" && continue
      group_is_small_gap_time_chain "${files[@]}" && continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      if [[ -e "$out_name" ]]; then
        printf '  [group %d/%d] %d parts → %s  (already merged)\n' \
          "$gidx" "$part_groups" "${#files[@]}" "$out_name"
      else
        printf '  [group %d/%d] %d parts → %s\n' \
          "$gidx" "$part_groups" "${#files[@]}" "$out_name"
      fi
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  if (( size_split_groups > 0 )); then
    cam=""
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_size_split "${files[@]}" || continue
      cam=$(gopro_camera_from_basename "${files[0]##*/}" 2>/dev/null) || cam=
      break
    done
    print_size_split_group_hint "$cam"
    gidx=0
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_size_split "${files[@]}" || continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      local grp_desc
      grp_desc=$(gopro_middle_from_basename "${files[0]##*/}" 2>/dev/null) || grp_desc=
      grp_desc="${grp_desc//_-/ }"
      grp_desc="${grp_desc//_/ }"
      grp_desc="${grp_desc# }"
      grp_desc="${grp_desc% }"
      # Skip empty separator-only middles (e.g. -__- → "-").
      [[ "$grp_desc" =~ ^[[:space:]-]*$ ]] && grp_desc=
      if [[ -e "$out_name" ]]; then
        if [[ -n "$grp_desc" ]]; then
          printf '  [group %d/%d] %d clips (%s) → %s  (already merged)\n' \
            "$gidx" "$size_split_groups" "${#files[@]}" "$grp_desc" "$out_name"
        else
          printf '  [group %d/%d] %d clips → %s  (already merged)\n' \
            "$gidx" "$size_split_groups" "${#files[@]}" "$out_name"
        fi
      else
        if [[ -n "$grp_desc" ]]; then
          printf '  [group %d/%d] %d clips (%s) → %s\n' \
            "$gidx" "$size_split_groups" "${#files[@]}" "$grp_desc" "$out_name"
        else
          printf '  [group %d/%d] %d clips → %s\n' \
            "$gidx" "$size_split_groups" "${#files[@]}" "$out_name"
        fi
      fi
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  if (( contour_groups > 0 )); then
    echo "Merge candidates (time-chain; bare/_NVenc_/Contour+2 / rename labels; small start+duration gap ≤${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}s after chapter end; short↛long ratio ${PGM_CONTOUR_SHORT_LEAD_RATIO:-0.5}; size ignored aside from ${PGM_CONTOUR_MIN_BYTES:-10485760} B floor):"
    gidx=0
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_contour_size_split "${files[@]}" || continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      local contour_kind="time-chain" sid=""
      sid=$(contour_chain_session_id_from_basename "${files[0]##*/}" 2>/dev/null) || sid=contour
      [[ "$sid" == contour ]] || contour_kind="same-label"
      if [[ -e "$out_name" ]]; then
        printf '  [group %d/%d] %d clips (%s) → %s  (already merged)\n' \
          "$gidx" "$contour_groups" "${#files[@]}" "$contour_kind" "$out_name"
      else
        printf '  [group %d/%d] %d clips (%s) → %s\n' \
          "$gidx" "$contour_groups" "${#files[@]}" "$contour_kind" "$out_name"
      fi
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  contour_suspect_groups=${#CONTOUR_SUSPECT_BLOBS[@]}
  if (( contour_suspect_groups > 0 )); then
    echo "Gap-review candidates (gap $(( ${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12} + 1 ))–${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45}s after chapter end; default Preview joins, not auto-merged):"
    gidx=0
    for i in "${!CONTOUR_SUSPECT_BLOBS[@]}"; do
      blob="${CONTOUR_SUSPECT_BLOBS[$i]}"
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      if [[ -e "$out_name" ]]; then
        printf '  [gap review %d/%d] %d clips → %s  (already merged)\n' \
          "$gidx" "$contour_suspect_groups" "${#files[@]}" "$out_name"
      else
        printf '  [gap review %d/%d] %d clips → %s\n' \
          "$gidx" "$contour_suspect_groups" "${#files[@]}" "$out_name"
      fi
      contour_print_suspect_review "${files[@]}"
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  if (( small_gap_groups > 0 )); then
    echo "Merge candidates (small start+duration gap ≤${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12}s; other names):"
    gidx=0
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_small_gap_time_chain "${files[@]}" || continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      if [[ -e "$out_name" ]]; then
        printf '  [group %d/%d] %d clips (small gap) → %s  (already merged)\n' \
          "$gidx" "$small_gap_groups" "${#files[@]}" "$out_name"
      else
        printf '  [group %d/%d] %d clips (small gap) → %s\n' \
          "$gidx" "$small_gap_groups" "${#files[@]}" "$out_name"
      fi
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  if (( raw_gopro_groups > 0 )); then
    echo "Merge candidates (GoPro chapter files GXccnnnn — originals and proxies separately):"
    gidx=0
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_raw_gopro "${files[@]}" || continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      if [[ -e "$out_name" ]]; then
        printf '  [group %d/%d] %d chapters → %s  (already merged)\n' \
          "$gidx" "$raw_gopro_groups" "${#files[@]}" "$out_name"
      else
        printf '  [group %d/%d] %d chapters → %s\n' \
          "$gidx" "$raw_gopro_groups" "${#files[@]}" "$out_name"
      fi
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  if (( ${#PGM_DASHCAM_COVERED_NOTES[@]} )); then
    local cov cb mb
    echo "Leftover 70mai sources still present under an existing merge (suggest delete; merged file stays):"
    for cov in "${PGM_DASHCAM_COVERED_NOTES[@]}"; do
      IFS=$'\t' read -r cb mb <<< "$cov"
      printf '      %s  (in %s)\n' "${cb##*/}" "${mb##*/}"
    done
    echo
  fi
  if (( dashcam_groups > 0 )); then
    echo "Merge candidates (70mai NO* and EV* continuous journey; sequence +1, end→start hole under ${PGM_DASHCAM_MAX_HOLE_SEC:-5}s; a longer hole is not suggested):"
    gidx=0
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} < 2 )) && continue
      group_is_dashcam "${files[@]}" || continue
      (( gidx++ )) || true
      out_name=$(group_output_file "${files[@]}")
      dashcam_parse_basename "${files[0]##*/}" || true
      if [[ -e "$out_name" ]] && dashcam_gpx_is_valid "$(dashcam_gpx_beside_output "$out_name")"; then
        printf '  [group %d/%d] camera %s, %d clips → %s  (already merged)\n' \
          "$gidx" "$dashcam_groups" "$DASHCAM_CAM" "${#files[@]}" "$out_name"
      elif [[ -e "$out_name" ]]; then
        printf '  [group %d/%d] camera %s, %d clips → %s  (merged, GPX missing)\n' \
          "$gidx" "$dashcam_groups" "$DASHCAM_CAM" "${#files[@]}" "$out_name"
      else
        printf '  [group %d/%d] camera %s, %d clips → %s\n' \
          "$gidx" "$dashcam_groups" "$DASHCAM_CAM" "${#files[@]}" "$out_name"
      fi
      print_dashcam_gpx_suggestion "$out_name" '      '
      print_chapter_file_lines_aligned '      ' "${files[@]}"
      print_chapter_input_total_aligned '      ' "${#files[@]}"
      echo
    done
  fi
  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    (( ${#files[@]} < 2 )) && (( standalone++ )) || true
  done
  if (( standalone > 0 )); then
    echo "Standalone (single chapter, will not merge):"
    # Every clip in start-time order, so each standalone file can name its real next neighbour.
    local -a sa_sorted=() sa_files=()
    local sa_line sa_e sa_idx sa_next sa_gap sa_gap_txt sa_w=0
    while IFS= read -r sa_line; do
      sa_sorted+=("${sa_line#*|}")
    done < <(
      for f in "${all_mp4[@]}"; do
        [[ "${f##*/}" == *_concat* ]] && continue
        sa_e="$(pgm_hybrid_start_epoch "$f" 2>/dev/null)" || sa_e=0
        printf '%s|%s\n' "$sa_e" "$f"
      done | sort -t'|' -k1,1n -k2,2
    )
    for blob in "${GROUP_BLOBS[@]}"; do
      group_files_to_array "$blob" files
      (( ${#files[@]} >= 2 )) && continue
      sa_files+=("${files[0]}")
      base="${files[0]##*/}"
      (( ${#base} > sa_w )) && sa_w=${#base}
    done
    # Pass 1: gap text and next name per clip (so the "(next)" column can be aligned).
    local -a sa_gap_txts=() sa_next_names=() sa_gap_secs=() sa_dashcam=() sa_next_in_group=()
    local sa_gw=0 sa_dw=1 sa_abs sa_i sa_j sa_cam sa_standalone_set=$'\n'
    for f in "${sa_files[@]}"; do
      sa_standalone_set+="${f}"$'\n'
    done
    for f in "${sa_files[@]}"; do
      sa_next=""
      sa_cam=""
      # Front and back of one 70mai moment share a start time (B sorts before F).
      # The neighbour that matters is the next clip from the same camera.
      if dashcam_parse_basename "${f##*/}"; then
        sa_cam="$DASHCAM_CAM"
      fi
      sa_dashcam+=("$([[ -n "$sa_cam" ]] && echo 1 || echo 0)")
      for (( sa_idx = 0; sa_idx < ${#sa_sorted[@]}; sa_idx++ )); do
        if [[ "${sa_sorted[sa_idx]}" == "$f" ]]; then
          if [[ -n "$sa_cam" ]]; then
            for (( sa_j = sa_idx + 1; sa_j < ${#sa_sorted[@]}; sa_j++ )); do
              dashcam_parse_basename "${sa_sorted[sa_j]##*/}" || continue
              [[ "$DASHCAM_CAM" == "$sa_cam" ]] || continue
              sa_next="${sa_sorted[sa_j]}"
              break
            done
          else
            sa_next="${sa_sorted[sa_idx + 1]:-}"
          fi
          break
        fi
      done
      sa_gap=""
      if [[ -n "$sa_next" ]]; then
        sa_gap=$(pgm_clip_gap_to_next_sec "$f" "$sa_next" 2>/dev/null) || sa_gap=""
        if [[ -n "$sa_gap" ]]; then
          sa_abs=$(( sa_gap < 0 ? -sa_gap : sa_gap ))
          sa_e=$(( sa_abs / 86400 ))
          (( ${#sa_e} > sa_dw )) && sa_dw=${#sa_e}
        fi
      fi
      sa_gap_secs+=("$sa_gap")
      sa_next_names+=("${sa_next##*/}")
      if [[ -n "$sa_next" && "$sa_standalone_set" == *$'\n'"${sa_next}"$'\n'* ]]; then
        sa_next_in_group+=(0)
      elif [[ -n "$sa_next" ]]; then
        sa_next_in_group+=(1)
      else
        sa_next_in_group+=(0)
      fi
    done
    for (( sa_i = 0; sa_i < ${#sa_files[@]}; sa_i++ )); do
      if [[ -z "${sa_next_names[sa_i]}" ]]; then
        if [[ "${sa_dashcam[sa_i]}" == 1 ]]; then
          sa_gap_txt="no later same-camera clip"
        else
          sa_gap_txt="no later clip in this folder"
        fi
      elif [[ -n "${sa_gap_secs[sa_i]}" ]]; then
        sa_gap_txt="gap to next: $(pgm_gap_cols "${sa_gap_secs[sa_i]}" "$sa_dw")"
        if [[ "${sa_next_in_group[sa_i]}" == 1 ]]; then
          sa_gap_txt+=" (next is in a merge group)"
        fi
        (( ${#sa_gap_txt} > sa_gw )) && sa_gw=${#sa_gap_txt}
      else
        sa_gap_txt="gap to next: unknown"
        (( ${#sa_gap_txt} > sa_gw )) && sa_gw=${#sa_gap_txt}
      fi
      sa_gap_txts+=("$sa_gap_txt")
    done
    # Pass 2: print with file names, gap texts and "(next file)" in fixed columns.
    for (( sa_i = 0; sa_i < ${#sa_files[@]}; sa_i++ )); do
      f="${sa_files[sa_i]}"
      base="${f##*/}"
      part=$(chapter_part_from_basename "$base" 2>/dev/null) || part=
      cam=$(chapter_camera_from_basename "$base" 2>/dev/null) || cam=
      printf '      '
      [[ -n "$part" ]] && printf 'part %02d  ' "$part"
      [[ -n "$cam" ]] && printf '%s  ' "$cam"
      if [[ -n "${sa_next_names[sa_i]}" ]]; then
        printf '%-*s   %-*s  (%s)\n' "$sa_w" "$base" "$sa_gw" "${sa_gap_txts[sa_i]}" "${sa_next_names[sa_i]}"
      else
        printf '%-*s   %s\n' "$sa_w" "$base" "${sa_gap_txts[sa_i]}"
      fi
    done
    echo "      Gap (days d, hours h, minutes m, seconds s) = start of the next clip minus the end of this clip;"
    echo "      a leading - means they overlap. Time-chain/small-gap chains use ≤${PGM_CONTOUR_TIME_MAX_STOP_SEC:-12} s"
    echo "      (up to ${PGM_CONTOUR_TIME_SUSPECT_MAX_STOP_SEC:-45} s is offered for review)."
    echo "      For 70mai NO*/EV*, journeys need sequence +1 and ~50–90 s between starts (not this gap alone)."
    echo "      Panasonic HC-X1600 is offered only when the gap is within ±1 s and the earlier file is larger than 20 GB."
    echo "      GoPro clips are not merged from a small gap alone; chapter names or a ~4 GB / ~12 GB size split are required."
    echo "      If the next file is already in a merge group, this standalone is only the neighbour before that group."
    echo
  fi
  print_orphan_concat_section "${all_mp4[@]}"
  # Journey table before the summary and the GPX question: planned 70mai groups, one row per journey.
  local -a plan_spans=() plan_blobs=()
  local plan_line plan_i=0 plan_n=0
  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    (( ${#files[@]} >= 2 )) || continue
    group_is_dashcam "${files[@]}" || continue
    plan_blobs+=("$blob")
  done
  plan_n=${#plan_blobs[@]}
  if (( plan_n > 0 )); then
    echo "$(pgm_ts) Building 70mai journey table…"
  fi
  for blob in "${plan_blobs[@]}"; do
    (( plan_i++ )) || true
    group_files_to_array "$blob" files
    pgm_progress_update "Journey spans" "$plan_i" "$plan_n" "${files[0]}"
    plan_line=$(dashcam_group_span_line "${files[@]}") || continue
    [[ -n "$plan_line" ]] && plan_spans+=("$plan_line")
  done
  pgm_progress_end
  dashcam_print_journey_table plan_spans "70mai journeys in this plan (front and back that overlap in time are one journey):"
  local breakdown=""
  (( part_groups > 0 )) && breakdown+="${breakdown:+, }${part_groups} _part_XX"
  (( raw_gopro_groups > 0 )) && breakdown+="${breakdown:+, }${raw_gopro_groups} GoPro chapter"
  (( size_split_groups > 0 )) && breakdown+="${breakdown:+, }${size_split_groups} size-split"
  (( contour_groups > 0 )) && breakdown+="${breakdown:+, }${contour_groups} time-chain"
  (( contour_suspect_groups > 0 )) && breakdown+="${breakdown:+, }${contour_suspect_groups} gap review"
  (( small_gap_groups > 0 )) && breakdown+="${breakdown:+, }${small_gap_groups} small-gap"
  (( dashcam_groups > 0 )) && breakdown+="${breakdown:+, }${dashcam_groups} 70mai journey"
  if [[ -n "$breakdown" ]]; then
    echo "$(pgm_ts) Summary: ${mergeable} merge group(s) (${breakdown}), ${standalone} standalone file(s), ${PGM_ORPHAN_CONCAT_COUNT} merged output(s) without input chapters."
  else
    echo "$(pgm_ts) Summary: ${mergeable} merge group(s), ${standalone} standalone file(s), ${PGM_ORPHAN_CONCAT_COUNT} merged output(s) without input chapters."
  fi
  if (( contour_suspect_groups > 0 )); then
    echo "$(pgm_ts) Gap-review groups are listed for review (not counted in mergeable above until you choose Merge)."
  fi
  echo
}

# Strip a trailing merge-output suffix from a basename stem (no directory, no .mp4).
force_merge_strip_concat_stem() {
  local stem="$1"
  if [[ "$stem" =~ ^(.+)_concat_parts_[0-9]{2}-[0-9]{2}(_Proxy)?$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  if [[ "$stem" =~ ^(.+)_parts_[0-9]{2}-[0-9]{2}(_Proxy)?_concat$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return 0
  fi
  if [[ "$stem" == *_concat ]]; then
    printf '%s\n' "${stem%_concat}"
    return 0
  fi
  printf '%s\n' "$stem"
}

# True when path refers to the same file as one of the inputs (by basename in dir, or realpath).
pgm_path_is_among_inputs() {
  local path="$1"
  shift
  local f path_r f_r
  path_r="$(realpath -m -- "$path" 2>/dev/null || printf '%s' "$path")"
  for f in "$@"; do
    if [[ "${f##*/}" == "${path##*/}" ]]; then
      local fd pd
      fd="$(dirname -- "$f")"
      pd="$(dirname -- "$path")"
      if [[ "$fd" == "$pd" || "$fd" == . && "$pd" == . ]]; then
        return 0
      fi
    fi
    f_r="$(realpath -m -- "$f" 2>/dev/null || printf '%s' "$f")"
    [[ "$f_r" == "$path_r" ]] && return 0
  done
  return 1
}

# Build …_concat_parts_AA-BB path from inputs. Extends an existing range when some
# inputs are already concat outputs (01-02 + one chapter → 01-03). Never returns a
# path that is one of the inputs — bumps BB until unique.
# $1=dir  $2=preferred_stem (may be empty → from first input)  $3=proxy  rest=files
pgm_merge_concat_parts_output_path() {
  local dir="$1" preferred_stem="$2" proxy="$3"
  shift 3
  local -a files=("$@")
  local f base stem="" min_p="" max_p="" first last parts out path
  (( ${#files[@]} >= 1 )) || return 1

  for f in "${files[@]}"; do
    base="${f##*/}"
    if concat_parse_cam_part_range "$base"; then
      first=$CONCAT_PARSE_FIRST
      last=$CONCAT_PARSE_LAST
      parts=$(( last - first + 1 ))
      (( parts >= 1 )) || parts=1
      if [[ -z "$stem" ]]; then
        stem="${CONCAT_PARSE_STEM:-}"
        [[ -n "$stem" ]] || stem="$(force_merge_strip_concat_stem "${base%.*}")"
        [[ -n "$proxy" ]] || proxy="${CONCAT_PARSE_PROXY:-}"
        min_p=$first
        max_p=$last
      else
        if (( first == max_p + 1 )); then
          max_p=$last
        else
          max_p=$(( max_p + parts ))
        fi
        if [[ -z "$proxy" && -n "${CONCAT_PARSE_PROXY:-}" ]]; then
          proxy="$CONCAT_PARSE_PROXY"
        fi
      fi
    else
      if [[ -z "$stem" ]]; then
        if [[ -n "$preferred_stem" ]]; then
          stem="$preferred_stem"
        else
          stem="$(force_merge_strip_concat_stem "${base%.*}")"
        fi
        min_p=1
        max_p=1
      else
        max_p=$(( max_p + 1 ))
      fi
    fi
  done

  [[ -n "$stem" && -n "$min_p" && -n "$max_p" ]] || return 1
  if [[ -n "$preferred_stem" ]]; then
    stem="$preferred_stem"
  fi

  while true; do
    out=$(printf '%s_concat_parts_%02d-%02d%s.mp4' "$stem" "$min_p" "$max_p" "$proxy")
    if [[ "$dir" == . ]]; then
      path="$out"
    else
      path="${dir}/${out}"
    fi
    if pgm_path_is_among_inputs "$path" "${files[@]}"; then
      max_p=$(( max_p + 1 ))
      continue
    fi
    printf '%s\n' "$path"
    return 0
  done
}

# Forced CLI merge: keep command-line order; write next to the first file.
# Concat inputs extend the chapter range (01-02 + chapter → 01-03). All-concat
# ranges combine when contiguous (01-05 + 06-09 → 01-09). Never overwrites an input.
force_merge_group_output_file() {
  local -a files=("$@")
  local dir
  (( ${#files[@]} >= 2 )) || return 1
  dir="$(dirname -- "${files[0]}")"
  pgm_merge_concat_parts_output_path "$dir" "" "" "${files[@]}"
}

group_output_file() {
  local -a files=("$@")
  local f base stem part min_part= max_part= got_part=0 suffix_proxy=
  if (( FORCE_MERGE )); then
    force_merge_group_output_file "${files[@]}" && return 0
  fi
  if (( ${#files[@]} >= 2 )) && group_is_dashcam "${files[@]}"; then
    dashcam_resolved_output_file "${files[@]}" && return 0
  fi
  if (( ${#files[@]} >= 2 )) && { group_is_contour_size_split "${files[@]}" \
    || group_is_contour_suspect "${files[@]}"; }; then
    contour_group_output_file "${files[@]}" && return 0
  fi
  if (( ${#files[@]} >= 2 )) && group_is_small_gap_time_chain "${files[@]}"; then
    local dir sg_stem sg_base
    dir="$(dirname -- "${files[0]}")"
    sg_base="${files[0]##*/}"
    sg_stem="$(force_merge_strip_concat_stem "${sg_base%.*}")"
    pgm_merge_concat_parts_output_path "$dir" "$sg_stem" "" "${files[@]}" && return 0
  fi
  if (( ${#files[@]} >= 2 )) && group_is_size_split "${files[@]}"; then
    size_split_group_output_file "${files[@]}" && return 0
  fi
  if group_is_raw_gopro "${files[@]}"; then
    raw_gopro_group_output_file "${files[@]}" && return 0
  fi
  for f in "${files[@]}"; do
    base="${f##*/}"
    if part=$(chapter_part_from_basename "$base" 2>/dev/null); then
      got_part=1
      if [[ -z "$min_part" ]] || (( part < min_part )); then
        min_part=$part
      fi
      if [[ -z "$max_part" ]] || (( part > max_part )); then
        max_part=$part
      fi
    fi
  done
  base="${files[0]##*/}"
  stem="${base%.*}"
  if (( got_part )) && [[ "$stem" =~ ^(.*)_part_[0-9]{2}(_Proxy)?$ ]]; then
    suffix_proxy="${BASH_REMATCH[2]}"
    printf '%s_concat_parts_%02d-%02d%s.mp4\n' \
      "${BASH_REMATCH[1]}" "$min_part" "$max_part" "$suffix_proxy"
    return 0
  fi
  printf '%s_concat.mp4\n' "$stem"
}

print_merge_size_summary() {
  local output_file="$1"
  shift
  local -a files=("$@")
  local f input_total=0 out_sz=0
  for f in "${files[@]}"; do
    sz=$(file_size_bytes "$f")
    (( input_total += sz ))
  done
  echo "=== Size summary ==="
  print_merge_group_io_block "$output_file" "${files[@]}"
  if [[ -f "$output_file" ]]; then
    out_sz=$(file_size_bytes "$output_file")
    format_size_comparison_line "$input_total" "$out_sz"
  else
    echo "  $(pgm_ts) Output file missing — merge may have failed."
  fi
  echo
}

# Directory + Merged output (stays) + Input chapters (delete) listing for delete prompts.
pgm_print_delete_inputs_listing() {
  local output_file="${1:-}"
  shift
  local -a files=("$@")
  local f
  printf '  Directory: %s\n' "$(merge_inputs_dir "${output_file:-${files[0]:-}}")"
  if [[ -n "$output_file" ]]; then
    echo "  Merged output (stays):"
    printf '    %s\n' "${output_file##*/}"
  fi
  echo "  Input chapters (delete):"
  for f in "${files[@]}"; do
    printf '    %s\n' "${f##*/}"
  done
}

# $1 = after_merge|already_merged, $2 = merged output path, remaining = input chapters.
prompt_delete_merged_inputs() {
  local context="${1:-after_merge}"
  local output_file="${2:-}"
  shift 2
  local -a files=("$@")
  local f choice
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  if (( KEEP_INPUTS_FOR_RUN )); then
    echo "$(pgm_ts) Input files kept (for the rest of this run)."
    return 0
  fi
  if [[ -n "$output_file" && -e "$output_file" ]]; then
    print_merge_seam_times_summary "$output_file" "${files[@]}" || true
  fi
  if [[ "$context" == already_merged ]]; then
    pgm_print_question "Delete ${#files[@]} input chapter file(s)? (merged output will be kept)"
  else
    pgm_print_question "Delete the ${#files[@]} merged input chapter file(s)?"
  fi
  pgm_print_delete_inputs_listing "$output_file" "${files[@]}"
  echo "  Choosing yes asks once more before anything is deleted."
  echo
  pgm_print_question "Delete merged input chapter file(s)?"
  pgm_arrow_menu y \
    "y|Yes — go on to the confirmation" \
    "n|No — keep input files" \
    "k|Never delete input files for the rest of this run" \
    "q|Quit"
  choice="$REPLY"
  case "$choice" in
    y)
      prompt_confirm_delete_inputs "$output_file" "${files[@]}"
      case $? in
        0) ;;
        2) return 2 ;;
        *) return 0 ;;
      esac
      for f in "${files[@]}"; do
        if rm -f -- "$f"; then
          PGM_RUN_DELETED=$(( ${PGM_RUN_DELETED:-0} + 1 ))
          echo "$(pgm_ts) Deleted: ${f##*/}"
        else
          echo "$(pgm_ts) Could not delete: $f" >&2
        fi
      done
      return 0
      ;;
    n)
      echo "$(pgm_ts) Input files kept."
      return 0
      ;;
    k)
      KEEP_INPUTS_FOR_RUN=1
      echo "$(pgm_ts) Input files kept for the rest of this run."
      return 0
      ;;
    q)
      echo "$(pgm_ts) Quit."
      return 2
      ;;
  esac
}

# Second question before input files are removed. Default is Yes (caller already chose delete).
# $1 = merged output path, remaining = input chapters. Return 2 to quit.
prompt_confirm_delete_inputs() {
  local output_file="${1:-}"
  shift
  local -a files=("$@")
  local f choice
  echo
  pgm_print_question "Delete these ${#files[@]} input file(s)? This cannot be undone."
  pgm_print_delete_inputs_listing "$output_file" "${files[@]}"
  pgm_arrow_menu y \
    "y|Yes — delete these input files" \
    "n|No — keep input files" \
    "q|Quit"
  choice="$REPLY"
  case "$choice" in
    y) return 0 ;;
    n)
      echo "$(pgm_ts) Input files kept."
      return 1
      ;;
    q)
      echo "$(pgm_ts) Quit."
      return 2
      ;;
  esac
}

# Candidate directory for an off-disk merge: --temp-dir / PGM_MERGE_TEMP, else TMPDIR, else /tmp.
merge_temp_dir_candidate() {
  local d=""
  if [[ -n "${PGM_MERGE_TEMP:-}" ]]; then
    d="$PGM_MERGE_TEMP"
  elif [[ -n "${TMPDIR:-}" ]]; then
    d="$TMPDIR"
  else
    d=/tmp
  fi
  d="${d%/}"
  printf '%s\n' "$d"
}

# 0 when this user can create a file in $1 (a real create, not only the write bit).
merge_dir_writable() {
  local d="$1" probe
  [[ -n "$d" && -d "$d" ]] || return 1
  probe=$(mktemp "${d}/.pgm-merge-write.XXXXXX" 2>/dev/null) || return 1
  rm -f -- "$probe"
  return 0
}

# Filesystem device id (Linux stat -c, else BSD stat -f).
fs_device_id() {
  local p="$1" id
  id=$(command stat -c %d -- "$p" 2>/dev/null || command stat -f %d -- "$p" 2>/dev/null) || return 1
  [[ "$id" =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' "$id"
}

# Free bytes on the filesystem that holds $1.
fs_avail_bytes() {
  local p="$1" n
  n=$("${SCRIPT_DF_BIN:-/bin/df}" -B1 --output=avail -- "$p" 2>/dev/null | awk 'NR==2 {print $1}')
  if [[ ! "$n" =~ ^[0-9]+$ ]]; then
    n=$("${SCRIPT_DF_BIN:-/bin/df}" -P -k -- "$p" 2>/dev/null | awk 'NR==2 {printf "%.0f", $4 * 1024}')
  fi
  [[ "$n" =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' "$n"
}

# rotational flag for a /sys/block name: 0 SSD, 1 spinning, unreadable, or missing.
# Device-mapper and md devices follow their slaves. 1 wins if any slave spins.
disk_rotational_flag() {
  local name="$1" depth="${2:-0}" rota slave hdd=0 ssd=0
  name="${name##*/}"
  (( depth > 4 )) && { printf '%s\n' missing; return 0; }
  if [[ ! -d "/sys/block/${name}" ]]; then
    if [[ "$name" =~ ^(nvme[0-9]+n[0-9]+)p[0-9]+$ ]]; then
      name="${BASH_REMATCH[1]}"
    elif [[ "$name" =~ ^(mmcblk[0-9]+)p[0-9]+$ ]]; then
      name="${BASH_REMATCH[1]}"
    elif [[ "$name" =~ ^([a-z]+)[0-9]+$ ]]; then
      name="${BASH_REMATCH[1]}"
    fi
  fi
  if [[ -d "/sys/block/${name}/slaves" ]]; then
    for slave in "/sys/block/${name}/slaves"/*; do
      [[ -e "$slave" ]] || continue
      saw=1
      rota=$(disk_rotational_flag "$(basename -- "$slave")" $(( depth + 1 )))
      case "$rota" in
        1) hdd=1 ;;
        0) ssd=1 ;;
        unreadable)
          printf '%s\n' unreadable
          return 0
          ;;
      esac
    done
    if (( hdd )); then
      printf '1\n'
      return 0
    fi
    if (( ssd )); then
      printf '0\n'
      return 0
    fi
  fi
  if [[ -r "/sys/block/${name}/queue/rotational" ]]; then
    rota=$(tr -d '[:space:]' < "/sys/block/${name}/queue/rotational")
    if [[ "$rota" == 0 || "$rota" == 1 ]]; then
      printf '%s\n' "$rota"
      return 0
    fi
  elif [[ -e "/sys/block/${name}/queue/rotational" ]]; then
    printf '%s\n' unreadable
    return 0
  fi
  printf '%s\n' missing
}

# Sets SOURCE_DISK_KIND to ssd, hdd, or unknown, and SOURCE_DISK_KIND_WHY to a sentence.
refresh_source_disk_kind() {
  local src="" real="" name="" flag=""
  SOURCE_DISK_KIND=unknown
  SOURCE_DISK_KIND_WHY="Cannot tell whether the source disk is an SSD."
  src=$(findmnt -n -o SOURCE -T . 2>/dev/null || true)
  [[ -n "$src" ]] || src=$("${SCRIPT_DF_BIN:-/bin/df}" -P . 2>/dev/null | awk 'NR==2 {print $1}')
  src="${src%%\[*}"
  if [[ -z "$src" ]]; then
    SOURCE_DISK_KIND_WHY="Cannot tell whether the source disk is an SSD (mount source unknown)."
    return 0
  fi
  if [[ "$src" != /dev/* ]]; then
    SOURCE_DISK_KIND_WHY="Cannot tell whether the source disk is an SSD (${src} is not a local block device)."
    return 0
  fi
  real=$(readlink -f -- "$src" 2>/dev/null || printf '%s' "$src")
  name="${real##*/}"
  flag=$(disk_rotational_flag "$name")
  case "$flag" in
    0)
      SOURCE_DISK_KIND=ssd
      SOURCE_DISK_KIND_WHY="Source disk is an SSD."
      ;;
    1)
      SOURCE_DISK_KIND=hdd
      SOURCE_DISK_KIND_WHY="Source disk is not an SSD."
      ;;
    unreadable)
      SOURCE_DISK_KIND=unknown
      SOURCE_DISK_KIND_WHY="Cannot tell whether the source disk is an SSD (no permission to read the rotational flag)."
      ;;
    *)
      SOURCE_DISK_KIND=unknown
      SOURCE_DISK_KIND_WHY="Cannot tell whether the source disk is an SSD (no rotational flag for ${name})."
      ;;
  esac
}

# Prints a reason and returns 1 when $1 bytes will not fit in the temp dir with spare room.
# $2 is the directory to test; omitted means the configured candidate.
# Spare is 10% of the file or 1 GiB, whichever is larger. Returns 0 when the dir is usable.
merge_temp_unfit_reason() {
  local need="$1" tdir="${2:-}" dest_dev tmp_dev avail spare
  [[ "$need" =~ ^[0-9]+$ ]] && (( need > 0 )) || {
    printf '%s\n' "merge size is unknown"
    return 1
  }
  if [[ -z "$tdir" ]]; then
    tdir=$(merge_temp_dir_candidate)
  fi
  tdir="${tdir%/}"
  if [[ ! -d "$tdir" ]]; then
    printf '%s\n' "${tdir} is not a directory"
    return 1
  fi
  if ! merge_dir_writable "$tdir"; then
    printf '%s\n' "cannot create files in ${tdir}"
    return 1
  fi
  dest_dev=$(fs_device_id .) || {
    printf '%s\n' "cannot tell which disk holds the source files"
    return 1
  }
  tmp_dev=$(fs_device_id "$tdir") || {
    printf '%s\n' "cannot tell which disk holds ${tdir}"
    return 1
  }
  if [[ "$dest_dev" == "$tmp_dev" ]]; then
    printf '%s\n' "${tdir} is on the same disk as the source files"
    return 1
  fi
  avail=$(fs_avail_bytes "$tdir") || {
    printf '%s\n' "cannot read free space on ${tdir}"
    return 1
  }
  spare=$(( need / 10 ))
  (( spare < 1073741824 )) && spare=1073741824
  if (( avail < need + spare )); then
    printf '%s\n' "${tdir} has $(format_bytes_human "$avail") free; this merge needs about $(format_bytes_human $(( need + spare )))"
    return 1
  fi
  return 0
}

merge_clear_temp_work() {
  if [[ -n "${MERGE_TMP_DIR}" && -d "${MERGE_TMP_DIR}" ]]; then
    rm -rf -- "${MERGE_TMP_DIR}"
  fi
  MERGE_TMP_DIR=""
}

# Copy $1 to $2 with a progress bar, then remove $1.
merge_copy_back_with_progress() {
  local src="$1" dst="$2"
  echo "$(pgm_ts) Moving merged file back to ${dst}"
  if command -v rsync >/dev/null 2>&1; then
    if rsync --info=help >/dev/null 2>&1; then
      rsync -a --info=progress2 -- "$src" "$dst"
    else
      rsync -a --progress -- "$src" "$dst"
    fi
  elif command -v pv >/dev/null 2>&1; then
    pv -f -p -t -e -r -b -- "$src" > "$dst"
  else
    echo "$(pgm_ts) No rsync or pv — copying without a progress bar."
    cp -f -- "$src" "$dst"
  fi || return 1
  rm -f -- "$src"
  return 0
}

# Directory that holds the chapter files. A bare name uses the current directory.
merge_inputs_dir() {
  local f="${1:-}" d
  if [[ -z "$f" || "$f" != */* ]]; then
    pwd
    return 0
  fi
  d="$(dirname -- "$f")"
  (cd -- "$d" && pwd) 2>/dev/null || printf '%s\n' "$d"
}

# Create pgm-merge.XXXXXX under $1 and point MERGE_WRITE_PATH at the output name.
merge_open_temp_work() {
  local tdir="$1" final="$2" work base
  tdir="${tdir%/}"
  work=$(mktemp -d "${tdir}/pgm-merge.XXXXXX") || return 1
  base="${final##*/}"
  MERGE_TMP_DIR="$work"
  MERGE_WRITE_PATH="${work}/${base}"
  return 0
}

# Asks once how every remaining group in this run is written. Returns 2 on quit.
# MERGE_WRITE_PATH is already the final path. Yes also opens the temp work dir.
prompt_merge_all_temp_dir() {
  local sz="$1" final="$2" first="$3"
  local tdir reason avail default_key prompt_key choice alt
  tdir=$(merge_temp_dir_candidate)
  if ! reason=$(merge_temp_unfit_reason "$sz" "$tdir"); then
    echo "$(pgm_ts) Input files: $(merge_inputs_dir "$first")"
    echo "$(pgm_ts) Not using ${tdir} for these merges: ${reason}."
    echo
    pgm_print_question "Temp directory for the remaining groups?"
    pgm_arrow_menu n \
      "p|Type another temp directory" \
      "n|Write the outputs in this directory" \
      "q|Quit"
    case "$REPLY" in
      q)
        echo "$(pgm_ts) Quit."
        return 2
        ;;
      p) ;;
      n)
        MERGE_IN_PLACE_FOR_RUN=1
        echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
        return 0
        ;;
    esac
    flush_stdin
    printf '%s %s' "$(pgm_ts)" "Temp directory: "
    IFS= read -r alt || alt=""
    alt="${alt%/}"
    if [[ -z "$alt" ]]; then
      MERGE_IN_PLACE_FOR_RUN=1
      echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
      return 0
    fi
    if ! reason=$(merge_temp_unfit_reason "$sz" "$alt"); then
      echo "$(pgm_ts) Not using ${alt}: ${reason}."
      MERGE_IN_PLACE_FOR_RUN=1
      echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
      return 0
    fi
    MERGE_TEMP_FOR_RUN="$alt"
    echo "$(pgm_ts) Using ${alt} for this merge and the rest of this run."
    if ! merge_open_temp_work "$alt" "$final"; then
      echo "$(pgm_ts) Could not create a temp directory in ${alt}; writing here." >&2
      MERGE_TEMP_FOR_RUN=""
      MERGE_IN_PLACE_FOR_RUN=1
    fi
    return 0
  fi
  avail=$(fs_avail_bytes "$tdir") || {
    MERGE_IN_PLACE_FOR_RUN=1
    echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
    return 0
  }
  refresh_source_disk_kind
  echo "$(pgm_ts) Input files: $(merge_inputs_dir "$first")"
  echo "$(pgm_ts) ${SOURCE_DISK_KIND_WHY}"
  echo "$(pgm_ts) ${tdir} is on another disk ($(format_bytes_human "$avail") free)."
  echo "$(pgm_ts) This merge is about $(format_bytes_human "$sz"). Writing it there keeps reading and writing off the same disk."
  echo "$(pgm_ts) The same choice is used for every remaining group in this run."
  # Default Yes only for a confirmed spinning HDD; SSD and unknown → write here.
  echo
  pgm_print_question "Merge via ${tdir} for the remaining groups?"
  if [[ "$SOURCE_DISK_KIND" == hdd ]]; then
    default_key=y
    pgm_arrow_menu y \
      "y|Yes — merge in ${tdir}, then move each finished file back here" \
      "n|No — write the outputs in this directory" \
      "q|Quit"
  else
    default_key=n
    pgm_arrow_menu n \
      "y|Yes — merge in ${tdir}, then move each finished file back here" \
      "n|No — write the outputs in this directory" \
      "q|Quit"
  fi
  choice="$REPLY"
  case "$choice" in
    q)
      echo "$(pgm_ts) Quit."
      return 2
      ;;
    y) ;;
    n)
      MERGE_IN_PLACE_FOR_RUN=1
      echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
      return 0
      ;;
  esac
  MERGE_TEMP_FOR_RUN="$tdir"
  echo "$(pgm_ts) Using ${tdir} for this merge and the rest of this run."
  if ! merge_open_temp_work "$tdir" "$final"; then
    echo "$(pgm_ts) Could not create a temp directory in ${tdir}; writing here." >&2
    MERGE_TEMP_FOR_RUN=""
    MERGE_IN_PLACE_FOR_RUN=1
  fi
  return 0
}

# Sets MERGE_WRITE_PATH to the path mp4_merge should write.
# A single interactive merge asks per group. [m] asks once for the groups still left.
choose_merge_output_path() {
  local final="$1"
  shift
  local -a files=("$@")
  local tdir avail sz=0 n f choice work base reason="" default_key prompt_key alt
  MERGE_WRITE_PATH="$final"
  MERGE_TMP_DIR=""
  if (( MERGE_IN_PLACE_FOR_RUN )); then
    echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
    echo "$(pgm_ts) Writing in this directory (chosen for the rest of this run)."
    return 0
  fi
  for f in "${files[@]}"; do
    n=$(file_size_bytes "$f")
    sz=$(( sz + n ))
  done
  if [[ -n "$MERGE_TEMP_FOR_RUN" ]]; then
    tdir="$MERGE_TEMP_FOR_RUN"
    if ! reason=$(merge_temp_unfit_reason "$sz" "$tdir"); then
      echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
      echo "$(pgm_ts) Not using ${tdir} for this merge: ${reason}."
      echo "$(pgm_ts) Writing the output in this directory."
      return 0
    fi
    if ! merge_open_temp_work "$tdir" "$final"; then
      echo "$(pgm_ts) Could not create a temp directory in ${tdir}; writing here." >&2
      return 0
    fi
    echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
    echo "$(pgm_ts) Merging in ${tdir} (chosen for the rest of this run)."
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  if (( MERGE_ALL_REMAINING )); then
    prompt_merge_all_temp_dir "$sz" "$final" "${files[0]}"
    return $?
  fi
  tdir=$(merge_temp_dir_candidate)
  if ! reason=$(merge_temp_unfit_reason "$sz" "$tdir"); then
    echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
    echo "$(pgm_ts) Not using ${tdir} for this merge: ${reason}."
    echo
    pgm_print_question "Temp directory for this merge?"
    pgm_arrow_menu n \
      "p|Type another temp directory" \
      "n|Write the output in this directory" \
      "r|Write in this directory for the rest of this run" \
      "q|Quit"
    case "$REPLY" in
      q)
        echo "$(pgm_ts) Quit."
        return 2
        ;;
      r)
        MERGE_IN_PLACE_FOR_RUN=1
        echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
        return 0
        ;;
      p) ;;
      n)
        echo "$(pgm_ts) Writing the output in this directory."
        return 0
        ;;
    esac
    flush_stdin
    printf '%s %s' "$(pgm_ts)" "Temp directory: "
    IFS= read -r alt || alt=""
    alt="${alt%/}"
    if [[ -z "$alt" ]]; then
      echo "$(pgm_ts) Writing the output in this directory."
      return 0
    fi
    if ! reason=$(merge_temp_unfit_reason "$sz" "$alt"); then
      echo "$(pgm_ts) Not using ${alt}: ${reason}."
      echo "$(pgm_ts) Writing the output in this directory."
      return 0
    fi
    if ! merge_open_temp_work "$alt" "$final"; then
      echo "$(pgm_ts) Could not create a temp directory in ${alt}; writing here." >&2
      return 0
    fi
    return 0
  fi
  avail=$(fs_avail_bytes "$tdir") || return 0
  refresh_source_disk_kind
  echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
  echo "$(pgm_ts) ${SOURCE_DISK_KIND_WHY}"
  echo "$(pgm_ts) ${tdir} is on another disk ($(format_bytes_human "$avail") free)."
  echo "$(pgm_ts) This merge is about $(format_bytes_human "$sz"). Writing it there keeps reading and writing off the same disk."
  # Default Yes only for a confirmed spinning HDD; SSD and unknown → write here.
  echo
  pgm_print_question "Merge via ${tdir}?"
  if [[ "$SOURCE_DISK_KIND" == hdd ]]; then
    default_key=y
    pgm_arrow_menu y \
      "y|Yes — merge this file in ${tdir}, then move it back here" \
      "d|Yes — use ${tdir} for the rest of this run as well" \
      "n|No — write the output in this directory" \
      "r|No — write in this directory for the rest of this run as well" \
      "q|Quit"
  else
    default_key=n
    pgm_arrow_menu n \
      "y|Yes — merge this file in ${tdir}, then move it back here" \
      "d|Yes — use ${tdir} for the rest of this run as well" \
      "n|No — write the output in this directory" \
      "r|No — write in this directory for the rest of this run as well" \
      "q|Quit"
  fi
  choice="$REPLY"
  case "$choice" in
    q)
      echo "$(pgm_ts) Quit."
      return 2
      ;;
    d)
      MERGE_TEMP_FOR_RUN="$tdir"
      echo "$(pgm_ts) Using ${tdir} for this merge and the rest of this run."
      ;;
    r)
      MERGE_IN_PLACE_FOR_RUN=1
      echo "$(pgm_ts) Writing in this directory for this merge and the rest of this run."
      return 0
      ;;
    y) ;;
    n) return 0 ;;
  esac
  if ! merge_open_temp_work "$tdir" "$final"; then
    echo "$(pgm_ts) Could not create a temp directory in ${tdir}; writing here." >&2
    return 0
  fi
}

run_merge_group() {
  local merger="$1" redo="${2:-0}"
  shift 2
  local -a files=("$@")
  local -a concat_files=()
  local output_file rc needs_norm=0 norm_rc norm_dir=""

  needs_norm=0
  if [[ "${PGM_MERGE_GROUP_NEEDS_NORMALIZE:-0}" == 1 ]]; then
    needs_norm=1
  fi
  PGM_NORMALIZE_WORK_DIR=""

  if (( needs_norm )); then
    if ! group_prefers_ffmpeg_concat "${files[@]}"; then
      echo "$(pgm_ts) Remux+concat is only for time-chain (ffmpeg) groups." >&2
      return 1
    fi
    prompt_contour_normalize_merge "${files[@]}"
    norm_rc=$?
    if (( norm_rc == 2 )); then
      return 2
    fi
    if (( norm_rc != 0 )); then
      echo "$(pgm_ts) Skipped remux merge for this group."
      return 0
    fi
  else
    merge_group_assert_codecs "${files[@]}" || return 1
  fi

  output_file=$(group_output_file "${files[@]}")
  if [[ -e "$output_file" ]]; then
    if (( ! redo )); then
      dashcam_write_gpx_if_merged "$output_file" "${files[@]}"
      return 0
    fi
    if ! rm -f -- "$output_file"; then
      echo "$(pgm_ts) Could not remove existing output: ${output_file}" >&2
      return 1
    fi
    echo "$(pgm_ts) Removed existing output for redo merge."
  fi
  # Ask date/time before the long merge + exiftool work; apply after.
  pgm_decide_output_times "$output_file" "${files[0]}" || return $?
  local write_path choose_rc
  choose_merge_output_path "$output_file" "${files[@]}"
  choose_rc=$?
  if (( choose_rc != 0 )); then
    pgm_clear_pending_output_times
    return "$choose_rc"
  fi
  write_path="$MERGE_WRITE_PATH"
  VIDEO_MERGE_OUT_FILE="${write_path}"
  if [[ -n "$MERGE_TMP_DIR" ]]; then
    echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
    echo "$(pgm_ts) Temp dir: ${MERGE_TMP_DIR}"
    echo "$(pgm_ts) Merging ${#files[@]} chapter(s) → ${write_path}"
    echo "$(pgm_ts) Finished file will be moved back to ${output_file}"
  else
    echo "$(pgm_ts) Input files: $(merge_inputs_dir "${files[0]}")"
    echo "$(pgm_ts) Temp dir: not used, writing in this directory"
    echo "$(pgm_ts) Merging ${#files[@]} chapter(s) → ${output_file}"
  fi
  dashcam_overlap_prepare "${files[@]}"
  trap video_merge_ctrl_c INT
  pgm_processing_begin
  concat_files=("${files[@]}")
  if (( needs_norm )); then
    if ! pgm_normalize_group_for_concat concat_files "${files[@]}"; then
      pgm_processing_end
      [[ -n "${PGM_NORMALIZE_WORK_DIR:-}" ]] && rm -rf -- "${PGM_NORMALIZE_WORK_DIR}"
      PGM_NORMALIZE_WORK_DIR=""
      merge_clear_temp_work
      trap video_merge_ctrl_c INT
      VIDEO_MERGE_OUT_FILE=""
      pgm_clear_pending_output_times
      echo "$(pgm_ts) Remux failed — merge aborted." >&2
      return 1
    fi
    norm_dir="${PGM_NORMALIZE_WORK_DIR:-}"
  fi
  if group_prefers_ffmpeg_concat "${files[@]}" || (( needs_norm )) || dashcam_group_has_overlap_trim "${files[@]}"; then
    pgm_ffmpeg_concat_copy_files "$write_path" "${concat_files[@]}"
    rc=$?
  else
    if [[ "$merger" == "__ffmpeg_concat_only__" ]]; then
      echo "$(pgm_ts) This group needs mp4_merge, but only ffmpeg time-chain mode is available." >&2
      rc=1
    else
      "${merger}" "${files[@]}" --out "${write_path}"
      rc=$?
    fi
  fi
  if [[ -n "$norm_dir" ]]; then
    rm -rf -- "$norm_dir"
  fi
  PGM_NORMALIZE_WORK_DIR=""
  pgm_processing_end
  if (( rc == 0 )); then
    if [[ -n "$MERGE_TMP_DIR" ]]; then
      # Stay on video_merge_ctrl_c: Ctrl-C during the move must drop the temp
      # directory and the partial file at the final name.
      VIDEO_MERGE_OUT_FILE="$output_file"
      if ! merge_copy_back_with_progress "$write_path" "$output_file"; then
        rm -f -- "$output_file"
        trap video_merge_ctrl_c INT
        VIDEO_MERGE_OUT_FILE=""
        echo "$(pgm_ts) Merge finished, but could not copy ${write_path} to ${output_file}" >&2
        echo "$(pgm_ts) Merged file left at ${write_path}" >&2
        MERGE_TMP_DIR=""
        return 1
      fi
      rmdir -- "$MERGE_TMP_DIR" 2>/dev/null || rm -rf -- "$MERGE_TMP_DIR"
      MERGE_TMP_DIR=""
      echo "$(pgm_ts) Moved merged file to ${output_file}"
    fi
    # Keep incomplete-output cleanup through automated post-merge. Clear before
    # interactive prompts so Ctrl-C on a date/seam question does not wipe a finished merge.
    VIDEO_MERGE_OUT_FILE="$output_file"
    trap video_merge_ctrl_c INT
    echo "$(pgm_ts) Merge finished: ${output_file}"
    echo "$(pgm_ts) Post-merge still running (metadata / GPX / dates) — not finished yet."
    echo "$(pgm_ts) Ctrl-C now removes this merge output (group not finished)."
    local meta_label=""
    meta_label=$(group_merge_description_label "${files[@]}" 2>/dev/null) || meta_label=""
    echo "$(pgm_ts) Copying GPS, dates, camera tags, and title from first chapter (one exiftool rewrite) …"
    echo "$(pgm_ts)   Large files: progress tracks the growing *_exiftool_tmp beside the merge output."
    apply_merge_output_metadata "$output_file" "${files[0]}" "$meta_label" || true
    if group_is_dashcam "${files[@]}"; then
      echo "$(pgm_ts) Writing GPX beside the merge (if needed) …"
    fi
    dashcam_write_gpx_if_merged "$output_file" "${files[@]}"
    pgm_write_gopro_gpx_if_merged "$output_file" "${files[@]}"
    echo "$(pgm_ts) Embedding a GPS point in the video if missing …"
    pgm_put_gps "$output_file" "${files[0]}"
    trap video_merge_ctrl_c INT
    VIDEO_MERGE_OUT_FILE=""
    pgm_finish_pending_output_times "$output_file"
    echo
    print_merge_size_summary "$output_file" "${files[@]}"
    print_merge_boundaries_report "$output_file" "${files[@]}"
    # Size chapters while they still exist (delete prompts below remove them).
    pgm_note_processed_group "$output_file" "${files[@]}"
    prompt_seam_terminal_previews "$output_file" "${files[@]}"
    rc=$?
    if (( rc == 2 )); then
      return 2
    fi
    prompt_delete_merged_inputs after_merge "$output_file" "${files[@]}"
    rc=$?
    if (( rc == 2 )); then
      return 2
    fi
    echo "$(pgm_ts) Group finished: ${output_file}"
    # Notice a mid-run install of this script before the next group menu (30s DEBUG throttle
    # alone often delayed the [R]/[C]/[Q] prompt until Quit / teardown).
    if declare -F script_self_update_check_now >/dev/null 2>&1; then
      script_self_update_check_now
    fi
    rc=0
  else
    merge_clear_temp_work
    trap video_merge_ctrl_c INT
    VIDEO_MERGE_OUT_FILE=""
    pgm_clear_pending_output_times
    echo "$(pgm_ts) Merge failed (exit ${rc})." >&2
  fi
  return "${rc}"
}

# Parse a merge-edit spec into 0-based indices (ascending, unique).
# $1 = spec (e.g. 1-2 / 1,2 / l / drop-last); $2 = file count; $3 = nameref for indices array.
# Returns 0 on success.
pgm_parse_merge_edit_spec() {
  local spec="$1" n="$2"
  local -n _pgm_sel_idx=$3
  local token a b i tmp
  local -a raw=() parts=()
  local -A seen=()

  _pgm_sel_idx=()
  spec="${spec#"${spec%%[![:space:]]*}"}"
  spec="${spec%"${spec##*[![:space:]]}"}"
  spec="${spec,,}"
  spec="${spec// /}"
  [[ -n "$spec" ]] || return 1
  (( n >= 2 )) || return 1

  if [[ "$spec" == "l" || "$spec" == "drop-last" || "$spec" == "droplast" ]]; then
    (( n >= 3 )) || return 1
    for (( i = 0; i < n - 1; i++ )); do
      _pgm_sel_idx+=("$i")
    done
    return 0
  fi

  IFS=',' read -r -a parts <<< "$spec"
  (( ${#parts[@]} > 0 )) || return 1
  for token in "${parts[@]}"; do
    [[ -n "$token" ]] || return 1
    if [[ "$token" =~ ^([0-9]+)-([0-9]+)$ ]]; then
      a="${BASH_REMATCH[1]}"
      b="${BASH_REMATCH[2]}"
      if (( a > b )); then
        tmp=$a; a=$b; b=$tmp
      fi
      if (( a < 1 || b > n )); then
        return 1
      fi
      for (( i = a; i <= b; i++ )); do
        raw+=("$(( i - 1 ))")
      done
    elif [[ "$token" =~ ^([0-9]+)$ ]]; then
      a="${BASH_REMATCH[1]}"
      if (( a < 1 || a > n )); then
        return 1
      fi
      raw+=("$(( a - 1 ))")
    else
      return 1
    fi
  done
  (( ${#raw[@]} > 0 )) || return 1
  for i in "${raw[@]}"; do
    [[ -n "${seen[$i]:-}" ]] && continue
    seen[$i]=1
    _pgm_sel_idx+=("$i")
  done
  # Keep chapter order (ascending index), not the order typed.
  local -a sorted_idx=()
  mapfile -t sorted_idx < <(printf '%s\n' "${_pgm_sel_idx[@]}" | LC_ALL=C sort -n)
  _pgm_sel_idx=("${sorted_idx[@]}")
  (( ${#_pgm_sel_idx[@]} >= 1 )) || return 1
  return 0
}

# Narrow the chapter list for this merge suggestion (nameref $1 = files array).
# Returns 0 if the array was changed, 1 if cancelled (unchanged), 2 if quit.
prompt_merge_group_edit_files() {
  local -n _pgm_mf=$1
  local n=${#_pgm_mf[@]}
  local i j spec dropped_n kept_n keep
  local -a sel_idx=() new_files=() dropped=()

  if (( n < 3 )); then
    echo "$(pgm_ts) Edit needs at least 3 files in the suggested group."
    return 1
  fi

  echo
  echo "  Edit merge inputs — keep a subset (order stays oldest→newest)."
  echo "  Examples: 1-2   1,2   1-2,4   l (drop last file)"
  echo "  Enter or [c] cancel — keep the full suggestion. [q] quit."
  echo
  for i in "${!_pgm_mf[@]}"; do
    printf '  %2d) %s\n' "$(( i + 1 ))" "$(chapter_file_summary_line "${_pgm_mf[$i]}")"
  done
  echo
  flush_stdin
  printf '%s %s' "$(pgm_ts)" "Keep which files? "
  IFS= read -r spec || spec=""
  spec="${spec#"${spec%%[![:space:]]*}"}"
  spec="${spec%"${spec##*[![:space:]]}"}"
  if [[ -z "$spec" || "${spec,,}" == "c" || "${spec,,}" == "cancel" ]]; then
    echo "$(pgm_ts) Edit cancelled — full group unchanged."
    return 1
  fi
  if [[ "${spec,,}" == "q" || "${spec,,}" == "quit" ]]; then
    return 2
  fi
  if ! pgm_parse_merge_edit_spec "$spec" "$n" sel_idx; then
    echo "$(pgm_ts) I do not understand \"${spec}\". Use e.g. 1-2, 1,2, or l."
    return 1
  fi
  if (( ${#sel_idx[@]} < 2 )); then
    echo "$(pgm_ts) Need at least 2 files to merge. Leaving the full group unchanged."
    return 1
  fi
  if (( ${#sel_idx[@]} == n )); then
    echo "$(pgm_ts) That keeps every file — nothing to edit."
    return 1
  fi

  new_files=()
  dropped=()
  for i in "${!_pgm_mf[@]}"; do
    keep=0
    for j in "${sel_idx[@]}"; do
      if (( i == j )); then
        keep=1
        break
      fi
    done
    if (( keep )); then
      new_files+=("${_pgm_mf[$i]}")
    else
      dropped+=("${_pgm_mf[$i]##*/}")
    fi
  done
  kept_n=${#new_files[@]}
  dropped_n=${#dropped[@]}
  _pgm_mf=("${new_files[@]}")
  pgm_log_kv "Edited group" "${n} → ${kept_n} files (dropped: ${dropped[*]})"
  echo "$(pgm_ts) Will merge ${kept_n} file(s); left out ${dropped_n}: ${dropped[*]}"
  return 0
}

# Sets REPLY to: merge | redo | skip | skip_all | merge_all | delete_inputs | write_gpx | preview_seams | preview_joins | edit | quit
# $3 = expected output file (may already exist). Remaining args are the chapter files.
# A 70mai group is "already merged" only when the MP4 and a valid GPX are both there.
prompt_merge_group_action() {
  local group_num="$1" group_total="$2" output_file="${3:-}"
  shift 3
  local -a files=("$@")
  local output_exists=0 gpx_ok=1 can_gpx=0 complete=0 choice gps_log="" short_n=0
  local contour_suspect=0 suspect_note=""
  local -a short_rows=()
  REPLY=skip
  if [[ "${PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT:-0}" == 1 ]]; then
    contour_suspect=1
    suspect_note="${PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE:-review gap}"
  elif group_is_contour_suspect "${files[@]}" 2>/dev/null; then
    contour_suspect=1
    suspect_note=$(contour_suspect_gap_note "${files[@]}" 2>/dev/null) || suspect_note="review gap"
  fi
  if group_is_dashcam "${files[@]}"; then
    mapfile -t short_rows < <(dashcam_short_clip_rows "${files[@]}" || true)
    short_n=${#short_rows[@]}
  fi
  if [[ -n "$output_file" && -e "$output_file" ]]; then
    output_exists=1
  fi
  if (( output_exists )) && group_is_dashcam "${files[@]}"; then
    if dashcam_gpx_is_valid "$(dashcam_gpx_beside_output "$output_file")"; then
      gpx_ok=1
    else
      gpx_ok=0
      gps_log=$(dashcam_gps_log_hint 2>/dev/null || true)
      [[ -n "$gps_log" ]] && can_gpx=1
    fi
  fi
  if group_output_is_complete "$output_file" "${files[@]}"; then
    complete=1
  fi
  if (( DO_YES )); then
    if (( contour_suspect )) && (( ! complete )) && (( ! output_exists )); then
      echo "$(pgm_ts) Gap-review group — skipping under -y (review manually): ${suspect_note}"
      REPLY=skip
      return 0
    fi
    if (( complete )); then
      echo "$(pgm_ts) Output already exists, skipping: ${output_file}"
      REPLY=skip
    elif (( output_exists && can_gpx )); then
      (( short_n )) && echo "$(pgm_ts) Short clip in this group. Creating the GPX with a gap there."
      REPLY=write_gpx
    elif (( output_exists )); then
      echo "$(pgm_ts) Output already exists, skipping: ${output_file}"
      REPLY=skip
    else
      (( short_n )) && echo "$(pgm_ts) Short clip in this group. Merging anyway."
      REPLY=merge
    fi
    return 0
  fi
  if (( MERGE_ALL_REMAINING )); then
    if (( contour_suspect )) && (( ! complete )) && (( ! output_exists )); then
      echo "$(pgm_ts) Gap-review group — not included in merge-all (review): ${suspect_note}"
      REPLY=skip
      return 0
    fi
    if (( complete )); then
      REPLY=skip
    elif (( output_exists && can_gpx )); then
      (( short_n )) && echo "$(pgm_ts) Short clip in this group. Creating the GPX with a gap there."
      REPLY=write_gpx
    elif (( output_exists )); then
      REPLY=skip
    else
      (( short_n )) && echo "$(pgm_ts) Short clip in this group. Merging anyway."
      REPLY=merge
    fi
    return 0
  fi
  if (( SKIP_ALL_REMAINING )); then
    REPLY=skip
    return 0
  fi
  if (( SKIP_MERGED_PROMPTS && complete )); then
    echo "$(pgm_ts) Already merged — not asking again this run: ${output_file##*/}"
    REPLY=skip
    return 0
  fi
  if (( ! script_is_run_interactively )); then
    if (( output_exists )); then
      echo "$(pgm_ts) Output already exists, skipping: ${output_file}"
    else
      echo "$(pgm_ts) Non-interactive: skipping group ${group_num} (use -y to merge all)."
    fi
    REPLY=skip
    return 0
  fi
  if (( complete )); then
    echo
    pgm_print_question "Already merged — group ${group_num}/${group_total}"
    pgm_arrow_menu n \
      "n|Skip — keep output and input files" \
      "a|Already merged — don't ask again this run" \
      "r|Redo merge — replace output file" \
      "p|Preview merge seams in terminal" \
      "d|Delete input chapter files — keep merged output; you confirm before delete" \
      "q|Quit"
    choice="${REPLY,,}"
    case "$choice" in
      n)  REPLY=skip; pgm_log_kv "Action" "Keeping existing output and inputs."; return 0 ;;
      a)
        SKIP_MERGED_PROMPTS=1
        echo "$(pgm_ts) Already-merged groups will not be asked about again this run."
        REPLY=skip
        pgm_log_kv "Action" "Keeping existing output and inputs."
        return 0
        ;;
      r)  REPLY=redo; return 0 ;;
      p)  REPLY=preview_seams; return 0 ;;
      d)  REPLY=delete_inputs; return 0 ;;
      q)  REPLY=quit; return 0 ;;
    esac
  elif (( output_exists && can_gpx )); then
    echo
    if (( short_n )); then
      pgm_print_question "Short clip in this group. Generate the GPX anyway?"
    else
      pgm_print_question "No GPX beside the merged file — group ${group_num}/${group_total}"
    fi
    pgm_arrow_menu y \
      "y|Generate the GPX beside the merged file" \
      "n|Skip — leave the merged file without a GPX" \
      "r|Redo merge — replace output file" \
      "p|Preview merge seams in terminal" \
      "d|Delete input chapter files — keep merged output; you confirm before delete" \
      "a|Skip all remaining groups" \
      "q|Quit"
    choice="${REPLY,,}"
    case "$choice" in
      y)  REPLY=write_gpx; return 0 ;;
      n)  REPLY=skip; pgm_log_kv "Action" "Leaving the merged file without a GPX."; return 0 ;;
      r)  REPLY=redo; return 0 ;;
      p)  REPLY=preview_seams; return 0 ;;
      d)  REPLY=delete_inputs; return 0 ;;
      a)  REPLY=skip_all; return 0 ;;
      q)  REPLY=quit; return 0 ;;
    esac
  elif (( output_exists )); then
    if (( ! gpx_ok )); then
      echo "$(pgm_ts) Merged file is here, but the GPX is missing and there is no GPSData*.txt to build it."
    fi
    echo
    pgm_print_question "Already merged — group ${group_num}/${group_total}"
    pgm_arrow_menu n \
      "n|Skip — keep output and input files" \
      "a|Already merged — don't ask again this run" \
      "r|Redo merge — replace output file" \
      "p|Preview merge seams in terminal" \
      "d|Delete input chapter files — keep merged output; you confirm before delete" \
      "q|Quit"
    choice="${REPLY,,}"
    case "$choice" in
      n)  REPLY=skip; pgm_log_kv "Action" "Keeping existing output and inputs."; return 0 ;;
      a)
        SKIP_MERGED_PROMPTS=1
        echo "$(pgm_ts) Already-merged groups will not be asked about again this run."
        REPLY=skip
        pgm_log_kv "Action" "Keeping existing output and inputs."
        return 0
        ;;
      r)  REPLY=redo; return 0 ;;
      p)  REPLY=preview_seams; return 0 ;;
      d)  REPLY=delete_inputs; return 0 ;;
      q)  REPLY=quit; return 0 ;;
    esac
  else
    if (( contour_suspect )); then
      local -a suspect_menu=()
      echo "$(pgm_ts) Gap review (${suspect_note}). Not a confident chapter chain."
      if [[ "${PGM_MERGE_GROUP_NEEDS_NORMALIZE:-0}" == 1 ]]; then
        echo "$(pgm_ts) Also: audio/time_base differ — preview joins before remuxing."
      fi
      # Preview joins first (default until previewed); after a preview, default to merge/remux.
      local join_hint="last ${PGM_JOIN_PREVIEW_BEFORE:-2}s + first ${PGM_JOIN_PREVIEW_AFTER:-2}s"
      if (( ${#files[@]} >= 3 )); then
        join_hint="all or select, ${join_hint}"
      fi
      suspect_menu=(
        "1|Preview joins first (recommended) — ${join_hint}"
      )
      if [[ "${PGM_MERGE_GROUP_NEEDS_NORMALIZE:-0}" == 1 ]]; then
        suspect_menu+=( "m|Remux (video copy + AAC) then merge this gap-review group" )
      else
        suspect_menu+=( "m|Merge this gap-review group" )
      fi
      suspect_menu+=( "n|Skip — leave separate" )
      if (( ${#files[@]} >= 3 )); then
        suspect_menu+=( "e|Edit inputs — choose which files to merge (e.g. 1-2)" )
      fi
      suspect_menu+=( "a|Skip all remaining groups" "q|Quit" )
      local suspect_def=1
      while true; do
        suspect_def=1
        if [[ "${PGM_MERGE_GROUP_JOIN_PREVIEWED:-0}" == 1 ]]; then
          suspect_def=m
        fi
        echo
        pgm_print_question "Gap review — group ${group_num}/${group_total}"
        pgm_arrow_menu "$suspect_def" "${suspect_menu[@]}"
        choice="${REPLY,,}"
        case "$choice" in
          n)  REPLY=skip; return 0 ;;
          1)  REPLY=preview_joins; return 0 ;;
          m)  REPLY=merge; return 0 ;;
          e)  REPLY=edit; return 0 ;;
          a)  REPLY=skip_all; return 0 ;;
          q)  REPLY=quit; return 0 ;;
          *)
            echo "$(pgm_ts) Unknown choice: ${REPLY:-}. Choose from the list."
            ;;
        esac
      done
    fi
    local needs_norm=0 merge_def=1
    local -a merge_menu=()
    [[ "${PGM_MERGE_GROUP_NEEDS_NORMALIZE:-0}" == 1 ]] && needs_norm=1
    # Preview joins first (default until previewed); after a preview, default to merge/remux.
    local join_hint="last ${PGM_JOIN_PREVIEW_BEFORE:-2}s + first ${PGM_JOIN_PREVIEW_AFTER:-2}s"
    if (( ${#files[@]} >= 3 )); then
      join_hint="all or select, ${join_hint}"
    fi
    if (( needs_norm )); then
      echo "$(pgm_ts) Remux candidate — preview joins before rewriting chapters."
      merge_menu=(
        "1|Preview joins first (recommended) — ${join_hint}"
        "y|Remux (video copy + AAC, unify time_base) then merge"
      )
    else
      merge_menu=(
        "1|Preview joins first (recommended) — ${join_hint} of next"
        "y|Merge this group"
      )
    fi
    merge_menu+=( "n|Skip this group" )
    if (( ${#files[@]} >= 3 )); then
      merge_menu+=( "e|Edit inputs — choose which files to merge (e.g. 1-2)" )
    fi
    merge_menu+=(
      "a|Skip all remaining groups"
      "m|Merge all remaining groups (asks output date/time for each first)"
      "q|Quit"
    )
    if [[ "${PGM_MERGE_GROUP_JOIN_PREVIEWED:-0}" == 1 ]]; then
      merge_def=y
    else
      merge_def=1
    fi
    echo
    if (( short_n )); then
      pgm_print_question "Short clip in this group. Merge anyway?"
    else
      pgm_print_question "Choice for group ${group_num}/${group_total}"
    fi
    pgm_arrow_menu "$merge_def" "${merge_menu[@]}"
    choice="${REPLY,,}"
    case "$choice" in
      y)  REPLY=merge; return 0 ;;
      n)  REPLY=skip; return 0 ;;
      1)  REPLY=preview_joins; return 0 ;;
      e)  REPLY=edit; return 0 ;;
      a)  REPLY=skip_all; return 0 ;;
      m)  REPLY=merge_all; return 0 ;;
      q)  REPLY=quit; return 0 ;;
    esac
  fi
}

# Recording-time sort key: filename YYYYMMDD_HHMMSS when present, else filesystem mtime.
# Tie-break: chapter letter, numeric part / raw chapter, then basename (oldest first).
file_age_sort_key() {
  local f="$1" base parse_base date="" time="" letter="_" part=0 p epoch stamp
  base="${f##*/}"
  if gopro_timestamp_cam_from_basename "$base"; then
    date="$GOPRO_TS_DATE"
    time="$GOPRO_TS_TIME"
    [[ -n "${GOPRO_TS_LETTER}" ]] && letter="${GOPRO_TS_LETTER,,}"
  elif part_chapter_parse "$base"; then
    parse_base="$(part_chapter_gopro_parse_base "$base" 2>/dev/null || true)"
    if [[ -n "$parse_base" ]] && gopro_timestamp_cam_from_basename "$parse_base"; then
      date="$GOPRO_TS_DATE"
      time="$GOPRO_TS_TIME"
      [[ -n "${GOPRO_TS_LETTER}" ]] && letter="${GOPRO_TS_LETTER,,}"
    fi
  elif dashcam_parse_basename "$base"; then
    date="$DASHCAM_DATE"
    time="$DASHCAM_TIME"
    part="$DASHCAM_SEQ"
  fi
  if [[ -z "$date" || -z "$time" ]]; then
    epoch="$(stat -c %Y -- "$f" 2>/dev/null || stat -f %m -- "$f" 2>/dev/null || printf '0')"
    stamp="$(date -d "@${epoch}" +%Y%m%d_%H%M%S 2>/dev/null \
      || date -r "${epoch}" +%Y%m%d_%H%M%S 2>/dev/null \
      || printf '00000000_000000')"
    date="${stamp%%_*}"
    time="${stamp##*_}"
    letter="_"
  fi
  if p="$(chapter_part_from_basename "$base" 2>/dev/null)"; then
    part="$p"
  elif gopro_raw_chapter_parse "$base"; then
    part=$((10#$RAW_GP_CHAPTER))
  fi
  printf '%s_%s_%s_%06d_%s\n' "$date" "$time" "$letter" "$part" "$base"
}

# Rewrite _out as paths from oldest to newest.
sort_paths_oldest_to_newest() {
  local -n _out=$1
  shift
  local -a files=("$@")
  local f
  if (( ${#files[@]} < 2 )); then
    _out=("${files[@]}")
    return 0
  fi
  mapfile -t _out < <(
    for f in "${files[@]}"; do
      printf '%s\t%s\n' "$(file_age_sort_key "$f")" "$f"
    done | LC_ALL=C sort -t $'\t' -k1,1 | cut -f2-
  )
}

# Each blob's files oldest→newest, then blobs by their oldest file.
# Chapter plan and merge prompts both use this order.
sort_group_blobs_oldest_to_newest() {
  local -a sorted_store=() order_lines=() files=() sorted_files=()
  local blob i=0 idx oldest_key
  (( ${#GROUP_BLOBS[@]} )) || return 0
  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    sort_paths_oldest_to_newest sorted_files "${files[@]}"
    if (( ${#sorted_files[@]} )); then
      sorted_store+=("$(printf '%s\n' "${sorted_files[@]}")")
      oldest_key="$(file_age_sort_key "${sorted_files[0]}")"
    else
      sorted_store+=("$blob")
      oldest_key="~"
    fi
    order_lines+=("${oldest_key}"$'\t'"${i}")
    (( i++ )) || true
  done
  GROUP_BLOBS=()
  while IFS=$'\t' read -r _ idx; do
    [[ "$idx" =~ ^[0-9]+$ ]] || continue
    GROUP_BLOBS+=("${sorted_store[$idx]}")
  done < <(printf '%s\n' "${order_lines[@]}" | LC_ALL=C sort -t $'\t' -k1,1)
}

# Human date and time: filename YYYYMMDD_HHMMSS when present, else filesystem mtime.
file_recording_timestamp_display() {
  local f="$1" base parse_base date="" time="" epoch stamp
  base="${f##*/}"
  if gopro_timestamp_cam_from_basename "$base"; then
    date="$GOPRO_TS_DATE"
    time="$GOPRO_TS_TIME"
  elif part_chapter_parse "$base"; then
    parse_base="$(part_chapter_gopro_parse_base "$base" 2>/dev/null || true)"
    if [[ -n "$parse_base" ]] && gopro_timestamp_cam_from_basename "$parse_base"; then
      date="$GOPRO_TS_DATE"
      time="$GOPRO_TS_TIME"
    fi
  elif dashcam_parse_basename "$base"; then
    date="$DASHCAM_DATE"
    time="$DASHCAM_TIME"
  elif contour_basename_parse "$base"; then
    date="$CONTOUR_TS_DATE"
    time="$CONTOUR_TS_TIME"
  fi
  if [[ ${#date} -eq 8 && ${#time} -eq 6 ]]; then
    printf '%s-%s-%s %s:%s:%s\n' \
      "${date:0:4}" "${date:4:2}" "${date:6:2}" \
      "${time:0:2}" "${time:2:2}" "${time:4:2}"
    return 0
  fi
  epoch="$(stat -c %Y -- "$f" 2>/dev/null || stat -f %m -- "$f" 2>/dev/null || printf '0')"
  stamp="$(date -d "@${epoch}" +%Y-%m-%d_%H:%M:%S 2>/dev/null \
    || date -r "${epoch}" +%Y-%m-%d_%H:%M:%S 2>/dev/null \
    || printf '0000-00-00_00:00:00')"
  printf '%s %s\n' "${stamp%%_*}" "${stamp##*_}"
}

# After the input/output lists: boxed file count, first/last name, start/finish/length.
# Values share one column. Title is centered when boxes is not installed.
print_merge_summary_box() {
  local title="$1"
  shift
  local -a rows=("$@")
  local line width=0 pad title_line ba
  (( ${#rows[@]} > 0 )) || return 0
  for line in "$title" "${rows[@]}"; do
    (( ${#line} > width )) && width=${#line}
  done
  if type -fP boxes >/dev/null 2>&1; then
    printf '%s\n' "$title" "${rows[@]}" | boxes -a l -d ada-box
    return 0
  fi
  pad=$(( (width - ${#title}) / 2 ))
  (( pad < 0 )) && pad=0
  title_line="$(printf '%*s%s' "$pad" '' "$title")"
  bar="$(printf '%*s' "$((width + 2))" '' | tr ' ' '-')"
  echo "+${bar}+"
  printf '| %-*s |\n' "$width" "$title_line"
  for line in "${rows[@]}"; do
    printf '| %-*s |\n' "$width" "$line"
  done
  echo "+${bar}+"
}

print_merge_group_sequence_summary() {
  local group_num="$1" group_total="$2"
  shift 2
  local -a files=("$@")
  local n first last start_ts finish_ts total=0 len_disp f d
  local -a rows=()
  n=${#files[@]}
  (( n > 0 )) || return 0
  first="${files[0]##*/}"
  last="${files[-1]##*/}"
  start_ts=$(file_recording_timestamp_display "${files[0]}")
  finish_ts=$(file_recording_timestamp_display "${files[-1]}")
  for f in "${files[@]}"; do
    if d=$(ffprobe_duration_seconds "$f" 2>/dev/null) && [[ -n "$d" ]]; then
      total=$(awk -v a="$total" -v b="$d" 'BEGIN{printf "%.3f", a+b}')
    fi
  done
  if awk -v d="$total" 'BEGIN{exit !(d>0)}'; then
    len_disp=$(format_duration_hms_display "$total")
  else
    len_disp="—"
  fi
  rows+=("$(printf '%-8s%s' "Files:" "$n")")
  rows+=("$(printf '%-8s%s' "First:" "$first")")
  rows+=("$(printf '%-8s%s' "Last:" "$last")")
  rows+=("$(printf '%-8s%s' "Start:" "$start_ts")")
  rows+=("$(printf '%-8s%s' "Finish:" "$finish_ts")")
  rows+=("$(printf '%-8s%s' "Length:" "$len_disp")")
  rows+=("$(printf '%-8s%s' "Inputs:" "$(merge_inputs_dir "${files[0]}")")")
  if [[ -n "${MERGE_TEMP_FOR_RUN:-}" ]]; then
    rows+=("$(printf '%-8s%s' "Temp:" "${MERGE_TEMP_FOR_RUN} (for the rest of this run)")")
  elif (( ${MERGE_IN_PLACE_FOR_RUN:-0} )); then
    rows+=("$(printf '%-8s%s' "Temp:" "not used, writing in this directory")")
  fi
  print_merge_summary_box "Merge group ${group_num} of ${group_total}" "${rows[@]}"
}

show_merge_group_detail() {
  local group_num="$1" group_total="$2"
  shift 2
  local -a files=("$@")
  local output_file suspect_note=""
  output_file=$(group_output_file "${files[@]}")
  echo
  if [[ "${PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT:-0}" == 1 ]]; then
    suspect_note="${PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE:-review gap}"
    echo "=== Merge group ${group_num} of ${group_total} (${#files[@]} parts) — GAP REVIEW (${suspect_note}) ==="
  else
    echo "=== Merge group ${group_num} of ${group_total} (${#files[@]} parts) ==="
  fi
  if [[ "${PGM_MERGE_GROUP_NEEDS_NORMALIZE:-0}" == 1 ]]; then
    echo "  Note: audio/time_base differ — time-chain remux candidate (video copy + AAC + unify time_base)."
    echo "  Tip: press [1] to preview joins first; remux only if the scene looks continuous."
  fi
  print_merge_group_io_block "$output_file" "${files[@]}"
  if group_is_dashcam "${files[@]}"; then
    print_dashcam_gpx_suggestion "$output_file" '  '
  fi
  echo
  print_merge_group_sequence_summary "$group_num" "$group_total" "${files[@]}"
  if group_is_dashcam "${files[@]}"; then
    dashcam_print_short_clip_notice "${files[@]}"
  fi
}

# When merged 70mai files have no GPX, offer to write only those GPX files.
# $1 is the skip map. The rest are the MP4s in this directory.
# A merged file is included even when its clips are no longer here.
# Returns 1 when the user quits.
dashcam_offer_gpx_only() {
  local -n _skip=$1
  shift
  local -a all=("$@")
  local f base gpx found n i choice have_logs any_clips wrote=0 failed=0 asked=0
  local -a gpx_outs=() has_clips=() uncovered=()
  DASHCAM_OFFER_SAID=0
  have_logs=0
  dashcam_gps_logs >/dev/null && have_logs=1
  for f in "${all[@]}"; do
    base="${f##*/}"
    is_concat_output_basename "$base" || continue
    concat_parse_dashcam_output "$base" || continue
    gpx=$(dashcam_gpx_beside_output "$f")
    dashcam_gpx_is_valid "$gpx" && continue
    if (( ! have_logs )); then
      uncovered+=("$f")
      continue
    fi
    gpx_outs+=("$f")
    found=$(count_dashcam_chapters_in_window \
      "$CONCAT_DASH_START" "$CONCAT_DASH_END" "$CONCAT_DASH_LETTER" "${all[@]}")
    if (( found > 0 )); then
      has_clips+=(1)
    else
      has_clips+=(0)
    fi
  done
  n=${#gpx_outs[@]}
  if (( n == 0 )); then
    if (( ${#uncovered[@]} )); then
      DASHCAM_OFFER_SAID=1
      dashcam_warn_no_gps || return 1
    fi
    return 0
  fi
  DASHCAM_OFFER_SAID=1
  echo
  if (( n == 1 )); then
    echo "1 merged file has no GPX. The video will not be merged again."
  else
    echo "${n} merged files have no GPX. The videos will not be merged again."
  fi
  echo
  for i in "${!gpx_outs[@]}"; do
    gpx=$(dashcam_gpx_beside_output "${gpx_outs[$i]}")
    printf '  %s\n' "${gpx_outs[$i]##*/}"
    printf '      %s\n' "${gpx##*/}"
  done
  echo
  dashcam_print_gps_dirs_lines "  " "GPS / tracks dir:"
  echo
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    choice=g
    echo "$(pgm_ts) Create only these GPX files."
  else
    echo
    pgm_print_question "Create GPX for merged files missing tracks?"
    pgm_arrow_menu g \
      "g|Create only these GPX files" \
      "e|Ask about each file" \
      "n|Skip these files" \
      "q|Quit"
    choice="$REPLY"
  fi
  case "$choice" in
    g)
      wrote=0
      failed=0
      echo "$(pgm_ts) Building GPX for ${n} merged file(s)…"
      for i in "${!gpx_outs[@]}"; do
        if dashcam_write_gpx_from_concat "${gpx_outs[$i]}"; then
          wrote=$(( wrote + 1 ))
        else
          failed=$(( failed + 1 ))
        fi
        _skip["${gpx_outs[$i]##*/}"]=1
      done
      if (( wrote > 0 && failed == 0 )); then
        if (( wrote == 1 )); then
          echo "$(pgm_ts) Wrote 1 GPX file. The merged video was kept."
        else
          echo "$(pgm_ts) Wrote ${wrote} GPX files. The merged videos were kept."
        fi
      elif (( wrote == 0 )); then
        if (( n == 1 )); then
          echo "$(pgm_ts) Did not write a GPX. The merged video was kept."
        else
          echo "$(pgm_ts) Did not write any GPX. The merged videos were kept."
        fi
      else
        echo "$(pgm_ts) Wrote ${wrote} of ${n} GPX file(s). The merged videos were kept."
      fi
      ;;
    e)
      any_clips=0
      wrote=0
      asked=0
      for i in "${!gpx_outs[@]}"; do
        if (( has_clips[i] )); then
          any_clips=1
          continue
        fi
        echo
        printf '  %s\n' "${gpx_outs[$i]##*/}"
        echo
        pgm_print_question "Create this GPX?"
        pgm_arrow_menu y \
          "y|Create this GPX" \
          "n|Skip this file" \
          "q|Quit"
        case "$REPLY" in
          y)
            asked=$(( asked + 1 ))
            if dashcam_write_gpx_from_concat "${gpx_outs[$i]}"; then
              wrote=$(( wrote + 1 ))
            fi
            _skip["${gpx_outs[$i]##*/}"]=1
            ;;
          n)
            _skip["${gpx_outs[$i]##*/}"]=1
            echo "$(pgm_ts) Skipped ${gpx_outs[$i]##*/}."
            ;;
          q)
            echo "$(pgm_ts) Quit."
            return 1
            ;;
        esac
      done
      if (( asked > 0 )); then
        if (( wrote == asked )); then
          echo "$(pgm_ts) Wrote ${wrote} GPX file(s) for the files you chose. The merged videos were kept."
        elif (( wrote == 0 )); then
          echo "$(pgm_ts) Did not write a GPX for the files you chose. The merged videos were kept."
        else
          echo "$(pgm_ts) Wrote ${wrote} of ${asked} GPX file(s) for the files you chose. The merged videos were kept."
        fi
      fi
      if (( any_clips )); then
        echo "$(pgm_ts) Each file that still has its clips will be asked about."
      fi
      ;;
    n)
      for f in "${gpx_outs[@]}"; do
        _skip["${f##*/}"]=1
      done
      echo "$(pgm_ts) Skipped these files. No GPX was written."
      ;;
    q)
      echo "$(pgm_ts) Quit."
      return 1
      ;;
  esac
  return 0
}

do_merge() {
  local merger rc=0 group_num=0 mergeable_total=0
  local blob action si
  local -a files=() mergeable_blobs=() mergeable_suspect_notes=() mergeable_normalize=()
  merger=$(find_merger) || {
    local install_rc=1
    mp4_merge_print_not_found_help
    # Ask whenever mp4_merge is missing. Time-chain groups can still use ffmpeg if
    # the user declines; GoPro groups need mp4_merge.
    if (( DO_YES )) || (( script_is_run_interactively )) || ! command -v ffmpeg >/dev/null 2>&1; then
      prompt_install_mp4_merge_now
      install_rc=$?
      if (( install_rc == 2 )); then
        return 0
      fi
      if (( install_rc == 0 )); then
        merger=$(find_merger) || merger=""
      else
        merger=""
      fi
    else
      merger=""
    fi
    if [[ -z "$merger" ]]; then
      if command -v ffmpeg >/dev/null 2>&1; then
        echo "$(pgm_ts) mp4_merge not found — Time-chain groups can still merge via ffmpeg concat."
        merger="__ffmpeg_concat_only__"
      else
        echo "$(pgm_ts) mp4_merge is still not available after the install attempt — cannot merge." >&2
        return 1
      fi
    fi
  }
  if [[ "$merger" != "__ffmpeg_concat_only__" ]]; then
    merger=$(resolve_merger_path_for_merge "$merger") || {
      local resolve_rc=$?
      if (( resolve_rc == 2 )); then
        return 0
      fi
      return 1
    }
  fi

  local sorted_mp4=()
  local codec_skip=0
  if (( FORCE_MERGE )); then
    GROUP_BLOBS=( "$(printf '%s\n' "${FORCE_MERGE_FILES[@]}")" )
    sorted_mp4=( "${FORCE_MERGE_FILES[@]}" )
  else
    shopt -s nullglob nocaseglob
    local mp4_files=( *.mp4 )
    shopt -u nocaseglob

    if (( ${#mp4_files[@]} == 0 )); then
      echo "$(pgm_ts) No *.mp4 files in $(pwd)" >&2
      return 1
    fi

    mapfile -t sorted_mp4 < <(printf '%s\n' "${mp4_files[@]}" | LC_ALL=C sort)

    build_chapter_groups "${sorted_mp4[@]}"
    sort_group_blobs_oldest_to_newest
  fi

  MERGE_ALL_REMAINING=0
  SKIP_ALL_REMAINING=0
  MERGE_TEMP_FOR_RUN=""
  MERGE_IN_PLACE_FOR_RUN=0
  SEAM_PREVIEW_SKIP_RUN=0
  JOIN_PREVIEW_SKIP_RUN=0
  KEEP_INPUTS_FOR_RUN=0
  SKIP_MERGED_PROMPTS=0
  # Leftover stitches from a killed/restarted run (…_DELETE_ME.mp4 beside chapters).
  pgm_join_preview_cleanup_dir "$(pwd)"

  print_group_plan "${sorted_mp4[@]}"

  if (( ! FORCE_MERGE )); then
    dashcam_offer_delete_covered_sources || {
      local covered_rc=$?
      (( covered_rc == 2 )) && return 2
      return 1
    }
  fi

  local -A GPX_BATCH_SKIP=()
  if (( ! FORCE_MERGE )); then
    dashcam_offer_gpx_only GPX_BATCH_SKIP "${sorted_mp4[@]}" || return 1
  fi

  if (( ${#GROUP_BLOBS[@]} == 0 )); then
    if (( ! DASHCAM_OFFER_SAID )); then
      echo "$(pgm_ts) No chapter input MP4s in $(pwd)."
    fi
    return 0
  fi

  for blob in "${GROUP_BLOBS[@]}"; do
    group_files_to_array "$blob" files
    if (( ${#files[@]} >= 2 )); then
      if [[ "$merger" == "__ffmpeg_concat_only__" ]] && ! group_prefers_ffmpeg_concat "${files[@]}"; then
        echo "$(pgm_ts) Skipping group that needs mp4_merge (mp4_merge not installed; time-chain uses ffmpeg only)."
        echo
        continue
      fi
      if merge_group_codecs_match "${files[@]}"; then
        mergeable_blobs+=("$blob")
        mergeable_suspect_notes+=("")
        mergeable_normalize+=("0")
      elif group_prefers_ffmpeg_concat "${files[@]}" \
        && command -v ffmpeg >/dev/null 2>&1 \
        && merge_group_video_unifyable "${files[@]}"; then
        echo "$(pgm_ts) Time-chain group: picture matches; audio/time_base differ — remux+concat available."
        merge_group_print_fingerprint_table "${files[@]}" || true
        echo
        mergeable_blobs+=("$blob")
        mergeable_suspect_notes+=("")
        mergeable_normalize+=("1")
      else
        merge_group_assert_codecs "${files[@]}" || true
        (( codec_skip++ )) || true
        PGM_RUN_CODEC_SKIP_GROUPS=$(( ${PGM_RUN_CODEC_SKIP_GROUPS:-0} + 1 ))
        if (( FORCE_MERGE )); then
          return 1
        fi
        echo "$(pgm_ts) Skipping this group (incompatible tracks)."
        echo
      fi
    fi
  done
  # Contour suspect review groups (13–45s gaps): offered after confident groups.
  for si in "${!CONTOUR_SUSPECT_BLOBS[@]}"; do
    blob="${CONTOUR_SUSPECT_BLOBS[$si]}"
    group_files_to_array "$blob" files
    (( ${#files[@]} >= 2 )) || continue
    local all_here=1
    for f in "${files[@]}"; do
      [[ -f "$f" ]] || { all_here=0; break; }
    done
    (( all_here )) || continue
    if ! command -v ffmpeg >/dev/null 2>&1; then
      echo "$(pgm_ts) Skipping gap-review group (ffmpeg required)."
      echo
      continue
    fi
    if merge_group_codecs_match "${files[@]}"; then
      mergeable_blobs+=("$blob")
      mergeable_suspect_notes+=("${CONTOUR_SUSPECT_NOTES[$si]:-review gap}")
      mergeable_normalize+=("0")
    elif merge_group_video_unifyable "${files[@]}"; then
      echo "$(pgm_ts) Gap review: picture matches; audio/time_base differ — remux+concat available."
      merge_group_print_fingerprint_table "${files[@]}" || true
      echo
      mergeable_blobs+=("$blob")
      mergeable_suspect_notes+=("${CONTOUR_SUSPECT_NOTES[$si]:-review gap}")
      mergeable_normalize+=("1")
    else
      merge_group_assert_codecs "${files[@]}" || true
      (( codec_skip++ )) || true
      PGM_RUN_CODEC_SKIP_GROUPS=$(( ${PGM_RUN_CODEC_SKIP_GROUPS:-0} + 1 ))
      echo "$(pgm_ts) Skipping gap-review group (incompatible tracks)."
      echo
    fi
  done
  mergeable_total=${#mergeable_blobs[@]}

  if (( mergeable_total == 0 )); then
    if (( codec_skip > 0 )); then
      echo "$(pgm_ts) No mergeable groups left after the track-compatibility check (${codec_skip} skipped)."
      echo "$(pgm_ts) Those group(s) looked mergeable by time/name but were not merged (incompatible tracks)."
      return 1
    fi
    if (( ! DASHCAM_OFFER_SAID )); then
      echo "$(pgm_ts) No multi-part chapter groups to merge."
      echo "$(pgm_ts) Tip: sequential GoPro clips (_part_01… with chaining timestamps, bare _Timelapse chapters without _part_XX, YYYYMMDD_HHMMSS_… ~4 GB / ~12 GB, time-chain bare/_NVenc_/Contour+2 by start+duration, a/b/c letter suffixes, or 70mai NOYYYYMMDD-HHMMSS-NNNNNNX journeys) may be mergeable chapters."
      echo "$(pgm_ts) Or name the files on the command line to force a merge in that order."
    fi
    return 0
  fi

  local need_gps=0
  for blob in "${mergeable_blobs[@]}"; do
    group_files_to_array "$blob" files
    group_is_dashcam "${files[@]}" || continue
    output_file=$(group_output_file "${files[@]}")
    if ! dashcam_gpx_is_valid "$(dashcam_gpx_beside_output "$output_file")"; then
      need_gps=1
      break
    fi
  done
  if (( need_gps )) && ! dashcam_gps_logs >/dev/null; then
    dashcam_warn_no_gps || return 1
  fi

  mergeable_total=0
  for blob in "${mergeable_blobs[@]}"; do
    group_files_to_array "$blob" files
    output_file=$(group_output_file "${files[@]}")
    [[ -n "${GPX_BATCH_SKIP[$output_file]:-}" ]] && continue
    (( mergeable_total++ )) || true
  done
  if (( mergeable_total == 0 )); then
    return 0
  fi

  local mi=0
  for mi in "${!mergeable_blobs[@]}"; do
    blob="${mergeable_blobs[$mi]}"
    group_files_to_array "$blob" files
    output_file=$(group_output_file "${files[@]}")
    if [[ -n "${GPX_BATCH_SKIP[$output_file]:-}" ]]; then
      continue
    fi
    # Inputs may have been deleted after a confident Contour merge that overlaps a suspect.
    local inputs_ok=1
    for f in "${files[@]}"; do
      [[ -f "$f" ]] || { inputs_ok=0; break; }
    done
    if (( ! inputs_ok )); then
      echo "$(pgm_ts) Skipping group — input chapter(s) no longer present (often after a prior time-chain merge)."
      echo
      continue
    fi
    (( group_num++ )) || true
    PGM_FILE_LABEL="file ${group_num} of ${mergeable_total}"
    PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT=0
    PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE=""
    PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
    PGM_MERGE_GROUP_JOIN_PREVIEWED=0
    if [[ -n "${mergeable_suspect_notes[$mi]:-}" ]]; then
      PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT=1
      PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE="${mergeable_suspect_notes[$mi]}"
    fi
    if [[ "${mergeable_normalize[$mi]:-0}" == 1 ]]; then
      PGM_MERGE_GROUP_NEEDS_NORMALIZE=1
    fi
    while true; do
      output_file=$(group_output_file "${files[@]}")
      show_merge_group_detail "$group_num" "$mergeable_total" "${files[@]}"
      prompt_merge_group_action "$group_num" "$mergeable_total" "$output_file" "${files[@]}"
      action=$REPLY
      if [[ "$action" == edit ]]; then
        local edit_rc=0
        prompt_merge_group_edit_files files
        edit_rc=$?
        if (( edit_rc == 2 )); then
          PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT=0
          PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE=""
          PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
          PGM_MERGE_GROUP_JOIN_PREVIEWED=0
          echo "$(pgm_ts) Quit at group ${group_num}."
          return 2
        fi
        # Re-evaluate remux need for the edited subset.
        if merge_group_codecs_match "${files[@]}"; then
          PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
        elif group_prefers_ffmpeg_concat "${files[@]}" \
          && merge_group_video_unifyable "${files[@]}"; then
          PGM_MERGE_GROUP_NEEDS_NORMALIZE=1
        else
          PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
        fi
        PGM_MERGE_GROUP_JOIN_PREVIEWED=0
        # Re-show detail (edited or cancelled) and ask again.
        continue
      fi
      if [[ "$action" == preview_joins ]]; then
        local join_rc=0
        prompt_pre_merge_join_previews "${files[@]}" || join_rc=$?
        if (( join_rc == 2 )); then
          PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT=0
          PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE=""
          PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
          PGM_MERGE_GROUP_JOIN_PREVIEWED=0
          echo "$(pgm_ts) Quit at group ${group_num}."
          return 2
        fi
        if (( join_rc == 0 )); then
          PGM_MERGE_GROUP_JOIN_PREVIEWED=1
        fi
        # Back to the merge menu after preview.
        continue
      fi
      if [[ "$action" == preview_seams ]]; then
        local seam_rc=0
        if [[ -e "$output_file" ]]; then
          dashcam_write_gpx_if_merged "$output_file" "${files[@]}"
          print_merge_boundaries_report "$output_file" "${files[@]}"
          prompt_seam_terminal_previews --force "$output_file" "${files[@]}" || seam_rc=$?
          if (( seam_rc == 2 )); then
            PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT=0
            PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE=""
            PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
            PGM_MERGE_GROUP_JOIN_PREVIEWED=0
            echo "$(pgm_ts) Quit at group ${group_num}."
            return 2
          fi
        else
          echo "$(pgm_ts) No merged output for group ${group_num}; cannot preview seams." >&2
        fi
        # Back to this group's menu (e.g. delete inputs after checking seams).
        continue
      fi
      break
    done
    PGM_MERGE_GROUP_IS_CONTOUR_SUSPECT=0
    PGM_MERGE_GROUP_CONTOUR_SUSPECT_NOTE=""
    case "$action" in
      merge)
        run_merge_group "$merger" 0 "${files[@]}" || rc=$?
        PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
        PGM_MERGE_GROUP_JOIN_PREVIEWED=0
        if (( rc == 2 )); then
          echo "$(pgm_ts) Quit at group ${group_num}."
          return "${rc}"
        fi
        ;;
      redo)
        run_merge_group "$merger" 1 "${files[@]}" || rc=$?
        PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
        PGM_MERGE_GROUP_JOIN_PREVIEWED=0
        if (( rc == 2 )); then
          echo "$(pgm_ts) Quit at group ${group_num}."
          return "${rc}"
        fi
        ;;
      delete_inputs)
        if [[ -e "$output_file" ]]; then
          dashcam_write_gpx_if_merged "$output_file" "${files[@]}"
          prompt_delete_merged_inputs already_merged "$output_file" "${files[@]}" || rc=$?
          if (( rc == 2 )); then
            echo "$(pgm_ts) Quit at group ${group_num}."
            return "${rc}"
          fi
        else
          echo "$(pgm_ts) No merged output for group ${group_num}; cannot delete inputs here." >&2
        fi
        ;;
      skip)
        if [[ -e "$output_file" ]]; then
          print_merge_boundaries_report "$output_file" "${files[@]}"
        else
          echo "$(pgm_ts) Skipped group ${group_num}."
        fi
        ;;
      skip_all)
        SKIP_ALL_REMAINING=1
        echo "$(pgm_ts) Skipping remaining groups."
        ;;
      merge_all)
        MERGE_ALL_REMAINING=1
        # Ask date/time for every remaining merge before the first long mp4_merge.
        # Contour suspect groups are excluded (merge-all does not auto-take them).
        local -a preask_blobs=()
        local seen_preask=0 b_pre out_pre pi
        local -a f_pre=()
        for pi in "${!mergeable_blobs[@]}"; do
          b_pre="${mergeable_blobs[$pi]}"
          if (( ! seen_preask )); then
            [[ "$b_pre" == "$blob" ]] || continue
            seen_preask=1
          fi
          [[ -n "${mergeable_suspect_notes[$pi]:-}" ]] && continue
          group_files_to_array "$b_pre" f_pre
          out_pre=$(group_output_file "${f_pre[@]}")
          [[ -n "${GPX_BATCH_SKIP[$out_pre]:-}" ]] && continue
          if group_output_is_complete "$out_pre" "${f_pre[@]}"; then
            continue
          fi
          # Existing output → write_gpx or skip under merge-all; not a new merge.
          [[ -e "$out_pre" ]] && continue
          preask_blobs+=("$b_pre")
        done
        rc=0
        pgm_preask_output_times_for_groups "${preask_blobs[@]}" || rc=$?
        if (( rc == 2 )); then
          echo "$(pgm_ts) Quit at group ${group_num}."
          return "${rc}"
        fi
        if (( rc != 0 )); then
          return "${rc}"
        fi
        if [[ -e "$output_file" ]]; then
          dashcam_write_gpx_if_merged "$output_file" "${files[@]}"
          echo "$(pgm_ts) Keeping existing output for group ${group_num}."
        else
          run_merge_group "$merger" 0 "${files[@]}" || rc=$?
          PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
          if (( rc == 2 )); then
            echo "$(pgm_ts) Quit at group ${group_num}."
            return "${rc}"
          fi
        fi
        ;;
      write_gpx)
        dashcam_write_gpx_if_merged "$output_file" "${files[@]}"
        ;;
      quit)
        echo "$(pgm_ts) Quit at group ${group_num}."
        return "${rc}"
        ;;
    esac
    PGM_MERGE_GROUP_NEEDS_NORMALIZE=0
    PGM_MERGE_GROUP_JOIN_PREVIEWED=0
    echo
  done

  return "${rc}"
}

# True for *.mp4 (any case); used when counting subfolders.
pgm_is_mp4_file() {
  [[ "${1,,}" == *.mp4 ]]
}

# Run this script inside each folder with the same options. Each folder then asks its own
# questions. Child runs set PGM_SUBDIR_CHILD=1 so they do not ask about subfolders again.
pgm_run_merge_children() {
  local self d crc rc=0
  local -a fwd=()
  self="${CALLER_SCRIPT:-${BASH_SOURCE[0]}}"
  (( DO_YES )) && fwd+=(-y)
  if (( PGM_READ_TIMEOUT_CLI )); then
    fwd+=(--read-timeout "$PGM_READ_TIMEOUT")
  fi
  fwd+=(--seam-before "$PGM_SEAM_PREVIEW_BEFORE" --seam-after "$PGM_SEAM_PREVIEW_AFTER")
  for d in "${GPS_DIRS[@]}"; do
    fwd+=(--gps-dir "$(realpath -m -- "$d")")
  done
  if (( PGM_MERGE_TEMP_CLI )); then
    fwd+=(--temp-dir "$(realpath -m -- "$PGM_MERGE_TEMP")")
  fi
  for d in "$@"; do
    echo
    echo "$(pgm_ts) === Folder: $(realpath -m -- "$d") ==="
    (cd -- "$d" && PGM_SUBDIR_CHILD=1 PGM_USE_COLORS="${PGM_USE_COLORS:-0}" bash "$self" "${fwd[@]}")
    crc=$?
    if (( crc == 2 )); then
      echo "$(pgm_ts) Quit."
      return 2
    fi
    (( crc > rc )) && rc=$crc
  done
  return "$rc"
}

# --- parse options (header sourced first so -v can call print_version_banner) ---
DO_UPDATE=0
DO_YES=0
FORCE_MERGE=0
FORCE_MERGE_FILES=()
FORCE_MERGE_PLUS_N=0
MERGE_ALL_REMAINING=0
SKIP_ALL_REMAINING=0
GROUP_BLOBS=()
. "${profile_location_dir:-$HOME}/bin/_script_header.sh"

# Remember where the seam-preview values came from, so "=== Run settings ===" can tell
# env/default apart from an explicit flag (set below in the --seam-* branches).
PGM_SEAM_BEFORE_FROM_ENV=0
PGM_SEAM_AFTER_FROM_ENV=0
[[ -n "${PGM_SEAM_PREVIEW_BEFORE:-}" ]] && PGM_SEAM_BEFORE_FROM_ENV=1
[[ -n "${PGM_SEAM_PREVIEW_AFTER:-}" ]] && PGM_SEAM_AFTER_FROM_ENV=1
PGM_SEAM_BEFORE_CLI=0
PGM_SEAM_AFTER_CLI=0
PGM_MERGE_TEMP_FROM_ENV=0
PGM_MERGE_TEMP_CLI=0
[[ -n "${PGM_MERGE_TEMP:-}" ]] && PGM_MERGE_TEMP_FROM_ENV=1
GPS_DIRS=()
FORCE_MERGE_ARGS=()

PGM_SEAM_PREVIEW_BEFORE="${PGM_SEAM_PREVIEW_BEFORE:-2}"
PGM_JOIN_PREVIEW_BEFORE="${PGM_JOIN_PREVIEW_BEFORE:-2}"
PGM_JOIN_PREVIEW_AFTER="${PGM_JOIN_PREVIEW_AFTER:-2}"
PGM_SEAM_PREVIEW_AFTER="${PGM_SEAM_PREVIEW_AFTER:-2}"
PGM_SEAM_PREVIEW_WIDTH="${PGM_SEAM_PREVIEW_WIDTH-100}"
PGM_SEAM_PREVIEW_HEIGHT="${PGM_SEAM_PREVIEW_HEIGHT-40}"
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
    -u|--update)
      DO_UPDATE=1
      shift
      ;;
    -y|--yes)
      DO_YES=1
      shift
      ;;
    --read-timeout)
      if [[ -z "${2:-}" || ! "$2" =~ ^[0-9]+$ ]]; then
        echo "$(pgm_ts) --read-timeout requires a non-negative integer (seconds)." >&2
        exit 1
      fi
      PGM_READ_TIMEOUT="$2"
      PGM_READ_TIMEOUT_CLI=1
      shift 2
      ;;
    --read-timeout=*)
      PGM_READ_TIMEOUT="${1#*=}"
      if [[ ! "$PGM_READ_TIMEOUT" =~ ^[0-9]+$ ]]; then
        echo "$(pgm_ts) --read-timeout requires a non-negative integer (seconds)." >&2
        exit 1
      fi
      PGM_READ_TIMEOUT_CLI=1
      shift
      ;;
    --seam-before)
      [[ $# -ge 2 ]] || pgm_invalid_seam_seconds "seam-before" ""
      pgm_valid_seam_seconds "$2" || pgm_invalid_seam_seconds "seam-before" "$2"
      PGM_SEAM_PREVIEW_BEFORE="$2"
      PGM_SEAM_BEFORE_CLI=1
      shift 2
      ;;
    --seam-before=*)
      PGM_SEAM_PREVIEW_BEFORE="${1#*=}"
      pgm_valid_seam_seconds "$PGM_SEAM_PREVIEW_BEFORE" \
        || pgm_invalid_seam_seconds "seam-before" "$PGM_SEAM_PREVIEW_BEFORE"
      PGM_SEAM_BEFORE_CLI=1
      shift
      ;;
    --seam-after)
      [[ $# -ge 2 ]] || pgm_invalid_seam_seconds "seam-after" ""
      pgm_valid_seam_seconds "$2" || pgm_invalid_seam_seconds "seam-after" "$2"
      PGM_SEAM_PREVIEW_AFTER="$2"
      PGM_SEAM_AFTER_CLI=1
      shift 2
      ;;
    --seam-after=*)
      PGM_SEAM_PREVIEW_AFTER="${1#*=}"
      pgm_valid_seam_seconds "$PGM_SEAM_PREVIEW_AFTER" \
        || pgm_invalid_seam_seconds "seam-after" "$PGM_SEAM_PREVIEW_AFTER"
      PGM_SEAM_AFTER_CLI=1
      shift
      ;;
    --gps-dir)
      if [[ -z "${2:-}" ]]; then
        echo "$(pgm_ts) --gps-dir requires a directory path." >&2
        exit 1
      fi
      GPS_DIRS+=("$2")
      shift 2
      ;;
    --gps-dir=*)
      if [[ -z "${1#*=}" ]]; then
        echo "$(pgm_ts) --gps-dir requires a directory path." >&2
        exit 1
      fi
      GPS_DIRS+=("${1#*=}")
      shift
      ;;
    --temp-dir)
      if [[ -z "${2:-}" ]]; then
        echo "$(pgm_ts) --temp-dir requires a directory path." >&2
        exit 1
      fi
      PGM_MERGE_TEMP="$2"
      PGM_MERGE_TEMP_CLI=1
      shift 2
      ;;
    --temp-dir=*)
      PGM_MERGE_TEMP="${1#*=}"
      if [[ -z "$PGM_MERGE_TEMP" ]]; then
        echo "$(pgm_ts) --temp-dir requires a directory path." >&2
        exit 1
      fi
      PGM_MERGE_TEMP_CLI=1
      shift
      ;;
    --)
      shift
      FORCE_MERGE_ARGS+=("$@")
      break
      ;;
    -*)
      echo "$(pgm_ts) Unknown argument: $1" >&2
      echo "Try: $(script_live_basename) --help" >&2
      exit 1
      ;;
    *)
      FORCE_MERGE_ARGS+=("$1")
      shift
      ;;
  esac
done

# Folder arguments: each folder is merged on its own (same as cd DIR and run this script there).
MERGE_DIR_ARGS=()
if (( ${#FORCE_MERGE_ARGS[@]} > 0 )); then
  dir_n=0
  for a in "${FORCE_MERGE_ARGS[@]}"; do
    [[ -d "$a" ]] && (( dir_n++ )) || true
  done
  if (( dir_n > 0 )); then
    if (( dir_n != ${#FORCE_MERGE_ARGS[@]} )); then
      echo "$(pgm_ts) Give folders or files, not both (folders are merged one by one)." >&2
      exit 1
    fi
    if (( DO_UPDATE )); then
      echo "$(pgm_ts) Do not pass folders with -u/--update." >&2
      exit 1
    fi
    MERGE_DIR_ARGS=("${FORCE_MERGE_ARGS[@]}")
    FORCE_MERGE_ARGS=()
  fi
fi

if (( ${#FORCE_MERGE_ARGS[@]} > 0 )); then
  if (( DO_UPDATE )); then
    echo "$(pgm_ts) Do not pass video files with -u/--update." >&2
    exit 1
  fi
  if (( ${#FORCE_MERGE_ARGS[@]} == 2 )) && [[ "${FORCE_MERGE_ARGS[1]}" =~ ^\+[1-9][0-9]*$ ]]; then
    pgm_resolve_force_merge_plus_n "${FORCE_MERGE_ARGS[0]}" "${FORCE_MERGE_ARGS[1]}" || exit 1
  elif (( ${#FORCE_MERGE_ARGS[@]} == 1 )); then
    echo "$(pgm_ts) Forced merge needs two or more MP4 files, or FILE +N (e.g. clip.mp4 +2)." >&2
    exit 1
  else
    pgm_resolve_force_merge_files "${FORCE_MERGE_ARGS[@]}" || exit 1
  fi
fi

pgm_init_read_timeout

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MP4_MERGE_SYSTEM_DIR="${MP4_MERGE_SYSTEM_DIR:-/usr/local/bin}"
MP4_MERGE_INSTALL_DIR="${MP4_MERGE_INSTALL_DIR:-${MP4_MERGE_SYSTEM_DIR}}"

if [[ -f "${BASH_SOURCE[0]}" ]]; then
  chmod 700 "${BASH_SOURCE[0]}" 2>/dev/null || true
fi

pgm_record_script_start

print_version_banner

pgm_ask_colors

# Ctrl-C during prompts/merges: cleanup + run SUMMARY.
trap video_merge_ctrl_c INT

pgm_print_run_settings

if (( script_is_run_interactively )) && ! (( DO_YES )); then
  if pgm_read_timeout_is_limited; then
    pgm_log_kv "Prompt timeout" "${PGM_READ_TIMEOUT} s per key (then default choice)"
  else
    pgm_log_kv "Prompt timeout" "none (wait for keypress)"
  fi
fi

if (( DO_UPDATE )); then
  update_mp4_merge
  return_code=$?
  print_pgm_timing_summary
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit "${return_code}"
fi

# Folders: given as arguments, or subfolders with MP4s (asked once here). Child runs skip this question.
MERGE_CHILD_DIRS=()
MERGE_IN_PROCESS=1
if [[ -z "${PGM_SUBDIR_CHILD:-}" ]] && (( ${#FORCE_MERGE_ARGS[@]} == 0 )); then
  if (( ${#MERGE_DIR_ARGS[@]} > 0 )); then
    MERGE_IN_PROCESS=0
    MERGE_CHILD_DIRS=("${MERGE_DIR_ARGS[@]}")
    scan_roots=("${MERGE_DIR_ARGS[@]}")
  else
    scan_roots=(.)
  fi
  script_scan_subdirs pgm_is_mp4_file "${scan_roots[@]}"
  script_ask_include_subdirs "Merge subfolders too: give the folders as arguments, e.g. $(script_live_basename) DIR ..."
  rc=$?
  if (( rc == 2 )); then
    return_code=0
    . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
    exit 0
  fi
  if (( SCRIPT_INCLUDE_SUBDIRS )); then
    MERGE_CHILD_DIRS+=("${SCRIPT_SUB_PARENTS[@]}")
  fi
fi

return_code=0
if (( MERGE_IN_PROCESS )); then
  do_merge
  return_code=$?
fi

if (( ${#MERGE_CHILD_DIRS[@]} > 0 && return_code != 2 )); then
  pgm_run_merge_children "${MERGE_CHILD_DIRS[@]}"
  return_code=$?
fi

print_pgm_timing_summary

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"

exit "${return_code}"

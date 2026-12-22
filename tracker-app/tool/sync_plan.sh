#!/bin/sh
# Copies the repo's plan, check-ins, revision notes and learn notes into the
# app's assets. A new <subject>/learn folder also needs a line in pubspec.yaml.
# The app downloads the latest versions from GitHub by itself; these bundled
# copies are only used on first launch with no internet. Run this before a
# release build so the offline copy isn't too old.
set -e
cd "$(dirname "$0")/.."
rm -rf assets/repo
mkdir -p assets/repo/plan assets/repo/check-ins assets/repo/notes
cp ../plan/daily-plan.md ../plan/progress-log.md assets/repo/plan/
for f in ../check-ins/*.md; do
  case "$(basename "$f")" in _*) ;; *) cp "$f" assets/repo/check-ins/ ;; esac
done
cp ../notes/revision-notes.md assets/repo/notes/
for d in ../*/learn; do
  [ -d "$d" ] || continue
  sub="$(basename "$(dirname "$d")")"
  mkdir -p "assets/repo/$sub/learn"
  cp "$d"/*.md "assets/repo/$sub/learn/"
done
echo "Synced into tracker-app/assets/repo/"

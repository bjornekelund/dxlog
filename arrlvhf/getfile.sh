#!/usr/bin/env bash
export LANG=C.UTF-8
AWKFILE="filter.awk"
TMPFILE1=".downloaded"
TMPFILE2=".tmpoutfile"
HELPERS="../_helpers/helpers.awk"
BASEFILE="BASEFILE.txt"
SCHFILE=$1
TIMEOUT=30

ETAGFILE=$SCHFILE".etag"
ETAGTMP="."$ETAGFILE
URL="https://supercheckhistory.com/downloads/N1MM/$SCHFILE"

# Keep temporary files beside their destinations so mv stays on the same filesystem.

trap 'rm -f "$TMPFILE1" "$ETAGTMP"' EXIT

if [ ! -z "$2" ]; then
  if ! status=$(curl --silent --show-error --location --fail \
    --etag-save "$ETAGTMP" \
    --output "$TMPFILE1" \
    --write-out '%{http_code}' \
    "$URL"); then
    echo "Download failed: $URL" >&2
    exit 1
  fi
else
  if ! status=$(curl --silent --show-error --location --fail \
    --etag-compare "$ETAGFILE" \
    --etag-save "$ETAGTMP" \
    --output "$TMPFILE1" \
    --write-out '%{http_code}' \
    "$URL"); then
    echo "Download failed: $URL" >&2
    exit 1
  fi
fi

case "$status" in
304)
    echo "Nothing new: $SCHFILE"
    rm -f $ETAGTMP
    ;;
  2[0-9][0-9])
    mv "$TMPFILE1" "$SCHFILE"
    mv "$ETAGTMP" "$ETAGFILE"
    echo "Downloaded: $SCHFILE"
    dos2unix -q $SCHFILE
    exit 2
    ;;
  *)
    echo "Unexpected HTTP status: $status" >&2
    rm -f $ETAGTMP
    exit 1
    ;;
esac

exit 0

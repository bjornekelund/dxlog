#!/usr/bin/env bash
export LANG=C.UTF-8
AWKFILE="filter.awk"
HELPERS="../_helpers/helpers.awk"
BASEFILE="BASEFILE.txt"

DIR=$(pwd)

if [ ! -d $1 ]; then
  exit 0
fi

cd $1

if [ -s "schfile.txt" ] && [ -s "dbfile.txt" ] && [ -s $BASEFILE ]; then
    dos2unix -q $BASEFILE
    gawk -f $HELPERS -f $AWKFILE $BASEFILE> "/dev/null"
fi

cd $DIR
exit 0

#!/bin/bash
export LANG=C.UTF8

DIR=$(pwd)

if [ ! -d $1 ]; then
  exit 1
fi

cd $1

if [ -s download.sh ]; then
    ./download.sh $2
fi

cd $DIR
exit 0

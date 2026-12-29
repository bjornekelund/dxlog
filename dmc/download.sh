#!/bin/bash
DBFILE=DMC_db.txt
MEMFILE=dmc-members.txt
DOWNLOAD=.downloaded

  # rm -f $DBFILE
curl -s https://digitalmodes.club/$MEMFILE -o $DOWNLOAD

if [ ! -f $DOWNLOAD ] || [ $(stat -c%s $DOWNLOAD 2>/dev/null) -lt 200 ]; then
  echo "ERROR! Download of $MEMFILE failed. Aborting."
  exit 1
else
  dos2unix -q $DOWNLOAD
  if cmp -s $MEMFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: DMC"
    rm $DOWNLOAD
    exit 0
  fi

  mv $DOWNLOAD $MEMFILE

  gawk -f dmc.awk $MEMFILE > $DBFILE
  echo Downloaded $DBFILE
  unix2dos -q $DBFILE
 
  ../_helpers/copytosourcetree.sh $DBFILE
  ../_helpers/uploaddb.sh $DBFILE
fi

exit 0

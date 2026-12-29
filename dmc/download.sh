#!/bin/bash
DBFILE=DMC_db.txt
MEMFILE=dmc-members.txt
DOWNLOAD=.downloaded

  # rm -f $DBFILE
curl -s https://digitalmodes.club/$MEMFILE -O

if [ ! -f $MEMFILE ] || [ $(stat -c%s $MEMFILE 2>/dev/null) -lt 200 ]; then
  echo "ERROR! Download of $MEMFILE failed. Aborting."
  exit 1
else
  dos2unix -q $MEMFILE
  if cmp -s $MEMFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: DMC"
    rm $DOWNLOAD
    exit 0
  fi

  mv $MEMFILE $DOWNLOAD

  gawk -f dmc.awk $DOWNLOAD > $DBFILE
  echo Downloaded $DBFILE
  unix2dos -q $DBFILE
 
  ../_helpers/copytosourcetree.sh $DBFILE
  ../_helpers/uploaddb.sh $DBFILE
fi

exit 0
